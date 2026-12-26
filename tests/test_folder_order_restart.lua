local root = os.getenv("ORBITUI_TEST_ROOT") or "."
package.path = root .. "/?.lua;" .. root .. "/components/bookshelf/?.lua;" .. package.path
local H = require("tests/helpers")
package.loaded.version = { getCurrentRevision = function() return "fixture" end }
local Sort = require("core/orbitui_shelf_sort")
local Boot = require("orbitui_bootstrap")
local data, writes, queue, encoded = {}, {}, {}, {}
local function encode(value)
    if type(value) ~= "table" then return type(value) .. ":" .. tostring(value) end
    local parts = {}
    for k, v in pairs(value) do
        local ktext, vtext = encode(k), encode(v)
        parts[#parts + 1] = #ktext .. ":" .. ktext .. #vtext .. ":" .. vtext
    end
    table.sort(parts)
    local key = "{" .. table.concat(parts) .. "}"
    encoded[key] = value
    return key
end
package.loaded.rapidjson = { encode = encode, decode = function(raw) return assert(encoded[raw]) end }
package.loaded["ffi/sha2"] = { sha256 = function(s) return s end }
package.loaded["lib/bookshelf_paths"] = { cacheFile = function(name) return name end }
Boot.read = function(name) return data[name] end
Boot.atomicWrite = function(name, raw) data[name] = raw; writes[name] = (writes[name] or 0) + 1 end
package.loaded["ui/uimanager"] = { scheduleIn = function(_, _, fn) queue[#queue + 1] = fn end }
local function flush()
    while queue[1] do table.remove(queue, 1)() end
end
local order_path = "orbitui-folder-order-v1.json"
local function books()
    local rows, section = {}, {path="/lib", label=false}
    for i = 1, 80 do
        local fp = "/lib/" .. i .. ".epub"
        rows[i] = {section=section, rec={filepath=fp, title="Title "..(81-i),
            series_name=i%5==0 and "Series" or nil, series_num=i%5==0 and i/5 or nil,
            author="Writer", filename=tostring(i)}}
    end
    return rows
end
local priority = { {key="title"} }
local function check(rows, key)
    local expected = Sort.folderEntries(rows, priority)
    local batches, batch = {}
    for _, row in ipairs(rows) do
        if not batch or batch.section ~= row.section then
            batch = { section = row.section, records = {} }
            batches[#batches + 1] = batch
        end
        batch.records[#batch.records + 1] = row.rec
    end
    local calls = 0
    local function build()
        calls = calls + 1
        return Sort.folderEntries(rows, priority)
    end
    local actual = key and Sort.cachedFolderEntries(batches, priority, key, build) or build()
    H.eq(#actual, #expected)
    for i, row in ipairs(actual) do
        assert(row.rec == expected[i].rec and row.section == expected[i].section)
        H.eq(row.sort_record.title, expected[i].sort_record.title)
        H.eq(row.sort_record.books_meta and #row.sort_record.books_meta,
            expected[i].sort_record.books_meta and #expected[i].sort_record.books_meta)
    end
    return calls
end
H.test("fresh reader reuses a complete order and hands out the current book records", function()
    check(books(), "title"); flush()
    package.loaded["core/orbitui_folder_order"] = nil
    local current = books()
    current[8].rec.lang = "sv"
    H.eq(check(current, "title"), 0)
    H.eq(#queue, 0)
    H.eq(writes[order_path], 1)
end)
H.test("fresh metadata, paths, or sort settings invalidate the saved permutation", function()
    for _, change in ipairs({
        function(rows) rows[3].rec.title = "A" end,
        function(rows) rows[3].rec.filepath = "/lib/replaced.epub" end,
        function(rows) rows[20].rec.series_num = 999 end,
        function(rows) table.remove(rows, 2) end,
        function(rows) rows[4].section = {path="/lib/Sub", label="Sub"} end,
    }) do
        local rows = books()
        change(rows); check(rows, "title"); H.eq(#queue, 1); flush()
    end
    check(books(), "new collation"); H.eq(#queue, 1); flush()
end)
H.test("invalid positions, unreadable cache and live sorts fall back to normal shelf order", function()
    local rows = books()
    check(rows, "damage"); flush()
    local slot = encoded[data[order_path]][1]
    slot.order[4] = slot.order[3]
    check(rows, "damage"); H.eq(#queue, 1); flush()
    data[order_path] = "incomplete"
    check(rows, "damage"); H.eq(#queue, 1); flush()
    check(rows, nil); H.eq(#queue, 0)
end)
H.test("a static file-size sort restores the within-folder permutation without adding group keys", function()
    local rows = books()
    local batch = {section=rows[1].section, records={}}
    for i, row in ipairs(rows) do batch.records[i] = row.rec; row.rec.size = i end
    local policy = {{key="size", reverse=true}}
    local function build()
        local ordered = {}
        for i = #rows, 1, -1 do ordered[#ordered + 1] = rows[i] end
        return ordered
    end
    Sort.cachedFolderEntries({batch}, policy, "size-", build)
    flush()
    local restored = Sort.cachedFolderEntries({batch}, policy, "size-", function() error("resorted") end)
    H.eq(restored[1].rec, rows[#rows].rec)
    H.eq(restored[1].sort_record, nil)
end)
H.test("negative sidecar lookup survives restart and a new or edited override wins immediately", function()
    local now = os.time()
    local modified, mode, err, probes = now-30, nil, 2, 0
    local dir = "/lib/A.sdr"
    local fs = {attributes=function(path)
        if path == dir then return {mode="directory", modification=modified, change=modified, ino=12, dev=3} end
        probes = probes + 1
        return mode, nil, err
    end}
    local function restart()
        package.loaded["core/orbitui_custom_metadata"] = nil
        return require("core/orbitui_custom_metadata")
    end
    local cm = restart()
    H.eq(cm.find(dir, fs), nil); flush()
    H.eq(restart().find(dir, fs), nil); H.eq(probes, 1)
    modified, mode, err = now, "file", nil
    H.eq(cm.find(dir, fs), dir.."/custom_metadata.lua")
    -- A second edit in the same filesystem tick always takes the live path.
    mode, err = nil, 2
    H.eq(cm.find(dir, fs), nil); H.eq(cm.find(dir, fs), nil); H.eq(probes, 4)
    modified, err = now - 10, 13
    H.eq(cm.find(dir, fs), nil); H.eq(cm.find(dir, fs), nil); H.eq(probes, 6)
    mode = "file"; H.eq(cm.find(dir, fs), dir.."/custom_metadata.lua")
end)
H.test("a restart reuses the actual balanced row breaks, never old widgets or changed geometry", function()
    local layout = H.componentModule(root, "lib/bookshelf_spine_layout")
    package.loaded["lib/bookshelf_spine_layout"] = layout
    local native, calls = layout.balanceRows, 0
    layout.balanceRows = function(...) calls = calls+1; return native(...) end
    local widths, gaps = {20,18,24,17,18,15}, {0,2,2,2,2,2}
    local opts = { runs = {1,2,3,4,5,6} }
    local function plan()
        package.loaded["core/orbitui_folder_order"] = nil
        local order = require("core/orbitui_folder_order")
        local rows = assert(order.balance(widths, function(r) return r==1 and 84 or 90 end,
            gaps, 6, 2, opts))
        flush()
        return rows
    end
    local first = plan()
    local last = first[1].last
    first[1].last = 100
    H.eq(plan()[1].last, last); H.eq(calls,1)
    widths[4]=18; plan(); H.eq(calls,2)
    gaps[2]=6; plan(); H.eq(calls,3)
    opts.fixed = {[4]=true}; plan(); H.eq(calls,4)
    opts.row_accept = function() return true end
    plan(); H.eq(calls,5)
    opts.row_accept = nil
    data["orbitui-shelf-rows-v1.json"] = "incomplete"
    plan(); H.eq(calls,6)
    plan(); H.eq(calls,6)
    opts.row_accept = function() return true end
    opts.row_constraints = { ordinary={0,0,0,0,0,0}, authors={0,0,0,0,0,0}, ends={} }
    plan(); plan(); H.eq(calls,7)
    opts.row_constraints.ends[2] = {}
    plan(); H.eq(calls,8)
    layout.balanceRows = native
end)
H.test("restart reuses only visible scaled covers from matching walks and restores a scoped cursor", function()
    local order = require("core/orbitui_folder_order")
    local walk, loaded = {}, {}
    for i=1,20 do walk[i] = { fp="/vol/"..i, mtime=10, size=i } end
    local repo = { visitCoverHints=function(wanted, emit)
        for i,row in ipairs(walk) do if wanted[row.fp] then emit(i,row); emit(i,row) end end
    end }
    package.loaded["lib/bookshelf_scaled_cover_cache"]={ has=function(_,fp)
        loaded[#loaded+1]=fp; return true
    end }
    local w={profile_key="comics", _restore_profile_page="comics", width=1264,height=1680,
        _cursor=9, _spineSkip=function() return 0 end,
        _spine_fetch_cache={key="shelf",items_sig="ordered-members"}}
    order.saveCovers("comics",{["/vol/9"]=true,["/vol/11"]=true,["/vol/19"]=true},repo,w)
    w._cursor=1
    order.restorePage(w,walk)
    H.eq(w._cursor,9)
    w._cursor,w.width=1,1680
    order.restorePage(w,walk); H.eq(w._cursor,1)
    w.width,w._spine_fetch_cache.key=1264,"other"
    order.restorePage(w,walk); H.eq(w._cursor,1)
    w._spine_fetch_cache.key,w._spine_fetch_cache.items_sig="shelf","different"
    order.restorePage(w,walk); H.eq(w._cursor,1)
    walk[9].mtime=11
    local work={budget={covers=1},checkpoint=function() end}
    order.warmCovers(walk,work); H.eq(#loaded,1); H.eq(loaded[1],"/vol/11")
    work.budget.covers=16
    order.warmCovers(walk,work); H.eq(#loaded,2); H.eq(loaded[2],"/vol/19")
    data["orbitui-visible-comics-v1.json"]="corrupt"
    order.warmCovers(walk,{budget={covers=6}}); H.eq(#loaded,2)
end)
H.finish()
