local root = os.getenv("ORBITUI_TEST_ROOT") or "."
package.path = root .. "/?.lua;./?.lua;" .. package.path
local H = require("tests/helpers")
local Host = require("core/orbitui_host")
local function read(path)
    local f = assert(io.open(path, "rb")); local text = f:read("*a"); f:close(); return text
end
local function compile(code, env)
    env = setmetatable(env or {}, { __index = _G })
    if setfenv then return setfenv(assert(loadstring(code)), env)() end
    return assert(load(code, "library performance", "t", env))()
end
local function fixture()
    local calls, generation = 0, 1
    local repo = {}
    for _, key in ipairs({ "invalidateWalkCache", "invalidateSeriesCache", "invalidateLightMeta",
            "invalidateBookCache", "invalidateCalibreCache", "lightMetaReady", "forgetBook" }) do
        repo[key] = function(...) generation = generation + 1; return nil, select("#", ...), nil end
    end
    Host.shareLightMetadata(repo)
    local rows = { a = { title = "A" }, b = { title = "B" } }
    local function build(fp, info)
        calls = calls + 1
        return { filepath = fp, title = info.title, authors = { "Author" },
            genres = { "Fiction" }, calibre = { custom = { "value" } }, generation = generation }
    end
    return repo, rows, build, function() return calls end
end
H.test("two scopes derive text once but own independent records and nested metadata", function()
    local repo, rows, build, calls = fixture()
    local one = repo.deriveLightRecord("a", rows.a, rows, build)
    local two = repo.deriveLightRecord("a", rows.a, rows, build)
    H.eq(calls(), 1); assert(one ~= two and one.authors ~= two.authors)
    one._status, one.title, one.authors[1], one.calibre.custom[1] = "finished", "changed", "changed", "changed"
    H.eq(two.title, "A"); H.eq(two._status, nil); H.eq(two.authors[1], "Author")
    H.eq(repo.deriveLightRecord("a", rows.a, rows, build).calibre.custom[1], "value")
end)
H.test("all native invalidation routes keep returns and force fresh derivation", function()
    for _, key in ipairs({ "invalidateWalkCache", "invalidateSeriesCache", "invalidateLightMeta",
            "invalidateBookCache", "invalidateCalibreCache", "lightMetaReady", "forgetBook" }) do
        local repo, rows, build, calls = fixture()
        repo.deriveLightRecord("a", rows.a, rows, build)
        local a, b, c = repo[key](nil, "a", nil)
        H.eq(a, nil); H.eq(b, 3); H.eq(c, nil)
        H.eq(repo.deriveLightRecord("a", rows.a, rows, build).generation, 2)
        H.eq(calls(), 2)
    end
end)
H.test("row replacement batch replacement and expiry cannot freeze old text", function()
    local repo, rows, build, calls = fixture()
    local old_time, now = os.time, 100
    os.time = function() return now end
    local ok, err = pcall(function()
        H.eq(repo.deriveLightRecord("a", rows.a, rows, build).title, "A")
        rows.a = { title = "Replaced" }
        H.eq(repo.deriveLightRecord("a", rows.a, rows, build).title, "Replaced")
        local other = { a = rows.a }
        repo.deriveLightRecord("a", other.a, other, build); H.eq(calls(), 3)
        now = 160
        repo.deriveLightRecord("a", other.a, other, build); H.eq(calls(), 4)
    end)
    os.time = old_time; assert(ok, err)
end)
H.test("failed derivation retries and preserves the original error object", function()
    local repo, rows = fixture()
    local reason, calls = {}, 0
    local build = function() calls = calls + 1; if calls == 1 then error(reason) end; return { title = "Recovered" } end
    local ok, err = pcall(repo.deriveLightRecord, "a", rows.a, rows, build)
    H.eq(ok, false); H.eq(err, reason)
    H.eq(repo.deriveLightRecord("a", rows.a, rows, build).title, "Recovered"); H.eq(calls, 2)
end)
H.test("the shared metadata window is bounded at 4096 and installation is idempotent", function()
    local repo, rows, build, calls = fixture()
    local first = repo.deriveLightRecord
    Host.shareLightMetadata(repo); H.eq(repo.deriveLightRecord, first)
    for i = 1, 4097 do repo.deriveLightRecord(tostring(i), rows.a, rows, build) end
    H.eq(calls(), 4097)
    repo.deriveLightRecord("4097", rows.a, rows, build); H.eq(calls(), 4097)
    repo.deriveLightRecord("1", rows.a, rows, build); H.eq(calls(), 4098)
end)

