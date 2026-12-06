-- BookOrbit persists its dashboard when its catalog syncs. Read that copy so
-- building a Home widget never starts a request or writes another account cache.
local Model = require("core/orbitui_dashboard")
local M = {}

local function dashboard()
    local plugin = require("adapters/orbitui_bookorbit_rows").connectedPlugin("enabled")
    if not plugin then return end
    local s = plugin.settings
    local cached = s.catalog_dashboard_cache
    if type(cached) ~= "table" or cached.username ~= s.username then return end
    local suffix = "|" .. s.username .. "|true"
    if s.catalog_account_identity ~= s.server_url .. suffix then
        -- BookOrbit's client rewrites an HTTP loopback hostname before caching.
        local host, path = s.server_url:match("^http://([^/:]+)(.*)$")
        if not host or host:lower() ~= "localhost"
                or s.catalog_account_identity ~= "http://127.0.0.1" .. path .. suffix then return end
    end
    return cached
end

local function count(n)
    if type(n) == "number" and n >= 0 and n < math.huge and n == math.floor(n) then return n end
end

function M.annualGoal()
    local body = dashboard()
    local goal = body and body.readingGoal
    if type(goal) ~= "table" or goal.year ~= tonumber(os.date("%Y")) then return end
    local target, value = count(goal.goalBooks), count(goal.completedBooks)
    if target and target > 0 and value then
        return { value = value, target = target, metric = "book", source = "BookOrbit", module = Model.id }
    end
end

local function week(minutes, index, noon)
    local day = os.date("*t", noon)
    local weekday = (day.wday - 2) % 7 + 1
    local first = index - weekday + 1
    if first < 1 then return end
    local seconds, total = { 0, 0, 0, 0, 0, 0, 0 }, 0
    for i = 1, weekday do
        local n = count(minutes[first + i - 1])
        if not n then return end
        seconds[i] = n * 60
        total = total + seconds[i]
    end
    local monday = os.time{ year = day.year, month = day.month, day = day.day - weekday + 1, hour = 12 }
    return total, { start = os.date("%Y-%m-%d", monday), secs = seconds }
end

local function dots(days)
    if type(days) ~= "table" or #days ~= 7 then return end
    local states = {}
    for i = 1, 7 do
        if type(days[i]) ~= "boolean" then return end
        states[i] = days[i] and "read" or "none"
    end
    return states
end

function M.resolve(preferences, local_stats, today)
    local used = {}
    for key in pairs(preferences) do used[key] = "local" end
    local body = dashboard()
    local year = body and body.readingYear
    local minutes = type(year) == "table" and year.minutes
    local start = minutes and Model.dateNoon(year.startDate)
    local noon = Model.dateNoon(today or os.date("%Y-%m-%d"))
    if not (start and noon and type(minutes) == "table") then return local_stats, used end
    -- The year ends on the account's calendar date at sync. Never relabel a
    -- previous day's streak, minutes or chart as today's after a restart.
    local index = math.floor(os.difftime(noon, start) / 86400 + .5) + 1
    if index < 1 or index ~= #minutes then return local_stats, used end

    local stats = {}
    for k, v in pairs(local_stats) do stats[k] = v end
    local streak = body.readingStreak
    if preferences.streak and type(streak) == "table" and count(streak.currentStreak) then
        stats.streak, stats.streak_week = streak.currentStreak, dots(streak.lastSevenDays)
        used.streak = "bookorbit"
    end
    if preferences.reading_today and count(minutes[index]) then
        stats.today_secs, used.reading_today = minutes[index] * 60, "bookorbit"
    end
    if preferences.week then
        local total, series = week(minutes, index, noon)
        if total then stats.week_secs, stats.week_series, used.week = total, series, "bookorbit" end
    end
    return stats, used
end

return M
