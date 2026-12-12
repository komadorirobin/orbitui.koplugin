package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local Integration = require("adapters/orbitui_ui")
local noop = function() end
local function source(path)
    local f = assert(io.open(path))
    local s = f:read("*a"); f:close(); return s
end
local function run(code, env)
    setmetatable(env, { __index = _G })
    if setfenv then
        local fn = assert(loadstring(code)); setfenv(fn, env); return fn()
    end
    return assert(load(code, "navbar margin", "t", env))()
end
local function method(src, name, env)
    run(assert(src:match("(function " .. name .. "%b().-\nend)")), env)
end
local config_source = source("components/simpleui/infra/sui_config.lua")
local bar_source = source("components/simpleui/screens/sui_bottombar.lua")
local shelf_source = source("components/bookshelf/lib/bookshelf_widget.lua")
local engine_source = source("components/simpleui/engines/sui_screen_engine.lua")
local core_source = source("components/simpleui/infra/sui_core.lua")
local settings, Config, BB = {}, {}, {}
local Store = {
    get = function(_, key) return settings[key] end,
    set = function(_, key, v) settings[key] = v end,
    readSetting = function(_, key) return settings[key] end,
    nilOrTrue = function(_, key) return settings[key] ~= false end,
    isTrue = function(_, key) return settings[key] == true end,
}
local sw, sh, dpi = 1264, 1680, 2
local Screen = { getWidth = function() return sw end, getHeight = function() return sh end,
    scaleBySize = function(_, n) return n * dpi end }
run(assert(config_source:match("(%-%- Bottom Margin.-)\n%-%- Bar and style scales")), {
    M = Config, SUISettings = Store, math_max = math.max, math_min = math.min, math_floor = math.floor,
})
Config.getBarSizePct = function() return 100 end
Config.loadTabConfig = function() return { "home", "prose", "comics", "power" } end
Config.getIconScalePct = function() return 100 end
Config.getNavbarLabelScalePct = function() return 100 end
run(assert(bar_source:match("(local _dim = {}.-)\n%-%- Pagination bar helpers")), {
    M = BB, Config = Config, Screen = Screen, SUISettings = Store,
    _isFullWidth = function() return true end,
    _navbarSurface = function() return { border_sz = dpi } end,
})
local Box = { new = function(_, args) return args end }
local UI, dirty, shown, stack = {}, {}, {}, {}
UI.SIDE_M = function() return Screen:scaleBySize(24) - 3 end
local UIManager = {
    isWidgetShown = function(_, w) return shown[w] == true end,
    setDirty = function(_, w) dirty[w] = (dirty[w] or 0) + 1 end,
}
local Topbar = { TOTAL_TOP_H = function() return 0 end }
settings.simpleui_topbar_enabled = false
BB.buildBarWidget = function() return {} end
method(bar_source, "M.sepColor", {
    M = BB, _SUIStyle = function() return {COLOR = {gray = "gray"}} end,
})
BB.resizePaginationButtons, BB.getPaginationIconSize = noop, function() return 24 end
UI.getContentHeight = function() return sh - BB.TOTAL_H() end
UI.getContentTop = function() return 0 end
UI.getTopInset = function() return 0 end
UI.getWindowStack = function() return stack end
method(core_source, "M.wrapWithNavbar", {
    M = UI, _TB = function() return Topbar end, _BB = function() return BB end,
    Screen = Screen, SUISettings = Store, SUIStyle = { COLOR = {} },
    Geom = function() return Box end, FrameContainer = function() return Box end,
    OverlapGroup = function() return Box end,
})
method(core_source, "M.applyNavbarState", { M = UI, _TB = function() return Topbar end })
local calls = 0
BB.rebuildAllNavbars = function() calls = calls + 1; BB.invalidateDimCache() end
package.loaded["infra/sui_core"] = UI
package.loaded["features/sui_wallpaper"] = { resolveBar = function() return { strength = 100 } end,
    barsRevealWallpaper = function() return false end }
package.loaded["infra/sui_patches"] = {}
package.loaded["ui/uimanager"] = UIManager
package.loaded["ui/widget/linewidget"] = Box
method(bar_source, "M.rewrapAllWidgets", {
    M = BB, Config = Config, UIManager = UIManager,
    logger = { warn = function(...) error(table.concat({...}, " ")) end },
})
Integration.wrap("screens/sui_bottombar", BB)

