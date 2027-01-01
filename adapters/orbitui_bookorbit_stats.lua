-- Build/paint only reads snapshots. A visible dashboard can ask the installed
-- BookOrbit client for a newer one after the frame has been built.
local Model = require("core/orbitui_dashboard")
local M = {}
-- OrbitUI owns this runtime key. Keep it outside SimpleUI’s backup prefixes.
local CACHE = "orbitui_bookorbit_stats_cache"
local TTL, RETRY = 900, 300
local pending, attempt

local function account()
    return require("adapters/orbitui_bookorbit_rows").account("enabled")
end

local function dashboard(plugin)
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
    local body = dashboard(require("adapters/orbitui_bookorbit_rows").connectedPlugin("enabled"))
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

-- BookOrbit returns up to 53 weeks, oldest first, ending on the account's
-- calendar day. Derive that day even when Home is opened after midnight.
local function snapshot(body, today)
    local year = type(body) == "table" and body.readingYear
    local minutes = type(year) == "table" and year.minutes
    if type(minutes) ~= "table" or #minutes < 1 or #minutes > 400 then return end
    local start = Model.dateNoon(year.startDate)
    if not start or year.startDate > today then return end
    local d = os.date("*t", start)
    local noon = os.time{ year = d.year, month = d.month, day = d.day + #minutes - 1, hour = 12 }
    local date = os.date("%Y-%m-%d", noon)
    if date > today then return end
    local at = count(body.savedAt)
    local result = { date = date, at = at and at <= os.time() + 300 and at or 0 }
    local streak = body.readingStreak
    if type(streak) == "table" and count(streak.currentStreak) then
        result.streak, result.streak_week = streak.currentStreak, dots(streak.lastSevenDays)
    end
    if count(minutes[#minutes]) then result.today_secs = minutes[#minutes] * 60 end
    result.week_secs, result.week_series = week(minutes, #minutes, noon)
    return result
end

local function latest(owner, plugin, today)
    local native = snapshot(dashboard(plugin), today)
    local cache = require("infra/sui_store"):readSetting(CACHE)
    if type(cache) == "table" and cache.version == 1 and cache.account == owner then
        local saved = snapshot(cache.data, today)
        if saved and (not native or saved.date > native.date
                or saved.date == native.date and saved.at > native.at) then return saved end
    end
    return native
end

local function read(owner, plugin, today)
    if not owner then return end
    today = today or os.date("%Y-%m-%d")
    local saved = latest(owner, plugin, today) or {}
    local info = { account = owner, date = saved.date, at = saved.at }
    if saved.date and saved.date < today then
        info.as_of = saved.date
    elseif saved.at and saved.at > 0 and os.time() - saved.at >= TTL then
        info.as_of = os.date("%H:%M", saved.at)
    end
    return saved, info
end

local fields = { reading_today = "today_secs", week = "week_secs", streak = "streak" }
function M.resolve(preferences, local_stats, today)
    local owner, _, plugin = account()
    local saved, info = read(owner, plugin, today)
    local used = {}
    if not saved then
        for key in pairs(preferences) do used[key] = "local" end
        return local_stats, used
    end
    local stats = {}
    for k, v in pairs(local_stats) do stats[k] = v end
    for key, field in pairs(fields) do
        if preferences[key] == "bookorbit" then
            stats[field] = saved[field]
            used[key] = saved[field] and "bookorbit" or "unavailable"
            if key == "streak" then stats.streak_week = saved.streak_week end
            if key == "week" then stats.week_series = saved.week_series end
        end
    end
    return stats, used, info
end

-- Keep only this week's minutes and the streak. Never store the dashboard's
-- books, highlights, username or credentials, or write BookOrbit's cache.
local function fetch(client, username)
    local body = client:catalogDashboard()
    if type(body) ~= "table" or body.username ~= username then return end
    local s = snapshot(body, os.date("%Y-%m-%d"))
    if not s or not s.week_series or not s.streak then return end
    local minutes, days = {}, {}
    local weekday = (os.date("*t", Model.dateNoon(s.date)).wday - 2) % 7 + 1
    for i = 1, weekday do minutes[i] = s.week_series.secs[i] / 60 end
    if s.streak_week then
        for i = 1, 7 do days[i] = s.streak_week[i] == "read" end
    end
    return { readingYear = { startDate = s.week_series.start, minutes = minutes },
        readingStreak = { currentStreak = s.streak, lastSevenDays = days } }
end

local function online()
    local ok, connected = pcall(function() return require("ui/network/manager"):isConnected() end)
    return ok and connected == true
end

-- Called once for the visible cards, on first display and the dashboard's
-- minute tick. Recheck the day and native sync timestamp even while offline.
function M.refresh(keys, shown, current, redraw)
    if not next(keys) or not current() then return end
    local owner, _, plugin = account()
    local saved, info = read(owner, plugin)
    if (shown and shown.account) ~= (info and info.account)
            or info and (shown.date ~= info.date or shown.at ~= info.at or shown.as_of ~= info.as_of) then
        return redraw()
    end
    if not info then return end
    local needed = false
    for key, source in pairs(keys) do
        if source == "bookorbit" and fields[key] and (info.as_of or not saved[fields[key]]) then needed = true end
    end
    if not needed then return end
    if pending and pending.plugin == plugin and pending.owner == owner and pending.guard() then
        -- A stats-only Home rebuild supersedes the old widget generation.
        pending.current, pending.redraw = current, redraw
        return
    end
    local now, today = os.time(), os.date("%Y-%m-%d")
    if attempt and attempt.owner == owner and attempt.day == today
            and now >= attempt.at and now - attempt.at < attempt.delay then return end
    if not online() then return end
    local guard = require("adapters/orbitui_integrations").bookOrbitGuard("enabled")
    if not guard then return end
    local job = { owner = owner, plugin = plugin, guard = guard, current = current, redraw = redraw }
    pending = job
    local native = plugin.settings.catalog_dashboard_cache
    local function active()
        local key, _, live = account()
        return pending == job and key == owner and live == plugin and guard()
            and not require("device").screen_saver_mode and job.current()
    end
    require("ui/uimanager"):scheduleIn(.15, function()
        require("ui/trapper"):wrap(function()
            local ok, data = pcall(function()
                if not active() or not online() then return end
                local client = plugin:newClient()
                if type(client.catalogDashboard) ~= "function" or type(client.runInSubprocess) ~= "function"
                        or type(client.canForkSubprocess) ~= "function" or not client:canForkSubprocess() then return end
                local done, reply = client:runInSubprocess(function() return fetch(client, plugin.settings.username) end)
                if done and type(reply) == "table" then return reply.body end
            end)
            if pending ~= job then return end
            local valid = active()
            pending = nil
            if not valid then return end
            -- A native sync that finished during the request wins, even if
            -- both completions fall in the same clock second.
            if plugin.settings.catalog_dashboard_cache ~= native then return job.redraw() end
            attempt = { owner = owner, day = today, at = os.time(), delay = RETRY }
            if not ok or type(data) ~= "table" then return end
            local received = snapshot(data, os.date("%Y-%m-%d"))
            if not received or not received.week_secs or not received.streak
                    or saved.date and saved.date > received.date then return end
            attempt.delay = TTL
            data.savedAt = os.time()
            require("infra/sui_store"):saveSetting(CACHE, { version = 1, account = owner, data = data })
            job.redraw()
        end)
    end)
end

return M
