local M = {}

local page_sources = { print = true, stable = true, calibre = true, filename = true }
local fixed_formats = { pdf = true, cbz = true, cbr = true, djvu = true }

local function positive(value)
    local n = tonumber(value)
    return n and n > 0 and n < math.huge and n or nil
end

function M.memberSpineWidth(member, auto_thick, opts)
    local Shelf = require("lib/bookshelf_spine_shelf")
    local Layout = require("lib/bookshelf_spine_layout")
    local pp, source = Shelf.cachedPageCount(member.filepath)
    local pages = page_sources[source] and positive(pp) or nil
    if not pages and page_sources[member._page_src] then
        pages = positive(member.page_count) or positive(member.pages)
    end
    -- Never turn a reflowable's reader-layout count into physical thickness.
    -- Fixed-layout page counts and explicit filename markers are comparable.
    local ext = (member.filepath or ""):match("%.([^./]+)$")
    if not pages and ext and fixed_formats[ext:lower()] then
        pages = positive(member.page_count) or positive(member.pages) or positive(pp)
    end
    if not pages and member.filepath then
        local Repo = require("lib/bookshelf_book_repository")
        if Repo.pageCountFromFilename then pages = positive(Repo.pageCountFromFilename(member.filepath)) end
    end
    local width = Layout.spineWidthDp(pages) * auto_thick
    local pct = tonumber(opts.thickness_pct)
    if pct and pct >= 40 and pct <= 300 then width = width * pct / 100 end
    return require("device").screen:scaleBySize(math.max(8, width))
end

