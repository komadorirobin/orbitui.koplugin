-- New October 30 modules have no separate installed path: API-1 updaters are
-- already at 2,000 files. Keep exact source in this existing registry, compiled
-- lazily by the canonical loader. This explicit list also controls export-ignore.
local embedded_names = {
    "features/launcher/sui_launcher_menu",
    "features/launcher/sui_launcher_plugins",
    "features/launcher/sui_launcher_store",
    "features/library/sui_caption_strip_patches",
    "features/library/sui_cover_item_classes",
    "features/library/sui_folder_cover_dialog",
    "features/library/sui_folder_cover_plan",
    "features/library/sui_foldercovers_settings",
    "features/library/sui_home_folder",
    "features/library/sui_item_cache_patches",
    "features/library/sui_list_patches",
    "features/library/sui_mosaic_badges",
    "features/library/sui_mosaic_patches",
    "features/library/sui_placeholder_patches",
    "features/quickactions/sui_qa_editor",
    "features/quickactions/sui_qa_icon_picker",
    "features/quickactions/sui_qa_settings",
    "features/quickactions/sui_qa_windows",
    "features/sui_preset_menu",
    "infra/sui_book_status",
    "infra/sui_overlap_group",
    "screens/settings/sui_about_menu",
    "screens/settings/sui_bar_surface_menu",
    "screens/settings/sui_bars_menu",
    "screens/settings/sui_behaviour_menu",
    "screens/settings/sui_icons_menu",
    "screens/settings/sui_library_menu",
    "screens/settings/sui_navbar_menu",
    "screens/settings/sui_pagination_menu",
    "screens/settings/sui_settings_refresh",
    "screens/settings/sui_statusbar_menu",
    "screens/settings/sui_style_menu",
    "screens/settings/sui_titlebar_menu",
    "screens/settings/sui_wallpaper_menu",
    "screens/sui_launcher_window",
    "core/orbitui_series_index", "adapters/orbitui_series_check",
    "adapters/orbitui_series_activity",
    "modules/reading_stats/sui_projection",
    "features/library/sui_library_counts",
    "infra/stats/sui_stats_goal_pace",
    "infra/stats/sui_stats_year_ago",
    "features/library/sui_group_actions",
    "features/library/sui_recent_hidden",
    "features/library/sui_recent_folders",
    "engines/sui_focus",
    "engines/sui_focus_geom",
    "screens/sui_navbar_focus",
    "screens/sui_topbar_registry",
    "infra/patches/sui_navbar_focus_patches",
    "infra/patches/sui_menu_title_patches",
    "infra/patches/sui_menu_item_focus_patches",
    "engines/sui_cover_stack",
    "features/library/sui_search_action",
    "modules/cover_stack/sui_cover_stack_menu",
    "modules/cover_stack/sui_cover_stack_sources",
    "modules/cover_stack/sui_module_cover_stack",
    "screens/sui_topbar_battery",
    "engines/sui_tag_pills",
    "features/library/sui_folder_cover_image",
    "features/library/sui_hide_scripts_patches",
    "lib/bookshelf_book_kv",
    "lib/bookshelf_book_size",
    "lib/bookshelf_description_sources",
    "lib/bookshelf_guide",
    "lib/bookshelf_guide_viewer",
    "lib/bookshelf_image_chooser",
    "lib/bookshelf_online_menu",
    "lib/bookshelf_own_windows",
    "lib/bookshelf_pack_install",
    "lib/bookshelf_pack_page",
    "lib/bookshelf_pack_zip",
    "lib/bookshelf_search_sources",
    "lib/bookshelf_settle",
    "lib/bookshelf_shelf_looks",
    "lib/bookshelf_spine_colors",
    "lib/bookshelf_web_server",
    "lib/bookshelf_anti_ghost",
    "lib/bookshelf_box_looks",
    "lib/bookshelf_downloaded_mark",
    "lib/bookshelf_file_facts",
    "lib/bookshelf_flat_stack",
    "lib/bookshelf_flat_stack_widget",
    "lib/bookshelf_lean",
    "lib/bookshelf_manga",
    "lib/bookshelf_mangadex_account",
    "lib/bookshelf_mangadex_api",
    "lib/bookshelf_mangadex_db",
    "lib/bookshelf_mangadex_jobs",
    "lib/bookshelf_mangadex_modules",
    "lib/bookshelf_mangadex_net",
    "lib/bookshelf_mangadex_serial",
    "lib/bookshelf_mangadex_source",
    "lib/bookshelf_mangadex_store",
    "lib/bookshelf_mangadex_style",
    "lib/bookshelf_painted_at",
    "lib/bookshelf_mangadex_txt",
    "lib/bookshelf_mangadex_ui",
    "lib/bookshelf_mangadex_work",
    "lib/bookshelf_series_badge",
    "lib/bookshelf_dialog_close_refresh",
    "lib/bookshelf_plural",
    "lib/bookshelf_shelf_poses",
    "lib/bookshelf_paths",
    "infra/sui_router",
    "infra/sui_wifi",
    "infra/stats/sui_stats_finished",
    "infra/sui_hook_state",
    "screens/insights/sui_insights_data",
    "screens/insights/sui_insights_window",
    "screens/insights/sui_streak_window",
    "screens/stats/sui_book_stats_window",
    "screens/stats/sui_finished_books_window",
    "screens/stats/sui_stats_common",
    "lib/bookshelf_color_palette",
    "lib/bookshelf_book_binding",
    "lib/bookshelf_list_geom",
    "lib/bookshelf_spine_layout",
    "lib/bookshelf_band_metrics",

    "lib/bookshelf_finished_ledger",
    "lib/bookshelf_pill_fit",
    "lib/bookshelf_reading_time",
    "features/library/sui_collection_views",
    "features/library/sui_fan_cards",
    "infra/sui_window_stack",
    "engines/sui_screen_gestures",
    "core/orbitui_folder_order", "core/orbitui_custom_metadata",
    "adapters/orbitui_ongoing_display",
    "adapters/orbitui_fingertips", "orbitui/fingertips/main", "orbitui/fingertips/actions",
    "orbitui/fingertips/arrange", "orbitui/fingertips/bar", "orbitui/fingertips/panel",
    "infra/sui_compat_check", "infra/sui_updater",
    "adapters/orbitui_bookorbit_files", "adapters/orbitui_reading_cards",
    "adapters/orbitui_achievement_medal", "adapters/orbitui_bookorbit_achievements", "adapters/orbitui_bookorbit_stats", "adapters/orbitui_reading_log",
    "lib/bookshelf_book_actions_layout", "lib/bookshelf_editor_page",
    "lib/bookshelf_link_panel", "lib/bookshelf_page_dialog", "lib/bookshelf_picker_sort",
    "lib/bookshelf_popup_kit", "lib/bookshelf_slider",
    "lib/bookshelf_image_contrast", "lib/bookshelf_menu_close_refresh",
    "lib/bookshelf_pubdate", "lib/bookshelf_published",
    "lib/bookshelf_module_breaker", "lib/bookshelf_module_layout",
    "lib/bookshelf_folder_label",
    "lib/bookshelf_drill_rekey",
    "lib/bookshelf_start_guard", "lib/bookshelf_bytecode", "lib/bookshelf_page_cache",
    "lib/bookshelf_pubdate_format", "lib/bookshelf_scale", "lib/bookshelf_slice",
    "lib/bookshelf_colour_runs",
    "lib/bookshelf_cover_marks",
    "lib/bookshelf_curated",
    "lib/bookshelf_curated_ui",
    "lib/bookshelf_hardcover_autolink",
    "lib/bookshelf_hardcover_client",
    "lib/bookshelf_hardcover_key",
    "lib/bookshelf_hardcover_key_ui",
    "lib/bookshelf_hardcover_picker",
    "lib/bookshelf_hardcover_picker_row",
    "lib/bookshelf_hardcover_thumbs",
    "lib/bookshelf_input_guard",
    "lib/bookshelf_plugin_button",
    "lib/bookshelf_run_text_box",
    "lib/bookshelf_see_through",
    "lib/bookshelf_star_runs",
    "lib/bookshelf_widget_book_popup",
    "lib/bookshelf_widget_curated",
    "lib/bookshelf_widget_opds",
    "features/sui_menu_hide", "features/sui_patch_compat", "infra/sui_migrations",
    "modules/critter/book", "modules/critter/game_lines", "modules/critter/games",
    "modules/critter/menu", "modules/critter/panel_row", "modules/critter/settings",
    "modules/critter/state", "modules/critter/voice_lines", "modules/critter/voice_phrases",
    "screens/sui_bluetooth",
    "features/library/sui_rule_collections", "features/library/sui_sort_sheet",
    "features/library/sui_book_rows", "features/library/sui_collection_rows",
    "features/library/sui_folder_fan", "features/library/sui_list_rows", "features/library/sui_tab_views",
    "features/library/cover_editor/sui_cover_net",
    "features/library/cover_editor/sui_cover_search",
    "features/library/cover_editor/sui_cover_sources",
    "features/library/cover_editor/sui_cover_store",
    "features/library/cover_editor/sui_cover_window",
}
local map = {
    ["core/orbitui_series_index"] = "core/orbitui_series_index.lua",
    ["adapters/orbitui_series_check"] = "adapters/orbitui_series_check.lua",
    ["adapters/orbitui_series_activity"] = "adapters/orbitui_series_activity.lua",
    ["core/orbitui_folder_order"] = "core/orbitui_folder_order.lua",
    ["core/orbitui_custom_metadata"] = "core/orbitui_custom_metadata.lua",
    ["adapters/orbitui_ongoing_display"] = "adapters/orbitui_ongoing_display.lua",
    ["adapters/orbitui_fingertips"] = "adapters/orbitui_fingertips.lua",
    ["orbitui/fingertips/main"] = "components/fingertips/main.lua",
    ["orbitui/fingertips/actions"] = "components/fingertips/fingertips_actions.lua",
    ["orbitui/fingertips/arrange"] = "components/fingertips/fingertips_arrange.lua",
    ["orbitui/fingertips/bar"] = "components/fingertips/fingertips_bar.lua",
    ["orbitui/fingertips/panel"] = "components/fingertips/fingertips_panel.lua",
    ["adapters/orbitui_achievement_medal"] = "adapters/orbitui_achievement_medal.lua",
    ["adapters/orbitui_bookorbit_achievements"] = "adapters/orbitui_bookorbit_achievements.lua",
    ["adapters/orbitui_bookorbit_stats"] = "adapters/orbitui_bookorbit_stats.lua",
    ["adapters/orbitui_bookorbit_files"] = "adapters/orbitui_bookorbit_files.lua",
    ["adapters/orbitui_reading_cards"] = "adapters/orbitui_reading_cards.lua",
    ["adapters/orbitui_reading_log"] = "adapters/orbitui_reading_log.lua",
}
local files = assert(io.popen("git ls-files --cached --others --exclude-standard components/bookshelf components/simpleui"))
for path in files:lines() do
    local component, relative = path:match("^components/([^/]+)/(.+)%.lua$")
    if component then
        local root = relative:match("^([^/]+)/")
        local include = component == "bookshelf" and (root == "lib" or root == "micromodules")
            or component == "simpleui" and (root == "infra" or root == "engines"
                or root == "features" or root == "screens" or root == "modules"
                or root == "integrations" or relative == "sui_bookshelf_bridge")
        if include then
            assert(not map[relative], "Module collision: " .. relative)
            map[relative] = path
        end
    end
