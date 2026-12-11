-- Exercise the real keyed cache and OPF reader across simulated restarts.
package.path = "./?.lua;" .. package.path
local t = dofile("tests/_helpers.lua").runner()
local loads = 0
local files, stat, commands, fail_read, fail_disk, now, opf, mkdirs
local original_popen, original_time = io.popen, os.time
local default_opf = [[<metadata>
    <dc:creator opf:role="aut">Author</dc:creator>
    <meta name="bookorbit:subtitle" content="Subtitle" />
    <meta name="calibre:series" content="Series" />
    <meta name="calibre:series_index" content="3" />
</metadata>]]
package.loaded["datastorage"] = { getDataDir = function() return "/cache-test" end }
package.loaded["libs/libkoreader-lfs"] = {
    mkdir = function() mkdirs = mkdirs + 1; return true end,
    attributes = function(_, key) return key and stat and stat[key] or stat end,
    dir = function(path)
        local names = {}
        for fp in pairs(files) do
            if fp:sub(1, #path) == path then names[#names + 1] = fp:sub(#path + 1) end
        end
        local i = 0
        return function() i = i + 1; return names[i] end
    end,
}
package.loaded["persist"] = { new = function(_, opts)
    return {
        load = function() loads = loads + 1; if fail_disk then error("read failure") end; return files[opts.path] end,
        save = function(_, value)
            if fail_disk then error("write failure") end
            files[opts.path] = value; return true
        end,
        delete = function() files[opts.path] = nil end,
    }
end }
io.popen = function(cmd)
    commands = commands + 1
    if fail_read then error("unzip unavailable") end
    local data = cmd:find("META-INF/container.xml", 1, true)
        and '<container><rootfile full-path="OEBPS/content.opf"/></container>' or opf
    return { lines = function()
        local sent = false
        return function() if not sent then sent = true; return data end end
    end, close = function() end }
end
os.time = function() return now end
local function restart() return dofile("lib/bookshelf_epub_metadata.lua") end
local function reset()
    files, stat = {}, { modification = 100, size = 1000 }
    commands, mkdirs, now, fail_read, fail_disk, opf = 0, 0, 1000, false, false, default_opf
    return restart()
end

t.test("all fallback fields share one extraction, then survive restart without unzip", function()
    local m = reset()
    assert(m.authorCreatorsForFile("/a.epub")[1] == "Author")
    assert(m.subtitleForFile("/a.epub") == "Subtitle")
    local name, n = m.seriesForFile("/a.epub")
    assert(name == "Series" and n == "3" and commands == 2)
    m = restart()
    local authors = m.authorCreatorsForFile("/a.epub")
    authors[1] = "modified by caller"
    assert(m.authorCreatorsForFile("/a.epub")[1] == "Author")
    assert(m.subtitleForFile("/a.epub") == "Subtitle" and commands == 2)
end)

t.test("file size or mtime changes invalidate persisted metadata", function()
    local m = reset()
    m.subtitleForFile("/a.epub")
    stat.size = 1001
    assert(restart().subtitleForFile("/a.epub") == "Subtitle" and commands == 4)
    stat.modification = 101
    assert(restart().subtitleForFile("/a.epub") == "Subtitle" and commands == 6)
end)

t.test("successful absence of optional fields is persisted too", function()
    local m = reset()
    opf = "<metadata><dc:title>Plain book</dc:title></metadata>"
    assert(m.subtitleForFile("/a.epub") == nil)
    assert(restart().subtitleForFile("/a.epub") == nil and commands == 2)
end)

t.test("transient extraction failures retry and never poison disk cache", function()
    local m = reset()
    fail_read = true
    assert(m.subtitleForFile("/a.epub") == nil and next(files) == nil)
    local before = commands
    fail_read = false
    assert(m.subtitleForFile("/a.epub") == nil and commands == before)
    now = now + 61
    assert(m.subtitleForFile("/a.epub") == "Subtitle" and commands == before + 2)
    assert(restart().subtitleForFile("/a.epub") == "Subtitle" and commands == before + 2)
end)

t.test("single-book and global invalidation work across restart", function()
    local m = reset()
    m.subtitleForFile("/a.epub"); m.subtitleForFile("/b.epub")
    m = restart()
    m.invalidate("/a.epub")
    m.subtitleForFile("/b.epub")
    assert(commands == 4)
    m.subtitleForFile("/a.epub")
    assert(commands == 6)
    restart().invalidate()
    assert(next(files) == nil, "unread previous-session entries survived clear")
    restart().subtitleForFile("/b.epub")
    assert(commands == 8)
end)

t.test("missing stat and failing disk still allow metadata reads", function()
    local m = reset()
    stat = nil
    assert(m.subtitleForFile("/a.epub") == "Subtitle" and next(files) == nil)
    stat = { modification = 100, size = 1000 }
    fail_disk = true
    assert(restart().subtitleForFile("/a.epub") == "Subtitle")
    assert(next(files) == nil)
end)

t.test("wrong key, wrong schema, invalid fields and corrupt data are cache misses", function()
    for _, corrupt in ipairs{
        function(v) v.key = "/other.epub" end,
        function(v) v.version = -1 end,
        function(v) v.value.authors = { {} } end,
        function(v) v.value.subtitle = false end,
        function(v) v.value.stat_key = "outdated" end,
        function(v) v.value = "not a table" end,
    } do
        local m = reset()
        m.subtitleForFile("/a.epub")
        corrupt(select(2, next(files)))
        assert(restart().subtitleForFile("/a.epub") == "Subtitle" and commands == 4)
    end
end)

t.test("cache directories are created once per store, with isolated namespaces", function()
    reset()
    local Cache = require("lib/bookshelf_keyed_cache")
    local a, b = Cache.new("one", 1), Cache.new("two", 1)
    assert(a.write("same", { n = 1 }))
    assert(a.write("different", { n = 2 }))
    assert(mkdirs == 2, "each entry attempted directory creation")
    assert(b.write("same", { n = 3 }))
    assert(a.read("same").n == 1 and b.read("same").n == 3)
    files["/cache-test/cache/bookshelf/one/not-cache.txt"] = "keep"
    Cache.new("one", 1).clear()
    assert(not a.read("same") and b.read("same").n == 3)
    assert(files["/cache-test/cache/bookshelf/one/not-cache.txt"] == "keep")
end)

local scheduled
package.loaded["ui/uimanager"] = {
    scheduleIn = function(_, delay, cb)
        assert(delay > 0 and not scheduled, "expected one deferred write")
        scheduled = cb
    end,
}
local function scan(m)
    for i = 1, 80 do
        assert(m.seriesForFile("/" .. i .. ".epub") == "Series")
    end
end
local function flush()
    local cb = assert(scheduled)
    scheduled = nil
    cb()
end

t.test("one deferred snapshot replaces per-volume reads on a later scan", function()
    local m = reset()
    scan(m)
    assert(commands == 160)
    flush()
    loads = 0
    scan(restart())
    assert(commands == 160 and loads == 16 and not scheduled)
end)

t.test("a stale or malformed bulk row falls back to the file cache or fresh OPF", function()
    local m = reset()
    scan(m)
    flush()
    for _, entry in pairs(files) do
        if entry.value["/80.epub"] then
            entry.value["/80.epub"] = { stat_key = "100:1000", parsed = true, authors = false }
        end
    end
    m = restart()
    scan(m)
    assert(commands == 160)
    flush()
    stat.size = 999
    opf = default_opf:gsub("Series", "Revised")
    assert(m.seriesForFile("/80.epub") == "Revised" and commands == 162)
    flush()
    m = restart()
    for i = 1, 15 do m.seriesForFile("/" .. i .. ".epub") end
    assert(m.seriesForFile("/80.epub") == "Revised" and not scheduled)
end)

t.test("invalidating before or after a scheduled write cannot resurrect old metadata", function()
    local m = reset()
    scan(m)
    m.invalidate("/80.epub")
    flush()
    scan(restart())
    assert(commands == 162)
    flush()
    m = restart()
    m.invalidate("/80.epub")
    scan(m)
    assert(commands == 164)
    m.invalidate()
    flush()
    assert(next(files) == nil)
end)

t.test("native archive reads the declared OPF, handles reverse order and closes on errors", function()
    local closed, extracts, visits = 0, 0, 0
    local container, path = "META-INF/container.xml", "Book & Series.opf"
    local data = { [path] = default_opf, [container] = [[<rootfile full-path='Book &amp; Series.opf'/>]] }
    local order = { container, path, "last" }
    local reader = {}
    function reader:new() return self end
    function reader:open() self.entries = {}; return true end
    function reader:iterate()
        local i = 0
        return function()
            i = i + 1
            local name = order[i]
            if not name then return end
            visits = visits + 1
            local e = { path = name, mode = "file", size = #(data[name] or "") }
            self.entries[name] = e
            return e
        end
    end
    function reader:extractToMemory(key) extracts = extracts + 1; return data[key] end
    function reader:close() closed = closed + 1 end
    package.loaded["ffi/archiver"] = { Reader = reader }
    local m = reset()
    assert(m.seriesForFile("/1.EPUB") == "Series" and visits == 2 and closed == 1)
    order = { path, container }
    assert(m.seriesForFile("/2.epub") == "Series" and visits == 4 and closed == 2)
    data[path] = string.rep("a", 1024 * 1024 + 1)
    assert(not m.seriesForFile("/3.epub") and closed == 3 and extracts == 5 and commands == 0)
    reader.iterate = function() error("unsupported archive API") end
    assert(m.seriesForFile("/4.epub") == "Series" and closed == 4 and commands == 2)
    package.loaded["ffi/archiver"] = nil
end)

t.test("a delayed scan write yields to reading and can be rebuilt after restart", function()
    local m = reset()
    scan(m)
    package.loaded["apps/reader/readerui"] = { instance = {} }
    flush()
    package.loaded["apps/reader/readerui"] = nil
    loads = 0
    scan(restart())
    assert(loads == 81 and commands == 160)
    flush()
    loads = 0
    scan(restart())
    assert(loads == 16 and commands == 160)
end)

t.test("the deferred copy is bounded and uncopied books retain their own cache", function()
    local m = reset()
    for i = 1, 4200 do assert(m.seriesForFile("/" .. i .. ".epub") == "Series") end
    flush()
    local count = 0
    for _, entry in pairs(files) do
        if entry.key == "orbitui-epub-scan-v1" then
            for _ in pairs(entry.value) do count = count + 1 end
        end
    end
    assert(count == 4096)
    m = restart()
    for i = 1, 4200 do assert(m.seriesForFile("/" .. i .. ".epub") == "Series") end
    assert(commands == 8400)
    flush()
end)

io.popen, os.time = original_popen, original_time
t.done()
