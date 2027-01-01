-- Explicit integration points. Module wrappers run after the original module
-- has loaded; package.preload userpatches still have priority in the resolver.
local M = {}
M.modules = {
    ["infra/sui_window_hooks"] = true,
    ["infra/sui_core"] = true,
    ["infra/sui_config"] = true,
    ["lib/bookshelf_image_chooser"] = true,
    ["lib/bookshelf_profiles"] = true,
    ["lib/bookshelf_sources"] = true,
    ["features/sui_quickactions"] = true,
    ["sui_bookshelf_bridge"] = true,
    ["features/library/sui_book_hold_dialog"] = true,
    ["features/library/sui_library_search"] = true,
    ["lib/bookshelf_widget"] = true,
    ["lib/bookshelf_spine_widget"] = true,
    ["lib/bookshelf_spine_shelf"] = true,
    ["lib/bookshelf_series_boxes"] = true,
    ["lib/bookshelf_series_box_widget"] = true,
    ["lib/bookshelf_settings"] = true,
    ["lib/bookshelf_chip_editor"] = true,
    ["lib/bookshelf_collection_manager"] = true,
    ["lib/bookshelf_module_layout"] = true,
    ["lib/bookshelf_file_store"] = true,
    ["lib/bookshelf_hero_modules"] = true,
    ["lib/bookshelf_book_repository"] = true,
    ["lib/bookshelf_action_exec"] = true,
    ["lib/bookshelf_start_menu_model"] = true,
    ["lib/bookshelf_sort_engine"] = true,
    ["lib/bookshelf_theme_pack"] = true,
    ["lib/bookshelf_theme_menu"] = true,
    ["modules/moduleregistry"] = true,
    ["infra/sui_layout"] = true,
    ["integrations/sui_bookorbit_want"] = true,
    ["lib/bookshelf_bookorbit_want_source"] = true,
    ["modules/module_bookorbit_want"] = true,
    ["infra/sui_i18n"] = true,
    ["features/sui_module_chrome"] = true,
    ["screens/sui_menu"] = true,
    ["screens/sui_bottombar"] = true,
    ["screens/sui_topbar"] = true,
    ["lib/bookshelf_hero_card"] = true,
    ["screens/sui_settings_window"] = true,
    ["lib/bookshelf_i18n"] = true,
    ["infra/sui_patches"] = true,
    ["infra/sui_cover_cache"] = true,
    ["lib/bookshelf_scaled_cover_cache"] = true,
    ["lib/bookshelf_page_wipe"] = true,
    ["engines/sui_screen_engine"] = true,
    ["features/sui_wallpaper"] = true,
    ["lib/bookshelf_wallpaper"] = true,
    ["lib/bookshelf_color"] = true,
    ["lib/bookshelf_tokens"] = true,
    ["lib/bookshelf_published"] = true,
    ["lib/bookshelf_page_cache"] = true,
}

-- Bookshelf QuickPanel 0.1.0 manages its own one-page list, widths,
-- hold menu and settings. The native grid treats other surfaces as the
-- shelf hero, queues a save to hero_module_items and arms its crash marker.
-- Reuse the original row packer and cells without touching either owner.
local function quickPanelGrid(hero, bw, width, height, pad, items)
    bw._hero_cells = {}
    if #items == 0 then return hero._emptyState(bw, width, height) end
    hero._applyPalette(bw)
    local gap = math.max(1, math.floor(pad / 2))
    local packed = hero._legacyPack(items, width, height, gap)
    local group = require("lib/bookshelf_grid_container"):new{
        dimen = require("ui/geometry"):new{ w = width, h = height }, pos = {},
    }
    -- The store keeps the entry tables alive. Do not retain the menu or
    -- its widget tree through a registered entry's async refresh callback.
    local menu = bw._quickpanel_touch_menu
    local live = setmetatable({ bw = bw, tab = menu and menu.item_table, group = group }, { __mode = "v" })
    local function refresh(id)
        local panel = live.bw
        local tm = panel and panel._quickpanel_touch_menu
        local rec = panel and panel._hero_cells[id]
        if tm and tm._bookshelf_qp_shim == panel and tm.item_table == live.tab
                and rec and rec.group == live.group then
            hero._reloadCellById(panel, id)
        end
    end
    for r, row in ipairs(packed.rows) do
        local x = 0
        for _, cell in ipairs(row) do
            local entry, i = cell.entry, #group + 1
            -- The panel patches _ctx and _hold itself. Tag the render
            -- context per entry without changing the last shelf's surface.
            local id = entry.id
            hero.adopt(entry, { surface = "quickpanel", refresh = function() refresh(id) end })
            group[i] = hero._makeCell(bw, entry, cell.w, packed.cell_h, 100)
            group.pos[i] = { x = x, y = (r - 1) * (packed.cell_h + gap) }
            bw._hero_cells[entry.id] = {
                group = group, idx = i, entry = entry, w = cell.w, h = packed.cell_h, scale = 100,
            }
            x = x + cell.w + gap
        end
    end
    return group
