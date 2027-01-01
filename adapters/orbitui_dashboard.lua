-- Opt-in Home page. It reads the existing providers, never replaces their data.
local Model = require("core/orbitui_dashboard")
local Sources = require("adapters/orbitui_dashboard_sources")
local _ = require("core/orbitui_i18n")
local M = {
    id = Model.id, name = _("Reading dashboard"), default_on = false,
    enabled_key = "orbitui_dashboard_enabled", owns_chrome = true,
    has_covers = true, is_book_mod = true,
}

local function store() return require("infra/sui_store") end

function M.layout(pfx)
    local layout = store():readSetting((pfx or "simpleui_hs_") .. "orbitui_dashboard_layout")
    return Model.isCoverLayout(layout) and layout or "classic"
end

function M.layoutItem(refresh, pfx)
    pfx = pfx or "simpleui_hs_"
    local choices = {}
    for _i, entry in ipairs({
        { "classic", "Classic" }, { "cover_stairs", "Cover staircase" }, { "cover_row", "Straight cover row" },
    }) do
        local id = entry[1]
        choices[#choices + 1] = { text = _(entry[2]), checked_func = function() return M.layout(pfx) == id end,
            callback = function() M.setLayout(pfx, id, refresh) end }
    end
    return { text = _("Dashboard layout"), help_text = _(
        "Cover layouts bring the current and ongoing books together. Straight cover row also groups Want to read and Recently added."),
        sub_item_table = choices }
end

function M.setLayout(pfx, layout, refresh)
    if layout ~= "classic" and not Model.isCoverLayout(layout) then return end
    if M.layout(pfx) == layout then return end
    store():saveSetting((pfx or "simpleui_hs_") .. "orbitui_dashboard_layout", layout)
    if refresh then refresh() else
        require("screens/sui_homescreen").rebuildLayout({ keep_wallpaper = true })
    end
end

function M.readConfig(pfx)
    pfx = pfx or "simpleui_hs_"
    local key = pfx .. "orbitui_dashboard_config"
    local raw = store():readSetting(key)
    local legacy = store():readSetting("simpleui_orbitui_dashboard_config_ready") ~= true
        and store():readSetting(pfx .. M.enabled_key) ~= nil
    local config = Model.config(raw, legacy)
    if raw == nil then
        if pfx == "simpleui_hs_" then
            config.ongoing_style = require("adapters/orbitui_setup").initialHomeStyle()
        end
        store():saveSetting(key, config)
    end
    return config
end

-- Demand is calculated before the screen context exists. Scope this override
-- to the synchronous rebuild of the Home that owns the unsaved preview.
local building_preview
local function demandConfig(pfx)
    if building_preview and building_preview.pfx == pfx then return building_preview.config end
    return M.readConfig(pfx)
end

function M.previewReplacement(owner, pfx, target, edit, close_picker)
    if not owner or not owner._refreshImmediate or owner._parked or owner._suspended then return false end
    local key = (pfx or "simpleui_hs_") .. "orbitui_dashboard_config"
    local candidate = M.readConfig(pfx)
    local original = store():readSetting(key)
    local old = Model.module(candidate, target)
    local ok, placed = edit(candidate)
    if not ok then return false end
    local preview = { pfx = pfx, config = Model.config(candidate), id = placed or old and old.slot or target }
    function preview.finish(keep)
        if owner._orbitui_dashboard_preview ~= preview then return end
        owner._orbitui_dashboard_preview = nil
        if keep then
            if store():readSetting(key) == original then
                M.editConfig(pfx, edit, function() end)
            else
                require("core/orbitui_context").notify(_("The dashboard changed. Choose the module again."))
            end
        end
        owner:_refreshImmediate(false)
    end
    close_picker()
    owner._orbitui_dashboard_preview = preview
    local previous = building_preview
    building_preview = preview
    local built, err = pcall(owner._refreshImmediate, owner, false)
    building_preview = previous
    if not built then
        owner._orbitui_dashboard_preview = nil
        require("logger").warn("OrbitUI module preview:", err)
        owner:_refreshImmediate(false)
    end
    return built
