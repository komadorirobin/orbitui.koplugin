-- Bulk Hardcover jobs share the shelf's progress/Stop control. Away from the
-- shelf, give occasional feedback without putting a dialog over the reader.
local UI = require("ui/uimanager")
local Progress = require("lib/bookshelf_scan_progress")
local now = require("lib/bookshelf_gettime")
local _ = require("lib/bookshelf_i18n").gettext
local T = require("ffi/util").template
local M = {}

local notice, last_result, last_report

local function notify(message)
    if notice and UI:isWidgetShown(notice) then UI:close(notice) end
    notice = require("ui/widget/notification"):new{ text = message, timeout = 4, toast = true }
    UI:show(notice)
end

function M.busy()
    if not Progress.active() then return false end
    notify(_("Another job is running. Try again when it has finished."))
    return true
end

function M.begin(job, message)
    if G_reader_settings then
        G_reader_settings:saveSetting("orbitui_hardcover_last_attempt", os.time())
    end
    job.hardcover_activity = true
    job.last_notice = now()
    job.last_fraction = 0
    notify(message)
end

function M.progress(job)
    -- On e-ink, leave pages alone while reading; the library already owns a
    -- live bar. Elsewhere report meaningful progress at most twice a minute.
    if job.stopped or job.fraction <= job.last_fraction then return end
    local elapsed = now() - job.last_notice
    if elapsed < 30 or (elapsed < 120 and job.fraction - job.last_fraction < 0.10) then return end
    local second = math.floor(now())
    if job.last_view_check == second then return end
    job.last_view_check = second
    local shelf = Progress.liveShelf()
    if Progress.reading() or (shelf and UI:getTopmostVisibleWidget() == shelf) then return end
    job.last_notice, job.last_fraction = now(), job.fraction
    notify(job.title)
end

function M.finish(message, report, success)
    if success and G_reader_settings then G_reader_settings:saveSetting("orbitui_hardcover_last_success", os.time()) end
    last_result = message
    if report then last_report = report end
    notify(message)
end

local function current()
    local job = Progress.job()
    return job and job.hardcover_activity and job or nil
end

function M.snapshot()
    local job = current()
    return { title = job and job.title or last_result, running = job ~= nil,
        fraction = job and job.fraction,
        attempt = G_reader_settings and G_reader_settings:readSetting("orbitui_hardcover_last_attempt"),
        success = G_reader_settings and G_reader_settings:readSetting("orbitui_hardcover_last_success") }
end

local function status()
    local active = current()
    if active then return active.paused and _("Linking paused while reading") or active.title end
    return last_result or _("No Hardcover activity this session")
end

function M.menuItems()
    return {
        { text_func = status, enabled_func = function() return false end },
        { text = _("Stop update"), enabled_func = function()
            local job = current()
            return job and not job.stopped
        end, callback = function(menu)
            if current() then Progress.stop() end
            if menu and menu.updateItems then menu:updateItems() end
        end },
        { text = _("Last auto-link report"), enabled_func = function() return last_report ~= nil end,
            callback = function() if last_report then last_report() end end },
    }
end

-- Refresh only while the user has this screen open. The report is opt-in;
-- completing a pass must never navigate away from the current book or menu.
function M.show()
    local host, last
    local function refresh()
        if not UI:isWidgetShown(host._menu) then return end
        local label = status()
        if UI:getTopmostVisibleWidget() == host._menu and last ~= label then
            last = label
            host:_refresh()
        end
        if current() or last ~= label then UI:scheduleIn(1, refresh) end
    end
    last = status()
    host = require("lib/bookshelf_menu_host").show{
        title = _("Hardcover activity"), item_table = M.menuItems(),
        close_callback = function() UI:unschedule(refresh) end,
    }
    if current() then UI:scheduleIn(1, refresh) end
end

-- A borrowed sync plugin controls its own credentials and request handling.
-- Its default invisible Trapper widget cancels a request on any tap. Supply
-- our existing Stop target only for implicit traps in this job's coroutine.
-- Requests from other tasks keep their own widget and all their return values.
function M.bindRequests(job, source)
    local thread = coroutine.running()
    job.thread = thread
    if source == "own" then
        local client = require("lib/bookshelf_hardcover_client")
        local previous = client.trap
        client.trap = job
        return function() client.trap = previous end
    end
    local trapper = require("ui/trapper")
    local original = trapper.dismissableRunInSubprocess
    local function scoped(self, task, target, ...)
        if coroutine.running() ~= thread or (target ~= nil and type(target) ~= "boolean") then
            return original(self, task, target, ...)
        end
        job.in_run = true
        local function done(ok, ...)
            job.in_run = false
            job.dismiss_callback = nil
            if not ok then error((...), 0) end
            return ...
        end
        return done(pcall(original, self, task, job, ...))
    end
    trapper.dismissableRunInSubprocess = scoped
    return function()
        if trapper.dismissableRunInSubprocess == scoped then trapper.dismissableRunInSubprocess = original end
        job.in_run = false
        job.dismiss_callback = nil
    end
end

-- Leave a paint cycle between slices, without adding a fixed delay per batch.
function M.yieldToUI()
    local thread = coroutine.running()
    UI:tickAfterNext(function() coroutine.resume(thread) end)
    coroutine.yield()
end

function M.runRatings(hardcover, callback)
    if M.busy() then
        if callback then callback(false, _("Another job is running. Try again when it has finished.")) end
        return
    end
    require("ui/trapper"):wrap(function()
        local title = _("Fetching Hardcover ratings...")
        local job = Progress.begin{ title = title, shelf = Progress.liveShelf, icons = Progress.BOOK_ICONS }
        local release
        local function checkpoint(done, total)
            if job.stopped then return false end
            Progress.update{ title = T(_("Hardcover ratings · %1/%2"), done, total),
                fraction = total > 0 and done / total or 0 }
            M.progress(job)
            -- Yield even for a fast local provider. Let the initial notice
            -- paint and process taps between batches before committing results.
            M.yieldToUI()
            return not job.stopped
        end
        local ran, ok, stats = pcall(function()
            M.begin(job, title)
            release = M.bindRequests(job, hardcover.source())
            return hardcover.refreshRatings(checkpoint)
        end)
        if release then release() end
        Progress.finish()
        if not ran then stats, ok = ok, false end
        local message
        if job.stopped then
            message = _("Hardcover ratings update stopped")
        elseif not ok then
            message = _("Hardcover ratings refresh failed")
            if stats then message = message .. " · " .. tostring(stats) end
        elseif stats.linked == 0 then
            message = _("No linked books to update")
        elseif stats.updated < stats.linked then
            message = T(_("Hardcover returned ratings data for %1 of %2 books"), stats.updated, stats.linked)
        else
            message = T(_("Hardcover ratings refreshed: %1 rated of %2 linked books"), stats.rated, stats.linked)
        end
        M.finish(message, nil, ok and not job.stopped and stats and stats.updated == stats.linked)
        if callback then callback(ok, stats) end
    end)
end

return M
