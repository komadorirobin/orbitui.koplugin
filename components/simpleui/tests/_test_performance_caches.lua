package.path = "./?.lua;./?/init.lua;" .. package.path
package.loaded["features/library/sui_finished_books"] = { isHidden = function() return false end }
package.loaded["infra/sui_backdrop"] = {}
package.loaded["infra/sui_perf"] = { mark = function() end }

local passed = 0
local function test(name, fn)
    fn()
    passed = passed + 1
    print("ok " .. name)
end
for _, name in ipairs({
    "ui/bidi", "ffi/blitbuffer", "ui/widget/container/centercontainer",
    "ui/font", "ui/widget/container/framecontainer", "ui/geometry",
    "ui/widget/linewidget", "infra/sui_overlap_group", "ui/size",
    "ui/widget/textboxwidget", "ui/widget/textwidget", "ui/widget/verticalgroup",
    "ui/widget/verticalspan", "features/sui_style", "ui/widget/imagewidget", "ui/rendertext",
}) do package.loaded[name] = {} end
package.loaded["features/sui_style"].PROGRESS_BAR_H = 4
package.loaded.device = { screen = { scaleBySize = function(_, n) return n end,
    getWidth = function() return 1072 end, getHeight = function() return 1448 end } }
package.loaded["ui/uimanager"] = { scheduleIn = function() end, unschedule = function() end }
package.loaded.logger = { warn = function() end }
package.loaded["ffi/util"] = { template = function(text, ...)
    local args = { ... }
    return (text:gsub("%%(%d+)", function(n) return tostring(args[tonumber(n)]) end))
end }
package.loaded.util = { htmlToPlainTextIfHtml = function(s) return s end,
    partialMD5 = function(fp) return "md5:" .. fp end }
