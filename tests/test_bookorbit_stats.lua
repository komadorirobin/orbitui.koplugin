local root = os.getenv("ORBITUI_TEST_ROOT") or "."
package.path = root .. "/?.lua;./?.lua;" .. package.path
local H = require("tests/helpers")
local function loadStats() return H.componentModule(root, "adapters/orbitui_bookorbit_stats") end
local Stats = loadStats()
local Integration = require("adapters/orbitui_integrations")
local all = { streak = "bookorbit", reading_today = "bookorbit", week = "bookorbit" }
local local_stats = { today_secs = 77, today_pages = 5, streak = 3, week_secs = 88,
    streak_week = { "frozen" }, week_series = { start = "local" } }
local settings = { server_url = "https://books/api/v1", username = "demo", userkey = "fixture" }
settings.catalog_account_identity = settings.server_url .. "|demo|true"
local plugin = { settings = settings }
local logged_in, visible, online, fork, response, during, now
local saved, tasks, clients, calls, paints, writes
local CACHE = "orbitui_bookorbit_stats_cache"
local time, date = os.time, os.date
os.time = function(t) return t and time(t) or now end
os.date = function(fmt, t) return date(fmt, t or now) end
package.loaded["infra/sui_store"] = {
    readSetting = function(_, k) return saved[k] end,
    saveSetting = function(_, k, v) saved[k] = v; writes = writes + 1 end,
}
package.loaded["core/orbitui_context"] = { refresh = function() end,
    plugin = function(name) H.eq(name, "bookorbit"); if logged_in then return plugin end end }
