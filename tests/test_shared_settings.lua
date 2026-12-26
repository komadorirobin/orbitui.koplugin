package.path = "./?.lua;./components/bookshelf/?.lua;" .. package.path
local H = require("tests/helpers")
local shown, opened_screen, profile, refreshes, updates = nil, nil, nil, 0, 0
local widget = { profile = { chips = { { key = "fiction", label = "Fiction" } } } }
local plugin = {}
package.loaded["core/orbitui_context"] = {
    withShelf = function(key, fn) profile = key; fn(widget) end,
    plugin = function(name) H.eq(name, "bookshelf"); return plugin end,
    refresh = function() refreshes = refreshes + 1 end,
}
package.loaded["screens/sui_settings_window"] = { show = function(_, _, screen)
    opened_screen = screen[1].id
end }
package.loaded["lib/bookshelf_settings"] = {
    _settingsSubItems = function() return { { text = "Existing native setting" } } end,
    _colorsSubItems = function() return { { text = "Native colors" } } end,
    _backgroundSubItems = function() return { { text = "Native backgrounds" } } end,
}
package.loaded["lib/bookshelf_menu_host"] = {
    show = function(opts) shown = opts; return opts end,
    close = function(host) host.closed = true end,
}
package.loaded["adapters/orbitui_updates"] = {
    menuLabel = "Uppdatera OrbitUI", show = function() updates = updates + 1 end,
}
local search_opts, panel_args, shelf_menu, installed, dashboard_installed
package.loaded["core/orbitui_search"] = { show = function(opts) search_opts = opts or true end }
package.loaded["core/orbitui_shelf_query"] = { tagWidget = function() end, capture = function(w)
    return { chip = w.chip, profile = w.profile_key }
end }
package.loaded["adapters/orbitui_book_panel"] = { show = function(file, opts) panel_args = { file, opts } end,
    widget = function() end }
