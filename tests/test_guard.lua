package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local Guard = require("core/orbitui_guard")

H.test("enabled predecessors block initialization", function()
    local out = Guard.conflicts({ { name = "bookshelf" }, { name = "simpleui" } })
    H.eq(table.concat(out, ","), "bookshelf,simpleui")
end)
H.test("disabled predecessors do not block", function()
    H.eq(#Guard.conflicts({ { name = "bookshelf", disabled = true }, { name = "simpleui", disabled = true } }), 0)
end)
H.test("changing settings without restarting still blocks", function()
    H.eq(#Guard.conflicts({ { name = "simpleui", disabled = true } }, { { name = "simpleui" } }), 1)
end)
H.test("renamed copies and already-instantiated predecessors block", function()
    local out = Guard.conflicts({ { name = "bookshelf-backup" } }, nil, { simpleui = {} })
    H.eq(#out, 2)
    H.eq(#Guard.conflicts(nil, { { name = "renamed", onSimpleUIGoHomescreen = function() end } }), 1)
end)
H.test("QuickPanel is a Bookshelf client, not another instance of Bookshelf", function()
    local panel = { name = "bookshelf_quickpanel" }
    H.eq(#Guard.conflicts({ panel }, { panel }), 0)
    local others = { panel, { name = "bookshelf" }, { name = "bookshelf_quickpanel-backup" },
        { name = "simpleui" } }
    H.eq(table.concat(Guard.conflicts(others), ","), "bookshelf,bookshelf_quickpanel-backup,simpleui")
    H.eq(#Guard.conflicts({ panel }, nil, { bookshelf = {} }), 1)
    H.eq(#Guard.conflicts({ panel }, { { name = panel.name, MENU_ORDER = {}, onOpenBookshelfProse = function() end } }), 1)
    H.eq(#Guard.conflicts({ panel }, { { name = panel.name, onSimpleUIGoHomescreen = function() end } }), 1)
    H.eq(panel.disabled, nil)
end)
H.test("owned aliases and unrelated plugins do not block", function()
    H.eq(#Guard.conflicts({ { name = "orbitui" }, { name = "statistics" } }, nil,
        { bookshelf = { _orbitui_owned = true } }), 0)
end)
H.test("upstream UI conflicts are reported without changing user choices", function()
    local plugins = {
        { name = "quickui" }, { name = "burrow", disabled = true },
        { name = "zenos" }, { name = "zzz-readermenuredesign" },
    }
    H.eq(table.concat(Guard.conflicts(plugins), ","), "quickui,zenos,zzz-readermenuredesign")
    H.eq(plugins[1].disabled, nil)
    H.eq(plugins[2].disabled, true)
end)
H.test("runtime UI markers still block after changing a disabled flag", function()
    package.loaded.qui_utils = {}
    H.eq(table.concat(Guard.conflicts({ { name = "quickui", disabled = true } }), ","), "quickui")
    package.loaded.qui_utils = nil
    H.eq(#Guard.conflicts({ { name = "quickui", disabled = true } }), 0)
end)
H.test("Aleph and both ZenOS names are detected before startup", function()
    local plugins = {{ name = "aleph" }, { name = "zen_ui" }, { name = "zenos" },
        { name = "readingboard", onShowAleph = function() end }}
    H.eq(table.concat(Guard.conflicts(plugins), ","), "aleph,zenos")
    H.eq(#Guard.conflicts({ { name = "aleph", disabled = true } }), 0)
end)
H.test("discovery checks future plugins before their main.lua is loaded", function()
    package.loaded.pluginloader = {
        _discover = function() return { { name = "simpleui" } } end,
        enabled_plugins = { { name = "coverbrowser" } },
    }
    local ok, reason = Guard.check()
    H.eq(ok, nil)
    assert(reason:find("simpleui", 1, true))
end)
H.test("discovery failures are not silently treated as safe", function()
    package.loaded.pluginloader = { _discover = function() error("storage unavailable") end }
    H.eq(pcall(Guard.check), false)
end)
H.finish()
