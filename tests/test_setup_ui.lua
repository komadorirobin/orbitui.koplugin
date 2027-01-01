package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local Model = require("core/orbitui_setup")
local Copy = require("core/orbitui_libraries").copy
local files, data, settings, books, queue, windows, hosts, redraws
local bookorbit
package.loaded.pluginloader = { getPluginInstance = function(_, name) if name == "bookorbit" then return bookorbit end end }
local function store(values)
    return { data = values, readSetting = function(_, k) return values[k] end,
        saveSetting = function(_, k, v) values[k] = v end, delSetting = function(_, k) values[k] = nil end,
        flush = function() end }
end
package.loaded["datastorage"] = { getSettingsDir = function() return "/settings" end }
package.loaded["libs/libkoreader-lfs"] = {
    attributes = function(path) return files[path] end,
    mkdir = function(path) files[path] = "directory"; return true end,
}
-- lfs.dir returns names, not numeric indices.
package.loaded["libs/libkoreader-lfs"].dir = function()
    local names, index = {}, 0
    for path in pairs(files) do local name = path:match("^/settings/([^/]+)$"); if name then names[#names + 1] = name end end
    return function() index = index + 1; return names[index] end
end
package.loaded.luasettings = { open = function(_, path) H.eq(path, "/settings/orbitui/setup.lua"); return store(data) end }
package.loaded.logger = { warn = function() end }
local UI = {
    nextTick = function(_, fn) queue[#queue + 1] = fn end,
    show = function(_, widget) windows[#windows + 1] = widget end,
    close = function(_, widget) widget.closed = true; if widget.onCloseWidget then widget:onCloseWidget() end end,
}
package.loaded["ui/uimanager"] = UI
for _, name in ipairs({ "infomessage", "inputdialog", "pathchooser", "confirmbox" }) do
    package.loaded["ui/widget/" .. name] = { new = function(_, opts)
        opts.onShowKeyboard = function() end
        opts.getInputText = function(self) return self.input end
        return opts
    end }
end
package.loaded["lib/bookshelf_menu_host"] = {
    show = function(opts)
        opts._shim = { updateItems = function() end }; hosts[#hosts + 1] = opts; return opts
    end,
    close = function(host) if host._closed then return end; host._closed = true; host.close_callback() end,
}
package.loaded["lib/bookshelf_profiles"] = { config = function() return books.orbitui_libraries end }
package.loaded["lib/bookshelf_settings_store"] = {
    read = function(k) return books[k] end, save = function(k, v) books[k] = v end,
    delete = function(k) books[k] = nil end, flush = function() end,
}
package.loaded["modules/moduleregistry"] = {
    loadOrder = function() return settings.simpleui_hs_module_order or { "currently", "recent" } end,
    get = function(id) return { id = id } end, isEnabled = function() return true end,
}
package.loaded["infra/sui_config"] = {
    loadTabConfig = function() return settings.simpleui_bar_tabs end,
    isNavpagerEnabled = function() return false end,
    saveTabConfig = function(tabs) settings.simpleui_bar_tabs = tabs end,
    effectiveMaxTabs = function() return 4 end, invalidateTabsCache = function() end,
    ACTION_BY_ID = { home = { label = "Library" }, homescreen = { label = "Home" }, history = { label = "History" },
        power = { label = "Power" }, sui_settings = { label = "Settings" } },
}
package.loaded["adapters/orbitui_libraries"] = {
    actionId = function(key) return "orbitui_library_" .. key end, changed = function() redraws = redraws + 1 end,
}
local function reset(existing, saved, existing_host, previous_settings)
    files, data, queue, windows, hosts, redraws = { ["/Books"] = "directory" }, saved or {}, {}, {}, {}, 0
    if existing then
        files[type(existing) == "string" and existing or "/settings/simpleui/sui_settings.lua"] = "file"
    end
    settings = previous_settings or { simpleui_bar_tabs = { "home", "homescreen", "power" }, simpleui_hs_book_close_target = "book_folder",
        secret = "kept", simpleui_layout = { pages = { { id = 3, modules = { "currently" } } } } }
    books = { orbitui_libraries = { version = 1, sections = {} }, bookshelf_private = "kept" }
    G_reader_settings = store({ home_dir = "/Books", start_with = "last", secret = "kept" })
    package.loaded["infra/sui_store"] = store(settings)
    package.loaded["infra/sui_store"].get = package.loaded["infra/sui_store"].readSetting
    package.loaded["infra/sui_store"].setNoFlush = function(_, k, v) settings[k] = v end
    package.loaded["adapters/orbitui_setup"] = nil
    local Setup = require("adapters/orbitui_setup")
    Setup.prepare(existing_host)
    require("adapters/orbitui_dashboard").install({ register = function() end })
    return Setup
end
local function drain()
    local pending = queue; queue = {}
    for _, fn in ipairs(pending) do fn() end
end
local function row(rows, text)
    for _, value in ipairs(rows) do if value.text == text or value.text_func and value.text_func() == text then return value end end
    error("Missing row: " .. text)
end

H.test("fresh startup is pending before default files exist, and auto-shows once only on FileManager", function()
    local Setup = reset()
    H.eq(data.setup.status, "pending")
    H.eq(settings.simpleui_hs_orbitui_dashboard_config.ongoing_style, "fan")
    H.eq(data.appearance.preset, "native")
    Setup.started({ ui = { document = {} } }); drain(); H.eq(#hosts, 0)
    local owner = { ui = {} }; Setup.started(owner); drain(); H.eq(#hosts, 1)
    assert(row(hosts[1].item_table, "Start screen: Reading dashboard · Cover fan"))
    Setup.started(owner); drain(); H.eq(#hosts, 1)
    H.eq(G_reader_settings.data.start_with, "last")
    H.eq(settings.simpleui_hs_orbitui_dashboard_layout, nil)
    Setup.stopped(owner); H.eq(hosts[1]._closed, true)
end)
H.test("upgrades keep preferences and the manual setup guide defaults to keep", function()
    local Setup = reset(true)
    local before = Copy(settings)
    H.eq(data.setup.status, "kept")
    H.eq(data.appearance.preset, "classic")
    Setup.started({ ui = {} }); drain(); H.eq(#hosts, 0)
    local host = Setup.show()
    assert(row(host.item_table, "Start screen: Keep existing"))
    row(host.item_table, "Cancel (keep settings)").callback()
    assert(Model.equal(settings, before)); H.eq(G_reader_settings.data.start_with, "last")
end)
H.test("first OrbitUI install over standalone components uses neutral appearance without prompting", function()
    local Setup = reset(true, nil, false)
    H.eq(data.setup.status, "kept"); H.eq(data.appearance.preset, "native")
    Setup.started({ ui = {} }); drain(); H.eq(#hosts, 0)
    reset(true, Copy(data), true); H.eq(data.appearance.preset, "native")
end)
H.test("a QuickPanel preferences file alone does not suppress first-run setup", function()
    for _, suffix in ipairs({ "", ".old" }) do
        reset("/settings/bookshelf_quickpanel_modules.lua" .. suffix, nil, false)
        H.eq(data.setup.status, "pending")
        reset("/settings/bookshelf.lua" .. suffix, nil, false)
        H.eq(data.setup.status, "kept")
    end
end)
H.test("native Bookshelf alone, including its backup, is an existing setup, not a fresh install", function()
    for _, suffix in ipairs({ "", ".old" }) do
        local Setup = reset("/settings/bookshelf/settings.lua" .. suffix, nil, false)
        H.eq(data.setup.status, "kept"); H.eq(data.appearance.preset, "native")
        Setup.started({ ui = {} }); drain(); H.eq(#hosts, 0)
        H.eq(G_reader_settings.data.start_with, "last")
    end
end)
H.test("shelf presets stay in the setup draft until confirmation and are saved with the completion marker", function()
    local Setup = reset(true)
    local host = Setup.show()
    local choices = row(host.item_table, "Shelf preset: Keep existing").sub_item_table_func()
    row(choices, "Minimal bookshelf").callback(); H.eq(data.appearance.preset, "classic")
    row(host.item_table, "Cancel (keep settings)").callback(); H.eq(data.appearance.preset, "classic")
    host = Setup.show()
    choices = row(host.item_table, "Shelf preset: Keep existing").sub_item_table_func()
    row(choices, "Minimal bookshelf").callback()
    row(host.item_table, "Review and apply").callback()
    H.eq(data.appearance.preset, "classic")
    local confirm = windows[#windows]; assert(confirm.text:find("Minimal bookshelf", 1, true))
    confirm.ok_callback(); UI:close(confirm); drain()
    H.eq(data.appearance.preset, "minimal"); H.eq(data.setup.status, "complete")
    reset(true, Copy(data), true); H.eq(data.appearance.preset, "minimal")
end)
H.test("cancelled folder drafts never become stored sections and late picker callbacks are ignored", function()
    local Setup = reset(true)
    local host = Setup.show()
    local sections = row(host.item_table, "Library sections and folders").sub_item_table_func()
    row(sections, "Add library section").callback()
    local input = windows[#windows]; input.input = "Favourites"; input.buttons[1][2].callback()
    local picker = windows[#windows]
    row(host.item_table, "Cancel (keep settings)").callback()
    assert(picker.closed)
    picker.onConfirm("/Books")
    H.eq(#books.orbitui_libraries.sections, 0)
end)
H.test("review does not write, confirmation saves scoped settings and leaves private data and old pages alone", function()
    local Setup = reset()
    local host = Setup.show()
    local sections = row(host.item_table, "Library sections and folders").sub_item_table_func()
    row(sections, "Add library section").callback()
    local input = windows[#windows]; input.input = "My books"; input.buttons[1][2].callback()
    windows[#windows].onConfirm("/Books")
    local bar = row(host.item_table, "Bottom bar").sub_item_table_func()
    row(bar, "4. Power").callback()
    row(bar, "My books").callback()
    row(host.item_table, "Review and apply").callback()
    H.eq(#books.orbitui_libraries.sections, 0); H.eq(data.setup.status, "pending")
    H.eq(settings.simpleui_hs_orbitui_dashboard_layout, nil)
    local confirm = windows[#windows]; assert(confirm.text:find("My books: /Books", 1, true))
    assert(confirm.text:find("Reading dashboard · Cover fan", 1, true))
    confirm.ok_callback(); UI:close(confirm); drain()
    H.eq(data.setup.status, "complete"); H.eq(redraws, 1)
    H.eq(books.orbitui_libraries.sections[1].label, "My books")
    H.eq(settings.simpleui_layout.pages[1].modules[1], "orbitui_dashboard")
    H.eq(settings.simpleui_layout.pages[2].id, 3)
    H.eq(settings.simpleui_hs_orbitui_dashboard_enabled, true)
    H.eq(require("adapters/orbitui_dashboard").layout(), "cover_row")
    H.eq(settings.simpleui_bar_tabs[3], "history")
    H.eq(settings.simpleui_bar_tabs[4], "orbitui_library_section_1")
    H.eq(settings.simpleui_hs_book_close_target, "book_folder")
    H.eq(settings.secret, "kept"); H.eq(G_reader_settings.data.secret, "kept"); H.eq(books.bookshelf_private, "kept")
    H.eq(G_reader_settings.data.start_with, "homescreen_simpleui")
end)
H.test("pending setup respects a saved layout and leaves the dashboard off for another start screen", function()
    local Setup = reset()
    settings.simpleui_hs_orbitui_dashboard_layout = "classic"
    local host = Setup.show()
    assert(row(host.item_table, "Start screen: Reading dashboard"))
    row(host.item_table, "Review and apply").callback()
    windows[#windows].ok_callback(); drain()
    H.eq(settings.simpleui_hs_orbitui_dashboard_layout, "classic")

    Setup = reset()
    host = Setup.show()
    local choices = row(host.item_table, "Start screen: Reading dashboard · Cover fan").sub_item_table_func()
    row(choices, "File browser").callback()
    row(host.item_table, "Review and apply").callback()
    windows[#windows].ok_callback(); drain()
    H.eq(G_reader_settings.data.start_with, "filemanager")
    H.eq(settings.simpleui_hs_orbitui_dashboard_layout, nil)
    H.eq(settings.simpleui_hs_orbitui_dashboard_enabled, nil)
end)
H.test("teardown cancels pending startup; skip survives restart; pending survives generated files", function()
    local Setup = reset(); local owner = { ui = {} }
    Setup.started(owner); Setup.stopped(owner); drain(); H.eq(#hosts, 0)
    local host = Setup.show(); row(host.item_table, "Skip automatic setup").callback()
    Setup = reset(true, Copy(data)); Setup.started({ ui = {} }); drain(); H.eq(#hosts, 0)
    assert(row(Setup.show().item_table, "Start screen: Keep existing"))
    Setup = reset(true, { setup = { version = 1, status = "pending" } })
    Setup.started({ ui = {} }); drain(); H.eq(#hosts, 1)
end)
local function upgraded(config, enabled)
    local Setup = reset(true, { setup = { version = 1, status = "complete" } }, true)
    settings.simpleui_hs_orbitui_dashboard_enabled = enabled
    settings.simpleui_hs_orbitui_dashboard_config = config
    return Setup
end
local function openHome(Setup)
    local owner = { ui = {} }
    Setup.started(owner); drain()
    return owner
end

H.test("fresh Home defaults to the fan even after skipping setup and remembers a later straight-row choice", function()
    local Setup = reset(nil, nil, false)
    local dashboard = require("adapters/orbitui_dashboard")
    H.eq(dashboard.readConfig().ongoing_style, "fan")
    H.eq(dashboard.readConfig("custom_").ongoing_style, nil)
    row(Setup.show().item_table, "Skip automatic setup").callback()
    Setup = reset(true, Copy(data), true, Copy(settings))
    openHome(Setup); H.eq(#windows, 0); H.eq(#hosts, 0)
    H.eq(dashboard.isEnabled(), false); H.eq(dashboard.readConfig().ongoing_style, "fan")
    dashboard.editConfig(nil, function(config) config.ongoing_style = nil end, function() end)
    reset(true, Copy(data), true, Copy(settings))
    H.eq(dashboard.readConfig().ongoing_style, nil)
end)
H.test("accepting the Swedish upgrade invitation adds the dashboard and fan once, preserving other settings", function()
    local Setup = upgraded({ version = 1, ongoing_style = "focus", cover_row_count = 5, future_field = 37 }, false)
    local original = Copy(settings)
    G_reader_settings.data.language = "sv"
    Setup.started({ ui = { document = {} } }); drain(); H.eq(#windows, 0)
    local owner = openHome(Setup); Setup.started(owner); drain(); H.eq(#windows, 1)
    local dialog = windows[1]
    H.eq(dialog.ok_text, "Aktivera Läsöversikt"); H.eq(dialog.cancel_text, "Nej tack")
    assert(Model.equal(settings, original))
    dialog.ok_callback(); UI:close(dialog)
    H.eq(settings.simpleui_hs_orbitui_dashboard_config.ongoing_style, "fan")
    H.eq(settings.simpleui_hs_orbitui_dashboard_config.cover_row_count, 5)
    H.eq(settings.simpleui_hs_orbitui_dashboard_config.future_field, 37)
    H.eq(settings.simpleui_hs_orbitui_dashboard_enabled, true)
    H.eq(settings.simpleui_hs_orbitui_dashboard_layout, "cover_row")
    H.eq(settings.simpleui_layout.pages[1].modules[1], "orbitui_dashboard")
    H.eq(settings.simpleui_hs_module_order[1], "orbitui_dashboard")
    assert(Model.equal(settings.simpleui_layout.pages[2], original.simpleui_layout.pages[1]))
    assert(Model.equal(settings.simpleui_bar_tabs, original.simpleui_bar_tabs))
    H.eq(G_reader_settings.data.start_with, "last"); H.eq(data.setup.status, "complete")
    dialog.ok_callback(); H.eq(#settings.simpleui_layout.pages, 2)
    settings.simpleui_hs_orbitui_dashboard_enabled = false
    Setup = reset(true, Copy(data), true, Copy(settings))
    openHome(Setup); H.eq(#windows, 0)
end)
H.test("declining is durable and makes no changes to Home", function()
    local Setup = upgraded({ version = 1, ongoing_style = "focus" }, false)
    local before = Copy(settings)
    openHome(Setup); windows[1].cancel_callback(); UI:close(windows[1])
    assert(Model.equal(before, settings))
    Setup = reset(true, Copy(data), true, Copy(settings))
    openHome(Setup); H.eq(#windows, 0); assert(Model.equal(before, settings))
end)
H.test("the invitation uses a local image in the UI language and leaves room for both choices", function()
    local confirm = package.loaded["ui/widget/confirmbox"]
    local original = confirm.new
    local screen_h, text_h
    package.loaded.device = { screen = { getHeight = function() return screen_h end,
        scaleBySize = function(_, px) return px end } }
    package.loaded["ui/size"] = { padding = { large = 10 } }
    package.loaded["ui/widget/imagewidget"] = { new = function(_, o) return o end }
    confirm.new = function(self, opts)
        local dialog = original(self, opts)
        dialog.movable = { getSize = function() return { h = text_h } end }
        dialog.getAddedWidgetAvailableWidth = function() return 400 end
        dialog.addWidget = function(self, w) self.preview = w end
        return dialog
    end
    local function preview(language, asset, height, base, missing)
        local Setup = upgraded({ version = 1 }, false)
        screen_h, text_h = height, base
        G_reader_settings.data.language = language
        local path = "./assets/setup/dashboard-" .. asset .. ".png"
        if not missing then files[path] = "file" end
        openHome(Setup)
        local dialog = windows[1]
        assert(dialog.ok_callback and dialog.cancel_callback)
        if dialog.preview then
            H.eq(dialog.preview.file, path); H.eq(dialog.preview.scale_factor, 0)
            H.eq(dialog.preview.width, 400)
            assert(dialog.preview.height + text_h + 10 < screen_h)
        end
        return dialog.preview
    end
    assert(preview("sv_SE", "sv", 800, 260))
    assert(preview("de", "en", 480, 300))
    H.eq(preview("sv", "sv", 480, 425), nil)
    H.eq(preview("en", "en", 800, 260, true), nil)
    confirm.new = original
end)
H.test("enabled dashboards and future dashboard schemas keep their presentation and skip the offer", function()
    for _, cfg in ipairs({ { version = 1 }, { version = 1, ongoing_style = "focus" },
            { version = 1, ongoing_style = "fan" }, { version = 99 } }) do
        local Setup = upgraded(cfg, cfg.version == 1)
        local before = Copy(settings)
        openHome(Setup); H.eq(#windows, 0); assert(Model.equal(settings, before))
        settings.simpleui_hs_orbitui_dashboard_enabled = false
        Setup = reset(true, Copy(data), true, Copy(settings))
        openHome(Setup); H.eq(#windows, 0)
    end
end)
H.test("the offer ignores stale callbacks and a dashboard enabled while it was open", function()
    local Setup = upgraded({ version = 1, ongoing_style = "focus" }, false)
    local owner = openHome(Setup)
    Setup.stopped(owner); assert(windows[1].closed); windows[1].ok_callback()
    H.eq(settings.simpleui_hs_orbitui_dashboard_enabled, false)
    Setup = reset(true, Copy(data), true, Copy(settings))
    openHome(Setup); H.eq(#windows, 1)
    settings.simpleui_hs_orbitui_dashboard_enabled = true
    windows[1].ok_callback()
    H.eq(settings.simpleui_hs_orbitui_dashboard_config.ongoing_style, "focus")
end)
H.test("future setup schemas remain untouched and cannot be bypassed by retrying", function()
    local ok = pcall(reset, true, { setup = { version = 99, status = "pending" } })
    H.eq(ok, false); H.eq(data.setup.version, 99)
    H.eq(pcall(require("adapters/orbitui_setup").prepare), false)
end)
H.test("a late Apply after host teardown cannot commit a reviewed draft", function()
    local Setup = reset(); local owner = { ui = {} }
    Setup.started(owner); drain()
    row(hosts[1].item_table, "Review and apply").callback()
    local confirm = windows[#windows]
    confirm.ok_callback(); Setup.stopped(owner); drain()
    H.eq(data.setup.status, "pending"); H.eq(G_reader_settings.data.start_with, "last")
end)
H.test("opening a reader before the queued FileManager prompt defers setup", function()
    local Setup = reset()
    Setup.started({ ui = {} })
    local reader = { ui = { document = {} } }; Setup.started(reader)
    drain(); H.eq(#hosts, 0)
    Setup.stopped(reader); Setup.started({ ui = {} }); drain(); H.eq(#hosts, 1)
end)
H.test("automatic dialog failure does not crash startup or block a later manual attempt", function()
    local Setup = reset()
    local Menu = package.loaded["lib/bookshelf_menu_host"]
    local original = Menu.show
    Menu.show = function() error("dialog failed") end
    Setup.started({ ui = {} }); drain()
    Menu.show = original
    H.eq(data.setup.status, "pending")
    assert(windows[#windows].text:find("could not open", 1, true))
    assert(Setup.show())
end)
H.test("Swedish setup labels translate and other locales use English without changing IDs", function()
    local Setup = reset(true)
    G_reader_settings.data.language = "sv_SE"
    local host = Setup.show(); H.eq(host.title, "Ställ in OrbitUI")
    row(host.item_table, "Avbryt (behåll inställningarna)").callback()
    G_reader_settings.data.language = "de_DE"
    host = Setup.show(); H.eq(host.title, "OrbitUI setup")
    H.eq(data.setup.status, "kept")
end)
local Nav = require("adapters/orbitui_navbar")
local bookorbit_key = "bookorbit_dock_invitation_v1"
local function installed()
    bookorbit = { onBookOrbitOpenDashboard = function() end }
    package.loaded["features/sui_quickactions"] = {
        isRegistered = function(id) return id == Nav.bookorbit_action end,
        getCustomQAConfig = function() return { dispatcher_action = "bookorbit_open_dashboard" } end,
        getMenuLabel = function(id) return id end,
    }
end

H.test("later BookOrbit installation offers a Swedish shortcut once and remembers a refusal", function()
    local Setup = upgraded(nil, true)
    openHome(Setup); H.eq(#windows, 0); H.eq(data[bookorbit_key], nil)
    installed()
    Setup = reset(true, Copy(data), true, Copy(settings))
    G_reader_settings.data.language = "sv_SE"
    Setup.started({ ui = { document = {} } }); drain(); H.eq(#windows, 0)
    local owner = openHome(Setup); Setup.started(owner); drain(); H.eq(#windows, 1)
    H.eq(windows[1].ok_text, "Lägg till i dockan"); H.eq(windows[1].cancel_text, "Nej tack")
    local before = Copy(settings)
    windows[1].cancel_callback(); UI:close(windows[1]); drain()
    H.eq(data[bookorbit_key], true); assert(Model.equal(settings, before))
    Setup = reset(true, Copy(data), true, Copy(settings))
    openHome(Setup); H.eq(#windows, 0)
    assert(Nav.addShortcut(Nav.bookorbit_action))
    H.eq(settings.simpleui_bar_tabs[4], Nav.bookorbit_action)
end)
H.test("BookOrbit follows onboarding, ignores abandoned offers, and adds a shortcut only on acceptance", function()
    installed()
    local Setup = reset()
    local owner = openHome(Setup); H.eq(#hosts, 1); H.eq(#windows, 0)
    row(hosts[1].item_table, "Skip automatic setup").callback(); drain()
    H.eq(windows[1].ok_text, "Add to dock")
    Setup.stopped(owner); windows[1].ok_callback(); drain(); H.eq(data[bookorbit_key], nil)
    Setup = reset(true, Copy(data), true, Copy(settings))
    openHome(Setup); local before = Copy(settings.simpleui_bar_tabs)
    windows[1].ok_callback(); UI:close(windows[1]); drain()
    before[#before + 1] = Nav.bookorbit_action
    assert(Model.equal(settings.simpleui_bar_tabs, before)); H.eq(data[bookorbit_key], true)
    H.eq(settings.simpleui_orbitui_show_bookorbit_dock, nil)
    Setup = reset(true, Copy(data), true, Copy(settings)); openHome(Setup); H.eq(#windows, 0)
end)
H.test("disabled integrations and docks defer the offer and equivalent shortcuts suppress it", function()
    installed()
    for _, key in ipairs({ "simpleui_orbitui_bookorbit_enabled", "simpleui_bar_enabled" }) do
        local Setup = upgraded(nil, true)
        settings[key] = false
        openHome(Setup); H.eq(#windows, 0); H.eq(data[bookorbit_key], nil)
        settings[key] = true
        openHome(Setup); H.eq(#windows, 1)
    end
    for _, id in ipairs({ "custom_qa_4", Nav.bookorbit_action }) do
        local Setup = upgraded(nil, true)
        settings.simpleui_bar_tabs[3] = id
        openHome(Setup); H.eq(#windows, 0); H.eq(data[bookorbit_key], true)
    end
end)
H.test("accepting with a full dock waits for an explicit replacement", function()
    local Setup = upgraded(nil, true); installed()
    settings.simpleui_bar_tabs[4] = "history"
    local before, sheet = Copy(settings.simpleui_bar_tabs)
    package.loaded["lib/bookshelf_library_modal"] = { showSheet = function(opts) sheet = opts; return opts end }
    openHome(Setup); windows[1].ok_callback(); UI:close(windows[1]); drain()
    H.eq(#sheet.rows, 4); assert(Model.equal(settings.simpleui_bar_tabs, before))
    sheet.rows[2].action()
    before[2] = Nav.bookorbit_action; assert(Model.equal(settings.simpleui_bar_tabs, before))
    bookorbit = nil
end)
H.test("optional integration inspection works with no plugins and never loads clients or exposes credentials", function()
    reset(true)
    package.loaded.pluginloader = nil; package.loaded.bookshelf_folder_badge_providers = nil
    local Integrations = require("adapters/orbitui_integrations")
    for _, entry in ipairs(Integrations.entries()) do H.eq(entry.available, false) end
    package.loaded.pluginloader = { loaded_plugins = { bookorbit = { newClient = function() error("network forbidden") end } } }
    package.loaded.bookshelf_folder_badge_providers = { myanimelist = function() error("provider must not run") end }
    G_reader_settings.data.simpleui_hc_api_key = "SECRET-TOKEN"
    for _, entry in ipairs(Integrations.entries()) do H.eq(entry.available, true); assert(not entry.text:find("SECRET")) end
    for _, item in ipairs(Integrations.items()) do item.callback(); assert(not windows[#windows].text:find("SECRET")) end
end)
H.finish()
