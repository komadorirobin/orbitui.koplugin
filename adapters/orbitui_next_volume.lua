local M = {}
local _ = require("core/orbitui_i18n")

-- Membership comes from the same local series index as the shelf. Editions
-- of the current volume are peers, not sequels. Resolve ties reproducibly.
function M.nextBook(current, members, exists)
    local current_number = tonumber(current and current.series_num)
    if not current_number then return end
    local next_book, next_number
    for _, book in ipairs(members or {}) do
        local n, path = tonumber(book.series_num), book.filepath
        if n and n > current_number and path and path ~= current.filepath
                and (not current.author or not book.author or current.author == book.author)
                and (not next_number or n < next_number or n == next_number and path < next_book.filepath)
                and exists(path) then
            next_book, next_number = book, n
        end
    end
    if next_book then
        local expected = math.floor(current_number) + 1
        return next_book, next_number > expected and expected or nil
    end
end

function M.previousBook(current, members, exists)
    local n = tonumber(current and current.series_num)
    if not n then return end
    local previous, best
    for _i, book in ipairs(members or {}) do
        local number, path = tonumber(book.series_num), book.filepath
        if number and number < n and path and path ~= current.filepath
                and (not current.author or not book.author or current.author == book.author)
                and (not best or number > best or number == best and path < previous.filepath)
                and exists(path) then
            previous, best = book, number
        end
    end
    return previous
end

