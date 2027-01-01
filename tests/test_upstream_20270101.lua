package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local map = dofile(root .. "/core/orbitui_module_map.lua")
local embedded = getmetatable(map).orbitui_embedded
local function component(name)
    assert(map[name] and embedded[name], name)
    return H.componentModule(root, name)
end

H.test("launcher keeps actions and plugins with the same key distinct and ignores malformed entries", function()
    local saved = { false, 1, { type = "unknown" }, { key = "test", type = "action" } }
    package.loaded["infra/sui_store"] = {
        get = function() return saved end,
        set = function(_, k, v) H.eq(k, "simpleui_launcher_items"); saved = v end,
    }
    local store = component("features/launcher/sui_launcher_store")
    H.eq(#store.list(), 0)
    local action = { key = "search", type = "action", title = "Search" }
    assert(store.add(action)); assert(not store.add(action))
    assert(store.add{ key = "search", type = "plugin", title = "Plugin" })
    store.setLabel("plugin", "search", "Find")
    local entries = store.list()
    H.eq(entries[1].label, nil); H.eq(entries[2].label, "Find")
    entries[2].title = "unsaved"
    H.eq(store.list()[2].title, "Plugin")
    store.remove("action", "search")
    H.eq(#store.list(), 1); H.eq(store.list()[1].type, "plugin")
end)

H.test("split wallpaper settings keep OrbitUI controls and refresh the live page", function()
    local calls = {}
    local plugin = {
        orbitui_wallpaper_softening = function(fn) return { text = "soften", callback = fn } end,
        orbitui_wallpaper_text = function(fn) return { text = "ink", callback = fn } end,
    }
    package.loaded["ui/uimanager"] = {}
    package.loaded["infra/sui_backdrop"] = {}
    package.loaded["infra/sui_i18n"] = { translate = function(s) return s end }
    package.loaded["screens/settings/sui_bar_surface_menu"] = {}
    package.loaded["features/sui_wallpaper"] = {}
    package.loaded["screens/settings/sui_settings_refresh"] = {
        layout = function(p) H.eq(p, plugin); table.insert(calls, "layout") end
    }
    local menu = component("screens/settings/sui_wallpaper_menu")
    local rows = menu.items(plugin, { refresh = function() table.insert(calls, "page") end })
    H.eq(rows[4].text, "soften"); H.eq(rows[#rows].text, "ink")
    rows[4].callback()
    H.eq(table.concat(calls, ","), "layout,page")
end)

H.test("a later wrapper around a shared folder renderer survives teardown and reinstallation", function()
    local Hooks = H.componentModule(root, "infra/sui_hook_state")
    local item, native, methods = { paint = function() return "native" end }, {}, {}
    methods.paint = function() return "simpleui/" .. native.paint() end
    local function install()
        local state = assert(Hooks.acquire(item, "hooks"))
        Hooks.addMethods(state, item, methods, native)
    end
    install()
    local wrapped = item.paint
    local outer = function() return "outer/" .. wrapped() end
    item.paint = outer
    assert(Hooks.release(item, "hooks")); install()
    H.eq(item.paint, outer); H.eq(item.paint(), "outer/simpleui/native")
    assert(Hooks.release(item, "hooks")); H.eq(item.paint, outer)
end)

H.test("mirrored painting preserves cover offsets across repeated paints", function()
    package.loaded["ui/bidi"] = { mirroredUILayout = function() return true end }
    package.loaded["ui/widget/overlapgroup"] = {
        extend = function(_, t) return t end,
        paintTo = function(group) group[1].overlap_offset[1] = 90 - group[1].overlap_offset[1] end,
    }
    local Overlap = component("infra/sui_overlap_group")
    local group = { allow_mirroring = true, { overlap_offset = { 7, 0 } } }
    for _i = 1, 3 do
        Overlap.paintTo(group); H.eq(group[1].overlap_offset[1], 7)
    end
end)

H.test("single and grouped status buttons refresh before the caller and respect both owners", function()
    local file = assert(io.open(root .. "/" .. map["infra/sui_patches"]))
    local source = file:read("*a"); file:close()
    local function section(a, b)
        local pos = assert(source:find(a, 1, true))
        return source:sub(pos, assert(source:find(b, pos, true)) - 1)
    end
    local body = section("local function _acquireHooks(", "local function _makeQaTap(")
        .. section("local STATUS_BUTTONS_STATE =", "-- Reuse _onStatusChanged")
    local events, util, plugin, reader = {}, {}, {}, {}
    local function native(_, _, cb) return { callback = cb } end
    util.genStatusButton = native
    util.genStatusButtonsRow = function(_, cb) return { { callback = cb }, {} } end
    util.genMultipleStatusButtonsRow = util.genStatusButtonsRow
    package.loaded["apps/filemanager/filemanagerutil"] = util
    local M = {}
    local env = setmetatable({ M = M, _onStatusChanged = function(fp) table.insert(events, fp) end }, { __index = _G })
    if setfenv then setfenv(assert(loadstring(body)), env)()
    else assert(load(body, "status", "t", env))() end
    M.patchStatusButtons(plugin); M.patchStatusButtons(reader)
    local button = util.genStatusButton("test.epub", {}, function() table.insert(events, "refresh") end)
    H.eq(button.sui_row[2].sui_rank, 2); H.eq(button.sui_row[1].sui_group, "status")
    button.callback(); H.eq(table.concat(events, ","), "test.epub,refresh")
    M.unpatchStatusButtons(plugin); assert(util.genStatusButton ~= native)
    M.unpatchStatusButtons(reader); H.eq(util.genStatusButton, native)
    util.genStatusButton = nil
    M.patchStatusButtons(plugin)
    H.eq(util.genStatusButtonsRow("test.epub")[1].sui_rank, 1)
    M.unpatchStatusButtons(plugin); H.eq(util.genStatusButton, nil)
end)

H.finish()