end

local function hardcoverGoal(config, pfx)
    return config.goal == "hardcover" or config.goal == "auto"
        and store():readSetting((pfx or "simpleui_hs_") .. "hardcover") == true
end

local function needsLocalGoal(config, pfx)
    if not Model.nativeVisible(config, "goal") then return false end
    if config.goal == "bookorbit" then
        return not require("adapters/orbitui_bookorbit_stats").annualGoal()
    end
    return not hardcoverGoal(config, pfx)
end

-- Use the registry's existing per-screen demand API. A hidden card must not
-- keep statistics/the finished-books ledger alive. Native Recent rows also
-- consume ctx.recent_fps, even when hero/ongoing are hidden; retain the old
-- candidate bound for those rows rather than silently emptying their source.
M.needs = {
    recent = function(pfx)
        local config = demandConfig(pfx)
        local demand = Sources.moduleNeed(config, pfx, "recent")
        local cover = Model.isCoverLayout(M.layout(pfx))
        if Model.nativeVisible(config, "ongoing") and not cover
                or config.ongoing_style and Model.nativeVisible(config, "hero")
                or cover and not Model.slotModule(config, "hero") then return math.max(30, demand) end
        for _, id in ipairs({ "want", "new" }) do
            local source = config.sources[id]
            if Model.nativeVisible(config, id) and source.kind == "native" and source.id == "recent" then return math.max(30, demand) end
        end
        return math.max(demand, Model.nativeVisible(config, "hero") and 1 or 0)
    end,
    stats = function(pfx)
        local config = demandConfig(pfx)
        if Model.isCoverLayout(M.layout(pfx)) or Sources.moduleNeed(config, pfx, "stats") then return true end
        for _, id in ipairs(Model.stat_order) do
            if Model.nativeVisible(config, id) then return true end
        end
        return needsLocalGoal(config, pfx)
    end,
    books = function(pfx)
        local config = demandConfig(pfx)
        return Sources.moduleNeed(config, pfx, "books")
            or needsLocalGoal(config, pfx)
    end,
}
for _, kind in ipairs({ "status", "records", "year", "charts", "current_book_stats" }) do
    local need = kind
    M.needs[need] = function(pfx)
        local config = demandConfig(pfx)
        return need == "current_book_stats" and (Model.isCoverLayout(M.layout(pfx))
                or config.ongoing_style and Model.nativeVisible(config, "hero"))
            or Sources.moduleNeed(config, pfx, need)
    end
end

function M.editConfig(pfx, edit, refresh)
    local config = M.readConfig(pfx)
    if config.unsupported then return false end
    if edit(config) == false then return false end
    store():saveSetting((pfx or "simpleui_hs_") .. "orbitui_dashboard_config", Model.config(config))
    if refresh then refresh() else
        require("screens/sui_homescreen").rebuildLayout({ keep_wallpaper = true })
    end
    return true
end

local function headingKey(pfx, key)
    return (pfx or "simpleui_hs_") .. "orbitui_dashboard_heading_" .. key
end

function M.readHeadings(pfx)
    local headings = {}
    for _, card in ipairs(Model.heading_cards) do
        headings[card.key] = Model.normalizeHeading(store():readSetting(headingKey(pfx, card.key)))
    end
    return headings
end

local function headingLabel(card, pfx)
    if card.key == "want" or card.key == "new" then
        return Sources.label(M.readConfig(pfx).sources[card.key])
    end
    return _(card.label)
end

