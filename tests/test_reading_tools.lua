local H = require("tests/helpers")
local Model = require("core/orbitui_dashboard")
local dashboard = require("adapters/orbitui_dashboard")
local Maps = require("adapters/orbitui_series_boxes")
local panel = require("adapters/orbitui_book_panel")
local pfx = "test_home_"
local key = pfx .. "orbitui_dashboard_config"
local saved = { [key] = { version = 1 } }
package.loaded["infra/sui_store"] = { readSetting = function(_, k) return saved[k] end,
    saveSetting = function(_, k, v) saved[k] = v end }
local notice
package.loaded["core/orbitui_context"] = { notify = function(msg) notice = msg end }

H.test("replacement preview keeps the original until accepted, including on conflicting edits", function()
    local owner = { _refreshImmediate = function() end }
    local original = saved[key]
    local function pick()
        H.eq(dashboard.previewReplacement(owner, pfx, "week", function(c)
            return Model.placeModule(c, { kind = "simpleui", ref = "orbitui_bookorbit_achievements" }, "week")
        end, function() end), true)
        return owner._orbitui_dashboard_preview
    end
    local preview = pick()
    H.eq(saved[key], original)
    H.eq(Model.slotModule(preview.config, "week").id, preview.id)
    preview.finish(false)
    H.eq(saved[key], original)
    H.eq(owner._orbitui_dashboard_preview, nil)
    preview = pick()
    dashboard.editConfig(pfx, function(c) c.cover_row_count = 5 end, function() end)
    preview.finish(true)
    H.eq(dashboard.readConfig(pfx).cover_row_count, 5)
    H.eq(Model.slotModule(dashboard.readConfig(pfx), "week"), nil)
    assert(notice)
    preview = pick()
    preview.finish(true)
    H.eq(Model.slotModule(dashboard.readConfig(pfx), "week").id, preview.id)
    preview.finish(false)
    H.eq(Model.slotModule(dashboard.readConfig(pfx), "week").id, preview.id)
end)

H.test("box map respects local membership, duplicate editions, decimals and gaps", function()
    local books, states = {}, {}
    local function add(n, file, state)
        books[#books + 1] = { filepath = file, series_num = n }
        states[file] = state and {state = state}
    end
    local function map() return Maps.readingMap(books, function(f) return states[f] end,
        function(f) return f ~= "deleted" end) end
    H.eq(map(), nil)
    add(4,"four"); add(3,"three","read"); add(2,"two","read"); add(1,"one","read")
    add(4,"read-four","read"); add(5,"deleted"); add(6,"six"); add(nil,"extra")
    local m = map()
    H.eq(m.read,"1–4"); H.eq(m.missing,5); H.eq(m.book.filepath,"six")
    add(5,"unopened-five"); add(5,"started-five","reading"); add(4.5,"bonus","read")
    m = map()
    H.eq(m.missing,nil); H.eq(m.book.filepath,"started-five")
    H.eq(m.read,"1–4, 4.5")
    states.six, states["started-five"] = {state="read"}, {state="read"}
    H.eq(map().book, nil)
end)

H.test("recap reads the newest highlight for the held book and validates its chapter position", function()
    local data = { last_xpointer = "p4", annotations = {
        { datetime = "2026-01-02", pos0 = "p2", text = string.rep("ä", 180) },
        { datetime = "2026-01-01", pos0 = "p3", text = "old" },
        { datetime = "2026-01-03", text = "page bookmark" } } }
    local ds = { readSetting = function(_, k) return data[k] end,
        saveSetting = function(_, k, v) data[k] = v end }
    local native = { findSidecarFile = function(_, f) return f == "A" and "sidecar" end,
        openSettingsFile = function(f) H.eq(f,"sidecar"); return ds end }
    package.loaded["docsettings"] = native
    package.loaded["libs/libkoreader-lfs"] = { attributes = function(f,k)
        if f ~= "removed" then return k == "mode" and "file" or 9 end end }
    package.loaded.readhistory = { hist = {{file="B",time=120}, {file="A",time=90}, {file="A",time=94}} }
    local reader = { document = {}, doc_settings = ds, rolling = { xpointer = "p4" },
        toc = { getTocTitleByPage = function(_, p) H.eq(p,"p4"); return "Chapter 4" end } }
    panel.rememberChapter(reader)
    local result = panel.readingRecap("A")
    H.eq(result.chapter,"Chapter 4"); H.eq(result.last,94); H.eq(result.quote,string.rep("ä",160) .. "…")
    data.last_xpointer = "p5"
    H.eq(panel.readingRecap("A").chapter,nil)
    H.eq(panel.readingRecap("B").quote,nil)
    H.eq(panel.readingRecap("untouched").last,nil)
    H.eq(panel.readingRecap("removed").available,false)
end)
H.finish()
