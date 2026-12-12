-- Explicit library review. No startup hook, stored index or online requests.
local _ = require("core/orbitui_i18n")
local Index = require("core/orbitui_series_index")
local Context = require("core/orbitui_context")
local M = {}

local function profiles() return require("lib/bookshelf_profiles") end
local function menus() return require("lib/bookshelf_menu_host") end
local function note(text)
    return { text = text, enabled_func = function() return false end }
end

-- Inspect the plugin's local snapshot once, without rehashing files or
-- stat'ing every matched path (including books in other libraries).
local function linkedFiles(index)
    local rows = require("adapters/orbitui_bookorbit_rows")
    local account, _err, plugin = rows.account("enabled")
    if not account or not plugin or not plugin.isLoggedIn or not plugin:isLoggedIn() then return end
    local manager = require("bookorbit_state_manager")
    local generation = manager.generation()
    local function current()
        local key, _, owner = rows.account("enabled")
        return key == account and owner == plugin and plugin:isLoggedIn()
            and generation == manager.generation()
    end
    local paths = {}
    for _, match in pairs(manager.session().books) do
        if type(match) == "table" and index.files[match.file]
                and ((tonumber(match.bookId) or 0) > 0 or (tonumber(match.fileId) or 0) > 0) then
            paths[match.file] = true
        end
    end
    return paths, current
end

local function valid(check)
    if not check then return false end
    local ok, value = pcall(check)
    return ok and value == true
end

local function bookInfo(file)
    if require("libs/libkoreader-lfs").attributes(file, "mode") ~= "file" then
        return Context.notify(_("This book is no longer on the device."))
    end
    -- KOReader handles writes, reset, and BookMetadataChanged. Don't open
    -- the volume in ReaderUI or pretend to be editing the current document.
    local fm = require("apps/filemanager/filemanager").instance
    local info = fm and fm.bookinfo or require("apps/filemanager/filemanagerbookinfo"):new{ ui = {} }
    info:show(file)
end

local function fileRow(book)
    local file = book.filepath
    local filename = file:match("([^/]+)$")
    local label = book.name ~= "" and book.name or filename
    if book.raw ~= "" then label = "#" .. book.raw .. "  " .. label end
    if book.hint and book.hint ~= book.number then
        label = string.format(_("File #%s · %s"), book.hint, label)
    end
    if book.name ~= "" then label = label .. " · " .. filename end
    return { text = label, callback = function()
        local lines = { book.title, book.author, "", book.name .. (book.raw ~= "" and "  #" .. book.raw or ""),
            "", file, "", _("In Book information, hold Series or Series index to edit it. Then run the check again.") }
        require("ui/uimanager"):show(require("ui/widget/textviewer"):new{
            title = filename, text = table.concat(lines, "\n"), add_default_buttons = true,
            buttons_table = {{ { text = _("Book information"), callback = function() bookInfo(file) end } }},
        })
    end }
end

