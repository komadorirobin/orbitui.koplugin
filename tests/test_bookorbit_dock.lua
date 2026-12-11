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
package.loaded["infra/sui_store"] = { isTrue = function() return setting end }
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

H.test("BookOrbit keeps its native height by default and with the global dock disabled", function()
    setting, height = false, 70
    H.eq(open().inner_dimen.h, 800)
    setting, height = true, 0
    H.eq(open().inner_dimen.h, 800)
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
H.finish()
