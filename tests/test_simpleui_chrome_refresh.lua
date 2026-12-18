package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local f = assert(io.open("components/simpleui/engines/sui_screen_engine.lua"))
local source = f:read("*a"); f:close()
local ScreenWidget, UIManager = {}, {}
local dirty, label, flushes, poll = 0, 0, 0, 0
function UIManager:setDirty(_, region)
    assert(type(region) == "function")
    local _, dimen = region()
    assert(dimen and dimen.h > 0)
    dirty = dirty + 1
end
local Config = { cover_extraction_pending = true, flushCoverQueue = function() flushes = flushes + 1 end,
    isModuleBackgroundEnabled = function() return false end }
local function node(child)
    return { child, dimen = { w = 200, h = 60 }, getSize = function() return { w = 200, h = 60 } end }
end
local last_chrome, last_content
package.loaded["features/sui_module_chrome"] = {
    resolve = function(pfx, id) return { pfx = pfx, id = id } end,
    hasFill = function() return false end,
    hasChrome = function() return false end,
    ink = function(_, wallpaper) return { blk = wallpaper and "wallpaper" or "plain" } end, palette = function() return {} end,
    contentWidth = function(w) return w - 20 end,
    wrap = function(content, chrome, w)
        H.eq(chrome.pfx, "simpleui_hs_")
        H.eq(w, 200)
        last_content, last_chrome = content, node(content)
        return last_chrome
    end,
}
local function applyModuleBackground(id, widget, w, text)
    H.eq(id, "currently")
    H.eq(text, "Reading")
    return node(widget)
end
local noop = function() end
local function method(name)
    local start = assert(source:find("function ScreenWidget:" .. name .. "(", 1, true))
    local finish = assert(source:find("\nfunction ScreenWidget:", start + 1, true))
    local drop = assert(source:match("(local function _dropQueuedCovers.-\nend)\n"))
    local body = drop .. "\n" .. source:sub(start, finish - 1)
    local load_fn = loadstring or load
    assert(load_fn("local ScreenWidget, UIManager, Config, applyModuleBackground, labelTextFor, pageIndicatorFor, pageNavFor, UI = ...\n" .. body))(
        ScreenWidget, UIManager, Config, applyModuleBackground, function() return "Reading" end, noop, noop, { isUncovered = function() return true end })
end
method("_repaintIfShown")
method("_acquireStatsDb")
method("_releaseStatsDb")
method("_buildModWidget")
method("_bookModHasItems")
method("_applyModCtx")
method("_updateModuleStats")
method("_refreshBookModSlot")
local updates, builds = 0, 0
local mod = {
    id = "currently", is_book_mod = true, has_covers = true,
    updateCovers = noop,
    build = function(w, ctx)
        H.eq(w, 180)
        H.eq(ctx.col_w, 200)
        builds = builds + 1
        local n = node()
        n.book = "book-" .. builds
        return n
    end,
    updateStats = function(content)
        H.eq(content, last_content)
        assert(content.book, "updater was passed chrome instead of module content")
        updates = updates + 1
        return true
    end,
}
local s = setmetatable({
    _pfx = "simpleui_hs_", _ctx_cache = {},
    _book_mod_slots = {}, _stats_mod_slots = {}, _cover_mod_slots = {},
    _wrapper_pool = { currently = node() },
    _makeModWrapper = function(self, _, widget)
        self._wrapper_pool.currently[1] = widget
        return self._wrapper_pool.currently
    end,
    _bookModRefreshType = function() return "ui" end,
    _syncBookModLabel = function(_, id) H.eq(id, "currently"); label = label + 1 end,
    _scheduleCoverPoll = function() poll = poll + 1 end,
}, { __index = ScreenWidget })

H.test("chrome and module contents have separate identities on initial build", function()
    local widget, content = s:_buildModWidget(mod, 200, s._ctx_cache)
    assert(widget ~= content)
    s._book_mod_slots.currently = {
        mod = mod, widget = widget, content = content, col_w = 200,
        bg_enabled = true, has_menu = true,
    }
    s._stats_mod_slots.currently = { mod = mod, widget = widget, content = content }
    H.eq(s:_updateModuleStats(s._book_mod_slots.currently), true)
end)
H.test("Home passes wallpaper ink to a transparent module on initial build and refresh", function()
    local surface = { id = "quote", build = function(_, ctx) return node(ctx.ink.blk) end }
    for _, wallpaper in ipairs({ true, false }) do
        local _, content = s:_buildModWidget(surface, 200, { has_wallpaper = wallpaper })
        H.eq(content[1], wallpaper and "wallpaper" or "plain")
    end
end)
H.test("page rebuild retains labels and retargets both stats and cover polling", function()
    H.eq(s:_refreshBookModSlot("currently"), true)
    local slot = s._book_mod_slots.currently
    H.eq(slot.widget, last_chrome)
    H.eq(slot.content, last_content)
    H.eq(s._cover_mod_slots.currently.widget, last_content)
    H.eq(s._stats_mod_slots.currently.content, last_content)
    H.eq(s._stats_mod_slots.currently.widget, last_chrome)
    H.eq(s._wrapper_pool.currently[1][1], last_chrome)
    H.eq(s:_updateModuleStats(s._stats_mod_slots.currently), true)
    H.eq(updates, 2)
    H.eq(dirty, 1); H.eq(label, 1); H.eq(flushes, 1); H.eq(poll, 1)
end)
H.test("failed rebuild leaves mounted content and update targets untouched", function()
    local mounted = s._wrapper_pool.currently[1]
    mod.build = function() error("fixture render failure") end
    H.eq(s:_refreshBookModSlot("currently"), false)
    H.eq(s._wrapper_pool.currently[1], mounted)
    H.eq(s._stats_mod_slots.currently.content, last_content)
    H.eq(dirty, 1)
end)
H.test("empty and resized modules request layout without replacing mounted content", function()
    local mounted, requests = s._wrapper_pool.currently[1], 0
    s._queueRelayout = function() requests = requests + 1 end
    local build = s._buildModWidget
    s._buildModWidget = function() return nil end
    H.eq(s:_refreshBookModSlot("currently"), true)
    s._buildModWidget = function() return { getSize = function() return { h = 70 } end } end
    H.eq(s:_refreshBookModSlot("currently"), true)
    H.eq(requests, 2)
    H.eq(s._wrapper_pool.currently[1], mounted)
    s._buildModWidget, s._queueRelayout = build, nil
end)
H.test("empty modules probe lightweight and disposable widgets without losing pending covers", function()
    local freed = 0
    local result
    local probe = setmetatable({ _buildModWidget = function()
        table.insert(Config._cover_extract_queue, "trial")
        Config._cover_extract_pending.trial = true
        Config._cover_extract_specs.trial = {}
        return result
    end }, { __index = ScreenWidget })
    Config._cover_extract_queue = { "existing" }
    Config._cover_extract_pending = { existing = true }
    Config._cover_extract_specs = { existing = {} }
    local function check(expected)
        H.eq(probe:_bookModHasItems(mod, 200), expected)
        H.eq(#Config._cover_extract_queue, 1)
        H.eq(Config._cover_extract_queue[1], "existing")
        H.eq(Config._cover_extract_pending.trial, nil)
        H.eq(Config._cover_extract_specs.trial, nil)
        assert(Config._cover_extract_pending.existing and Config._cover_extract_specs.existing)
    end
    check(false)
    result = {}
    check(true)
    result = { free = function() freed = freed + 1 end }
    check(true)
    H.eq(freed, 1)
end)
H.finish()
