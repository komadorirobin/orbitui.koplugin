local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local function module(name) return H.componentModule(root, name) end
local loaded = package.loaded
loaded.logger = { warn = function() end }
loaded["infra/sui_config"] = { TOPBAR_ITEMS = { "clock", "battery" } }

H.test("plugin status items cannot replace built-ins or lose shared refresh events", function()
    local R = module("screens/sui_topbar_registry")
    local function value() return "7" end
    H.eq(R.registerItem("clock", "Clock", value), false)
    H.eq(R.registerItem("one", "One", value, ""), false)
    assert(R.registerItem("one", "One", value, "Done"))
    assert(R.registerItem("two", "Two", value, "Done"))
    assert(R.registerItem("one", "New", value, "Other"))
    H.eq(table.concat(R.keys(), ","), "one,two")
    H.eq(R.get("one").label, "New")
    assert(R.isRefreshEvent("onDone") and R.isRefreshEvent("onOther"))
    R.unregisterItem("two")
    H.eq(R.isRefreshEvent("onDone"), false)
    R.unregisterItem("one")
    H.eq(R.isRefreshEvent("onOther"), false)
    H.eq(#R.keys(), 0)
end)

local W = H.widget()
local keys = true
loaded.device = {
    hasDPad = function() return keys end, hasFewKeys = function() return false end,
    isTouchDevice = function() return true end, screen = { scaleBySize = function(_, x) return x end },
}
loaded["ui/bidi"] = { mirroredUILayout = function() return false end }
loaded["ui/uimanager"] = { setDirty = function() end }
loaded["ui/geometry"] = W
loaded["features/sui_style"] = { COLOR = { text_primary = 1 } }
loaded["infra/sui_hook_state"] = module("infra/sui_hook_state")
function W:paintTo(bb, x, y)
    if self[1] then self[1]:paintTo(bb, x, y) end
end
function W:getSize() return self.dimen end
H.simpleuiFocus(root, W)
local Focus = loaded["engines/sui_focus"]
local bb = { paintBorder = function() end }

H.test("focus follows the painted layout and restores a replaced stop by id", function()
    local function cell(id)
        return Focus.stop(W:new{ dimen = W:new{ w = 25, h = 25 } }, { id = id })
    end
    local body = W:new{ cell("left"), cell("right"), cell("unpainted") }
    function body:paintTo(buffer)
        self[1]:paintTo(buffer, 5, 5)
        self[2]:paintTo(buffer, 55, 5)
    end
    local scope = Focus.Scope:new{ body }
    scope:paintTo(bb, 0, 0)
    H.eq(#scope:focusStops(), 2)
    scope:focusEnter("first")
    H.eq(scope:focusedStop(), body[1])
    scope:onFocusMove({1, 0})
    H.eq(scope:focusedStop(), body[2])
    body[1], body[2] = cell("right"), cell("left")
    scope:paintTo(bb, 0, 0)
    H.eq(scope:focusedStop(), body[1])
end)

H.test("menu rings replace the underline only on key devices and uninstall with the last owner", function()
    local original = function(_, arg) return arg end
    local menu = { updatePageInfo = original }
    loaded["ui/widget/menu"] = menu
    local hooks = module("infra/patches/sui_menu_item_focus_patches")
    local fm, reader = {}, {}
    hooks.install(fm)
    local wrapped = menu.updatePageInfo
    hooks.install(reader)
    H.eq(menu.updatePageInfo, wrapped)
    local item = W:new{ _underline_container = {}, getFocusIndicatorRegion = original }
    menu.layout = { { item } }
    keys = false
    H.eq(menu:updatePageInfo(3), 3)
    H.eq(item.getFocusIndicatorRegion, original)
    keys = true
    hooks.uninstall(fm)
    H.eq(menu:updatePageInfo(7), 7)
    H.eq(item.getFocusIndicatorRegion, false)
    assert(item._sui_focus_stop)
    hooks.uninstall(reader)
    H.eq(menu.updatePageInfo, original)
end)

H.test("dashboard keys select one overlapping book, hold its menu and respect replacement previews", function()
    for _, name in ipairs({ "ui/widget/widget", "ui/widget/container/framecontainer",
        "ui/widget/container/inputcontainer", "ui/widget/overlapgroup", "ui/gesturerange" }) do loaded[name] = W end
    for _, name in ipairs({ "infra/sui_core", "modules/module_books_shared", "ffi/blitbuffer" }) do loaded[name] = {} end
    loaded["infra/sui_store"] = { readSetting = function() return true end }
    loaded["core/orbitui_i18n"] = function(text) return text end
    loaded["core/orbitui_dashboard"] = { plan = function() return {
        cards = { ladder = { x = 0, y = 0, w = 100, h = 70 } },
    } end }
    local view = dofile(root .. "/adapters/orbitui_dashboard_view.lua")
    local calls = {}
    local function action(x, id)
        return { x = x, y = 0, w = 60, h = 60,
            tap = function(cx, cy) H.eq(cx, 30) H.eq(cy, 30) table.insert(calls, id) end,
            hold = function(card) table.insert(calls, id .. ":" .. card) end }
    end
    function view.content(widget)
        widget._actions = { action(0, "back"), action(25, "front") }
        return W:new{}
    end
    local dashboard = view.build(100, 70, {}, {})
    local scope = Focus.Scope:new{ dashboard }
    keys = false
    scope:paintTo(bb, 50, 20)
    H.eq(#scope:focusStops(), 0)
    keys = true
    scope:paintTo(bb, 50, 20)
    H.eq(#scope:focusStops(), 2)
    scope:focusEnter("first")
    H.eq(scope:focusedStop().dimen.x, 50)
    scope:onPress()
    scope:onHold()
    H.eq(table.concat(calls, ","), "back,back:hero")
    dashboard._dashboard_data.preview = {}
    dashboard._preview_actions = { action(0, "undo"), action(65, "keep") }
    scope:onPress() -- event received before the preview has painted
    scope:paintTo(bb, 50, 20)
    H.eq(#scope:focusStops(), 2)
    scope:onHold()
    scope:onFocusMove({1, 0})
    scope:onPress()
    H.eq(table.concat(calls, ","), "back,back:hero,keep")
end)
H.finish()
