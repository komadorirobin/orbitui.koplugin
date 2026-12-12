local H = require("tests/helpers")
local Navbar = require("adapters/orbitui_navbar")
local setting, height, owner, dock_target
local tabs = { "homescreen", "history" }
local Screen = { getHeight = function() return 800 end }
local box = { new = function(_, children) return children end }
local origin = { name = "homescreen" }
local plugin = { active_action = "homescreen", ui = origin }
function plugin:_onTabTap(id, target) self.destination, self.target = id, target end

package.loaded.device = { screen = Screen }
package.loaded["ui/widget/verticalgroup"] = box
package.loaded["ui/widget/container/framecontainer"] = box
package.loaded["ui/widget/container/inputcontainer"] = box
package.loaded["ffi/blitbuffer"] = {}
package.loaded["infra/sui_store"] = { nilOrTrue = function(_, key)
    H.eq(key, "simpleui_orbitui_show_bookorbit_dock")
    return setting ~= false
end }
package.loaded["infra/sui_config"] = { loadTabConfig = function() return tabs end,
    isNavpagerEnabled = function() return false end }
package.loaded["ui/uimanager"] = { topdown_widgets_iter = function()
    return coroutine.wrap(function() coroutine.yield(owner) end)
end }
package.loaded["features/sui_quickactions"] = {
    isInPlace = function(id) return id == "power" end,
    getCustomQAConfig = function() return { dispatcher_action = "bookorbit_open_dashboard" } end,
}
package.loaded["screens/sui_bottombar"] = {
    TOTAL_H = function() return height end,
    buildBarWidget = function(active) return { active = active } end,
    repaintBar = function() end,
    registerTouchZones = function(_, _, target) dock_target = target end,
}
local Catalog = {}
function Catalog:init()
    self.inner_dimen = { h = self.height or 800 }
    self.dimen, self[1] = { h = self.inner_dimen.h }, {}
end
function Catalog:handleEvent() return "native" end
function Catalog:onCloseAllMenus() self.closed, owner = true, origin end
local function open()
    local catalog = {}
    Navbar.prepareBookOrbitDock(Catalog, catalog, plugin)
    setmetatable(catalog, { __index = Catalog })
    catalog:init()
    owner = catalog
    return catalog
end

H.test("BookOrbit shows the dock by default without a catalog shortcut", function()
    setting, height = nil, 70
    local c = open()
    H.eq(c._orbitui_dock_top, 730)
    H.eq(c._sui_keep_homescreen, true)
    H.eq(c._navbar_bar.active, "homescreen")
end)
H.test("an explicit opt-out or a globally disabled bar preserves Home and native height", function()
    setting, height = false, 70
    local c = open()
    H.eq(c.inner_dimen.h, 800)
    H.eq(c._sui_keep_homescreen, true)
    H.eq(c._navbar_bar, nil)
    setting, height = true, 0
    c = open()
    H.eq(c.inner_dimen.h, 800)
    H.eq(c._sui_keep_homescreen, true)
    H.eq(c._navbar_bar, nil)
end)
H.test("A catalog dock reserves space and sends navigation through the revealed origin", function()
    setting, height = true, 70
    local c = open()
    H.eq(c.is_popout, false)
    H.eq(c.inner_dimen.h, 730)
    H.eq(c.dimen.h, 800)
    H.eq(c._navbar_bar.active, "homescreen")
    owner = { name = "dialog" }
    dock_target.activate("history")
    H.eq(c.closed, nil)
    owner = c
    dock_target.activate("power")
    H.eq(c.closed, nil)
    H.eq(plugin.destination, "power")
    dock_target.activate("history")
    H.eq(c.closed, true)
    H.eq(plugin.destination, "history")
    H.eq(plugin.target, origin)
end)
H.test("The BookOrbit shortcut lights up locally and native Close retains its origin", function()
    tabs = { "homescreen", "custom_qa_1" }
    local c = open()
    H.eq(c._navbar_bar.active, "custom_qa_1")
    local native_body = c[1][1]
    tabs = { "custom_qa_1", "history", "homescreen" }
    c:_orbituiRefreshCatalogDock()
    H.eq(c[1][1], native_body)
    dock_target.activate("custom_qa_1")
    H.eq(owner, c)
    H.eq(plugin.active_action, "homescreen")
    H.eq(c:handleEvent({ handler = "onBack" }), "native")
    c:onCloseAllMenus()
    H.eq(owner, origin)
end)
H.test("built-in BookOrbit shortcut uses the installed catalog and follows the device color setting", function()
    tabs = { "homescreen", Navbar.bookorbit_action }
    setting = nil
    local c = open()
    H.eq(c._navbar_bar.active, Navbar.bookorbit_action)
    dock_target.activate(Navbar.bookorbit_action); H.eq(c.closed, nil)
    local entry, called, unavailable
    local bo = { onBookOrbitOpenDashboard = function() called = true end }
    package.loaded.pluginloader = { getPluginInstance = function() return bo end }
    package.loaded["infra/sui_store"].readSetting = function() end
    Navbar.actions({ iterBuiltin = function() return function() end end,
        register = function(desc) entry = desc end })
    H.eq(entry.id, Navbar.bookorbit_action); H.eq(entry.label, "BookOrbit"); H.eq(entry.kind, "dialog")
    entry.execute({}); H.eq(called, true)
    called = false
    bo.onBookOrbitOpenDashboard = setmetatable({}, { __call = function(_, actual)
        H.eq(actual, bo); called = true
    end })
    entry.execute({}); H.eq(called, true)
    local function icon(color, enabled, expected)
        Screen.isColorScreen = function() return color end
        Screen.isColorEnabled = function() return enabled end
        local path = entry.get_icon()
        assert(path:match("bookorbit%-" .. expected .. "%.svg$"))
        assert(io.open(path, "rb")):close()
    end
    icon(true, true, "color"); icon(true, false, "mono"); icon(false, true, "mono")
    bo = nil
    entry.execute({ show_unavailable = function(msg) unavailable = msg end })
    assert(unavailable:find("BookOrbit"))
end)
H.test("BookOrbit's fullscreen exit sheet and nested pages keep Home without affecting other menus", function()
    local UI = require("ui/uimanager")
    UI.show = function() end
    package.loaded.logger = { warn = function(...) error(table.concat({...}, " ")) end }
    local hooks = dofile("components/simpleui/infra/sui_window_hooks.lua")
    require("adapters/orbitui_ui").wrap("infra/sui_window_hooks", hooks)
    hooks.install(plugin)
    local function show(class, name)
        local page = setmetatable({ name = name, covers_fullscreen = true }, class)
        UI:show(page)
        return page._sui_keep_homescreen
    end
    H.eq(show(nil, "unrelated"), nil)
    local Page = {}
    package.loaded.bookorbit_menu_page = Page
    H.eq(show(Page, "bookorbit_menu_sheet"), true)
    H.eq(show(Page, "bookorbit_settings"), true)
    H.eq(show({}, "bookorbit_menu_sheet"), nil)
    H.eq(Page._sui_keep_homescreen, nil)
    hooks.uninstall(plugin)
end)
H.finish()