local info_listeners = {}
package.loaded["infra/sui_config"] = {
    isFatalDbError = function() return false end,
    getStatsDbStamp = function() return "db:1" end,
    getBookInfoManager = function() return package.loaded.bookinfomanager end,
    onBookInfoChanged = function(fn) info_listeners[#info_listeners + 1] = fn end,
}
package.loaded["infra/sui_i18n"] = { translate = function(s) return s end }
G_reader_settings = { readSetting = function(_, _, default) return default end }

local real_time, real_date, now = os.time, os.date, os.time()
os.time = function(t) if t then return real_time(t) end; return now end
os.date = function(format, timestamp) return real_date(format, timestamp or now) end
local opens, closes, bim_reads = 0, 0, 0
local sidecar, mtime
local settings = {}
package.loaded["libs/libkoreader-lfs"] = { attributes = function(_, key)
    if key == nil then return { mode = "file", modification = mtime } end
    if key == "mode" then return "file" end
    if key == "modification" then return mtime end
end }
package.loaded.docsettings = {
    findCustomMetadataFile = function() return nil end,
    open = function()
        opens = opens + 1
        return { source_candidate = sidecar,
            readSetting = function(_, k) return settings[k] end,
            close = function() closes = closes + 1 end }
    end,
}
local book_info = { title = "Indexed title", pages = 120, description = "Description" }
package.loaded.bookinfomanager = { getBookInfo = function()
    bim_reads = bim_reads + 1
    return book_info
end }
local SH = dofile("modules/module_books_shared.lua")
package.loaded["modules/module_books_shared"] = SH

test("unopened books reuse one sidecar read and one BIM row", function()
    for _ = 1, 3 do
        local b = SH.getBookData("/books/a.epub")
        assert(b.title == "Indexed title" and b.pages == 120 and b.description == "Description")
    end
    assert(opens == 1 and bim_reads == 1 and closes == 0)
end)
test("expiry, sidecar mtime and explicit invalidation expose changes", function()
    now = now + 6
    book_info = { title = "Updated title", pages = 121 }
    sidecar, mtime = "/books/a.sdr/metadata.epub.lua", 1
    assert(SH.getBookData("/books/a.epub").title == "Updated title")
    settings.doc_props = { title = "Sidecar title" }
    now, mtime = now + 1, 2
    assert(SH.getBookData("/books/a.epub").title == "Sidecar title")
    settings.percent_finished = 0.6
    SH.invalidateSidecarCache("/books/a.epub")
    assert(SH.getBookData("/books/a.epub").percent == 0.6)
end)
test("progress-only and prefetched tiles do not query BIM", function()
    local before = bim_reads
    assert(SH.getBookData("/books/b.epub", nil, { progress_only = true }).percent == 0.6)
    local b = SH.getBookData("/books/c.epub", {
        title = "Prefetched", doc_pages = 12, percent = 0, summary = false,
    }, { skip_description = true })
    assert(b.title == "Prefetched" and b.pages == 12 and bim_reads == before)
end)
test("missing BIM results expire and the cache stays bounded", function()
    SH.invalidateSidecarCache()
    settings = {}
    book_info = nil
    SH.getBookData("/books/missing.epub", false)
    local before = bim_reads
    SH.getBookData("/books/missing.epub", false)
    assert(bim_reads == before)
    now = now + 6
    book_info = { title = "Extracted" }
    assert(SH.getBookData("/books/missing.epub", false).title == "Extracted")
    for i = 1, 256 do SH.getBookData("/books/" .. i .. ".epub", false) end
    before = bim_reads
    SH.getBookData("/books/missing.epub", false)
    assert(bim_reads == before + 1, "oldest entry must have been evicted")
end)

test("BIM change listeners refresh indexed fields and series without waiting for expiry", function()
    local fp = "/books/event.epub"
    book_info = {title="Before", pages=42, series="Old", series_index=1}
    assert(SH.getBookData(fp, false).title == "Before")
    assert(SH.getBookSeries(fp).series == "Old")
    book_info = {title="After", pages=43, series="New", series_index=2}
    for _, listener in ipairs(info_listeners) do listener(fp) end
    assert(SH.getBookData(fp, false).title == "After")
    assert(SH.getBookSeries(fp).series == "New")
end)

test("ignored metadata is respected without losing page counts or cached fast paths", function()
    local fp = "/books/ignored.epub"
    SH.invalidateSidecarCache()
    settings.doc_props = {title="Sidecar title", authors="Writer"}
    book_info = {title="Indexed", pages=42, description="Hidden", ignore_meta=true}
    local b = SH.getBookData(fp)
    assert(b.title == "ignored" and b.authors == "" and b.description == "" and b.pages == 42)
    local before = bim_reads
    b = SH.getBookData(fp, {title="Prefetched", doc_pages=42}, {skip_description=true})
    assert(b.title == "ignored" and bim_reads == before)
    book_info.ignore_meta = false
    for _, listener in ipairs(info_listeners) do listener(fp) end
    assert(SH.getBookData(fp).title == "Sidecar title")
    settings = {}
end)

local persisted = {}
local ledger = { books = {} }
package.loaded["infra/sui_store"] = {
    FinishedBooks = {
        load = function() return ledger end,
        save = function(value) ledger = value end,
        preserveGone = function() return true end,
        manualInAllTime = function() return true end,
    },
    readSetting = function(_, k)
        if k:match("show_finished$") then return false end
        return persisted[k]
    end,
    setNoFlush = function(_, k, v) persisted[k] = v end,
}
package.loaded["engines/sui_book_grid"] = { makeModule = function(opts) return opts end }
package.loaded["engines/sui_library_scan"] = {}
test("the first paint remembers only its own screen across restarts", function()
    local first = { current_fp = "/a", recent_fps = {"/b"} }
    local second = { recent_fps = {"/c"} }
    SH.rememberBooks("simpleui_hs_", first)
    SH.rememberBooks("custom_", second)
    SH.rememberBooks("simpleui_hs_", { recent_fps = {} })
    SH.prefetchBooks(false, false)
    local after = dofile("modules/module_books_shared.lua")
    assert(after.getStaleBooks("simpleui_hs_").current_fp == "/a")
    assert(after.getStaleBooks("custom_").recent_fps[1] == "/c")
    assert(after.getStaleBooks("unused_") == nil)
    after.forgetBooks("custom_")
    assert(persisted.simpleui_stale_books_v2.custom_ == nil)
    assert(after.getStaleBooks("simpleui_hs_").current_fp == "/a")
end)

test("new-books and flat-library filters never write sidecars", function()
    local new = dofile("modules/module_new_books.lua")
    local library = dofile("modules/module_library.lua")
    settings = { percent_finished = 0.2 }
    for i = 1, 15 do
        assert(new.filterItem("/books/" .. i, {}))
        assert(library.filterItem("/books/" .. i, {}))
    end
    settings.summary = { status = "complete" }
    assert(not new.filterItem("/books/finished", {}))
    assert(not library.filterItem("/books/finished", {}))
    assert(closes == 0)
end)

test("prefetch and render share metadata but a status edit is read immediately", function()
    local fp = "/books/prefetched.epub"
    sidecar, mtime, settings = nil, nil, {}
    SH.invalidateSidecarCache()
    package.loaded.readhistory = { hist = { { file = fp } } }
    book_info = { title = "Prefetched title", pages = 120, description = "Text" }
    local before_opens, before_bim = opens, bim_reads
    local state = SH.prefetchBooks(true, false)
    local pre = state.prefetched_data[fp]
    assert(pre and pre.summary == false)
    for _ = 1, 3 do
        assert(SH.getBookData(fp, pre).title == "Prefetched title")
    end
    assert(opens == before_opens + 1 and bim_reads == before_bim + 1)
    -- ScreenEngine keep_cache refresh deliberately clears these two fields.
    pre.summary, pre.percent = nil, nil
    settings = { summary = { status = "complete" }, percent_finished = 1 }
    local b = SH.getBookData(fp, pre)
    assert(b.percent == 1 and b.status == "complete" and opens == before_opens + 2)
    -- Resetting status back to unread must also remain cached, not retried.
    pre.summary, pre.percent, settings = nil, nil, {}
    b = SH.getBookData(fp, pre)
    assert(b.percent == 0 and b.status == nil)
    local after_reset = opens
    SH.getBookData(fp, pre)
    assert(opens == after_reset and closes == 0)
    pre.summary, pre.percent = nil, nil
    settings = {summary={status="complete"}, percent_finished=1}
    b = SH.getBookData(fp, nil, {progress_only=true})
    assert(b.percent == 1 and b.status == "complete", "direct cached reads also refresh live progress")
end)

settings = { summary = { status = "complete", date_finished = os.date("%Y-%m-%d", now) } }
package.loaded.readhistory = { hist = { { file = "/books/finished" } } }
package.loaded["infra/sui_streak"] = {}
local queries = 0
local conn = {}
package.loaded["infra/sui_stats_ledger"] = { get = function(db)
    if db ~= conn then return nil, "database is locked" end
    queries = queries + 1
    local entry = { day = os.date("%Y-%m-%d"), secs = 10, pages = 1, turns = 1 }
    return { list = { entry }, activeDates = function() return { { entry.day } } end,
        entry = function(_, date) if date == entry.day then return entry end end }
end }
local SP = dofile("modules/module_stats_provider.lua")
test("partial stats cache is reused and promoted without querying again", function()
    local partial = SP.get(conn, nil, false)
    assert(not partial._has_books and partial.today_secs == 10)
    assert(SP.get(conn, nil, false) == partial and SP.getStale() == partial)
    assert(queries == 1 and persisted.simpleui_stale_stats_v1.today_secs == 10)
    local full = SP.get(conn, nil, true)
    assert(full._has_books and full.books_year == 1 and full.books_total == 1)
    local month = tonumber(os.date("%m", now))
    assert(full.books_recent == 1 and full.books_months[month] == 1)
    assert(persisted.simpleui_stale_stats_v1.books_recent == 1)
    assert(persisted.simpleui_stale_stats_v1.books_months[month] == 1)
    assert(queries == 1 and persisted.simpleui_stale_stats_v1.books_total == 1)
end)
test("partial time-series invalidation never invents completed book counts", function()
    SP.invalidate()
    SP.get(conn, nil, false)
    SP.invalidateTimeSeries()
    local full = SP.get(conn, nil, true)
    assert(full._has_books and full._changed.books and full.books_total == 1)
    SP.invalidateTimeSeries()
    SP.get(conn, nil, false)
    full = SP.get(conn, nil, true)
    assert(full.books_total == 1)
end)
test("streak invalidation never promotes partial counts to complete counts", function()
    SP.invalidate()
    SP.get(conn, nil, false)
    SP.invalidateStreak()
    local full = SP.get(conn, nil, true)
    assert(full._has_books and full._changed.books and full.books_total == 1)
end)
test("streak invalidation preserves valid book counts without another sidecar scan", function()
    SP.invalidate()
    SP.get(conn, nil, true)
    SP.invalidateTimeSeries()
    SP.invalidateStreak()
    SP.invalidateStreak()
    local before_opens, before_queries = opens, queries
    local full = SP.get(conn, nil, true)
    assert(full.books_total == 1 and not full._changed.books)
    assert(full._changed.streak and queries == before_queries + 1)
    assert(opens == before_opens)
end)
test("streak invalidation cannot undo a pending full invalidation", function()
    SP.invalidate()
    SP.get(conn, nil, true)
    package.loaded.readhistory.hist[2] = { file = "/books/another-finished" }
    SP.invalidate()
    SP.invalidateStreak()
    local full = SP.get(conn, nil, true)
    assert(full.books_total == 2 and full._changed.books)
    package.loaded.readhistory.hist[2] = nil
    SP.invalidate()
end)
test("streak invalidation cannot reuse previous-day book counts", function()
    SP.get(conn, nil, true)
    now = now + 86400
    SP.invalidateStreak()
    local before = opens
    local stats = SP.get(conn, nil, true)
    assert(stats._has_books and opens > before, "new day must reconcile the ledger")
end)
test("day rollover and full invalidation still refresh partial stats", function()
    local before = queries
    now = now + 86400
    SP.get(conn, nil, false)
    assert(queries == before + 1)
    SP.invalidate()
    SP.get(conn, nil, false)
    assert(queries == before + 2)
end)
test("streak reuse ends at midnight or after an unavailable stats database", function()
    SP.invalidate()
    SP.get(conn, nil, false)
    SP.invalidateTimeSeries()
    assert(not SP.get(conn, nil, false)._changed.streak, "same-day reuse was lost")
    SP.invalidateTimeSeries()
    now = now + 86400
    assert(SP.get(conn, nil, false)._changed.streak, "yesterday's streak was kept")
    SP.invalidateTimeSeries()
    SP.get(nil, nil, false)
    assert(SP.get(conn, nil, false)._changed.streak, "failed query made an empty streak reusable")
end)
test("a temporarily unavailable or busy database does not freeze zero stats", function()
    SP.invalidate()
    SP.get(nil, nil, false)
    local before = queries
    local stats = SP.get(conn, nil, false)
    assert(queries == before + 1 and stats.today_secs == 10)
    SP.invalidate()
    SP.get({ exec = function() error("database is locked") end }, nil, false)
    before = queries
    stats = SP.get(conn, nil, false)
    assert(queries == before + 1 and stats.today_secs == 10)
end)

package.loaded.datastorage = { getSettingsDir = function() return "/settings" end }
package.loaded["infra/sui_paths"] = { getPluginDir = function() return "./" end }
package.loaded["infra/sui_cover_cache"] = {}
local indexes = 0
package.loaded["lua-ljsqlite3/init"] = { open = function()
    return { exec = function(_, sql)
        if sql:find("CREATE INDEX", 1, true) then
            assert(not sql:find("ON page_stat(", 1, true), "page_stat is a view")
            indexes = indexes + 1
        end
    end }
end }
local Config = dofile("infra/sui_config.lua")
test("statistics indexes are installed once, and renewed after cloud sync", function()
    for _ = 1, 3 do assert(Config.openStatsDB()) end
    assert(indexes == 1)
    Config.beginStatsSyncGuard()
    assert(Config.openStatsDB() == nil)
    Config.endStatsSyncGuard()
    assert(Config.openStatsDB() and indexes == 2)
end)
os.time = real_time
os.date = real_date
print("PASS " .. passed .. " performance cache tests")
