-- Exercise QuickPanel 0.1.0's calls through the same resolver as KOReader.
-- The optional plugin itself is neither bundled nor required by the test.
package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local loaded = package.loaded
local Widget = H.widget()
local queue, markers, writes, opened, files = {}, 0, {}, {}, {}
local function save(k, v) writes[k] = v end
local function drain()
    for _, fn in ipairs(queue) do fn() end
    queue = {}
end
local settings = { save = save, isTrue = function() return false end, nilOrTrue = function() return false end }
local hero = { MIGRATED_KEY = "module_grid_migrated_hero",
    load = function() error("unexpected hero read") end, save = function(v) save("hero_module_items", v) end }
local fullscreen = { MIGRATED_KEY = "module_grid_migrated_fullscreen",
    save = function(v) save("fullscreen_module_items", v) end }
local screen = { getWidth = function() return 900 end, getHeight = function() return 1300 end,
    scaleBySize = function(_, x) return x end }

require("core/orbitui_runtime").install(root)
loaded.device = { screen = screen }
loaded.logger = { warn = function() end, info = function() end, dbg = function() end }
loaded.datastorage = { getSettingsDir = function() return "/settings" end }
loaded.luasettings = { open = function(_, path)
    opened[#opened + 1] = path
    files[path] = files[path] or {}
    local data = files[path]
    return { readSetting = function(_, k) return data[k] end,
        saveSetting = function(_, k, v) data[k] = v end, flush = function() end }
end }
loaded["ui/uimanager"] = { setDirty = function() end, nextTick = function(_, f) queue[#queue+1] = f end }
loaded["ffi/blitbuffer"] = { COLOR_WHITE = {} }
loaded["ffi/util"] = { template = function(s) return s end }
for _, name in ipairs({ "ui/widget/container/widgetcontainer", "ui/widget/container/centercontainer",
        "ui/widget/container/framecontainer", "ui/widget/container/inputcontainer", "ui/geometry",
        "ui/gesturerange", "lib/bookshelf_clip_container", "lib/bookshelf_colour_text" }) do
    loaded[name] = Widget
end
loaded["lib/bookshelf_i18n"] = { gettext = function(s) return s end }
loaded["lib/bookshelf_start_menu_modules"] = { get = function() return {} end }
loaded["lib/bookshelf_settings_store"] = settings
loaded["lib/bookshelf_hero_modules_model"] = hero
loaded["lib/bookshelf_fullscreen_modules_model"] = fullscreen
loaded["lib/bookshelf_module_kit"] = { twoColMinWidth = function() return 300 end }
loaded["lib/bookshelf_module_breaker"] = {
    heroMarkerPath = function() return "hero" end, armFile = function() markers = markers + 1 end,
}
for _, dep in ipairs({ "gestures", "fonts", "space" }) do loaded["lib/bookshelf_" .. dep] = {} end

local HM = require("lib/bookshelf_hero_modules")
local store = require("lib/bookshelf_file_store")
local function entry(i) return { id = "qp" .. i, type = "module", module = "clock" } end
local function shim() return { _quickpanel_surface = true, _quickpanel_touch_menu = {} } end
local function panel(bw, items)
    return HM.build(bw, 900, 480, 10, { items = items, surface = "quickpanel" })
end
HM._emptyState = function(bw) return bw._quickpanel_surface and "add" or "hero" end
HM._makeCell = function(_, e, w, h) return { entry = e, w = w, h = h } end

H.test("QuickPanel does not write hero positions, migration flags or a false crash marker", function()
    local bw, items = shim(), { entry(1), entry(2) }
    items[1].size = -1
    local grid = panel(bw, items)
    drain()
    H.eq(next(writes), nil)
    H.eq(markers, 0)
    H.eq(items[1].at, nil); H.eq(items[2].at_land, nil)
    H.eq(items[1].size, -1)
    H.eq(HM._hostOf(items[1]).surface, "quickpanel")
    H.eq(grid[1].entry, items[1]); H.eq(grid[2].entry, items[2])
    assert(grid[1].w < grid[2].w)
    local rec = bw._hero_cells.qp2
    local first, second = grid[1], grid[2]
    HM._swapCell(bw, rec)
    H.eq(grid[1], first); assert(grid[2] ~= second)
    H.eq(panel(bw, {}), "add"); H.eq(next(bw._hero_cells), nil)
    H.eq(markers, 0)
end)

H.test("late module refreshes stop at a different tab, a replaced grid or a closed menu", function()
    local bw, item = shim(), entry(1)
    local menu, tab = bw._quickpanel_touch_menu, {}
    menu.item_table, menu._bookshelf_qp_shim = tab, bw
    local grid = panel(bw, { item })
    local refresh = HM._hostOf(item).refresh
    local old = grid[1]
    refresh()
    assert(grid[1] ~= old)
    old = grid[1]
    menu.item_table = {}
    refresh()
    H.eq(grid[1], old)
    menu.item_table, menu._bookshelf_qp_shim = tab, nil
    refresh()
    H.eq(grid[1], old)
    menu._bookshelf_qp_shim = bw
    grid = panel(bw, { item })
    old = grid[1]
    refresh()
    H.eq(grid[1], old)
    HM._hostOf(item).refresh()
    assert(grid[1] ~= old)
end)

H.test("the single panel keeps every row accessible after reorder and rotation", function()
    local items, bw = {}, shim()
    for i = 1, 10 do items[i] = entry(i) end
    items[1], items[7] = items[7], items[1]
    screen.getWidth, screen.getHeight = screen.getHeight, screen.getWidth
    local grid = panel(bw, items)
    H.eq(#grid, #items)
    for i, card in ipairs(grid) do
        H.eq(card.entry, items[i])
        H.eq(items[i].at_land, nil)
        assert(grid.pos[i].y + card.h <= 480)
        assert(grid.pos[i].x + card.w <= 900)
    end
    drain(); H.eq(next(writes), nil); H.eq(markers, 0)
    screen.getWidth, screen.getHeight = screen.getHeight, screen.getWidth
end)

H.test("only the panel's old basename resolves to its original KOReader settings file", function()
    local name = "bookshelf_quickpanel_modules.lua"
    files["/settings/" .. name] = { quickpanel_height_pct = 51 }
    local s = store.new(name)
    H.eq(s.read("quickpanel_height_pct", 42), 51)
    s.save("quickpanel_items", { entry(7) })
    H.eq(store.new(name).read("quickpanel_items")[1].id, "qp7")
    for _, path in ipairs({ "other.lua", "/custom/" .. name, "/settings/bookshelf/micromodule_data.lua" }) do
        store.new(path).read("test"); H.eq(opened[#opened], path)
    end
end)

H.test("normal hero and full-screen grids retain their own storage and recovery", function()
    for _, surface in ipairs({ "hero", "fullscreen" }) do
        local items = { entry(1) }
        HM.build({}, 900, 480, 10, { surface = surface, items = items })
        drain()
        H.eq(writes[surface .. "_module_items"], items)
        H.eq(writes["module_grid_migrated_" .. surface], true)
        assert(items[1].at)
    end
    H.eq(markers, 2)
end)
H.finish()
