package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local root = H.root()
local Runtime = require("core/orbitui_runtime")
local map = require("core/orbitui_module_map")
package.loaded.util = { trim = function(s) return (s:gsub("^%s*(.-)%s*$", "%1")) end }
package.loaded.logger = { dbg = function() end, info = function() end, warn = function() end }
package.loaded.gettext = function(value) return value end
G_reader_settings = { readSetting = function(_, key) if key == "language" then return "sv" end end }

H.test("module map references existing component and explicitly embedded OrbitUI sources", function()
    local n = 0
    for key, path in pairs(map) do
        local source = (getmetatable(map) or {}).orbitui_embedded
        local host_module = (key == "core/orbitui_folder_order" or key == "core/orbitui_custom_metadata"
            or key == "adapters/orbitui_bookorbit_achievements" or key == "adapters/orbitui_reading_log"
            or key == "adapters/orbitui_bookorbit_files" or key == "adapters/orbitui_reading_cards"
            or key == "adapters/orbitui_bookorbit_stats"
            or key == "core/orbitui_series_index" or key == "adapters/orbitui_series_check"
            or key == "adapters/orbitui_series_activity"
            or key == "adapters/orbitui_achievement_medal" or key == "adapters/orbitui_fingertips"
            or key == "adapters/orbitui_ongoing_display")
            and source[key] and path == key .. ".lua"
        assert(path:match("^components/[^/]+/") or host_module)
        assert(not key:match("tests/") and key ~= "main" and key ~= "_meta")
        assert(loadfile(path) or (source and source[key] and (loadstring or load)(source[key])))
        n = n + 1
    end
    assert(n > 200)
end)
H.test("foreign runtime modules stop mixed-version loading", function()
    package.loaded["screens/sui_homescreen"] = {}
    H.eq(pcall(Runtime.install, root, map), false)
    package.loaded["screens/sui_homescreen"] = nil
end)
H.test("disabled metadata helpers are replaced without altering package.path", function()
    local stale = { stale = true }
    package.loaded["infra/sui_paths"] = stale
    local path = package.path
    Runtime.install(root, map)
    H.eq(package.path, path)
    assert(require("infra/sui_paths") ~= stale)
end)
H.test("embedded paths resolve component assets rather than the outer plugin", function()
    H.eq(require("infra/sui_paths").getPluginDir(), root .. "/components/simpleui/")
    H.eq(require("infra/sui_paths").getPluginDirNoSlash(), root .. "/components/simpleui")
end)
H.test("legacy short module names share canonical instances", function()
    H.eq(require("sui_paths"), require("infra/sui_paths"))
    H.eq(require("sui_i18n"), require("infra/sui_i18n"))
end)
H.test("component translators retain language and SimpleUI's Swedish catalog", function()
    H.eq(require("lib/bookshelf_i18n").getLang(), "sv")
    H.eq(require("infra/sui_i18n").getLang(), "sv")
    H.eq(require("infra/sui_i18n").translate("Home"), "Hem")
    H.eq(package.loaded.gettext("Home"), "Home")
end)
H.test("userpatch preload interceptors retain priority", function()
    package.preload["modules/module_quote"] = function() return { patched = true } end
    H.eq(require("modules/module_quote").patched, true)
end)
H.test("sealed modules compile lazily under canonical and legacy identities", function()
    local open = io.open
    io.open = function(path, ...)
        if path == root .. "/components/simpleui/modules/critter/state.lua" then return nil end
        return open(path, ...)
    end
    local ok, state = pcall(require, "modules/critter/state")
    io.open = open
    assert(ok, state)
    local original = { score = 4 }
    local changed = state.copy(original, { score = 5 })
    H.eq(changed.score, 5); H.eq(original.score, 4)
    local source = assert(getmetatable(map).orbitui_embedded)
    H.eq(type(source["screens/sui_bluetooth"]), "string")
    package.preload["screens/sui_bluetooth"] = function() return { preload = true } end
    H.eq(require("sui_bluetooth"), require("screens/sui_bluetooth"))
    H.eq(require("sui_bluetooth").preload, true)
end)
H.test("an invalid real override cannot silently fall back to an embedded module", function()
    local open, loader = io.open, loadfile
    local target = root .. "/components/simpleui/modules/critter/book.lua"
    io.open = function(path, ...)
        if path == target then return { close = function() end } end
        return open(path, ...)
    end
    _G.loadfile = function(path, ...)
        if path == target then return nil, "intentional override parse error" end
        return loader(path, ...)
    end
    local ok, err = pcall(require, "modules/critter/book")
    io.open, _G.loadfile = open, loader
    package.loaded["modules/critter/book"] = nil
    H.eq(ok, false); assert(tostring(err):find("intentional override parse error", 1, true))
end)
H.test("module catalog file budget uses exact lazy Bookshelf helper identities", function()
    local open = io.open
    io.open = function(path, ...)
        if path == root .. "/components/bookshelf/lib/bookshelf_module_breaker.lua"
            or path == root .. "/components/bookshelf/lib/bookshelf_module_layout.lua"
            or path == root .. "/components/bookshelf/lib/bookshelf_drill_rekey.lua" then return nil end
        return open(path, ...)
    end
    local ok, err = pcall(function()
        local breaker = require("lib/bookshelf_module_breaker")
        H.eq(breaker.guard(function() return 42 end), true)
        local layout = require("lib/bookshelf_module_layout")
        H.eq(layout.key(false), "at"); H.eq(layout.key(true), "at_land")
        local boxes, changed = layout.resolveFor({}, { cols=2, rows=2 })
        H.eq(#boxes, 0); H.eq(changed, false)
        local rekey = require("lib/bookshelf_drill_rekey")
        local path = {{payload={book_fps={"/old"}}}}
        H.eq(rekey.apply(path, "/old", "/new"), 1)
        H.eq(path[1].payload.book_fps[1], "/new")
    end)
    io.open = open; assert(ok, err)
end)
H.test("direct canonical and legacy patch-compat callers cannot rename patches", function()
    local rename = os.rename
    os.rename = function() error("patch rename forbidden") end
    local pc = require("features/sui_patch_compat")
    H.eq(pc, require("sui_patch_compat")); H.eq(pc.check(), false)
    H.eq(pc.apply("/patches", { { file = "2-navbar-vos.lua" } }, {}), false)
    os.rename = rename
end)
H.test("spine renderer receives both ornament and binding adapters through the real loader", function()
    local load, calls = loadfile, 0
    _G.loadfile = function(path)
        if path == root .. "/components/bookshelf/lib/bookshelf_spine_shelf.lua" then
            return function() calls = calls + 1; return {} end
        end
        return load(path)
    end
    local ok, shelf = pcall(require, "lib/bookshelf_spine_shelf")
    _G.loadfile = load
    assert(ok, shelf)
    H.eq(calls, 1)
    H.eq(shelf.positionOrnamentX, require("core/orbitui_ornament_spacing").positionX)
    H.eq(shelf.bookBinding, require("adapters/orbitui_book_bindings").resolve)
    H.eq(shelf.bindingStyle("hardcover"), nil)
    assert(shelf.bindingStyle("paperback"))
    H.eq(require("lib/bookshelf_spine_shelf"), shelf)
    H.eq(calls, 1)
end)
H.test("updaters are resolved through OrbitUI even after cache eviction", function()
    local updater = require("lib/bookshelf_updater")
    local paths = require("lib/bookshelf_paths")
    H.eq(type(paths.hideFromGallery), "function")
    H.eq(paths, require("adapters/orbitui_bookshelf_storage").paths)
    H.eq(updater.getInstalledVersion(), "6.9.0")
    H.eq(updater.getAvailableUpdate(), nil)
    package.loaded["infra/sui_updater"] = nil
    local sui = require("infra/sui_updater")
    H.eq(sui.selectedBranch(), "Managed by OrbitUI")
    H.eq(sui.hasUpdate(), false)
    H.eq(sui.scheduleAutoCheck(), nil)
end)
H.test("the real loader installs lazy thumbnail reuse and native source-cache invalidations", function()
    local load, calls = loadfile, 0
    _G.loadfile = function(path)
        if path == root .. "/components/bookshelf/lib/bookshelf_spine_widget.lua" then
            return function() calls = calls + 1; return {} end
        end
        return load(path)
    end
    local ok, cover = pcall(require, "lib/bookshelf_spine_widget")
    _G.loadfile = load
    assert(ok, cover); H.eq(calls, 1)
    H.eq(type(cover.coverThumbFor), "function"); H.eq(cover._orbitui_cover_thumbnails, nil)
    H.eq(require("lib/bookshelf_spine_widget"), cover)
    local cache = require("lib/bookshelf_scaled_cover_cache")
    H.eq(cache._orbitui_thumbnail_invalidation, true)
end)
H.test("same-root install is idempotent and a second root is rejected", function()
    local n = #(package.searchers or package.loaders)
    Runtime.install(root, map)
    H.eq(#(package.searchers or package.loaders), n)
    H.eq(pcall(Runtime.install, root .. "-other", map), false)
end)
H.test("compatibility checks never auto-disable plugins or rename patches", function()
    G_reader_settings.saveSetting = function() error("unexpected setting mutation") end
    H.eq(require("infra/sui_compat_check")(), false)
end)
H.test("OrbitUI replaces only the embedded onboarding, without applying native presets", function()
    G_reader_settings.saveSetting = function() error("unexpected onboarding write") end
    require("screens/sui_onboarding").show(function() error("native guide ran") end)
end)
H.test("unsupported KOReader stops before either component class is loaded", function()
    package.loaded.version = {
        getCurrentRevision = function() return "v2025.04" end,
        getNormalizedVersion = function() return 202504000000 end,
    }
    local ok, err = pcall(Runtime.classes, root)
    H.eq(ok, false)
    assert(err:find("Update KOReader", 1, true))
end)
H.finish()
