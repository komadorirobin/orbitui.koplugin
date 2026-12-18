local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local embedded = getmetatable(dofile(root .. "/core/orbitui_module_map.lua")).orbitui_embedded
local function module(name)
    if embedded[name] then return assert((loadstring or load)(embedded[name]))() end
    return dofile(root .. "/components/simpleui/" .. name .. ".lua")
end

local saved, dirs, queued, opened = {}, {}, nil, {}
local ui = { scheduleIn = function(_, _, work) queued = work end }
local reader = {}
local plugin = { _navigate = function(self, action)
    H.eq(action, "home")
    self.active_action = action
    reader.instance = nil
end }
package.loaded["ui/uimanager"] = ui
package.loaded["apps/reader/readerui"] = reader
package.loaded["infra/sui_store"] = {
    get = function(_, k) return saved[k] end,
    isTrue = function(_, k) return saved[k] == true end,
    set = function(_, k, v) saved[k] = v end,
    setNoFlush = function(_, k, v) saved[k] = v end,
    delNoFlush = function(_, k) saved[k] = nil end,
}
package.loaded["apps/filemanager/filemanagerutil"] = { getHomeFolder = function() return "/sdcard/books/" end }
package.loaded["ffi/util"] = { realpath = function(path)
    if path == "/sdcard/books/" then return "/books" end
    return path
end }
package.loaded["libs/libkoreader-lfs"] = { attributes = function(p) return dirs[p] end }
package.loaded["features/sui_quickactions"] = { resolveSimpleUIPlugin = function() return plugin end }
package.loaded["features/library/sui_group_actions"] = { openFolder = function(p) opened[#opened+1] = p end }
package.loaded["infra/sui_i18n"] = { translate = function(s) return s end }
package.loaded.util = {}
package.loaded["features/library/sui_filter_state"] = {}
package.loaded["features/library/sui_virtual_path"] = module("features/library/sui_virtual_path")
local folders = module("features/library/sui_recent_folders")

H.test("recent folders are opt-in, bounded and omit virtual, home and missing paths", function()
    folders.record("/one")
    H.eq(saved.simpleui_recent_folders, nil)
    folders.setEnabled(true)
    folders.record("/books/")
    folders.record("/books/.simpleui-browse/flat")
    H.eq(saved.simpleui_recent_folders, nil)
    for _, path in ipairs{"/one", "/two", "/three", "/four", "/five", "/three/"} do
        folders.record(path)
        dirs[path] = "directory"
    end
    H.eq(table.concat(saved.simpleui_recent_folders, " "), "/three /five /four /two")
    dirs["/five"] = nil
    H.eq(table.concat(folders.list(2), " "), "/three /four")
    folders.open("/five")
    H.eq(#opened, 0)
    folders.open("/four")
    H.eq(opened[1], "/four")
end)

H.test("a delayed reader return cannot steal a newer navigation or reopen cleared history", function()
    local function leave()
        reader.instance = {}
        folders.open("/three")
        assert(queued)
        local fn = queued
        queued = nil
        return fn
    end
    leave()()
    H.eq(opened[2], "/three")
    local stale = leave()
    ui._simpleui_navigation_generation = 1
    stale()
    stale = leave()
    reader.instance = {}
    stale()
    stale = leave()
    folders.setEnabled(false)
    stale()
    H.eq(saved.simpleui_recent_folders, nil)
    H.eq(#opened, 2)
end)

H.test("new library charts are optional and preserve the stored order", function()
    local catalog = module("modules/reading_stats/catalog")
    local items = {"streak","library_status","library_piles","library_read","library_total"}
    H.eq(table.concat(catalog.items(items), ","), table.concat(items, ","))
    H.eq(table.concat(catalog.items(nil), ","), "total_books,today_time,streak")
    for id, kind in pairs{library_status="ledger",library_piles="piles",library_read="ribbon_book",library_total="shelf"} do
        H.eq(catalog.CHART[id], kind)
        assert(not catalog.usesCharts(id, "detailed"))
    end
end)
H.finish()
