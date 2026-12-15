local H = require("tests/helpers")
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
local embedded = getmetatable(dofile(root .. "/core/orbitui_module_map.lua")).orbitui_embedded
local function module(name)
    if embedded[name] then return assert((loadstring or load)(embedded[name]))() end
    return dofile(root .. "/components/simpleui/" .. name .. ".lua")
end

H.test("goal pace respects leap years, disabled targets and the current weekday", function()
    local pace = module("infra/stats/sui_stats_goal_pace")
    H.eq(pace.year(59, 366, os.time{year=2024,month=2,day=29,hour=12}).ahead, -1)
    H.eq(pace.period(6, 0), nil)
    H.eq(pace.period(23, 20).left, 0)
    H.eq(pace.weekDaysRead({today=3,secs={100,0,20,1,1}}), 2)
    local catalog = module("modules/reading_stats/catalog")
    for _, mode in ipairs{"cards", "list", "detailed"} do
        assert(catalog.usesCharts("goal_week_days", mode))
        assert(not catalog.usesCharts("goal_pages_today", mode))
    end
end)

H.test("daily pages and weekly days leave the existing book goal intact and refresh live screens", function()
    local values, invalidated, refreshed = {simpleui_reading_goal=300}, 0, 0
    package.loaded["infra/sui_store"] = {
        readSetting=function(_,k) return values[k] end,
        saveSetting=function(_,k,v) values[k]=v end,
    }
    package.loaded["infra/sui_i18n"] = {translate=function(s) return s end}
    package.loaded["ffi/util"] = {}
    package.loaded["modules/module_stats_provider"] = {invalidate=function() invalidated=invalidated+1 end}
    package.loaded["engines/sui_screen_engine"] = {refreshAllLiveImmediate=function(keep)
        H.eq(keep, false)
        refreshed=refreshed+1
    end}
    local goals = module("infra/sui_goals")
    H.eq(goals.get("pages_daily"), 0)
    H.eq(goals.get("days_weekly"), 0)
    goals.setUnits("pages_daily", 18)
    goals.setUnits("days_weekly", 4)
    H.eq(values.simpleui_daily_pages_goal, 18)
    H.eq(values.simpleui_weekly_days_goal, 4)
    H.eq(goals.get("annual"), 300)
    H.eq(invalidated, 2)
    H.eq(refreshed, 2)
end)

H.test("a year ago uses seven local dates and maps leap day to February 28", function()
    local dates = module("infra/stats/sui_stats_year_ago")
    local first, stop = dates.window(os.time{year=2024,month=2,day=29,hour=12})
    H.eq(os.date("%Y-%m-%d %H:%M", first), "2023-02-25 00:00")
    H.eq(os.date("%Y-%m-%d %H:%M", stop), "2023-03-04 00:00")
end)

H.test("library counts preserve facet order and only report completion at the last book", function()
    local counts = module("features/library/sui_library_counts")
    local groups = {{name="A",count=2},{name="B",count=3},{name="C",count=2}}
    H.eq(table.concat(counts.top(groups,3)), "BAC")
    H.eq(groups[1].name, "A")
    H.eq(counts.readShare(0,0), "0%")
    H.eq(counts.readShare(1,1000), "<1%")
    H.eq(counts.readShare(999,1000), "99%")
    H.eq(counts.readShare(1000,1000), "100%")
end)
H.finish()
