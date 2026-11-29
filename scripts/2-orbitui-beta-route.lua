-- Optional KOReader user patch for release QA. Run the same route twice.
-- See docs/TESTING.md. It observes navigation; it never opens a book.
local UI = require("ui/uimanager")
local device = require("device")
local time = require("ui/time")
local input = device.input
local output = require("datastorage"):getDataDir() .. "/cache/orbitui-beta-route.csv"
local existing = io.open(output, "r")
if existing then existing:close(); return end

local route = { "Library", "Manga", "Series box", "Home" }
local step, sample = 1, nil

local function view(widget)
    if not widget then return end
    local home = package.loaded["screens/sui_homescreen"]
    if home and widget == home._instance then return "Home" end
    local shelf = package.loaded["lib/bookshelf_widget"]
    if not shelf or shelf.live ~= widget then return end
    local path = widget._drilldown_path or {}
    local tip = path[#path]
    if widget.profile_key == "comics" then
        if tip and tip.kind == "series" and tip.payload and tip.payload._series_box then return "Series box" end
        return "Manga"
    end
    if widget.profile_key == "prose" or not widget.profile_key then return "Library" end
end

local function homeContent(widget)
    local content, tappable, cover
    local function visit(node, depth)
        if type(node) ~= "table" or depth > 32 or (tappable and cover) then return end
        local d = node.dimen
        if d and d.x and d.y and d.w and d.h and d.w > 0 and d.h > 0 then
            if node._has_cover_picture then cover = true end
            if node._actions and #node._actions > 0 or node.onTapBook then content, tappable = true, true end
        end
        if rawget(node, "_inner") then visit(node._inner, depth + 1) end
        for i = 1, #node do visit(node[i], depth + 1) end
    end
    visit(widget._body, 0)
    return content, tappable, cover
end

local send, repaint, wait = UI.sendEvent, UI._repaint, input.waitEvent
local sendHook, repaintHook, waitHook
local function stop()
    if UI.sendEvent == sendHook then UI.sendEvent = send end
    if UI._repaint == repaintHook then UI._repaint = repaint end
    if input.waitEvent == waitHook then input.waitEvent = wait end
end
local function elapsed()
    return time.to_us(time.since(sample.start)) / 1000
end
local function finish()
    local f = io.open(output, step == 1 and "w" or "a")
    if not f then stop(); return end
    if step == 1 then f:write("visit,destination,paint_ms,content_ms,cover_ms,input_ready_ms\n") end
    local function value(v) return v and string.format("%.1f", v) or "" end
    f:write(table.concat({step <= 4 and "first" or "repeat", sample.destination, value(sample.paint),
        value(sample.content), value(sample.cover), value(sample.ready)}, ","), "\n")
    f:close()
    step, sample = step + 1, nil
    if step > 8 then stop() end
end

sendHook = function(self, event, ...)
    local ges = event and event.handler == "onGesture" and event.args and event.args[1]
    if ges and ges.ges == "tap" then
        local from = view(UI:getTopmostVisibleWidget())
        if sample and sample.paint then finish() end
        local index = (step - 1) % 4 + 1
        if step <= 8 and from == route[(index + 2) % 4 + 1] then
            sample = { start = time.now(), destination = route[index] }
        else sample = nil end
    end
    return send(self, event, ...)
end

repaintHook = function(self, ...)
    local top = sample and self:getTopmostVisibleWidget()
    if not sample or not top or view(top) ~= sample.destination then return repaint(self, ...) end
    local inherited, paint = rawget(top, "paintTo"), top.paintTo
    top.paintTo = function(w, bb, ...)
        paint(w, bb, ...)
        if bb ~= device.screen.bb or not sample then return end
        local ms = elapsed()
        if not sample.paint then
            sample.paint = ms
            local measured = sample
            -- Blank columns report unobserved milestones, including absent covers.
            UI:scheduleIn(4, function() if sample == measured then finish() end end)
        end
        local content, tappable, cover
        if sample.destination == "Home" then content, tappable, cover = homeContent(w)
        else content, tappable, cover = require("core/orbitui_host").shelfMilestones(w) end
        if content and not sample.content then sample.content = ms end
        if cover and not sample.cover then sample.cover = ms end
        sample.tappable = tappable
    end
    local ok, result = pcall(repaint, self, ...)
    top.paintTo = inherited
    if not ok then error(result) end
    return result
end

waitHook = function(self, ...)
    if sample and sample.tappable and view(UI:getTopmostVisibleWidget()) == sample.destination then
        sample.ready = sample.ready or elapsed()
        if sample.cover then finish() end
    end
    return wait(self, ...)
end
UI.sendEvent, UI._repaint, input.waitEvent = sendHook, repaintHook, waitHook
