-- Persist only the permutation and block boundaries. Every returned row and
-- alphabet-jump key is rebuilt from this run's metadata, including overrides.
local M = {}
local layout = {}
layout.__index = layout

local function fingerprint(entries, key, json, digest)
    local parts = { key }
    local previous
    for i, entry in ipairs(entries) do
        local b, section = entry.rec, entry.section
        -- The native light-record fields read by the static comparators and
        -- folderKey. Explicit false keeps absent fields in their array slots.
        parts[i + 1] = json.encode({
            section ~= previous and section.path or false, section.label or false,
            b.filepath, b.filename or false, b.title or false, b.title_sort or false,
            b.author or false, b.authors or false, b.author_sort or false,
            b.series_name or false, b.series or false, b.series_num or false,
            b.series_index or false, b.date_added or false, b.size or false,
        })
        previous = section
    end
    return digest(table.concat(parts, "\n"))
end

local function read(file, json, boot)
    local raw = boot.read(file, 256 * 1024)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and type(data) == "table" then return data end
    end
    return {}
end

function M.prepare(entries, key)
    local ok, state = pcall(function()
        local json = require("rapidjson")
        local boot = require("orbitui_bootstrap")
        local file = require("lib/bookshelf_paths").cacheFile("orbitui-folder-order-v1.json")
        local digest = require("ffi/sha2").sha256
        local version = require("version")
        local signature = fingerprint(entries, version:getCurrentRevision() .. "/" .. key, json, digest)
        return setmetatable({ file = file, entries = entries, signature = signature,
            data = read(file, json, boot), json = json, boot = boot, digest = digest }, layout)
    end)
    return ok and state or nil
end

