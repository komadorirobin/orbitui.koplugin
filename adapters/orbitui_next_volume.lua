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