package.loaded["ffi/sha2"] = { sha256 = function(s)
    return s == "https://books/api/v1\ndemo\nfixture" and string.rep("a", 64) or string.rep("b", 64)
end }
package.loaded["ui/uimanager"] = { scheduleIn = function(_, _, fn) tasks[#tasks + 1] = fn end }
package.loaded["ui/network/manager"] = { isConnected = function() return online end }
package.loaded["ui/trapper"] = { wrap = function(_, fn) fn() end }
package.loaded.device = {}
function plugin:newClient()
    clients = clients + 1
    return {
        canForkSubprocess = function() return fork end,
        runInSubprocess = function(_, fn)
            local body = fn()
            if during then during() end
            return true, { body = body }
        end,
        catalogDashboard = function()
            calls = calls + 1
            if response == "error" then error("request failed") end
            return response
        end,
    }
end
local function reset()
    logged_in, visible, online, fork, during = true, true, true, true, nil
    now = time{ year = 2026, month = 4, day = 2, hour = 12 }
    saved, tasks, clients, calls, paints, writes = {}, {}, 0, 0, 0, 0
    settings.catalog_dashboard_cache = nil
    response = { username = "demo", readingStreak = { currentStreak = 20,
        lastSevenDays = { true, false, false, true, true, true, true } },
        readingYear = { startDate = "2026-03-27", minutes = { 1, 2, 3, 5, 6, 0, 12 } },
        continueReading = { "private title" }, highlightOfTheDay = { "private note" } }
    Stats = loadStats()
end
local function refresh(info)
    Stats.refresh(all, info or select(3, Stats.resolve(all, local_stats)),
        function() return visible end, function() paints = paints + 1 end)
end
local function run()
    H.eq(#tasks, 1)
    table.remove(tasks, 1)()
end
reset()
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
    local restart = loadStats()
    H.eq(restart.resolve(all, local_stats, "2026-04-01").week_secs, 660)
end)
H.test("on Monday the chart starts again even when the previous six days had activity", function()
    local body = sync()
    body.readingYear.startDate = "2026-03-24"
    local stats = Stats.resolve(all, local_stats, "2026-03-30")
    H.eq(stats.week_secs, 0); H.eq(stats.week_series.start, "2026-03-30")
    H.eq(stats.week_series.secs[1], 0); H.eq(stats.week_series.secs[7], 0)
end)
H.test("a malformed statistic leaves only the affected card empty", function()
    local body = sync()
    body.readingStreak.lastSevenDays[2] = 8
    body.readingYear.minutes[5] = -1
    local stats, used = Stats.resolve(all, local_stats, "2026-04-01")
    H.eq(stats.week_secs, nil); H.eq(stats.week_series, nil); H.eq(used.week, "unavailable")
    H.eq(stats.today_secs, 0); H.eq(stats.streak, 19); H.eq(stats.streak_week, nil)
    stats = Stats.resolve({ streak = "bookorbit" }, local_stats, "2026-04-01")
    H.eq(stats.today_secs, 77); H.eq(stats.streak, 19)
end)
H.test("offline Home keeps the original week and a dated streak across midnight, Monday and restart", function()
    reset()
    online = false
    local body = sync()
    local _, _, shown = Stats.resolve(all, local_stats, "2026-04-01")
    refresh(shown); H.eq(paints, 1)
    for _, day in ipairs{ "2026-04-02", "2026-04-06", "2027-01-01" } do
        local stats, used, info = loadStats().resolve(all, local_stats, day)
        H.eq(info.as_of, "2026-04-01"); H.eq(used.week, "bookorbit")
        H.eq(stats.today_secs, 0); H.eq(stats.week_secs, 660); H.eq(stats.streak, 19)
        H.eq(stats.week_series.start, "2026-03-30")
    end
    refresh(); H.eq(#tasks, 0); H.eq(clients, 0); H.eq(writes, 0)
    H.eq(settings.catalog_dashboard_cache, body)
end)
H.test("invalid, future or foreign data cannot replace an explicit BookOrbit choice with local figures", function()
    reset()
    local body = sync()
    local function missing(day)
        local stats, used = Stats.resolve(all, local_stats, day)
        H.eq(stats.streak, nil); H.eq(used.streak, "unavailable"); H.eq(stats.today_pages, 5)
        H.eq(stats.streak_week, nil); H.eq(stats.week_series, nil); H.eq(stats.today_secs, nil)
    end
    missing("2026-03-31")
    body.readingYear.startDate = "2026-02-31"; missing()
    sync(); settings.username = "other"; missing(); settings.username = "demo"
    settings.server_url = "https://other/api/v1"; missing(); settings.server_url = "https://books/api/v1"
    settings.catalog_dashboard_cache = nil; missing()
    logged_in = false
    local stats, used = Stats.resolve(all, local_stats)
    H.eq(stats, local_stats); H.eq(used.streak, "local")
end)
H.test("one background dashboard read serves every visible statistic and persists only scoped numbers", function()
    reset()
    refresh(); refresh()
    H.eq(clients, 0); H.eq(calls, 0); H.eq(writes, 0)
    run()
    H.eq(calls, 1); H.eq(paints, 1); H.eq(writes, 1); H.eq(settings.catalog_dashboard_cache, nil)
    local cache = saved[CACHE]
    H.eq(cache.account, string.rep("a", 64)); H.eq(cache.data.username, nil)
    H.eq(cache.data.continueReading, nil); H.eq(cache.data.highlightOfTheDay, nil)
    H.eq(#cache.data.readingYear.minutes, 4)
    local stats, used, info = loadStats().resolve(all, local_stats)
    H.eq(stats.streak, 20); H.eq(stats.today_secs, 720); H.eq(stats.week_secs, 1380)
    H.eq(stats.streak_week[7], "read"); H.eq(used.reading_today, "bookorbit"); H.eq(info.as_of, nil)
    refresh(); H.eq(#tasks, 0)
    settings.userkey = "changed"; H.eq(Stats.resolve(all, local_stats).streak, nil); settings.userkey = "fixture"
    settings.server_url = "https://other"; H.eq(Stats.resolve(all, local_stats).streak, nil)
    settings.server_url = "https://books/api/v1"
    now = now + 901
    local _, _, old = Stats.resolve(all, local_stats)
    H.eq(old.as_of, "12:00")
    response = "error"; refresh(); run(); refresh(); H.eq(#tasks, 0)
    H.eq(saved[CACHE], cache); H.eq(paints, 1)
    now = now + 86400
    H.eq(select(3, loadStats().resolve(all, local_stats)).as_of, "2026-04-02")
end)
H.test("only complete, correctly dated replies from a background-capable client replace saved data", function()
    for _, mode in ipairs{ "no fork", "error", "malformed", "wrong user", "old", "future" } do
        reset(); sync()
        if mode == "no fork" then fork = false
        elseif mode == "error" then response = "error"
        elseif mode == "malformed" then response.readingYear.minutes[7] = -1
        elseif mode == "wrong user" then response.username = "other"
        elseif mode == "old" then response.readingYear.startDate = "2026-03-23"
        else response.readingYear.startDate = "2026-04-01" end
        refresh(); run()
        H.eq(calls, fork and 1 or 0); H.eq(writes, 0); H.eq(paints, 0)
        H.eq(Stats.resolve(all, local_stats).streak, 19)
    end
end)
H.test("retired views, disabled integrations, new sessions and a newer native sync retire pending work", function()
    for _, mode in ipairs{ "hidden", "off", "retired", "sleep", "account", "logout", "native" } do
        reset()
        visible = false; refresh(); H.eq(#tasks, 0); visible = true
        refresh()
        if mode == "hidden" then visible = false end
        during = function()
            if mode == "retired" then visible = false
            elseif mode == "off" then
                Integration.setBookOrbitEnabled("enabled", false); Integration.setBookOrbitEnabled("enabled", true)
            elseif mode == "account" then settings.userkey = "changed"
            elseif mode == "logout" then logged_in = false
            elseif mode == "sleep" then package.loaded.device.screen_saver_mode = true
            elseif mode == "native" then
                response.savedAt = now; response.readingStreak.currentStreak = 42
                settings.catalog_dashboard_cache = response
            end
        end
        run()
        if mode == "hidden" then H.eq(clients, 0) end
        if mode == "native" then H.eq(Stats.resolve(all, local_stats).streak, 42) end
        H.eq(saved[CACHE], nil); H.eq(paints, mode == "native" and 1 or 0)
        package.loaded.device.screen_saver_mode = false; settings.userkey = "fixture"
    end
end)
H.finish()
