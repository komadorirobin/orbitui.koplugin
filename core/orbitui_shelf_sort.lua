-- Bookcase-only ordering. Compare whole series/folder blocks before pagination,
-- using native keys so article handling, author names and natural order agree.
local M = {}
local alphabetical = {
    title = true, author_surname = true, author_name = true,
    series_name = true, series_combined = true, series_or_title = true,
}
local series_keys = { series_name = true, series_combined = true, series_or_title = true }

local function text(value)
    if type(value) ~= "string" then return nil end
    value = value:match("^%s*(.-)%s*$")
    return value ~= "" and value or nil
end

local function series(book)
    return text(book.series_name) or text(book.series)
end

local function title(book)
    return text(book.title) or (book.doc_props and text(book.doc_props.display_title))
        or text(book.filename) or text(book.name)
        or (book.filepath and book.filepath:match("([^/]+)$"))
end

function M.enabled(priority)
    return not not (priority and priority[1] and alphabetical[priority[1].key])
end

local function blockPriority(priority)
    local out = {}
    for _, level in ipairs(priority) do
        out[#out + 1] = { key = series_keys[level.key] and "title" or level.key,
            reverse = level.reverse }
    end
    return out
end

local function copyRecord(record)
    local out = {}
    for k, v in pairs(record) do
        -- A proxy has a different title/author identity: never reuse the
        -- native memoized sort keys from its representative volume.
        if type(k) ~= "string" or k:sub(1, 1) ~= "_" then out[k] = v end
    end
    return out
end

local function volumeComparator(engine)
    return engine.chainedComparator({ { key = "series_index" }, { key = "filename" } })
end

local function proxy(members, name, identity, grouped)
    local first = members[1] or {}
    local p = copyRecord(first)
    p.title = name or title(first)
    if name then p.title_sort = nil end
    p.filename = identity or p.filename
    p.series_name, p.series, p.series_num, p.series_index = nil, nil, nil, nil
    if grouped then
        p.author, p.authors, p.author_sort = nil, nil, nil
        p.author_surname, p.author_name = nil, nil
        p.books, p.books_meta = nil, members
    end
    return p
end

local function blockComparator(priority, engine)
    local cmp = engine.chainedComparator(blockPriority(priority))
    return function(a, b)
        if cmp(a.key, b.key) then return true end
        if cmp(b.key, a.key) then return false end
        if a.section and a.section ~= b.section then return a.section < b.section end
        return a.index < b.index
    end
end

local function sortBlocks(blocks, priority, engine)
    table.sort(blocks, blockComparator(priority, engine))
end