package.loaded["adapters/orbitui_home_shelves"] = {
    shelfMenu = function(w, chip) shelf_menu = { w, chip } end,
    choose = function(ref) shelf_menu = ref end,
    install = function(registry) installed = registry end,
    menuItems = function() return {} end,
}
package.loaded["adapters/orbitui_dashboard"] = {
    install = function(registry) dashboard_installed = registry end,
    menuItems = function() return { { text = "Dashboard toggle" } } end,
}
local Settings = require("adapters/orbitui_settings")
local Integration = require("adapters/orbitui_ui")
H.test("shared settings expose five task areas, settings search and the sole updater", function()
    local host = Settings.show()
    H.eq(host.title, "OrbitUI settings")
    H.eq(#host.item_table, 6)
    H.eq(host.item_table[1].text, "Search settings")
    H.eq(host.item_table[2].text, "Home")
    host.item_table[2].callback()
    H.eq(host.closed, true)
    H.eq(shown.item_table[2].orbitui_id, "home_layout")
    shown.item_table[2].callback(); H.eq(opened_screen, "pages")
    Settings.open("home_dashboard")
    H.eq(shown.item_table[2].text, "Dashboard toggle")
    Settings.library("prose"); H.eq(profile, "prose")
    H.eq(shown.item_table[#shown.item_table - 1].text, "Existing native setting")
    H.eq(shown.item_table[#shown.item_table].text, "Online tools")
    Settings.library("comics"); H.eq(profile, "comics")
    H.eq(package.loaded["lib/bookshelf_settings"]._plugin, plugin)
    Settings.open("interface"); H.eq(opened_screen, "style_settings")
    Settings.open("bars"); H.eq(opened_screen, "bars_settings")
    Settings.open("updates"); H.eq(updates, 1)
    Settings.open("home_advanced"); H.eq(opened_screen, "home_screen_settings")
    Settings.open("file_browser"); H.eq(opened_screen, "library_settings")
    H.eq(host.item_table[3].text, "Library")
    H.eq(host.item_table[4].text, "Dock & interface")
    H.eq(host.item_table[5].text, "Integrations")
    H.eq(host.item_table[6].text, "System & maintenance")
end)
H.test("native component menus are absent and legacy events open the shared settings", function()
    local bs = { buildMenuItems = function(_, items)
        items.bookshelf_settings = { text = "Bookshelf settings" }
        items.bookshelf_action = { callback = function() end }
    end }
    local sui = { addToMainMenu = function(_, items)
        items.simpleui = { text = "Simple UI" }
    end }
    Integration.classes(bs, sui)
    local items = {}
    bs:addToMainMenu(items); sui:addToMainMenu(items)
    H.eq(items.bookshelf_settings, nil); H.eq(items.simpleui, nil)
    H.eq(items.bookshelf_action, nil)
    local installer = Integration.wrap("screens/sui_menu", function(class)
        function class:_buildMenus() return self.orbitui_dock_menu_item end
    end)
    installer(sui)
    H.eq(sui:_buildMenus(), require("adapters/orbitui_navbar").menuItem)
    sui:addToMainMenu(items)
    H.eq(items.simpleui, nil)
    Settings.menuEntry().callback(); H.eq(shown.title, "OrbitUI settings")
    sui:onSimpleUISettingsWindow(); H.eq(shown.title, "OrbitUI settings")
end)
H.test("the protected OrbitUI tab follows quick actions and precedes native tabs", function()
    local hook
    package.loaded["infra/sui_menu_hooks"] = { ORDER = { MENU_HIDE = 5 }, register = function(s) hook = s end }
    local item = Settings.menuEntry()
    item.id = "orbitui_settings"
    package.loaded["ui/menusorter"] = { findById = function() return item end }
    Settings.registerMenu()
    local first, tools, native = { id = "filemanager" }, { id = "tools", item }, { id = "main" }
    local tabs = { first, tools, native }
    local menu = { ui = { simpleui = { _orbitui_owned = true } }, tab_item_table = tabs }
    hook.prepare(menu)
    H.eq(tabs[1].id, "orbitui_settings_tab")
    local quick_actions = { id = "_sui_qs_panel", _sui_qs_panel = true }
    table.insert(tabs, 1, quick_actions) -- the panel hook runs after menu hiding
    hook.prepare(menu)
    H.eq(#tabs, 5)
    H.eq(tabs[1], quick_actions)
    H.eq(tabs[2][1], item)
    H.eq(tabs[3], first)
    H.eq(tabs[4], tools); H.eq(#tools, 0)
    H.eq(tabs[5], native)
end)
H.test("legacy Home book-menu and search calls route to shared services", function()
    local hold = Integration.wrap("features/library/sui_book_hold_dialog", {})
    local opts = { open_settings_fn = function() end }
    hold.show("/book", opts)
    H.eq(panel_args[1], "/book"); H.eq(panel_args[2], opts)
    Integration.wrap("features/library/sui_library_search", {}).show()
    H.eq(search_opts, true)
end)
H.test("library seams retain the book-opening path and only invalidate after the native status write", function()
    local commits, opened = 0
    local bs = Integration.wrap("lib/bookshelf_widget", {
        _commitBookStatus = function(_, book, status)
            H.eq(book.filepath, "/book"); H.eq(status, "complete"); commits = commits + 1
        end,
        _openBook = function(_, book) opened = book.filepath end,
        chip = "next", profile_key = "comics",
    })
    bs:orbitui_search("Billy Bat")
    H.eq(search_opts.ref.profile, "comics"); H.eq(search_opts.query, "Billy Bat")
    search_opts.open_book("/book"); H.eq(opened, "/book")
    bs:orbitui_shelf_menu("next"); H.eq(shelf_menu[1], bs)
    bs:_commitBookStatus({ filepath = "/book" }, "complete")
    H.eq(commits, 1); H.eq(refreshes, 1)
end)
H.test("saved Home modules register via the component loader seam", function()
    local module_id
    local registry = { register = function(mod) module_id = mod.id end }
    H.eq(Integration.wrap("modules/moduleregistry", registry), registry)
    H.eq(installed, registry)
    H.eq(dashboard_installed, registry)
    H.eq(module_id, "orbitui_bookorbit_achievements")
end)
H.test("owned labels follow Swedish locale without replacing component translators", function()
    G_reader_settings = { readSetting = function() return "sv_SE" end }
    H.eq(require("core/orbitui_i18n")("OrbitUI settings"), "OrbitUI-inställningar")
    H.eq(require("core/orbitui_i18n")("Show this shelf on Home"), "Visa den här hyllan på Hem")
    G_reader_settings = nil
end)
H.finish()
