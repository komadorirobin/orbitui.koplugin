package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local Stats = require("adapters/orbitui_bookorbit_stats")
local all = { streak = "bookorbit", reading_today = "bookorbit", week = "bookorbit" }
local local_stats = { today_secs = 77, today_pages = 5, streak = 3, week_secs = 88,
    streak_week = { "frozen" }, week_series = { start = "local" } }
local settings = { server_url = "https://books/api/v1", username = "demo" }
settings.catalog_account_identity = settings.server_url .. "|demo|true"
local plugin = { settings = settings }
local logged_in = true
package.loaded["adapters/orbitui_bookorbit_rows"] = { connectedPlugin = function(feature)
    H.eq(feature, "enabled")
    if logged_in then return plugin end
end }

local function sync()
    local body = { username = "demo", readingStreak = { currentStreak = 19,
        lastSevenDays = { true, false, false, true, true, true, false } },
        readingYear = { startDate = "2026-03-26", minutes = { 1, 2, 3, 4, 5, 6, 0 } } }
    settings.catalog_dashboard_cache = body
    return body
end

H.test("the saved BookOrbit dashboard resolves today's zero, a Monday week and a streak without local chart data leaking", function()
    sync()
    local stats, used = Stats.resolve(all, local_stats, "2026-04-01")
    H.eq(stats.today_secs, 0); H.eq(stats.today_pages, 5); H.eq(stats.streak, 19)
    H.eq(stats.streak_week[1], "read"); H.eq(stats.streak_week[7], "none")
    H.eq(stats.week_secs, 660); H.eq(stats.week_series.start, "2026-03-30")
    H.eq(#stats.week_series.secs, 7); H.eq(stats.week_series.secs[1], 300); H.eq(stats.week_series.secs[7], 0)
    H.eq(used.week, "bookorbit"); H.eq(local_stats.streak_week[1], "frozen"); H.eq(local_stats.today_secs, 77)
    local restart = dofile("adapters/orbitui_bookorbit_stats.lua")
    H.eq(restart.resolve(all, local_stats, "2026-04-01").week_secs, 660)
end)
H.test("on Monday the chart starts again even when the previous six days had activity", function()
    local body = sync()
    body.readingYear.startDate = "2026-03-24"
    local stats = Stats.resolve(all, local_stats, "2026-03-30")
    H.eq(stats.week_secs, 0); H.eq(stats.week_series.start, "2026-03-30")
    H.eq(stats.week_series.secs[1], 0); H.eq(stats.week_series.secs[7], 0)
end)
H.test("a bad or missing value falls back only for the affected statistic", function()
    local body = sync()
    body.readingStreak.lastSevenDays[2] = 8
    body.readingYear.minutes[5] = -1
    local stats, used = Stats.resolve(all, local_stats, "2026-04-01")
    H.eq(stats.week_secs, 88); H.eq(stats.week_series.start, "local"); H.eq(used.week, "local")
    H.eq(stats.today_secs, 0); H.eq(stats.streak, 19); H.eq(stats.streak_week, nil)
    stats = Stats.resolve({ streak = "bookorbit" }, local_stats, "2026-04-01")
    H.eq(stats.today_secs, 77); H.eq(stats.streak, 19)
end)
H.test("changing day, account, server or integration cannot expose stale statistics", function()
    local body = sync()
    local function fallback(day)
        local stats, used = Stats.resolve(all, local_stats, day or "2026-04-01")
        H.eq(stats, local_stats); H.eq(used.streak, "local")
    end
    fallback("2026-04-02"); fallback("2026-03-31")
    body.readingYear.startDate = "2026-02-31"; fallback()
    sync(); logged_in = false; fallback(); logged_in = true
    settings.username = "other"; fallback(); settings.username = "demo"
    settings.server_url = "https://other/api/v1"; fallback()
    settings.server_url = "https://books/api/v1"
    settings.catalog_dashboard_cache = nil; fallback()
end)
H.finish()