end

function M.wrap(name, module)
    if name == "infra/sui_window_hooks" then
        require("adapters/orbitui_bookorbit_files").install(module)
        -- BookOrbit's Close action opens a fullscreen menu sheet first.
        -- Keep the underlying screen through the sheet and its subpages.
        module.register{
            id = "orbitui_bookorbit_menu", point = module.POINT.SHOW,
            order = module.ORDER.show.NATIVE_SHEETS,
            enter = function(ctx)
                local page = package.loaded["bookorbit_menu_page"]
                if page and getmetatable(ctx.widget) == page then
                    ctx.widget._sui_keep_homescreen = true
                end
            end,
        }
        return module
    end
    if name == "infra/sui_i18n" then
        -- Only the embedded component's two source names; KOReader's global
        -- gettext, collection identifiers and upstream catalogs are untouched.
        local translate = module.translate
        module.translate = function(text)
            local _ = require("core/orbitui_i18n")
            if text == "BookOrbit Want to Read" then return _("Want to read [BookOrbit]") end
            if text == "To Be Read" then return _("Want to read [Local]") end
            if text == "Tab: SimpleUI Quick Settings" then return _("Tab: Quick controls") end
            local native = translate(text)
            return (native:gsub("BookOrbit Want to Read", "Want to read [BookOrbit]")
                :gsub("BookOrbit Vill läsa", "Vill läsa [BookOrbit]"))
        end
    elseif name == "lib/bookshelf_published" then
        -- No new Android fork or unowned background scan during paint.
        -- Cached/curated years and explicit local date edits are retained.
        module.orbitui_defer_file_reads = true
    elseif name == "lib/bookshelf_page_cache" then
        -- Whole-page pixels/row trees are bounded by count upstream, not by
        -- colour-buffer bytes, and include the host dock's painted band.
        -- Defer this new cache/build-ahead owner until those two contracts
        -- are verified; native thumbnail/list reuse remains available.
        module.enabled = false
    elseif name == "lib/bookshelf_tokens" then
        require("adapters/orbitui_shelf_sort").tokens(module)
    elseif name == "features/sui_wallpaper" or name == "lib/bookshelf_wallpaper" then
        require("adapters/orbitui_appearance").wallpaper(module, name == "lib/bookshelf_wallpaper")
    elseif name == "lib/bookshelf_color" then
        require("adapters/orbitui_appearance").colourPainter(module)
    elseif name == "infra/sui_core" then
        require("adapters/orbitui_navbar").core(module)
    elseif name == "infra/sui_cover_cache" then
        require("core/orbitui_host").performanceCache(module, "home")
    elseif name == "lib/bookshelf_scaled_cover_cache" then
        require("core/orbitui_host").performanceCache(module, "shelf")
        require("core/orbitui_host").thumbnailSourceCache(module)
    elseif name == "engines/sui_screen_engine" then
        require("core/orbitui_host").timeMethod(module, "_open", "home")
        require("core/orbitui_host").timeMethod(module, "openBook", "open")
    elseif name == "lib/bookshelf_page_wipe" then
        local resolve = module.resolveSteps
        module.resolveSteps = function(...)
            if require("core/orbitui_host").performanceMode() == "responsive" then return nil end
            return resolve(...)
        end
    elseif name == "infra/sui_config" then
        require("adapters/orbitui_navbar").config(module)
    elseif name == "lib/bookshelf_profiles" then
        require("adapters/orbitui_libraries").profiles(module)
    elseif name == "lib/bookshelf_sources" then
        require("core/orbitui_shelf_query").tagSources(module)
    elseif name == "features/sui_quickactions" then
        require("adapters/orbitui_libraries").actions(module)
        require("adapters/orbitui_navbar").actions(module)
    elseif name == "lib/bookshelf_action_exec" then
        local dispatch = module.dispatch
        module.dispatch = function(entry, widget)
            if type(entry) == "table" and entry.internal == "settings" then
                return require("adapters/orbitui_settings").open("bookshelf",
                    { profile = widget and widget.profile_key })
            end
            if type(entry) == "table" and entry.temporary and entry.internal == "orbitui_show_dock" then
                return require("adapters/orbitui_navbar").showTemporaryDock(widget)
            end
            return dispatch(entry, widget)
        end
    elseif name == "lib/bookshelf_start_menu_model" then
        local labels = {
            sm_settings = { "Bookshelf menu", "Library settings" },
            sm_close = { "Exit bookshelf", "Exit library" },
            sm_cal = { "Reading calendar", "Reading calendar" },
            sm_wifi = { "Toggle Wi-Fi", "Wi-Fi connection" },
            sm_night = { "Toggle night mode", "Night mode" },
        }
        module.displayLabel = function(entry)
            local label = labels[entry.id]
            if label and entry.label == label[1] then return require("core/orbitui_i18n")(label[2]) end
            return entry.label
        end
    elseif name == "sui_bookshelf_bridge" then
        require("adapters/orbitui_libraries").bridge(module)
    elseif name == "infra/sui_patches" then
        module.prepareBookOrbitDock = require("adapters/orbitui_navbar").prepareBookOrbitDock
        -- New rule collections rescan on explicit opening, not during startup.
        module.orbitui_defer_rule_startup = true
        -- Both embedded plugins used to replace this callback independently,
        -- before KOReader recreated it on the first menu build.
        module.wireReaderMenuFMTab = function(_plugin, reader)
            require("adapters/orbitui_libraries").wireReaderMenu(reader)
        end
        module.isNavigationDestination = function(widget)
            return widget and (widget.name == "bookshelf" or widget.name == "homescreen"
                or widget.name == "ReaderUI")
        end
    elseif name == "features/library/sui_book_hold_dialog" then
        -- Keep the existing cover action until SimpleUI's editor can replace
        -- a custom cover safely and coordinate with the Bookshelf cache.
        module.orbitui_keep_native_cover = true
        local show = module.show
        module.show = function(file, opts)
            if opts and opts.file_chooser then return show(file, opts) end
            return require("adapters/orbitui_book_panel").show(file, opts)
        end
    elseif name == "features/library/sui_library_search" then
        module.show = function(opts) return require("core/orbitui_search").show(opts) end
    elseif name == "lib/bookshelf_collection_manager" then
        module.orbitui_edit_contents = function(name, on_saved)
            return require("adapters/orbitui_book_panel").collection(name, { on_saved = on_saved })
        end
    elseif name == "lib/bookshelf_widget" then
        -- Native delete purges sidecars before a fallible folder purge. Do not
        -- expose that new destructive flow until it can preserve failed deletes.
        module.orbitui_allow_folder_delete = false
        local launch = module._launchReader
        if launch then
            module._launchReader = function(self, file, ...)
                self._orbitui_reader_file = file
                local search = package.loaded["core/orbitui_search"]
                if search then search.selectSeriesVolume(self, file) end
                return launch(self, file, ...)
            end
        end
        require("adapters/orbitui_appearance").widget(module)
        require("adapters/orbitui_book_panel").widget(module)
        require("adapters/orbitui_shelf_themes").widget(module)
        require("adapters/orbitui_cover_labels").widget(module)
        require("adapters/orbitui_shelf_sort").widget(module)
        require("adapters/orbitui_shelf_sort").browsing(module)
        require("core/orbitui_shelf_query").tagWidget(module)
        require("adapters/orbitui_series_boxes").widget(module)
        require("adapters/orbitui_book_bindings").widget(module)
        require("adapters/orbitui_series_titles").widget(module)
        require("adapters/orbitui_navbar").widget(module)
        require("adapters/orbitui_android_covers").widget(module)
        require("adapters/orbitui_shelf_sort").alphabet(module)
        local Host = require("core/orbitui_host")
        module.orbituiShelfPainted = Host.shelfPainted
        module.orbituiRestorePage = require("core/orbitui_folder_order").restorePage
        module.orbituiShelfSwitch = Host.shelfSwitch
        for key, label in pairs({ _rebuild = "shelf", _paginateNext = "next", _paginatePrev = "previous",
                _launchReader = "open" }) do Host.timeMethod(module, key, label) end
        for _, key in ipairs({ "_schedulePreload", "_queueWarmForVisible", "_pageAheadArm" }) do
            local original = module[key]
            if original then module[key] = function(self, ...)
                if Host.allowSpeculation() then return original(self, ...) end
            end end
        end
        module.orbitui_shelf_menu = function(self, chip)
            return require("adapters/orbitui_home_shelves").shelfMenu(self, chip)
        end
        module.orbitui_hero_menu = function(self, book)
            return require("adapters/orbitui_settings").heroMenu(self, book)
        end
        module.orbitui_search = function(self, text)
            return require("core/orbitui_search").show{
                ref = require("core/orbitui_shelf_query").capture(self, nil, true), query = text,
                open_book = function(file, book) self:_openBook(book or { filepath = file }) end,
            }
        end
        local commit = module._commitBookStatus
        module._commitBookStatus = function(self, book, status)
            commit(self, book, status)
            require("core/orbitui_context").refresh(book and book.filepath)
        end
    elseif name == "lib/bookshelf_image_chooser" then
        local new = module.new
        module.new = function(opts)
            return new(require("lib/bookshelf_image_picker").options(opts or {}))
        end
    elseif name == "lib/bookshelf_i18n" then
        local translate = module.gettext
        module.gettext = function(text)
            if text == "Bookshelf" then return require("core/orbitui_i18n")("Library") end
            local native = translate(text)
            if native ~= text then return native end
            return require("core/orbitui_i18n")(text)
        end
    elseif name == "screens/sui_settings_window" then
        module.orbitui_settings_titles = function(titles, state)
            require("adapters/orbitui_settings").homeTitles(titles, state)
        end
    elseif name == "lib/bookshelf_spine_widget" then
        require("adapters/orbitui_cover_labels").cover(module)
        require("core/orbitui_host").coverThumbnails(module)
    elseif name == "lib/bookshelf_spine_shelf" then
        require("adapters/orbitui_book_bindings").renderer(module)
    elseif name == "lib/bookshelf_series_boxes" then
        module.SLIPCASE_MIN_SHARE = 0.85
        module.SLIPCASE_COMPACT_HEADS = true
        require("adapters/orbitui_series_boxes").geometry(module)
        require("adapters/orbitui_series_titles").geometry(module)
    elseif name == "lib/bookshelf_series_box_widget" then
        module.preserve_cover_aspect = true
        require("adapters/orbitui_series_rating").widget(module)
        require("adapters/orbitui_series_titles").boxWidget(module)
    elseif name == "lib/bookshelf_settings" then
        require("adapters/orbitui_cover_labels").settings(module)
        require("adapters/orbitui_appearance").wallpaperSettings(module)
    elseif name == "lib/bookshelf_chip_editor" then
        require("adapters/orbitui_appearance").editor(module)
        module.orbitui_editor_sections = function()
            local _ = require("core/orbitui_i18n")
            return { _("Source"), _("Filter"), _("Sort"), _("Appearance"), actions = _("Shelf actions") }
        end
        module.cover_text_external = true
        -- The host owns profile-qualified bindings, including Kanzenban.
        module.book_binding_external = true
    elseif name == "lib/bookshelf_file_store" then
        return require("adapters/orbitui_bookshelf_storage").wrapFileStore(module)
    elseif name == "lib/bookshelf_hero_modules" then
        local build = module.build
        function module.build(bw, width, height, pad, opts)
            if bw and bw._quickpanel_surface and opts and opts.surface == "quickpanel" then
                return quickPanelGrid(module, bw, width, height, pad, opts.items or {})
            end
            return build(bw, width, height, pad, opts)
        end
    elseif name == "lib/bookshelf_module_layout" then
        module.preserve_legacy = true
    elseif name == "lib/bookshelf_book_repository" then
        module.orbitui_defer_lightmeta_write = true
        module.customMetadataInDir = function(dir, fs)
            return require("core/orbitui_custom_metadata").find(dir, fs)
        end
        module.orbitui_cb7_reader = function()
            local registry = require("document/documentregistry")
            return registry.filetype_provider and registry.filetype_provider.cb7
        end
        module.orbitui_comic_metadata = function(path, info)
            if not path:lower():match("%.cb[zr7t]$") then return info end
            return require("features/library/sui_metadata_providers").mergeComicInfo(path, info)
        end
        require("adapters/orbitui_shelf_sort").repository(module)
        require("core/orbitui_shelf_query").tagRepository(module)
    elseif name == "lib/bookshelf_sort_engine" then
        require("adapters/orbitui_shelf_sort").engine(module)
    elseif name == "lib/bookshelf_theme_pack" then
        require("adapters/orbitui_shelf_themes").theme(module)
    elseif name == "lib/bookshelf_theme_menu" then
        require("adapters/orbitui_shelf_themes").menu(module)
    elseif name == "modules/moduleregistry" then
        require("adapters/orbitui_home_shelves").install(module)
        require("adapters/orbitui_dashboard").install(module)
        require("adapters/orbitui_silverfish").install(module)
        require("adapters/orbitui_bookorbit_achievements").install(module)
        require("adapters/orbitui_module_store").registry(module)
    elseif name == "infra/sui_layout" then
        require("adapters/orbitui_module_store").layout(module)
    elseif name == "integrations/sui_bookorbit_want" then
        require("adapters/orbitui_dashboard").wrapWantProvider(module)
        require("adapters/orbitui_integrations").wantProvider(module)
    elseif name == "lib/bookshelf_bookorbit_want_source" then
        require("adapters/orbitui_integrations").wantSnapshot(module)
    elseif name == "modules/module_bookorbit_want" then
        require("adapters/orbitui_integrations").wantModule(module)
    elseif name == "features/sui_module_chrome" then
        require("adapters/orbitui_dashboard").wrapChrome(module)
    elseif name == "screens/sui_bottombar" then
        require("adapters/orbitui_navbar").bottombar(module)
    elseif name == "screens/sui_topbar" then
        require("adapters/orbitui_navbar").topbar(module)
    elseif name == "lib/bookshelf_hero_card" then
        require("adapters/orbitui_navbar").hero(module)
    elseif name == "screens/sui_menu" then
        return function(plugin)
            plugin.orbitui_wallpaper_text = require("adapters/orbitui_appearance").wallpaperTextMenu
            plugin.orbitui_wallpaper_softening = require("adapters/orbitui_appearance").wallpaperSofteningItem
            plugin.orbitui_dock_menu_item = require("adapters/orbitui_navbar").menuItem
            module(plugin)
        end
    end
    return module
