local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local loaded = package.loaded
local W = H.widget()
local Scope = W:extend{}
local dirty, reset = {}, 0
function Scope:focusStops() return { "home" } end
function Scope:focusById(id)
    H.eq(id, "navbar:home")
    self._focused = { _sui_focus_painted = true, dimen = { copy = function() return {x=42} end } }
    return true
end
function Scope:resetFocus() reset = reset + 1; self._focused = nil end
loaded["engines/sui_focus"] = {Scope=Scope}
loaded["ui/bidi"], loaded["ui/geometry"], loaded["infra/sui_store"] = {}, W, {}
loaded.device = {screen={getWidth=function() return 1264 end, getHeight=function() return 1680 end}}
loaded["ui/uimanager"] = {
    show=function() end,
    close=function(_, widget) widget:onCloseWidget() end,
    setDirty=function(_, owner, mode, region) dirty[#dirty+1] = {owner, mode, region} end,
}
H.test("external dock dismissal clears the painted ring once and permits re-entry", function()
    local bar = H.componentModule(root, "screens/sui_navbar_focus")
    local host = { _navbar_container = {}, _navbar_bar = {getSize=function() return {w=1264,h=92} end} }
    local a = assert(bar.enter(host, "home"))
    H.eq(bar.enter(host, "home"), nil)
    a:onCloseWidget()
    H.eq(reset, 1); H.eq(#dirty, 1); H.eq(dirty[1][1], host); H.eq(dirty[1][2], "fast")
    H.eq(dirty[1][3].x, 42)
    local b = assert(bar.enter(host, "home"))
    a:onCloseWidget()
    H.eq(reset, 1); H.eq(bar.enter(host, "home"), nil)
    local x, y
    loaded["ui/widget/focusmanager"] = {FORCED_FOCUS=true}
    b.menu = {layout={{1,2,3},{1,2}}, selected={x=3}, moveFocusTo=function(_, i, j) x,y=i,j end}
    b:leave(true)
    H.eq(reset, 2); H.eq(#dirty, 2); H.eq(x, 2); H.eq(y, 2)
end)
H.test("reader quick settings dismiss both menus in order while file manager only closes its own", function()
    loaded.logger = {warn=function() end}
    local hooks = H.componentModule(root, "infra/sui_menu_hooks")
    local events = {}
    local menu = {
        touch_menu_callback=function() events[#events+1]="bottom" end,
        onClose=function() events[#events+1]="top" end,
    }
    hooks.closeMenus(menu)
    H.eq(table.concat(events, ","), "bottom,top")
    menu.touch_menu_callback = nil
    hooks.closeMenus(menu)
    H.eq(table.concat(events, ","), "bottom,top,top")
    H.eq(type(hooks.uninstall), "function")
end)
H.finish()