function layout:restore(entries, folderKey)
    for _, slot in ipairs(self.data) do
        if type(slot) == "table" and slot.signature == self.signature
                and type(slot.order) == "table" and #slot.order == #entries
                and slot.checksum == self.digest(self.json.encode(slot.order)) then
            local rows, seen, block = {}, {}, {}
            local function finish()
                if #block == 0 then return end
                local key = folderKey(block)
                for _, row in ipairs(block) do row.sort_record = key end
                block = {}
            end
            for i, pos in ipairs(slot.order) do
                if type(pos) ~= "number" or pos % 1 ~= 0 then return end
                if (folderKey and i == 1 and pos >= 0) or (not folderKey and pos < 0) then return end
                if pos < 0 then finish(); pos = -pos end
                local source = entries[pos]
                if not source or seen[pos] then return end
                seen[pos] = true
                local row = { rec = source.rec, section = source.section }
                rows[i] = row
                if folderKey then block[#block + 1] = row end
            end
            finish()
            return rows
        end
    end
end

function layout:remember(ordered)
    local index, order, last = {}, {}, nil
    for i, entry in ipairs(self.entries) do index[entry.rec] = i end
    for i, row in ipairs(ordered) do
        local pos = index[row.rec]
        if not pos then return end
        order[i] = row.sort_record == last and pos or -pos
        last = row.sort_record
    end
    local slot = { signature = self.signature, order = order, checksum = self.digest(self.json.encode(order)) }
    local function save()
        -- Other shelves can finish building while this write is queued.
        local current = read(self.file, self.json, self.boot)
        local slots = { slot }
        for _, entry in ipairs(current) do
            if type(entry) == "table" and entry.signature ~= slot.signature then
                slots[#slots + 1] = entry
                if #slots == 4 then break end
            end
        end
        self.boot.atomicWrite(self.file, self.json.encode(slots))
    end
    self.entries, self.data = nil, nil
    local ui = package.loaded["ui/uimanager"]
    if ui and ui.scheduleIn then ui:scheduleIn(.5, function() pcall(save) end)
    else pcall(save) end
end

-- Persist the result of the row-balancing pass, not widgets or book data.
-- Identical numeric inputs are interchangeable even after metadata changes:
-- live measurement and the ornament dealer still own the available space.
local pages, pending
local function pageStore()
    if pages then return pages end
    local json = require("rapidjson")
    local boot = require("orbitui_bootstrap")
    local file = require("lib/bookshelf_paths").cacheFile("orbitui-shelf-rows-v1.json")
    local digest = require("ffi/sha2").sha256
    local slots = {}
    local data = read(file, json, boot)
    for i = 1, math.min(48, #data) do
        local slot = data[i]
        if type(slot) == "table" and type(slot[1]) == "string" and type(slot[2]) == "table"
                and #slot[2] <= 8 and slot[3] == digest(slot[1] .. json.encode(slot[2])) then
            slots[#slots + 1] = slot
        end
    end
    pages = { slots = slots, json = json, file = file, boot = boot, digest = digest }
    return pages
end

local function rememberPage(store, key, rows)
    local ends = {}
    for i, row in ipairs(rows) do ends[i] = row.last end
    local slots = store.slots
    table.insert(slots, 1, { key, ends, store.digest(key .. store.json.encode(ends)) })
    slots[49] = nil
    local ui = package.loaded["ui/uimanager"]
    if pending or not (ui and ui.scheduleIn) then return end
    pending = true
    ui:scheduleIn(2, function()
        pending = nil
        pcall(function() store.boot.atomicWrite(store.file, store.json.encode(slots)) end)
    end)
end

local function lookup(layout, widths, space, gaps, count, n, opts)
    local store = pageStore()
    local avail = layout.availFn(space)
    local rules = opts.row_accept and opts.row_constraints
    local parts = { layout.RUN_BREAK_BOOKS, count, n, rules and 1 or 0 }
    for r = 0, n do
        parts[#parts + 1] = avail(r)
        if rules then parts[#parts + 1] = rules.ends[r] and 1 or 0 end
    end
    for i = 1, count do
        parts[#parts + 1] = widths[i]
        parts[#parts + 1] = gaps[i] or 0
        parts[#parts + 1] = opts.runs[i] or 0
        if rules then
            parts[#parts + 1] = rules.ordinary[i]
            parts[#parts + 1] = rules.authors[i]
        end
        parts[#parts + 1] = opts.lead and opts.lead[i] or 0
        parts[#parts + 1] = opts.no_break and opts.no_break[i] and 1 or 0
        parts[#parts + 1] = opts.fixed and opts.fixed[i] and 1 or 0
    end
    local key = store.digest(table.concat(parts, ","))
    for i, slot in ipairs(store.slots) do
        if slot[1] == key and #slot[2] == n and slot[2][n] == count then
            local rows, first = {}, 1
            for r, last in ipairs(slot[2]) do
                if type(last) ~= "number" or last % 1 ~= 0 or last < first or last > count then
                    table.remove(store.slots, i)
                    return store, key
                end
                if opts.row_accept and not opts.row_accept(r, first, last) then
                    table.remove(store.slots, i)
                    return store, key
                end
                rows[r], first = { first = first, last = last }, last + 1
            end
            return store, key, rows
        end
    end
    return store, key
end

function M.balance(widths, space, gaps, count, n, opts)
    local layout = require("lib/bookshelf_spine_layout")
    if (opts.row_accept and not opts.row_constraints) or count > 128 then
        return layout.balanceRows(widths, space, gaps, count, n, opts)
    end
    local ok, store, key, rows = pcall(lookup, layout, widths, space, gaps, count, n, opts)
    if ok and rows then
        M._mangaStats.row_hits = M._mangaStats.row_hits + 1
        return rows
    end
    rows = layout.balanceRows(widths, space, gaps, count, n, opts)
    if ok and rows then
        M._mangaStats.row_builds = M._mangaStats.row_builds + 1
        pcall(rememberPage, store, key, rows)
    end
    return rows
end

M._mangaStats = { row_hits = 0, row_builds = 0 }

return M
