local archive = arg[1] or "dist/orbitui.koplugin.zip"
local quoted = "'" .. archive:gsub("'", "'\\''") .. "'"
local listing = assert(io.popen("unzip -Z1 " .. quoted))
local entries, count = {}, 0
local prefix = "orbitui.koplugin/"
for path in listing:lines() do
    assert(path:sub(1, #prefix) == prefix, "Unexpected archive root: " .. path)
    assert(not entries[path], "Duplicate archive entry: " .. path)
    for segment in path:gmatch("[^/]+") do
        assert(segment ~= "." and segment ~= "..", "Unsafe archive path: " .. path)
        assert(segment ~= ".git" and segment ~= ".github" and segment ~= "tests",
            "Development file in runtime archive: " .. path)
    end
    assert(not path:match("^orbitui%.koplugin/components/.*%.koplugin/"),
        "Nested KOReader plugin: " .. path)
    entries[path] = true
    count = count + 1
end
assert(listing:close(), "Could not list runtime archive")
assert(not entries[prefix .. "assets/ornaments/Authors/Clarice Lispector.png"],
    "Retired Lispector artwork must not be packaged")
local function expect(path)
    assert(entries[prefix .. path], "Missing runtime file: " .. path)
end
-- Keep the complete additional terms available offline in the shared icon notice.
local terms_file = assert(io.open("assets/integrations/ADDITIONAL_TERMS.md", "rb"))
local terms = terms_file:read("*a"); terms_file:close()
local notice_pipe = assert(io.popen("unzip -p " .. quoted .. " 'orbitui.koplugin/assets/vector-icons/NOTICE.txt'"))
local notice = notice_pipe:read("*a"); assert(notice_pipe:close())
assert(#terms > 0 and notice:find(terms, 1, true), "Missing or altered BookOrbit additional terms")
local source_map = dofile("core/orbitui_module_map.lua")
local map_pipe = assert(io.popen("unzip -p " .. quoted .. " 'orbitui.koplugin/core/orbitui_module_map.lua'"))
local map_bytes = map_pipe:read("*a"); assert(map_pipe:close())
local sealed_map = assert((loadstring or load)(map_bytes))()
local embedded = assert(getmetatable(sealed_map)).orbitui_embedded
local source_embedded = assert(getmetatable(source_map)).orbitui_embedded
local embedded_count, embedded_paths = 0, {}
local expected_count = 0
for _ in pairs(source_embedded) do expected_count = expected_count + 1 end
for name, path in pairs(source_map) do
    assert(sealed_map[name] == path, "Sealed module identity differs: " .. name)
    if embedded[name] then
        local f = assert(io.open(path, "rb"))
        local source = f:read("*a"); f:close()
        assert(embedded[name] == source, "Sealed embedded source differs: " .. name)
        assert((loadstring or load)(source, "@" .. path))
        assert(not entries[prefix .. path], "Duplicate embedded source: " .. path)
        embedded_count = embedded_count + 1
        embedded_paths[path] = true
    else expect(path) end
end
for name in pairs(embedded) do assert(source_map[name], "Unknown embedded module: " .. name) end
assert(embedded_count == expected_count, "Sealed embedded module count differs")
local embedded_locales = assert(getmetatable(sealed_map).orbitui_bookshelf_locales)
local function verifyLocale(path)
    if path ~= "components/bookshelf/locale/tr.po" then return false end
    local f = assert(io.open(path, "rb"))
    local source = f:read("*a"):gsub("[^\n]+\n?", function(line)
        if line:match("^[ \t]*#:") then return "" end
        return line
    end)
    f:close()
    assert(embedded_locales.tr == source, "Sealed Turkish catalog differs")
    assert(not entries[prefix .. path], "Duplicate separate Turkish catalog")
    return true
end
for _, path in ipairs({
    "main.lua", "_meta.lua", "orbitui_bootstrap.lua", "VERSION", "manifest.json", "LICENSE", "README.md", "sources.json",
    "docs/MIGRATION.md", "docs/TESTING.md", "docs/UPSTREAM.md",
    "docs/INTEGRATION_CONTRACTS.md", "docs/MERGE_LOG.md",
    "docs/OTA.md", "docs/ADDONS.md",
    "components/fingertips/LICENSE",
    "assets/setup/dashboard-en.png", "assets/setup/dashboard-sv.png",
    "assets/ca-bundle.crt", "assets/CA-LICENSE", "assets/CA-NOTICE.txt",
    "assets/material-symbols/MaterialSymbolsRounded.ttf",
    "assets/material-symbols/LICENSE", "assets/material-symbols/NOTICE.txt",
    "assets/integrations/bookorbit-color.svg", "assets/integrations/bookorbit-mono.svg",
    "assets/material-symbols/generated.json", "assets/material-symbols/selection.json",
    "assets/material-symbols/icons/manga.svg", "assets/material-symbols/icons/comic_bubble.svg",
    "core/orbitui_icons.lua", "core/orbitui_material_catalogue.lua", "adapters/orbitui_icons.lua",
    "adapters/orbitui_navbar.lua",
    "core/orbitui_libraries.lua", "adapters/orbitui_libraries.lua",
    "adapters/orbitui_dashboard_sources.lua", "adapters/orbitui_dashboard_settings.lua", "adapters/orbitui_silverfish.lua",
    "adapters/orbitui_bookorbit_rows.lua",
    "adapters/orbitui_library_settings.lua",
    "core/orbitui_setup.lua", "adapters/orbitui_setup.lua", "adapters/orbitui_integrations.lua",
    "core/orbitui_appearance.lua", "adapters/orbitui_appearance.lua",
    "core/orbitui_vector_icons.lua",
    "core/orbitui_author_ornaments.lua", "core/orbitui_japan_ornaments.lua",
    "core/orbitui_manga_ornaments.lua",
    "core/orbitui_ornament_spacing.lua",
    "components/bookshelf/lib/bookshelf_series_boxes.lua",
    "components/bookshelf/lib/bookshelf_series_box_widget.lua",
    "adapters/orbitui_series_boxes.lua",
    "core/orbitui_author_info.lua", "assets/ornament-updates/author-info-v1.json",
    "core/orbitui_kafka_update.lua", "assets/ornament-updates/kafka-kielce-v1.json",
    "core/orbitui_lispector_retirement.lua",
    "core/orbitui_mann_update.lua", "assets/ornament-updates/mann-photo-v4.json",
    "core/orbitui_single_ornament_update.lua", "core/orbitui_hemingway_update.lua",
    "assets/ornament-updates/hemingway-photo-v1.json",
    "core/orbitui_sculpture_updates.lua", "assets/ornament-updates/author-sculptures-v1.json",
    "core/orbitui_ukiyoe_ornaments.lua",
    "core/orbitui_ukiyoe_update.lua", "assets/ornament-updates/ukiyoe-gallery-v1.json",
    "assets/ornament-updates/ukiyoe-gallery-v2.json",
    "core/orbitui_ornament_install.lua", "adapters/orbitui_ornaments.lua",
    "core/orbitui_addons.lua", "core/orbitui_addon_files.lua", "adapters/orbitui_addons.lua",
    "core/orbitui_ornament_text.lua",
    "assets/addons/catalog.json", "assets/addons/legacy-v1.json",
    "assets/vector-icons/selection.json", "assets/vector-icons/generated.json", "assets/vector-icons/NOTICE.txt",
    "assets/vector-icons/SOLAR-LICENSE.txt", "assets/vector-icons/TABLER-LICENSE.txt",
    "assets/vector-icons/PXLFLUX-LICENSE.txt", "assets/vector-icons/pxlflux-source.json",
    "assets/vector-icons/pxlflux-generated.json",
    "assets/vector-icons/custom/manga-outline.svg", "assets/vector-icons/custom/manga-duotone.svg",
    "components/bookshelf/main.lua", "components/bookshelf/_meta.lua",
    "components/bookshelf/LICENSE", "components/bookshelf/assets/bookshelf-logo.png",
    "components/simpleui/main.lua", "components/simpleui/_meta.lua", "components/simpleui/LICENSE",
}) do expect(path) end
for path in pairs(entries) do
    assert(not path:find(prefix .. "assets/ornaments/", 1, true), "Ornament images must be separate add-ons")
    assert(not path:find(prefix .. "addons/", 1, true), "Ornament translations belong in add-on packs")
end
for _, icon in ipairs(dofile("core/orbitui_material_catalogue.lua")) do
    expect("assets/material-symbols/icons/" .. icon.name .. ".svg")
    for _, weight in ipairs(require("core/orbitui_icons").weights) do
        expect("assets/material-symbols/icons/" .. weight .. "/" .. icon.name .. ".svg")
    end
end
for _, source in ipairs(require("core/orbitui_vector_icons").sources) do
    expect(source.module .. ".lua")
    for _, icon in ipairs(require("core/orbitui_vector_icons").catalogue(source.key)) do
        expect("assets/vector-icons/" .. source.key .. "/" .. icon.name .. ".svg")
    end
end
-- Hazel's twelve upstream PNGs are losslessly embedded in an existing Lua
-- resource to fit already-installed API-1 updaters. Verify SEALED bytes against
-- each tracked original; this is not a general exemption for missing artwork.
local resource = assert(io.popen("unzip -p " .. quoted ..
    " 'orbitui.koplugin/components/simpleui/modules/critter/assets.lua'"))
local resource_text = resource:read("*a")
assert(resource:close(), "Could not read sealed critter resource")
local block = assert(resource_text:match("%-%- BEGIN ORBITUI EMBEDDED HAZEL\n(.-)%-%- END ORBITUI EMBEDDED HAZEL"),
    "Missing embedded Hazel resource")
local embedded, verified, embedded_count = {}, {}, 0
for mood, hex in block:gmatch('([a-z]+) = "([0-9a-f]+)"') do
    assert(not embedded[mood], "Duplicate embedded Hazel mood: " .. mood)
    embedded[mood], embedded_count = hex, embedded_count + 1
end
assert(embedded_count == 12, "Expected all twelve embedded Hazel moods")
local function verifyEmbedded(path)
    local mood = path:match("^components/simpleui/modules/critter/assets/hazel/([a-z]+)%.png$")
    if not mood then return false end
    local f = assert(io.open(path, "rb"))
    local bytes = f:read("*a"); f:close()
    local hex = bytes:gsub(".", function(byte) return string.format("%02x", byte:byte()) end)
    assert(embedded[mood] == hex, "Sealed Hazel differs from upstream PNG: " .. path)
    assert(not entries[prefix .. path], "Duplicate separate Hazel resource: " .. path)
    verified[mood] = true
    return true
end
local tracked = assert(io.popen("git ls-files"))
for path in tracked:lines() do
    if path:match("^core/.*%.lua$") or path:match("^adapters/.*%.lua$")
            or path:match("^components/bookshelf/fonts/")
            or path:match("^components/bookshelf/assets/wallpapers/")
            or path:match("^components/bookshelf/assets/planks/")
            or path:match("^components/bookshelf/assets/shadows/")
            or path:match("^components/simpleui/icons/")
            or path:match("^components/simpleui/fonts/")
            or path:match("^components/simpleui/modules/critter/assets/")
            or path:match("^components/simpleui/modules/critter/decor/")
            or path:match("^components/[^/]+/locale/.*%.po$") then
        if not embedded_paths[path] and not verifyEmbedded(path) and not verifyLocale(path) then expect(path) end
    end
end
assert(tracked:close())
for mood in pairs(embedded) do assert(verified[mood], "Untracked embedded Hazel mood: " .. mood) end
print("Runtime archive: " .. count .. " entries; modules, assets, licenses and recovery docs verified")