H.test("cold snapshots save outside the opening call and ignore obsolete rows and the active reader", function()
    local source = H.componentSource(root, "lib/bookshelf_book_repository")
    local persist = assert(source:match("(function Repo%._persistColdRows.-\nend)"))
    local version, pending, writes = "v1", {}, {}
    local entry = { rows = {} }
    local reader = {}
    local env = {
        Repo = { orbitui_defer_lightmeta_write = true }, _light_meta_rows_cache = entry,
        _lightmeta_refresh = {}, _bimDbFingerprint = function() return version end,
        _saveRowSnapshot = function(rows, id) writes[#writes + 1] = { rows, id } end,
        package = { loaded = { ["ui/uimanager"] = { scheduleIn = function(_, delay, fn)
            assert(delay > 0); pending[#pending + 1] = fn
        end }, ["apps/reader/readerui"] = reader } },
    }
    local write = compile(persist .. "\nreturn Repo._persistColdRows", env)
    write(entry); H.eq(#writes, 0)
    pending[1](); H.eq(#writes, 1); H.eq(writes[1][1], entry.rows); H.eq(writes[1][2], "v1")
    write(entry); version = "v2"; pending[2](); H.eq(#writes, 1)
    write(entry); reader.instance = {}; pending[3](); H.eq(#writes, 1)
    reader.instance = nil
    write(entry); env._light_meta_rows_cache = {}; pending[4](); H.eq(#writes, 1)
end)

-- Actual repository, native light-map producer and scope guards; only primitive
-- filesystem/BIM/persistence services use the existing component fixture.
local map = dofile(root .. "/core/orbitui_module_map.lua")
for name in pairs(map) do
    if not package.loaded[name] then package.preload[name] = function() return H.componentModule(root, name) end end
end
local source_fixture = read("components/bookshelf/tests/_test_lightmeta_lazy.lua")
local prefix = assert(source_fixture:match("^(.-)local Repo = dofile"))
local f = compile(prefix .. "\nreturn { books = BOOKS, derivations = function() return derivations end }", {
    dofile = function(path)
        if path == "tests/_helpers.lua" then return dofile("components/bookshelf/tests/_helpers.lua") end
        return dofile(path)
    end,
})
G_reader_settings.readSetting = function(_, key) if key == "home_dir" then return "/" end end
local repo = H.componentModule(root, "lib/bookshelf_book_repository")
Host.shareLightMetadata(repo)
H.test("validated folder walks reuse sorted pages until the repository changes", function()
    local native, builds = repo._orderFolderSections, 0
    repo._orderFolderSections = function(...)
        builds = builds + 1
        return native(...)
    end
    local function page(offset)
        return repo.getFolderSections(5, offset, { { key = "title" } },
            { roots = { "/home" } }, nil, { light_only = true })
    end
    local first = page(0)
    local other = page(5)
    H.eq(builds, 1); H.eq(#first, 5); H.eq(#other, 5)
    assert(first[1].filepath ~= other[1].filepath)
    first[1].title = "changed on screen"
    assert(page(0)[1].title ~= first[1].title)
    local generation = repo.dataGeneration()
    repo.invalidateStatsCache(first[1].filepath)
    H.eq(repo.dataGeneration(), generation + 1)
    repo.invalidateProgressCache(first[1].filepath)
    H.eq(repo.dataGeneration(), generation + 2)
    repo.invalidateReadStateCache()
    H.eq(page(0)[1].filepath, first[1].filepath)
    H.eq(builds, 1)
    repo.invalidateProgressCache()
    page(0)
    H.eq(builds, 2)
    repo.invalidateWalkCache()
    page(0)
    H.eq(builds, 3)
    repo._orderFolderSections = native
end)

H.test("real scoped shelf and global series-box lookup reuse derivation without widening scope", function()
    local out, total = repo.getFolderSections(100, 0, { { key = "title" } },
        { roots = { "/home" } }, nil, { light_only = true })
    H.eq(total, #f.books); H.eq(#out, #f.books)
    local before = f.derivations()
    for i, fp in ipairs(f.books) do
        local book = assert(repo.lightMetaFor(fp))
        H.eq(book.title, "Book " .. i); assert(book ~= out[i])
    end
    H.eq(f.derivations(), before, "series boxes must not re-probe every sidecar")
    H.eq(total, 40)
    repo.invalidateLightMeta()
    assert(repo.lightMetaFor(f.books[1])); H.eq(f.derivations(), before + 1)
end)

H.test("a refreshed scoped map derives edits and later first-lookups from the new batch", function()
    local refresh = require("lib/bookshelf_lightmeta_refresh")
    local a, b, c = f.books[1], f.books[2], f.books[3]
    local one, two = repo.lightMetaFor(a), repo.lightMetaFor(b)
    local entry = repo._lm_memo.entry
    rawset(entry.map, c, nil)
    local rows = {}
    for path, row in pairs(entry.rows) do rows[path] = row end
    rows[b] = { title = "Edited volume" }; rows[c] = { title = "Newly indexed" }
    local before = f.derivations()
    refresh.replaceRows({ scope = entry }, rows)
    H.eq(f.derivations(), before)
    H.eq(repo.lightMetaFor(a), one)
    H.eq(repo.lightMetaFor(b).title, "Edited volume")
    assert(repo.lightMetaFor(b) ~= two)
    H.eq(repo.lightMetaFor(c).title, "Newly indexed")
    H.eq(f.derivations() - before, 2)
    repo.invalidateLightMeta()
end)

H.test("full native flat producer sorts once cold and not again on warm browse pages", function()
    local Query = require("core/orbitui_shelf_query")
    local Adapter = require("adapters/orbitui_shelf_sort")
    local Engine = require("lib/bookshelf_sort_engine")
    local old_resolve, old_repo, native_sort = Query.resolve,
        package.loaded["lib/bookshelf_book_repository"], Engine.sort
    local calls, scope = 0, { roots = { "/home" } }
    Query.resolve = function() return {source={kind="library"}, scope=scope} end
    package.loaded["lib/bookshelf_book_repository"] = repo
    Engine.sort = function(...) calls = calls + 1; return native_sort(...) end
    repo.invalidateBookCache("sort performance fixture")
    local cold = Adapter.browseBooks({}, {sort="title"}, false, false)
    H.eq(calls, 1); H.eq(#cold, 40)
    calls = 0
    local warm = Adapter.browseBooks({}, {sort="title"}, false, false)
    H.eq(calls, 0); H.eq(#warm, #cold)
    for i, b in ipairs(warm) do H.eq(b.filepath, cold[i].filepath); H.eq(b.cover_bb, nil) end
    scope = {roots={"/not-this-library"}}
    H.eq(#Adapter.browseBooks({}, {sort="title"}, false, false), 0)
    scope = {roots={"/home"}}
    calls = 0
    Adapter.browseBooks({}, {sort="author"}, false, true)
    H.eq(calls, 0, "bookcase owns the one block sort; producer must not sort flat books first")
    local native_progress = repo.readProgress
    repo.readProgress = function(fp) return fp == f.books[1] and .5 or 0, "reading" end
    local filtered = Adapter.browseBooks({}, {sort="title", filter="reading"}, false, false)
    H.eq(#filtered, 1); H.eq(filtered[1].filepath, f.books[1])
    repo.readProgress = function() return 1, "complete" end
    repo.invalidateProgressCache()
    H.eq(#Adapter.browseBooks({}, {sort="title", filter="reading"}, false, false), 0)
    repo.readProgress, Query.resolve, Engine.sort = native_progress, old_resolve, native_sort
    package.loaded["lib/bookshelf_book_repository"] = old_repo
end)

H.test("full native series pages reuse order and retire it on progress, metadata and group invalidation", function()
    local Adapter = require("adapters/orbitui_shelf_sort")
    local native_derive, native_sort, native_spine = repo.deriveLightRecord, table.sort, repo.spine_light
    local Store = package.loaded["lib/bookshelf_settings_store"]
    local native_generation, native_save, nav_generation = Store.generation, Store.saveDeferred, 1
    Store.generation = function() return nav_generation end
    Store.saveDeferred = function() nav_generation = nav_generation + 1 end
    local method = assert(read(root .. "/components/bookshelf/lib/bookshelf_widget.lua")
        :match("(function BookshelfWidget:_persistNavState%(%).-)\nend")) .. "\nend"
    local persist = compile(method .. "\nreturn BookshelfWidget._persistNavState",
        {BookshelfWidget={}, BookshelfSettings=Store})
    local navigation = {chip="series", _cursor=1, page=1,
        _serializeDrillPath=function() return {} end, _scheduleNavFlush=function() end}
    persist(navigation)
    local name, calls = "Series A", 0
    repo.deriveLightRecord = function(fp, info, rows, build)
        local b = native_derive(fp, info, rows, build)
        local n = tonumber(fp:match("b(%d+)"))
        b.series_name, b.series_num = n <= 20 and name or "Series Z", n
        return b
    end
    Adapter.repository(repo)
    repo.spine_light = true
    repo.invalidateWalkCache()
    local priority, scope = {{key="title"}}, {roots={"/home"}}
    table.sort = function(...) calls = calls + 1; return native_sort(...) end
    local ok, err = pcall(function()
        local first, total = repo.getSeriesGroups(1, 0, priority, scope, nil, {light_only=true})
        assert(calls > 0); H.eq(total, 2); H.eq(first[1].series_name, "Series A")
        first[1]._orbitui_shelf_sort.title = "Caller mutation"
        calls = 0
        navigation._cursor, navigation.page = 2, 2
        persist(navigation)
        H.eq(nav_generation, 9, "real nav method performs four deferred setting saves per page")
        local second = repo.getSeriesGroups(1, 1, priority, scope, nil, {light_only=true})
        H.eq(calls, 0, "unrelated saved cursor/page must not expire sorted series")
        H.eq(second[1].series_name, "Series Z")
        first = repo.getSeriesGroups(1, 0, priority, scope, nil, {light_only=true})
        H.eq(calls, 0); H.eq(first[1]._orbitui_shelf_sort.title, "Series A")
        repo.invalidateProgressCache(f.books[1]); calls = 0
        repo.getSeriesGroups(1, 0, priority, scope, nil, {light_only=true})
        assert(calls > 0, "same shape token but new data generation must retire keys")
        repo.invalidateSeriesCache(); calls = 0
        repo.getSeriesGroups(1, 0, priority, scope, nil, {light_only=true})
        assert(calls > 0, "new native shape identity must not hit an old order")
        name = "Series B"; repo.invalidateLightMeta(); repo.invalidateSeriesCache(); calls = 0
        first = repo.getSeriesGroups(1, 0, priority, scope, nil, {light_only=true})
        assert(calls > 0); H.eq(first[1]._orbitui_shelf_sort.title, "Series B")
        local outside, outside_total = repo.getSeriesGroups(1, 0, priority,
            {roots={"/not-this-library"}}, nil, {light_only=true})
        H.eq(#outside, 0); H.eq(outside_total, 0)
    end)
    table.sort, repo.deriveLightRecord, repo.spine_light = native_sort, native_derive, native_spine
    Store.generation, Store.saveDeferred = native_generation, native_save
    repo.invalidateWalkCache()
    assert(ok, err)
end)

-- Actual label-counterfactual method and native protected pin. No replacement
-- renderer or geometry approximation is used by the optimization.
local widget_source = read(root .. "/components/bookshelf/lib/bookshelf_widget.lua")
local pin = assert(widget_source:match("local _covers_pin = 0\n(.-)\n%-%- _itemFilepath"))
local body = assert(widget_source:match("function BookshelfWidget:_ensureGridLabels%(%)\n(.-)\nend\n"))
local env = { Repo = {}, require = function(name)
    if name == "lib/bookshelf_tab_model" then return { getById = function() end } end
    error(name)
end }
local ensure = compile("local _covers_pin = 0\n" .. pin .. "\nreturn function(self)\n" .. body .. "\nend", env)
H.test("the layout probe requests only text and restores cursor and flags even after a failed fetch", function()
    for _, failure in ipairs({ false, true }) do
        env.Repo.suppress_covers, env.Repo.spine_light = "prior-cover", "prior-light"
        local w = { _cursor = 23, _gridLabelsKey = function() return "fixture" end,
            _fetchChipItems = function(self)
                H.eq(self._cursor, 1); H.eq(env.Repo.suppress_covers, true); H.eq(env.Repo.spine_light, true)
                if failure then error("temporary metadata fault") end
                return { { kind = "folder", label = "Manga" } }, 40
            end,
            _noteGridLabels = function(_, items, windowed)
                H.eq(items[1].label, "Manga"); H.eq(windowed, true)
            end }
        ensure(w)
        H.eq(w._cursor, 23); H.eq(env.Repo.suppress_covers, "prior-cover"); H.eq(env.Repo.spine_light, "prior-light")
    end
end)
H.test("device-reviewed Bookshelf menu labels support Swedish and unchanged English", function()
    local translate = require("core/orbitui_i18n")
    for english, swedish in pairs({ ["Close Bookshelf"] = "Stäng Bookshelf",
            ["Edit shelves…"] = "Redigera hyllor…", ["Hardcover enrichment"] = "Metadata från Hardcover" }) do
        H.eq(translate(english, "sv"), swedish); H.eq(translate(english, "en"), english)
    end
end)
H.test("detailed list rows measure a shared font face once and remeasure a new face", function()
    local deps = { "infra/sui_i18n", "ffi/util", "ui/widget/textwidget" }
    local prior, measurements, frees = {}, 0, 0
    for _, key in ipairs(deps) do prior[key] = package.loaded[key] end
    package.loaded[deps[1]], package.loaded[deps[2]] = {}, {}
    package.loaded[deps[3]] = { new = function(_, args)
        measurements = measurements + 1
        return { getSize = function() return { h = args.face.height } end, free = function() frees = frees + 1 end }
    end }
    local rows = dofile(root .. "/components/simpleui/features/library/sui_list_rows.lua")
    local regular, large = { height = 23 }, { height = 38 }
    for _i = 1, 100 do H.eq(rows.lineHeight(regular), 23); H.eq(rows.lineHeight(large), 38) end
    H.eq(measurements, 2); H.eq(frees, 2)
    for _, key in ipairs(deps) do package.loaded[key] = prior[key] end
end)
H.test("volume discovery accepts mixed case and skips unrelated words", function()
    local source = H.componentSource(root, "lib/bookshelf_book_repository")
    local code = assert(source:match("(local function looksLikeNumberedVolume.-\nend)"))
    local numbered = compile(code .. "\nreturn looksLikeNumberedVolume")
    for _, name in ipairs({ "Manga/Vol. 02.epub", "evolution/VoLuMe 3.epub", "vol4", "Book # 5" }) do
        assert(numbered(name), name)
    end
    for _, name in ipairs({ "Evol3", "An involuntary walk", "volumes", "Vol.", "Volume X" }) do
        assert(not numbered(name), name)
    end
end)
H.test("folder fetches recognise standalone filters with a nil scope", function()
    local old = G_reader_settings.readSetting
    G_reader_settings.readSetting = function(_, key) if key == "home_dir" then return "/home" end end
    local opts = { light_only = true, root = "/home" }
    local function count(filter, scope)
        local _, total = repo.getFolderSections(100, 0, {{key="title"}}, scope, filter, opts)
        return total
    end
    H.eq(count(nil), 40)
    for _, filter in ipairs({ { series_membership = "in_series" }, { genres_all = { mystery = true } } }) do
        H.eq(count(filter, { roots = { "/home" } }), 0)
        H.eq(count(filter), 0)
    end
    G_reader_settings.readSetting = old
end)
H.test("filtered shelves compile once for all sections and retain matching volumes", function()
    local filter = require("lib/bookshelf_filter")
    local original, calls = filter.compile, 0
    filter.compile = function(...)
        calls = calls + 1
        return original(...)
    end
    local source = { root = "/home", walk = {}, metadata = {} }
    for i = 1, 12 do
        for j = 1, 3 do
            local fp = "/home/" .. i .. "/" .. j .. ".epub"
            source.walk[#source.walk + 1] = { fp = fp, mtime = i, size = j }
            source.metadata[fp] = { filepath = fp, series_name = j > 1 and "Series" or nil }
        end
    end
    local ordered = repo._orderFolderSections({ source }, true, {}, { series_membership = "in_series" },
        function() return true end)
    filter.compile = original
    H.eq(#ordered, 24)
    H.eq(calls, 1)
end)
H.test("forgetting an extracted book also evicts its derived metadata in every scope", function()
    local fp = f.books[1]
    local first = repo.lightMetaFor(fp)
    local function scoped()
        local rows = repo.getFolderSections(100, 0, {{key="title"}}, { roots = { "/home" } }, nil,
            { light_only = true })
        for _, row in ipairs(rows) do if row.filepath == fp then return row end end
    end
    H.eq(first.title, "Book 1")
    H.eq(scoped().title, "Book 1")
    repo.forgetBook(fp)
    H.eq(repo.batchRowFor(fp), nil)
    assert(repo.lightMetaFor(fp).title ~= first.title, "stale global title")
    assert(scoped().title ~= first.title, "stale profile title")
    repo.invalidateLightMeta()
end)
H.test("the direct light-metadata shortcut expires with its backing map", function()
    assert(repo.lightMetaFor(f.books[1]))
    local expired = repo._lm_memo.entry
    expired.expires_at = 0
    assert(repo.lightMetaFor(f.books[1]))
    assert(repo._lm_memo.entry ~= expired)
end)
H.test("Manga speculation requires free memory and sufficient battery or charging", function()
    local old_util, old_device = package.loaded.util, package.loaded.device
    local power, free, capacity, plugged = {}, 256, 65, false
    function power:getCapacity() return capacity end
    function power:isCharging() return plugged end
    package.loaded.device = { getPowerDevice = function() return power end }
    package.loaded.util = { calcFreeMem = function() return free*1024*1024, 1024*1024*1024 end }
    H.eq(Host.allowMangaWarm(), true)
    H.eq(Host.shelfWarmBudget().covers,16)
    capacity = 40; H.eq(Host.shelfWarmBudget().covers,2)
    capacity = 55; H.eq(Host.shelfWarmBudget().records,2048)
    capacity = 15; H.eq(Host.allowMangaWarm(), false)
    plugged = true; H.eq(Host.allowMangaWarm(), true)
    free = 128; H.eq(Host.allowMangaWarm(), false)
    free = nil; H.eq(Host.allowMangaWarm(), false)
    free, plugged, capacity = 350, false, nil; H.eq(Host.allowMangaWarm(), false)
    package.loaded.util, package.loaded.device = old_util, old_device
end)
H.test("Manga idle slices reuse prepared volumes and stop on invalidation", function()
    local src = H.componentSource(root, "lib/bookshelf_book_repository")
    local method = assert(src:match("(function Repo%._warmManga.-\nend)"))
    local n, epoch, ticks = 0, 2, 0
    local cache = setmetatable({ a={} }, { __index = function(t,k) n=n+1; t[k]={}; return t[k] end })
    local env = { Repo={cacheEpoch=function() return epoch end,allowMangaWarm=function() return true end},
        _gettime=function() return 0 end,
        _getLightMetaCache=function(home,depth,only)
            assert(only and home=="/manga" and depth==3)
            return cache
        end }
    compile(method, env)
    env.Repo._warmManga("/manga",3,{"a",{fp="b"},"c","d"},{checkpoint=function()
        ticks=ticks+1
        if ticks==3 then epoch=epoch+1 end
    end})
    H.eq(n,1); assert(rawget(cache,"b")); H.eq(rawget(cache,"c"),nil)
    local walk = { "a", "b", "c" }
    local work = { startup = true, checkpoint = function() ticks = ticks + 1 end }
    env.Repo._warmManga("/manga",3,walk,work)
    local completed = ticks
    work.startup = nil
    env.Repo._warmManga("/manga",3,walk,work)
    H.eq(ticks, completed)
    epoch = epoch + 1
    env.Repo._warmManga("/manga",3,walk,work)
    H.eq(ticks, completed + #walk)
end)
H.test("repository metadata completion patches the validated query and exposes the new title", function()
    repo.invalidateLightMeta()
    require("adapters/orbitui_shelf_sort").repository(repo)
    local builds, patches = 0, 0
    local build, patch = repo._orderFolderSections, repo.patchShelfSections
    repo._orderFolderSections = function(...) builds = builds+1; return build(...) end
    repo.patchShelfSections = function(...) patches = patches+1; return patch(...) end
    local function page()
        return repo.getFolderSections(40, 0, {{key="title"}}, {roots={"/home"}}, nil, {light_only=true})
    end
    local before = page()
    local fp = before[5].filepath
    local bim = package.loaded.bookinfomanager
    local get = bim.getBookInfo
    bim.getBookInfo = function() return {title="AAAAA changed", has_meta=true} end
    repo.lightMetaReady({[fp]=true})
    local after = page()
    H.eq(builds, 1); H.eq(patches, 1)
    H.eq(after[1].filepath, fp); H.eq(after[1].title, "AAAAA changed")
    assert(before[5].title ~= after[1].title)
    bim.getBookInfo = get
    repo._orderFolderSections, repo.patchShelfSections = build, patch
end)
H.test("preparing the current book reads only local caches and respects a small budget", function()
    local keys = { "bookshelf_hardcover", "bookshelf_scaled_cover_cache", "bookshelf_fonts",
        "bookshelf_widget", "bookshelf_spine_shelf", "bookshelf_series_box_widget", "bookshelf_hero_regions" }
    local old, calls = {}, {}
    for _, name in ipairs(keys) do
        local key = "lib/" .. name
        old[key] = package.loaded[key]
        package.loaded[key] = {}
    end
    local function hit(v) calls[#calls+1] = v end
    package.loaded["lib/bookshelf_hardcover"] = {
        isAvailable = function() return true end,
        getLink = function(fp) hit(fp); return { book_id = 14, edition_id = 28 } end,
        getCachedRating = function(id) hit(id) end,
        getCachedEnrichment = function(id, edition) hit(id); hit(edition) end,
        refreshBook = function() hit("remote") end,
    }
    package.loaded["lib/bookshelf_scaled_cover_cache"].has = function(_,fp) hit(fp) end
    local r = { currentFilepath = function() return "/hero" end,
        hasCachedStats = function() return false end, enrichStats = function(book) hit(book.filepath) end }
    local work = { checkpoint = function() end, budget = { covers = 16 } }
    Host.prepareShelfIdle(r, work)
    H.eq(table.concat(calls, ","), "/hero,/hero,14,14,28,/hero")
    calls, work.startup = {}, true
    Host.prepareShelfIdle(r, work)
    H.eq(table.concat(calls, ","), "/hero,/hero,14,14,28")
    work.startup = nil
    calls, work.budget.covers = {}, 2
    Host.prepareShelfIdle(r, work)
    H.eq(table.concat(calls, ","), "/hero")
    for _, name in ipairs(keys) do package.loaded["lib/"..name] = old["lib/"..name] end
end)
H.test("cold statistics update only the same visible hero after paint", function()
    local ui = package.loaded["ui/uimanager"]
    local old,regions=package.loaded["lib/bookshelf_book_repository"],package.loaded["lib/bookshelf_hero_regions"]
    local visible, queued, calls, painted = nil, {}, 0, 0
    package.loaded["ui/uimanager"]={getTopmostVisibleWidget=function() return visible end,
        scheduleIn=function(_,_,cb) queued[#queued+1]=cb end}
    package.loaded["lib/bookshelf_hero_regions"]={read=function() return {} end}
    package.loaded["lib/bookshelf_book_repository"]={
        currentFilepath=function() return "/a" end, hasCachedStats=function() return true end,
        enrichStats=function() calls=calls+1 end}
    local w={_shelf_dims={},_hero_card={book={filepath="/a"}},_pending_hero_stats="/a",
        _inputBusyFor=function() return 0 end,
        _swapHeroRightColumnInPlace=function() painted=painted+1 end}
    visible=w
    Host.shelfPainted(w,w); Host.shelfPainted(w,w)
    H.eq(#queued,1); H.eq(calls,0)
    table.remove(queued,1)(); H.eq(calls,1); H.eq(painted,1)
    w._pending_hero_stats="/a"
    Host.shelfPainted(w,w); w._hero_card={book={filepath="/b"}}
    table.remove(queued,1)(); H.eq(calls,1); H.eq(painted,1)
    package.loaded["ui/uimanager"],package.loaded["lib/bookshelf_book_repository"]=ui,old
    package.loaded["lib/bookshelf_hero_regions"]=regions
end)
H.finish()
