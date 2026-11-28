-- Exercise the job from a non-shelf screen, including taps during a
-- borrowed provider's network request, cancellation and the on-demand report.
package.path = "./?.lua;./?/init.lua;" .. package.path
local h = dofile("tests/_helpers.lua")
local t, eq = h.runner(), h.eq
local job, queued, visible, clock, reading, shelf
local notices = {}
local ui = {
    show = function(_, w) assert(w.toast); visible = w; notices[#notices + 1] = w.text end,
    close = function() visible = nil end,
    isWidgetShown = function(_, w) return w == visible end,
    getTopmostVisibleWidget = function() return visible end,
    tickAfterNext = function(_, f) queued = f end,
}
local progress = {
    active = function() return job ~= nil end, job = function() return job end,
    begin = function(o) job = { title = o.title, fraction = 0 }; return job end,
    update = function(o) job.title, job.fraction = o.title, o.fraction end,
    stop = function() job.stopped = true end, finish = function() job = nil end,
    reading = function() return reading end, liveShelf = function() return shelf end,
}
local trap = { wrap = function(_, fn) coroutine.wrap(fn)() end }
package.loaded["ui/uimanager"] = ui
package.loaded["ui/trapper"] = trap
package.loaded["ui/widget/notification"] = { new = function(_, opts) return opts end }
package.loaded["lib/bookshelf_scan_progress"] = progress
package.loaded["lib/bookshelf_gettime"] = function() return clock end
package.loaded["lib/bookshelf_i18n"] = { gettext = function(s) return s end }
package.loaded["ffi/util"] = { template = function(s, ...)
    local args = {...}
    return (s:gsub("%%(%d)", function(n) return tostring(args[tonumber(n)]) end))
end }
local A = require("lib/bookshelf_hardcover_activity")
local function step()
    local fn = assert(queued)
    queued = nil
    fn()
end

t.test("ratings yield, report off-shelf, and only Stop cancels the active job", function()
    clock, reading, notices = 0, false, {}
    local ok_result, committed
    local hc = { source = function() return "hardcover" end, refreshRatings = function(checkpoint)
        for done = 0, 300, 100 do
            if not checkpoint(done, 300) then return false, "stopped" end
        end
        committed = true
        return true, { rated = 270, linked = 300, updated = 300 }
    end }
    local function start() A.runRatings(hc, function(ok) ok_result = ok end) end
    start()
    eq(notices[1], "Fetching Hardcover ratings...")
    local first = job
    start()
    eq(job, first); eq(ok_result, false)
    clock = 31; step()
    eq(notices[#notices], "Hardcover ratings · 100/300")
    clock = 32; step()
    local rows = A.menuItems()
    eq(rows[1].text_func(), "Hardcover ratings · 200/300")
    eq(#notices, 3)
    rows[2].callback()
    step()
    eq(job, nil); eq(committed, nil)
    eq(rows[1].text_func(), "Hardcover ratings update stopped")
    start()
    while queued do step() end
    eq(ok_result, true); eq(committed, true)
    eq(notices[#notices], "Hardcover ratings refreshed: 270 rated of 300 linked books")
end)

t.test("no repetitive notices on a book or shelf; reports open only on request", function()
    notices, clock = {}, 0
    local j = progress.begin{ title = "Linking" }
    A.begin(j, "Starting")
    j.fraction = 0.2; clock = 35; reading = true; A.progress(j)
    reading = false; shelf = {}; visible = shelf; clock = 36; A.progress(j)
    eq(#notices, 1)
    visible = nil; clock = 37; A.progress(j); eq(#notices, 2)
    j.paused = true; eq(A.menuItems()[1].text_func(), "Linking paused while reading")
    progress.finish()
    local opens = 0
    A.finish("Linked", function() opens = opens + 1 end)
    A.finish("New ratings")
    eq(opens, 0); A.menuItems()[3].callback(); eq(opens, 1)
end)

t.test("request trap is scoped to the owner, restores on failure and preserves nil returns", function()
    local targets, j = {}, {}
    local function original(_, fn, target) targets[#targets + 1] = target; return fn() end
    trap.dismissableRunInSubprocess = original
    local owner = coroutine.create(function()
        local release = A.bindRequests(j, "shelfsync")
        coroutine.yield()
        local a,b,c = trap:dismissableRunInSubprocess(function()
            assert(j.in_run); return true,nil,"ok"
        end, true)
        eq(a,true); eq(b,nil); eq(c,"ok"); eq(j.in_run,false)
        assert(not pcall(trap.dismissableRunInSubprocess, trap, error, true))
        eq(j.in_run,false); release()
    end)
    assert(coroutine.resume(owner))
    trap:dismissableRunInSubprocess(function() end, true)
    assert(coroutine.resume(owner))
    eq(targets[1],true); eq(targets[2],j); eq(targets[3],j)
    eq(trap.dismissableRunInSubprocess,original)
end)
t.done()