local fm, plugin = {}, { active_action = "comics", _registerTouchZones = noop, _onTabTap = noop }
plugin.ui = fm
fm._simpleui_plugin = plugin
package.loaded["apps/filemanager/filemanager"] = { instance = fm }
package.loaded["infra/sui_store"] = Store
package.loaded["infra/sui_config"] = Config
Config.isNavpagerEnabled = function() return false end
local Shelf = {}
local env = { BookshelfWidget = Shelf, UIManager = UIManager,
    _getSimpleUIBottombar = function() return BB end, _getSimpleUIConfig = function() return Config end,
    _getSimpleUISettings = function() return Store end,
    Geom = Box, OverlapGroup = Box, SIMPLEUI_USE_OFFICIAL_FOOTER = true,
    logger = { dbg = noop }, unpack = unpack or table.unpack }
for _, name in ipairs({ "_getSimpleUIBarContext", "_wrapWithSimpleUIBottomBar", "_simpleUIReservedBottom",
    "_simpleUIBarTopY", "_isInSimpleUIBottomBand", "_rebuildIfSimpleUIContextChanged" }) do
    method(shelf_source, "BookshelfWidget:" .. name, env)
end
function Shelf:_rebuild()
    self.builds = self.builds + 1
    self._simpleui_bar_ctx, self._simpleui_hidden_dock_h = self:_getSimpleUIBarContext()
    self.tree = self:_wrapWithSimpleUIBottomBar({ content = true })
end
function Shelf:_startStatusTimer() self.timers = self.timers + 1 end
Integration.wrap("lib/bookshelf_widget", Shelf)
local shelf = setmetatable({ width = sw, height = sh, builds = 0, timers = 0,
    profile_key = "comics", chip = "manga", _cursor = 21,
    _drilldown_path = { { folder = "/Manga/Series" } },
}, { __index = Shelf })
local home = { _navbar_inner = { dimen = { w = sw, h = 100 } }, _navbar_container = {} }
local function apply(pct)
    Config.setBottomMarginPct(pct)
    BB.invalidateDimCache()
    BB.rewrapAllWidgets(plugin)
end

H.test("normal navbar moves down as the saved margin decreases", function()
    stack = { { widget = home } }
    apply(100)
    local y = home._navbar_bar.overlap_offset[2]
    local old_h = home._navbar_content_h
    apply(0)
    H.eq(home._navbar_bar.overlap_offset[2] - y, 24)
    H.eq(home._navbar_content_h - old_h, 24)
    H.eq(Config.getBottomMarginPct(), 0)
    apply(300)
    H.eq(home._navbar_bar.overlap_offset[2], sh - 192 - 4 - 72)
end)

