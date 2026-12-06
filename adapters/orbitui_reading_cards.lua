local _ = require("core/orbitui_i18n")
local M = {}

local function stamp(value)
    return type(value) == "number" and value > 0 and value <= os.time() + 300
        and os.date("%Y-%m-%d %H:%M", value) or _("No record")
end

-- BookOrbit's last_sync is not account-scoped at logout. Record a receipt
-- when the active plugin reports a real sync, keyed to this connection.
local receipt_key = "simpleui_orbitui_bookorbit_sync_receipt"
local function observe(plugin)
    if plugin._orbitui_activity_receipts then return end
    plugin._orbitui_activity_receipts = true
    local function record(success)
        local account, _, owner = require("adapters/orbitui_bookorbit_rows").account("enabled")
        if not account or plugin ~= owner then return end
        local store = require("infra/sui_store")
        local old = store:readSetting(receipt_key)
        local at = os.time()
        store:saveSetting(receipt_key, { account = account, attempt = at, failed = not success,
            success = success and at or type(old) == "table" and old.account == account and old.success or nil })
    end
    for _i, method in ipairs{ "recordSyncSuccess", "recordSyncError" } do
        local native, success = plugin[method], method == "recordSyncSuccess"
        if type(native) == "function" then
            plugin[method] = function(self, event, ...)
                local function recorded(...)
                    if event ~= "connection_test" then pcall(record, success) end
                    return ...
                end
                return recorded(native(self, event, ...))
            end
        end
    end
end

local function activity()
    local hardcover = require("lib/bookshelf_hardcover_activity").snapshot()
    local account, _err, plugin = require("adapters/orbitui_bookorbit_rows").account("enabled")
    local orbit = plugin and require("adapters/orbitui_integrations").statusImport.activity() or {}
    if plugin then
        observe(plugin)
        local receipt = require("infra/sui_store"):readSetting(receipt_key)
        if type(receipt) == "table" and receipt.account == account then
            if (tonumber(receipt.attempt) or 0) >= (tonumber(orbit.attempt) or 0) and not orbit.running then
                orbit.attempt = receipt.attempt
                orbit.title = _(receipt.failed and "Last sync failed" or "Sync complete")
            end
            if (tonumber(receipt.success) or 0) > (tonumber(orbit.success) or 0) then orbit.success = receipt.success end
        end
    end
    if plugin and type(plugin.getSyncCoordinatorStatus) == "function" then
        local state = plugin:getSyncCoordinatorStatus() or {}
        if state.current or (tonumber(state.pending_count) or 0) > 0 then
            orbit.running, orbit.title = true, _("BookOrbit sync in progress")
        end
    end
    return hardcover, orbit, plugin
end

function M.showActivity()
    local hc, bo, plugin = activity()
    local function times(data)
        return string.format(_("Last attempt: %s"), stamp(data.attempt)) .. "\n"
            .. string.format(_("Last success: %s"), stamp(data.success))
    end
    local UI = require("ui/uimanager")
    local dialog
    local function open(fn)
        return function() UI:close(dialog); fn() end
    end
    dialog = require("ui/widget/buttondialog"):new{
        title = _("Sync activity"), buttons = {
            {{ text = "Hardcover · " .. (hc.title or _("No recent activity")) .. "\n" .. times(hc),
                callback = open(require("lib/bookshelf_hardcover_activity").show) }},
            {{ text = "BookOrbit · " .. (bo.title or (plugin and _("Reading status") or _("Unavailable")))
                    .. (plugin and ("\n" .. times(bo)) or ""),
                enabled = plugin ~= nil, callback = open(function()
                    local fresh = require("adapters/orbitui_bookorbit_rows").connectedPlugin("enabled")
                    if fresh and fresh.openSyncStatus then fresh:openSyncStatus()
                    elseif fresh then require("adapters/orbitui_integrations").statusImport.showSettings() end
                end) }},
            {{ text = _("Close"), callback = function() UI:close(dialog) end }},
        },
    }
    UI:show(dialog)
end

local function line(value, w, size, bold)
    return require("ui/widget/textwidget"):new{ text = value, max_width = math.max(1,w),
        face = require("ui/font"):getFace("cfont", size), bold = bold, truncate_with_ellipsis = true }
end

