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

-- The native scaled-cover cache owns the actual pixels and their invalidation.
-- Persist at most one screen per profile, using walk positions and digests.
-- Never open a file from a saved hint or fall back to a document decode.
local function coverKey(row)
    return require("ffi/sha2").sha256(table.concat({
        row.fp, tostring(row.size), tostring(row.mtime) }, "\0"))
end

local function coverStore(profile)
    local file = require("lib/bookshelf_paths").cacheFile("orbitui-visible-" .. profile .. "-v1.json")
    return file, require("rapidjson"), require("orbitui_bootstrap")
end

local function pageKey(widget)
    local c = widget._spine_fetch_cache
    if not c or not c.key or not c.items_sig or c.paged or widget._spine_fetch_live == false
            or #(widget._drilldown_path or {}) > 0 then return end
    return require("ffi/sha2").sha256(table.concat({
        c.key, widget.width, widget.height, c.items_sig }, "\0"))
end

function M.restorePage(widget, items)
    local profile = widget.profile_key
    if (profile ~= "comics" and profile ~= "prose") or widget._restore_profile_page ~= profile
            or widget._cursor ~= 1 or widget._preview_book then return end
    local state = read(coverStore(profile))
    local cursor = state.cursor
    if type(cursor) == "number" and cursor > 1 and cursor <= #items and cursor == math.floor(cursor)
            and state.key and state.key == pageKey(widget) then
        widget._cursor = cursor
    end
end

function M.saveCovers(profile, wanted, repo, widget)
    local file, json, boot = coverStore(profile)
    local hints = {}
    repo.visitCoverHints(wanted, function(index, row)
        if #hints < 16 then hints[#hints + 1] = { index, coverKey(row) } end
    end)
    local key = widget and pageKey(widget)
    local cursor = key and widget:_spineSkip() == 0 and widget._cursor or 1
    local data = json.encode({ hints = hints, key = key, cursor = cursor })
    if boot.read(file, 8192) ~= data then boot.atomicWrite(file, data) end
end

function M.noteVisible(widget, ui)
    local profile = widget.profile_key
    if profile ~= "comics" and profile ~= "prose" then return end
    local d, group = widget._shelf_dims, widget._inner_vgroup
    if not (group and d and d.shelf_top_idx and ui and ui.scheduleIn) then return end
    local first = group[d.shelf_top_idx]
    if not first or #(widget._drilldown_path or {}) > 0 then return end
    first._hint_id = first._hint_id or {}
    local token = first._hint_id
    if token == widget._last_hint_id or token == widget._pending_hint_id then return end
    widget._pending_hint_id = token
    -- Do not retain the widget tree after a page change.
    local function remember()
        if widget._pending_hint_id ~= token then return end
        widget._pending_hint_id = nil
        local d, group = widget._shelf_dims, widget._inner_vgroup
        local current = group and d and group[d.shelf_top_idx]
        if widget._closed or widget.profile_key ~= profile or not current or current._hint_id ~= token
                or #(widget._drilldown_path or {}) > 0 then return end
        widget._last_hint_id = token
        local wanted = {}
        for i = 1, d.n_shelves or 1 do
            local row = group[d.shelf_top_idx + 2 * (i - 1)]
            for _, tile in pairs(row and row._boxes_by_fp or {}) do
                local book = tile.art_book or tile.book.first_book
                if book and book.filepath then wanted[book.filepath] = true end
            end
            for _, tile in pairs(row and row._slots_by_fp or {}) do
                local book = tile.art_book or tile.book
                if book and book._series_box then book = book.first_book end
                if book and book.filepath and not book.is_remote then wanted[book.filepath] = true end
            end
        end
        if next(wanted) then M.saveCovers(profile, wanted, require("lib/bookshelf_book_repository"), widget) end
    end
    ui:scheduleIn(.45, function() pcall(remember) end)
end

function M.warmCovers(walk, work)
    if not work.hints then
        work.hints = {}
        work.loaded_paths = {}
        for _, name in ipairs({ "comics", "prose" }) do
            local ok, hints = pcall(function() return read(coverStore(name)).hints end)
            if ok and type(hints) == "table" then
                for i = 1, math.min(16, #hints) do
                    local h = hints[i]
                    if type(h) == "table" and type(h[1]) == "number" and type(h[2]) == "string" then
                        work.hints[#work.hints + 1] = h
                    end
                end
            end
        end
    end
    for _, h in ipairs(work.hints) do
        local row = walk[h[1]]
        if (work.cover_count or 0) >= (work.slow and 2 or work.budget.covers) then return end
        if type(row) == "table" and type(row.fp) == "string" and not work.loaded_paths[row.fp]
                and row.fp:sub(1,1) == "/" and coverKey(row) == h[2] then
            work.loaded_paths[row.fp] = true
            work.cover_count = (work.cover_count or 0) + 1
            if require("lib/bookshelf_scaled_cover_cache"):has(row.fp) then
                M._mangaStats.covers = M._mangaStats.covers + 1
            end
            work.checkpoint()
        end
    end
end

M._mangaStats = { row_hits = 0, row_builds = 0, covers = 0 }

return M
