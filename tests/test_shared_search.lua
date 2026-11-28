local root = os.getenv("ORBITUI_TEST_ROOT") or "."
package.path = root .. "/?.lua;" .. root .. "/components/bookshelf/?.lua;./?.lua;" .. package.path
local H = require("tests/helpers")
local Profiles = require("lib/bookshelf_profiles")
local Query = require("core/orbitui_shelf_query")
local Search = require("core/orbitui_search")
local tabs, records, search_records, groups = {}, {}, {}, {}
local call, search_call, next_call
package.loaded["lib/bookshelf_tab_model"] = { getById = function(id) return tabs[id] end }
package.loaded["lib/bookshelf_book_repository"] = {
    getBySource = function(source, filter, sort, offset, limit, scope, opts)
        call = { source = source, filter = filter, sort = sort, scope = scope, opts = opts, limit = limit }
        return records
    end,
    getNextUnreadInSeries = function(limit, offset, scope, opts)
        next_call = { limit = limit, scope = scope, opts = opts }
        return records
    end,
    searchBooks = function(text, limit, scope)
        search_call = { text = text, limit = limit, scope = scope }
        return search_records
    end,
    searchAll = function(text, scope, opts)
        search_call = { text = text, scope = scope, limit = opts.book_limit }
        return { books = search_records, authors = groups }
    end,
}
package.loaded["lib/bookshelf_bookorbit_want_source"] = {
    snapshot = function() return { "/tbr.epub" }, "snapshot-v2" end,
}
package.loaded["lib/bookshelf_sort_engine"] = { sort = function(books, priority)
    H.eq(priority[1].key, "title")
    table.sort(books, function(a, b) return a.title < b.title end)
end }
local ref = { chip = "custom" }
H.test("shelves resolve live filters and sorts instead of copying book lists", function()
    tabs.custom = { label = "A", source = { kind = "collection", id = "TBR" }, filter = { status = "new" } }
    H.eq(Query.resolve(ref).label, "A")
    tabs.custom = { label = "B", source = { kind = "genre", id = "Fantasy" }, filter = { status = "reading" } }
    Query.books(ref)
    H.eq(call.source.kind, "genre")
    H.eq(call.filter.status, "reading")
    H.eq(Query.resolve(ref).label, "B")
end)
H.test("deleted and remote shelves fail closed rather than showing the whole library", function()
    H.eq(select(2, Query.resolve({ chip = "gone" })), "missing")
    tabs.remote = { source = { kind = "opds" } }
    H.eq(select(2, Query.paths({ chip = "remote" })), "remote")
    H.eq(#Query.paths({ chip = "gone" }), 0)
end)
H.test("profile folders use the native roots, filter pipeline and light metadata only", function()
    Query.books({ profile = "comics", chip = "profile_manga" })
    H.eq(call.source.kind, "folder_flat")
    H.eq(call.source.id, Profiles.get("comics").roots[1])
    H.eq(call.scope.roots, Profiles.get("comics").roots)
    H.eq(call.sort, Profiles.folderSortPriority(Profiles.get("comics")))
    H.eq(call.opts.light_only, true)
    H.eq(call.limit, math.huge)
    H.eq(Profiles.chip(Profiles.get("comics"), "profile_manga").kind, "folder")
end)
H.test("next-volume and BookOrbit shelves use the existing local source implementations", function()
    Query.paths({ profile = "comics", chip = "next" })
    H.eq(next_call.opts.light_only, true)
    H.eq(next_call.scope.roots, Profiles.get("comics").roots)
    Query.paths({ profile = "prose", chip = "bookorbit_tbr" })
    H.eq(call.source.paths[1], "/tbr.epub")
    H.eq(call.source.id, "snapshot-v2")
end)
H.test("group flattening deduplicates and preserves within-group sort without mutating source", function()
    tabs.custom.sort_priority = { { key = "author" }, { key = "title" } }
    local members = { { filepath = "/z", title = "Z" }, { filepath = "/a", title = "A" } }
    records = { { books = members, books_meta = members }, { filepath = "/z" }, { filepath = "OPDS://x" } }
    local paths = Query.paths(ref)
    H.eq(#paths, 2); H.eq(paths[1], "/a"); H.eq(paths[2], "/z")
    H.eq(members[1].title, "Z")
end)
H.test("current shelf captures the deepest supported drilldown", function()
    local captured = Query.capture({ profile_key = "comics", chip = "profile_manga",
        _drilldown_path = { { kind = "series", payload = { series_name = "Billy Bat" }, label = "Billy Bat" } } }, nil, true)
    H.eq(Query.resolve(captured).source.kind, "single_series")
    H.eq(Query.resolve(captured).source.id, "Billy Bat")
end)
H.test("group book queries retain native metadata even without a secondary sort", function()
    tabs.custom.sort_priority = nil
    local rich = { filepath = "/rich", title = "Actual title", date_added = 123 }
    records = { { books = { { filepath = "/rich" } }, books_meta = { rich } } }
    H.eq(Query.books(ref)[1], rich)
    local priority = { { key = "title" } }
    Query.books(ref, { sort = priority })
    H.eq(call.sort, priority); H.eq(tabs.custom.sort_priority, nil)
end)
H.test("current-shelf queries preserve whole groups without changing the source filter", function()
    records = {}
    local filter = tabs.custom.filter
    for _, kind in ipairs{ "series", "author", "genre", "tag" } do
        local widget = { chip = "custom", _drilldown_path = {
            { kind = kind, whole = true, payload = { series_name = "Group" }, label = "Group" },
        } }
        local captured = Query.capture(widget, nil, true)
        H.eq(captured.drill.whole, true)
        Query.books(captured)
        H.eq(call.filter, nil, "book-detail group search must not inherit the chip filter")
        H.eq(tabs.custom.filter, filter, "never erase the underlying shelf filter")
        widget._drilldown_path[1].whole = nil
        captured = Query.capture(widget, nil, true)
        H.eq(captured.drill.whole, nil)
        Query.books(captured)
        H.eq(call.filter, filter, "ordinary shelf groups retain their filter")
    end
    local folder = { chip = "custom", drill = { kind = "folder", id = "/books", whole = true } }
    Query.books(folder)
    H.eq(call.filter, filter, "folder drills keep the shelf filter")
    local scoped = Query.capture({ profile_key = "comics", chip = "profile_manga",
        _drilldown_path = { { kind = "series", whole = true,
            payload = { series_name = "Billy Bat" }, label = "Billy Bat" } } }, nil, true)
    Query.books(scoped)
    H.eq(call.scope.roots, Profiles.get("comics").roots, "whole groups keep the profile scope")
end)
H.test("search filters current-shelf membership before applying the result cap", function()
    records = { { filepath = "/b500" } }
    tabs.custom.sort_priority = nil
    search_records = {}
    for i = 1, 500 do search_records[i] = { filepath = "/b" .. i, title = "Book " .. i } end
    local books, truncated = Search.search("  Book  ", "current", ref)
    H.eq(#books, 1); H.eq(books[1].filepath, "/b500"); H.eq(truncated, false)
    H.eq(search_call.text, "Book"); H.eq(search_call.limit, nil)
end)
H.test("whole-library and profile search share a bounded result presentation", function()
    local books, truncated = Search.search("Book", "all")
    H.eq(#books, 400); H.eq(truncated, true); H.eq(search_call.scope, nil)
    H.eq(search_call.limit, math.huge)
    Search.search("Book", "comics")
    H.eq(search_call.scope.roots, Profiles.get("comics").roots)
    Search.search("Book", "prose")
    H.eq(search_call.scope.roots, Profiles.get("prose").roots)
end)
H.test("author, series and folder result groups remain available", function()
    groups = { { series_name = "Writer" } }
    local books, truncated, err, found_groups = Search.search("Book", "all")
    H.eq(#books, 399); H.eq(truncated, true); H.eq(err, nil)
    H.eq(found_groups[1].category, "authors")
    H.eq(found_groups[1].record.series_name, "Writer")
    groups = {}
end)
H.test("blank queries and stale scopes do not silently search unrelated books", function()
    H.eq(#Search.search("  ", "all"), 0)
    H.eq(select(3, Search.search("Book", "current", { chip = "gone" })), "missing")
    H.eq(select(3, Search.search("Book", "unexpected")), "missing")
    H.eq(#Search.scopes({ chip = "gone" }), 3)
    H.eq(#Search.scopes(ref), 4)
end)

local shown, queued, notifications = {}, {}, {}
local UI = { show = function(_, d) shown[#shown + 1] = d end,
    close = function(_, d)
        if d.closed then return end
        d.closed = true
        if d.onCloseWidget then d:onCloseWidget() end
    end,
    nextTick = function(_, fn) queued[#queued + 1] = fn end,
    isWidgetShown = function(_, d) return d and not d.closed end,
    getTopmostVisibleWidget = function()
        for i = #shown, 1, -1 do if not shown[i].closed then return shown[i] end end
    end,
}
package.loaded["ui/uimanager"] = UI
local Dialog = H.widget()
function Dialog:getInputText() return self.input end
function Dialog:onShowKeyboard() self.keyboard = true end
package.loaded["ui/widget/inputdialog"] = Dialog
package.loaded["ui/widget/buttondialog"] = Dialog
package.loaded["ui/widget/infomessage"] = Dialog
local Context = require("core/orbitui_context")
Context.notify = function(text) notifications[#notifications + 1] = text end
local Modal = H.widget()
function Modal.sheetRow(row) return row end
function Modal:init()
    self._search_input = { text = self.search_query or "",
        getText = function(input) return input.text end,
        focus = function(input) input.focused = true end,
        onShowKeyboard = function(input) input.keyboard_shown = true end }
end
function Modal:_onSearchSubmit(text)
    self.search_query, self._search_input.text, self.page = text, text or "", 1
    self.config.on_search_submit(text)
end
function Modal:_dismissKeyboard() self._search_input.keyboard_shown = false end
function Modal:onClose() UI:close(self) end
function Modal:onCloseWidget() self.config.on_closed() end
package.loaded["lib/bookshelf_library_modal"] = Modal

H.test("scope and sort stay above the same results and apply the typed query explicitly", function()
    local modal = Search.show{ ref = ref }
    H.eq(modal._search_input.keyboard_shown, true)
    local filters = modal.config.sheet.filters
    H.eq(filters[1].label_func(), "Entire library")
    modal._search_input.text = "Hikaru"
    modal.page = 3
    filters[1].on_tap()
    local scope = shown[#shown]
    scope.buttons[3][1].callback()
    H.eq(scope.closed, true); H.eq(modal.closed, nil)
    H.eq(modal.search_query, "Hikaru"); H.eq(modal.page, 1)
    H.eq(filters[1].label_func(), Profiles.get("comics").label)
    H.eq(search_call.text, "Hikaru"); H.eq(search_call.scope.roots, Profiles.get("comics").roots)
    filters[2].on_tap()
    local sort = shown[#shown]
    sort.buttons[3][1].callback()
    H.eq(filters[2].label_func(), "Author")
    H.eq(shown[#shown], sort); H.eq(sort.closed, true)
    scope.buttons[2][1].callback()
    H.eq(filters[1].label_func(), Profiles.get("comics").label)
    modal:onClose()
end)
H.test("results use the same book panel and retain the caller's reader-opening path", function()
    search_records = { { filepath = "/book", title = "Book" } }
    local opened, held, opened_book
    local open = function(file, book) opened = file; opened_book = book end
    package.loaded["adapters/orbitui_book_panel"] = { show = function(file, opts)
        held = file; H.eq(opts.open_book, open)
    end }
    local modal = Search.results("Book", "all", nil, { open_book = open })
    local row = modal.config.item_at(1)
    modal.config.cell_long_tap(row); H.eq(held, "/book")
    modal.config.on_cell_tap(row); H.eq(opened, "/book")
    assert(modal.closed)
    H.eq(opened_book, search_records[1])
end)
H.test("empty and unavailable search results provide explicit feedback", function()
    search_records = {}
    local modal = Search.results("Missing", "all")
    H.eq(modal.config.empty_state(600, 60).title, "No matches.")
    modal:onClose()
    H.eq(Search.results("Book", "current", { chip = "gone" }), nil)
    H.eq(notifications[#notifications], "This shelf is no longer available.")
end)
H.test("stale results are inert and series still drill into the selected library", function()
    search_records = { { filepath = "/book", title = "Book" } }
    local modal = Search.results("Book", "comics", nil, { open_book = function() error("stale result opened") end })
    local stale = modal.config.item_at(1)
    modal:_onSearchSubmit(nil)
    H.eq(modal.config.item_count(), 0); H.eq(modal.config.sheet.hint(), nil)
    modal.config.on_cell_tap(stale)
    local series = { series_name = "Series", books = { { filepath = "/book" } } }
    local repo = package.loaded["lib/bookshelf_book_repository"]
    local search, withShelf, opened, handle, shelf = repo.searchAll, Context.withShelf
    repo.searchAll = function() return { series = { series }, books = search_records } end
    Context.withShelf = function(profile, open, opts)
        H.eq(profile, "comics"); assert(opts.is_current())
        shelf = { _drilldown_path = {}, _expandSeries = function(self, record)
            opened = record
            self._drilldown_path[1] = { kind = "series", payload = record }
        end, _persistNavState = function(self) handle = self._drilldown_path[1].orbitui_search_return end }
        open(shelf)
    end
    modal:_onSearchSubmit("S")
    H.eq(modal.config.item_at(1).subtitle, "1 volume")
    H.eq(modal.config.sheet.hint(), "1 book · 1 series")
    modal.page = 2
    modal.config.on_cell_tap(modal.config.item_at(1))
    H.eq(opened, series); assert(modal.closed)
    assert(handle)
    H.eq(Search.selectSeriesVolume(shelf, "/wrong"), nil)
    assert(Search.selectSeriesVolume(shelf, "/book"))
    H.eq(shelf._tap_selected_fp, "/book")
    H.eq(Search.restoreResults("obsolete"), nil)
    local restored = Search.restoreResults(handle)
    H.eq(restored.page, 2)
    H.eq(restored.search_query, "S"); H.eq(restored.config.item_at(1).record, series)
    H.eq(restored.config.sheet.filters[1].label_func(), Profiles.get("comics").label)
    H.eq(restored._search_input.keyboard_shown, nil)
    restored:onClose()
    H.eq(Search.restoreResults(handle), nil)
    repo.searchAll, Context.withShelf = search, withShelf
end)
local saved = {}
package.loaded["infra/sui_store"] = {
    get = function(_, key) return saved[key] end,
    set = function(_, key, value) saved[key] = value end,
    del = function(_, key) saved[key] = nil end,
}
H.test("recent searches retain only ten query/scope pairs and do not alias storage", function()
    for i = 1, 12 do Search.remember("Book " .. i, "all") end
    H.eq(#Search.history(), 10); H.eq(Search.history()[1].query, "Book 12")
    Search.remember("BOOK 12", "all")
    H.eq(#Search.history(), 10)
    Search.remember("BOOK 12", "comics")
    H.eq(Search.history()[1].scope, "comics")
    local copy = Search.history(); copy[1].query = "changed"
    H.eq(Search.history()[1].query, "BOOK 12")
    Search.clearHistory(); H.eq(#Search.history(), 0)
    saved.orbitui_search_history = { schema = 99, items = {} }
    Search.remember("Future", "all"); H.eq(saved.orbitui_search_history.schema, 99)
    Search.clearHistory()
end)
H.test("ranking uses cached fields with deterministic ties and no record mutations", function()
    local a = { filepath = "/a", title = "A story", authors = { "Book" } }
    local b = { filepath = "/b", title = "Book", author = "Z" }
    local c = { filepath = "/c", title = "Book two", author = "A" }
    local books = { a, c, b }
    Search.sortBooks(books, "relevance", "Book")
    H.eq(books[1], b); H.eq(books[2], c); H.eq(a.relevance, nil)
    Search.sortBooks(books, "author", "Book")
    H.eq(books[1], c); H.eq(books[3], b)
    Search.sortBooks(books, "title", "Book"); H.eq(books[1], a)
end)
H.test("relevance ranking precedes the cap rather than discarding a late exact hit", function()
    search_records = {}
    for i = 1, 500 do search_records[i] = { filepath = "/" .. i, title = "A Book " .. i } end
    local exact = { filepath = "/exact", title = "Book" }; search_records[501] = exact
    local books, truncated = Search.search("Book", "all", nil, "relevance")
    H.eq(books[1], exact); H.eq(#books, 400); H.eq(truncated, true)
end)
H.test("sort and history choices retain the query and never widen a missing scope", function()
    Search.remember("Old", "deleted")
    local modal = Search.show{ query = "Typed", scope = "comics" }
    modal.config.sheet.action.on_tap()
    local input = shown[#shown]
    input.buttons[3][1].callback()
    shown[#shown].buttons[3][1].callback()
    local next_input = shown[#shown]
    H.eq(next_input.input, "Typed")
    assert(next_input.buttons[3][1].text:find("Author", 1, true))
    next_input.buttons[4][1].callback()
    local picker = shown[#shown]; picker.buttons[1][1].callback()
    H.eq(picker.closed, nil)
    H.eq(notifications[#notifications], "This shelf is no longer available.")
    H.eq(Search.show{ scope = "deleted" }, nil)
end)
H.test("a deferred search cannot cover a newer native navigation destination", function()
    local modal = Search.show{ query = "Book" }
    modal.config.sheet.action.on_tap()
    local input = shown[#shown]
    input.buttons[2][2].callback()
    UI._simpleui_navigation_generation = 1234
    local before = #shown
    table.remove(queued, 1)()
    H.eq(#shown, before)
end)
H.test("history is paged without losing full queries and old controls become inert", function()
    Search.clearHistory()
    for i = 1, 10 do Search.remember("Query " .. i, "all") end
    local modal = Search.show{ query = "Typed" }
    modal.config.sheet.action.on_tap()
    local input = shown[#shown]
    input.buttons[4][1].callback()
    local first = shown[#shown]
    H.eq(#first.buttons, 8)
    input.buttons[2][2].callback(); H.eq(#queued, 0, "replaced input must not submit")
    first.buttons[6][2].callback()
    local second = shown[#shown]
    assert(second.buttons[1][1].text:find("Query 5", 1, true))
    local before = #shown
    first.buttons[1][1].callback(); H.eq(#shown, before)
    second.buttons[1][1].callback()
    H.eq(shown[#shown].input, "Query 5")
    shown[#shown].buttons[2][2].callback()
    table.remove(queued, 1)()
    H.eq(modal.search_query, "Query 5")
    H.eq(UI:getTopmostVisibleWidget(), modal)
end)
H.test("repeated searches reuse book text and immediately pick up changed metadata", function()
    local lower, calls = Search.lower, 0
    Search.lower = function(text) calls = calls + 1; return lower(text) end
    local book = { filepath = "/comics/cache.cbz", title = "Björk", authors = { "Svensson" }, genres = { "Manga" } }
    local first = Search.matcher("manga", false)
    local before = calls
    H.eq(first(book), 0); H.eq(calls, before + 1)
    local second = Search.matcher("björk", false)
    before = calls
    H.eq(second(book), 0); H.eq(calls, before)
    book.genres[1] = "Mystery"
    H.eq(first(book), nil)
    H.eq(Search.matcher("mystery", false)(book), 0)
    H.eq(Search.matcher("mystery", false)(book, nil, true), nil)
    book.title = "Ny titel"
    H.eq(second(book), nil)
    Search.lower = lower
end)
H.finish()