local function fitLines(w, h, first, others)
    local group = require("ui/widget/verticalgroup"):new{ align = "left", line(first, w, 15, true) }
    local used = group[1]:getSize().h
    for _i, value in ipairs(others) do
        local child = line(value, w, 13)
        used = used + child:getSize().h
        if used > h then child:free(); break end
        group[#group + 1] = child
    end
    return group
end

local function activityWidget(w, h)
    local hc, bo = activity()
    local first, source
    if hc.running then first, source = hc, "Hardcover"
    elseif bo.running or (tonumber(bo.attempt) or 0) > (tonumber(hc.attempt) or 0) then first, source = bo, "BookOrbit"
    else first, source = hc, "Hardcover" end
    local title = first.title or (first.attempt and source or _("No recent activity"))
    local widget = fitLines(w, h, title, {
        string.format(_("Last success: %s"), stamp(first.success)),
        string.format(_("Last attempt: %s"), stamp(first.attempt)),
    })
    return widget, first.running
end

local function anniversaryWidget(w, h, ctx)
    local log = require("adapters/orbitui_reading_log")
    local now = os.time()
    if ctx.refresh_fn and not log.cachedAnniversary(now) then
        local widget = line(_("Loading…"), w, 14)
        local UI = require("ui/uimanager")
        local function load()
            log.anniversary(os.time())
            ctx.refresh_fn()
        end
        local paint, free = widget.paintTo, widget.free
        function widget:paintTo(...)
            self.paintTo = paint
            UI:nextTick(load)
            return paint(self, ...)
        end
        function widget:free(...)
            UI:unschedule(load)
            return free(self, ...)
        end
        return widget
    end
    local book, err = log.anniversary(now)
    if not book then
        local label = err and (err == "sync" and _("Reading statistics are syncing. Try again shortly.")
            or _("Reading statistics unavailable.")) or _("No reading recorded around this date last year.")
        return fitLines(w, h, label, {})
    end
    ctx.orbitui_anniversary = book
    local px = function(n) return require("device").screen:scaleBySize(n) end
    local height = math.min(h, px(100), math.floor(w * .47))
    local width, gap = math.max(1, math.floor(height * 2/3)), px(5)
    local covers = require("modules/module_books_shared")
    local image = book.file and require("libs/libkoreader-lfs").attributes(book.file, "mode") == "file"
        and covers.getBookCover(book.file, width, height, false)
    image = image or covers.coverPlaceholder(book.title, nil, width, height, false)
    local detail = { require("core/orbitui_dashboard").duration(book.seconds, true),
        string.format(_(book.days == 1 and "%d day" or "%d days"), book.days) }
    local labels = fitLines(w-width-gap, h, book.title, detail)
    return require("ui/widget/horizontalgroup"):new{ align = "center", image,
        require("ui/widget/horizontalspan"):new{ width = gap }, labels }
end

local function tapAnniversary(ctx)
    local book = ctx.orbitui_anniversary
    if not book then return require("adapters/orbitui_reading_log").open() end
    if book.file and require("libs/libkoreader-lfs").attributes(book.file, "mode") == "file"
            and require("util").partialMD5(book.file) == book.md5 and ctx.open_fn then
        return ctx.open_fn(book.file)
    end
    require("core/orbitui_context").notify(book.title .. "\n" .. _("This book could not be located on the device."))
end

function M.install(registry)
    for _i, spec in ipairs{
        { "orbitui_sync_activity", "Sync activity", activityWidget, M.showActivity },
        { "orbitui_anniversary", "A year ago", anniversaryWidget, tapAnniversary },
    } do
        local id, name, render, tap = spec[1], spec[2], spec[3], spec[4]
        local function height() return require("device").screen:scaleBySize(90) end
        registry.register{ id = id, enabled_key = id .. "_enabled", default_on = false,
            name = _(name), label = _(name), category = "stats", wants_minute_tick = id == "orbitui_sync_activity",
            getHeight = height, on_tap = tap, build = function(w, ctx)
                if ctx.preview then return line(_(name), w, 15, true) end
                local h = ctx.orbitui_card_layout and ctx.height or height()
                local heading
                if not ctx.orbitui_dashboard_hosted and not require("infra/sui_config").isLabelHidden(id) then
                    heading = line(_(name), w, 14, true)
                    h = math.max(1, h - heading:getSize().h)
                end
                local widget, running = render(w, h, ctx)
                if heading then widget = require("ui/widget/verticalgroup"):new{ align = "left", heading, widget } end
                if running and ctx.refresh_fn then
                    local ui = require("ui/uimanager")
                    local refresh = ctx.refresh_fn
                    ui:scheduleIn(3, refresh)
                    local free = widget.free
                    widget.free = function(self, ...)
                        ui:unschedule(refresh)
                        if free then return free(self, ...) end
                    end
                end
                if ctx.orbitui_dashboard_hosted then return widget end
                return require("engines/sui_window").Input.tapable(widget, { on_tap = function() tap(ctx) end })
            end }
    end
end
return M