H.test("an embedded shelf under settings immediately adopts the same margin", function()
    package.loaded["lib/bookshelf_widget"] = Shelf
    Shelf.live = shelf; shown[shelf] = true
    shelf:_rebuild()
    stack = { { widget = home }, { widget = shelf }, { widget = { settings = true } } }
    apply(100)
    local bar = shelf.tree[#shelf.tree]
    local y, reserved, builds = bar.overlap_offset[2], shelf:_simpleUIReservedBottom(), shelf.builds
    apply(0)
    H.eq(shelf.builds, builds + 1)
    H.eq(shelf.tree[#shelf.tree].overlap_offset[2] - y, 24)
    H.eq(reserved - shelf:_simpleUIReservedBottom(), 24)
    H.eq(shelf:_simpleUIBarTopY(), shelf.tree[#shelf.tree].overlap_offset[2])
    H.eq(shelf:_isInSimpleUIBottomBand({ y = sh - BB.TOTAL_H() - 1 }), false)
    H.eq(shelf:_isInSimpleUIBottomBand({ y = sh - BB.TOTAL_H() }), true)
    H.eq(shelf.profile_key, "comics"); H.eq(shelf.chip, "manga"); H.eq(shelf._cursor, 21)
    H.eq(shelf._drilldown_path[1].folder, "/Manga/Series")
    H.eq(shelf._orbitui_navbar_pending, nil)
end)

H.test("a warm off-stack shelf defers work without raising itself over Home", function()
    shown[shelf] = false
    local builds, paints = shelf.builds, dirty[shelf]
    apply(100); apply(300)
    H.eq(shelf.builds, builds); H.eq(dirty[shelf], paints)
    H.eq(shelf._orbitui_navbar_pending, true)
    shown[shelf] = true
    H.eq(shelf:_rebuildIfSimpleUIContextChanged(), true)
    H.eq(shelf.builds, builds + 1)
    H.eq(shelf:_simpleUIReservedBottom(), BB.TOTAL_H())
    H.eq(shelf:_rebuildIfSimpleUIContextChanged(), false)
    H.eq(shelf.builds, builds + 1)
end)

H.test("a normal shelf rebuild consumes pending chrome work only once", function()
    shown[shelf] = false
    apply(0)
    local builds = shelf.builds
    shelf:_rebuild()
    H.eq(shelf._orbitui_navbar_pending, nil)
    H.eq(shelf:_rebuildIfSimpleUIContextChanged(), false)
    H.eq(shelf.builds, builds + 1)
end)

H.test("disabling and restoring the navbar also reflows the embedded shelf", function()
    shown[shelf] = true
    settings.simpleui_bar_enabled = false
    apply(100)
    H.eq(shelf._simpleui_bar_ctx, nil)
    H.eq(shelf.tree.content, true)
    H.eq(shelf:_simpleUIReservedBottom(), 0)
    settings.simpleui_bar_enabled = true
    apply(100)
    H.eq(shelf:_simpleUIReservedBottom(), BB.TOTAL_H())
end)

H.test("icon-only refreshes do not rebuild shelves; suspended and closed shelves are left alone", function()
    local builds = shelf.builds
    BB.rebuildAllNavbars(plugin)
    H.eq(shelf.builds, builds); H.eq(calls, 1)
    plugin._simpleui_suspended = true
    apply(0)
    H.eq(shelf.builds, builds)
    plugin._simpleui_suspended = nil
    Shelf.live = nil
    apply(100)
    H.eq(shelf.builds, builds)
end)

H.test("Edit dock toggles only the shelf dock, including a warm shelf and a globally disabled bar", function()
    local Window = { new = function(_, opts) opts.show = noop; return opts end,
        ListRow = function(opts) return opts end, ArrangeCard = function(opts) return opts end }
    package.loaded["engines/sui_window"] = Window
    package.loaded["features/sui_quickactions"] = { getMenuLabel = function(id) return id end }
    local window = require("adapters/orbitui_navbar").editDock()
    local function toggleRow(title)
        for _, row in ipairs(window.screens.__root__({ inner_w = sw, repaint = noop })) do
            if row.title == (title or "Show dock in Bookshelf") then return row end
        end
        error("missing shelf dock setting")
    end
    local bookorbit = "Show dock in BookOrbit"
    H.eq(toggleRow(bookorbit).checked, true)
    H.eq(settings.simpleui_orbitui_show_bookorbit_dock, nil)
    toggleRow(bookorbit).on_tap()
    H.eq(toggleRow(bookorbit).checked, false)
    H.eq(settings.simpleui_orbitui_show_bookorbit_dock, false)
    H.eq(toggleRow().checked, true)
    toggleRow(bookorbit).on_tap()
    H.eq(toggleRow(bookorbit).checked, true)
    H.eq(toggleRow().checked, true)
    Shelf.live, shown[shelf] = shelf, true
    local home_bar, global_height = home._navbar_bar, BB.TOTAL_H()
    H.eq(toggleRow().checked, true)
    H.eq(shelf:orbitui_start_menu_shortcut(), nil)
    toggleRow().on_tap()
    H.eq(toggleRow().checked, false)
    H.eq(shelf:orbitui_start_menu_shortcut().internal, "orbitui_show_dock")
    H.eq(shelf:_getSimpleUIBarContext(true).total_h, global_height)
    H.eq(shelf._simpleui_bar_ctx, nil)
    H.eq(shelf.tree.content, true)
    H.eq(shelf:_simpleUIReservedBottom(), 0)
    H.eq(shelf:_isInSimpleUIBottomBand({ y = sh - 1 }), false)
    H.eq(shelf:_simpleUIReservedBottom(true), global_height)
    H.eq(shelf._cursor, 21)
    H.eq(BB.TOTAL_H(), global_height); H.eq(home._navbar_bar, home_bar)

    shown[shelf] = false
    local builds = shelf.builds
    toggleRow().on_tap()
    H.eq(shelf.builds, builds)
    shown[shelf] = true
    H.eq(shelf:_rebuildIfSimpleUIContextChanged(), true)
    H.eq(shelf:_simpleUIReservedBottom(), global_height)
    settings.simpleui_bar_enabled = false
    apply(100)
    toggleRow().on_tap()
    H.eq(shelf:orbitui_start_menu_shortcut(), nil)
    H.eq(shelf:_getSimpleUIBarContext(true), nil)
    toggleRow().on_tap()
    H.eq(toggleRow().checked, true); H.eq(shelf:_simpleUIReservedBottom(), 0)
    settings.simpleui_bar_enabled = true
    Shelf.live = nil
end)

H.test("margin geometry scales in portrait and landscape without changing icon size", function()
    for _, size in ipairs({ { 1264, 1680, 2 }, { 1680, 1264, 2 }, { 600, 800, 1 } }) do
        sw, sh, dpi = size[1], size[2], size[3]
        apply(100)
        local y, icon = home._navbar_bar.overlap_offset[2], BB.ICON_SZ()
        apply(0)
        H.eq(home._navbar_bar.overlap_offset[2] - y, 12 * dpi)
        H.eq(BB.ICON_SZ(), icon)
    end
end)

local ScreenWidget = {}
method(engine_source, "ScreenWidget:_refreshImmediate", {
    ScreenWidget = ScreenWidget, UIManager = UIManager,
})
H.test("Home and custom-screen footer geometry follows a changed navbar without losing book caches", function()
    for _, id in ipairs({ "hs", "custom" }) do
        local cache, swaps, updates = {}, 0, 0
        local w = setmetatable({ _id = id, _navbar_container = {}, _layout_content_h = 1450,
            _navbar_content_h = 1474, _cached_books_state = cache,
            _initLayout = function(self)
                self._layout_content_h = self._navbar_content_h
                return { footer_height = self._navbar_content_h }
            end,
            _swapLayoutTree = function(self, tree)
                swaps = swaps + 1; self.tree = tree
            end,
            _updatePage = function(_, keep) H.eq(keep, true); updates = updates + 1 end,
        }, { __index = ScreenWidget })
        w:_refreshImmediate(true)
        H.eq(w.tree.footer_height, 1474); H.eq(swaps, 1); H.eq(updates, 1)
        H.eq(w._cached_books_state, cache)
        w:_refreshImmediate(true)
        H.eq(swaps, 1); H.eq(updates, 2)
        w._navbar_content_h = 1402
        w:_refreshImmediate(true)
        H.eq(w.tree.footer_height, 1402); H.eq(swaps, 2)
    end
end)
H.test("temporary dock consumes outside taps and routes one choice through the configured slots", function()
    package.loaded["ui/geometry"], package.loaded["ui/gesturerange"] = Box, Box
    package.loaded["ffi/blitbuffer"] = {}
    package.loaded["device"] = { hasDPad = function() return true end, hasKeys = function() return true end,
        input = { group = { Back = { "Back" } } } }
    package.loaded["ui/widget/container/inputcontainer"] = { new = function(_, spec)
        spec.key_events, spec.free = {}, noop
        return spec
    end }
    local top, selected, page = nil, {}, 2
    local ctx = { total_h = 100, bar_h = 80, top_sp = 10, side_m = 10, navpager_on = true,
        tabs = { "homescreen", "comics" }, slot_count = 4,
        bottombar = { getTabWidths = function() return { 100, 100, 100, 100 } end,
            buildBarWidgetWithArrows = function() return {} end } }
    local owner = { width = 420, height = 600, _simpleui_hidden_dock_h = 100,
        _getSimpleUIBarContext = function(_, temporary) H.eq(temporary, true); return ctx end,
        _hasNextPaginationTarget = noop, _hasPrevPaginationTarget = noop,
        _paginateNext = function() page = page + 1 end,
        _dispatchSimpleUIBarAction = function(_, id, actual)
            H.eq(actual, ctx); selected[#selected + 1] = id; return true
        end }
    UIManager.show = function(_, w) top = w end
    UIManager.close = function(_, w) H.eq(top, w); w:onCloseWidget(); top = owner end
    UIManager.topdown_widgets_iter = function()
        local windows = { { toast = true }, top, owner }
        local index = 0
        return function() index = index + 1; return windows[index] end
    end
    top = owner
    settings.simpleui_orbitui_show_shelf_dock = false
    local show = require("adapters/orbitui_navbar").showTemporaryDock
    local function tap(w, x, y) w:onDockTap(nil, { pos = { x = x, y = y } }) end
    local overlay = show(owner)
    H.eq(show(owner), nil)
    tap(overlay, 240, 200)
    H.eq(top, owner); H.eq(#selected, 0); H.eq(page, 2)
    tap(overlay, 240, 550)
    H.eq(#selected, 0)
    tap(show(owner), 240, 550)
    H.eq(selected[1], "comics"); H.eq(top, owner)
    tap(show(owner), 350, 550)
    H.eq(page, 3); H.eq(#selected, 1)
    overlay = show(owner); overlay:onDockSelect()
    H.eq(selected[2], "homescreen"); H.eq(top, owner)
    overlay = show(owner); overlay:onClose()
    H.eq(top, owner); H.eq(#selected, 2)
    top = {}; H.eq(show(owner), nil)
    H.eq(settings.simpleui_orbitui_show_shelf_dock, false)
end)
H.finish()
