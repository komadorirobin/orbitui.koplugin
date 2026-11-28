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

return M
