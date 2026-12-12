-- Two opt-in views share the same local inventory and reading-state rules.
-- Scans belong to a visible screen, never a global timer or startup hook.
local _ = require("core/orbitui_i18n")
local Index = require("core/orbitui_series_index")
local Context = require("core/orbitui_context")
local M = {}
local ID = "orbitui_since_last"
local function profiles() return require("lib/bookshelf_profiles") end
local function store() return require("infra/sui_store") end
local function ui() return require("ui/uimanager") end
local function repository() return require("lib/bookshelf_book_repository") end
local function digest(value) return require("ffi/sha2").sha256(value) end

local function identity(profile)
    if not profile or not profile.roots or #profile.roots == 0 then return end
    local parts = { profile.key, tostring(require("lib/bookshelf_settings_store").read("latest_walk_depth") or 3) }
    for _, root in ipairs(profile.roots) do
        if type(root) ~= "string" or root:sub(1, 1) ~= "/" or root == "/" then return end
        parts[#parts+1] = root
    end
    return table.concat(parts, "\0")
end

-- Cache-only data, never executed as Lua. Scope changes start with a clean
-- baseline. Keep the last complete snapshot on interrupted scans or I/O errors.
local function cacheFile(state)
    return require("datastorage"):getDataDir() .. "/cache/orbitui-arrivals-"
        .. digest(state.pfx .. "\0" .. state.identity) .. ".v1"
end
local function readSnapshot(state)
    local f = io.open(cacheFile(state), "rb")
    if not f then return end
    local checksum, data = f:read("*l"), f:read("*a")
    f:close()
    if data and digest(data) == checksum then return data end
end
local function saveSnapshot(state)
    local data = state.result.snapshot
    -- previous stays fixed through refreshes within a visit, saved tracks
    -- the last successful write (including a change that was undone).
    if data == state.saved then return true end
    local path = cacheFile(state)
    local tmp = path .. ".tmp"
    local f = io.open(tmp, "wb")
    if not f then return false end
    local written = f:write(digest(data), "\n", data)
    if f:close() and written and os.rename(tmp, path) then
        state.saved = data
        return true
    end
    os.remove(tmp)
    return false
end

local function visible(owner)
    local UI = ui()
    return owner and not owner._closed and not owner._parked and not owner._suspended and not owner._orbitui_suspended
        and not require("device").screen_saver_mode and UI:isWidgetShown(owner)
        and UI:getTopmostVisibleWidget() == owner
end

local function stop(state)
    if not state then return end
    if state.tick then ui():unschedule(state.tick) end
    local dir = state.work and state.work.dir_handle
    if dir then pcall(dir.close, dir) end
    state.work, state.tick, state.scan = nil, nil, nil
    if state.phase == "loading" then state.phase = "idle" end
end

local function scan(state)
    local repo, index, work = repository(), Index.new(), state.work
    local skipped = repo.visitSeriesFiles(state.roots, work, function(file, meta)
        Index.add(index, file, meta)
    end)
    if skipped == nil then return nil, "changed" end
    if skipped > 0 then return nil, "incomplete" end
    local epoch = repo.cacheEpoch()
    local groups = Index.activity(index, repo.readProgress, work.checkpoint)
    local result
    if state.pfx then
        if not state.loaded then
            state.previous = readSnapshot(state)
            state.saved, state.loaded = state.previous, true
        end
        result = Index.arrivals(groups, Index.previous(state.previous), state.all, digest, work.checkpoint)
    else
        result = groups
    end
    if epoch ~= repo.cacheEpoch() then return nil, "changed" end
    return result
end

-- Limit each slice by both elapsed time and work units. Calling this on a
-- card paint only schedules the first slice, even on a cold library.
local function start(state)
    if state.phase ~= "idle" or state.tick then return end
    local UI, time = ui(), require("ui/time")
    local started, count, retries
    local function prepare()
        state.work = { checkpoint = function()
            count = count + 1
            if count >= 48 or time.to_us(time.since(started)) >= 7000 then coroutine.yield() end
        end }
        state.phase = "loading"
        state.scan = coroutine.create(function() return scan(state) end)
    end
    prepare()
    local function tick()
        if state.tick ~= tick then return end
        if not state.current() then stop(state); return end
        if not visible(state.owner) then
            if state.owner._closed or not UI:isWidgetShown(state.owner) then stop(state)
            else UI:scheduleIn(.5, tick) end
            return
        end
        started, count = time.now(), 0
        local ok, result, reason = coroutine.resume(state.scan)
        if ok and coroutine.status(state.scan) ~= "dead" then UI:scheduleIn(.015, tick); return end
        stop(state)
        if not ok then
            require("logger").warn("OrbitUI series activity:", result)
            result, reason = nil, "error"
        end
        if not state.current() then return end
        if reason == "changed" and not retries then
            retries = true
            prepare()
            state.tick = tick
            UI:scheduleIn(.25, tick)
            return
        end
        state.phase, state.result = result and "ready" or reason or "error", result
        state.epoch = repository().cacheEpoch()
        state.refresh()
    end
    state.tick = tick
    UI:scheduleIn(.08, tick)
end

local function box(group)
    local members = {}
    for i, b in ipairs(group.books) do
        members[i] = { filepath = b.filepath, filename = b.filepath:match("[^/]+$"),
            title = b.title, author = b.author, series_name = group.name, series_num = b.number }
    end
    local boxes = require("lib/bookshelf_series_boxes")
    local rec = boxes.box(members, group.name, nil, nil, { preserve_order = true })
    rec._series_box_key = group.name .. "\0" .. group.author
    return rec
end

local function selected(widget)
    if not widget.profile or #(widget._drilldown_path or {}) > 0 then return end
    local chip = widget:_profileChip()
    return chip and chip.source and chip.source.kind == "orbitui_smart_manga" and chip.source
end

-- Native series records keep the regular reading map, breadcrumbs, menu,
-- cover hydration and return cursor. Never cache a painted cover buffer.
function M.shelf(widget, source, n, want_all)
    local profile, state = widget.profile, widget._orbitui_activity
    local key = identity(profile)
    if not key then return {}, 0 end
    if not state or state.identity ~= key or (state.epoch and state.epoch ~= repository().cacheEpoch()) then
        stop(state)
        state = { owner = widget, phase = "idle", identity = key, roots = profile.roots }
        widget._orbitui_activity = state
        state.current = function()
            return widget._orbitui_activity == state and selected(widget)
                and identity(profiles().get(profile.key)) == key
        end
        state.refresh = function() widget:_redrawForSource() end
    end
    start(state)
    if not state.result then return {}, 0 end
    local groups = {}
    for _, group in ipairs(state.result) do
        if Index.matches(group, source.mode) then groups[#groups+1] = group end
    end
    local total = #groups
    if widget:_isSpineMode() then
        local out = {}
        for i = 1, total do out[i] = box(groups[i]) end
        return out, total
    end
    -- Materialize just this page. _seriesBoxPage counts the whole array and
    -- replaces its visible fronts with freshly decoded book records.
    local offset = want_all and 0 or math.max(0, (widget._cursor or 1) - 1)
    for i = offset+1, math.min(total, offset + (want_all and n or widget:_viewSize())) do
        groups[i] = box(groups[i])
    end
    return widget:_seriesBoxPage(groups, true, want_all, n)
end

function M.shelfMessage(widget)
    if not identity(widget.profile) then return _("Choose a library folder first.") end
    local state = widget._orbitui_activity
    if not state or state.phase == "loading" or state.phase == "idle" then
        return _("Preparing series…"), nil, true
    elseif state.phase ~= "ready" then
        return _("Could not check the whole library."), _("Pull down to retry.")
    end
    return _("No series match this shelf.")
end

function M.resetShelf(widget)
    stop(widget._orbitui_activity)
    widget._orbitui_activity = nil
    if widget._spine_fetch_cache then widget._spine_fetch_cache.at = 0 end
end

local function library(pfx)
    local key = store():readSetting(pfx .. ID .. "_profile")
    if key then return profiles().get(key) end
    local fallback
    for _, profile in ipairs(profiles().list()) do
        if profile.key == "comics" or profile.label:lower() == "manga" then return profile end
        fallback = fallback or profile
    end
    return fallback
end

local function menu(ctx)
    local pfx = ctx.pfx or "simpleui_hs_"
    local function refresh()
        if ctx.refresh then ctx.refresh() else Context.refresh() end
    end
    local choices = {}
    for _, profile in ipairs(profiles().list()) do
        local key = profile.key
        choices[#choices+1] = { text = profile.label, checked_func = function()
            local current = library(pfx)
            return current and current.key == key
        end, callback = function()
            store():saveSetting(pfx .. ID .. "_profile", key)
            refresh()
        end }
    end
    local all = pfx .. ID .. "_all"
    return {
        { text = _("Library"), sub_item_table = choices },
        { text = _("Include series I haven't started"), checked_func = function()
            return store():readSetting(all) == true
        end, callback = function()
            store():saveSetting(all, store():readSetting(all) ~= true)
            refresh()
        end },
        { text = _("Refresh new volumes"), callback = function()
            M.revision = (M.revision or 0) + 1
            refresh()
        end },
        { text = _("About new volumes"), callback = function()
            Context.notify(_("The first visit records the volumes you have. Later visits show new unread volumes in series you have started. Tap a cover to open the series."))
        end },
    }
end

local function visit(owner, ctx, pfx, profile, key)
    local navigation = ui()._simpleui_navigation_generation
    local state = owner._orbitui_arrivals
    local all = store():readSetting(pfx .. ID .. "_all") == true
    if not state or state.navigation ~= navigation or state.identity ~= key or state.pfx ~= pfx then
        stop(state)
        state = { owner = owner, pfx = pfx, navigation = navigation, identity = key, roots = profile.roots }
        owner._orbitui_arrivals = state
    end
    if not state.phase or state.all ~= all or state.revision ~= M.revision
            or (state.epoch and state.epoch ~= repository().cacheEpoch()) then
        stop(state)
        state.phase, state.result, state.epoch = "idle", nil, nil
        state.all, state.revision = all, M.revision
    end
    state.page, state.dashboard = owner._current_page, ctx.orbitui_dashboard_hosted
    state.dashboard_page = owner._orbitui_dashboard_module_page
    state.current = function()
        return owner._orbitui_arrivals == state and state.child and not owner._orbitui_dashboard_preview
            and navigation == ui()._simpleui_navigation_generation and state.page == owner._current_page
            and (not state.dashboard or state.dashboard_page == owner._orbitui_dashboard_module_page)
            and identity(library(pfx)) == key
    end
    state.refresh = function()
        if ctx.refresh_fn then ctx.refresh_fn()
        elseif owner._refreshImmediate then owner:_refreshImmediate(true) end
    end
    return state
end

local function openSeries(state, item, profile)
    local fs = require("libs/libkoreader-lfs")
    local function available()
        return identity(profiles().get(profile.key)) == state.identity
            and fs.attributes(item.book.filepath, "mode") == "file"
    end
    if not available() then return Context.notify(_("This book is no longer on the device.")) end
    Context.withShelf(profile.key, function(widget)
        if not available() or widget.profile_key ~= profile.key then return end
        local members = {}
        for _, b in ipairs(item.group.books) do
            if fs.attributes(b.filepath, "mode") == "file" then members[#members+1] = b end
        end
        if #members == 0 then return end
        if widget._selection then widget._selection:exitMode() end
        widget:_drillBackTo(0, true)
        widget:_drillInto{ kind = "series", label = item.group.name, whole = true,
            payload = box{ name = item.group.name, author = item.group.author, books = members } }
    end)
end

-- The dashboard can fit fewer covers than the grid. Its heading opens the
-- full list, with the same bounded menu pages as Series check.
local function showArrivals(state, result, profile)
    local menus = require("lib/bookshelf_menu_host")
    local host
    local rows = require("adapters/orbitui_series_check").menuRows(result.files, function(file)
        local item = result.by_file[file]
        local group = item.group
        return { text = group.name .. "  #" .. item.book.number
                .. (group.author ~= "" and " · " .. group.author or ""),
            callback = function()
                menus.close(host)
                if state.current() and state.result == result then openSeries(state, item, profile) end
            end }
    end)
    host = menus.show{ title = _("New since last visit") .. " (" .. #result.files .. ")", item_table = rows }
end

local module
function M.module()
    if module then return module end
    module = require("engines/sui_book_grid").makeModule{
        id = ID, name = _("New since last visit"), label = _("New since last visit"),
        category = "books", default_on = false, is_book_mod = true,
        paged = true, grid = true, default_rows = 1, default_cols = 5,
        getFileList = function(ctx) return ctx._orbitui_arrivals.files end,
        labelForItem = function(_, file, ctx)
            local item = ctx._orbitui_arrivals.by_file[file]
            return item and "#" .. item.book.number
        end,
        badges = { pages = "off", series = "off", new = "locked_off" },
        progress_style = { default = "text" }, extra_menu_items_before = menu,
    }
    local build = module.build
    module.updateStats = nil
    module.build = function(w, ctx)
        local owner, pfx = ctx._screen_widget, ctx.pfx or "simpleui_hs_"
        if ctx.orbitui_dashboard_hosted and owner then owner = (getmetatable(owner) or {}).__index or owner end
        local preview = ctx.preview or not owner or owner._orbitui_dashboard_preview
        local profile = not preview and library(pfx) or nil
        local key = identity(profile)
        local state = key and visit(owner, ctx, pfx, profile, key)
        local result = state and state.result
        local widget
        if result then
            if ctx.orbitui_dashboard_hosted and #result.files > 0 then
                ctx.orbitui_heading_suffix = " (" .. #result.files .. ") ›"
                ctx._orbitui_show_arrivals = function()
                    if state.child == widget and state.current() and visible(owner) and state.result == result then
                        showArrivals(state, result, profile)
                    end
                end
            end
            local child = {}
            for k, v in pairs(ctx) do child[k] = v end
            child._orbitui_arrivals, child["_row_fps_" .. ID] = result, nil
            child.open_fn = function(file)
                if state.child == widget and state.current() and visible(owner) and result.by_file[file] then
                    openSeries(state, result.by_file[file], profile)
                end
            end
            widget = build(w, child)
        end
        if not widget then
            local text = _("Preparing series…")
            if preview then text = _("New since last visit")
            elseif not state then text = _("Choose a library folder first.")
            elseif result then
                text = result.first and _("Volumes recorded. New arrivals will appear here.")
                    or _("No new volumes since your last visit.")
            elseif state.phase ~= "idle" and state.phase ~= "loading" then
                text = _("Could not check the whole library. Long-press to refresh.")
            end
            local h = math.max(1, module.getGridHeight(ctx))
            widget = require("lib/bookshelf_clip_container"):new{ w = w, h = h,
                require("ui/widget/textboxwidget"):new{ text = text, width = w, height = h,
                    height_adjust = false, height_overflow_show_ellipsis = true, alignment = "center",
                    face = require("ui/font"):getFace("cfont", 15) } }
        end
        if not state then return widget end
        state.child = widget
        local paint, free = widget.paintTo, widget.free
        widget.paintTo = function(self, ...)
            if paint then paint(self, ...) end
            if state.child ~= self or not state.current() or not visible(owner) then return end
            if not result then start(state); return end
            -- A completed scan behind a menu, in a preview, or on a page the
            -- reader left before it painted must not consume any arrivals.
            if not result.queued then
                result.queued = true
                ui():nextTick(function()
                    if not state.current() or state.result ~= result or not visible(owner)
                            or state.epoch ~= repository().cacheEpoch() then
                        result.queued = nil
                        return
                    end
                    local ok, saved = pcall(saveSnapshot, state)
                    if not ok or not saved then
                        Context.notify(_("Could not save this visit. Check free space and try again."))
                    end
                end)
            end
        end
        widget.free = function(self, ...)
            if state.child == self then
                state.child = nil
                state.refresh = nil
                stop(state)
            end
            if free then return free(self, ...) end
        end
        return widget
    end
    return module
end

return M
