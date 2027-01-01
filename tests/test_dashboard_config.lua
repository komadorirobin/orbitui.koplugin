package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local Model = require("core/orbitui_dashboard")
local Sources = require("adapters/orbitui_dashboard_sources")
local Config = require("adapters/orbitui_dashboard_settings")
local Dashboard = require("adapters/orbitui_dashboard")
local saved, updates, shown = {}, 0
local home, custom = "simpleui_hs_", "simpleui_cs_test_"
local function key(pfx) return pfx .. "orbitui_dashboard_config" end
package.loaded["infra/sui_store"] = {
    readSetting = function(_, k) return saved[k] end,
    saveSetting = function(_, k, v) saved[k] = v end,
}
package.loaded["screens/sui_homescreen"] = { rebuildLayout = function() updates = updates + 1 end }
package.loaded["logger"] = { warn = function() end }
local Widget = H.widget()
package.loaded["ui/widget/sortwidget"] = Widget
package.loaded["ui/widget/confirmbox"] = Widget
package.loaded["ui/uimanager"] = { show = function(_, dialog) shown = dialog end }
local native_reads, remote_reads, goal_reads, book_reads = 0, 0, 0, 0
package.loaded["modules/module_books_shared"] = { getBookData = function(fp)
    book_reads = book_reads + 1
    return { title = fp, percent = .5 }
end }
package.loaded["integrations/sui_bookorbit_want"] = { getCachedFiles = function()
    remote_reads = remote_reads + 1; return { "/remote" }
end }
package.loaded["modules/module_hardcover"] = {
    _getCached = function() goal_reads = goal_reads + 1; return { goal = 100, progress = 4 } end,
    getGoalTitle = function(goal) return goal.description end,
    ensureFresh = function() goal_reads = goal_reads + 1 end,
}
package.loaded["infra/sui_goals"] = { get = function() return 50 end }
package.loaded["engines/sui_book_sources"] = {
    bind = function(id, params)
        native_reads = native_reads + 1
        return { getFileList = function(ctx)
            if id == "collection" then return { "/" .. params(ctx).coll } end
            return { "/" .. id, "/" .. id, "/hidden", { filepath = "/not-a-file" }, "OPDS://remote" }
        end, filterItem = function(fp) return fp ~= "/hidden" end }
    end,
    listCollectionNames = function() return { "Private", "Favorites" } end,
}
package.loaded["readcollection"] = { coll = { Private = {}, Favorites = {} } }
local sections = {{ key = "local", label = "My library", chips = {
    { key = "chosen", label = "Custom shelf", kind = "folder", source = { kind = "folder", id = "/library" } },
    { key = "remote", label = "Remote", kind = "bookorbit_want", source = { kind = "bookorbit_want" } },
} }}
local profiles = {
    list = function() return sections end,
    get = function(id) for _, p in ipairs(sections) do if p.key == id then return p end end end,
    chip = function(p, id) for _, c in ipairs(p and p.chips or {}) do if c.key == id then return c end end end,
    folderSortPriority = function() return { "title" } end,
    scope = function() return { roots = { "/library" } } end,
}
package.loaded["lib/bookshelf_profiles"] = profiles
local tabs = {
    { id = "valid", label = "Recent shelf", source = { kind = "recent" } },
    { id = "catalog", label = "Catalog", source = { kind = "opds" } },
    { id = "groups", label = "Groups", source = { kind = "shelves" } },
}
package.loaded["lib/bookshelf_tab_model"] = {
    load = function() return tabs end,
    getById = function(id) for _, t in ipairs(tabs) do if t.id == id then return t end end end,
}
package.loaded["lib/bookshelf_book_repository"] = { getBySource = function(source, filter, sort, offset, limit, scope, opts)
    H.eq(source.kind, "folder_flat"); H.eq(source.id, "/library")
    H.eq(sort[1], "title"); H.eq(scope.roots[1], "/library"); H.eq(opts.light_only, true)
    return {{ filepath = "/library/book" }, { books = {{ filepath = "/library/series1" }} }}
end }

