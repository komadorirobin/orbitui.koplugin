local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local base = root .. "/components/simpleui/"
local embedded = getmetatable(dofile(root .. "/core/orbitui_module_map.lua")).orbitui_embedded
local function module(name)
    if embedded[name] then return assert((loadstring or load)(embedded[name]))() end
    return dofile(base .. name .. ".lua")
end

H.test("Reading Stats keeps its optional cards and projects full calendar years", function()
    local catalog = module("modules/reading_stats/catalog")
    local ids = {}
    for _, id in ipairs(catalog.ids()) do ids[id] = true end
    assert(ids.books_year and ids.projection and ids.longest_streak and ids.consistency)
    local projection = module("modules/reading_stats/sui_projection")
    local function on(month, day, recent)
        return projection.of(12, recent, 30, os.time{year=2024, month=month, day=day, hour=12})
    end
    H.eq(on(1, 1, 30).books, 377)
    H.eq(on(1, 1, 30).trend, "steady")
    H.eq(on(12, 1, 3).books, 15)
    H.eq(on(12, 1, 3).trend, "up")
    H.eq(on(12, 1, 0).trend, "down")
    H.eq(on(12, 31, 30).books, 12)
end)

H.test("monthly and recent counts preserve the ledger retry flag across the year boundary", function()
    package.loaded.logger = { warn = function() end }
    package.loaded["libs/libkoreader-lfs"] = {}
    local ledger = { initialised = true, books = {
        { manual = true, started = "2026", count = 2 },
        { manual = true, finished = "2026-01-03" },
        { finished = "2025-12-28" },
        { finished = "2026-01-01", excluded = true },
        { finished = "2026-01-02", gone = true },
    } }
    package.loaded["infra/sui_store"] = { FinishedBooks = {
        load = function() return ledger end,
        preserveGone = function() return false end,
        manualInAllTime = function() return false end,
    } }
    local finished = module("infra/stats/sui_stats_finished")
    local function count() return finished.countFinishedBooks("2026", "2025-12-28") end
    H.eq(select(3, count()), false)
    package.loaded.readhistory = { hist = {} }
    package.loaded["modules/module_books_shared"] = { sidecarData = function() end }
    local year, all, ready, months, recent = count()
    H.eq(ready, true)
    H.eq(year, 3)
    H.eq(all, 1)
    H.eq(#months, 12)
    H.eq(months[1], 1)
    H.eq(months[12], 0)
    H.eq(recent, 2)
    H.eq(select(5, finished.countFinishedBooks("2026")), nil)
end)

H.test("Wi-Fi distinguishes an idle radio from a connection and tolerates older backends", function()
    local checks = 0
    local network = {
        isWifiOn = function() return true end,
        isConnected = function() checks = checks + 1; return false end,
    }
    package.loaded["ui/network/manager"] = network
    package.loaded["ui/uimanager"] = {}
    package.loaded.device = { hasWifiToggle = function() return true end }
    package.loaded["infra/sui_core"] = {}
    package.loaded["infra/sui_memory"] = { onReset = function() end }
    package.loaded["infra/sui_i18n"] = {}
    local wifi = module("infra/sui_wifi")
    H.eq(wifi.isConnected(false), false)
    H.eq(checks, 0)
    H.eq(wifi.isConnected(), false)
    H.eq(checks, 1)
    network.isConnected = function() return true end
    H.eq(wifi.isConnected(), true)
    network.isConnected = nil
    H.eq(wifi.isConnected(), true)
end)
H.finish()