function M.packSpines(widths, room)
    local spines, used = {}, 0
    for i, width in ipairs(widths) do
        if used + width > room then break end
        spines[#spines + 1] = { member = i, x = used, w = width }
        used = used + width
    end
    return spines, used
end

function M.geometry(boxes)
    boxes.memberSpineWidth = M.memberSpineWidth
    boxes.packSpines = M.packSpines
end

local function tip(self)
    local path = self._drilldown_path or {}
    return path[#path]
end

local function localPath(path)
    if type(path) ~= "string" or path:sub(1, 1) ~= "/" or path:find("://", 1, true) then return end
    path = path:gsub("/+", "/"):gsub("/+$", "")
    for part in path:gmatch("[^/]+") do if part == "." or part == ".." then return end end
    return path ~= "" and path or "/"
end

local function rootPrefix(root)
    root = localPath(root)
    return root and (root == "/" and root or root .. "/")
end

local function matchingFolder(filepath, prefix, name)
    filepath = localPath(filepath)
    if not filepath or not prefix or filepath:sub(1, #prefix) ~= prefix then return end
    -- Only directory components count. Return the original spelling of the folder.
    local start = #prefix + 1
    local slash = filepath:find("/", start, true)
    while slash do
        if filepath:sub(start, slash - 1):lower() == name then return filepath:sub(1, slash - 1) end
        start = slash + 1
        slash = filepath:find("/", start, true)
    end
end

function M.oneshotsPath(filepath, root, folder_name)
    return matchingFolder(filepath, rootPrefix(root), (folder_name or "Oneshots"):lower())
end

local function folderRoot(self)
    if not self.profile then return end
    local last = tip(self)
    if last and last.kind ~= "folder" then return end
    local chip = require("lib/bookshelf_profiles").chip(self.profile, self.chip)
    if chip and chip.kind == "folder" and chip.group_folder_name then
        return chip.path, chip.group_folder_name
    end
end

function M.folderBoxes(items, root, light_meta, folder_name)
    local Boxes = require("lib/bookshelf_series_boxes")
    local out, groups = {}, {}
    local prefix, name = rootPrefix(root), (folder_name or "Oneshots"):lower()
    for _, item in ipairs(items) do
        local folder = not item.is_remote and not item.books and matchingFolder(item.filepath, prefix, name)
        if folder then
            local group = groups[folder]
            if not group then
                group = { books = {}, original = item, at = #out + 1 }
                groups[folder], out[group.at] = group, group
            end
            group.books[#group.books + 1] = item
        else
            out[#out + 1] = item
        end
    end
    for path, group in pairs(groups) do
        local label = path:match("([^/]+)$")
        local box = Boxes.box(group.books, label, group.original, light_meta, { preserve_order = true })
        box.kind, box.path = "folder", path
        box._spine_single = false
        box.author, box.authors = nil, nil
        box._series_box_key = "folder\0" .. path
        out[group.at] = box
    end
    return out
end

local function nativeTab(self)
    -- Fixed profile chips can share IDs with unrelated native tabs.
    if self.profile then return nil end
    return require("lib/bookshelf_tab_model").getById(self.chip)
end

-- A number may have several local editions. A finished edition completes
-- the volume; otherwise prefer the edition already being read.
function M.readingMap(members, statusFor, exists)
    local by_number, numbers = {}, {}
    for _, book in ipairs(members or {}) do
        local n, fp = tonumber(book.series_num), book.filepath
        if n and n >= 0 and n < math.huge and fp and not book.is_remote and exists(fp) then
            local status = statusFor(fp) or {}
            local rank = status.state == "read" and 2 or status.state == "reading" and 1 or 0
            local old = by_number[n]
            if not old then numbers[#numbers + 1] = n end
            if not old or rank > old.rank or rank == old.rank and fp < old.book.filepath then
                by_number[n] = { book = book, rank = rank }
            end
        end
    end
    if #numbers == 0 then return end
    table.sort(numbers)
    local first, last, next_book, missing
    local ranges, expected = {}, numbers[1] < 1 and numbers[1] or 1
    local function finishRange()
        if first then
            ranges[#ranges + 1] = first == last and tostring(first) or string.format("%g–%g", first, last)
            first = nil
        end
    end
    for _, n in ipairs(numbers) do
        local v = by_number[n]
        if not next_book then
            if n > expected and not missing then missing = expected end
            if v.rank ~= 2 then next_book = v.book end
            expected = math.floor(n) + 1
        end
        if v.rank == 2 then
            if not last or n ~= last + 1 then finishRange() end
            first, last = first or n, n
        else finishRange() end
    end
    finishRange()
    return { read = table.concat(ranges, ", "), book = next_book, missing = missing }
end

local function seriesAction(self, box)
    local Repo = require("lib/bookshelf_book_repository")
    local fs = require("libs/libkoreader-lfs")
    local function exists(fp) return fs.attributes(fp, "mode") == "file" end
    local gen = Repo.dataGeneration()
    local memo = self._orbitui_box_map
    if not memo or memo.box ~= box or memo.gen ~= gen then
        memo = { box = box, gen = gen }
        self._orbitui_box_map = memo
        if #box.books <= 8 then
            memo.value = M.readingMap(box.books, Repo.getReadingStatus, exists)
        else
            -- Long manga runs should paint first. Limit each cold metadata
            -- pass and abandon it when the reader leaves or edits the box.
            local ui, time = require("ui/uimanager"), require("ui/time")
            local started
            local work = coroutine.create(function()
                return M.readingMap(box.books, Repo.getReadingStatus, function(fp)
                    if time.to_us(time.since(started)) >= 6000 then coroutine.yield() end
                    return exists(fp)
                end)
            end)
            local function step()
                if self._closed or self._orbitui_box_map ~= memo or not tip(self) or tip(self).payload ~= box
                        or Repo.dataGeneration() ~= gen then return end
                if ui:getTopmostVisibleWidget() ~= self then
                    self._orbitui_box_map = nil
                    return
                end
                started = time.now()
                local ok, result = coroutine.resume(work)
                if not ok then require("logger").warn("OrbitUI series reading map:", result); return end
                if coroutine.status(work) ~= "dead" then ui:scheduleIn(.02, step); return end
                memo.value = result
                if result then self:_rebuild(); ui:setDirty(self, "ui") end
            end
            ui:scheduleIn(.05, step)
        end
    end
    local map = memo.value
    if not map then return end
    local _ = require("core/orbitui_i18n")
    local read = map.read ~= "" and string.format(_("Read volumes %s"), map.read) or nil
    local book = map.book
    local gap = map.missing and string.format(_("Volume %g is missing locally"), map.missing)
    local action = book and string.format(map.missing and _("View volume %g") or _("Read volume %g"), tonumber(book.series_num))
    return { info = gap or read, label = action or gap or _("All local volumes read"), tap = function()
        if self._closed or not tip(self) or tip(self).payload ~= box then return end
        if not book then
            require("core/orbitui_context").notify(table.concat({ read or "", gap or _("All local volumes read") }, "\n"))
        elseif not exists(book.filepath) then
            self._orbitui_box_map = nil
            require("core/orbitui_context").notify(_("This volume is no longer on the device."))
            self:_rebuild()
        elseif gap then self:_showBookDetail(book)
        else self:_openBook(book) end
    end }
end

-- A sorted folder block owns a stable books_meta array until any of its
-- members changes. Keep only the permutation, never a painted box or its
-- status. A subset, mixed section or rewritten record takes the native path.
local member_orders = setmetatable({}, { __mode = "k" })
local function folderSeries(books, title, first, light)
    local boxes = require("lib/bookshelf_series_boxes")
    local token = first._orbitui_shelf_sort and first._orbitui_shelf_sort.books_meta
    if not token or #token ~= #books then return boxes.box(books, title, first, light) end
    for i, b in ipairs(books) do
        local rec = token[i]
        if not b._orbitui_shelf_sort or b._orbitui_shelf_sort.books_meta ~= token
                or b.filepath ~= rec.filepath or b.title ~= rec.title or b.title_sort ~= rec.title_sort
                or b.filename ~= rec.filename or b.series_index ~= rec.series_index
                or b.series_num ~= rec.series_num then
            return boxes.box(books, title, first, light)
        end
    end
    -- These are already copies of the scoped light records, not file stubs.
    local order = member_orders[token]
    if order then
        local sorted = {}
        for i, pos in ipairs(order) do sorted[i] = books[pos] end
        return boxes.box(sorted, title, first, nil, { preserve_order = true })
    end
    local box = boxes.box(books, title, first)
    if box.books and #box.books == #books then
        local by_path = {}
        for i, b in ipairs(books) do by_path[b.filepath] = i end
        order = {}
        for i, b in ipairs(box.books) do order[i] = by_path[b.filepath] end
        member_orders[token] = order
    end
    return box
end

-- Only narrow the render pass. Pagination, jumps and the draft keep the
-- full list. Require a real successor and lookahead beyond the last row,
-- otherwise retry with the full native window (e.g. thin spines).
function M.visiblePlan(self, shelf, items, opts)
    local profile = self.profile and self.profile.key or self.profile_key
    if profile ~= "comics" or (opts.skip or 0) > 0 or opts.in_series
            or not positive(opts.row_h) or not positive(opts.n_rows) then
        return shelf.plan(items, opts)
    end
    opts.orbitui_balance = require("core/orbitui_folder_order").balance
    local limit = math.max(6, math.ceil(2 * opts.content_w / opts.row_h) * opts.n_rows + 2)
    if #items > limit then
        local spec = shelf.faceOutSpec(opts.face_out)
        if not (spec.recent and not opts.face_recent_set) and not (type(spec.flat) == "table" and next(spec.flat)) then
            local prefix, boxes = {}, 0
            for i = 1, limit do
                local item = items[i]
                if item.shelf_module or item._series_display_books or item.is_remote
                        or (item.books and not item._series_box) then break end
                prefix[i] = item
                if item._series_box then boxes = boxes + 1 end
            end
            if #prefix == limit and boxes >= limit / 2 then
                local plan = shelf.plan(prefix, opts)
                if plan.next_item and plan.next_item < limit then return plan end
            end
        end
    end
    return shelf.plan(items, opts)
end

function M.widget(widget)
    widget.planVisibleSpines = M.visiblePlan
    -- This profile chip owns only the top level. Once a box is tapped,
    -- Bookshelf handles the drill, page hydration and return as usual.
    local function smart(self)
        if not self.profile or not self._profileChip or tip(self) then return end
        local chip = self:_profileChip()
        return chip and chip.source and chip.source.kind == "orbitui_smart_manga" and chip.source
    end
    local fetch, empty = widget._fetchChipItems, widget._sourceEmptyText
    if fetch then widget._fetchChipItems = function(self, n, all)
        local source = smart(self)
        if source then return require("adapters/orbitui_series_activity").shelf(self, source, n, all) end
        return fetch(self, n, all)
    end end
    -- Bookshelf retains recent spine lists across chip switches. A placeholder
    -- from a cancelled scan must not look like a real empty shelf on return.
    local cachedFetch = widget._spineCachedFetch
    if cachedFetch then widget._spineCachedFetch = function(self, n)
        local items, hint = cachedFetch(self, n)
        local state = self._orbitui_activity
        if state and state.phase == "loading" and self._spine_fetch_cache and smart(self) then
            self._spine_fetch_cache.at = 0
        end
        return items, hint
    end end
    if empty then widget._sourceEmptyText = function(self, ...)
        if smart(self) then return require("adapters/orbitui_series_activity").shelfMessage(self) end
        return empty(self, ...)
    end end
    local refresh = widget._refreshLibrary
    if refresh then widget._refreshLibrary = function(self, ...)
        if smart(self) then
            require("adapters/orbitui_series_activity").resetShelf(self)
            return self:_redrawForSource()
        end
        return refresh(self, ...)
    end end
    local buildBar = widget._buildChipBar
    if buildBar then widget._buildChipBar = function(self, args)
        local entry = tip(self)
        if entry and entry.kind == "series" and entry.payload and entry.payload._series_box
                and args.breadcrumb_path and #args.breadcrumb_path > 0 then
            args.breadcrumb_path[#args.breadcrumb_path].reading_map = seriesAction(self, entry.payload)
        else self._orbitui_box_map = nil end
        return buildBar(self, args)
    end end
    local coverBoxes = widget._coverSeriesBoxes
    if coverBoxes then widget._coverSeriesBoxes = function(self)
        if require("adapters/orbitui_appearance").policy().boxes == "off" then return false end
        return coverBoxes(self)
    end end
    -- Presets change policy, never the saved per-shelf choices or box design.
    widget._seriesBoxesEnabled = function(self)
        local last, tab = tip(self), nativeTab(self)
        local policy = require("adapters/orbitui_appearance").policy().boxes
        if policy == "off" then return false end
        local nested = last and last.kind == "series" and last.payload
            and last.payload.sub_series and not last.whole
        if not nested and policy == "native" then
            local saved = self.profile and require("lib/bookshelf_profiles").shelfSettings(self.profile, self.chip) or tab
            if not (saved and saved.series_boxes) then return false end
        end
        local root, folder_name = folderRoot(self)
        local folder = last and last.kind == "folder" and last.payload and localPath(last.payload.path)
        return self:_isSpineMode()
            and not (folder and root and M.oneshotsPath(folder .. "/_", root, folder_name))
            and not (tab and tab.source and tab.source.kind == "single_series")
            and not (last and ((last.kind == "series" and not nested) or last.kind == "search"
                or last.kind == "opds_nav"))
            and not (self._opdsEffectiveTab and self:_opdsEffectiveTab())
    end
    widget._prepareSpineItems = function(self, items, total)
        if not self:_seriesBoxesEnabled() or (total and total > #items) then return items end
        local light_meta = require("lib/bookshelf_book_repository").lightMetaFor
        local root, folder_name = folderRoot(self)
        if root then items = M.folderBoxes(items, root, light_meta, folder_name) end
        local boxes = require("lib/bookshelf_series_boxes")
        local out = boxes.prepare(items, light_meta, {
            box_paged = not tip(self),
            group_box = self.profile and self.profile.key == "comics" and folderSeries or nil,
            include_singletons = require("adapters/orbitui_appearance").policy().boxes == "all",
        })
        local last = tip(self)
        if last and last.payload and last.payload.sub_series then
            boxes.nestedNames(out, last.payload.series_name)
        end
        return out
    end
    widget.spineShowSectionBadges = function(self)
        local last = tip(self)
        if last then return last.kind ~= "series" end
        local tab = nativeTab(self)
        return not (tab and tab.source and tab.source.kind == "single_series")
    end
    local scan = widget._jumpScanList
    widget._jumpScanList = function(self)
        local items, key, via = scan(self)
        if items then items = self:_prepareSpineItems(items, #items) end
        return items, key, via
    end

    -- Read the old identifiers-only scope without rewriting stored settings.
    -- Write both spellings so a rollback to the preserved design stays scoped.
    local serialize, restore = widget._serializeDrillPath, widget._restoreDrillPath
    widget._serializeDrillPath = function(self)
        local saved = serialize(self)
        for _, entry in ipairs(saved) do
            if entry.kind == "series" and type(entry.series_box_files) == "table" then
                entry.orbitui_series_files = entry.series_box_files
            end
        end
        return saved
    end
    widget._restoreDrillPath = function(self, saved)
        if type(saved) ~= "table" then return restore(self, saved) end
        local compatible = {}
        for i, entry in ipairs(saved) do
            local copy = {}
            for k, v in pairs(entry) do copy[k] = v end
            if copy.kind == "series" and copy.series_box_files == nil
                    and type(copy.orbitui_series_files) == "table" then
                copy.series_box_files = copy.orbitui_series_files
            end
            compatible[i] = copy
        end
        return restore(self, compatible)
    end
end

return M