H.test("old Home and Custom Screen dashboards migrate once without changing headings or layout", function()
    saved[home .. "orbitui_dashboard_enabled"], saved[custom .. "orbitui_dashboard_enabled"] = true, true
    saved.disabled_orbitui_dashboard_enabled = false
    saved.simpleui_custom_screens = {{ pfx = custom }, { pfx = "disabled_" }}
    saved[home .. "orbitui_dashboard_heading_want"] = "My own label"
    saved[home .. "orbitui_dashboard_dark"] = false
    local layout = { pages = { { modules = { Model.id, "quote" } } } }
    saved.simpleui_layout = layout
    Dashboard.install({ register = function(m) H.eq(m.id, Model.id) end })
    H.eq(Dashboard.readConfig(home).sources.want.kind, "bookorbit")
    H.eq(Dashboard.readConfig(custom).sources.want.kind, "bookorbit")
    H.eq(Dashboard.readConfig("disabled_").sources.want.kind, "bookorbit")
    H.eq(saved.simpleui_layout, layout)
    H.eq(saved[home .. "orbitui_dashboard_heading_want"], "My own label")
    H.eq(saved[home .. "orbitui_dashboard_dark"], false)
    local config = Dashboard.readConfig(home)
    config.order[1] = "new"
    H.eq(Dashboard.readConfig(home).order[1], "hero")
    local again = dofile("adapters/orbitui_dashboard.lua")
    again.install({ register = function() end })
    H.eq(again.readConfig(home).sources.want.kind, "bookorbit")
end)

H.test("fresh screens use local TBR even when enabled via the native picker", function()
    local pfx = "simpleui_cs_new_"
    saved[pfx .. "orbitui_dashboard_enabled"] = true
    H.eq(Dashboard.readConfig(pfx).sources.want.id, "tbr")
    H.eq(Dashboard.readConfig(pfx).sources.new.id, "new_books")
    H.eq(Dashboard.headingItems(nil, pfx)[8].text_func(), "Want to read [Local]: Automatic")
    local data = Dashboard.readData({ pfx = pfx })
    H.eq(data.want[1], "/tbr"); H.eq(data.source_labels.want, "Want to read [Local]")
    H.eq(remote_reads, 0)
end)

H.test("clean registration creates a local Home dashboard without enabling or replacing any page", function()
    local previous = saved
    saved = {}
    Dashboard.install({ register = function() end })
    H.eq(Dashboard.readConfig(home).sources.want.id, "tbr")
    H.eq(saved.simpleui_hs_orbitui_dashboard_enabled, nil)
    H.eq(saved.simpleui_layout, nil)
    H.eq(saved.simpleui_orbitui_dashboard_config_ready, true)
    saved = previous
end)