local function editHeading(card, refresh, pfx)
    local UIManager = require("ui/uimanager")
    local InputDialog = require("ui/widget/inputdialog")
    local key = headingKey(pfx, card.key)
    local dialog
    local function save(value)
        store():saveSetting(key, Model.normalizeHeading(value))
        UIManager:close(dialog)
        if refresh then refresh() else
            require("screens/sui_homescreen").rebuildLayout({ keep_wallpaper = true })
        end
    end
    dialog = InputDialog:new{
        title = _("Edit heading") .. ": " .. headingLabel(card, pfx),
        description = _("Only changes this dashboard card. Leave empty to use its automatic heading."),
        input = Model.normalizeHeading(store():readSetting(key)) or "",
        input_hint = headingLabel(card, pfx),
        buttons = {
            { { text = _("Restore default"), callback = function() save(nil) end } },
            {
                { text = _("Cancel"), id = "close", callback = function() UIManager:close(dialog) end },
                { text = _("Save"), is_enter_default = true,
                    callback = function() save(dialog:getInputText()) end },
            },
        },
    }
    UIManager:show(dialog)
    dialog:onShowKeyboard()
end

function M.headingItems(refresh, pfx)
    local items = {}
    for i, card in ipairs(Model.heading_cards) do
        local entry = card
        items[i] = {
            text_func = function()
                local value = Model.normalizeHeading(store():readSetting(headingKey(pfx, entry.key)))
                return headingLabel(entry, pfx) .. ": " .. (value or _("Automatic"))
            end,
            keep_menu_open = false,
            callback = function() editHeading(entry, refresh, pfx) end,
        }
    end
    return items
end

function M.isEnabled(pfx)
    return store():readSetting((pfx or "simpleui_hs_") .. M.enabled_key) == true
end

function M.colourMode(pfx)
    return Model.colourMode(store():readSetting((pfx or "simpleui_hs_") .. "orbitui_dashboard_colour"))
end

function M.colourItem(refresh, pfx)
    local labels = { off = "Off", accents = "Accents", tinted = "Tinted cards" }
    return { text_func = function() return _("Card colours") .. ": " .. _(labels[M.colourMode(pfx)]) end,
        help_text = _("Colours affect only this reading dashboard. Monochrome screens keep greyscale. Layout, headings and book sources are kept."),
        sub_item_table_func = function()
            local rows = {}
            for _i, mode in ipairs({ "off", "accents", "tinted" }) do
                local choice = mode
                rows[#rows + 1] = { text = _(labels[choice]), checked_func = function()
                    return M.colourMode(pfx) == choice
                end, callback = function()
                    store():saveSetting((pfx or "simpleui_hs_") .. "orbitui_dashboard_colour", choice)
                    if refresh then refresh() else
                        require("screens/sui_homescreen").rebuildLayout({ keep_wallpaper = true })
                    end
                end }
            end
            return rows
        end }
end

function M.install(registry)
    -- Snapshot old defaults before a newly enabled module can look like an upgrade.
    M.readConfig("simpleui_hs_")
    for _, screen in ipairs(store():readSetting("simpleui_custom_screens") or {}) do
        M.readConfig(screen.pfx)
    end
    if store():readSetting("simpleui_orbitui_dashboard_config_ready") ~= true then
        store():saveSetting("simpleui_orbitui_dashboard_config_ready", true)
    end
    registry.register(M)
end

function M.setHomeEnabled(enabled)
    M.readConfig("simpleui_hs_")
    local Layout = require("screens/sui_settings_window").LayoutService
    local layout = Model.withPage(Layout.load(), enabled)
    -- Also handles a page added through the native module picker.
    store():saveSetting("simpleui_hs_" .. M.enabled_key, enabled == true)
    Layout.save(layout)
    local HS = package.loaded["screens/sui_homescreen"]
    local screen = HS and HS.getInstance and HS.getInstance("hs")
    if screen then screen._current_page = 1 end
    if HS and HS.rebuildLayout then HS.rebuildLayout({ keep_wallpaper = true }) end
end