function M.previousNotes(sidecar)
    local entries, marks = {}, {}
    local pins = sidecar:readSetting("orbitui_reader_pins")
    local digest = sidecar:readSetting("partial_md5_checksum")
    if type(pins) == "table" and pins.version == 1 and type(pins.entries) == "table" then
        for _i, pin in ipairs(pins.entries) do
            if type(pin) == "table" and (not pin.digest or pin.digest == digest) then
                local label = pin.kind == "text" and pin.text or pin.chapter
                if type(label) ~= "string" or not label:find("%S") then
                    local page = tonumber(pin.page_hint or (pin.engine == "paging" and pin.location))
                    if page and page >= 1 and page < 1e9 and page == math.floor(page) then
                        label = string.format(_("Page %d"), page)
                    else label = _("Pinned reference") end
                end
                entries[#entries + 1] = label
                if #entries == 12 then break end
            end
        end
    end
    local annotations = sidecar:readSetting("annotations")
    for _i, mark in ipairs(type(annotations) == "table" and annotations or {}) do
        if type(mark) == "table" and mark.pos0 and type(mark.text) == "string" and mark.text:find("%S") then
            marks[#marks + 1] = mark
        end
    end
    table.sort(marks, function(a,b) return tostring(a.datetime or "") > tostring(b.datetime or "") end)
    local lines = {}
    if #entries > 0 then
        lines[#lines + 1] = _("Pinned references")
        for _i, value in ipairs(entries) do lines[#lines + 1] = value end
    end
    if #marks > 0 then
        lines[#lines + 1] = _("Recent highlights")
        for i = 1, math.min(3, #marks) do lines[#lines + 1] = "“" .. marks[i].text .. "”" end
    end
    return lines
end

-- KOAssistant's document-summary cache holds a full-book artifact. Only
-- offer it for a finished volume and require a separate tap to reveal it.
local function savedSummary(file, settings)
    local state = settings:readSetting("summary")
    if type(state) ~= "table" or state.status ~= "complete" then return end
    local plugin = require("core/orbitui_context").plugin("koassistant")
    if not plugin then return end
    local cache = package.loaded["koassistant.artifacts.action_cache"] or package.loaded.koassistant_action_cache
    if not cache then
        local ok, loaded = pcall(require, "koassistant.artifacts.action_cache")
        if ok then cache = loaded end
    end
    if type(cache) ~= "table" or type(cache.getSummaryCache) ~= "function" then return end
    local ok, entry = pcall(cache.getSummaryCache, file)
    if ok and type(entry) == "table" and entry.used_book_text == true and entry.progress_decimal == 1
            and type(entry.result) == "string" and entry.result:find("%S") then return entry.result end
end

function M.showPrevious(file)
    local repo = require("lib/bookshelf_book_repository")
    local profiles = require("lib/bookshelf_profiles")
    local current = repo.lightMetaFor(file)
    local scope = profiles.scope(profiles.get(profiles.matchFile(file)))
    local group = current and current.series_name and repo.findGroup("series", current.series_name, scope, false, true)
    local fs = require("libs/libkoreader-lfs")
    local book = M.previousBook(current, group and group.books_meta, function(path)
        return fs.attributes(path, "mode") == "file"
    end)
    if not book then return require("core/orbitui_context").notify(_("No earlier volume was found on this device.")) end
    local ds = require("docsettings")
    local path = ds:findSidecarFile(book.filepath)
    local lines, summary = {}, nil
    if path and (fs.attributes(path, "modification") or 0) >= (fs.attributes(book.filepath, "modification") or 0) then
        local ok, settings = pcall(ds.openSettingsFile, path)
        if ok and settings then
            lines = M.previousNotes(settings)
            summary = savedSummary(book.filepath, settings)
        end
    end
    if #lines == 0 then lines[1] = _("No saved references or highlights in this volume.") end
    require("ui/uimanager"):show(require("ui/widget/textviewer"):new{
        title = _("Previously in this series") .. " · " .. (book.title or book.filepath:match("[^/]+$")),
        text = table.concat(lines, "\n\n"),
        add_default_buttons = true,
        buttons_table = summary and {{ { text = _("Saved KOAssistant summary"), callback = function()
            require("ui/uimanager"):show(require("ui/widget/textviewer"):new{ title = book.title, text = summary })
        end } }} or nil,
    })
end

-- Borrow thumbnails from the same shelves that already display these books.
-- A cache miss reads at most one local cover through KOReader's book-info path.
local function coverFor(repo, file)
    local shared = package.loaded["infra/sui_cover_cache"]
    local cached = (shared and shared:get(file)) or require("lib/bookshelf_scaled_cover_cache"):get(file)
    if cached then return cached, false end
    local bb = repo.getCoverBB(file)
    if not bb then bb = require("apps/filemanager/filemanagerbookinfo"):getCoverImage(nil, file) end
    return bb, bb ~= nil
end

local function addAction(dialog, reader)
    local file = reader.document and reader.document.file
    if not file then return end
    local repo = require("lib/bookshelf_book_repository")
    local current = repo.lightMetaFor(file)
    if not (current and current.series_name and tonumber(current.series_num)) then return end
    local profiles = require("lib/bookshelf_profiles")
    local scope = profiles.scope(profiles.get(profiles.matchFile(file)))
    local group = repo.findGroup("series", current.series_name, scope, false, true)
    local fs = require("libs/libkoreader-lfs")
    local function exists(path) return fs.attributes(path, "mode") == "file" end
    local book, missing = M.nextBook(current, group and group.books_meta, exists)
    if not book then return end

    local number = tonumber(book.series_num)
    local title = book.title or book.filepath:match("[^/]+$") or book.filepath
    local label = string.format(_("Read volume %g"), number)
    if missing then label = label .. " · " .. string.format(_("Volume %g is missing locally"), missing) end
    local ui = require("ui/uimanager")
    local button = { id = "orbitui_next_volume", text = label, callback = function()
        if not exists(book.filepath) then
            require("core/orbitui_context").notify(_("This volume is no longer on the device."))
            return
        end
        ui:close(dialog)
        ui:nextTick(function()
            if require("apps/reader/readerui").instance == reader then
                local shelf_class = package.loaded["lib/bookshelf_widget"]
                local shelf = shelf_class and shelf_class.live
                local search = package.loaded["core/orbitui_search"]
                if search and shelf and shelf._orbitui_reader_file == file
                        and search.selectSeriesVolume(shelf, book.filepath) then
                    shelf._orbitui_reader_file = book.filepath
                end
                require("apps/filemanager/filemanagerutil").openFile(reader, book.filepath)
            end
        end)
    end }
    local screen = require("device").screen
    local sheet = require("lib/bookshelf_library_modal")
    local ok_cover, bb, owned = pcall(coverFor, repo, book.filepath)
    local row = sheet.sheetRow({ title = title, file = book.filepath, cover = true,
        cover_icon = "library_books", cover_bb = ok_cover and bb, cover_owned = owned, chevron = false },
        { w = dialog:getAddedWidgetAvailableWidth(), h = screen:scaleBySize(54) })
    row.not_focusable = true
    table.insert(dialog.buttons, 1, {button})
    dialog:addWidget(row)
    return true
end

local function enableAutomaticCompletion(status)
    -- Use KOReader's EndOfBook event and all its configured end actions.
    -- Seed the native checkbox once, so changing it later remains effective.
    if not G_reader_settings:isTrue("orbitui_auto_finish_initialized") then
        G_reader_settings:saveSetting("end_document_auto_mark", true)
        G_reader_settings:saveSetting("orbitui_auto_finish_initialized", true)
    end
    if status._orbitui_mark_once then return end
    local mark = status.markBook
    status.markBook = function(self, mark_read, ...)
        if mark_read then
            local summary = self.ui.doc_settings:readSetting("summary")
            if summary and summary.status == "complete" then return end
        end
        return mark(self, mark_read, ...)
    end
    status._orbitui_mark_once = true
end

local function removeStatusToggle(dialog)
    local gettext = require("gettext")
    local finished, reading = gettext("Mark as finished"), gettext("Mark as reading")
    -- The native toggle has no ID. Match its translated label so extra
    -- actions from other plugins may move it without losing their buttons.
    for i, row in ipairs(dialog.buttons) do
        for j, button in ipairs(row) do
            local label = button.text
            if button.text_func then
                local ok, value = pcall(button.text_func)
                if ok then label = value end
            end
            if label == finished or label == reading then
                table.remove(row, j)
                if #row == 0 then table.remove(dialog.buttons, i) end
                -- ButtonDialog retains the old keyboard focus grid on reinit.
                dialog.layout = nil
                return true
            end
        end
    end
end

function M.install(reader)
    if reader and reader.status then enableAutomaticCompletion(reader.status) end
    local hooks = require("infra/sui_window_hooks")
    hooks.register{ id = "orbitui_next_volume", point = hooks.POINT.SHOW,
        order = hooks.ORDER.show.NATIVE_SHEETS - 1, intercept = function(dialog)
            if not dialog or dialog.name ~= "end_document" or dialog._orbitui_volume_checked then return end
            dialog._orbitui_volume_checked = true
            local current = require("apps/reader/readerui").instance
            if current and dialog.addWidget then
                local removed = G_reader_settings:isTrue("end_document_auto_mark") and removeStatusToggle(dialog)
                local ok, added = pcall(addAction, dialog, current)
                if not ok then require("logger").warn("OrbitUI next volume:", added) end
                -- A volume preview already rebuilds the dialog via addWidget.
                if removed and not (ok and added) then dialog:reinit() end
            end
        end }
end
return M