-- Only allocate action closures for one block. A newly connected library
-- may have thousands of unlinked books, often on a low-memory reader.
local function list(items, row, start)
    local result = {}
    if not start and #items > 60 then
        for i = 1, #items, 60 do
            local first, last = i, math.min(i+59, #items)
            result[#result+1] = {
                text = first .. "–" .. last .. "  ·  " .. row(items[first]).text,
                sub_item_table_func = function() return list(items, row, first) end,
            }
        end
    else
        for i = start or 1, math.min((start or 1)+59, #items) do
            result[#result+1] = row(items[i])
        end
    end
    return result
end

M.menuRows = list

local function seriesLabel(group)
    return group.name .. (group.author ~= "" and " · " .. group.author or "")
end

local function issueRow(item)
    local n = item.number or item.first
    local range = item.last and item.last ~= n and "–" .. item.last or ""
    return { text = "#" .. n .. range .. "  ·  " .. seriesLabel(item.group),
        sub_item_table_func = function()
            local files = list(item.books, fileRow)
            table.insert(files, 1, note(item.number and _("These may be different editions.")
                or _("Volumes on either side of the gap")))
            return files
        end }
end

local function splitRow(groups)
    return { text = seriesLabel(groups[1]), sub_item_table_func = function()
        return list(groups, function(group)
            return { text = group.name .. "  (" .. #group.books .. ")",
                sub_item_table_func = function() return list(group.books, fileRow) end }
        end)
    end }
end

local function resultRows(index, report, skipped, current, again)
    local fileCount = index.count == 1 and _("1 file") or string.format(_("%d files"), index.count)
    local seriesCount = #index.series == 1 and _("1 series") or string.format(_("%d series"), #index.series)
    local out = { note(fileCount .. " · " .. seriesCount) }
    if skipped > 0 then
        out[#out+1] = note(skipped == 1 and _("Incomplete check · one folder or file skipped")
            or string.format(_("Incomplete check · %d folders or files skipped"), skipped))
    end
    local function category(label, items, row, guard)
        local title = label .. "  (" .. #items .. ")"
        if #items == 0 then out[#out+1] = note(title); return end
        out[#out+1] = { text = title, sub_item_table_func = function()
            if guard and not valid(guard) then return { note(_("BookOrbit changed. Run the check again.")) } end
            return list(items, row)
        end }
    end
    category(_("Gaps in volume numbering"), report.gaps, issueRow)
    category(_("Repeated volume numbers"), report.duplicates, issueRow)
    category(_("Series data to review"), report.numbering, fileRow)
    category(_("Possible split series"), report.splits, splitRow)
    if report.unlinked and valid(current) then
        category(_("Volumes without a BookOrbit link"), report.unlinked, fileRow, current)
    else
        out[#out+1] = note(_("BookOrbit links not checked"))
    end
    if #report.standalone > 0 then category(_("Files without series data"), report.standalone, fileRow) end
    out[#out+1] = { text = _("Check again"), callback = again }
    return out
end

function M.show(key)
    local profile = profiles().get(key)
    if not profile or not profile.roots or #profile.roots == 0 then
        return Context.notify(_("Choose a library folder first."))
    end
    local ui, time = require("ui/uimanager"), require("ui/time")
    local repo = require("lib/bookshelf_book_repository")
    local work, rows, host, step, scan = {}, {}, nil, nil, nil
    local start, last, operations = nil, nil, 0
    local progress = _("Checking library folders…")
    local function stop()
        if step then ui:unschedule(step) end
        if work.dir_handle then
            pcall(function() work.dir_handle:close() end)
            work.dir_handle = nil
        end
        scan = nil
    end
    local function again()
        menus().close(host)
        M.show(key)
    end
    work.checkpoint = function(i, total)
        operations = operations + 1
        if operations >= 64 or time.to_us(time.since(start)) >= 8000 then
            if i then progress = string.format(_("Checking volumes · %d of %d"), i, total) end
            coroutine.yield()
        end
    end
    scan = coroutine.create(function()
        local index = Index.new()
        local skipped = repo.visitSeriesFiles(profile.roots, work, function(path, meta)
            Index.add(index, path, meta)
        end)
        if not skipped then return end
        progress = _("Checking series and links…")
        coroutine.yield()
        local ok, links, current = pcall(linkedFiles, index)
        if not ok then links = nil end
        local report = Index.review(index, links, work.checkpoint)
        return resultRows(index, report, skipped, current, again)
    end)
    step = function()
        if not scan or host._closed or not ui:isWidgetShown(host._menu) then stop(); return end
        if ui:getTopmostVisibleWidget() ~= host._menu then ui:scheduleIn(.5, step); return end
        start, operations = time.now(), 0
        local ok, result = coroutine.resume(scan)
        if not ok or coroutine.status(scan) == "dead" then
            stop()
            if not ok then require("logger").warn("OrbitUI series check:", result) end
            if not ok or not result then
                result = { note(_("Check interrupted. Please try again.")), { text = _("Check again"), callback = again } }
            end
            for i = #rows, 1, -1 do rows[i] = nil end
            for i, row in ipairs(result) do rows[i] = row end
            host:_refresh()
            return
        end
        if time.to_us(time.since(last)) >= 750000 and rows[1].text ~= progress then
            rows[1] = note(progress)
            last = time.now()
            host:_refresh()
        end
        ui:scheduleIn(.01, step)
    end
    rows[1] = note(progress)
    rows[2] = { text = _("Cancel"), callback = function() menus().close(host) end }
    host = menus().show{ title = _("Series check") .. " · " .. profile.label,
        item_table = rows, close_callback = stop }
    last = time.now()
    ui:scheduleIn(.05, step)
    return host
end

function M.chooseLibrary()
    local widget = package.loaded["lib/bookshelf_widget"]
    local shelf = widget and widget.live
    if shelf and not shelf._closed and shelf.profile_key then return M.show(shelf.profile_key) end
    local sections, rows = profiles().list(), {}
    if #sections == 1 then return M.show(sections[1].key) end
    if #sections == 0 then return Context.notify(_("Choose a library folder first.")) end
    for _, section in ipairs(sections) do
        local key = section.key
        rows[#rows+1] = { text = section.label, callback = function() M.show(key) end }
    end
    return menus().show{ title = _("Series check"), item_table = rows }
end

return M
