-- Geometry and layout edits are independent of KOReader's widget/cache owners.
local M = { id = "orbitui_dashboard" }

-- Card dimensions are physical pixels. Express density thresholds in the
-- same logical units on a low-DPI Kindle and a high-DPI Android reader.
function M.cardLayout(w, h, unit)
    unit = math.max(0.1, unit or 1)
    local width, height = w / unit, h / unit
    return {
        width = w, height = h, unit = unit,
        columns = math.max(1, math.min(6, math.floor((width + 5) / 57))),
        rows = math.max(1, math.min(3, math.floor((height + 8) / 95))),
        factor = math.max(0.75, math.min(1.25, math.min(width / 210, height / 100))),
    }
end

-- Use local calendar days. Noon and rounded day differences also cover DST.
function M.dateNoon(iso)
    if type(iso) ~= "string" then return end
    local y, m, d = iso:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if not y then return end
    local stamp = os.time{ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 }
    if stamp and os.date("%Y-%m-%d", stamp) == iso then return stamp end
end

function M.goalPace(goal, today)
    local target, value = tonumber(goal.target), tonumber(goal.value)
    if not target or not value or target <= 0 or value < 0 or value >= target then return end
    today = today or os.date("%Y-%m-%d")
    local first, last = goal.start_date, goal.end_date
    if goal.source == "KOReader" or goal.source == "BookOrbit" then
        local year = today:sub(1, 4)
        first, last = year .. "-01-01", year .. "-12-31"
    end
    local start, finish, now = M.dateNoon(first), M.dateNoon(last), M.dateNoon(today)
    if not start or not finish or not now or now < start or now > finish then return end
    local function daysThrough(t) return math.floor(os.difftime(t, start) / 86400 + .5) + 1 end
    local expected = math.floor(target * daysThrough(now) / daysThrough(finish))
    return math.ceil(target - value), math.floor(value) - expected
end

function M.goalPaceCaption(goal, today)
    local left, delta = M.goalPace(goal, today)
    if not left then return end
    local _ = require("core/orbitui_i18n")
    local pace = delta == 0 and _("on pace")
        or string.format(_(delta > 0 and "%d ahead" or "%d behind"), math.abs(delta))
    return string.format(_("%d to go · %s"), left, pace)
end

function M.isCoverLayout(layout)
    return layout == "cover_stairs" or layout == "cover_row"
end

-- Cover layouts place some statistics in their own row on the first page.
function M.statPlacement(layout, key)
    if layout == "cover_row" then
        if key == "reading_today" then return nil end
        if key == "streak" or key == "week" then return "front" end
    elseif layout == "cover_stairs" and key == "reading_today" then
        return "front"
    end
    return "group"
end

-- OrbitUI's own card palette; no BookOrbit code, palettes or assets imported.
-- Stable card IDs keep colours attached to content when cards are reordered.
local CARD_INK = {
    hero = "#406B91", pages_today = "#3579A6", reading_today = "#287D78",
    streak = "#B56E19", week = "#3E865D", ongoing = "#5867AE",
    goal = "#B44770", want = "#9A713F", new = "#237D83",
}

function M.colourMode(value)
    return (value == "accents" or value == "tinted") and value or "off"
end

local function rgb(hex)
    if type(hex) ~= "string" then return end
    local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
    if r then return tonumber(r, 16), tonumber(g, 16), tonumber(b, 16) end
end

local function mix(hex, target, amount)
    local r, g, b = rgb(hex)
    local function channel(c) return math.floor(c + (target - c) * amount + 0.5) end
    return string.format("#%02X%02X%02X", channel(r), channel(g), channel(b))
end

-- Logical on-screen colours. The view uses SimpleUI's existing night-aware
-- conversion, while ordinary black/white text retains native inversion.
function M.cardColours(key, mode, night, cover_hex)
    if M.colourMode(mode) == "off" then return nil end
    local base = key == "hero" and rgb(cover_hex) and cover_hex or CARD_INK[key] or CARD_INK.hero
    return {
        accent = night and mix(base, 255, 0.38) or base,
        border = mix(base, 255, night and 0.18 or 0.48),
        fill = mode == "tinted" and mix(base, night and 0 or 255, night and 0.78 or 0.86) or nil,
        deep = key == "hero" and rgb(cover_hex)
            and mix(cover_hex, night and 255 or 0, night and 0.76 or 0.64) or nil,
    }