H.test("layout config normalizes duplicates and unknown keys without mutating its input", function()
    local raw = { version = 1, order = { "new", "oops", "new" }, stats_order = { "week", "week" },
        hidden = { new = true, hero = "false" }, sources = { want = false } }
    local c = Model.config(raw)
    H.eq(c.order[1], "new"); H.eq(c.order[2], "hero"); H.eq(#c.order, 6)
    H.eq(c.stats_order[1], "week"); H.eq(#c.stats_order, 4)
    H.eq(c.hidden.new, true); H.eq(c.hidden.hero, nil)
    H.eq(c.sources.want.kind, "unavailable"); H.eq(raw.order[2], "oops")
    local future = { version = 99, secret = "keep" }
    saved[key("future_")] = future
    H.eq(Dashboard.readConfig("future_").unsupported, true)
    H.eq(Dashboard.editConfig("future_", function() error("must not edit") end), false)
    H.eq(saved[key("future_")], future)
end)

H.test("all visibility combinations reflow without overlap for reordered and rotated layouts", function()
    for mask = 0, 511 do
        local c = Model.config()
        for i, card in ipairs(Model.heading_cards) do c.hidden[card.key] = math.floor(mask / 2 ^ (i - 1)) % 2 == 1 end
        for shift = 0, 5 do
            for i = 1, 6 do c.order[i] = Model.block_order[(i + shift - 1) % 6 + 1] end
            c.stats_order = { "week", "reading_today", "pages_today", "streak" }
            for _, size in ipairs({ { 600, 730 }, { 300, 400 }, { 800, 480 } }) do
                local p = Model.plan(size[1], size[2], c)
                local cards = {}
                for id, r in pairs(p.cards) do
                    H.eq(c.hidden[id], false)
                    assert(r.w > 0 and r.h > 0 and r.x >= 0 and r.y >= p.header_h)
                    assert(r.x + r.w <= p.w and r.y + r.h <= p.h)
                    cards[#cards + 1] = r
                end
                for _, card in ipairs(Model.heading_cards) do H.eq(p.cards[card.key] ~= nil, not c.hidden[card.key]) end
                for i, a in ipairs(cards) do
                    for j = i + 1, #cards do
                        local b = cards[j]
                        assert(a.x + a.w <= b.x or b.x + b.w <= a.x or a.y + a.h <= b.y or b.y + b.h <= a.y)
                    end
                end
            end
        end
    end
end)

H.test("hiding cards avoids source and metadata reads and hiding hero keeps current in ongoing", function()
    local pfx = "isolated_"
    Dashboard.editConfig(pfx, function(c)
        for _, card in ipairs(Model.heading_cards) do c.hidden[card.key] = true end
        c.sources.want = { kind = "bookorbit" }; c.goal = "hardcover"
    end)
    local before = { native_reads, remote_reads, goal_reads, book_reads }
    local ctx = { pfx = pfx, current_fp = "/current", recent_fps = { "/current", "/other" } }
    local data = Dashboard.readData(ctx)
    H.eq(native_reads, before[1]); H.eq(remote_reads, before[2]); H.eq(goal_reads, before[3]); H.eq(book_reads, before[4])
    H.eq(data.current, nil); H.eq(#data.ongoing, 0); H.eq(data.goal, nil)
    Dashboard.editConfig(pfx, function(c) c.hidden.ongoing = nil end)
    data = Dashboard.readData(ctx)
    H.eq(data.ongoing[1].file, "/current")
end)

H.test("native and collection bindings preserve order and filters and fail closed if deleted", function()
    local paths = Sources.files({ kind = "native", id = "new_books" }, {})
    H.eq(#paths, 1); H.eq(paths[1], "/new_books")
    paths = Sources.files({ kind = "native", id = "collection", coll = "Private" }, {})
    H.eq(paths[1], "/Private")
    package.loaded["readcollection"].coll.Private = nil
    local err
    paths, err = Sources.files({ kind = "native", id = "collection", coll = "Private" }, {})
    H.eq(#paths, 0); H.eq(err, true)
    paths, err = Sources.files({ kind = "native", id = "nonexistent" }, {})
    H.eq(#paths, 0); H.eq(err, true)
end)

H.test("saved shelf sources use native scope and flattening and never fall back when disabled", function()
    local source = { kind = "shelf", ref = { profile = "local", chip = "chosen" } }
    local choices = Sources.shelves()
    H.eq(#choices, 3); H.eq(choices[1].label, "My library / Custom shelf")
    H.eq(Sources.label(source), "Custom shelf")
    local files = Sources.files(source, {})
    H.eq(files[1], "/library/book"); H.eq(files[2], "/library/series1")
    local old = sections
    sections = {}
    local err
    files, err = Sources.files(source, {})
    H.eq(#files, 0); H.eq(err, true); H.eq(Sources.label(source), "Source unavailable")
    sections = old
end)

H.test("BookOrbit dashboard auto-refresh only covers visible BookOrbit sources", function()
    local provider = { shouldAutoRefreshHome = function(_, module) return module == "other_module" end }
    Dashboard.wrapWantProvider(provider)
    H.eq(provider.shouldAutoRefreshHome(home), true)
    Dashboard.editConfig(home, function(c) c.hidden.want = true end)
    H.eq(provider.shouldAutoRefreshHome(home), false)
    Dashboard.editConfig(home, function(c) c.sources.new = { kind = "shelf", ref = { profile = "local", chip = "remote" } } end)
    H.eq(provider.shouldAutoRefreshHome(home), true)
    saved.simpleui_bookorbit_want_auto_refresh = false
    H.eq(provider.shouldAutoRefreshHome(home), false)
    H.eq(provider.shouldAutoRefreshHome(home, "other_module"), true)
end)

H.test("source and goal menus edit only this screen and preserve headings and ordinary settings", function()
    local before = Dashboard.readConfig(home)
    local choices = Config.sourceItems("want", nil, custom)
    H.eq(choices[1].text, "Want to read [Local]")
    choices[1].callback(); H.eq(choices[1].checked_func(), true)
    H.eq(Dashboard.readConfig(custom).sources.want.id, "tbr")
    H.eq(Dashboard.readConfig(home).sources.want.kind, before.sources.want.kind)
    local collection = choices[5].sub_item_table_func()[2]
    collection.callback()
    H.eq(Dashboard.readConfig(custom).sources.want.coll, "Favorites")
    local shelf = choices[6].sub_item_table_func()[1]
    shelf.callback(); H.eq(shelf.checked_func(), true)
    local items = Config.items(nil, custom)
    H.eq(#items, 13)
    items[3].sub_item_table_func()[1].callback() -- hero off
    H.eq(Dashboard.readConfig(custom).hidden.hero, true)
    local goal = items[9].sub_item_table_func()[3].sub_item_table_func()
    goal[3].callback(); H.eq(goal[3].checked_func(), true)
    H.eq(Dashboard.readData({ pfx = custom }).goal.source, "Hardcover")
    goal[2].callback()
    H.eq(Dashboard.readData({ pfx = custom }).goal.source, "KOReader")
    H.eq(saved[home .. "orbitui_dashboard_heading_want"], "My own label")
end)

H.test("native and SimpleUI arrange dialogs save current config without overwriting later edits", function()
    local items = Config.items(nil, custom)
    items[1].callback()
    H.eq(shown.title, "Arrange cards")
    local dialog = shown
    dialog.item_table[1], dialog.item_table[6] = dialog.item_table[6], dialog.item_table[1]
    Dashboard.editConfig(custom, function(c) c.hidden.week = true end)
    dialog.callback()
    H.eq(Dashboard.readConfig(custom).order[1], "new"); H.eq(Dashboard.readConfig(custom).hidden.week, true)
    local arrange
    items = Config.items(nil, custom, { show_arrange = function(args) arrange = args end })
    items[2].callback()
    H.eq(arrange.title, "Arrange statistics")
    arrange.items[1], arrange.items[4] = arrange.items[4], arrange.items[1]
    arrange.on_change(arrange.items)
    H.eq(Dashboard.readConfig(custom).stats_order[1], "week")
    H.eq(Dashboard.readConfig(home).stats_order[1], "pages_today")

    local cover = "simpleui_cs_cover_"
    saved[cover .. "orbitui_dashboard_layout"] = "cover_row"
    items = Config.items(nil, cover, { show_arrange = function(args) arrange = args end })
    items[2].callback()
    H.eq(#arrange.items, 3)
    H.eq(arrange.items[1].orig_item, "pages_today")
    H.eq(arrange.items[2].orig_item, "streak")
    H.eq(arrange.items[3].orig_item, "week")
    arrange.items[2], arrange.items[3] = arrange.items[3], arrange.items[2]
    arrange.on_change(arrange.items)
    local config = Dashboard.readConfig(cover)
    H.eq(config.stats_order[2], "reading_today")
    local plan = Model.plan(600, 730, config, 1, "cover_row")
    H.eq(plan.week.x, 0)
    H.eq(plan.streak.x, plan.week.w + plan.gap)
end)

H.test("layout restore needs confirmation and retains source choices and labels", function()
    local before = Dashboard.readConfig(custom)
    local items = Config.items(nil, custom)
    items[#items].callback()
    H.eq(Dashboard.readConfig(custom).order[1], "new")
    shown.ok_callback()
    local after = Dashboard.readConfig(custom)
    H.eq(after.order[1], "hero"); H.eq(after.hidden.hero, nil); H.eq(after.hidden.week, nil)
    H.eq(Model.sourceKey(after.sources.want), Model.sourceKey(before.sources.want))
    H.eq(after.goal, "local")
end)

H.test("straight row count and captions default to four percentages and save per screen", function()
    local cover = "simpleui_cs_cover_"
    local config = Model.config({ version = 1, cover_row_count = 2.5, cover_row_caption = "other" })
    H.eq(config.cover_row_count, 4); H.eq(config.cover_row_caption, "percent")
    H.eq(Model.config({ version = 1, cover_row_count = 6 }).cover_row_count, 4)
    local item = Config.items(nil, cover)[3]
    H.eq(item.text, "Straight cover row")
    local rows = item.sub_item_table_func()
    local counts, captions = rows[1].sub_item_table, rows[2].sub_item_table
    H.eq(#counts, 5); H.eq(counts[4].checked_func(), true); H.eq(captions[1].checked_func(), true)
    counts[5].callback(); captions[2].callback()
    H.eq(counts[5].checked_func(), true); H.eq(captions[2].checked_func(), true)
    H.eq(Dashboard.readConfig(cover).cover_row_count, 5)
    H.eq(Dashboard.readConfig(home).cover_row_count, 4)
    H.eq(Dashboard.readConfig(home).cover_row_caption, "percent")
end)

H.test("new configuration strings switch language without changing saved ids or labels", function()
    G_reader_settings = { readSetting = function() return "sv" end }
    H.eq(Config.items(nil, custom)[1].text, "Ordna kort")
    H.eq(Config.sourceItems("new", nil, custom)[1].text, "Vill läsa [Lokalt]")
    G_reader_settings.readSetting = function() return "en" end
    H.eq(Config.items(nil, custom)[1].text, "Arrange cards")
    H.eq(Dashboard.readHeadings(home).want, "My own label")
end)

H.test("the staircase editor hides classic heading controls without changing the saved layout", function()
    local before = saved[key(custom)]
    local classic = Dashboard.readConfig(custom)
    classic.hidden.hero, classic.hidden.reading_today, classic.hidden.ongoing = true, true, true
    saved[key(custom)] = classic
    local items = Config.items(function() end, custom)
    for _, index in ipairs({ 3, 5, 8 }) do
        assert(items[index].text_func():find("(Off)", 1, true))
        H.eq(items[index].sub_item_table_func()[1].text, "Show card")
    end
    Dashboard.setLayout(custom, "cover_stairs", function() end)
    local staircase_items = Config.items(function() end, custom)
    H.eq(#staircase_items, #items - 2)
    local reading_today = staircase_items[4]
    assert(not reading_today.text_func():find("(Off)", 1, true))
    local choices = reading_today.sub_item_table_func()
    H.eq(#choices, 3)
    H.eq(choices[2].text, "Statistics source")
    H.eq(choices[3].text, "When tapped")
    H.eq(saved[key(custom)], classic)
    Dashboard.setLayout(custom, "classic", function() end)
    local restored = Config.items(function() end, custom)
    H.eq(#restored, #items)
    for _, index in ipairs({ 3, 5, 8 }) do assert(restored[index].text_func():find("(Off)", 1, true)) end
    saved[key(custom)] = before
end)

H.test("card colour choices are per screen, default off and preserve all existing configuration", function()
    local config = saved[key(home)]
    local heading = saved[home .. "orbitui_dashboard_heading_want"]
    H.eq(Dashboard.colourMode(home), "off"); H.eq(Dashboard.colourMode(custom), "off")
    local item = Dashboard.colourItem(function() updates = updates + 1 end, custom)
    local before = updates
    local choices = item.sub_item_table_func()
    H.eq(choices[1].text, "Off"); H.eq(choices[2].text, "Accents"); H.eq(choices[3].text, "Tinted cards")
    H.eq(choices[1].checked_func(), true)
    choices[3].callback()
    H.eq(Dashboard.colourMode(custom), "tinted"); H.eq(Dashboard.colourMode(home), "off")
    H.eq(updates, before + 1); H.eq(saved[key(home)], config)
    H.eq(saved[home .. "orbitui_dashboard_heading_want"], heading)
    H.eq(saved[home .. "orbitui_dashboard_dark"], false)
    H.eq(Dashboard.readData({ pfx = custom }).colour, "tinted")
    choices[1].callback(); H.eq(Dashboard.colourMode(custom), "off")
    saved[custom .. "orbitui_dashboard_colour"] = "future-mode"
    H.eq(Dashboard.colourMode(custom), "off")
    H.eq(saved[custom .. "orbitui_dashboard_colour"], "future-mode", "unknown values must not be rewritten")
end)

H.test("colour label help and choices switch Swedish English without changing saved IDs", function()
    local tr = require("core/orbitui_i18n")
    for _, text in ipairs({ "Card colours", "Accents", "Tinted cards",
        "Colours affect only this reading dashboard. Monochrome screens keep greyscale. Layout, headings and book sources are kept." }) do
        assert(tr(text, "sv") ~= text); H.eq(tr(text, "en"), text)
    end
    G_reader_settings.readSetting = function() return "sv" end
    local item = Dashboard.colourItem(nil, custom)
    H.eq(item.text_func(), "Kortfärger: Av")
    H.eq(item.sub_item_table_func()[3].text, "Tonade kort")
    G_reader_settings.readSetting = function() return "en" end
    H.eq(item.text_func(), "Card colours: Off")
end)
H.test("stat sources persist independently across screens, language changes and statistics-only redraws", function()
    local pfx = "simpleui_test_stats_"
    Dashboard.setLayout(pfx, "classic", function() end)
    local function options(title)
        for _, row in ipairs(Config.items(function() end, pfx)) do
            if row.text_func and row.text_func() == title then
                for _, item in ipairs(row.sub_item_table_func()) do
                    if item.text == "Statistics source" or item.text == "Statistikkälla" then
                        return item.sub_item_table_func()
                    end
                end
            end
        end
        error("Missing statistics source for " .. title)
    end
    local streak = options("Reading streak")
    H.eq(streak[1].checked_func(), true)
    streak[2].callback()
    H.eq(streak[2].checked_func(), true)
    H.eq(options("This week")[1].checked_func(), true)
    H.eq(options("Reading today")[1].checked_func(), true)
    H.eq(options("Pages today")[2].enabled_func(), false)
    H.eq(Dashboard.readConfig(home).stat_sources.streak, nil)
    G_reader_settings.readSetting = function() return "sv" end
    H.eq(options("Lässvit")[1].text, "KOReader (den här enheten)")
    H.eq(options("Lässvit")[2].checked_func(), true)
    G_reader_settings.readSetting = function() return "en" end

    local original = package.loaded["adapters/orbitui_bookorbit_rows"]
    local plugin = { settings = { server_url = "server", username = "reader", catalog_account_identity = "server|reader|true",
        catalog_dashboard_cache = { username = "reader", readingYear = { startDate = os.date("%Y-%m-%d"), minutes = { 0 } },
            readingStreak = { currentStreak = 32 } } } }
    package.loaded["adapters/orbitui_bookorbit_rows"] = { account = function()
        if plugin then return "account", nil, plugin end
    end }
    local ctx = { pfx = pfx, stats = { streak = 2, week_secs = 100 } }
    local data = Dashboard.readData(ctx)
    H.eq(data.stats.streak, 32); H.eq(ctx.stats.streak, 2); H.eq(data.stats.week_secs, 100)
    local widget = { _dashboard_data = data, _dashboard_ctx = ctx, replaceContent = function(self, _, next_data)
        self._dashboard_data = next_data
    end }
    plugin = nil
    Dashboard.updateStats(widget, ctx, true)
    H.eq(widget._dashboard_data.stat_sources.streak, "local")
    H.eq(widget._dashboard_data.stats.streak, 2)
    streak[1].callback()
    H.eq(Dashboard.readData(ctx).stats, ctx.stats)
    package.loaded["adapters/orbitui_bookorbit_rows"] = original
end)
H.test("BookOrbit annual goals survive offline and stats-only redraws and fall back to the local source", function()
    local pfx = "goal_test_"
    local year = tonumber(os.date("%Y"))
    local s = { server_url = "https://books/api/v1", username = "reader", userkey = "fixture",
        catalog_account_identity = "https://books/api/v1|reader|true" }
    local plugin = { settings = s, newClient = function() error("goal reads must stay offline") end }
    local loader = package.loaded.pluginloader
    package.loaded.pluginloader = { getPluginInstance = function(_, name) if name == "bookorbit" then return plugin end end }
    local cached = { username = s.username, readingYear = { startDate = "2001-01-01", minutes = { 7 } },
        readingGoal = { goalBooks = 24, completedBooks = 8, year = year } }
    s.catalog_dashboard_cache = cached
    local config = Model.config()
    for _, card in ipairs(Model.heading_cards) do config.hidden[card.key] = card.key ~= "goal" or nil end
    saved[key(pfx)] = config
    local options
    for _, card in ipairs(Config.items(nil, pfx)) do
        if card.text_func and card.text_func() == "Reading goal" then
            for _, row in ipairs(card.sub_item_table_func()) do
                if row.text == "Goal source" then options = row.sub_item_table_func() end
            end
        end
    end
    H.eq(options[4].text, "BookOrbit"); options[4].callback()
    H.eq(options[4].checked_func(), true)
    local ctx = { pfx = pfx, stats = { books_year = 3 } }
    local widget = { _dashboard_ctx = ctx, _dashboard_data = Dashboard.readData(ctx),
        replaceContent = function(self, _, data) self._dashboard_data = data end }
    local before_hc = goal_reads
    local function expect(source, value, target)
        Dashboard.updateStats(widget, ctx, true)
        local goal = widget._dashboard_data.goal
        H.eq(goal.source, source); H.eq(goal.value, value); H.eq(goal.target, target)
        H.eq(goal.metric, "book"); H.eq(goal_reads, before_hc)
        H.eq(Dashboard.needs.books(pfx), source == "KOReader")
        H.eq(Dashboard.needs.stats(pfx), source == "KOReader")
    end
    expect("BookOrbit", 8, 24)
    cached.readingGoal.completedBooks = 0; expect("BookOrbit", 0, 24)
    cached.readingGoal.completedBooks = 27; expect("BookOrbit", 27, 24)
    cached.readingGoal.year = year - 1; expect("KOReader", 3, 50)
    cached.readingGoal.year = year + 1; expect("KOReader", 3, 50)
    cached.readingGoal.year = year
    for _, invalid in ipairs({ 0, -1, 2.5, "24", false }) do
        cached.readingGoal.goalBooks = invalid; expect("KOReader", 3, 50)
    end
    cached.readingGoal.goalBooks = 24
    cached.readingGoal.completedBooks = nil; expect("KOReader", 3, 50)
    cached.readingGoal.completedBooks = 8
    local goal = cached.readingGoal
    cached.readingGoal = nil; expect("KOReader", 3, 50)
    cached.readingGoal = goal
    s.catalog_dashboard_cache = nil; expect("KOReader", 3, 50)
    s.catalog_dashboard_cache = cached
    s.userkey = nil; expect("KOReader", 3, 50)
    s.userkey = "fixture"
    s.username = "other"; expect("KOReader", 3, 50)
    s.username = "reader"
    s.server_url = "https://other/api/v1"; expect("KOReader", 3, 50)
    s.server_url = "https://books/api/v1"
    saved.simpleui_orbitui_bookorbit_enabled = false; expect("KOReader", 3, 50)
    saved.simpleui_orbitui_bookorbit_enabled = nil; expect("BookOrbit", 8, 24)
    H.eq(Model.goalPaceCaption(widget._dashboard_data.goal, "2026-03-01"),
        Model.goalPaceCaption({ source = "KOReader", value = 8, target = 24 }, "2026-03-01"))
    package.loaded.pluginloader = loader
end)
H.finish()
