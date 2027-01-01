package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local map = dofile(root .. "/core/orbitui_module_map.lua")
local embedded = getmetatable(map).orbitui_embedded
local function read(name)
    local f = io.open(root .. "/components/simpleui/" .. name .. ".lua", "rb")
    if f then local s = f:read("*a"); f:close(); return s end
    return (assert(embedded[name], name))
end
local function run(source, env)
    env = setmetatable(env or {}, { __index = _G })
    if setfenv then return setfenv(assert(loadstring(source)), env)() end
    return assert(load(source, "October 30 upstream", "t", env))()
end
local function part(source, first, last)
    local a = assert(source:find(first, 1, true), first)
    return source:sub(a, assert(source:find(last, a + #first, true), last) - 1)
end
local function store(data)
    return { get = function(_, k) return data[k] end,
        set = function(_, k, v) data[k] = v end,
        del = function(_, k) data[k] = nil end,
        isTrue = function(_, k) return data[k] == true end,
        nilOrTrue = function(_, k) return data[k] ~= false end }
end
H.test("all reviewed embedded sources are valid Lua and retain the path-map API", function()
    for name, source in pairs(embedded) do
        assert(map[name]); assert((loadstring or load)(source))
        H.eq(source, read(name))
    end
    local n = 0; for _, path in pairs(map) do H.eq(type(path), "string"); n = n + 1 end
    H.eq(map["lib/bookshelf_hardcover_activity"], "components/bookshelf/lib/bookshelf_hardcover_activity.lua")
    assert(embedded["engines/sui_screen_gestures"])
    H.eq(map["modules/reading_stats/sui_projection"], "components/simpleui/modules/reading_stats/sui_projection.lua")
    H.eq(map["features/library/sui_library_counts"], "components/simpleui/features/library/sui_library_counts.lua")
    H.eq(map["infra/stats/sui_stats_goal_pace"], "components/simpleui/infra/stats/sui_stats_goal_pace.lua")
    H.eq(map["infra/stats/sui_stats_year_ago"], "components/simpleui/infra/stats/sui_stats_year_ago.lua")
    H.eq(map["features/library/sui_recent_folders"], "components/simpleui/features/library/sui_recent_folders.lua")
    H.eq(n, 584)
end)
H.test("Critter defaults copy only and per-screen picks topics and decorations survive", function()
    local data = { simpleui_hs_critter_pick = "hazel", custom_critter_pick = "suey",
        custom_critter_reactions = false, custom_critter_decor_left = { "lamp" },
        custom_critter_cat_today = false, simpleui_critter_cfg_source = "builtin" }
    local st = store(data)
    local cfg = { readChoice = function(key, _, default) return data[key] or default end }
    local S = run(read("modules/critter/settings"), { unpack = unpack or table.unpack, require = function(n)
        if n == "infra/sui_store" then return st end
        if n == "infra/sui_config" then return cfg end
        if n == "modules/critter/phrases" then return { CATEGORIES = { { id = "today" } } } end
        error(n)
    end })
    S.migrateLegacy(); H.eq(S.pick(), "hazel"); H.eq(data.simpleui_hs_critter_pick, "hazel")
    local scoped = S.forScreen("custom_")
    H.eq(scoped.pick(), "suey"); H.eq(scoped.reactionsOn(), false)
    H.eq(scoped.categoryOn("today"), false); H.eq(scoped.source(), "builtin")
    local ids = scoped.decorIds("left"); ids[1] = "edited"
    H.eq(scoped.decorIds("left")[1], "lamp")
    scoped.setPick("argos"); H.eq(S.pick(), "hazel"); H.eq(scoped.pick(), "argos")
    S.setPick("frankie"); S.migrateLegacy(); H.eq(S.pick(), "frankie")
end)
H.test("Android native Bluetooth API stays read-only and cached", function()
    local reads = 0
    local bt = run(read("screens/sui_bluetooth"), { require = function(n)
        H.eq(n, "device")
        return { hasBluetoothToggle = function() return true end,
            isBluetoothOn = function() reads = reads + 1; return true end }
    end, io = { popen = function() error("Android must not launch platform probes") end } })
    H.eq(bt.isAvailable(), true); H.eq(bt.isOn(), true); H.eq(bt.isOn(), true); H.eq(reads, 1)
    bt.setState(false); H.eq(bt.isOn(), false); bt.reset(); H.eq(bt.isOn(), true); H.eq(reads, 2)
end)
H.test("unavailable Kindle Bluetooth is not misreported as an available backend", function()
    local bt = run(read("screens/sui_bluetooth"), { require = function(n)
        if n == "device" then return { isKindle = function() return true end } end
        error("unavailable")
    end, io = { popen = function() return nil end } })
    H.eq(bt.isAvailable(), false); H.eq(bt.isOn(), false)
end)
H.test("menu pruning restores order and protects shared settings and Quick Settings", function()
    local deps = { ["infra/sui_store"] = store({}), ["infra/sui_i18n"] = {
        translate = function(s) return s end, ngettext = function(s) return s end },
        ["infra/sui_menu_hooks"] = {} }
    local hide = run(read("features/sui_menu_hide"), { require = function(n) return assert(deps[n], n) end })
    local settings = { id = "orbitui_settings", text = "OrbitUI" }
    local tabs = { { id = "tools", settings }, { id = "filemanager" }, { id = "_sui_qs_panel" } }
    local log = {}
    hide.prune(tabs, { tools = true, orbitui_settings = true, filemanager = true, _sui_qs_panel = true }, log)
    H.eq(#tabs, 2); H.eq(tabs[1][1], settings); H.eq(tabs[2].id, "_sui_qs_panel")
    hide.restore(log); H.eq(#tabs, 3); H.eq(tabs[2].id, "filemanager")
    local tree = hide.extractTree({ { id = "tab", { id = "dynamic", text_func = function()
        error("must not inspect native values/providers") end } } })
    H.eq(tree[1].children[1].text, "dynamic")
end)
H.test("menu visibility copy only affects shared IDs and preserves access to OrbitUI settings", function()
    local deps = { ["infra/sui_store"] = store({}), ["infra/sui_i18n"] = {
        translate = function(s) return s end, ngettext = function(s) return s end },
        ["infra/sui_menu_hooks"] = {} }
    local hide = run(read("features/sui_menu_hide"), { require = function(n) return assert(deps[n], n) end })
    local settings = { id = "orbitui_settings" }
    local reader = { { id = "tools", settings, { id = "reader_only" },
        { id = "shared_show" }, { id = "shared_hide" } } }
    local file_manager = { { id = "tools", { id = "shared_show" }, { id = "shared_hide" },
        { id = "fm_only" } } }
    local fm_hidden = { tools = true, shared_hide = true, fm_only = true }
    local reader_hidden = { reader_only = true, shared_show = true }
    local copy = hide.mirrorHidden(hide.extractTree(file_manager), hide.extractTree(reader), fm_hidden, reader_hidden)
    H.eq(copy.reader_only, true)
    H.eq(copy.shared_show, nil)
    H.eq(copy.shared_hide, true)
    H.eq(copy.fm_only, nil)
    H.eq(reader_hidden.shared_show, true)
    hide.prune(reader, copy)
    H.eq(#reader, 1)
    H.eq(reader[1][1], settings)
    H.eq(reader[1][2].id, "shared_show")
    H.eq(#reader[1], 2)
end)
H.test("hosted file browser keeps the native cover action", function()
    local source = read("features/library/sui_book_hold_dialog")
    local module = { show = function() end }
    require("adapters/orbitui_ui").wrap("features/library/sui_book_hold_dialog", module)
    local ctx = { path = "book.epub", book_props = {}, close = function() end }
    local native = { text = "Cover" }
    local coverItem = run(part(source, "local function coverItem(ctx)", "-- Rows of the book actions")
        .. "return coverItem", {
        M = module, _ = function(s) return s end,
        filemanagerutil = { genBookCoverButton = function(path, props, close)
            H.eq(path, ctx.path); H.eq(props, ctx.book_props); H.eq(close, ctx.close)
            return native
        end },
        Rows = { tag = function(item, icon) item.sui_icon = icon; return item end },
        require = function() error("must not load the new editor in hosted mode") end,
    })
    H.eq(coverItem(ctx), native)
    H.eq(native.sui_icon, "cover")
    module.orbitui_keep_native_cover = nil
    H.eq(coverItem(ctx).text, "Book cover")
end)
H.test("menu hiding teardown restores both live menus and cancels deferred snapshots", function()
    local data, steps, queued, unscheduled = {}, {}, {}, 0
    local menu = { tab_item_table = { { id = "filemanager" }, { id = "tools" } } }
    local ui = { scheduleIn = function(_, _, fn, arg) queued[#queued + 1] = { fn, arg } end,
        unschedule = function() unscheduled = unscheduled + 1 end }
    local deps = { ["infra/sui_store"] = store(data),
        ["infra/sui_i18n"] = { translate = function(s) return s end, ngettext = function(s) return s end },
        ["infra/sui_menu_hooks"] = { TARGET = { FM = "fm", READER = "reader" },
            ORDER = { MENU_HIDE = 5, TAB_LAYOUT = 30 }, register = function(s) steps[#steps + 1] = s end },
        ["ui/uimanager"] = ui, ["features/sui_style"] = { SLOTS = {} } }
    local hide = run(read("features/sui_menu_hide"), {
        require = function(n) return assert(deps[n], n) end,
        package = { loaded = { ["apps/reader/readerui"] = { instance = { menu = menu } } } } })
    local a, b = {}, {}; hide.install(a); hide.install(b)
    data.simpleui_menu_hidden_reader = { filemanager = true }
    steps[1].prepare(menu, "reader"); H.eq(#menu.tab_item_table, 1)
    hide.uninstall(a); H.eq(#menu.tab_item_table, 1); hide.uninstall(b)
    H.eq(#menu.tab_item_table, 2); H.eq(unscheduled, 1)
    for _, task in ipairs(queued) do task[1](task[2]) end -- no disk write after teardown
end)
H.test("new Critter games are pure and preserve UTF-8 bounded quote selection", function()
    local games = run(read("modules/critter/games"))
    local fixed = function() return 1 end
    local move, outcome = games.rps("paper", fixed); H.eq(move, "rock"); H.eq(outcome, "win")
    local side, right = games.coin("heads", fixed); H.eq(side, "heads"); H.eq(right, true)
    local quote = games.pickQuote({ { q = string.rep("å", 120) }, { q = "Kort", a = "A" } }, fixed)
    H.eq(quote.q, "Kort")
    H.eq(games.quiz({ { q = "Q", a = "A" } }, fixed), nil)
end)
H.test("Critter current book respects hidden recent entries and a thirty-item bound", function()
    local hist, probes = {}, 0
    for i = 1, 31 do hist[i] = { file = "/" .. i, time = 0 } end
    local deps = { ["libs/libkoreader-lfs"] = { attributes = function(path)
        probes = probes + 1; return path == "/31" and "file" or nil end },
        ["modules/module_books_shared"] = { isHiddenEntry = function(entry) return entry.file == "/2" end },
        ["features/library/sui_recent_hidden"] = { snapshot = function() return { ["/1"] = true } end } }
    deps["modules/module_books_shared"].historyPath = function(entry)
        if deps["libs/libkoreader-lfs"].attributes(entry.file, "mode") == "file" then return entry.file end
    end
    local book = run(read("modules/critter/book"), { require = function(n) return assert(deps[n], n) end,
        package = { loaded = { readhistory = { hist = hist } } } })
    H.eq(book.current(100), nil); H.eq(probes, 28)
    H.eq(book.facts("Title", 0.5, nil, 100), nil)
    H.eq(book.facts("Title", 0.5, 0, 100).percent, 50)
end)
H.test("grid quick actions stay opt-in and capacity follows its own screen", function()
    local data = {}; local SUISettings = store(data)
    local cfg = { readChoice = function(k, _, d) return data[k] or d end,
        readClampedInt = function(k, lo, hi, d) return math.max(lo, math.min(hi, data[k] or d)) end }
    local source = read("modules/module_quick_actions")
    local code = part(source, "local MAX_QA_ITEMS =", "-- Smallest gap") ..
        part(source, "-- Grid of an instance", "local function buildQAWidget") .. "\nreturn _maxItems"
    local capacity = run(code, { Config = cfg, SUISettings = SUISettings })
    H.eq(capacity("qa_1", "home_"), 6)
    data.home_qa_1_layout = "grid"; data.home_qa_1_grid_cols = 7; data.home_qa_1_grid_rows = 4
    H.eq(capacity("qa_1", "home_"), 28); H.eq(capacity("qa_1", "other_"), 6)
end)
H.test("boot warming is inert after navigation reader suspend rotation or teardown", function()
    local source = read("infra/sui_patches")
    local code = part(source, "local _idle_warm_token", "-- Runs `open`,")
    local function fixture(change)
        local queue, calls, plugin, fm, instance = {}, {}, {}, {}, {}
        local ui = { scheduleIn = function(_, _, fn) queue[#queue + 1] = fn end,
            nextTick = function(_, fn) queue[#queue + 1] = fn end }
        local env = { _live_plugin = plugin, _hs_boot_done = true,
            HS = { _instance = instance }, UIManager = ui,
            liveFM = function() return fm end, isAppExiting = function() return false end,
            _materializeLazyListing = function() calls.list = true end,
            _warmFolderCovers = function(valid) H.eq(valid(), true); calls.warm = true end,
            package = { loaded = {} } }
        env.liveHS = function() return env.HS end
        env.HS.visible = function() return env.HS._instance end
        env.UI = { scheduleAfterRound = function(_, fn) queue[#queue+1] = fn end }
        env._scheduleIdleTabWarm = function() end
        run(code .. "\n_scheduleIdleLibraryWarm()", env)
        change(env, plugin, instance)
        for _i = 1, 2 do local fn = table.remove(queue, 1); if fn then fn() end end
        return calls
    end
    local normal = fixture(function() end); H.eq(normal.list, true); H.eq(normal.warm, true)
    for _, change in ipairs({
        function(e) e.UIManager._simpleui_navigation_generation = 1 end,
        function(e) e.package.loaded["apps/reader/readerui"] = { instance = {} } end,
        function(_, p) p._simpleui_suspended = true end,
        function(e) e.HS._instance = {} end,
        function(e) e._hs_boot_done = false end,
        function(e) e._live_plugin = {} end,
        function(_, _, i) i._parked = true end,
    }) do local calls = fixture(change); H.eq(calls.list, nil); H.eq(calls.warm, nil) end
end)
H.test("neither list nor mosaic extracts a folder cover for the parent navigation row", function()
    local plan = read("features/library/sui_folder_cover_plan")
    local testRow = part(plan, "function M.isFolderRow", "function M.folderName")
    local list = part(read("features/library/sui_list_patches"), "local function drawFolderRow", "local lead =")
    local grid = part(read("features/library/sui_mosaic_patches"), "local function drawFolderCover", "local display = readDisplay()")
    local Plan = {}
    local update, mosaic = run(testRow .. list .. "return true end\n"
        .. grid .. "return true end\nreturn drawFolderRow, drawFolderCover", {
        M = Plan, Plan = Plan, Settings = { isEnabled = function() return true end },
        deferToScreen = function() return false end,
    })
    local row = { menu = {}, do_cover_image = true, mandatory = "folder",
        entry = { path = "/books/..", is_go_up = true } }
    for _, fn in ipairs({ update, mosaic }) do
        assert(not fn(row), "parent must not start a cover lookup")
        row.entry = { path = "/books/01" }
        assert(fn(row), "real folders should still resolve covers")
        row.entry = { path = "virtual-parent", is_go_up = true }
        assert(not fn(row))
    end
end)
H.test("folder warm-up runs one bounded visible entry per tick and cancels on path changes", function()
    local source = part(read("features/library/sui_folder_cover_plan"), "function M.warmFolderListings", "return M")
    local queue, probes, valid = {}, 0, true
    local M = { isRealFolder = function() return true end, resolveStyle = function() end }
    run(source, { M = M, Settings = { isEnabled = function() return true end },
        CoverFinder = { getDirSummary = function() probes = probes + 1 end },
        require = function() return { nextTick = function(_, fn) queue[#queue + 1] = fn end } end })
    local fc = { item_table = {}, path = "/a", page = 1, perpage = 100 }
    for i = 1, 100 do fc.item_table[i] = { path = "/a/" .. i } end
    M.warmFolderListings(fc, function() return valid end); H.eq(probes, 1)
    fc.path = "/b"; table.remove(queue, 1)(); H.eq(probes, 1)
    fc.path = "/a"; M.warmFolderListings(fc, function() return valid end)
    while #queue > 0 do table.remove(queue, 1)() end
    H.eq(probes, 65) -- one first attempt, then at most 64 entries
end)
H.test("plural header parser supports Swedish and chained Slavic and ternary forms", function()
    local source = part(read("infra/sui_i18n"), "local function parsePluralExpression", "-- Language detection")
    local parse, parsePO = run(source .. "\nreturn parsePluralExpression, parsePO", {
        util = { trim = function(s) return (s:gsub("^%s*(.-)%s*$", "%1")) end },
    })
    local sv = assert(parse("nplurals=2; plural=(n != 1);"))
    H.eq(sv(1), 0); H.eq(sv(2), 1); H.eq(sv(0), 1)
    local ru = assert(parse("nplurals=3; plural=n%10==1 && n%100!=11 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2;"))
    H.eq(ru(1), 0); H.eq(ru(2), 1); H.eq(ru(11), 2); H.eq(ru(21), 0)
    local nested = assert(parse("nplurals=3; plural=n==1 ? n<2 ? 0 : 1 : 2;"))
    H.eq(nested(1), 0); H.eq(nested(5), 2)
    for _, lang in ipairs({ "ru", "pl", "cs", "lt_LT", "uk" }) do
        -- Exercise the actual PO reader, including legal wrapped header lines.
        local entries, fn = parsePO(root .. "/components/simpleui/locale/" .. lang .. ".po")
        assert(entries and next(entries), lang); assert(fn, lang)
        for n = 0, 200 do
            local expected
            if lang == "cs" then expected = n == 1 and 0 or (n >= 2 and n <= 4 and 1 or 2)
            elseif lang == "pl" then expected = n == 1 and 0 or (n % 10 >= 2 and n % 10 <= 4 and (n % 100 < 10 or n % 100 >= 20) and 1 or 2)
            elseif lang == "lt_LT" then expected = n % 10 == 1 and n % 100 ~= 11 and 0 or (n % 10 >= 2 and (n % 100 < 10 or n % 100 >= 20) and 1 or 2)
            else expected = n % 10 == 1 and n % 100 ~= 11 and 0 or (n % 10 >= 2 and n % 10 <= 4 and (n % 100 < 12 or n % 100 > 14) and 1 or 2) end
            H.eq(fn(n), expected, lang .. " plural " .. n)
        end
    end
end)
H.test("long action-sheet messages scroll within half of the native page height", function()
    local freed, args, scrolling = 0, nil, 0
    local TextBoxWidget = { new = function(_, opts)
        return { getSize = function() return { h = #opts.text } end,
            free = function() freed = freed + 1 end }
    end }
    local code = part(read("engines/sui_action_sheet"), "local MESSAGE_MAX_SHARE", "-- Message line:")
    local build = run(code .. "\nreturn buildMessage", {
        TextBoxWidget = TextBoxWidget, Font = { getFace = function() return {} end },
        SUIStyle = { FS_BODY = 16, FS_DETAIL = 12 }, COLOR = { text_primary = {} },
        require = function(n) H.eq(n, "ui/widget/scrolltextwidget"); return { new = function(_, opts)
            args = opts; scrolling = scrolling + 1; return opts end } end })
    local ctx = { page_h = 100, inner_w = 200, SZ = function(v) return v end }
    build(ctx, "Short", true); H.eq(freed, 0); H.eq(scrolling, 0)
    local dialog = {}; build(ctx, string.rep("L", 200), false, nil, dialog)
    H.eq(freed, 1); H.eq(scrolling, 1); H.eq(args.height, 50); H.eq(args.dialog, dialog)
end)
H.test("page-turn totals and weekly bars reuse the same ledger snapshot", function()
    local code = part(read("modules/module_stats_provider"), "local function timeSeriesFromLedger", "-- Query 2")
    local fetch = run(code .. "\nreturn SP.periodTotals", { SP = {} })
    local monday = { day="2026-10-26", secs=50, pages=1, turns=5 }
    local friday = { day="2026-10-30", secs=40, pages=2, turns=3 }
    local snap = { list={ monday, friday }, entry=function(_, day)
        if day == friday.day then return friday elseif day == monday.day then return monday end
    end }
    local stats = fetch(snap, {year=2026, month=10, day=30, wday=6})
    H.eq(stats.today_pages, 2); H.eq(stats.total_turns, 8); H.eq(stats.today_turns, 3)
    H.eq(stats.week_series.start, monday.day)
    H.eq(table.concat(stats.week_series.secs, ","), "50,0,0,0,40,0,0")
end)
H.test("Critter panel suggestions cannot open a book after a newer reader or navigation", function()
    local code = part(read("modules/critter/panel_row"), "local function openBook", "-- Opens the settings")
    local queue, opens, reader, rui = {}, 0, {}, {}
    rui.instance = reader; reader.switchDocument = function(_, file) H.eq(file, "/book.epub"); opens = opens + 1 end
    local ui = { nextTick = function(_, fn) queue[#queue + 1] = fn end }
    local open = run(code .. "\nreturn openBook", { UIManager = ui,
        package = { loaded = { ["apps/reader/readerui"] = rui } },
        VirtualPaths = { toVirtual = function(file) return file end } })
    local menu = { onClose = function() end }
    open(menu, "/book.epub"); table.remove(queue, 1)(); H.eq(opens, 1)
    open(menu, "/book.epub"); rui.instance = {}; table.remove(queue, 1)(); H.eq(opens, 1)
    rui.instance = reader; open(menu, "/book.epub"); ui._simpleui_navigation_generation = 1
    table.remove(queue, 1)(); H.eq(opens, 1)
end)
H.test("raw alpha scan respects both pixel strides and row padding", function()
    local code = part(read("modules/critter/sprite"), "local function alphaLayout", "-- Pixel unit")
    for _, bpp in ipairs({ 2, 4 }) do
        local bytes, stride = {}, bpp * 3 + 4
        for i = 0, stride * 4 - 1 do bytes[i] = 255 end
        for y = 2, 3 do for x = 0, 2 do bytes[y * stride + x * bpp + bpp - 1] = 0 end end
        local pointer
        pointer = function(offset) return setmetatable({}, {
            __add = function(_, n) return pointer(offset + n) end,
            __index = function(_, n) return bytes[offset + n] end,
        }) end
        bytes[stride + bpp - 1] = 0
        bytes[stride + 3 * bpp - 1] = 0
        local scan, base = run(code .. "\nreturn transparentFoot, baseSpan", {
            has_ffi = true,
            ffi = { cast = function() return pointer(0) end },
            Blitbuffer = { TYPE_BB8A = 2, TYPE_BBRGB32 = 4 } })
        local image = { data = bytes, stride = stride, getType = function() return bpp end,
            getWidth = function() return 3 end, getHeight = function() return 4 end,
            getPixel = function() error("raw scan must not allocate pixel wrappers") end }
        H.eq(scan(image), 2)
        local left, right = base(image, 2, 1)
        H.eq(left, 1)
        H.eq(right, 2)
        image.data = nil
        left, right = base(image, 2, 1)
        H.eq(left, 0)
        H.eq(right, 3)
    end
end)
H.test("new visible menu and page-turn controls translate in Swedish without global gettext replacement", function()
    local native = function(s) return s end
    local deps = { logger = { info = function() end, warn = function() end, dbg = function() end },
        gettext = native, util = { trim = function(s) return s:match("^%s*(.-)%s*$") end },
        ["infra/sui_paths"] = { getPluginDir = function() return root .. "/components/simpleui/" end } }
    local i18n = run(read("infra/sui_i18n"), { require = function(n) return assert(deps[n], n) end,
        G_reader_settings = { readSetting = function() return "sv" end } })
    for _, text in ipairs({ "Hide Menu Items", "Show this menu", "Show All Items", "Reader",
        "Apply File Manager Layout to Reader",
        "Pages turned", "Total pages turned", "Show Tiny Critter", "Tiny Critter Settings", "Let's play", "Guess the author" }) do
        assert(i18n.translate(text) ~= text, text)
    end
    H.eq(i18n.ngettext("%d hidden", "%d hidden", 2), "%d dolda"); H.eq(native("Reader"), "Reader")
end)
H.test("global Critter menus never inherit a Home editor prefix and panel edits use their own prefix", function()
    local selected, seen = {}, {}
    local function noop() end
    local settings = { forScreen = function(pfx)
        seen[#seen + 1] = pfx or "global"
        return selected
    end }
    local cfg = { makeRadioSubmenuItem = function(opts) return opts end }
    local deps = { ["ffi/util"] = {}, util = {}, ["infra/sui_config"] = cfg,
        ["features/sui_arrange"] = { makeSectionedItem = function(opts) return opts end },
        ["infra/sui_i18n"] = { translate = function(s) return s end },
        ["modules/critter/assets"] = { relist = noop, ensureUserDir = noop,
            userDir = function() return "critters" end, userDecorDir = function() return "decor" end },
        ["modules/critter/phrases"] = {}, ["modules/critter/settings"] = settings }
    deps["ffi/util"].template = function(s) return s end
    local menu = run(read("modules/critter/menu"), { require = function(n) return assert(deps[n], n) end })
    local ctx = { pfx = "simpleui_hs_", refresh = noop }
    menu.getItems(ctx); H.eq(seen[1], "global")
    menu.makeSettingsItem(ctx, "simpleui_hs_").sub_item_table_func(); H.eq(seen[2], "simpleui_hs_")
    menu.makeSettingsItem(ctx, "simpleui_qs_bar_").sub_item_table_func(); H.eq(seen[3], "simpleui_qs_bar_")
end)
H.finish()
