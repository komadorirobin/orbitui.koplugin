package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local Model = require("core/orbitui_dashboard")

H.test("custom headings stay single-line and invalid or empty values use the default", function()
    H.eq(Model.normalizeHeading("  Min\n\t boklista  "), "Min boklista")
    H.eq(Model.normalizeHeading(" \t\r\n"), nil)
    H.eq(Model.normalizeHeading(false), nil)
    H.eq(Model.normalizeHeading({}), nil)
    H.eq(Model.heading({ want = 12 }, "want", "Default"), "Default")
    H.eq(Model.heading(false, "want", "Default"), "Default")
    H.eq(Model.heading({ want = "Mina böcker 日本語" }, "want", "Default"), "Mina böcker 日本語")
end)

H.test("dashboard insertion and removal preserve all existing pages and settings", function()
    local original = { custom = "keep", pages = {
        { id = 3, modules = { "currently", "hardcover" } },
        { id = "custom", modules = { { id = "recent", width = 50 } } },
    } }
    local added = Model.withPage(original, true)
    H.eq(#added.pages, 3); H.eq(added.pages[1].id, 4)
    H.eq(added.pages[2].modules[2], "hardcover"); H.eq(#original.pages, 2)
    H.eq(#Model.withPage(added, true).pages, 3)
    added.pages[2].modules[3] = "user_added_later"
    local removed = Model.withPage(added, false)
    H.eq(#removed.pages, 2); H.eq(removed.pages[1].modules[3], "user_added_later")
    H.eq(removed.pages[2].modules[1].width, 50); H.eq(removed.custom, "keep")
    H.eq(#added.pages, 3)
end)

H.test("only empty dashboard-owned pages are removed, never user additions", function()
    local added = Model.withPage({ pages = { { id = 1, modules = {} } } }, true)
    added.pages[1].modules[2] = "quote"
    local removed = Model.withPage(added, false)
    H.eq(#removed.pages, 2); H.eq(removed.pages[1].modules[1], "quote")
    H.eq(#removed.pages[2].modules, 0)
    H.eq(#Model.withPage({ pages = { { orbitui_dashboard_page = true, modules = { Model.id } } } }, false).pages, 1)
end)

H.test("cards stay separated and inside the body at reader and landscape sizes", function()
    for _, size in ipairs({ { 600, 730 }, { 1100, 1350 }, { 300, 400 }, { 450, 610 }, { 800, 480 } }) do
        local p = Model.plan(size[1], size[2])
        local boxes = { p.hero, p.ongoing, p.goal, p.want, p.new }
        for _, r in ipairs(p.stats) do boxes[#boxes + 1] = r end
        for i, a in ipairs(boxes) do
            assert(a.x >= 0 and a.y >= p.header_h and a.w > 0 and a.h > 0)
            assert(a.x + a.w <= p.w and a.y + a.h <= p.h)
            for j = i + 1, #boxes do
                local b = boxes[j]
                assert(a.x + a.w <= b.x or b.x + b.w <= a.x
                    or a.y + a.h <= b.y or b.y + b.h <= a.y)
            end
        end
    end
end)

local books = {
    ["/current"] = { title = "Current book", authors = "An Author", percent = .59 },
    ["/first"] = { title = "First", percent = .23 },
    ["/finished"] = { percent = .8, status = "complete" },
    ["/zero"] = { percent = 0 },
    ["/abandoned"] = { percent = .2, status = "abandoned" },
    ["/done"] = { percent = 1 },
    ["/second"] = { title = "Second", percent = .3 },
    ["/third"] = { title = "Third", percent = .05 },
    ["/fourth"] = { percent = .1 },
}
local recent = { "/current", "/finished", "/zero", "/abandoned", "/first", "/first", "/done", "/second", "/third", "/fourth" }
H.test("ongoing books are unique and genuinely in progress, excluding the hero", function()
    local result = Model.ongoing("/current", recent, function(fp) return books[fp] end, 3)
    H.eq(#result, 3); H.eq(result[1].file, "/first"); H.eq(result[3].file, "/third")
    H.eq(Model.fraction(0/0), 0); H.eq(Model.fraction(-2), 0); H.eq(Model.fraction(5), 1)
    H.eq(Model.duration(3600 + 13 * 60), "1h 13m")
    H.eq(Model.greeting(7), "Good morning"); H.eq(Model.greeting(15), "Good afternoon")
end)

local saved, fresh, refresh = {}, 0, 0
-- Existing dashboard installations retain their BookOrbit row.
saved.simpleui_hs_orbitui_dashboard_config = Model.config(nil, true)
local Store = {
    readSetting = function(_, k) return saved[k] end,
    saveSetting = function(_, k, v) saved[k] = v end,
}
package.loaded["infra/sui_store"] = Store
package.loaded["logger"] = { warn = function() end }
local dpi = 1
package.loaded["device"] = { screen = { scaleBySize = function(_, n) return math.floor(n * dpi) end } }
package.loaded["infra/sui_config"] = { getModuleGapPx = function() return 12 end }
package.loaded["infra/sui_goals"] = { get = function() return 100 end }
package.loaded["infra/sui_text"] = { formatAuthors = function(s) return s end }
local cached_goal = { progress = 201, goal = 300, metric = "book", description = "2026 goal" }
package.loaded["modules/module_hardcover"] = { _getCached = function() return cached_goal end,
    getGoalTitle = function(goal) return goal.description end,
    ensureFresh = function() fresh = fresh + 1 end }
local want_files = { "/first", "/second", "/third", "/fourth" }
package.loaded["integrations/sui_bookorbit_want"] = { getCachedFiles = function() return want_files end }
package.loaded["engines/sui_book_sources"] = { bind = function(id)
    H.eq(id, "new_books")
    return { getFileList = function() return { "/second", "/filtered", "/first" } end,
        filterItem = function(fp) return fp ~= "/filtered" end }
end }
local Widget = H.widget()
function Widget:getSize()
    return self.dimen or { w = self.width or 0, h = self.height or 0 }
end
function Widget:free()
    assert(not self.freed, "widget freed twice")
    self.freed = true
    for _, child in ipairs(self) do child:free() end
end
local covers, opened, held, settings, dirtied = {}, nil, nil, nil, 0
local missing_cover
local SH = {
    isHiddenFile = function(file) return file == "/hidden history" end,
    isHiddenEntry = function(entry) return entry.file == "/hidden history" end,
    getBookData = function(fp, _, opts)
        H.eq(opts.skip_description or opts.progress_only, true)
        return books[fp] or { title = fp, authors = "", percent = 0 }
    end,
    getBookCover = function(fp, w, h)
        if fp == missing_cover then return nil end
        local image = Widget:new{ kind = "cover", fp = fp, dimen = { w = w, h = h } }
        covers[#covers + 1] = image
        return image
    end,
    coverPlaceholder = function(title, _, w, h)
        return Widget:new{ kind = "placeholder", text = title, dimen = { w = w, h = h } }
    end,
}
package.loaded["modules/module_books_shared"] = SH
local UI = { MOD_GAP = 12, getContentHeight = function() return 800 end,
    solidBar = function(w, h, color)
        return Widget:new{ kind = "line", color = color, dimen = { w = w, h = h } }
    end,
    progressBar = function(w, pct, h, fg, bg)
        assert(w > 0 and h > 0 and pct >= 0 and pct <= 1)
        return Widget:new{ kind = "bar", pct = pct, color = fg, background = bg, dimen = { w = w, h = h } }
    end,
}
local function makeText(args)
    args.kind = "text"
    local _, glyphs = tostring(args.text):gsub("[^\128-\191]", "")
    local text_w = math.min(args.width, math.ceil(glyphs * args.face.size * .55))
    args.dimen = { w = args.max_lines and args.width or text_w,
        h = args.height or math.ceil(args.face.size * 1.2) }
    args.getBaseline = function(self) return self.face.size end
    return Widget:new(args)
end
UI.makeTextBox, UI.makeColoredText = makeText, makeText
package.loaded["infra/sui_core"] = UI
local Dashboard = require("adapters/orbitui_dashboard")
local ctx_hold_item
local ctx = { current_fp = "/current", recent_fps = recent, stats = { books_year = 79, today_pages = 65 },
    pfx = "simpleui_hs_", prefetched = {}, _screen_widget = { _layout_content_h = 800 },
    open_fn = function(fp) opened = fp end, hold_fn = function(fp, _, item) held = fp; ctx_hold_item = item end,
    open_settings_fn = function(id) settings = id end }

H.test("uses existing filtered sources and cached Hardcover goal without replacing settings", function()
    saved.simpleui_hs_hardcover = true
    local data = Dashboard.readData(ctx)
    H.eq(data.goal.value, 201); H.eq(data.goal.target, 300); H.eq(fresh, 1)
    H.eq(data.goal.module, "hardcover"); H.eq(data.want[1], "/first")
    H.eq(#data.new, 2); H.eq(data.new[2], "/first"); H.eq(#data.ongoing, 3)
    H.eq(#ctx.recent_fps, #recent); H.eq(ctx.stats.books_year, 79)
    saved.simpleui_hs_hardcover = false
    data = Dashboard.readData(ctx)
    H.eq(data.goal.value, 79); H.eq(data.goal.target, 100); H.eq(data.goal.source, "KOReader")
    H.eq(fresh, 1)
end)

H.test("missing remote cache is not substituted with misleading local goal numbers", function()
    saved.simpleui_hs_hardcover, cached_goal = true, nil
    H.eq(Dashboard.readData(ctx).goal, nil)
    saved.simpleui_hs_hardcover = false
    local data = Dashboard.readData({ recent_fps = { "/first" }, stats = {} })
    H.eq(data.current.file, "/first"); H.eq(#data.ongoing, 0)
end)

H.test("unavailable lists fail independently without hiding local reading data", function()
    local Want = package.loaded["integrations/sui_bookorbit_want"]
    local Sources = package.loaded["engines/sui_book_sources"]
    local get, bind = Want.getCachedFiles, Sources.bind
    Want.getCachedFiles = function() error("offline cache unavailable") end
    Sources.bind = function() error("database temporarily unavailable") end
    local result = Dashboard.readData(ctx)
    H.eq(result.current.file, "/current"); H.eq(#result.ongoing, 3)
    H.eq(#result.want, 0); H.eq(result.want_error, true)
    H.eq(#result.new, 0); H.eq(result.new_error, true)
    Want.getCachedFiles, Sources.bind = get, bind
end)

H.test("body height reserves the actual dock-adjusted content area, footer and top margins", function()
    H.eq(Dashboard.getHeight(ctx), 740)
    saved.simpleui_topbar_enabled = false
    H.eq(Dashboard.getHeight(ctx), 728)
    ctx._screen_widget._footer_chevron = { widget = Widget:new{ height = 70 } }
    H.eq(Dashboard.getHeight(ctx), 698)
    saved.simpleui_topbar_enabled = true
    ctx._screen_widget._footer_chevron = nil
end)

H.test("BookOrbit refresh respects opt-in and the existing automatic-refresh switch", function()
    local provider = { shouldAutoRefreshHome = function(_, key) return key == "existing" end }
    Dashboard.wrapWantProvider(provider)
    Dashboard.wrapWantProvider(provider)
    H.eq(provider.shouldAutoRefreshHome("simpleui_hs_"), false)
    saved.simpleui_hs_orbitui_dashboard_enabled = true
    H.eq(provider.shouldAutoRefreshHome("simpleui_hs_"), true)
    saved.simpleui_bookorbit_want_auto_refresh = false
    H.eq(provider.shouldAutoRefreshHome("simpleui_hs_"), false)
    H.eq(provider.shouldAutoRefreshHome("simpleui_hs_", "existing"), true)
    H.eq(provider.shouldAutoRefreshHome("simpleui_cs_private_"), false)
end)

H.test("dashboard owns its cards without presenting ineffective native frame settings", function()
    local chrome = { skipsModuleChrome = function(id) return id == "reading_stats" end }
    Dashboard.wrapChrome(chrome); Dashboard.wrapChrome(chrome)
    H.eq(chrome.skipsModuleChrome(Model.id), true)
    H.eq(chrome.skipsModuleChrome("reading_stats"), true)
    H.eq(chrome.skipsModuleChrome("currently"), false)
end)

H.test("Home switch is additive and disabling it leaves user changes untouched", function()
    saved.simpleui_layout = { pages = { { id = 1, modules = { "recent", "hardcover" } } } }
    package.loaded["screens/sui_settings_window"] = { LayoutService = {
        load = function() return saved.simpleui_layout end,
        save = function(value) saved.simpleui_layout = value end,
    } }
    package.loaded["screens/sui_homescreen"] = { getInstance = function() return ctx._screen_widget end,
        rebuildLayout = function() refresh = refresh + 1 end }
    Dashboard.setHomeEnabled(true)
    H.eq(#saved.simpleui_layout.pages, 2); H.eq(ctx._screen_widget._current_page, 1)
    saved.simpleui_layout.pages[2].modules[3] = "quote"
    Dashboard.setHomeEnabled(false)
    H.eq(#saved.simpleui_layout.pages, 1); H.eq(saved.simpleui_layout.pages[1].modules[3], "quote")
    H.eq(saved.simpleui_hs_orbitui_dashboard_enabled, false); H.eq(refresh, 2)
end)

for _, id in ipairs({ "ui/geometry", "ui/widget/container/framecontainer", "ui/widget/container/inputcontainer",
    "ui/widget/overlapgroup", "ui/gesturerange" }) do package.loaded[id] = Widget end
package.loaded["ffi/blitbuffer"] = { COLOR_BLACK = "black", COLOR_WHITE = "white", COLOR_DARK_GRAY = "#555", COLOR_GRAY_6 = "#666",
    COLOR_GRAY = "#aaa", COLOR_LIGHT_GRAY = "#ddd" }
local Font = { FORCE_SYNTHETIZED_BOLD = "FORCE_SYNTHETIZED_BOLD" }
package.loaded["ui/font"] = Font
local Fonts = { KEY_ENABLED = "simpleui_ui_font_enabled", FAMILY = "Inter 18pt" }
package.loaded["infra/sui_fonts"] = Fonts
package.loaded["ui/widget/iconwidget"] = Widget
package.loaded["features/sui_style"] = { slotIconWidget = function() end, getStyledFace = function(family, size, variant)
    local pixels = math.floor(size * dpi)
    return { size = pixels, family = family, variant = variant,
        ftsize = { getHeightAndAscender = function() return pixels end } }, variant == "bold"
end }
local shown_dialog
package.loaded["ui/uimanager"] = {
    setDirty = function() dirtied = dirtied + 1 end,
    show = function(_, dialog) shown_dialog = dialog end,
    close = function(_, dialog) dialog.closed = true end,
}
package.loaded["ui/widget/inputdialog"] = Widget:extend{
    getInputText = function(self) return self.input end,
    onShowKeyboard = function(self) self.keyboard_shown = true end,
}
local View = require("adapters/orbitui_dashboard_view")

H.test("See all lazily lists every ongoing history book and opens through Home", function()
    local ids = { "readhistory", "ui/widget/menu", "infra/sui_virtual_paths", "libs/libkoreader-lfs",
        "features/library/sui_recent_hidden" }
    local original = {}
    for _, id in ipairs(ids) do original[id] = package.loaded[id] end
    local history = { { file = "/current" }, { file = "/first" }, { file = "/first" },
        { file = "/second" }, { file = "/third", dim = true }, { file = "/fourth" },
        { file = "/abandoned" }, { file = "/finished" }, { file = "/hidden history" } }
    books["/hidden history"] = { title = "Hidden from History", percent = .4 }
    for i = 1, 34 do history[#history + 1] = { file = "/zero" .. i } end
    history[#history + 1] = { file = "/done" }
    history[#history + 1] = { file = "/fifth" }
    books["/fifth"] = { title = "An older book", percent = .41 }
    package.loaded["readhistory"] = { hist = history }
    package.loaded["ui/widget/menu"] = Widget:extend{
        onCloseWidget = function() end,
        switchItemTable = function(self, _, items) self.item_table = items end,
    }
    package.loaded["infra/sui_virtual_paths"] = { isVirtual = function() return false end,
        toVirtual = function(p) return p end }
    package.loaded["libs/libkoreader-lfs"] = { attributes = function(p) return p ~= "/fourth" and "file" end }
    package.loaded["features/library/sui_recent_hidden"] = { snapshot = function() return { ["/second"] = true } end }
    local UIManager = package.loaded["ui/uimanager"]
    local queue = {}
    UIManager.nextTick = function(_, callback) queue[#queue + 1] = callback end
    UIManager.scheduleIn = function(_, _, callback) queue[#queue + 1] = callback end

    Dashboard.showOngoing(ctx)
    local menu = shown_dialog
    H.eq(menu.item_table[1].text, "Loading…")
    for _, task in ipairs(queue) do task() end
    H.eq(#menu.item_table, 3)
    H.eq(menu.item_table[1].file, "/current")
    H.eq(menu.item_table[2].file, "/first")
    H.eq(menu.item_table[3].file, "/fifth")
    H.eq(menu.item_table[3].text, "An older book")
    H.eq(menu.item_table[3].mandatory, "41 %")
    menu:onMenuSelect(menu.item_table[3]); H.eq(opened, "/fifth"); H.eq(menu.closed, true)
    Dashboard.showOngoing(ctx)
    shown_dialog:onCloseWidget()
    queue[#queue]()
    H.eq(shown_dialog.item_table[1].text, "Loading…")

    UIManager.nextTick, UIManager.scheduleIn = nil, nil
    books["/fifth"] = nil
    books["/hidden history"] = nil
    for _, id in ipairs(ids) do package.loaded[id] = original[id] end
end)

H.test("cover staircase keeps the classic setup and puts reading time beside the goal", function()
    local key = "simpleui_hs_orbitui_dashboard_config"
    local original = saved[key]
    local classic = Model.config(original)
    local pet_id = Model.moduleId("simpleui", "orbitui_reading_silverfish")
    local extra_id = Model.moduleId("action", "search")
    classic.modules = {
        { id = pet_id, kind = "simpleui", ref = "orbitui_reading_silverfish", width = 2 },
        { id = extra_id, kind = "action", ref = "search", width = 2 },
    }
    classic.order = { pet_id, "hero", "stats", "ongoing", "goal", "want", "new", extra_id }
    classic.hidden = { hero = true, ongoing = true, reading_today = true, streak = true, week = true }
    saved[key] = classic
    local changed = 0
    local choices = Dashboard.layoutItem(function() changed = changed + 1 end, ctx.pfx).sub_item_table
    choices[2].callback()
    H.eq(Dashboard.layout(ctx.pfx), "cover_stairs")
    H.eq(Dashboard.layout("other_"), "classic")
    H.eq(Dashboard.needs.recent(ctx.pfx), 30)
    H.eq(Dashboard.needs.stats(ctx.pfx), true)
    H.eq(Dashboard.needs.current_book_stats(ctx.pfx), true)
    local result = Dashboard.readData(ctx)
    H.eq(result.current.file, "/current")
    H.eq(#result.ongoing, 3)
    H.eq(result.time_left, nil)
    local p = Model.plan(600, 730, result.config, 1, result.layout)
    H.eq(p.ladder.w, 600)
    H.eq(p.reading_today.x, 0)
    H.eq(p.goal.y, p.reading_today.y)
    H.eq(p.goal.x, p.reading_today.w + p.gap)
    H.eq(p.want.y, p.new.y)
    H.eq(p.cards[pet_id], nil)
    local overflow = Model.plan(600, 730, result.config, 2, result.layout)
    H.eq(overflow.cards.reading_today, nil)
    assert(overflow.cards[extra_id] and overflow.cards.pages_today)
    choices[1].callback()
    H.eq(Dashboard.layout(ctx.pfx), "classic")
    H.eq(changed, 2)
    H.eq(saved[key], classic)
    local p_classic = Model.plan(600, 730, Dashboard.readConfig(ctx.pfx))
    assert(p_classic.cards[pet_id] and p_classic.ladder == nil)
    saved[key] = original
end)

H.test("staircase book columns have even gaps, aligned descending covers and independent book actions", function()
    local layout_key = "simpleui_hs_orbitui_dashboard_layout"
    saved[layout_key] = "cover_stairs"
    local result = Dashboard.readData(ctx)
    saved[layout_key] = "classic"
    result.stats = { today_secs = 27 * 60 }
    result.time_left = "About 2h 37m left"
    result.goal = { value = 206, target = 300, metric = "book", source = "Hardcover" }
    local book_title, book_author = "A long title\nthat spans two lines\nand keeps going", "The Author"
    result.current = { file = result.current.file, data = { title = book_title, authors = book_author, percent = .57 } }
    result.headings.hero, result.headings.ongoing = "Current heading fixture", "Ongoing heading fixture"
    local Silverfish = require("adapters/orbitui_silverfish")
    local snapshot, spriteWidget = Silverfish.snapshot, Silverfish.spriteWidget
    Silverfish.snapshot = function()
        return { name = "Franz", stage = "Ash Cat · Kitten", days = 3, finished = 0, generation = 1 }
    end
    Silverfish.spriteWidget = function(_, w, h)
        return Widget:new{ kind = "pet", dimen = { w = w, h = h } }
    end
    for _i, viewport in ipairs({ { 600, 730 }, { 300, 400 }, { 800, 480 }, { 1264, 1400 } }) do
        local current = View.build(viewport[1], viewport[2], ctx, result)
        current.dimen.x, current.dimen.y = 0, 0
        local p = current._plan
        local bottom, previous_h, count, time_shown = nil, math.huge, 0, false
        local previous_right, smallest_gap, largest_gap = nil, math.huge, 0
        local remaining, pet_stats, goal_source, current_title, current_author, percent_y
        local date = current[1][2]
        H.eq(date.fgcolor, "black")
        H.eq(date.face.size, math.floor(math.max(7, 16 * p.scale)))
        assert(date.overlap_offset[2] + date:getSize().h <= p.ladder.y)
        for _, child in ipairs(current[1]) do
            local x, y = child.overlap_offset[1], child.overlap_offset[2]
            local size = child:getSize()
            assert(child.text ~= result.headings.hero and child.text ~= result.headings.ongoing)
            assert(x >= 0 and y >= 0 and x + size.w <= p.w and y + size.h <= p.h, child.text or child.kind)
            if child.kind == "cover" and y < p.ladder.y + p.ladder.h then
                if count == 0 and viewport[1] == 1264 then H.eq(y, p.ladder.y + p.pad) end
                assert(size.h < previous_h)
                bottom = bottom or y + size.h
                H.eq(y + size.h, bottom)
                if previous_right then
                    local gap = x - previous_right
                    smallest_gap, largest_gap = math.min(smallest_gap, gap), math.max(largest_gap, gap)
                end
                previous_right = x + size.w
                previous_h, count = size.h, count + 1
            end
            if child.text == "27 min" then time_shown = true end
            if child.text == result.time_left then remaining = child end
            if child.text == "Days: 3 · Books: 0 · Gen: 1" then pet_stats = child end
            if child.text == result.goal.source then goal_source = child end
            if child.text == book_title then current_title = child end
            if child.text == book_author then current_author = child end
            if child.text and child.text:match("^%d+ %%$") then
                percent_y = percent_y or y
                H.eq(y, percent_y)
            end
        end
        H.eq(count, 4)
        assert(smallest_gap > 0 and largest_gap - smallest_gap <= 1)
        assert(time_shown)
        H.eq(current_title.max_lines, 2)
        H.eq(current_title.height_adjust, true)
        H.eq(current_title.height_overflow_show_ellipsis, true)
        H.eq(current_author.fgcolor, "black")
        H.eq(current_author.face.size, math.floor(math.max(7, 14 * p.scale)))
        assert(current_title.overlap_offset[2] + current_title:getSize().h < current_author.overlap_offset[2])
        assert(current_author.overlap_offset[2] + current_author:getSize().h < percent_y)
        for _, label in ipairs({ assert(remaining), assert(pet_stats) }) do
            H.eq(label.fgcolor, "black")
            assert(label.overlap_offset[2] + label:getSize().h <= p.ladder.y + p.ladder.h)
        end
        assert(remaining.overlap_offset[1] + remaining:getSize().w < pet_stats.overlap_offset[1])
        if goal_source then
            H.eq(goal_source.fgcolor, "black")
            H.eq(goal_source.face.size, math.floor(math.max(7, 13 * p.scale)))
            assert(goal_source.overlap_offset[2] + goal_source:getSize().h <= p.goal.y + p.goal.h)
        else
            assert(viewport[1] < 600 or viewport[2] < 600)
        end
        for _, slot in ipairs(current._cover_slots) do
            if slot.area.y < p.ladder.y + p.ladder.h then
                local pos = { pos = { x = slot.area.x + 1, y = slot.area.y + 1 } }
                assert(current:onDashboardTap(nil, pos))
                H.eq(opened, slot.file)
                assert(current:onDashboardHold(nil, pos))
                assert(current:onDashboardHoldRelease())
                H.eq(held, slot.file)
            end
        end
        current:free()
    end
    Silverfish.snapshot, Silverfish.spriteWidget = snapshot, spriteWidget
end)

H.test("dated BookOrbit values keep their own line instead of today's charts in every dashboard layout", function()
    local ui = package.loaded["ui/uimanager"]
    ui.nextTick, ui.scheduleIn, ui.unschedule = function() end, function() end, function() end
    local d = Dashboard.readData(ctx)
    d.stats = { today_secs = 900, week_secs = 7200, streak = 11, streak_week = { 1, 2, 3, 4, 5, 6, 7 } }
    d.stat_sources = { reading_today = "bookorbit", streak = "bookorbit", week = "bookorbit" }
    d.stat_info = { as_of = "2026-12-31" }
    for _, layout in ipairs({ "classic", "cover_row", "cover_stairs" }) do
        d.layout = layout
        for _, viewport in ipairs({ { 600, 730 }, { 300, 400 }, { 800, 480 }, { 1264, 1400 } }) do
            local current = View.build(viewport[1], viewport[2], { _screen_widget = {} }, d)
            local p, notes = current._plan, 0
            for key in pairs(d.stat_sources) do
                local area = p.cards[key]
                if area then
                    local note, bottom = nil, 0
                    for _, child in ipairs(current[1]) do
                        local x, y = child.overlap_offset[1], child.overlap_offset[2]
                        if child.kind == "text" and x == area.x + p.pad and y >= area.y and y < area.y + area.h then
                            if child.text == "As of 2026-12-31" or child.text == "2026-12-31" then
                                note = child; notes = notes + 1
                            else bottom = math.max(bottom, y + child:getSize().h) end
                        end
                    end
                    assert(note and note.overlap_offset[2] >= bottom, layout .. " " .. key .. " " .. viewport[1])
                    assert(note.overlap_offset[2] + note:getSize().h <= area.y + area.h)
                end
            end
            assert(notes > 0)
            current:free()
        end
    end
    ui.nextTick, ui.scheduleIn, ui.unschedule = nil, nil, nil
end)

H.test("straight cover row keeps the last title below time and frames both cover stacks", function()
    local layout_key = "simpleui_hs_orbitui_dashboard_layout"
    local previous = saved[layout_key]
    local choices = Dashboard.layoutItem(function() end, ctx.pfx).sub_item_table
    choices[3].callback()
    assert(choices[3].checked_func())
    H.eq(Dashboard.layout(ctx.pfx), "cover_row")
    H.eq(Dashboard.needs.current_book_stats(ctx.pfx), true)
    local data = Dashboard.readData(ctx)
    saved[layout_key] = previous
    data.stats = { today_secs = 5 * 60, streak = 4, week_secs = 3 * 3600 + 40 * 60 }
    data.config.hidden.streak, data.config.hidden.week = true, true
    data.time_left = "About 2h 37m left"
    data.current.data = { title = "A long title\nacross two lines", authors = "The Author", percent = .57 }
    data.want = { "/want/1", "/want/2", "/want/3", "/want/4" }
    data.new = { "/new/1", "/new/2", "/new/3", "/new/4" }
    data.source_labels = { want = "Want to read", new = "Recently added" }
    local Silverfish = require("adapters/orbitui_silverfish")
    local snapshot, spriteWidget, openPet = Silverfish.snapshot, Silverfish.spriteWidget, Silverfish.openPet
    local pet_opened = false
    Silverfish.snapshot = function()
        return { name = "Franz", stage = "Ash Cat · Kitten", days = 3, finished = 0, generation = 1 }
    end
    Silverfish.spriteWidget = function(_, w, h)
        return Widget:new{ kind = "pet", dimen = { w = w, h = h } }
    end
    Silverfish.openPet = function() pet_opened = true end
    for _, viewport in ipairs({ { 600, 730 }, { 300, 400 }, { 800, 480 }, { 1264, 1400 } }) do
        local local_ctx = { _screen_widget = {}, open_fn = ctx.open_fn, hold_fn = ctx.hold_fn }
        local current = View.build(viewport[1], viewport[2], local_ctx, data)
        current.dimen.x, current.dimen.y = 0, 0
        local p, labels, percentages = current._plan, {}, 0
        local covers, frames = {}, {}
        local add, search, greeting, date, pet_sprite, divider
        assert(p.ladder.y + p.ladder.h < p.want.y)
        assert(p.want.y + p.want.h < p.streak.y)
        H.eq(p.want.y, p.new.y)
        H.eq(p.want.x + p.want.w + p.gap, p.new.x)
        H.eq(p.reading_today, nil)
        H.eq(p.streak.y, p.goal.y)
        H.eq(p.week.y, p.goal.y)
        H.eq(p.streak.w + p.gap, p.week.x)
        H.eq(p.week.x + p.week.w + p.gap, p.goal.x)
        H.eq(p.goal.x + p.goal.w, p.w)
        for _, child in ipairs(current[1]) do
            local x, y = child.overlap_offset[1], child.overlap_offset[2]
            local size = child:getSize()
            assert(x >= 0 and y >= 0 and x + size.w <= p.w and y + size.h <= p.h, child.text or child.kind)
            if child.text then
                labels[child.text] = child
                if child.text:match("^%d+ %%$") then percentages = percentages + 1 end
            end
            if child.kind == "line" and y < p.header_h and size.h > size.w then add = child end
            if child.icon == "appbar.search" then search = child end
            if child.kind == "pet" then pet_sprite = child end
            if child.text and y == 0 then greeting = child end
            if child.text and y == math.floor(30 * p.scale) then date = child end
            if child.kind == "line" and size.w == p.ladder.w - 2 * p.pad then divider = child end
            if child.bordersize then
                H.eq(child.color, "#555")
                H.eq(child.bordersize, math.max(1, math.floor(p.scale * 2)))
                frames[x .. "," .. y] = size.w
            end
        end
        for _, slot in ipairs(current._cover_slots) do covers[slot.file] = slot.area end
        H.eq(percentages, 4)
        local see_all = assert(labels["See all ›"])
        local see_x, see_y = see_all.overlap_offset[1], see_all.overlap_offset[2]
        H.eq(see_x + see_all:getSize().w, p.ladder.x + p.ladder.w - p.pad)
        assert(see_y + see_all:getSize().h < covers["/current"].y)
        local show, received = Dashboard.showOngoing, nil
        Dashboard.showOngoing = function(home_ctx) received = home_ctx end
        assert(current:onDashboardTap(nil, { pos = { x = see_x + 1, y = see_y + 1 } }))
        Dashboard.showOngoing = show
        H.eq(received, local_ctx)
        for _, area in ipairs({ p.ladder, p.want, p.new, p.streak, p.week, p.goal }) do
            H.eq(frames[area.x .. "," .. area.y], area.w)
        end
        H.eq(divider.color, "#555")
        H.eq(divider:getSize().h, math.max(1, math.floor(p.scale * 1.5)))
        local divide_y = divider.overlap_offset[2]
        local percent = labels["57 %"]
        assert(percent.overlap_offset[2] + percent:getSize().h <= divide_y)
        assert(divide_y + divider:getSize().h <= labels[data.time_left].overlap_offset[2])
        assert(labels["Reading streak"] and labels["4"] and labels["This week"] and labels["3 h 40 min"])
        local unit, amount = assert(labels.days), labels["4"]
        H.eq(unit.fgcolor, "black")
        H.eq(unit.overlap_offset[2] + unit:getBaseline(), amount.overlap_offset[2] + amount:getBaseline())
        H.eq(labels["Reading today"], nil)
        H.eq(labels[data.current.data.authors], nil)
        for _, book in ipairs(data.ongoing) do H.eq(labels[book.data.title], nil) end
        local time, title = assert(labels[data.time_left]), assert(labels[data.current.data.title])
        H.eq(labels.Search, nil)
        assert(search, "missing native search icon")
        assert(add, "missing vertical stroke of the add icon")
        local function centerY(label) return label.overlap_offset[2] + label:getSize().h / 2 end
        assert(math.abs(centerY(search) - centerY(add)) <= 0.5)
        H.eq(search:getSize().w, math.floor(24 * p.scale))
        H.eq(search.alpha, true)
        H.eq(add:getSize().h, math.floor(16 * p.scale))
        H.eq(title.face.family, Fonts.FAMILY)
        H.eq(time.face.variant, "regular")
        H.eq(time.bold, Font.FORCE_SYNTHETIZED_BOLD)
        H.eq(title.face.variant, "bold")
        H.eq(title.max_lines, 2)
        assert(time.overlap_offset[2] + time:getSize().h <= title.overlap_offset[2])
        assert(title.overlap_offset[2] + title:getSize().h <= p.ladder.y + p.ladder.h)
        local first, previous_cover = covers["/current"], covers["/current"]
        H.eq(greeting.overlap_offset[1], first.x)
        H.eq(date.overlap_offset[1], first.x)
        local name, stage, metrics = labels.Franz, labels["Ash Cat · Kitten"], labels["Days: 3 · Books: 0 · Gen: 1"]
        local inner_bottom = p.ladder.y + p.ladder.h - p.pad
        local function bottom(child) return child.overlap_offset[2] + child:getSize().h end
        assert(bottom(name) <= stage.overlap_offset[2] and bottom(stage) <= metrics.overlap_offset[2])
        H.eq(bottom(metrics), inner_bottom)
        H.eq(pet_sprite.overlap_offset[2], name.overlap_offset[2])
        H.eq(bottom(pet_sprite), inner_bottom)
        assert(pet_sprite:getSize().w > math.floor(31 * p.scale))
        assert(title.overlap_offset[1] + title:getSize().w < name.overlap_offset[1])
        for _, book in ipairs(data.ongoing) do
            local next_cover = assert(covers[book.file])
            H.eq(next_cover.h, first.h)
            H.eq(next_cover.w, first.w)
            H.eq(next_cover.y, first.y)
            local gap = next_cover.x - previous_cover.x - first.w
            assert(math.abs(gap - (p.w - 2 * p.pad - 4 * first.w) / 3) < 1)
            previous_cover = next_cover
        end
        local want, behind = covers["/want/1"], covers["/want/2"]
        assert(want.x < behind.x and behind.x < want.x + want.w)
        H.eq(want.y + want.h, behind.y + behind.h)
        for _, shelf in ipairs({ "want", "new" }) do
            local area, first_cover = p[shelf], covers["/" .. shelf .. "/1"]
            local heading = labels[data.source_labels[shelf]]
            H.eq(first_cover.h, math.floor(first_cover.w * 3 / 2))
            assert(first_cover.y >= area.y + p.pad)
            assert(first_cover.y + first_cover.h < heading.overlap_offset[2])
            assert(bottom(heading) < area.y + area.h)
        end
        local shared = { pos = { x = behind.x, y = behind.y + 1 } }
        assert(current:onDashboardTap(nil, shared))
        H.eq(opened, "/want/1")
        assert(current:onDashboardHold(nil, shared))
        assert(current:onDashboardHoldRelease())
        H.eq(held, "/want/1")
        assert(current:onDashboardTap(nil, { pos = { x = title.overlap_offset[1], y = title.overlap_offset[2] } }))
        H.eq(opened, data.current.file)
        pet_opened = false
        assert(current:onDashboardTap(nil, { pos = { x = name.overlap_offset[1], y = name.overlap_offset[2] } }))
        assert(pet_opened)
        assert(current:onSwipe(nil, { direction = "west", pos = { x = want.x, y = want.y } }))
        H.eq(local_ctx._screen_widget._orbitui_dashboard_pages.want, 2)
        H.eq(local_ctx._screen_widget._orbitui_dashboard_pages.new, 1)
        local first_want, first_new
        for _, slot in ipairs(current._cover_slots) do
            if slot.file:match("^/want/") then first_want = slot.file end
            if slot.file:match("^/new/") then first_new = slot.file end
        end
        H.eq(first_want, "/want/4")
        H.eq(first_new, "/new/1")
        current:free()
    end
    local overflow = Model.plan(600, 730, data.config, 2, data.layout)
    H.eq(overflow.page, 2)
    assert(overflow.cards.pages_today)
    for _, key in ipairs({ "reading_today", "streak", "week" }) do H.eq(overflow.cards[key], nil) end
    local custom_font_setting = saved[Fonts.KEY_ENABLED]
    saved[Fonts.KEY_ENABLED] = true
    local custom = View.build(600, 730, ctx, data)
    H.eq(custom[1][1].face.family, nil)
    custom:free()
    saved[Fonts.KEY_ENABLED] = custom_font_setting
    Silverfish.snapshot, Silverfish.spriteWidget, Silverfish.openPet = snapshot, spriteWidget, openPet
end)

H.test("straight row honors one or five books and fits single-line title captions", function()
    local layout_key, config_key = ctx.pfx .. "orbitui_dashboard_layout", ctx.pfx .. "orbitui_dashboard_config"
    local layout, config = saved[layout_key], saved[config_key]
    saved[layout_key], saved[config_key] = "cover_row", Model.config(config)
    saved[config_key].cover_row_count = 1
    H.eq(#Dashboard.readData(ctx).ongoing, 0)
    saved[config_key].cover_row_count, saved[config_key].cover_row_caption = 5, "title"
    local data = Dashboard.readData(ctx)
    H.eq(#data.ongoing, 4)
    H.eq(data.ongoing[4].file, "/fourth")
    data.ongoing[4].data = { title = "The very long title\nthat has to fit under the fifth cover", percent = .1 }
    local view = View.build(300, 400, ctx, data)
    local covers, fifth_label = {}, nil
    for _, slot in ipairs(view._cover_slots) do
        if slot.area.y < view._plan.ladder.y + view._plan.ladder.h then covers[#covers + 1] = slot.area end
    end
    H.eq(#covers, 5)
    for _, child in ipairs(view[1]) do
        assert(not (child.text and child.text:match("^%d+ %%$")))
        if child.text == "The very long title that has to fit under the fifth cover" then fifth_label = child end
    end
    assert(fifth_label)
    H.eq(fifth_label.max_width, covers[5].w)
    H.eq(fifth_label.overlap_offset[1], covers[5].x)
    assert(covers[5].x + covers[5].w <= view._plan.w)
    view:free()
    saved[layout_key], saved[config_key] = layout, config
end)

H.test("ongoing presentations replace a finished lead and keep the classic last-opened card", function()
    local pfx = "series_home_"
    local feed = setmetatable({ current_fp = "/finished", pfx = pfx }, { __index = ctx })
    local config = Model.config(nil)
    saved[pfx .. "orbitui_dashboard_config"] = config
    for _, layout in ipairs({ "classic", "cover_row", "cover_stairs" }) do
        saved[pfx .. "orbitui_dashboard_layout"] = layout
        for _, style in ipairs({ false, "focus", "fan" }) do
            config.ongoing_style = style or nil
            feed.recent_fps = { "/finished", "/zero", "/abandoned", "/first", "/first", "/done", "/second", "/third", "/fourth" }
            local data = Dashboard.readData(feed)
            if layout == "classic" and not style then
                H.eq(data.current.file, "/finished")
            else
                H.eq(data.current.file, "/first")
                H.eq(data.ongoing[1].file, "/second")
                if style then H.eq(#data.featured, 4); H.eq(data.featured[4].file, "/fourth") end
                feed.recent_fps = { "/finished", "/done", "/abandoned" }
                H.eq(Dashboard.readData(feed).current, nil)
            end
        end
    end
    feed.current_fp = "/zero"
    H.eq(Dashboard.readData(feed).current.file, "/zero")
end)

H.test("ongoing display picker, selection and opening stay local to the book card", function()
    local config_key, layout_key = ctx.pfx .. "orbitui_dashboard_config", ctx.pfx .. "orbitui_dashboard_layout"
    local original, layout = saved[config_key], saved[layout_key]
    saved[config_key], saved[layout_key] = Model.config(original), "cover_row"
    saved[config_key].cover_row_count = 5
    local old_widget, old_dialog = package.loaded["ui/widget/widget"], package.loaded["ui/widget/buttondialog"]
    package.loaded["ui/widget/widget"], package.loaded["ui/widget/buttondialog"] = Widget, Widget
    local picker = require("adapters/orbitui_dashboard_settings").presentationItem(ctx.pfx, function() end)
    for i, style in ipairs({ "focus", "fan" }) do
        picker.callback()
        assert(shown_dialog.modal and shown_dialog.sui_native)
        shown_dialog.buttons[i + 1][1].callback()
        H.eq(saved[config_key].ongoing_style, style)
        H.eq(saved[layout_key], "cover_row")
        local data = Dashboard.readData(ctx)
        H.eq(#data.featured, 5)
        local view = View.build(600, 730, ctx, data)
        view.dimen.x, view.dimen.y = 0, 0
        local area = view._plan.ladder
        local function tap(target)
            view:onDashboardTap(nil, { pos = { x = target.x + math.floor(target.w / 2),
                y = target.y + math.floor(target.h / 2) } })
        end
        local prior_open = opened
        if style == "focus" then
            local thumb
            for _, target in ipairs(view._actions) do
                if target.row_card == "featured_books" and target.hold and target.h > target.w
                        and target.w < area.w / 6 then thumb = target; break end
            end
            assert(thumb, "thumbnail"); tap(thumb)
        else
            local art = view._swipe_areas[1]
            H.eq(view:onSwipe(nil, { direction = "west", pos = { x = art.x + art.w / 2, y = art.y + art.h / 2 } }), true)
        end
        H.eq(view._focus_file, "/first")
        H.eq(opened, prior_open)
        local read
        for _, target in ipairs(view._actions) do
            if target.row_card == "featured_books" and target.hold and target.w > target.h * 2 then
                if target.w > area.w / 10 then read = target; break end
            end
        end
        assert(read, "read button"); tap(read); H.eq(opened, "/first")
        view:replaceContent(ctx, data); H.eq(view._focus_file, "/first")
        view:free()
    end
    picker.callback(); shown_dialog.buttons[1][1].callback()
    H.eq(saved[config_key].ongoing_style, nil); H.eq(saved[config_key].cover_row_count, 5)
    saved[config_key], saved[layout_key] = original, layout
    package.loaded["ui/widget/widget"], package.loaded["ui/widget/buttondialog"] = old_widget, old_dialog
end)

H.test("focus and fan show the straight row's pet stats and open Silverfish from the numbers", function()
    local Silverfish = require("adapters/orbitui_silverfish")
    local snapshot, sprite, open = Silverfish.snapshot, Silverfish.spriteWidget, Silverfish.openPet
    local pet = { name = "Franz", stage = "Ash Cat · Kitten", days = 28, finished = 0, generation = 2 }
    local opened_pet
    Silverfish.snapshot = function() return pet end
    Silverfish.spriteWidget = function(_, w, h) return Widget:new{ dimen = { w = w, h = h } } end
    Silverfish.openPet = function(value) opened_pet = value end
    local data = Dashboard.readData(ctx)
    data.layout, data.featured = "cover_row", { data.current }
    for _, style in ipairs({ "focus", "fan" }) do
        data.config.ongoing_style = style
        for _, name in ipairs({ "Franz", string.rep("Long name ", 24) }) do
            pet.name = name
            local view = View.build(600, 730, ctx, data)
            view.dimen.x, view.dimen.y = 0, 0
            local label, stats
            for _, group in ipairs(view[1]) do
                for _, child in ipairs(group) do
                    if child.text == name .. "   " .. pet.stage then label = child end
                    if child.text == "Days: 28 · Books: 0 · Gen: 2" then stats = child end
                end
            end
            assert(label and stats)
            local x, y = stats.overlap_offset[1], stats.overlap_offset[2]
            if name == "Franz" then
                assert(label.overlap_offset[1] + label:getSize().w < x)
                H.eq(x + stats:getSize().w, view._plan.ladder.x + view._plan.ladder.w - view._plan.pad)
            else
                assert(label.overlap_offset[2] + label:getSize().h <= y)
                H.eq(x, label.overlap_offset[1])
            end
            assert(y + stats:getSize().h <= view._plan.ladder.y + view._plan.ladder.h - view._plan.pad)
            opened_pet = nil
            assert(view:onDashboardTap(nil, { pos = { x = x + 1, y = y + 1 } }))
            H.eq(opened_pet, pet)
            view:free()
        end
    end
    Silverfish.snapshot, Silverfish.spriteWidget, Silverfish.openPet = snapshot, sprite, open
end)

H.test("the cover fan groups the byline with one- and two-line titles above the reading controls", function()
    local data = Dashboard.readData(ctx)
    local book = { file = "/current", data = { authors = "Karl Ove Knausgård", percent = .74 } }
    data.layout, data.config.ongoing_style = "cover_row", "fan"
    data.current, data.featured, data.time_left = book, { book }, nil
    for lines, title in ipairs({ "Underjordisk", "The Book of Disquiet by Fernando Pessoa" }) do
        book.data.title = title
        local view = View.build(1264, 1400, ctx, data)
        local labels = {}
        for _, group in ipairs(view[1]) do
            for _, child in ipairs(group) do
                if child.text then labels[child.text] = child end
            end
        end
        local heading, author, progress = labels[title], labels[book.data.authors], labels["74% read"]
        H.eq(heading.max_lines, lines)
        H.eq(author.face.variant, "italic")
        H.eq(author.fgcolor, "#666")
        H.eq(author.overlap_offset[1], heading.overlap_offset[1])
        H.eq(progress.overlap_offset[1], heading.overlap_offset[1])
        local byline_gap = author.overlap_offset[2] - heading.overlap_offset[2] - heading:getSize().h
        local progress_gap = progress.overlap_offset[2] - author.overlap_offset[2] - author:getSize().h
        assert(byline_gap >= 0 and progress_gap > byline_gap + math.floor(6 * view._plan.scale))
        view:free()
    end
end)

H.test("both card styles fit empty and populated dashboards without changing other card positions", function()
    local old = package.loaded["ui/widget/widget"]
    package.loaded["ui/widget/widget"] = Widget
    for _, layout in ipairs({ "classic", "cover_stairs", "cover_row" }) do
        for _, style in ipairs({ "focus", "fan" }) do
            local data = Dashboard.readData(ctx)
            data.layout, data.config.ongoing_style = layout, style
            for _, count in ipairs({ 0, 1, 3, 5 }) do
                data.featured = {}
                for i = 1, count do
                    data.featured[i] = { file = "/" .. i, data = { title = "Book " .. i, percent = .32 } }
                end
                for _, size in ipairs({ { 300, 400 }, { 600, 730 }, { 800, 480 } }) do
                    local view = View.build(size[1], size[2], ctx, data)
                    local card = view._plan.ladder or view._plan.hero
                    for _, a in ipairs(view._actions) do
                        if a.row_card == "featured_books" then
                            assert(a.x >= card.x and a.y >= card.y and a.x + a.w <= card.x + card.w
                                and a.y + a.h <= card.y + card.h, layout .. " " .. style)
                        end
                    end
                    view:free()
                end
            end
        end
    end
    package.loaded["ui/widget/widget"] = old
end)

H.test("wide focus cards use the right edge and fan jackets stay gently tilted and selectable", function()
    local display = require("adapters/orbitui_ongoing_display")
    local card = { x = 10, y = 20, w = 640, h = 280 }
    local covers, layers, art, rules
    local cover_widths = {}
    local function ignore() end
    local v = {
        pad = 10, px = math.floor, line = function(size) return math.ceil(size * 1.3) end,
        textWidth = function(value, size) return #value * size / 2 end,
        text = function()
            return { overlap_offset = {}, getSize = function() return { w = 50 } end }
        end,
        cover = function(file, raw, bounds)
            cover_widths[file] = raw.w
            covers[file] = bounds
            layers[#layers + 1] = file
        end,
        swipe = function(area) art = area end,
        rule = function(_, y) rules[#rules + 1] = y end,
        pet = { name = "Pet", stage = "Kitten", generation = 1 }, sprite = ignore, openPet = ignore,
        bar = ignore, action = ignore, bookAction = ignore, button = ignore,
    }
    local data = { featured = {}, config = {} }
    for i = 1, 5 do
        local file = tostring(i)
        data.featured[i] = { file = file, data = { title = file, percent = .1 } }
        if i >= 2 then
            for _, selected in ipairs({ "1", file }) do
                covers, layers, rules = {}, {}, {}
                data.config.ongoing_style = "focus"
                display.draw(v, card, data, selected, ignore)
                local main = covers[selected]
                local rightmost = 0
                for name, cover in pairs(covers) do
                    if name ~= selected then
                        assert(cover.x > card.x + card.w / 2)
                        assert(cover.w > main.w * .35)
                        rightmost = math.max(rightmost, cover.x + cover.w)
                    end
                end
                assert(rightmost >= card.x + card.w - 2*v.pad)

                covers, layers, rules = {}, {}, {}
                data.config.ongoing_style = "fan"
                display.draw(v, card, data, selected, ignore)
                H.eq(#layers, i)
                H.eq(layers[i], selected)
                local front = covers[selected]
                local last_w, tiers = 0, 0
                for _, name in ipairs(layers) do
                    local w = cover_widths[name]
                    assert(w >= last_w, "paint smaller covers behind larger ones")
                    if w > last_w then tiers = tiers + 1 end
                    if name ~= selected then assert(w < front.w, "selected jacket must be largest") end
                    last_w = w
                end
                H.eq(tiers, math.floor(i / 2) + 1)
                local left, right = math.huge, -math.huge
                for name, b in pairs(covers) do
                    assert(b.y > rules[1] and b.y + b.h < rules[2], "allow clearance at header and footer")
                    assert(b.w <= cover_widths[name] * 1.4 + 2, "limit the lean of the outer jackets")
                    left, right = math.min(left, b.x), math.max(right, b.x + b.w)
                end
                assert(math.abs((left + right) - (2*art.x + art.w)) <= 4)
                local function visibleAt(fraction)
                    local y = front.y + math.floor(front.h * fraction)
                    local lo, hi, widths = math.huge, -math.huge, {}
                    for x = left, right - 1 do
                        for layer = #layers, 1, -1 do
                            local file = layers[layer]
                            local b = covers[file]
                            local dx, dy = x - b.x, y - b.y
                            if dx >= 0 and dy >= 0 and dx < b.w and dy < b.h
                                    and (not b.contains or b.contains(dx, dy)) then
                                widths[file] = (widths[file] or 0) + 1
                                lo, hi = math.min(lo, x), math.max(hi, x)
                                break
                            end
                        end
                    end
                    return hi - lo, widths
                end
                local midspan, visible = visibleAt(.5)
                local painted = 0
                for _, file in ipairs(layers) do
                    assert((visible[file] or 0) >= front.w / 3, "leave a tappable strip of every jacket")
                    painted = painted + visible[file]
                end
                H.eq(painted, midspan + 1, "keep all jackets overlapping across the middle")
                -- Compare rows that cross the shorter side jackets.
                assert(visibleAt(.45) > visibleAt(.94) + front.w * .1,
                    "jackets still spread near the top and converge at the base")
            end
        end
    end
end)

H.test("closing a dashboard layout change rebuilds the data context", function()
    local window = package.loaded["screens/sui_settings_window"]
    local old_window_show, old_engine = window.show, package.loaded["engines/sui_window"]
    local close, rows, repaint = nil, nil, 0
    window.show = function(_, on_close, screens)
        close = on_close
        rows = screens[1].params.items_func{ repaint = function() repaint = repaint + 1 end }
    end
    package.loaded["engines/sui_window"] = { makeCtxMenu = function() return {} end }
    local rebuilt, cached = 0, 0
    local local_ctx = { pfx = ctx.pfx, refresh_fn = function() cached = cached + 1 end,
        _screen_widget = { _refreshImmediate = function(_, keep_cache)
            H.eq(keep_cache, false)
            rebuilt = rebuilt + 1
        end } }
    local current = View.build(600, 730, local_ctx, Dashboard.readData(ctx))
    current:editModules()
    rows[1].sub_item_table[2].callback()
    H.eq(repaint, 1)
    H.eq(rebuilt, 0)
    close()
    H.eq(rebuilt, 1)
    H.eq(cached, 0)
    current:editModules()
    rows[1].sub_item_table[1].callback()
    rows[1].sub_item_table[2].callback()
    close()
    H.eq(rebuilt, 1)
    H.eq(cached, 1)
    Dashboard.setLayout(ctx.pfx, "classic", function() end)
    current:free()
    window.show, package.loaded["engines/sui_window"] = old_window_show, old_engine
end)

local data = Dashboard.readData(ctx)
local widget

H.test("a cold missing cover gets a clickable placeholder and is replaced when ready", function()
    missing_cover = "/current"
    local cold = View.build(600, 730, ctx, data)
    local slot = cold._cover_slots[1]
    local placeholder = cold[1][slot.index]
    H.eq(placeholder.kind, "placeholder")
    missing_cover = nil
    H.eq(Dashboard.updateCovers(cold), true)
    H.eq(placeholder.freed, true); H.eq(cold[1][slot.index].fp, "/current")
    cold:free()
end)

H.test("native dashboard tree stays bounded and uses real cover widgets", function()
    for _, density in ipairs({ 1, 1.5, 2 }) do
    dpi = density
    for _, size in ipairs({ { 600, 730 }, { 1100, 1350 }, { 300, 400 }, { 450, 610 }, { 800, 480 } }) do
        local current = View.build(size[1], size[2], ctx, data)
        local plan = Model.plan(size[1], size[2])
        local cards = { plan.hero, plan.ongoing, plan.goal, plan.want, plan.new }
        for _, card in ipairs(plan.stats) do cards[#cards + 1] = card end
        for _, child in ipairs(current[1]) do
            local xy, sz = child.overlap_offset, child:getSize()
            assert(xy[1] >= 0 and xy[2] >= 0, child.kind or "card")
            assert(xy[1] + sz.w <= size[1], "width overflow: " .. (child.text or child.kind or "card"))
            assert(xy[2] + sz.h <= size[2], "height overflow: " .. (child.text or child.kind or "card"))
            if child.kind and xy[2] >= plan.header_h then
                local inside = false
                for _, card in ipairs(cards) do
                    if xy[1] >= card.x and xy[2] >= card.y and xy[1] + sz.w <= card.x + card.w
                            and xy[2] + sz.h <= card.y + card.h then inside = true end
                end
                assert(inside, "card overflow: " .. (child.text or child.kind))
            end
            if child.kind == "cover" then assert(math.abs(sz.h - sz.w * 1.5) <= 1) end
        end
        if size[1] == 600 and dpi == 1 then widget = current else current:free() end
    end
    end
    dpi = 1
end)

H.test("book gestures remain native; goal tap opens its log tab and holding it preserves native settings", function()
    widget.dimen.x, widget.dimen.y = 17, 30
    local function tapAt(x, y, hold)
        local ges = { pos = { x = x + 17, y = y + 30 } }
        if hold then widget:onDashboardHold(nil, ges); widget:onDashboardHoldRelease()
        else widget:onDashboardTap(nil, ges) end
    end
    local current_cover
    for _, child in ipairs(widget[1]) do if child.fp == "/current" then current_cover = child end end
    local xy = current_cover.overlap_offset
    tapAt(xy[1] + 2, xy[2] + 2); H.eq(opened, "/current")
    tapAt(xy[1] + 2, xy[2] + 2, true); H.eq(held, "/current")
    H.eq(ctx_hold_item.text, "Replace module…")
    local editor = require("adapters/orbitui_dashboard_settings")
    local picker, selected = editor.showReplacement
    local close_book_menu = function() end
    editor.showReplacement = function(_, _, id, close) selected = id; H.eq(close, close_book_menu) end
    ctx_hold_item.callback(close_book_menu); H.eq(selected, "hero")
    editor.showReplacement = picker
    local r = Model.plan(600, 730).goal
    local log = require("adapters/orbitui_reading_log")
    local open, tab = log.open
    log.open = function(opts) tab = opts.tab; H.eq(opts.get_goal().module, "reading_goals") end
    tapAt(r.x + 2, r.y + 2); H.eq(tab, "goal")
    log.open = open
    local show = editor.show
    editor.show = function(_, menu, id, replace)
        H.eq(id, "goal"); H.eq(replace, nil); menu.native_settings({ text = "Replace module…" })
    end
    tapAt(r.x + 2, r.y + 2, true); H.eq(settings, "reading_goals")
    editor.show = show
end)

H.test("cover and progress refresh free only the replaced tree and do not change layout", function()
    local old, height = widget[1], widget.dimen.h
    books["/current"].percent = .75
    H.eq(Dashboard.updateStats(widget, ctx), true)
    H.eq(old.freed, true); H.eq(widget._dashboard_data.current.data.percent, .75)
    H.eq(widget.dimen.h, height)
    local second = widget[1]
    local old_image = second[widget._cover_slots[1].index]
    H.eq(Dashboard.updateCovers(widget), true); H.eq(second.freed, nil)
    H.eq(old_image.freed, true); H.eq(widget[1], second)
    widget:free()
end)

H.test("statistics-only repaint preserves the current file lists and recomputes statistics", function()
    local Sources = require("adapters/orbitui_dashboard_sources")
    local previous = Sources.files
    local owner = View.build(600, 730, ctx, Dashboard.readData(ctx))
    local list, stats = owner._dashboard_data.new, ctx.stats
    Sources.files = function() error("statistics-only refresh must not query shelves") end
    ctx.stats = { books_year = 37 }
    H.eq(Dashboard.updateStats(owner, ctx, true), true)
    H.eq(owner._dashboard_data.new, list)
    H.eq(owner._dashboard_data.stats.books_year, 37)
    H.eq(owner._dashboard_data.goal.value, 37)
    ctx.stats, Sources.files = stats, previous
    owner:free()
end)

H.test("selected card actions route to Home shortcuts while cover hit areas retain their book", function()
    local Sources = require("adapters/orbitui_dashboard_sources")
    local old_resolve, old_tap = Sources.resolveModule, ctx.on_qa_tap
    local selected
    Sources.resolveModule = function(entry) if entry.ref == "history" then return {} end end
    ctx.on_qa_tap = function(id) selected = id end
    local custom = Dashboard.readData(ctx)
    custom.config.tap_actions = { goal = "history", hero = false }
    local owner = View.build(600, 730, ctx, custom)
    owner.dimen.x, owner.dimen.y = 0, 0
    local goal = Model.plan(600, 730).goal
    owner:onDashboardTap(nil, { pos = { x = goal.x + 2, y = goal.y + 2 } })
    H.eq(selected, "history")
    for _, child in ipairs(owner[1]) do
        if child.fp == "/current" then
            local xy = child.overlap_offset
            opened = nil
            owner:onDashboardTap(nil, { pos = { x = xy[1] + 2, y = xy[2] + 2 } })
            H.eq(opened, "/current")
            break
        end
    end
    ctx.on_qa_tap, Sources.resolveModule = old_tap, old_resolve
    owner:free()
end)

local function shelfItem(current, key, value)
    local area = Model.plan(current.dimen.w, current.dimen.h)[key]
    for _, child in ipairs(current[1]) do
        local xy = child.overlap_offset
        if (child.text == value or child.fp == value)
                and xy[1] >= area.x and xy[1] < area.x + area.w
                and xy[2] >= area.y and xy[2] < area.y + area.h then return child end
    end
end

local function tapArrow(current, key, direction)
    local arrow = assert(shelfItem(current, key, direction))
    local xy, sz = arrow.overlap_offset, arrow:getSize()
    return current:onDashboardTap(nil, { pos = {
        x = current.dimen.x + xy[1] + math.floor(sz.w / 2),
        y = current.dimen.y + xy[2] + math.floor(sz.h / 2),
    } })
end

local function pagedWidget()
    local page_ctx = {}
    for k, v in pairs(ctx) do page_ctx[k] = v end
    page_ctx._screen_widget = { _current_page = 4 }
    local page_data = Dashboard.readData(page_ctx)
    page_data.want = { "/want1", "/want2", "/want3", "/want4", "/want5", "/want6", "/want7" }
    page_data.new = { "/new1", "/new2", "/new3", "/new4" }
    local current = View.build(600, 730, page_ctx, page_data)
    current.dimen.x, current.dimen.y = 17, 30
    return current, page_ctx, page_data
end

local function swipeAt(current, key, direction)
    local area = Model.plan(current.dimen.w, current.dimen.h)[key]
    local pos = { x = current.dimen.x + area.x + math.floor(area.w / 2),
        y = current.dimen.y + area.y + math.floor(area.h / 2) }
    function pos:intersectWith(r)
        return self.x >= r.x and self.x < r.x + r.w and self.y >= r.y and self.y < r.y + r.h
    end
    return { ges = "swipe", direction = direction, pos = pos }
end

H.test("larger page controls use the card bottom without overlapping covers or the Home footer", function()
    for _, density in ipairs({ 1, 1.5, 2 }) do
    dpi = density
    for _, size in ipairs({ { 600, 730 }, { 1100, 1350 }, { 300, 400 }, { 450, 610 }, { 800, 480 } }) do
        local initial, page_ctx, page_data = pagedWidget()
        initial:free()
        local current = View.build(size[1], size[2], page_ctx, page_data)
        local plan = Model.plan(size[1], size[2])
        for _, key in ipairs({ "want", "new" }) do
            local area = plan[key]
            local arrow = assert(shelfItem(current, key, ">"))
            local xy, sz = arrow.overlap_offset, arrow:getSize()
            H.eq(arrow.face.size, math.floor(math.max(7, 28 * plan.scale) / dpi * dpi))
            local target
            for _, a in ipairs(current._actions) do
                if xy[1] >= a.x and xy[1] + sz.w <= a.x + a.w
                        and xy[2] >= a.y and xy[2] + sz.h <= a.y + a.h then target = a end
            end
            assert(target)
            H.eq(target.w, math.max(1, math.floor(52 * plan.scale)))
            H.eq(target.h, math.max(1, math.floor(48 * plan.scale)))
            H.eq(target.y + target.h, area.y + area.h - math.max(1, math.floor(4 * plan.scale)))
            assert(target.x >= area.x and target.x + target.w <= area.x + area.w)
            local counter = assert(shelfItem(current, key, key == "want" and "1/3" or "1/2"))
            H.eq(counter.fgcolor, "black")
            H.eq(counter.face.size, math.floor(math.max(7, 16 * plan.scale) / dpi * dpi))
            local cover_widget = assert(shelfItem(current, key, key == "want" and "/want1" or "/new1"))
            assert(cover_widget.overlap_offset[2] + cover_widget:getSize().h <= target.y)
            if size[1] == 600 then
                -- The portrait covers remain width-limited, not shrunk for the larger pager.
                H.eq(cover_widget:getSize().w, math.floor((area.w - 2 * plan.pad - 2 * plan.gap) / 3))
            end
        end
        current:free()
    end
    end
    dpi = 1
end)

H.test("the larger arrow hit target works below the glyph without opening a book", function()
    local current, page_ctx = pagedWidget()
    local area = Model.plan(600, 730).want
    opened = nil
    H.eq(current:onDashboardTap(nil, { pos = { x = current.dimen.x + area.w / 2 + 60,
        y = current.dimen.y + area.y + area.h - 6 } }), true)
    H.eq(page_ctx._screen_widget._orbitui_dashboard_pages.want, 2)
    H.eq(opened, nil)
    current:free()
end)

H.test("horizontal swipes page each card independently and share arrow state", function()
    local current, page_ctx = pagedWidget()
    local pages = page_ctx._screen_widget._orbitui_dashboard_pages
    local before = dirtied
    H.eq(current:onSwipe(nil, swipeAt(current, "want", "west")), true)
    H.eq(pages.want, 2); H.eq(pages.new, 1); H.eq(dirtied, before + 1)
    assert(shelfItem(current, "want", "/want4"))
    tapArrow(current, "want", ">")
    H.eq(pages.want, 3)
    H.eq(current:onSwipe(nil, swipeAt(current, "want", "east")), true)
    H.eq(pages.want, 2)
    H.eq(current:onSwipe(nil, swipeAt(current, "new", "west")), true)
    H.eq(pages.new, 2); H.eq(pages.want, 2)
    assert(shelfItem(current, "new", "/new4"))
    H.eq(current:onSwipe(nil, swipeAt(current, "new", "east")), true)
    H.eq(pages.new, 1); H.eq(page_ctx._screen_widget._current_page, 4)
    current:free()
end)

H.test("card swipes at either boundary or on empty and single-page lists are consumed without repaint", function()
    local current, page_ctx, page_data = pagedWidget()
    local before = dirtied
    H.eq(current:onSwipe(nil, swipeAt(current, "want", "east")), true)
    H.eq(dirtied, before)
    tapArrow(current, "want", ">"); tapArrow(current, "want", ">")
    before = dirtied
    H.eq(current:onSwipe(nil, swipeAt(current, "want", "west")), true)
    H.eq(dirtied, before)
    page_data.want, page_data.new = { "/only" }, {}
    current:replaceContent(page_ctx, page_data)
    for _, key in ipairs({ "want", "new" }) do
        for _, dir in ipairs({ "west", "east" }) do
            H.eq(current:onSwipe(nil, swipeAt(current, key, dir)), true)
            H.eq(page_ctx._screen_widget._orbitui_dashboard_pages[key], 1)
        end
    end
    H.eq(dirtied, before)
    current:free()
end)

H.test("vertical swipes, other cards and invalid gestures remain available to the Home screen", function()
    local current = pagedWidget()
    local before = dirtied
    for _, dir in ipairs({ "north", "south", "northeast" }) do
        H.eq(current:onSwipe(nil, swipeAt(current, "want", dir)), nil)
    end
    H.eq(current:onSwipe(nil, swipeAt(current, "ongoing", "west")), nil)
    H.eq(current:onSwipe(nil, swipeAt(current, "goal", "east")), nil)
    H.eq(current:onSwipe(nil, nil), nil)
    H.eq(current:onSwipe(nil, { direction = "west" }), nil)
    H.eq(current:onSwipe(nil, { pos = { x = -1, y = -1 }, direction = "west" }), nil)
    H.eq(dirtied, before)
    current:free()
end)

H.test("swipes discard a pending book hold and use fresh lists after data and cover updates", function()
    local current, page_ctx, page_data = pagedWidget()
    local book = shelfItem(current, "want", "/want1")
    held = nil
    current:onDashboardHold(nil, { pos = { x = current.dimen.x + book.overlap_offset[1] + 2,
        y = current.dimen.y + book.overlap_offset[2] + 2 } })
    assert(current._held)
    current:onSwipe(nil, swipeAt(current, "want", "west"))
    H.eq(current:onDashboardHoldRelease(), nil); H.eq(held, nil)
    page_data.want = { "/replacement1", "/replacement2", "/replacement3", "/replacement4" }
    current:replaceContent(page_ctx, page_data)
    Dashboard.updateCovers(current)
    current:onSwipe(nil, swipeAt(current, "want", "east"))
    assert(shelfItem(current, "want", "/replacement1"))
    current:onSwipe(nil, swipeAt(current, "want", "west"))
    assert(shelfItem(current, "want", "/replacement4"))
    H.eq(#current._swipe_areas, 2)
    current:free()
end)

H.test("native SimpleUI swipe routing reaches the dashboard while retaining Home and edge gestures", function()
    local file = assert(io.open("components/simpleui/engines/sui_screen_engine.lua"))
    local source = file:read("*a"); file:close()
    local code = ""
    for _, name in ipairs({ "_inXRange", "_findSwipeWidget", "_pageHasMod" }) do
        code = code .. assert(source:match("(local function " .. name .. "%b().-\nend)")) .. "\n"
    end
    for _, name in ipairs({ "_isSideEdge", "_shownMods", "_isModOnVisiblePage", "_bookModHitDimen", "_swipeBookMod", "onScreenSwipe", "_registerFMZones", "_runFMZones" }) do
        code = code .. assert(source:match("(function ScreenWidget:" .. name .. "%b().-\nend)")) .. "\n"
    end
    local current, page_ctx = pagedWidget()
    local screen = page_ctx._screen_widget
    local env = setmetatable({ ScreenWidget = screen, Screen = { getWidth = function() return 640 end },
        _isLandscape = function() return false end, _hasModalOnTop = function() return false end,
        _pcallBroadcasting = pcall, InputContainer = { onGesture = function() end },
        ScreenGestures = dofile("components/simpleui/engines/sui_screen_gestures.lua") }, { __index = _G })
    if setfenv then setfenv(assert(loadstring(code)), env)()
    else assert(load(code, "native dashboard swipe routing", "t", env))() end
    local home_turns, forwarded = 0, 0
    screen._gesture_zones = { left_edge = { ratio_x = 0, ratio_w = .05 },
        right_edge = { ratio_x = .95, ratio_w = .05 } }
    screen._enabled_mods_cache = { pages_of_mods = { [4] = { { id = Model.id } }, [5] = {} } }
    screen._book_mod_slots = { [Model.id] = { widget = Widget:new{ dimen = current.dimen, current } } }
    function screen:_swipePage() home_turns = home_turns + 1 end
    local fm_name = "apps/filemanager/filemanager"
    local previous_fm = package.loaded[fm_name]
    local zone = { def = { id = "plugin_swipe", ges = "swipe" }, gs_range = {
        match = function(_, g) return g.pos.x < 32 or g.direction == "north" end },
        handler = function() forwarded = forwarded + 1; return true end }
    package.loaded[fm_name] = { instance = { _ordered_touch_zones = { zone } } }
    local forward_swipe
    screen._pfx = "simpleui_hs_"
    function screen:registerTouchZones(zones)
        for _, z in ipairs(zones) do
            if z.ges == "swipe" then forward_swipe = z.handler end
        end
    end
    screen:_registerFMZones()
    local function swipe(gesture)
        return forward_swipe(gesture) or screen:onScreenSwipe(nil, gesture)
    end
    -- Only the screen registers a swipe range, so its edge priority cannot be bypassed.
    for _, ranges in pairs(current.ges_events) do
        for _, range in ipairs(ranges) do assert(range.ges ~= "swipe") end
    end
    H.eq(swipe(swipeAt(current, "want", "west")), true)
    H.eq(screen._orbitui_dashboard_pages.want, 2); H.eq(home_turns, 0)
    swipe(swipeAt(current, "new", "west"))
    swipe(swipeAt(current, "new", "west"))
    H.eq(screen._orbitui_dashboard_pages.new, 2); H.eq(home_turns, 0)
    swipe(swipeAt(current, "ongoing", "west"))
    H.eq(home_turns, 1)
    local edge = swipeAt(current, "want", "east"); edge.pos.x = 20
    swipe(edge)
    H.eq(forwarded, 1); H.eq(screen._orbitui_dashboard_pages.want, 2)
    swipe(swipeAt(current, "new", "north"))
    H.eq(forwarded, 2)
    screen._current_page = 5
    swipe(swipeAt(current, "want", "west"))
    H.eq(home_turns, 2); H.eq(screen._orbitui_dashboard_pages.want, 2)
    package.loaded[fm_name] = previous_fm
    current:free()
end)

H.test("both book rows page forwards and backwards independently of the Home page", function()
    local current, page_ctx = pagedWidget()
    local pages = page_ctx._screen_widget._orbitui_dashboard_pages
    assert(shelfItem(current, "want", "1/3")); assert(shelfItem(current, "new", "1/2"))
    local counter = shelfItem(current, "want", "1/3")
    local area = Model.plan(current.dimen.w, current.dimen.h).want
    assert(math.abs(counter.overlap_offset[1] + counter:getSize().w / 2 - area.x - area.w / 2) <= 1)
    local before = dirtied
    H.eq(tapArrow(current, "want", ">"), true)
    H.eq(pages.want, 2); H.eq(pages.new, 1); H.eq(dirtied, before + 1)
    assert(shelfItem(current, "want", "/want4")); assert(not shelfItem(current, "want", "/want1"))
    tapArrow(current, "new", ">")
    H.eq(pages.want, 2); H.eq(pages.new, 2)
    assert(shelfItem(current, "new", "/new4")); assert(shelfItem(current, "new", "2/2"))
    tapArrow(current, "want", "<")
    H.eq(pages.want, 1); H.eq(pages.new, 2)
    tapArrow(current, "new", "<")
    H.eq(pages.new, 1); H.eq(page_ctx._screen_widget._current_page, 4)
    current:free()
end)

H.test("first and last page arrows are dimmed and do not wrap or repaint", function()
    local current, page_ctx = pagedWidget()
    local before = dirtied
    H.eq(shelfItem(current, "want", "<").fgcolor, "#ddd")
    H.eq(tapArrow(current, "want", "<"), true)
    H.eq(dirtied, before); H.eq(page_ctx._screen_widget._orbitui_dashboard_pages.want, 1)
    tapArrow(current, "want", ">"); tapArrow(current, "want", ">")
    assert(shelfItem(current, "want", "3/3")); assert(shelfItem(current, "want", "/want7"))
    assert(not shelfItem(current, "want", "/want6"))
    H.eq(shelfItem(current, "want", ">").fgcolor, "#ddd")
    before = dirtied
    tapArrow(current, "want", ">")
    H.eq(dirtied, before); H.eq(page_ctx._screen_widget._orbitui_dashboard_pages.want, 3)
    tapArrow(current, "want", "<")
    H.eq(shelfItem(current, "want", ">").fgcolor, "black")
    current:free()
end)

H.test("page refresh preserves selection, clamps shorter lists and hides single-page controls", function()
    local current, page_ctx, page_data = pagedWidget()
    local pages = page_ctx._screen_widget._orbitui_dashboard_pages
    tapArrow(current, "want", ">"); tapArrow(current, "want", ">")
    tapArrow(current, "new", ">")
    current:replaceContent(page_ctx, page_data)
    H.eq(pages.want, 3); H.eq(pages.new, 2)
    local files = page_data.want
    page_data.want = { "/want1", "/want2", "/want3", "/want4" }
    current:replaceContent(page_ctx, page_data)
    H.eq(pages.want, 2); assert(shelfItem(current, "want", "2/2"))
    page_data.want, page_data.new = { "/want1" }, {}
    current:replaceContent(page_ctx, page_data)
    H.eq(pages.want, 1); H.eq(pages.new, 1)
    assert(not shelfItem(current, "want", "<")); assert(not shelfItem(current, "new", ">"))
    page_data.want = files
    current:replaceContent(page_ctx, page_data)
    H.eq(pages.want, 1); assert(shelfItem(current, "want", "/want1"))
    current:free()
end)

H.test("book actions after paging use the displayed book and stay outside the arrow row", function()
    local current = pagedWidget()
    tapArrow(current, "new", ">")
    local book = assert(shelfItem(current, "new", "/new4"))
    local xy, sz = book.overlap_offset, book:getSize()
    local nav_y = shelfItem(current, "new", ">").overlap_offset[2]
    assert(xy[2] + sz.h < nav_y)
    local ges = { pos = { x = current.dimen.x + xy[1] + 2, y = current.dimen.y + xy[2] + 2 } }
    current:onDashboardTap(nil, ges); H.eq(opened, "/new4")
    current:onDashboardHold(nil, ges); current:onDashboardHoldRelease(); H.eq(held, "/new4")
    H.eq(Dashboard.updateCovers(current), true)
    assert(shelfItem(current, "new", "2/2")); assert(shelfItem(current, "new", "/new4"))
    current:free()
end)

local function headingSetting(key, pfx)
    return (pfx or "simpleui_hs_") .. "orbitui_dashboard_heading_" .. key
end

local function pressDialog(button)
    for _, row in ipairs(shown_dialog.buttons) do
        for _, item in ipairs(row) do
            if item.text == button then item.callback(); return end
        end
    end
    error("Missing dialog button: " .. button)
end

local function headingWidget(current, key)
    local plan = Model.plan(current.dimen.w, current.dimen.h)
    local areas = { pages_today = plan.stats[1], reading_today = plan.stats[2],
        streak = plan.stats[3], week = plan.stats[4] }
    local area = areas[key] or plan[key]
    for _, child in ipairs(current[1]) do
        local xy = child.overlap_offset
        if child.kind == "text" and xy[1] == area.x + plan.pad
                and xy[2] == area.y + plan.pad then return child, area end
    end
    error("Missing heading: " .. key)
end

H.test("both settings entry points expose all nine independent heading editors", function()
    local updates = 0
    local menu = Dashboard.menuItems(function() updates = updates + 1 end)
    H.eq(menu[3].text, "Headings")
    local items = menu[3].sub_item_table_func()
    H.eq(#items, 9)
    H.eq(Dashboard.getMenuItems(ctx)[2].text, "Headings")
    local keys = {}
    for i, card in ipairs(Model.heading_cards) do
        assert(not keys[card.key]); keys[card.key] = true
        H.eq(items[i].text_func(), card.label .. ": Automatic")
        items[i].callback()
        H.eq(shown_dialog.input, ""); H.eq(shown_dialog.keyboard_shown, true)
        H.eq(shown_dialog.title, "Edit heading: " .. card.label)
        shown_dialog.input = "  Custom " .. card.key .. "\n "
        pressDialog("Save")
        H.eq(shown_dialog.closed, true)
        H.eq(updates, i)
        H.eq(Dashboard.readData(ctx).headings[card.key], "Custom " .. card.key)
        H.eq(items[i].text_func(), card.label .. ": Custom " .. card.key)
    end
    local reloaded = dofile("adapters/orbitui_dashboard.lua")
    for i, card in ipairs(Model.heading_cards) do
        H.eq(reloaded.readHeadings()[card.key], "Custom " .. card.key)
        items[i].callback()
        H.eq(shown_dialog.input, "Custom " .. card.key)
        pressDialog("Restore default")
        H.eq(saved[headingSetting(card.key)], nil)
    end
    H.eq(updates, 18)
end)

H.test("cancel writes nothing and blank input restores the automatic heading", function()
    local updates = 0
    saved[headingSetting("want")] = "My list"
    local item = Dashboard.headingItems(function() updates = updates + 1 end)[8]
    item.callback(); shown_dialog.input = "Not saved"; pressDialog("Cancel")
    H.eq(saved[headingSetting("want")], "My list"); H.eq(updates, 0)
    H.eq(shown_dialog.closed, true)
    item.callback(); shown_dialog.input = " \t\n "; pressDialog("Save")
    H.eq(saved[headingSetting("want")], nil); H.eq(updates, 1)
end)

H.test("heading changes are screen-scoped and never rewrite ordinary module or goal settings", function()
    local other = "simpleui_cs_private_"
    saved.simpleui_hide_label_new_books = true
    saved.simpleui_hs_label_scale = 115
    saved[headingSetting("new")] = "Home additions"
    saved[headingSetting("want")] = "Home list"
    local before_refresh = refresh
    Dashboard.headingItems(nil, other)[9].callback()
    shown_dialog.input = "Private additions"; pressDialog("Save")
    H.eq(refresh, before_refresh + 1)
    H.eq(Dashboard.readHeadings(other).new, "Private additions")
    H.eq(Dashboard.readHeadings().new, "Home additions")
    H.eq(Dashboard.readHeadings(other).want, nil)
    H.eq(saved.simpleui_hide_label_new_books, true)
    H.eq(saved.simpleui_hs_label_scale, 115)
    H.eq(saved.simpleui_hs_hardcover, false)
    Dashboard.getMenuItems({ pfx = other })[2].sub_item_table_func()[9].callback()
    pressDialog("Restore default")
    H.eq(saved[headingSetting("new", other)], nil)
    H.eq(saved[headingSetting("new")], "Home additions")
    saved[headingSetting("new")], saved[headingSetting("want")] = nil, nil
end)

H.test("all nine cards render custom headings without overflowing their cards in light and dark modes", function()
    for _, card in ipairs(Model.heading_cards) do
        saved[headingSetting(card.key)] = card.key .. " " .. string.rep("Lång rubrik 日本語 ", 20)
    end
    for _, density in ipairs({ 1, 1.5, 2 }) do
    dpi = density
    for _, size in ipairs({ { 300, 400 }, { 600, 730 }, { 800, 480 } }) do
    for _, dark in ipairs({ true, false }) do
        local custom_data = Dashboard.readData(ctx)
        custom_data.dark = dark
        local current = View.build(size[1], size[2], ctx, custom_data)
        local plan = Model.plan(size[1], size[2])
        for _, card in ipairs(Model.heading_cards) do
            local label, area = headingWidget(current, card.key)
            H.eq(label.text, Model.normalizeHeading(saved[headingSetting(card.key)]))
            local reserve = card.key == "streak" and math.max(1, math.floor(16 * plan.scale)) or 0
            H.eq(label.max_width, math.floor(area.w - 2 * plan.pad - reserve))
            H.eq(label.max_lines, nil)
            assert(label.overlap_offset[1] + label:getSize().w <= area.x + area.w - plan.pad)
            assert(label.overlap_offset[2] + label:getSize().h <= area.y + area.h)
            H.eq(label.fgcolor, card.key == "hero" and dark and "white" or "black")
        end
        current:free()
    end
    end
    end
    dpi = 1
    for _, card in ipairs(Model.heading_cards) do saved[headingSetting(card.key)] = nil end
end)

H.test("the streak card opens the log by default and preserves its configured shortcut and hold", function()
    local original = package.loaded["adapters/orbitui_reading_log"]
    local opened, held = 0, nil
    local c = {}; for k, v in pairs(ctx) do c[k] = v end
    c.open_settings_fn = function(id) held = id end
    local d = Dashboard.readData(c)
    package.loaded["adapters/orbitui_reading_log"] = { open = function(opts)
        opened = opened + 1
        H.eq(opts.get_goal(), d.goal)
    end }
    local dashboard = View.build(600, 730, c, d)
    local area = assert(dashboard._plan.cards.streak)
    dashboard.dimen.x, dashboard.dimen.y = 0, 0
    local ges = { pos = { x = dashboard.dimen.x + area.x + 1, y = dashboard.dimen.y + area.y + 1 } }
    assert(dashboard:onDashboardTap(nil, ges)); H.eq(opened, 1)
    local editor = require("adapters/orbitui_dashboard_settings")
    local show = editor.show
    editor.show = function(_, menu, id, replace)
        H.eq(id, "streak"); H.eq(replace, nil); menu.native_settings({ text = "Replace module…" })
    end
    assert(dashboard:onDashboardHold(nil, ges))
    assert(dashboard:onDashboardHoldRelease()); H.eq(held, "reading_stats")
    editor.show = show
    d.config.tap_actions.streak = false
    dashboard:replaceContent(c, d)
    assert(dashboard:onDashboardTap(nil, ges)); H.eq(opened, 1)
    dashboard:free()
    package.loaded["adapters/orbitui_reading_log"] = original
end)

H.test("stats and cover-row refreshes retain titles and native paging and book actions", function()
    local current, page_ctx = pagedWidget()
    Dashboard.headingItems(function() Dashboard.updateStats(current, page_ctx) end)[8].callback()
    shown_dialog.input = "Want list"; pressDialog("Save")
    H.eq(headingWidget(current, "want").text, "Want list")
    tapArrow(current, "want", ">")
    H.eq(headingWidget(current, "want").text, "Want list")
    H.eq(Dashboard.updateCovers(current), true)
    H.eq(headingWidget(current, "want").text, "Want list")
    H.eq(page_ctx._screen_widget._orbitui_dashboard_pages.want, 2)
    current:free()
    saved[headingSetting("want")] = nil
end)

H.test("reset keeps the dynamic last-opened and remote or annual goal headings", function()
    local source = Dashboard.readData(ctx)
    source.current = { file = "/current", data = { title = "Done", status = "complete" } }
    source.goal = { title = "A remote challenge", value = 10, target = 30 }
    source.headings = { hero = "My book", goal = "My goal" }
    local current = View.build(600, 730, ctx, source)
    H.eq(headingWidget(current, "hero").text, "My book")
    H.eq(headingWidget(current, "goal").text, "My goal")
    source.headings = { hero = false, goal = "  " }
    current:replaceContent(ctx, source)
    H.eq(headingWidget(current, "hero").text, "Last opened")
    H.eq(headingWidget(current, "goal").text, "A remote challenge")
    source.goal = nil
    source.current = nil
    current:replaceContent(ctx, source)
    H.eq(headingWidget(current, "hero").text, "Continue reading")
    H.eq(headingWidget(current, "goal").text, "Reading goal " .. os.date("%Y"))
    current:free()
end)

H.test("Swedish dashboard strings translate while other locales retain English", function()
    local translate = require("core/orbitui_i18n")
    G_reader_settings = { readSetting = function() return "sv_SE" end }
    H.eq(translate("Reading dashboard"), "Läsöversikt")
    H.eq(translate("Continue reading"), "Fortsätt läsa")
    H.eq(translate("Reading streak"), "Lässvit")
    H.eq(translate("This week"), "Denna vecka")
    H.eq(translate("day"), "dag")
    H.eq(translate("days"), "dagar")
    H.eq(translate("day in a row"), "dag i rad")
    H.eq(translate("October"), "oktober")
    H.eq(Dashboard.menuItems()[3].text, "Rubriker")
    H.eq(Dashboard.headingItems()[9].text_func(), "Nya böcker: Automatisk")
    Dashboard.headingItems()[9].callback()
    H.eq(shown_dialog.title, "Ändra rubrik: Nya böcker")
    shown_dialog.input = "Min läslista"; pressDialog("Spara")
    H.eq(Dashboard.readHeadings().new, "Min läslista")
    G_reader_settings.readSetting = function() return "de_DE" end
    H.eq(translate("Continue reading"), "Continue reading")
    H.eq(Dashboard.menuItems()[3].text, "Headings")
    H.eq(Dashboard.headingItems()[9].text_func(), "Recently added: Min läslista")
    local current = Dashboard.build(600, ctx)
    H.eq(headingWidget(current, "new").text, "Min läslista")
    current:free()
    G_reader_settings.readSetting = function() return "sv" end
    Dashboard.headingItems()[9].callback(); pressDialog("Återställ standard")
    current = Dashboard.build(600, ctx)
    H.eq(headingWidget(current, "new").text, "Nya böcker")
    current:free()
    G_reader_settings.readSetting = function() return "en" end
end)
H.test("reordered and partially hidden cards keep text covers and actions inside their own cards", function()
    for _, mask in ipairs({ 0, 1, 3, 15, 27, 56, 85, 127, 255, 341, 510, 511 }) do
    for shift = 0, 5 do
    for _, size in ipairs({ { 600, 730 }, { 300, 400 }, { 800, 480 } }) do
        local custom_data = Dashboard.readData(ctx)
        local config = custom_data.config
        for i, card in ipairs(Model.heading_cards) do config.hidden[card.key] = math.floor(mask / 2 ^ (i - 1)) % 2 == 1 end
        for i = 1, 6 do config.order[i] = Model.block_order[(i + shift - 1) % 6 + 1] end
        config.stats_order = { "week", "streak", "reading_today", "pages_today" }
        local current = View.build(size[1], size[2], ctx, custom_data)
        local plan = Model.plan(size[1], size[2], config)
        local function check(r, name)
            assert(r.x >= 0 and r.y >= 0 and r.w > 0 and r.h > 0, name .. " invalid dimensions")
            assert(r.x + r.w <= size[1] and r.y + r.h <= size[2], name .. " overflow")
            if r.y < plan.header_h or not next(plan.cards) then return end
            for _, card in pairs(plan.cards) do
                if r.x >= card.x and r.y >= card.y and r.x + r.w <= card.x + card.w
                        and r.y + r.h <= card.y + card.h then return end
            end
            error(name .. " outside card; mask=" .. mask .. ", shift=" .. shift .. ", width=" .. size[1])
        end
        for _, child in ipairs(current[1]) do
            local xy, sz = child.overlap_offset, child:getSize()
            if sz.w > 0 then check({ x = xy[1], y = xy[2], w = sz.w, h = sz.h }, child.text or child.kind or "frame") end
        end
        for _, action in ipairs(current._actions) do check(action, "action") end
        for _, area in ipairs(current._swipe_areas) do check(area, "swipe") end
        current:free()
    end
    end
    end
end)

H.test("source changes reset only that card's pager while reordering preserves its position", function()
    local current, page_ctx, page_data = pagedWidget()
    tapArrow(current, "want", ">"); tapArrow(current, "new", ">")
    local pages = page_ctx._screen_widget._orbitui_dashboard_pages
    page_data.config.order = { "want", "new", "hero", "stats", "goal", "ongoing" }
    current:replaceContent(page_ctx, page_data)
    H.eq(pages.want, 2); H.eq(pages.new, 2)
    page_data.config.sources.want = { kind = "native", id = "tbr" }
    current:replaceContent(page_ctx, page_data)
    H.eq(pages.want, 1); H.eq(pages.new, 2)
    page_data.config.hidden.want = true
    current:replaceContent(page_ctx, page_data)
    H.eq(#current._swipe_areas, 1)
    local plan = Model.plan(600, 730, page_data.config)
    current:onSwipe(nil, { direction = "east", pos = { x = current.dimen.x + plan.new.x + 5, y = current.dimen.y + plan.new.y + 5 } })
    H.eq(pages.new, 1)
    current:free()
end)

local colour_screen = package.loaded.device.screen
local BB = package.loaded["ffi/blitbuffer"]
local colour_enabled = true
local function colourFixture()
    G_reader_settings.nilOrTrue = function() return true end
    colour_screen.isColorScreen = function() return true end
    colour_screen.isColorEnabled = function() return colour_enabled end
    BB.ColorRGB32 = function(r, g, b) return string.format("#%02X%02X%02X", r, g, b) end
    BB.isColor8 = function(c) return type(c) ~= "string" or #c ~= 7 end
    package.loaded["infra/sui_accent"] = { toColor = function(hex)
        if not colour_screen.night_mode then return hex end
        return (hex:gsub("%x%x", function(pair) return string.format("%02X", 255 - tonumber(pair, 16)) end))
    end }
end
local function frameAt(tree, area)
    for _, node in ipairs(tree[1]) do
        if node.width == area.w and node.height == area.h
                and node.overlap_offset[1] == area.x and node.overlap_offset[2] == area.y then return node end
    end
    error("Missing card frame")
end
H.test("whole colour dashboard keeps geometry and text, falls back on monochrome and honours rendering off", function()
    colourFixture()
    local local_data = Dashboard.readData(ctx)
    local_data.config, local_data.colour = Model.config(), "tinted"
    local plan = Model.plan(600, 730, local_data.config)
    local current = View.build(600, 730, ctx, local_data)
    local frame = frameAt(current, plan.goal)
    H.eq(frame.background, Model.cardColours("goal", "tinted", false).fill)
    H.eq(frame.paintTo, View.paintColourCard); H.eq(current.dithered, true)
    local fill_calls, border_calls = 0, 0
    local original_colour = package.loaded["lib/bookshelf_color"]
    package.loaded["lib/bookshelf_color"] = dofile("components/bookshelf/lib/bookshelf_color.lua")
    local bb = { paintRoundedRectRGB32 = function(_, _, _, _, _, color)
            H.eq(color, frame.background); fill_calls = fill_calls + 1
        end, paintBorderRGB32 = function(_, _, _, _, _, _, color)
            H.eq(color, frame.color); border_calls = border_calls + 1
        end }
    frame:paintTo(bb, 10, 20); H.eq(fill_calls, 1); H.eq(border_calls, 1)
    package.loaded["lib/bookshelf_color"] = original_colour
    current:free()
    colour_enabled = false
    current = View.build(600, 730, ctx, local_data)
    H.eq(frameAt(current, plan.goal).background, "white"); H.eq(current.dithered, nil)
    current:free(); colour_enabled = true
    local_data.colour = "off"
    current = View.build(600, 730, ctx, local_data)
    H.eq(frameAt(current, plan.goal).background, "white"); current:free()
    colour_screen.isColorScreen = function() return false end
    local_data.colour = "tinted"
    current = View.build(600, 730, ctx, local_data)
    H.eq(frameAt(current, plan.goal).background, "white"); current:free()
    colourFixture()
end)
H.test("ready hero covers recolour only their frame, preserve text and borrow the bitmap read-only", function()
    local reads = 0
    local bb = { getWidth = function() return 32 end, getHeight = function() return 40 end,
        getPixel = function() reads = reads + 1; return { getColorRGB32 = function()
            return { r = 20, g = 100, b = 180, alpha = 255 }
        end } end, free = function() error("borrowed bitmap freed") end,
        scale = function() error("must not scale to sample") end,
        invert = function() error("must not invert to sample") end }
    local original = SH.getBookCover
    SH.getBookCover = function(fp, ...)
        local image = original(fp, ...)
        if image and fp == "/current" then image.image = bb end
        return image
    end
    local local_data = Dashboard.readData(ctx)
    local_data.config, local_data.colour, local_data.dark = Model.config(), "tinted", true
    missing_cover = "/current"
    local current = View.build(600, 730, ctx, local_data)
    local frame = frameAt(current, Model.plan(600, 730, local_data.config).hero)
    H.eq(frame.background, "black"); H.eq(reads, 0)
    local text_nodes = {}
    for i, child in ipairs(current[1]) do if child.kind == "text" then text_nodes[i] = child end end
    missing_cover = nil; H.eq(Dashboard.updateCovers(current), true)
    H.eq(frame.background, Model.cardColours("hero", "tinted", false, "#1464B4").deep)
    H.eq(reads, 64)
    Dashboard.updateCovers(current); H.eq(reads, 64, "same bitmap sampled again")
    for i, child in pairs(text_nodes) do H.eq(current[1][i], child, "cover arrival rebuilt text") end
    current:free()
    colour_screen.night_mode = true
    current = View.build(600, 730, ctx, local_data)
    frame = frameAt(current, Model.plan(600, 730, local_data.config).hero)
    H.eq(frame.background, package.loaded["infra/sui_accent"].toColor(
        Model.cardColours("hero", "tinted", true, "#1464B4").fill))
    H.eq(reads, 64); current:free(); colour_screen.night_mode = false
    H.eq(View.coverColour({ image = { getWidth = function() error("evicted") end,
        getHeight = function() return 1 end, getPixel = function() end } }), nil)
    local weak = setmetatable({}, { __mode = "v" })
    do local transient = { getWidth = function() return 1 end, getHeight = function() return 1 end,
        getPixel = bb.getPixel }; weak[1] = transient; View.coverColour({ image = transient }) end
    collectgarbage("collect"); collectgarbage("collect"); H.eq(weak[1], nil, "colour cache retained bitmap")
    SH.getBookCover = original
end)

H.test("night hero uses the same dark card and light ink as its neighbours for every colour mode", function()
    colourFixture()
    local local_data = Dashboard.readData(ctx)
    local_data.config, local_data.dark = Model.config(), true
    colour_screen.night_mode = true
    for _, mode in ipairs({ "off", "accents", "tinted" }) do
        local_data.colour = mode
        local current = View.build(600, 730, ctx, local_data)
        local frame = frameAt(current, Model.plan(600, 730, local_data.config).hero)
        local palette = Model.cardColours("hero", mode, true)
        H.eq(frame.background, palette and palette.fill and package.loaded["infra/sui_accent"].toColor(palette.fill) or "white")
        local found = false
        for _, child in ipairs(current[1]) do
            if child.text == local_data.current.data.title then
                H.eq(child.fgcolor, "black", "native inversion must display light title ink"); found = true
            end
        end
        assert(found); current:free()
    end
    colour_screen.night_mode = false
    H.eq(local_data.dark, true, "night paint changed the saved day emphasis")
end)

local preview_path = os.getenv("ORBITUI_DASHBOARD_PREVIEW")
if preview_path then
    G_reader_settings.readSetting = function() return "sv_SE" end
    books["/current"].title, books["/current"].authors, books["/current"].percent = "Skannad i dunklet", "Philip K. Dick", .59
    books["/first"].title, books["/second"].title, books["/third"].title = "The Strange House, Vol. 4", "En annan pågående bok", "En tredje bok"
    data = Dashboard.readData(ctx)
    data.colour = os.getenv("ORBITUI_DASHBOARD_COLOUR") or "off"
    data.goal = { title = "Läsmål för 2026", target = 300, value = 201, metric = "book", source = "Hardcover" }
    data.stats = { today_pages = 0, today_secs = 0, week_secs = 7 * 3600 + 13 * 60, streak = 12 }
    data.new = { "/third", "/first", "/second", "/fourth" }
    ctx._screen_widget._orbitui_dashboard_pages = {}
    local preview = View.build(720, 876, ctx, data)
    if preview._hero_apply_colour then
        -- A synthetic bitmap matching the schematic's first synthetic cover.
        preview._hero_apply_colour({ image = { getWidth = function() return 32 end,
            getHeight = function() return 40 end, getPixel = function()
                return { getColorRGB32 = function() return { r = 71, g = 119, b = 118, alpha = 255 } end }
            end } })
    end
    require("tests/dashboard_preview")(preview, preview_path)
    preview:free()
    data.config.order = { "want", "new", "ongoing", "hero", "stats", "goal" }
    data.config.hidden = { week = true, reading_today = true, goal = true }
    data.source_labels.want = "Min lokala samling"
    preview = View.build(720, 876, ctx, data)
    require("tests/dashboard_preview")(preview, preview_path:gsub("%.svg$", "-configured.svg"))
    preview:free()
end
H.finish()