local function folderKey(items)
    local members, common, conflicting = {}, nil, false
    for i, entry in ipairs(items) do
        members[i] = entry.rec
        local name = series(entry.rec)
        if name then
            if common and common ~= name then conflicting = true end
            common = common or name
        end
    end
    local section = items[1].section
    local name = not conflicting and common or nil
    -- A folder without usable series metadata keeps its existing block;
    -- its first volume supplies the title, not the arbitrary folder name.
    local key = proxy(members, name,
        section.label and section.path or members[1].filepath,
        section.label ~= nil or #members > 1)
    key.title = key.title or section.label
    return key
end

-- A validated walk has the same sections and file facts. Rebuild only
-- sections touched by the delta. Loose books share a section because an
-- edit can move a book between two series or create a new group.
function M.patchFolderEntries(rows, dirty, priority, resolve)
    if not M.enabled(priority) then return end
    local changed, affected = {}, false
    for _, row in ipairs(rows) do
        if not row.sort_record or not row.section.order_index then return end
        local fp = row.rec.filepath
        if dirty[fp] then
            local rec = resolve(row)
            if not rec or rec.filepath ~= fp then return end
            local section = row.section
            changed[section] = changed[section] or {}
            changed[section][fp] = rec
            affected = true
        end
    end
    if not affected then return rows end

    local engine = require("lib/bookshelf_sort_engine")
    local kept, updates = {}, {}
    local function append(blocks, row)
        local last = blocks[#blocks]
        if not last or last.key ~= row.sort_record then
            last = { key = row.sort_record, entries = {}, index = #blocks + 1,
                section = row.section.order_index }
            blocks[#blocks + 1] = last
        end
        last.entries[#last.entries + 1] = row
    end
    for _, row in ipairs(rows) do
        local map = changed[row.section]
        if map then
            local fp = row.rec.filepath
            map[fp] = map[fp] or row.rec
        else
            append(kept, row)
        end
    end
    for section, map in pairs(changed) do
        local records, entries = {}, {}
        for i, fp in ipairs(section.fps) do
            if not map[fp] then return end
            records[i] = map[fp]
        end
        engine.sort(records, priority)
        for i, rec in ipairs(records) do entries[i] = { rec = rec, section = section } end
        for _, row in ipairs(M.folderEntries(entries, priority)) do append(updates, row) end
    end
    -- Unaffected blocks already stand in order. Locate each insertion
    -- without running the text comparator on pairs of unchanged series.
    local less = blockComparator(priority, engine)
    table.sort(updates, less)
    local out, cursor = {}, 1
    local function emit(block)
        for _, row in ipairs(block.entries) do out[#out + 1] = row end
    end
    for _, block in ipairs(updates) do
        local low, high = cursor, #kept + 1
        while low < high do
            local mid = math.floor((low + high) / 2)
            if less(kept[mid], block) then low = mid + 1 else high = mid end
        end
        for i = cursor, low - 1 do emit(kept[i]) end
        cursor = low
        emit(block)
    end
    for i = cursor, #kept do emit(kept[i]) end
    if #out == #rows then return out end
end

function M.cachedFolderEntries(batches, priority, key, build)
    local count = 0
    for _, batch in ipairs(batches) do count = count + #batch.records end
    if count < 64 or count > 6000 then return build() end
    local entries = {}
    for _, batch in ipairs(batches) do
        for _, rec in ipairs(batch.records) do
            entries[#entries + 1] = { rec = rec, section = batch.section }
        end
    end
    local state = require("core/orbitui_folder_order").prepare(entries, key)
    if not state then return build() end
    local ordered = state:restore(entries, M.enabled(priority) and folderKey)
    if ordered then return ordered end
    ordered = build()
    state:remember(ordered)
    return ordered
end

function M.folderEntries(entries, priority)
    if not M.enabled(priority) then return entries end
    local engine = require("lib/bookshelf_sort_engine")
    local blocks, folders, loose_series = {}, {}, {}
    for _, entry in ipairs(entries) do
        local section, name = entry.section, series(entry.rec)
        local block
        if section.label then
            block = folders[section]
        elseif name then
            local by_name = loose_series[section]
            block = by_name and by_name[name]
        end
        if not block then
            block = { entries = {}, index = #blocks + 1 }
            blocks[#blocks + 1] = block
            if section.label then
                folders[section] = block
            elseif name then
                loose_series[section] = loose_series[section] or {}
                loose_series[section][name] = block
            end
        end
        block.entries[#block.entries + 1] = entry
    end
    local volume_cmp = volumeComparator(engine)
    for _, block in ipairs(blocks) do
        local items = block.entries
        table.sort(items, function(a, b) return volume_cmp(a.rec, b.rec) end)
        block.key = folderKey(items)
    end
    sortBlocks(blocks, priority, engine)
    local out = {}
    for _, block in ipairs(blocks) do
        for _, entry in ipairs(block.entries) do
            out[#out + 1] = { rec = entry.rec, section = entry.section, sort_record = block.key }
        end
    end
    return out
end

-- Series-source shapes are sorted before their visible window is hydrated.
-- Return separate keys rather than mutating the shared cached shapes.
function M.seriesShapes(shapes, priority)
    if not M.enabled(priority) then return nil end
    local engine = require("lib/bookshelf_sort_engine")
    local blocks, keys = {}, {}
    local volume_cmp = volumeComparator(engine)
    for i, shape in ipairs(shapes) do
        local members = {}
        for j, book in ipairs(shape.books_meta or shape.books or {}) do members[j] = book end
        table.sort(members, volume_cmp)
        local key
        if shape.standalone then
            key = proxy({ shape }, series(shape), shape.filepath, false)
        else
            key = proxy(members, series(shape), shape.series_name, true)
        end
        -- Preserve native group statistics for explicit secondary priorities.
        for _, field in ipairs({ "latest", "latest_added", "avg_rating", "total_pages", "book_count" }) do
            key[field] = shape[field]
        end
        key.filepaths = shape.filepaths
        blocks[i] = { key = key, shape = shape, index = i }
        keys[shape] = key
    end
    sortBlocks(blocks, priority, engine)
    for i, block in ipairs(blocks) do shapes[i] = block.shape end
    return keys
end

-- Only the repository's immutable, cover-free group shapes may enter here.
-- Scope identity is the native group-array identity; the filtered input order
-- is compared too, so a different filter/participation rule never reuses it.
-- Keep four orders / 8,192 member slots at most, not hydrated books or pixels.
function M.seriesOrderCache()
    local entries, slots = {}, 0
    local generation, signature
    local static = { title = true, author_surname = true, author_name = true,
        series_name = true, series_combined = true, series_or_title = true,
        filename = true, series_index = true, book_count = true,
        date_added = true, last_opened = true }
    return function(shapes, priority, token, data_gen)
        if not M.enabled(priority) then return nil end
        local engine = require("lib/bookshelf_sort_engine")
        local sig = engine.keySignature and engine.keySignature()
        if type(token) ~= "table" or data_gen == nil or sig == nil then
            return M.seriesShapes(shapes, priority)
        end
        -- Store.generation also changes for every saved cursor/page. Only the
        -- actual key settings belong here; priority and shape identity cover
        -- sort levels, participation, metadata sources and profile changes.
        if generation ~= data_gen or signature ~= sig then
            entries, slots = {}, 0
            generation, signature = data_gen, sig
        end
        local parts = {}
        for _, level in ipairs(priority) do
            -- Dynamic/third-party comparators retain their original path.
            if not static[level.key] then return M.seriesShapes(shapes, priority) end
            parts[#parts + 1] = level.key .. (level.reverse and ":R" or ":F")
        end
        local order, now = table.concat(parts, "|"), os.time()
        for i = #entries, 1, -1 do
            local hit = entries[i]
            if now < hit.at or now - hit.at >= 30 then
                slots = slots - hit.slots; table.remove(entries, i)
            elseif hit.token[1] == token and hit.order == order and #hit.input == #shapes then
                local same = true
                for j, shape in ipairs(shapes) do
                    if hit.input[j] ~= shape then same = false; break end
                end
                if same then
                    table.remove(entries, i); entries[#entries + 1] = hit
                    local keys = {}
                    for j, shape in ipairs(hit.sorted) do
                        shapes[j] = shape
                        -- The caller owns its key records, not our cache's.
                        keys[shape] = copyRecord(hit.keys[shape])
                    end
                    return keys
                end
            end
        end
        local input, cost = {}, 0
        for i, shape in ipairs(shapes) do
            input[i] = shape
            cost = cost + math.max(1, #(shape.books_meta or shape.books or {}))
        end
        local keys = M.seriesShapes(shapes, priority) -- exceptions/failed work are never cached
        if cost > 8192 or #shapes > 1024 then return keys end
        while #entries > 0 and (#entries >= 4 or slots + cost > 8192) do
            slots = slots - entries[1].slots; table.remove(entries, 1)
        end
        local sorted, owned = {}, {}
        for i, shape in ipairs(shapes) do
            sorted[i], owned[shape] = shape, copyRecord(keys[shape])
        end
        entries[#entries + 1] = { token = setmetatable({ token }, { __mode = "v" }), order = order, input = input,
            sorted = sorted, keys = owned, at = now, slots = cost }
        slots = slots + cost
        return keys
    end
end

function M.sortKeyValue(native, item, key)
    local record = item and item._orbitui_shelf_sort
    if record then return native(record, series_keys[key] and "title" or key) end
    return native(item, key)
end

-- Navigation only: never sort, fold Å/Ä/Ö into A/O, or hydrate a book here.
function M.alphabetLetters(reverse)
    local letters = { "#" }
    for byte = 65, 90 do letters[#letters + 1] = string.char(byte) end
    for _, letter in ipairs{ "Å", "Ä", "Ö" } do letters[#letters + 1] = letter end
    if reverse then
        local out = {}; for i = #letters, 1, -1 do out[#out + 1] = letters[i] end
        return out
    end
    return letters
end
local letter_folds = {}
for letter, variants in pairs{ A = "àáâãÀÁÂÃæÆ", E = "èéêëÈÉÊË", I = "ìíîïÌÍÎÏ",
        O = "òóôõøÒÓÔÕØœŒ", U = "ùúûüÙÚÛÜ", Y = "ýÿÝŸ", C = "çÇ", N = "ñÑ", S = "ß" } do
    for char in variants:gmatch("[\194-\244][\128-\191]*") do letter_folds[char] = letter end
end
function M.alphabetBucket(value)
    if type(value) ~= "string" then return "#" end
    local char = value:match("^%s*([%z\1-\127\194-\244][\128-\191]*)")
    if char == "å" or char == "Å" then return "Å" end
    if char == "ä" or char == "Ä" then return "Ä" end
    if char == "ö" or char == "Ö" then return "Ö" end
    if char and char:match("^[A-Za-z]$") then return char:upper() end
    return letter_folds[char] or "#"
end
function M.alphabetAt(y, rect, letters)
    if not tonumber(y) or not rect or not rect.h or rect.h <= 0 or #letters == 0 then return end
    local index = math.max(1, math.min(#letters, math.floor((y - rect.y) * #letters / rect.h) + 1))
    return letters[index]
end
function M.alphabetTarget(items, key, letter, sort_key)
    for i, item in ipairs(items) do
        if not item.shelf_module and not item.shelf_slot and not item.blank
                and M.alphabetBucket(sort_key(item._series_sort_book or item, key)) == letter then return i end
    end
end

return M