end

function M.classes(bookshelf, simpleui)
    bookshelf._orbitui_native_menu_ids = {}
    for _, id in ipairs(bookshelf.MENU_ORDER or {}) do
        bookshelf._orbitui_native_menu_ids[id] = true
    end
    require("adapters/orbitui_libraries").classes(bookshelf)
    function bookshelf:_wireFastFileBrowserTab()
        require("adapters/orbitui_libraries").wireReaderMenu(self.ui)
    end
    require("adapters/orbitui_android_covers").bookshelf(bookshelf)
    local Host = require("core/orbitui_host")
    Host.timeMethod(bookshelf, "onCloseDocument", "close")
    Host.timeMethod(bookshelf, "onOpenBookshelfProfile", "library")
    Host.timeMethod(bookshelf, "_showAfterReaderReturn", "return_shelf")
    function bookshelf:_extendMenuOrder() end
    function bookshelf:addToMainMenu() end
    -- Split settings windows can open before the legacy menu installer runs.
    simpleui.orbitui_dock_menu_item = function(ctx)
        return require("adapters/orbitui_navbar").menuItem(ctx)
    end
    simpleui.orbitui_wallpaper_text = function(refresh)
        return require("adapters/orbitui_appearance").wallpaperTextMenu(refresh)
    end
    simpleui.orbitui_wallpaper_softening = function(refresh)
        return require("adapters/orbitui_appearance").wallpaperSofteningItem(refresh)
    end
    function simpleui:addToMainMenu() end
    function simpleui:onSimpleUISettingsWindow()
        require("adapters/orbitui_settings").show()
        return true
    end
end

return M
