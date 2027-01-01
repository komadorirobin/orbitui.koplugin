
-- After the lib/ reorg, internal requires resolve as "lib/bookshelf_X".
-- Add the plugin root to package.path so `require("lib/bookshelf_X")`
-- finds the file at <plugin_root>/lib/bookshelf_X.lua.
package.path = "./?.lua;./?/init.lua;" .. package.path

-- Hardcover's enrichment/ratings caches are SQLite-backed (v2.4.2+); install
-- the in-memory cache fake BEFORE any module that loads bookshelf_hardcover, so
-- buildBookMeta/getAll enrichment reads exercise the real cache paths.
local hccache = dofile("tests/_helpers.lua").install_hardcover_cache_fake()

-- Hardcover.enrichBook/applyMetadata only run when the plugin is live, i.e.
-- Hardcover.isAvailable() -- which pcall-requires the external plugin's API
-- module (absent in CI). Stub it (with a query fn, memoised true on first call)
-- BEFORE bookshelf_hardcover is first required, so the enrichment tests below
-- exercise the plugin-present path. Without this the availability gate (v3.8.8)
-- suppresses all enrichment and the description/cover assertions fail.
package.loaded["hardcover/lib/hardcover_api"] = { query = function() return nil end }

package.loaded["readhistory"] = { hist = {} }
package.loaded["readcollection"] = { coll = { favorites = {} }, default_collection_name = "favorites" }
package.loaded["bookinfomanager"] = {
    getBookInfo = function(_self, fp, _with_cover)
        return _G._test_bim_data and _G._test_bim_data[fp] or nil
    end,
}
package.loaded["docsettings"] = {
    open = function(_self, fp)
        return setmetatable({}, { __index = function(_, k)
            if k == "readSetting" then return function(_, key)
                return _G._test_docsettings_data and _G._test_docsettings_data[fp]
                    and _G._test_docsettings_data[fp][key]
            end end
        end })
    end,
    -- enrichBook's use_cover path looks for a custom .sdr cover; none in tests,
    -- so it falls back to the cached download path.
    findCustomCoverFile = function() return nil end,
    -- KOReader resolves the sidecar wherever the "Book metadata location"
    -- setting puts it (alongside the book, a central dir, or by hash). A book
    -- has a sidecar iff we set up DocSettings data for it -- independent of any
    -- sibling .sdr the lfs stub reports. Models the "dir"/"hash" case (#117).
    hasSidecarFile = function(_self, fp)
        return _G._test_docsettings_data and _G._test_docsettings_data[fp] ~= nil or false
    end,
}
package.loaded["libs/libkoreader-lfs"] = {
    attributes = function(fp, key)
        if key == "modification" then
            return _G._test_mtime and _G._test_mtime[fp] or 0
        end
    end,
}
package.loaded["logger"] = { dbg = function() end, info = function() end, warn = function() end, err = function() end }

-- ISO language name lookup used by bookshelf_lang (required by the repo at
-- load). 3-letter code -> English name, with the real module's code fallback.
package.loaded["ui/data/isolanguage"] = {
    getLocalizedLanguage = function(_self, iso3)
        local N = { eng = "English", deu = "German", fra = "French",
                    jpn = "Japanese", spa = "Spanish", zho = "Chinese" }
        return N[iso3] or iso3
    end,
}

-- BookshelfSettings stub: reads from the same _test_settings table as
-- the G_reader_settings stub, but transparently re-prefixes keys with
-- "bookshelf_". Lets existing tests keep using bookshelf_X keys in
-- _test_settings while production code reads short keys via the store.
local _store_generation = 1
package.loaded["lib/bookshelf_settings_store"] = {
    read   = function(key, default)
        local v = _G._test_settings and _G._test_settings["bookshelf_" .. key]
        if v == nil then return default end
        return v
    end,
    save   = function(key, value)
        _G._test_settings = _G._test_settings or {}
        _G._test_settings["bookshelf_" .. key] = value
        _store_generation = _store_generation + 1
    end,
    delete = function(key)
        if _G._test_settings then _G._test_settings["bookshelf_" .. key] = nil end
        _store_generation = _store_generation + 1
    end,
    flush  = function() end,
    generation = function() return _store_generation end,
    isTrue = function(key)
        return _G._test_settings and _G._test_settings["bookshelf_" .. key] == true
    end,
    nilOrTrue = function(key)
        if not _G._test_settings then return true end
        local v = _G._test_settings["bookshelf_" .. key]
        return v == nil or v == true
    end,
}
_G.G_reader_settings = setmetatable({}, {
    __index = function(_, k)
        if k == "readSetting" then
            return function(_, key)
                return _G._test_settings and _G._test_settings[key]
            end
        end
        if k == "isTrue" then
            return function(_, key)
                return _G._test_settings and _G._test_settings[key] == true
            end
        end
        return nil
    end,
})


-- ── the bit this suite is actually about ────────────────────────────────────
-- A fake Persist, so the walk snapshot can be written by one module instance
-- and read by the next. Repo is loaded with dofile(), so re-loading it gives a
-- fresh module with an empty in-memory walk cache: that IS a restart, which is
-- the only condition under which the snapshot does anything.
local disk = { data = nil, files = {}, saves = 0, loads = 0, deletes = 0 }
package.loaded["persist"] = {
    new = function(_self, opts)
        return {
            load = function() disk.loads = disk.loads + 1; return disk.files[opts.path] end,
            save = function(_s, value)
                disk.saves = disk.saves + 1
                disk.data, disk.files[opts.path] = value, value
                return true
            end,
            delete = function()
                disk.deletes = disk.deletes + 1
                if disk.data == disk.files[opts.path] then disk.data = nil end
                disk.files[opts.path] = nil
                return true
            end,
        }
    end,
}
-- The hardcover cache fake installs a datastorage with only getSettingsDir;
-- the snapshot path needs getDataDir too.
package.loaded["datastorage"] = {
    getDataDir     = function() return "/tmp/bookshelf-walk-test" end,
    getSettingsDir = function() return "/tmp/bookshelf-walk-test" end,
}

local helpers = dofile("tests/_helpers.lua")
local t = helpers.runner()
local eq = helpers.eq

-- One tree, one mtime table, and a counter for how many directories the walk
-- actually reads. That counter is the whole point: a snapshot that is accepted
-- must read NO directories.
local tree, mtimes, dir_reads

local function setTree(files)
    tree = files
    dir_reads = 0
    package.loaded["libs/libkoreader-lfs"].dir = function(path)
        dir_reads = dir_reads + 1
        local names = tree[path] or {}
        local i = 0
        return function() i = i + 1; return names[i] end
    end
    package.loaded["libs/libkoreader-lfs"].attributes = function(fp, key)
        if key == "modification" then return mtimes[fp] or 0 end
        if key == "mode" then return tree[fp] and "directory" or "file" end
        return nil
    end
end

local function freshRepo()
    -- A restart: new module state, same fake disk.
    return dofile("lib/bookshelf_book_repository.lua")
end

local function setup()
    disk.data, disk.saves, disk.loads, disk.deletes = nil, 0, 0, 0
    disk.files = {}
    package.loaded["engines/sui_library_scan"] = nil
    mtimes = { ["/home"] = 10, ["/home/sub"] = 20,
               ["/home/a.epub"] = 100, ["/home/sub/b.epub"] = 200 }
    setTree({
        ["/home"]     = { ".", "..", "a.epub", "sub" },
        ["/home/sub"] = { ".", "..", "b.epub" },
    })
    _G._test_settings = { home_dir = "/home", bookshelf_latest_walk_depth = 3 }
    _G._test_bim_data = {
        ["/home/a.epub"]     = { title = "A" },
        ["/home/sub/b.epub"] = { title = "B" },
    }
end

t.test("a fresh walk writes a snapshot", function()
    setup()
    local Repo = freshRepo()
    assert(#Repo.getLatest(10) == 2, "fixture did not walk")
    assert(disk.saves == 1, "the walk was not persisted, saves=" .. disk.saves)
    assert(dir_reads > 0, "nothing was read; the fixture is not exercising the walk")
end)

t.test("a restart reuses the snapshot instead of walking", function()
    setup()
    freshRepo().getLatest(10)          -- populate
    local before = disk.saves
    dir_reads = 0
    local Repo2 = freshRepo()           -- restart
    local out = Repo2.getLatest(10)
    assert(#out == 2, "the snapshot lost books: got " .. #out)
    -- The saving IS the directories not read. Anything else is decoration.
    assert(dir_reads == 0, "walked anyway, read " .. dir_reads .. " directories")
    assert(disk.saves == before, "an accepted snapshot was rewritten")
end)

t.test("a changed directory makes the restart walk again", function()
    setup()
    freshRepo().getLatest(10)
    -- A new book bumps its directory's mtime. This is the ONLY thing standing
    -- between a stale snapshot and a shelf that cannot see new books.
    tree["/home"] = { ".", "..", "a.epub", "sub", "c.epub" }
    mtimes["/home"] = 11
    mtimes["/home/c.epub"] = 300
    _G._test_bim_data["/home/c.epub"] = { title = "C" }
    dir_reads = 0
    local out = freshRepo().getLatest(10)
    assert(dir_reads > 0, "a changed library was served from a stale snapshot")
    assert(#out == 3, "the new book never appeared: got " .. #out)
end)

t.test("cache listeners hear a changed book set, not just a changed directory mtime", function()
    setup()
    local Repo = freshRepo()
    -- OrbitUI validates in-memory directory mtimes once per second.
    local real_time = os.time
    local now = real_time()
    os.time = function() return now end
    local owner, heard = {}, {}
    Repo.onCacheInvalidation(owner, function(_, event) heard[#heard + 1] = event end)
    Repo.getLatest(10)
    now = now + 1
    mtimes["/home"] = 11
    Repo.getLatest(10)
    assert(#heard == 0)
    tree["/home"] = { ".", "..", "sub" }
    now = now + 1
    mtimes["/home"] = 12
    local latest = Repo.getLatest(10)
    os.time = real_time
    assert(#latest == 1)
    assert(#heard == 1 and heard[1].kind == "walkChanged")
    assert(heard[1].epoch == Repo.cacheEpoch())
end)

t.test("a deleted book is noticed too", function()
    setup()
    freshRepo().getLatest(10)
    tree["/home/sub"] = { ".", ".." }
    mtimes["/home/sub"] = 21
    dir_reads = 0
    local out = freshRepo().getLatest(10)
    assert(dir_reads > 0, "a deletion was served from a stale snapshot")
    assert(#out == 1, "the removed book is still listed: got " .. #out)
end)

t.test("a snapshot from a different library is not used", function()
    setup()
    freshRepo().getLatest(10)
    -- home_dir is part of the key. Serving one library's walk for another
    -- would show the wrong books entirely.
    disk.data.key = "/somewhere/else:3"
    dir_reads = 0
    freshRepo().getLatest(10)
    assert(dir_reads > 0, "a snapshot for another home_dir was accepted")
end)

t.test("a folder shelf's walk does not replace the library's saved walk", function()
    setup()
    freshRepo().getLatest(10)
    -- A shelf on a folder outside the library (or a folder_flat shelf) walks
    -- that folder. There is one snapshot file: the PW5's held a deleted
    -- folder's empty walk, so every launch walked the whole library again.
    tree["/other"] = { ".", "..", "x.epub" }
    mtimes["/other"], mtimes["/other/x.epub"] = 5, 50
    local Repo = freshRepo()
    Repo.getLatest(10)
    Repo.getFolderSections(10, 0, nil, nil, { root = "/other" })
    -- OrbitUI keeps one entry per root. Confirm both, not the last write.
    local saved = {}
    for _, record in pairs(disk.files) do saved[record.key] = true end
    assert(saved["/home:3"] and saved["/other:3"], "walks must not replace each other")
    dir_reads = 0
    local out = freshRepo().getLatest(10)
    eq(#out, 2)
    eq(dir_reads, 0, "the restart walked the library again")
end)

t.test("a snapshot from an older format is not used", function()
    setup()
    freshRepo().getLatest(10)
    disk.data.version = 0
    dir_reads = 0
    freshRepo().getLatest(10)
    assert(dir_reads > 0, "a snapshot with an unknown version was accepted")
end)

t.test("a corrupt snapshot is a miss, not a crash", function()
    setup()
    freshRepo().getLatest(10)
    disk.data.value.list = "not a table"
    dir_reads = 0
    local out = freshRepo().getLatest(10)
    assert(dir_reads > 0, "a malformed snapshot was accepted")
    assert(#out == 2, "a malformed snapshot broke the walk")
end)

t.test("invalidateWalkCache drops the snapshot as well as the memory", function()
    setup()
    local Repo = freshRepo()
    Repo.getLatest(10)
    Repo.invalidateWalkCache()
    -- Anything that says "forget the library" has to reach the copy that
    -- survives a restart, or the next launch resurrects what was invalidated.
    assert(disk.deletes > 0, "the persisted walk survived an invalidation")
    for path in pairs(disk.files) do
        assert(not path:find("/walks/", 1, true), "the snapshot is still on disk")
    end
end)

t.test("five unchanged roots all survive repeated restarts", function()
    setup()
    local roots, fixture = {}, {}
    for i = 1, 5 do
        local root = "/root" .. i
        roots[i] = root
        fixture[root] = { ".", "..", "book.epub" }
        mtimes[root] = 10
    end
    setTree(fixture)
    local scope = { roots = roots }
    assert(#freshRepo().getAllFilepaths(scope) == 5)
    assert(disk.saves == 5)
    for _ = 1, 2 do
        dir_reads = 0
        assert(#freshRepo().getAllFilepaths(scope) == 5)
        assert(dir_reads == 0, "root snapshots overwrote each other")
        assert(disk.saves == 5, "unchanged roots were saved again")
    end
    mtimes[roots[3]] = 11
    dir_reads = 0
    assert(#freshRepo().getAllFilepaths(scope) == 5)
    assert(dir_reads == 1, "only the changed root should be walked")
end)

t.test("old single-root snapshots are still readable", function()
    setup()
    disk.files["/tmp/bookshelf-walk-test/cache/bookshelf/bookshelf.walk"] = {
        version = 1, key = "/home:3",
        list = { { fp = "/home/a.epub", mtime = 100 }, { fp = "/home/sub/b.epub", mtime = 200 } },
        dirs = { ["/home"] = 10, ["/home/sub"] = 20 },
    }
    assert(#freshRepo().getAllFilepaths() == 2)
    assert(dir_reads == 0)
end)

local function scheduler()
    local queue = {}
    package.loaded["ui/uimanager"] = {
        scheduleIn = function(_, _, fn) queue[#queue + 1] = fn end,
        unschedule = function(_, fn)
            for i = #queue, 1, -1 do if queue[i] == fn then table.remove(queue, i) end end
        end,
    }
    return queue, function() assert(table.remove(queue, 1), "no pending tick")() end
end

t.test("a lone current book uses the native override without listing or caching its siblings", function()
    setup()
    local doc = package.loaded.docsettings
    local find, open = doc.findCustomMetadataFile, doc.openSettingsFile
    local repo = freshRepo()
    local path = "/home/sub/b.epub"
    repo.currentFilepath = function() return path end
    tree["/home/sub/"] = tree["/home/sub"]
    doc.findCustomMetadataFile = function(_, fp)
        if fp == path then return "/home/sub/b.sdr/custom_metadata.lua" end
    end
    doc.openSettingsFile = function()
        return { readSetting = function() return { title = "Custom hero" } end }
    end
    local book = repo.getCurrent()
    local reads = dir_reads
    repo.tagTextMeta("/home/sub/other.epub", {})
    doc.findCustomMetadataFile, doc.openSettingsFile = find, open
    assert(book.title == "Custom hero" and reads == 0)
    assert(dir_reads == 1, "the current book must not claim to know the other files")
end)

t.test("a pending walk can only lend listings for unchanged sidecar parents", function()
    local doc = package.loaded.docsettings
    local find, open = doc.findCustomMetadataFile, doc.openSettingsFile
    doc.findCustomMetadataFile = function(_, fp)
        assert(fp == "/home/sub/b.epub")
        return "/home/sub/b.sdr/custom_metadata.lua"
    end
    doc.openSettingsFile = function()
        return { readSetting = function() return { title = "Corrected" } end }
    end
    for _, changed in ipairs({ false, true }) do
        setup()
        assert(#freshRepo().getAllFilepaths() == 2)
        local queue, tick = scheduler()
        local repo = freshRepo()
        dir_reads = 0
        repo._shelfWalk("/home", 3, { orbituiWalkChanged = function() end })
        if changed then
            tree["/home/sub"][4], mtimes["/home/sub"] = "b.sdr", 21
        end
        tree["/home/sub/"] = tree["/home/sub"]
        local meta = repo.tagTextMeta("/home/sub/b.epub", { title = "Original" })
        assert(dir_reads == (changed and 1 or 0), "unexpected directory reads: " .. dir_reads)
        assert(meta.title == (changed and "Corrected" or "Original"), tostring(meta.title))
        while #queue > 0 do tick() end
    end
    doc.findCustomMetadataFile, doc.openSettingsFile = find, open
end)

t.test("startup uses verified walks only, and only on the high resource budget", function()
    for _, state in ipairs({ "missing", "changed", "limited", "valid", "input" }) do
        setup()
        if state ~= "missing" then assert(#freshRepo().getAllFilepaths() == 2) end
        if state == "changed" then mtimes["/home/sub"] = 21 end
        local queue, tick = scheduler()
        local repo, alive, warmed = freshRepo(), true, 0
        repo.shelfWarmBudget = function() return { records = state == "limited" and 2048 or 4096, slice = .008 } end
        repo.allowMangaWarm = function() return true end
        repo._warmManga = function(_, _, walk) warmed = #walk end
        dir_reads = 0
        repo.prewarmFilepaths({ "/home" }, {
            startup = true, manga_roots = { ["/home"] = true },
            is_alive = function() return alive end, is_active = function() return true end,
            last_input_at = function() return math.huge end,
        })
        tick()
        if state == "input" then alive = false end
        while #queue > 0 do tick() end
        assert(dir_reads == 0 and warmed == (state == "valid" and 2 or 0), state)
    end
end)

t.test("a shelf can paint the saved walk before validating the subfolders", function()
    setup()
    assert(#freshRepo().getAllFilepaths() == 2)
    tree["/home/sub"][4], mtimes["/home/sub"] = "new.epub", 21
    local queue, tick = scheduler()
    local owner = { changes = 0, orbituiWalkChanged = function(self) self.changes = self.changes + 1 end }
    local repo = freshRepo()
    dir_reads = 0
    local list = repo._shelfWalk("/home", 3, owner)
    assert(#list == 2 and dir_reads == 0 and #queue == 1)
    assert(list == repo._shelfWalk("/home", 3, owner) and #queue == 1)
    while #queue > 0 do tick() end
    assert(owner.changes == 1 and #repo.getAllFilepaths() == 3)
end)

t.test("a new sidecar alone does not repaint the saved shelf or evict its order", function()
    setup()
    assert(#freshRepo().getAllFilepaths() == 2)
    tree["/home/sub"][4], mtimes["/home/sub"] = "b.sdr", 21
    local queue, tick = scheduler()
    local owner = { orbituiWalkChanged = function() error("unnecessary repaint") end }
    local repo = freshRepo()
    local list = repo._shelfWalk("/home", 3, owner)
    while #queue > 0 do tick() end
    assert(repo._shelfWalk("/home", 3, owner) == list)
    -- Two walk writes plus invalidation of the stored read/unread counts.
    eq(disk.saves, 3)
    eq(disk.data.key, "/home:3")
end)

t.test("deferred walks cannot mask a foreground query or republish after invalidation", function()
    setup()
    assert(#freshRepo().getAllFilepaths() == 2)
    tree["/home/sub"][3], mtimes["/home/sub"] = nil, 21
    local queue, tick = scheduler()
    local owner = { orbituiWalkChanged = function() error("stale rebuild") end }
    local repo = freshRepo()
    assert(#repo._shelfWalk("/home", 3, owner) == 2)
    assert(#repo.getAllFilepaths() == 1)
    repo.invalidateWalkCache()
    local before = disk.saves
    while #queue > 0 do tick() end
    assert(disk.saves == before and not next(owner._pending_walks))
end)

t.test("an unchanged walk never repaints, an absent root never serves a saved page", function()
    setup()
    assert(#freshRepo().getAllFilepaths() == 2)
    local queue, tick = scheduler()
    local owner = { orbituiWalkChanged = function() error("unnecessary repaint") end }
    local repo = freshRepo()
    assert(#repo._shelfWalk("/home", 3, owner) == 2)
    while #queue > 0 do tick() end
    tree["/home"], mtimes["/home"] = nil, nil
    assert(#freshRepo()._shelfWalk("/home", 3, owner) == 0)
    assert(#queue == 0)
end)

local function largeTree()
    setup()
    local names = { ".", ".." }
    for i = 1, 500 do names[#names + 1] = i .. ".epub" end
    setTree({ ["/home"] = names })
end

t.test("preload yields, pauses for interaction and publishes only complete roots", function()
    largeTree()
    local queue, tick = scheduler()
    local active = true
    local Repo = freshRepo()
    Repo.prewarmFilepaths({ "/home" }, { is_active = function() return active end })
    assert(dir_reads == 0, "preload ran synchronously")
    tick()
    assert(disk.saves == 0 and #queue == 1, "partial walk was published")
    active = false
    tick()
    assert(disk.saves == 0)
    active = true
    local ticks = 0
    while #queue > 0 do tick(); ticks = ticks + 1; assert(ticks < 50) end
    assert(ticks > 1 and disk.saves == 1)
    dir_reads = 0
    assert(#Repo.getAllFilepaths() == 500 and dir_reads == 0)
end)

t.test("cancelling a yielded preload does not publish it", function()
    largeTree()
    local queue, tick = scheduler()
    local cancel = freshRepo().prewarmFilepaths({ "/home" })
    tick()
    cancel()
    assert(#queue == 0 and disk.saves == 0)
end)

t.test("foreground queries win over an older yielded preload", function()
    largeTree()
    local queue, tick = scheduler()
    local Repo = freshRepo()
    Repo.prewarmFilepaths({ "/home" })
    tick()
    assert(#Repo.getAllFilepaths() == 500)
    while #queue > 0 do tick() end
    assert(disk.saves == 1, "preload replaced the foreground cache")
end)

t.test("invalidation cancels a yielded preload", function()
    largeTree()
    local queue, tick = scheduler()
    local Repo = freshRepo()
    Repo.prewarmFilepaths({ "/home" })
    tick()
    Repo.invalidateWalkCache()
    local before = disk.saves
    while #queue > 0 do tick() end
    assert(disk.saves == before, "invalidated results came back")
end)

t.test("cancelling closes a yielded directory handle and stops future work", function()
    largeTree()
    local lfs = package.loaded["libs/libkoreader-lfs"]
    local original_dir, closed = lfs.dir, 0
    lfs.dir = function(path)
        local iter = original_dir(path)
        local handle = { close = function() closed = closed + 1 end }
        return function()
            local name = iter()
            if not name then handle:close() end
            return name
        end, handle
    end
    local queue, tick = scheduler()
    local alive = true
    freshRepo().prewarmFilepaths({ "/home" }, { is_alive = function() return alive end })
    tick()
    assert(closed == 0, "expected a suspended iterator")
    alive = false
    tick()
    assert(closed == 1 and #queue == 0 and disk.saves == 0)
end)

t.test("foreground replacement during final validation is not overwritten", function()
    setup()
    -- 63 directory entries, then the 64th checkpoint yields in validation.
    local names = { ".", ".." }
    for i = 1, 61 do names[#names + 1] = i .. ".epub" end
    setTree({ ["/home"] = names })
    local queue, tick = scheduler()
    local Repo = freshRepo()
    Repo.prewarmFilepaths({ "/home" })
    tick()
    assert(disk.saves == 0)
    assert(#Repo.getAllFilepaths() == 61 and disk.saves == 1)
    while #queue > 0 do tick() end
    assert(disk.saves == 1, "final validation published over the foreground cache")
end)

t.test("recent input pauses preload until Home becomes idle", function()
    largeTree()
    local queue, tick = scheduler()
    local last_input = math.huge
    local cancel = freshRepo().prewarmFilepaths({ "/home" }, {
        last_input_at = function() return last_input end,
    })
    tick()
    assert(dir_reads == 0 and #queue == 1)
    last_input = 0
    tick()
    assert(dir_reads == 1)
    cancel()
end)

t.test("idle budgets react to sustained per-record cost, not one-off native calls", function()
    for _, slow in ipairs({ false, true }) do
        setup()
        local clock, old = 10, package.loaded["lib/bookshelf_gettime"]
        package.loaded["lib/bookshelf_gettime"] = function() return clock end
        local repo = freshRepo()
        package.loaded["lib/bookshelf_gettime"] = old
        local queue, tick = scheduler()
        local observed
        repo.shelfWarmBudget = function() return { slice = .008, pause = .01 } end
        repo.allowMangaWarm = function() return true end
        repo.prepareShelfIdle = function(_, work)
            for i = 1, 4 do clock = clock + .05; work.checkpoint() end
        end
        repo._warmManga = function(_, _, _, work)
            assert(not work.slow)
            for i = 1, 400 do
                clock = clock + ((i <= 24 or slow) and .004 or .0002)
                work.checkpoint()
            end
            observed = work.slow == true
        end
        repo.prewarmFilepaths({ "/home" }, {
            is_active = function() return true end, last_input_at = function() return 0 end,
            manga_roots = { ["/home"] = true },
        })
        while #queue > 0 do tick() end
        assert(observed == slow)
    end
end)

t.test("a matching SimpleUI index avoids another walk and keeps extra formats", function()
    setup()
    package.loaded["engines/sui_library_scan"] = {
        peekFileIndex = function(root, depth)
            assert(root == "/home" and depth == 3)
            return { complete = true, files = {
                { fp = "/home/a.epub", mtime = 100 },
                { fp = "/home/sub/b.fb3", mtime = 200 },
                { fp = "/home/cover.jpg", mtime = 200 },
                { fp = "/home2/not-here.epub", mtime = 200 },
            }, dirs = { ["/home"] = 10, ["/home/sub"] = 20 } }
        end,
    }
    local files = freshRepo().getAllFilepaths()
    assert(#files == 2 and files[2] == "/home/sub/b.fb3")
    assert(dir_reads == 0)
    mtimes["/home"] = 11
    assert(#freshRepo().getAllFilepaths() == 2)
    assert(dir_reads > 0, "stale shared index was trusted")
end)

-- ── a copy that left the folders' mtimes alone (Reddit: calibre over USB) ───
-- calibre writing to a FAT reader from Windows can add a book without moving
-- its folder's modified time. The mtime check then accepts the old walk, so
-- the shelf checks the folders' contents in the background (Repo.verifyWalk).

t.test("verifyWalk finds a book added without an mtime change, after a restart", function()
    setup()
    freshRepo().getLatest(10)
    local Repo = freshRepo()
    local eq_n = #Repo.getLatest(10)
    assert(eq_n == 2)
    -- Copied in over USB: a new name, every mtime as it was.
    tree["/home/sub"] = { ".", "..", "b.epub", "new.epub" }
    _G._test_bim_data["/home/sub/new.epub"] = { title = "New" }
    assert(#Repo.getLatest(10) == 2, "fixture: the mtime check should still accept the old walk")
    assert(Repo.verifyWalk() == true, "the new book was not noticed")
    local out = Repo.getLatest(10)
    assert(#out == 3, "the new book never appeared: got " .. #out)
    assert(Repo.verifyWalk() == false, "a fresh walk should match its folders")
end)

t.test("verifyWalk finds a removed book too", function()
    setup()
    local Repo = freshRepo()
    Repo.getLatest(10)
    tree["/home"] = { ".", "..", "sub" }
    assert(Repo.verifyWalk() == true)
    assert(#Repo.getLatest(10) == 1)
end)

t.test("verifyWalk ignores sidecars and hidden files, and does nothing before a walk", function()
    setup()
    local Repo = freshRepo()
    assert(Repo.verifyWalk() == false, "no walk yet: nothing to check")
    Repo.getLatest(10)
    -- Opening a book makes its .sdr; macOS leaves ._ files and .DS_Store.
    tree["/home"] = { ".", "..", "a.epub", "sub", "a.sdr", ".DS_Store", "._a.epub" }
    local saves = disk.saves
    assert(Repo.verifyWalk() == false, "a sidecar or a hidden file is not a new book")
    assert(disk.saves == saves, "nothing walked or saved")
end)

t.test("the saved walk still starts with no directories read", function()
    setup()
    freshRepo().getLatest(10)
    dir_reads = 0
    freshRepo().getLatest(10)
    assert(dir_reads == 0, "the contents check crept into the start-up path")
end)

t.test("wiring: the shelf checks after a USB unplug and once after it opens", function()
    local w = io.open("lib/bookshelf_widget.lua"):read("*a")
    assert(w:find("function BookshelfWidget:onNotCharging()", 1, true))
    local unplug = w:match("function BookshelfWidget:onNotCharging%(%)(.-)\nend\n")
    assert(unplug and unplug:find("self:_verifyWalkSoon(3)", 1, true), "USB unplug")
    assert(w:find("self:_verifyWalkSoon(8)", 1, true), "after the shelf opens")
    assert(w:find("local ok, changed = pcall(Repo.verifyWalk)", 1, true))
end)

-- ── plugin formats: the walk is only valid for the format set it saw ─────────
-- Enabling or disabling a plugin changes which files are books without
-- touching a directory, so mtimes alone cannot invalidate the walk. These
-- drive the real lib/bookshelf_plugin_formats against a fake DocumentRegistry.

local PF = require("lib/bookshelf_plugin_formats")

local function setPluginFormats(on)
    if on then
        package.loaded["document/documentregistry"] = {
            image_ext = {},
            providers = {
                { extension = "epub",   provider = { provider = "crengine" } },
                { extension = "meguru", provider = { provider = "meguru" } },
            },
        }
    else
        package.loaded["document/documentregistry"] = nil
    end
    PF._reset()
end

local function setupWithStub()
    setup()
    tree["/home"] = { ".", "..", "a.epub", "sub", "c.meguru" }
    mtimes["/home/c.meguru"] = 300
    _G._test_bim_data["/home/c.meguru"] = { title = "C" }
end

t.test("enabling a plugin format makes the restart walk again and list its files", function()
    setupWithStub()
    setPluginFormats(false)
    local n = #freshRepo().getLatest(10)
    assert(n == 2, "without the plugin, .meguru is not a book: got " .. n)
    setPluginFormats(true)
    dir_reads = 0
    local out = freshRepo().getLatest(10)
    assert(dir_reads > 0, "a snapshot from before the plugin was enabled was accepted")
    assert(#out == 3, "the plugin's book is still hidden: got " .. #out)
    assert(disk.data.value.formats == "meguru", "the snapshot does not record its format set")
    setPluginFormats(false)
end)

t.test("disabling it drops its files on the next launch, though no directory changed", function()
    setupWithStub()
    setPluginFormats(true)
    assert(#freshRepo().getLatest(10) == 3, "fixture: the plugin's book should be listed")
    setPluginFormats(false)
    dir_reads = 0
    local out = freshRepo().getLatest(10)
    assert(dir_reads > 0, "a snapshot with a disabled plugin's books was accepted")
    assert(#out == 2, "a disabled plugin's book stayed on the shelf: got " .. #out)
end)

t.test("an unchanged format set still reuses the snapshot", function()
    setupWithStub()
    setPluginFormats(true)
    freshRepo().getLatest(10)
    dir_reads = 0
    local out = freshRepo().getLatest(10)
    assert(dir_reads == 0, "walked again with nothing changed: " .. dir_reads .. " dirs")
    assert(#out == 3)
    setPluginFormats(false)
end)

t.test("a snapshot from before format sets were recorded is accepted when there are none", function()
    setup()
    setPluginFormats(false)
    freshRepo().getLatest(10)
    disk.data.value.formats = nil   -- written by the previous Bookshelf version
    dir_reads = 0
    freshRepo().getLatest(10)
    assert(dir_reads == 0, "an upgrade without plugin formats paid for a walk")
end)

t.test("a format registered after this session's first walk is picked up, groups included", function()
    setupWithStub()
    setPluginFormats(false)
    local Repo = freshRepo()
    assert(#Repo.getLatest(10) == 2)
    local groups_before = Repo.getFormats(20, 0)
    -- The plugin registers its provider later in the same session.
    setPluginFormats(true)
    local out = Repo.getLatest(10)
    assert(#out == 3, "the late-registered format's book is missing: got " .. #out)
    local groups_after = Repo.getFormats(20, 0)
    assert(#groups_after == #groups_before + 1,
        "the Formats grouping kept describing the old book set: "
        .. #groups_before .. " -> " .. #groups_after)
    setPluginFormats(false)
end)

t.done()