function M.menuItems(refresh, pfx, ctx_menu)
    pfx = pfx or "simpleui_hs_"
    return {
        { text = _("Show dashboard as first Home page"),
            help_text = _("Adds a separate page. Your existing Home pages and settings are kept."),
            checked_func = function() return M.isEnabled("simpleui_hs_") end,
            callback = function() M.setHomeEnabled(not M.isEnabled("simpleui_hs_")) end },
        { text = _("Dark continue-reading card"),
            checked_func = function() return store():readSetting(pfx .. "orbitui_dashboard_dark") ~= false end,
            callback = function()
                store():saveSetting(pfx .. "orbitui_dashboard_dark",
                    store():readSetting(pfx .. "orbitui_dashboard_dark") == false)
                if refresh then refresh() else
                    require("screens/sui_homescreen").rebuildLayout({ keep_wallpaper = true })
                end
            end },
        { text = _("Headings"), sub_item_table_func = function()
            return M.headingItems(refresh, pfx)
        end },
        { text = _("Cards and content"), sub_item_table_func = function()
            return require("adapters/orbitui_dashboard_settings").items(refresh, pfx, ctx_menu)
        end },
        M.colourItem(refresh, pfx),
        M.layoutItem(refresh, pfx),
        require("adapters/orbitui_dashboard_settings").presentationItem(pfx, refresh or function()
            require("screens/sui_homescreen").rebuildLayout({ keep_wallpaper = true })
        end),
    }
end

function M.getMenuItems(ctx)
    local items = M.menuItems(ctx.refresh, ctx.pfx, ctx)
    table.remove(items, 1) -- Native layout editing owns this module's membership.
    return items
end

function M.wrapWantProvider(provider)
    if provider._orbitui_dashboard_wrapped then return end
    provider._orbitui_dashboard_wrapped = true
    local original = provider.shouldAutoRefreshHome
    provider.shouldAutoRefreshHome = function(pfx, key)
        if original(pfx, key) then return true end
        if not M.isEnabled(pfx) or store():readSetting("simpleui_bookorbit_want_auto_refresh") == false then return false end
        local config = M.readConfig(pfx)
        for _, card in ipairs({ "want", "new" }) do
            if Model.nativeVisible(config, card) and Sources.usesBookOrbit(config.sources[card]) then return true end
        end
        return false
    end
end

function M.wrapChrome(chrome)
    if chrome._orbitui_dashboard_wrapped then return end
    chrome._orbitui_dashboard_wrapped = true
    local original = chrome.skipsModuleChrome
    chrome.skipsModuleChrome = function(id)
        return id == M.id or original(id)
    end
end

local function annualGoal(ctx, config, reading_log)
    local bookorbit = config.goal == "bookorbit"
    if bookorbit then
        local cached = require("adapters/orbitui_bookorbit_stats").annualGoal()
        if cached then return cached end
    end
    local stats = ctx.stats or {}
    local year_count = stats.books_year
    if reading_log and (year_count == nil or bookorbit and stats._has_books == false) then
        local Stats = require("modules/module_stats_provider")
        year_count = Stats.countFinished(Stats.getFinishedBooks(tonumber(os.date("%Y"))))
    end
    return { value = year_count or 0, target = require("infra/sui_goals").get("annual"),
        module = "reading_goals", metric = "book", source = "KOReader" }
end

function M.readGoal(ctx, config, reading_log)
    if not hardcoverGoal(config, ctx.pfx) then return annualGoal(ctx, config, reading_log) end
    local HC = require("modules/module_hardcover")
    local cached = HC._getCached()
    if not reading_log then HC.ensureFresh() end
    if cached then
        return { title = HC.getGoalTitle(cached), value = tonumber(cached.progress) or 0,
            target = tonumber(cached.goal) or 0, source = "Hardcover",
            module = "hardcover", metric = cached.metric or "book",
            start_date = cached.start_date, end_date = cached.end_date }
    end
end