end

-- At most 64 reads from an already-cached bitmap. Quantised RGB buckets favour
-- a saturated region over white lettering/background; no image decode or I/O.
function M.coverColour(width, height, pixel)
    if width < 1 or height < 1 then return nil end
    local buckets, best, score = {}, nil, 0
    for row = 0, 7 do
        for col = 0, 7 do
            local r, g, b, alpha = pixel(math.min(width - 1, math.floor((col + 0.5) * width / 8)),
                math.min(height - 1, math.floor((row + 0.5) * height / 8)))
            if r and g and b and (alpha or 255) >= 128 then
                local bright, low = math.max(r, g, b), math.min(r, g, b)
                local chroma = bright - low
                if chroma >= 40 and bright >= 55 and low <= 215 then
                    local key = math.floor(r / 64) + 4 * math.floor(g / 64) + 16 * math.floor(b / 64)
                    local bucket = buckets[key] or { weight = 0, r = 0, g = 0, b = 0 }
                    buckets[key] = bucket
                    bucket.weight = bucket.weight + chroma
                    bucket.r, bucket.g, bucket.b = bucket.r + r * chroma, bucket.g + g * chroma, bucket.b + b * chroma
                    if bucket.weight > score then best, score = bucket, bucket.weight end
                end
            end
        end
    end
    if not best then return nil end
    return string.format("#%02X%02X%02X", math.floor(best.r / best.weight + 0.5),
        math.floor(best.g / best.weight + 0.5), math.floor(best.b / best.weight + 0.5))
end

M.heading_cards = {
    { key = "hero", label = "Continue reading" },
    { key = "pages_today", label = "Pages today" },
    { key = "reading_today", label = "Reading today" },
    { key = "streak", label = "Reading streak" },
    { key = "week", label = "This week" },
    { key = "ongoing", label = "Also reading" },
    { key = "goal", label = "Reading goal" },
    { key = "want", label = "Want to read [BookOrbit]" },
    { key = "new", label = "Recently added" },
}

function M.normalizeHeading(value)
    if type(value) ~= "string" then return nil end
    value = value:gsub("%s+", " "):match("^%s*(.-)%s*$")
    return value ~= "" and value or nil
end

function M.heading(headings, key, fallback)
    return M.normalizeHeading(type(headings) == "table" and headings[key]) or fallback
end

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for k, v in pairs(value) do result[k] = copy(v) end
    return result
end

M.block_order = { "hero", "stats", "ongoing", "goal", "want", "new" }
M.stat_order = { "pages_today", "reading_today", "streak", "week" }
M.module_limit = 16
M.cover_row_max = 5

function M.moduleId(kind, ref)
    if (kind == "simpleui" or kind == "bookshelf" or kind == "action" or kind == "bookorbit")
            and type(ref) == "string" and #ref > 0 and #ref <= 256 and not ref:find("[%c]") then
        return "module:" .. kind .. ":" .. ref
    end
end

-- Persist only stable catalog IDs and a one-way account fingerprint, never
-- credentials, request URLs or executable smartscope rules.
function M.bookOrbitSource(source)
    if type(source) ~= "table" or type(source.account) ~= "string"
            or #source.account ~= 64 or source.account:find("[^a-f0-9]")
            or not ({ libraries = true, collections = true, ["smart-scopes"] = true })[source.section]
            or type(source.id) ~= "number" or source.id <= 0 or source.id >= 9007199254740992
            or source.id ~= math.floor(source.id) or type(source.title) ~= "string"
            or #source.title > 512 or source.title:find("%c") then return end
    local title = M.normalizeHeading(source.title)
    if title then return { account = source.account, section = source.section, id = source.id, title = title } end
end

function M.module(config, id)
    for _, entry in ipairs(config.modules or {}) do if entry.id == id then return entry end end
end

local native_slots = {}
for _, card in ipairs(M.heading_cards) do native_slots[card.key] = true end