end
assert(files:close())
local keys = {}
for key in pairs(map) do keys[#keys + 1] = key end
table.sort(keys)
local lines = { "-- Generated by scripts/module-map.lua; do not edit by hand.", "local map = {" }
for _, key in ipairs(keys) do
    lines[#lines + 1] = string.format("    [%q] = %q,", key, map[key])
end
lines[#lines + 1] = "}"
lines[#lines + 1] = "local embedded = {"
for _, name in ipairs(embedded_names) do
    local path = assert(map[name], "Missing embedded module: " .. name)
    local f = assert(io.open(path, "rb"))
    local source = f:read("*a"); f:close()
    assert((loadstring or load)(source, "@" .. path))
    lines[#lines + 1] = string.format("    [%q] = %q,", name, source)
end
lines[#lines + 1] = "}"
-- Metadata lives outside pairs(map), preserving the established path-map API.
local catalog = assert(io.open("components/bookshelf/locale/tr.po", "rb"))
local turkish = catalog:read("*a"):gsub("[^\n]+\n?", function(line)
    if line:match("^[ \t]*#:") then return "" end
    return line
end)
catalog:close()
lines[#lines + 1] = "return setmetatable(map, { orbitui_embedded = embedded, orbitui_bookshelf_locales = {"
lines[#lines + 1] = string.format("    tr = %q,", turkish)
lines[#lines + 1] = "} })"
local text = table.concat(lines, "\n") .. "\n"
if arg[1] == "--check" then
    local f = assert(io.open("core/orbitui_module_map.lua", "rb"))
    local existing = f:read("*a")
    f:close()
    assert(existing == text, "Regenerate core/orbitui_module_map.lua before testing or packaging")
    print("Module map: " .. #keys .. " paths verified")
else
    io.write(text)
end