local function cardStats(config, ctx)
    local stats = ctx.stats or {}
    if not config or not config.stat_sources or not next(config.stat_sources) then return stats end
    return require("adapters/orbitui_bookorbit_stats").resolve(config.stat_sources, stats)
end

function M.readData(ctx)
    local preview = ctx._screen_widget and ctx._screen_widget._orbitui_dashboard_preview
    local config = preview and preview.config or M.readConfig(ctx.pfx)
    local layout = not config.unsupported and M.layout(ctx.pfx) or "classic"
    local cover_layout = Model.isCoverLayout(layout)
    local function visible(id) return Model.nativeVisible(config, id) end
    local function read(fp)
        return require("modules/module_books_shared").getBookData(fp,
            ctx.prefetched and ctx.prefetched[fp], { skip_description = true })
    end
    local fp = ctx.current_fp or (ctx.recent_fps or {})[1]
    local want, want_error, new, new_error = {}, nil, {}, nil
    if visible("want") then want, want_error = Sources.files(config.sources.want, ctx) end
    if visible("new") then new, new_error = Sources.files(config.sources.new, ctx) end
    local hc_enabled = hardcoverGoal(config, ctx.pfx)
    local goal = visible("goal") and M.readGoal(ctx, config) or nil
    local combined = cover_layout and not Model.slotModule(config, "hero")
    local current = (combined or not cover_layout and visible("hero")) and fp and { file = fp, data = read(fp) } or nil
    local ongoing_limit = layout == "cover_row" and config.cover_row_count - (current and 1 or 0) or 3
    local show_ongoing = combined or not cover_layout and visible("ongoing")
    local featured = config.ongoing_style and (combined or not cover_layout and visible("hero")) and {} or nil
    local featured_limit = featured and config.cover_row_count - (current and 1 or 0) or 0
    local replace_current = current and (combined or featured) and not Model.isOngoing(current.data, true)
    local limit = math.max(show_ongoing and ongoing_limit or 0, featured_limit)
    local candidates = Model.ongoing(current and current.file, ctx.recent_fps, read, limit + (replace_current and 1 or 0))
    if replace_current then current = table.remove(candidates, 1) end
    local ongoing = {}
    if featured and current then featured[1] = current end
    for i, book in ipairs(candidates) do
        if show_ongoing and i <= ongoing_limit then ongoing[#ongoing + 1] = book end
        if featured and i <= featured_limit then featured[#featured + 1] = book end
    end
    local stats, stat_sources, stat_info = cardStats(config, ctx)
    return {
        current = current, ongoing = ongoing, featured = featured,
        time_left = (cover_layout or featured) and current and require("adapters/orbitui_silverfish").timeLeft(ctx, current.file, current.data) or nil,
        want = want, new = new, want_error = want_error, new_error = new_error,
        config = config, layout = layout, preview = preview,
        source_labels = { want = visible("want") and Sources.label(config.sources.want) or nil,
            new = visible("new") and Sources.label(config.sources.new) or nil },
        stats = stats, stat_sources = stat_sources, stat_info = stat_info,
        goal = goal, hardcover = hc_enabled,
        dark = store():readSetting((ctx.pfx or "simpleui_hs_") .. "orbitui_dashboard_dark") ~= false,
        colour = M.colourMode(ctx.pfx),
        headings = M.readHeadings(ctx.pfx),
    }
end

function M.showOngoing(ctx)
    local UI = require("ui/uimanager")
    local Menu = require("ui/widget/menu")
    local SH = require("modules/module_books_shared")
    local VirtualPaths = require("infra/sui_virtual_paths")
    local lfs = require("libs/libkoreader-lfs")
    local hidden = require("features/library/sui_recent_hidden").snapshot()
    local paths = {}
    for _, entry in ipairs(require("readhistory").hist or {}) do
        if type(entry) == "table" and type(entry.file) == "string" and not entry.dim
                and not hidden[entry.file] and not SH.isHiddenEntry(entry) then
            paths[#paths + 1] = entry.file
        end
    end

    local closed, index, items, seen = false, 1, {}, {}
    local menu = Menu:new{
        title = _("Also reading"),
        item_table = {{ text = _("Loading…"), select_enabled = false }},
        onMenuSelect = function(self, item)
            if item.file and ctx.open_fn and not SH.isHiddenFile(item.file) then
                UI:close(self)
                ctx.open_fn(item.file)
            end
            return true
        end,
        onCloseWidget = function(self)
            closed = true
            Menu.onCloseWidget(self)
        end,
    }
    local function step()
        if closed then return end
        local last = math.min(index + 15, #paths)
        for i = index, last do
            local path = paths[i]
            if VirtualPaths.isVirtual(path) or lfs.attributes(path, "mode") == "file" then
                local file = VirtualPaths.toVirtual(path)
                if not seen[file] and not hidden[file] then
                    seen[file] = true
                    local progress = SH.getBookData(file, nil, { progress_only = true })
                    if Model.isOngoing(progress) then
                        local book = SH.getBookData(file, nil, { skip_description = true })
                        items[#items + 1] = { file = file, text = book.title,
                            mandatory = string.format("%d %%", math.floor(Model.fraction(progress.percent) * 100 + .5)) }
                    end
                end
            end
        end
        index = last + 1
        if index <= #paths then
            UI:scheduleIn(.01, step)
        else
            if #items == 0 then items[1] = { text = _("No books in progress."), select_enabled = false } end
            menu:switchItemTable(nil, items)
        end
    end
    UI:show(menu)
    UI:nextTick(step)
end

function M.getHeight(ctx)
    local UI = require("infra/sui_core")
    local Config = require("infra/sui_config")
    local Screen = require("device").screen
    local screen = ctx and ctx._screen_widget
    local content_h = screen and screen._layout_content_h or UI.getContentHeight()
    local footer_h = Screen:scaleBySize(40)
    if screen then
        for _, footer in pairs({ screen._footer_dot, screen._footer_chevron }) do
            if footer and footer.widget then footer_h = math.max(footer_h, footer.widget:getSize().h) end
        end
    end
    local gap = Config.getModuleGapPx(M.id, ctx and ctx.pfx, UI.MOD_GAP)
    local top_gap = store():readSetting("simpleui_topbar_enabled") == false and UI.MOD_GAP or 0
    return math.max(1, content_h - footer_h - gap - top_gap - Screen:scaleBySize(8))
end

local function buildDashboard(w, ctx)
    return require("adapters/orbitui_dashboard_view").build(w, M.getHeight(ctx), ctx, M.readData(ctx))
end
function M.build(w, ctx)
    return require("core/orbitui_host").measure("dashboard", buildDashboard, w, ctx)
end

-- These callbacks replace only this module's children. Cached cover buffers
-- remain borrowed by ImageWidget, exactly as in the native Home modules.
function M.updateStats(widget, ctx, stats_only)
    local previous = widget._dashboard_data
    if not stats_only or not previous or widget._dashboard_ctx ~= ctx then
        widget:replaceContent(ctx, M.readData(ctx))
        return true
    end
    -- The screen sends this flag only when its book context was retained.
    -- Keep the article lists, metadata and the live cover/card state in that
    -- context, but recompute values that use the newly fetched statistics.
    local data = {}
    for key, value in pairs(previous) do data[key] = value end
    data.stats, data.stat_sources, data.stat_info = cardStats(data.config, ctx)
    if data.goal and not data.hardcover then data.goal = annualGoal(ctx, data.config) end
    if (Model.isCoverLayout(data.layout) or data.featured) and data.current then
        data.time_left = require("adapters/orbitui_silverfish").timeLeft(ctx, data.current.file, data.current.data)
    end
    widget:replaceContent(ctx, data)
    return true
end

function M.updateCovers(widget)
    local changed, all_done = widget:refreshCovers()
    return all_done, changed
end

return M