function M.slotModule(config, slot)
    if native_slots[slot] then
        for _, entry in ipairs(config.modules or {}) do
            if entry.slot == slot then return entry end
        end
    end
end

function M.canPlace(config, target)
    if config.unsupported then return false end
    if target then
        return M.module(config, target) ~= nil or native_slots[target] and not M.slotModule(config, target)
    end
    local count = 0
    for _, entry in ipairs(config.modules) do if not entry.slot then count = count + 1 end end
    return count < M.module_limit
end

-- Replace a placement in one edit. Built-in cards keep their original geometry,
-- including the small statistics cells and the first page of the cover layouts.
function M.placeModule(config, entry, target)
    if not M.canPlace(config, target) then return false end
    local ref = entry.ref
    if entry.kind == "bookorbit" then
        if not M.bookOrbitSource(entry.source) then return false end
        local serial = 1
        while M.module(config, M.moduleId("bookorbit", "row-" .. serial)) do serial = serial + 1 end
        ref = "row-" .. serial
    end
    local id = M.moduleId(entry.kind, ref)
    if not id or M.module(config, id) then return false end
    local placed = { id = id, kind = entry.kind, ref = ref, label = entry.label,
        width = 2, size = "normal", source = entry.source, view = entry.view }
    for i, old in ipairs(config.modules) do
        if target == old.id then
            placed.width, placed.size, placed.slot = old.width, old.size, old.slot
            config.modules[i] = placed
            for j, key in ipairs(config.order) do
                if key == target then config.order[j] = id end
            end
            config.hidden[id], config.hidden[target] = config.hidden[target], nil
            config.tap_actions[target] = nil
            return true, id
        end
    end
    placed.slot = target
    config.modules[#config.modules + 1] = placed
    if not target then config.order[#config.order + 1] = id end
    return true, id
end

function M.removeModule(config, id)
    for i, entry in ipairs(config.modules) do
        if entry.id == id then
            table.remove(config.modules, i)
            for j, key in ipairs(config.order) do
                if key == id then table.remove(config.order, j); break end
            end
            config.hidden[id], config.tap_actions[id] = nil, nil
            return true
        end
    end
    return false
end

-- Reuse a card that is already on this dashboard after the reader confirms
-- the move. Keep its tap action and let its former built-in slot reappear.
function M.moveModule(config, id, target)
    local existing = M.module(config, id)
    if not existing or not target or id == target or existing.kind == "bookorbit"
            or not M.canPlace(config, target) then return false end
    local tap = config.tap_actions[id]
    M.removeModule(config, id)
    if not M.placeModule(config, existing, target) then return false end
    config.tap_actions[id] = tap
    return true, id
end

local function ordered(value, defaults)
    local result, allowed = {}, {}
    for _, id in ipairs(defaults) do allowed[id] = true end
    for _, id in ipairs(type(value) == "table" and value or {}) do
        if allowed[id] then result[#result + 1], allowed[id] = id, nil end
    end
    for _, id in ipairs(defaults) do
        if allowed[id] then result[#result + 1] = id end
    end
    return result
end

function M.config(raw, legacy)
    local result = { version = 1, order = copy(M.block_order), stats_order = copy(M.stat_order),
        hidden = {}, modules = {}, tap_actions = {}, stat_sources = {}, sources = {
            want = legacy and { kind = "bookorbit" } or { kind = "native", id = "tbr" },
            new = { kind = "native", id = "new_books" },
        }, goal = "auto", cover_row_count = 4, cover_row_caption = "percent" }
    if raw == nil then return result end
    if type(raw) ~= "table" or (raw.version ~= 1 and raw.version ~= 2 and raw.version ~= 3 and raw.version ~= 4) then
        -- A downgrade must not silently replace a newer configuration.
        result.unsupported = true
        for _, card in ipairs(M.heading_cards) do result.hidden[card.key] = true end
        return result
    end
    local defaults, seen, slots = copy(M.block_order), {}, {}
    local extra_count = 0
    for _, entry in ipairs(type(raw.modules) == "table" and raw.modules or {}) do
        local id = type(entry) == "table" and M.moduleId(entry.kind, entry.ref)
        local slot = id and native_slots[entry.slot] and not slots[entry.slot] and entry.slot
        if id and not seen[id] and (slot or extra_count < M.module_limit) then
            seen[id] = true
            result.modules[#result.modules + 1] = { id = id, kind = entry.kind, ref = entry.ref,
                label = type(entry.label) == "string" and #entry.label <= 512 and M.normalizeHeading(entry.label) or nil,
                width = entry.width == 1 and 1 or 2,
                size = (entry.size == "tall" or entry.size == "page") and entry.size or "normal" }
            if entry.kind == "bookorbit" then
                local added = result.modules[#result.modules]
                added.source = M.bookOrbitSource(entry.source)
                added.view = entry.view == "carousel" and "carousel" or "row"
            end
            if slot then
                result.modules[#result.modules].slot = slot
                slots[slot] = true
            else
                extra_count = extra_count + 1
                defaults[#defaults + 1] = id
            end
            result.hidden[id] = type(raw.hidden) == "table" and raw.hidden[id] == true or nil
        end
    end
    -- Older OrbitUI builds fail closed rather than silently discarding cards.
    result.version = (#result.modules > 0 or raw.version == 2) and 2 or 1
    for _, entry in ipairs(result.modules) do
        if entry.kind == "bookorbit" then result.version = 3 end
    end
    if raw.version == 3 then result.version = 3 end
    if next(slots) or raw.version == 4 then result.version = 4 end
    result.order = ordered(raw.order, defaults)
    result.stats_order = ordered(raw.stats_order, M.stat_order)
    if type(raw.stat_sources) == "table" then
        for _, key in ipairs(M.stat_order) do
            if key ~= "pages_today" and raw.stat_sources[key] == "bookorbit" then result.stat_sources[key] = "bookorbit" end
        end
    end
    if type(raw.tap_actions) == "table" then
        local function keep(id)
            local action = raw.tap_actions[id]
            if action == false or M.moduleId("action", action) then result.tap_actions[id] = action end
        end
        for _, card in ipairs(M.heading_cards) do keep(card.key) end
        for _, entry in ipairs(result.modules) do keep(entry.id) end
    end
    for _, card in ipairs(M.heading_cards) do
        result.hidden[card.key] = type(raw.hidden) == "table" and raw.hidden[card.key] == true or nil
    end
    for _, key in ipairs({ "want", "new" }) do
        if type(raw.sources) == "table" and raw.sources[key] ~= nil then
            result.sources[key] = type(raw.sources[key]) == "table" and copy(raw.sources[key])
                or { kind = "unavailable" }
        end
    end
    if raw.goal == "local" or raw.goal == "hardcover" or raw.goal == "bookorbit" then result.goal = raw.goal end
    if raw.ongoing_style == "focus" or raw.ongoing_style == "fan" then result.ongoing_style = raw.ongoing_style end
    local count = raw.cover_row_count
    if type(count) == "number" and count >= 1 and count <= M.cover_row_max and count == math.floor(count) then
        result.cover_row_count = count
    end
    if raw.cover_row_caption == "title" then result.cover_row_caption = "title" end
    return result
end

function M.visible(config, key)
    local entry = config and M.slotModule(config, key)
    return not config or not config.hidden[entry and entry.id or key]
end

function M.nativeVisible(config, key)
    return not config.hidden[key] and not M.slotModule(config, key)
end

function M.sourceKey(source)
    if source.kind == "shelf" then
        local ref = source.ref or {}
        return "shelf:" .. tostring(ref.profile) .. ":" .. tostring(ref.chip)
    end
    return tostring(source.kind) .. ":" .. tostring(source.id) .. ":" .. tostring(source.coll)
end

local function entryId(entry)
    return type(entry) == "table" and entry.id or entry
end

function M.contains(layout)
    for _, page in ipairs(layout.pages or {}) do
        for _, entry in ipairs(page.modules or {}) do
            if entryId(entry) == M.id then return true end
        end
    end
    return false
end

function M.withPage(layout, enabled)
    local result = copy(layout)
    result.pages = result.pages or {}
    local max_id = 0
    for _, page in ipairs(result.pages) do
        max_id = math.max(max_id, tonumber(page.id) or 0)
    end
    if enabled then
        if M.contains(result) then return result end
        table.insert(result.pages, 1, {
            id = max_id + 1, modules = { M.id }, orbitui_dashboard_page = true,
        })
    else
        for pi = #result.pages, 1, -1 do
            local page = result.pages[pi]
            for i = #(page.modules or {}), 1, -1 do
                if entryId(page.modules[i]) == M.id then table.remove(page.modules, i) end
            end
            if page.orbitui_dashboard_page and #page.modules == 0 then
                table.remove(result.pages, pi)
            end
        end
        for _, page in ipairs(result.pages) do
            if not page.hidden then return result end
        end
        table.insert(result.pages, 1, { id = max_id + 1, modules = {} })
    end
    return result
end

function M.plan(w, h, config, page, layout)
    w, h = math.max(1, math.floor(w)), math.max(1, math.floor(h))
    local scale = math.min(w / 600, h / 730)
    local gap = math.max(2, math.floor(10 * scale))
    local pad = math.max(3, math.floor(12 * scale))
    local header = math.max(1, math.floor(52 * scale))
    local body_h = math.max(3, h - header - 3 * gap)
    local top_h = math.floor(body_h * 0.38)
    local mid_h = math.floor(body_h * 0.27)
    local bottom_h = body_h - top_h - mid_h
    local col = math.floor((w - gap) / 2)
    local right_w = w - col - gap
    local top_y, mid_y = header + gap, header + 2 * gap + top_h
    local bottom_y = mid_y + mid_h + gap
    local small_w = math.floor((right_w - gap) / 2)
    local small_h = math.floor((top_h - gap) / 2)
    local function rect(x, y, rw, rh) return { x = x, y = y, w = rw, h = rh } end
    local plan = {
        w = w, h = h, scale = scale, gap = gap, pad = pad, header_h = header,
        hero = rect(0, top_y, col, top_h),
        stats = {
            rect(col + gap, top_y, small_w, small_h),
            rect(col + 2 * gap + small_w, top_y, right_w - gap - small_w, small_h),
            rect(col + gap, top_y + small_h + gap, small_w, top_h - small_h - gap),
            rect(col + 2 * gap + small_w, top_y + small_h + gap,
                right_w - gap - small_w, top_h - small_h - gap),
        },
        ongoing = rect(0, mid_y, col, mid_h),
        goal = rect(col + gap, mid_y, right_w, mid_h),
        want = rect(0, bottom_y, col, bottom_h),
        new = rect(col + gap, bottom_y, right_w, bottom_h),
    }
    if not config then return plan end
    local cover_layout = M.isCoverLayout(layout) and not config.unsupported
    local cover_row = cover_layout and layout == "cover_row"
    plan.cover_row = cover_row
    local blocks, stats = {}, {}
    for _, id in ipairs(config.stats_order) do
        if M.visible(config, id) and M.statPlacement(cover_layout and layout, id) == "group" then
            stats[#stats + 1] = id
        end
    end
    local weight = { hero = 38, stats = #stats <= 2 and 19 or 38,
        ongoing = 27, goal = 27, want = 35, new = 35 }
    local extras = {}
    for _, entry in ipairs(config.modules or {}) do
        extras[entry.id] = entry
        weight[entry.id] = entry.size == "tall" and 55 or 35
    end
    for _, id in ipairs(config.order) do
        local fixed = cover_layout and (id == "hero" or id == "ongoing" or id == "goal" or id == "want" or id == "new"
            or id == "module:simpleui:orbitui_reading_silverfish")
        if not fixed and (id == "stats" and #stats > 0 or id ~= "stats" and M.visible(config, id)) then
            blocks[#blocks + 1] = id
        end
    end
    for _, id in ipairs(M.block_order) do plan[id] = nil end
    plan.stats, plan.cards = {}, {}
    if #blocks == 0 and not cover_layout then return plan end
    local rows, total, i = {}, 0, 1
    while i <= #blocks do
        local a, b = blocks[i], blocks[i + 1]
        local wide = extras[a] and (extras[a].width == 2 or extras[a].size == "page")
        if wide or b and extras[b] and (extras[b].width == 2 or extras[b].size == "page") then b = nil end
        local size = math.max(weight[a] or 35, b and weight[b] or 0)
        rows[#rows + 1] = { a, b, weight = size, own_page = extras[a] and extras[a].size == "page" }
        i = i + (b and 2 or 1)
    end
    -- At most three rows per page. Existing six-block layouts are unchanged.
    local pages, current = {}, {}
    if cover_layout then
        local want, new = M.visible(config, "want"), M.visible(config, "new")
        local reading = { weight = 17 }
        for _, id in ipairs(config.stats_order) do
            if M.statPlacement(layout, id) == "front" and (not M.slotModule(config, id) or M.visible(config, id)) then
                reading[#reading + 1] = id
            end
        end
        if M.visible(config, "goal") then reading[#reading + 1] = "goal" end
        local first = {}
        local hero = M.slotModule(config, "hero")
        if not hero or M.visible(config, "hero") then first[1] = { "ladder", weight = cover_row and 50 or 54 } end
        if not cover_row and #reading > 0 then first[#first + 1] = reading end
        if want or new then
            first[#first + 1] = { want and "want" or "new", want and new and "new" or nil,
                weight = cover_row and 33 or 29 }
        end
        if cover_row and #reading > 0 then first[#first + 1] = reading end
        if #first > 0 then pages[1] = first; plan.cover_front = true end
    end
    for _, row in ipairs(rows) do
        if #current == 3 or row.own_page and #current > 0 then
            pages[#pages + 1], current = current, {}
        end
        current[#current + 1] = row
        if row.own_page then pages[#pages + 1], current = current, {} end
    end
    if #current > 0 then pages[#pages + 1] = current end
    plan.pages = math.max(1, #pages)
    page = tonumber(page) or 1
    if page ~= page then page = 1 end
    plan.page = math.min(plan.pages, math.max(1, math.floor(page)))
    rows = pages[plan.page] or {}
    for _, row in ipairs(rows) do total = total + row.weight end
    if plan.pages > 1 then
        header = header + math.max(28, math.floor(38 * scale))
        plan.header_h = header
    end
    local available = h - header - #rows * gap
    local y = header + gap
    for index, row in ipairs(rows) do
        local rh = index == #rows and h - y or math.floor(available * row.weight / total)
        for side, id in ipairs(row) do
            local x = math.floor((w + gap) * (side - 1) / #row)
            local next_x = math.floor((w + gap) * side / #row)
            local r = rect(x, y, next_x - gap - x, rh)
            if id == "stats" then
                local sh = #stats <= 2 and rh or math.floor((rh - gap) / 2)
                for si, key in ipairs(stats) do
                    local left = si % 2 == 1
                    local sw = math.floor((r.w - gap) / 2)
                    local single = si == #stats and left
                    local sr = rect(r.x + (left and 0 or sw + gap), y + (si > 2 and sh + gap or 0),
                        single and r.w or (left and sw or r.w - sw - gap),
                        si > 2 and rh - sh - gap or sh)
                    plan.cards[key] = sr
                    for oi, original in ipairs(M.stat_order) do
                        if key == original then plan.stats[oi] = sr end
                    end
                end
            else plan[id], plan.cards[id] = r, r end
        end
        -- Reordered tall cards must not inherit a short row's font geometry.
        plan.scale = math.min(plan.scale, rh / (row.weight * 6))
        y = y + rh + gap
    end
    plan.cover_front = plan.cover_front and plan.page == 1
    for _, entry in ipairs(config.modules or {}) do
        local slot = entry.slot
        if slot then
            local key = slot == "hero" and plan.ladder and "ladder" or slot
            local area = plan.cards[key]
            if area then
                plan.cards[entry.id], plan.cards[key], plan[key] = area, nil, nil
                for i, stat in ipairs(M.stat_order) do
                    if stat == slot then plan.stats[i] = nil end
                end
            end
        end
    end
    plan.pad = math.max(3, math.floor(12 * plan.scale))
    return plan
end

function M.fraction(value)
    local n = tonumber(value) or 0
    if n ~= n then return 0 end
    return math.max(0, math.min(1, n))
end

function M.isOngoing(data, include_just_opened)
    local pct = M.fraction(data.percent)
    return (pct > 0 or include_just_opened == true) and pct < 1
        and data.status ~= "complete" and data.status ~= "finished" and data.status ~= "abandoned"
end

function M.ongoing(current, paths, read, limit)
    local result, seen = {}, { [current or ""] = true }
    if limit == 0 then return result end
    for _, fp in ipairs(paths or {}) do
        if type(fp) == "string" and not seen[fp] then
            seen[fp] = true
            local data = read(fp)
            if M.isOngoing(data) then
                result[#result + 1] = { file = fp, data = data }
                if #result >= limit then break end
            end
        end
    end
    return result
end

function M.duration(seconds, spaced)
    local minutes = math.max(0, math.floor((tonumber(seconds) or 0) / 60))
    if minutes < 60 then return tostring(minutes) .. (spaced and " min" or "m") end
    return string.format(spaced and "%d h %02d min" or "%dh %02dm", math.floor(minutes / 60), minutes % 60)
end

-- Forecasts are estimates from this book's recent recorded reading, never
-- another status store. Complete calendar days avoid a partial-today bias.
function M.forecastWindow(now)
    local t = os.date("*t", now)
    return os.time{ year = t.year, month = t.month, day = t.day - 14, hour = 0 },
        os.time{ year = t.year, month = t.month, day = t.day, hour = 0 }
end

function M.finishForecast(data, events, now)
    local function finite(v) return type(v) == "number" and v == v and v > -math.huge and v < math.huge end
    if type(data) ~= "table" or not finite(data.percent) or data.percent < 0 or data.percent > 1 then
        return { phase = "missing" }
    end
    if data.percent == 1 or data.status == "complete" or data.status == "finished" then return { phase = "finished" } end
    if data.status == "abandoned" then return { phase = "onhold" } end
    if data.percent == 0 then return { phase = "unstarted" } end
    if not finite(data.pages) or data.pages < 1 or data.pages > 1000000 or data.pages % 1 ~= 0 then return { phase = "missing" } end
    if type(events) ~= "table" or #events > 4096 then return { phase = "limited" } end
    local since, until_time = M.forecastWindow(now)
    local pages, days, seconds, active = {}, {}, 0, 0
    for _, e in ipairs(events) do
        if finite(e.start_time) and e.start_time >= since and e.start_time < until_time
                and finite(e.duration) and e.duration > 0 and finite(e.total_pages)
                and e.total_pages >= 1 and e.total_pages <= 1000000 and e.total_pages % 1 == 0
                and finite(e.page) and e.page >= 1 and e.page <= e.total_pages and e.page % 1 == 0 then
            local duration = math.min(120, e.duration)
            local date = os.date("%Y-%m-%d", e.start_time)
            if not days[date] then days[date] = true; active = active + 1 end
            seconds = seconds + duration
            -- Raw page_stat_data has different pagination histories. Only
            -- use matching page counts for page speed, not mixed units or
            -- the potentially expanding native page_stat view.
            if e.total_pages == data.pages then pages[e.page] = math.min(120, (pages[e.page] or 0) + duration) end
        end
    end
    local count, capped = 0, 0
    for _, duration in pairs(pages) do count, capped = count + 1, capped + duration end
    local result = { phase = "insufficient", active_days = active, sample_pages = count, daily_secs = seconds / 14 }
    if count < 10 or capped < 300 then return result end
    result.remaining_secs = math.ceil(capped / count * data.pages * (1 - data.percent))
    if active < 3 or seconds < 300 then return result end
    local remaining_days = math.max(1, math.ceil(result.remaining_secs / result.daily_secs))
    if remaining_days > 365 then result.phase = "distant"; return result end
    local t = os.date("*t", now)
    result.date = os.date("%Y-%m-%d", os.time{ year = t.year, month = t.month, day = t.day + remaining_days, hour = 12 })
    result.days, result.phase = remaining_days, "ready"
    return result
end

function M.greeting(hour)
    if hour < 5 or hour >= 18 then return "Good evening" end
    if hour < 12 then return "Good morning" end
    return "Good afternoon"
end

return M
