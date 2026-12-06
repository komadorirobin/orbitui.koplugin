local M = {}
local Context = require("core/orbitui_context")

local function escape(value)
    return tostring(value or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
        :gsub('"', "&quot;")
end

local function languageLabel(book)
    local raw = book.lang or book.language
    if not raw or raw == "" then return end
    local _, label = require("lib/bookshelf_lang").canonical(raw)
    return label or raw
end

local function pageCount(book)
    local count = tonumber(book.page_count or book.pages)
    if count and count > 0 and count < math.huge and count % 1 == 0 then return count end
end

-- Record the chapter only while the reader already has this document open.
-- Bind it to KOReader's position so a later sync cannot surface a stale title.
function M.rememberChapter(reader)
    if not (reader and reader.document and reader.toc and reader.doc_settings) then return end
    local pos = reader.rolling and reader.rolling.xpointer
        or reader.paging and reader.paging:getTopPage()
    if not pos or reader._orbitui_chapter_position == pos then return end
    local title = reader.toc:getTocTitleByPage(pos)
    if type(title) == "string" and title:find("%S") then
        reader.doc_settings:saveSetting("orbitui_resume_chapter", { position = pos, title = title })
    end
    reader._orbitui_chapter_position = pos
end

function M.readingRecap(file)
    local ds = require("docsettings")
    local fs = require("libs/libkoreader-lfs")
    local recap = { available = fs.attributes(file, "mode") == "file" }
    if not recap.available then return recap end
    for _, item in ipairs(require("readhistory").hist or {}) do
        local stamp = tonumber(item.time)
        if item.file == file and stamp and stamp > 0 then
            recap.last = math.max(recap.last or 0, stamp)
        end
    end
    local path = ds:findSidecarFile(file)
    if not path or (fs.attributes(file, "modification") or 0) > (fs.attributes(path, "modification") or 0) then return recap end
    local ok, sidecar = pcall(ds.openSettingsFile, path)
    if not ok or not sidecar then return recap end
    local pos = sidecar:readSetting("last_xpointer") or sidecar:readSetting("last_page")
    local chapter = sidecar:readSetting("orbitui_resume_chapter")
    if pos and type(chapter) == "table" and chapter.position == pos and type(chapter.title) == "string" then
        recap.chapter = chapter.title
    elseif type(pos) == "number" and pos >= 1 then recap.page = pos end
    local annotations = sidecar:readSetting("annotations")
    local newest
    for _, mark in ipairs(type(annotations) == "table" and annotations or {}) do
        if type(mark) == "table" and mark.pos0 and type(mark.text) == "string" and mark.text:find("%S")
                and type(mark.datetime) == "string" and (not newest or mark.datetime >= newest.datetime) then
            newest = mark
        end
        if not recap.chapter and type(mark) == "table" and pos and mark.page == pos
                and type(mark.chapter) == "string" and mark.chapter:find("%S") then
            recap.chapter = mark.chapter
        end
    end
    if newest then
        local line = newest.text:gsub("%s+", " ")
        -- Keep the preview short without cutting a UTF-8 code point.
        recap.quote = line
        local count = 0
        for byte in line:gmatch("()[^\128-\191]") do
            count = count + 1
            if count == 161 then recap.quote = line:sub(1, byte - 1) .. "…"; break end
        end
    end
    local props = sidecar:readSetting("doc_props")
    recap.title = type(props) == "table" and type(props.title) == "string" and props.title or nil
    return recap
end

function M.showReadingRecap(file, open)
    local _ = require("core/orbitui_i18n")
    local recap = M.readingRecap(file)
    if not recap.available then require("core/orbitui_context").notify(_("This book is no longer on the device.")); return end
    local lines = { recap.title or file:match("[^/]+$") or file }
    if recap.last then lines[#lines + 1] = _("Last read") .. " · " .. require("datetime").secondsToDate(recap.last, true) end
    if recap.chapter then lines[#lines + 1] = recap.chapter
    elseif recap.page then lines[#lines + 1] = string.format(_("Page %d"), recap.page) end
    if recap.quote then lines[#lines + 1] = _("Latest highlight") .. "\n“" .. recap.quote .. "”" end
    if #lines == 1 then lines[#lines + 1] = _("No saved reading details yet.") end
    require("ui/uimanager"):show(require("ui/widget/confirmbox"):new{ text = table.concat(lines, "\n\n"),
        cancel_text = _("Close"), ok_text = _("Continue reading"), _sui_keep_homescreen = true,
        ok_callback = function()
            if require("libs/libkoreader-lfs").attributes(file, "mode") == "file" then open(file)
            else require("core/orbitui_context").notify(_("This book is no longer on the device.")) end
        end })
end

function M.information(book)
    local _ = require("core/orbitui_i18n")
    local rows = {}
    local function add(label, value)
        if value ~= nil and value ~= "" then
            rows[#rows + 1] = "<p><b>" .. escape(_(label)) .. "</b><br/>" .. escape(value) .. "</p>"
        end
    end
    add("Pages", pageCount(book))
    add("Language", languageLabel(book))
    add("Format", book.format)
    local attrs
    local ok, fs = pcall(require, "libs/libkoreader-lfs")
    if ok and book.filepath then attrs = fs.attributes(book.filepath) end
    local size = book.size or (attrs and attrs.size)
    if size then add("Size", require("lib/bookshelf_tokens").formatFileSize(size)) end
    local function date(value)
        value = tonumber(value)
        return value and value > 0 and os.date("%Y-%m-%d", value) or nil
    end
    add("Added", date(book.date_added or (attrs and attrs.modification)))
    local last = book.last_opened
    if not last then
        local ok_history, history = pcall(require, "readhistory")
        for _i, item in ipairs(ok_history and history.hist or {}) do
            if item.file == book.filepath then last = item.time; break end
        end
    end
    add("Last read", date(last))
    add("File name", book.filename or (book.filepath or ""):match("([^/]+)$"))
    add("Folder", (book.filepath or ""):match("^(.*)/[^/]+$"))
    return table.concat(rows, "\n")
end
function M.widget(widget)
    widget.orbitui_detail_view = function(self, book, opts)
        if not M.bookPageEnabled() then return end
        return M.bookPage(self, book, opts, function(next_opts)
            -- Bypass a lightweight controller's wrapping method: its close
            -- callback is already carried in opts, and must run only once.
            return widget._showBookDetail(self, book, next_opts)
        end)
    end
    widget.orbitui_tag_sections = function(self, book, modal)
        return M.tagSections(self, book, modal, true)
    end
    widget.orbitui_detail_args = function(self, book, args, opts)
        local _ = require("core/orbitui_i18n")
        local selected = args.tabs[args.active_tab] and args.tabs[args.active_tab].id
        if opts and opts.active == "information" then selected = "information" end
        if opts and opts.active == "rating" then
            selected = "reviews"
            for _i, tab in ipairs(args.tabs) do if tab.id == "reviews" then tab.active_source = 1 end end
        end
        for _i, tab in ipairs(args.tabs) do if tab.id == "tags" then tab.label = _("Tags") end end
        -- Keep all native tabs, plugin actions, sources and their close/open
        -- lifecycle. The new read-only page is built only when selected.
        local position = #args.tabs + 1
        for i, tab in ipairs(args.tabs) do if tab.id == "edit" then position = i; break end end
        table.insert(args.tabs, position, { id = "information", label = _("Book details"),
            widget_builder = function(w, h, modal)
                -- The headed helper requires a real header widget. This tab
                -- has none; retain the modal's native scroller/gesture owner.
                return modal:_scroller{
                    html_body = M.information(book), css = modal._css,
                    default_font_size = require("device").screen:scaleBySize(modal.font_size or 20),
                    width = w, height = h, dialog = modal,
                }
            end })
        for i, tab in ipairs(args.tabs) do if tab.id == selected then args.active_tab = i end end
        args.open_text = _("Read now")
        args.header_builder = function(width)
            local pct, status = require("lib/bookshelf_book_repository").readProgress(book.filepath)
            local text = status == "finished" and _("Finished")
                or string.format(_("%d%% read"), math.floor(math.max(0, math.min(1, tonumber(pct) or 0)) * 100 + .5))
            return self:_buildBookMenuHeader(book, width, nil, nil, { rich = true, summary_text = text })
        end
    end
end

local tag_states = setmetatable({}, { __mode = "k" })
function M.tagSections(owner, book, modal, cached)
    local _ = require("core/orbitui_i18n")
    local Integration = require("adapters/orbitui_integrations")
    local UI = require("ui/uimanager")
    if not modal then return {} end
    local comic = type(book.filepath) == "string" and book.filepath:lower():match("%.cb[zr7t]$")
    local state = tag_states[modal]
    if not state then
        state = { navigation = UI._simpleui_navigation_generation }
        if cached and not comic then
            -- One validated per-file cache peek, never an EPUB read/index job.
            state.embedded = { tags = Integration.embeddedTags(book.filepath, false, true, true) }
        end
        tag_states[modal] = state
    end
    state.render = (state.render or 0) + 1
    local render = state.render
    local function current()
        return not modal._dismissed and not modal._closed and UI:isWidgetShown(modal)
            and state.navigation == UI._simpleui_navigation_generation
    end
    local function refresh()
        if current() and modal.orbitui_overview then modal:rebuild(); UI:setDirty(modal, "ui"); return end
        local tab = modal._tabs and modal._tabs[modal._active_tab]
        if current() and modal.rebuildTab and tab and tab.id == "tags" then modal:rebuildTab() end
    end
    local pills = {}
    if state.session and not state.session:current() then
        state.tags, state.session, state.error = nil, nil, Integration.bookOrbitError("stale")
    end
    for _, tag in ipairs(state.tags or {}) do
        pills[#pills + 1] = { label = tag, on_tap = function()
            if not current() or state.render ~= render or state.busy or not state.session or not state.session:current() then return end
            modal:onClose()
            require("core/orbitui_search").bookOrbitTag(tag, {
                origin = book.filepath, view_profile = owner.profile_key,
                open_book = function(file, record) owner:_openBook(record or { filepath = file }) end,
            })
        end }
    end
    pills[#pills + 1] = { label = _(state.busy and "Loading…" or state.tags and "Refresh BookOrbit tags" or "Load BookOrbit tags"),
        link = true, on_tap = function()
            if not current() or state.render ~= render or state.busy then return end
            local session, err = Integration.bookOrbitSession()
            if not session then state.error = Integration.bookOrbitError(err); refresh(); return end
            state.busy, state.error = true, nil
            refresh()
            Integration.bookOrbitRequest(session, function(s) return s:detail(book.filepath) end, current, function(result, failure)
                state.busy = false
                if result then state.tags, state.session = result.tags, session
                elseif failure ~= "cancelled" then state.error = Integration.bookOrbitError(failure) end
                refresh()
            end)
        end }
    local remote = { title = _("BookOrbit tags (optional online source)"), pills = pills,
        note = state.error or (state.tags and #state.tags == 0 and _("No BookOrbit tags for this book."))
            or _("Tap a tag to find linked books on this device, across all library profiles. Tags are read-only; nothing is synced or edited.") }
    if comic then
        local comic_pills = {}
        for _, tag in ipairs(book.genres or {}) do
            local label = tag
            comic_pills[#comic_pills + 1] = { label = label, on_tap = function()
                if not current() or state.render ~= render then return end
                modal:onClose()
                require("core/orbitui_search").results(label, "all", nil, {
                    open_book = function(file, record) owner:_openBook(record or { filepath = file }) end,
                })
            end }
        end
        local sections = { { title = _("Comic tags"), pills = comic_pills, loaded = true,
            note = _("No tags for this comic.") } }
        if Integration.bookOrbitEnabled("tags") then sections[#sections + 1] = remote end
        return sections
    end
    local local_state = state.embedded
    if not local_state then local_state = {}; state.embedded = local_state end
    local local_pills = {}
    for _, tag in ipairs(local_state.tags or {}) do
        local_pills[#local_pills + 1] = { label = tag, on_tap = function()
            if not current() or state.render ~= render or local_state.busy then return end
            modal:onClose()
            require("core/orbitui_search").embeddedTag(tag, {
                origin = book.filepath,
                view_profile = owner.profile_key,
                open_book = function(file, record) owner:_openBook(record or { filepath = file }) end,
            })
        end, on_hold = function()
            if not current() or state.render ~= render or local_state.busy then return end
            require("adapters/orbitui_library_settings").tagChip{
                tag = tag, tags = local_state.tags, profile = owner.profile_key,
                is_current = function() return current() and state.render == render and not local_state.busy end,
                on_saved = function() if current() then modal:onClose() end end,
            }
        end }
    end
    local_pills[#local_pills + 1] = { label = _(local_state.busy and "Loading…"
            or local_state.tags and "Refresh EPUB tags" or "Read EPUB tags"), link = true,
        on_tap = function()
            if not current() or state.render ~= render or local_state.busy then return end
            local_state.busy, local_state.error = true, nil
            refresh()
            Integration.embeddedTagRequest(nil, { file = book.filepath, refresh = true }, current, function(result, failure)
                local_state.busy = false
                if result then local_state.tags = result.tags
                elseif failure ~= "cancelled" then local_state.error = Integration.embeddedTagError(failure) end
                refresh()
            end)
        end }
    if type(book.filepath) == "string" and book.filepath:sub(1, 1) == "/" and book.filepath:lower():match("%.epub$") then
        local_pills[#local_pills + 1] = { label = _("Find similar books and series…"), link = true,
            on_tap = function()
                if not current() or state.render ~= render or local_state.busy then return end
                modal:onClose()
                require("core/orbitui_search").similarBooks(book.filepath, {
                    title = book.title, view_profile = owner.profile_key,
                    open_book = function(file, record) owner:_openBook(record or { filepath = file }) end,
                })
            end }
    end
    local sections = {{ title = _("EPUB tags (offline)"), pills = local_pills, loaded = local_state.tags ~= nil,
        note = local_state.error or (local_state.tags and #local_state.tags == 0 and _("No separate tags embedded in this EPUB. Standard EPUB subjects are shown as genres below."))
            or _("Tap a local EPUB tag to search. Long-press to save a smart chip, optionally combining tags. No account or connection is needed; nothing is synced or edited.") }}
    if Integration.bookOrbitEnabled("tags") then sections[#sections + 1] = remote end
    return sections
end

local information = M.information
function M.information(...)
    return require("core/orbitui_host").measure("details", information, ...)
end

-- A book detail controller, not a second hidden shelf. It inherits the actual
-- Bookshelf methods (including userpatch wrappers), but never runs shelf init,
-- claims BookshelfWidget.live, registers timers or installs repository hooks.
function M.controller(file, opts)
    opts = opts or {}
    local Widget = require("lib/bookshelf_widget")
    local Profiles = require("lib/bookshelf_profiles")
    local Screen = require("device").screen
    local controller = Widget:extend{
        _orbitui_detail_only = true,
        width = Screen:getWidth(), height = Screen:getHeight(),
        dimen = require("ui/geometry"):new{ w = 0, h = 0 },
        profile_key = Profiles.matchFile(file),
        _drilldown_path = {}, _cursor = 1, page = 1,
        _selection = require("lib/bookshelf_selection").new(),
    }
    controller.profile = Profiles.get(controller.profile_key)
    controller.chip = Profiles.defaultChip(controller.profile) or "all"
    controller.dashboard_context = opts.dashboard_context
    local initial_chip = controller.chip
    local function refresh()
        Context.refresh(file)
        if opts.refresh_fn then opts.refresh_fn() end
    end
    function controller:_rebuild()
        if self._selection:isActive() then
            local selection = self._selection
            self._selection = require("lib/bookshelf_selection").new()
            Context.withShelf(self.profile_key, function(shelf)
                shelf._selection = selection
                shelf:_rebuild()
                require("ui/uimanager"):setDirty(shelf, "ui")
            end)
        elseif self.chip ~= initial_chip then
            -- The Tags tab can create a new editable shelf. It belongs to
            -- the unscoped library, not the fixed prose/comics chip list.
            local chip = self.chip
            self.chip = initial_chip
            Context.withShelf(nil, function(shelf) shelf:_selectChip(chip) end)
        else
            refresh()
        end
    end
    function controller:_syncPageFromCursor() self.page = 1 end
    function controller:_orbitui_before_book_info()
        require("features/library/sui_book_hold_dialog").keepHomescreenAliveForNextShow()
    end
    function controller:_orbitui_after_book_info(widget)
        if not widget then return end
        local close = widget.close_callback
        widget.close_callback = function(...)
            if close then close(...) end
            refresh()
        end
    end
    function controller:_openBook(book)
        return (opts.open_book or Context.openBook)(book.filepath, book)
    end
    for _, method in ipairs({ "_expandAuthor", "_expandSeries", "_expandGenre",
            "_expandTag", "_expandFolder", "_selectChip" }) do
        controller[method] = function(self, value, whole)
            Context.withShelf(self.profile_key, function(shelf) shelf[method](shelf, value, whole) end)
        end
    end
    function controller:_orbitui_file_dialog_close(id)
        return function()
            if self._orbitui_modal then self._orbitui_modal:onClose() end
            local navigating = opts.navigate_row_ids
            if not navigating and opts.navigate_fn then
                navigating = require("features/library/sui_hold_rows").NAVIGATING_ROW_IDS
            end
            if navigating and navigating[id] and opts.navigate_fn then
                opts.navigate_fn()
            else
                refresh()
            end
        end
    end
    function controller:_fileDialogPluginRows(path)
        local close_and_refresh = function()
            if self._orbitui_modal then self._orbitui_modal:onClose() end
            refresh()
        end
        local rows = Widget._fileDialogPluginRows(self, path) or {}
        if opts.extra_rows then
            local ok, extra = pcall(opts.extra_rows, path, close_and_refresh)
            if ok then
                for _, row in ipairs(extra or {}) do rows[#rows + 1] = row end
            else
                require("logger").warn("OrbitUI book panel extra actions:", extra)
            end
        end
        if opts.open_settings_fn then
            rows[#rows + 1] = {{
                text = require("core/orbitui_i18n")("Open module settings"),
                callback = function() close_and_refresh(); opts.open_settings_fn() end,
            }}
        end
        return rows
    end
    function controller:_showBookDetail(book, detail_opts)
        detail_opts = detail_opts or {}
        local on_close = detail_opts.on_close
        detail_opts.on_close = function()
            refresh()
            if on_close then on_close() end
            if opts.on_close then opts.on_close() end
        end
        self._orbitui_modal = Widget._showBookDetail(self, book, detail_opts)
        return self._orbitui_modal
    end
    return controller
end

function M.show(file, opts)
    if type(file) ~= "string" or file == "" then return end
    local book = require("lib/bookshelf_book_repository").buildBookMeta(file, { want_cover = false })
    if not book then
        Context.notify(require("core/orbitui_i18n")("Could not load books."))
        return
    end
    return M.controller(file, opts):_showBookDetail(book)
end

local book_page_key = "orbitui_book_overview"
function M.bookPageEnabled()
    return not G_reader_settings or G_reader_settings:readSetting(book_page_key) ~= false
end
function M.bookPageFontSize()
    local size = tonumber(require("lib/bookshelf_settings_store").read("orbitui_overview_font_size", 16)) or 16
    if size ~= size then size = 16 end
    return math.max(12, math.min(40, math.floor(size)))
end
function M.bookPageItems(changed)
    local _ = require("core/orbitui_i18n")
    return {{ text = _("Use the airy book information page"), checked_func = M.bookPageEnabled,
        callback = function()
            if not G_reader_settings then return end
            G_reader_settings:saveSetting(book_page_key, not M.bookPageEnabled())
            if changed then changed() end
        end }, { text = _("Covers, description and tags in one overview. The ••• menu opens the existing editor. Turn this off to use the classic tabbed view."), enabled = false },
        { text = string.format(_("Overview text size: %d"), M.bookPageFontSize()), callback = function()
            local UI = require("ui/uimanager")
            UI:show(require("ui/widget/spinwidget"):new{
                title_text = _("Book overview text size"), value = M.bookPageFontSize(),
                value_min = 12, value_max = 40, value_step = 1, default_value = 16,
                callback = function(spin)
                    require("lib/bookshelf_settings_store").save("orbitui_overview_font_size", spin.value)
                    if changed then UI:nextTick(changed) end
                end,
            })
        end }}
end

-- Presentation only: native tabs retain every editing/source/plugin action.
-- One book's cached metadata and tags, never a library scan or network request.
function M.bookPage(owner, record, options, classic)
    local UI, Screen = require("ui/uimanager"), require("device").screen
    local BB, Geom, Font = require("ffi/blitbuffer"), require("ui/geometry"), require("lib/bookshelf_fonts")
    local muted = BB.COLOR_GRAY_5 or BB.COLOR_DARK_GRAY
    local Frame, Text = require("ui/widget/container/framecontainer"), require("ui/widget/textboxwidget")
    local V, H = require("ui/widget/verticalgroup"), require("ui/widget/horizontalgroup")
    local VS, HS = require("ui/widget/verticalspan"), require("ui/widget/horizontalspan")
    local Button, Center = require("ui/widget/button"), require("ui/widget/container/centercontainer")
    local Scroll = require("ui/widget/container/scrollablecontainer")
    local Repo, Tokens = require("lib/bookshelf_book_repository"), require("lib/bookshelf_tokens")
    local _ = require("core/orbitui_i18n")
    options = options or {}
    local px = function(n) return math.max(1, Screen:scaleBySize(n)) end
    local function clean(value, limit)
        if type(value) ~= "string" then return "" end
        value = value:gsub("[%c]", " ")
        local n = limit or 2048
        if #value <= n then return value end
        while value:byte(n + 1) and value:byte(n + 1) >= 128 and value:byte(n + 1) < 192 do n = n - 1 end
        return value:sub(1, n) .. "…"
    end
    local book = {}
    local ok, fresh = pcall(Repo.buildBookMeta, record.filepath, { want_cover = false })
    for k, v in pairs(ok and type(fresh) == "table" and fresh or {}) do book[k] = v end
    for k, v in pairs(record) do if v ~= nil then book[k] = v end end
    book.cover_bb = nil -- the shelf's one-shot image must never be borrowed
    local read_ok, pct, status, rating = pcall(Repo.readProgress, book.filepath)
    pct = read_ok and tonumber(pct) or 0
    if not pct or pct ~= pct then pct = 0 end
    pct = math.max(0, math.min(1, pct))
    local authors = clean(book.author)
    if authors == "" and type(book.authors) == "table" then
        local names = {}; for i = 1, math.min(8, #book.authors) do names[#names + 1] = clean(book.authors[i], 256) end
        authors = table.concat(names, ", ")
    end
    local description = Tokens.cleanDescription(clean(book.description, 12000)) or ""
    local Page = require("ui/widget/focusmanager"):extend{
        name = "orbitui_book_overview", modal = true, orbitui_overview = true,
        _sui_keep_homescreen = owner._orbitui_detail_only or nil,
    }
    function Page:current(revision)
        return not self._closed and (not revision or revision == self.revision)
            and self.navigation == UI._simpleui_navigation_generation
            and UI:isWidgetShown(self) and UI:getTopmostVisibleWidget() == self
    end
    function Page:onClose() if not self._closed then UI:close(self) end; return true end
    function Page:onCloseWidget()
        if self._closed then return end
        self._closed = true
        if self[1] then self[1]:free(); self[1] = nil end
        if self.owned_cover and self.cover then self.cover:free() end
        self.cover = nil
        UI:setDirty("all", "ui")
        if not self.handoff and options.on_close then options.on_close() end
    end
    function Page:onSuspend() return self:onClose() end
    function Page:onScreenResize() return self:onClose() end
    Page.onSetRotationMode = Page.onScreenResize
    function Page:onShowingReader() return self:onClose() end
    -- Blank areas belong to this full-screen modal, never to the shelf below.
    function Page:onBookOverviewInput() return true end
    function Page:openTab(id)
        if not self:current() then return end
        self.handoff = true; self:onClose()
        local modal = classic{ active = id, classic = true, on_close = options.on_close }
        if owner._orbitui_detail_only then owner._orbitui_modal = modal end
        return modal
    end
    function Page:getButtonById(id) return self.native_buttons[id] end
    function Page:onFocusMove(args)
        local result = require("ui/widget/focusmanager").onFocusMove(self, args)
        local scroll, sel = self.cropping_widget, self.selected
        if scroll and scroll._is_scrollable and sel and self.body_focus
                and sel.y >= self.body_focus.from and sel.y <= self.body_focus.to then
            local item = self.layout[sel.y] and self.layout[sel.y][sel.x]
            local d, view = item and item.dimen, scroll.dimen
            if d and d.y and view and view.y then
                if d.y < view.y then scroll:_scrollBy(0, d.y - view.y - px(8))
                elseif d.y + d.h > view.y + view.h then scroll:_scrollBy(0, d.y + d.h - view.y - view.h + px(8)) end
            end
        end
        return result
    end
    function Page:rebuild()
        if self._closed then return end
        if self[1] then self[1]:free(); self[1] = nil end
        self.revision = (self.revision or 0) + 1
        local revision = self.revision
        self.layout, self.native_buttons = {}, {}
        local sw, sh = Screen:getWidth(), Screen:getHeight()
        local pad = math.min(px(24), math.floor(sw / 16))
        local inner = sw - 2 * pad
        -- Reserve the native scrollbar's actual width, including after rotate.
        local w = inner - Scroll:getScrollbarWidth()
        local function space(n) return VS:new{ width = px(n) } end
        local function gap(n) return HS:new{ width = px(n) } end
        local function text(copy, size, bold, width, maxh, color, alignment)
            local face, face_bold = Font:getFace("cfont", size)
            local opts = { text = clean(copy, 12000), width = width, face = face, bold = bold or face_bold,
                fgcolor = color or BB.COLOR_BLACK, bgcolor = BB.COLOR_WHITE, alignment = alignment or "left",
                height_overflow_show_ellipsis = true }
            local item = Text:new(opts)
            if maxh and item:getSize().h > maxh then
                item:free(); opts.height, opts.height_adjust = maxh, false; item = Text:new(opts)
            end
            return item
        end
        local function button(id, copy, width, callback, primary, hold, content, style)
            style = style or {}
            local b = Button:new{ text = clean(copy), width = width, height = math.max(px(style.height or 26), content and content:getSize().h or 0),
                show_parent = self,
                padding_h = px(style.pad_h or 8), padding_v = style.pad_v == 0 and 0 or px(style.pad_v or 6),
                margin = 0, bordersize = (content or style.plain) and 0 or px(1), radius = px(style.radius or 10),
                background = primary and BB.COLOR_BLACK or nil,
                text_font_size = style.size or 15, text_font_bold = primary or style.bold == true,
                align = style.align or "center", avoid_text_truncation = false,
                callback = function() if self:current(revision) then callback() end end,
                hold_callback = hold and function() if self:current(revision) then hold() end end }
            if content then
                b.label_widget:free(); b.label_widget = content; b.label_container[1] = content
            elseif primary then b.label_widget.fgcolor, b.label_widget.bgcolor = BB.COLOR_WHITE, BB.COLOR_BLACK end
            self.native_buttons[id] = b; return b
        end
        local function rowButton(id, copy, tab)
            local content = H:new{ align = "center", text(copy, 14, false, w - px(38)), gap(8), text("›", 18, false, px(10)) }
            local b = button(id, "", w, function() self:openTab(tab) end, false, nil, content, { height = 22, pad_v = 4 })
            self.layout[#self.layout + 1] = { b }; return b
        end
        local Line = require("ui/widget/linewidget")
        local function rule(width, height)
            return Line:new{ dimen = Geom:new{ w = width, h = height or px(1) }, background = BB.COLOR_LIGHT_GRAY }
        end
        local label = owner.profile and clean(owner.profile.label) or ""
        if label == "" then label = _("Library") end
        local context = owner.dashboard_context
        local display_w = context and context.presentation and math.floor(inner * .54) or 0
        local close = button("close", "‹  " .. label, inner - px(44) - display_w, function() self:onClose() end, false, nil, nil,
            { size = 14, plain = true, align = "left", pad_v = 0, height = 30 })
        local actions = button("actions", "•••", px(44), function() self:openTab("edit") end, false, nil, nil,
            { plain = true, size = 18, pad_v = 0, height = 30 })
        local controls = { close }
        if display_w > 0 then
            controls[#controls + 1] = button("ongoing_display", context.presentation_label .. " ›", display_w,
                function() context.presentation(function() self:onClose() end) end, false, nil, nil,
                { size = 13, plain = true, pad_v = 0, height = 30 })
        end
        controls[#controls + 1] = actions
        local top_row = H:new{ align = "center" }
        for _, control in ipairs(controls) do top_row[#top_row + 1] = control end
        local top = V:new{ align = "left", top_row }
        self.layout[#self.layout + 1] = controls
        local body = V:new{ align = "left" }
        local fixed_hero = sh >= px(600)
        local coverw = math.min(px(132), math.floor(w * .29))
        local coverh = math.floor(coverw * 1.5)
        local art
        if self.cover then
            local ratio = math.min(1, coverw / self.cover:getWidth(), coverh / self.cover:getHeight())
            art = require("ui/widget/imagewidget"):new{ image = self.cover, image_disposable = false,
                width = math.max(1, math.floor(self.cover:getWidth() * ratio)), height = math.max(1, math.floor(self.cover:getHeight() * ratio)) }
        else art = text(_("No cover"), 14, false, coverw - px(8), coverh, muted) end
        local cover = Center:new{ dimen = Geom:new{ w = coverw, h = coverh }, art }
        local titlew = w - coverw - px(22)
        local hero = V:new{ align = "left" }
        if clean(book.series_name) ~= "" then
            local kicker = book.series_name .. (tonumber(book.series_num) and (" · " .. string.format(_("Volume %s"), book.series_num)) or "")
            hero[#hero + 1] = text(kicker, 11, false, titlew, px(17), muted)
            hero[#hero + 1] = space(4)
        end
        hero[#hero + 1] = text(clean(book.title) ~= "" and book.title or book.filename or _("Book"), 28, true, titlew, px(78))
        hero[#hero + 1] = space(4)
        hero[#hero + 1] = text(authors, 16, false, titlew, px(44), muted)
        hero[#hero + 1] = space(9)
        local state = status == "finished" and _("Finished") or status == "abandoned" and _("On hold")
            or pct > 0 and string.format(_("%d%% read"), math.floor(pct * 100 + .5)) or _("Not started")
        local score = tonumber(rating or book.rating)
        score = score and score == score and math.max(0, math.min(5, math.floor(score))) or 0
        local stars = {}; for i = 1, 5 do stars[i] = i <= score and "★" or "☆" end
        local rating_button = button("rating", table.concat(stars, " "), titlew, function() self:openTab("rating") end,
            false, nil, nil, { size = 22, plain = true, align = "left", pad_v = 0, height = 36 })
        hero[#hero + 1] = rating_button; self.layout[#self.layout + 1] = { rating_button }
        hero[#hero + 1] = space(4)
        hero[#hero + 1] = text(state, 13, false, titlew, nil, muted)
        local function open() self:onClose(); owner:_openBook(book) end
        local read_copy = pct > 0 and status ~= "finished" and _("Continue reading") or _("Read now")
        local statew = titlew >= px(260) and math.min(px(128), math.floor(titlew * .38)) or 0
        local read = button(fixed_hero and "read" or "hero_read", read_copy, titlew - (statew > 0 and statew + px(8) or 0), open, true)
        local hero_actions = H:new{ align = "center", read }
        local hero_focus = { read }
        if statew > 0 then
            local state_copy = status == "finished" and _("Finished") or status == "abandoned" and _("On hold")
                or pct > 0 and _("Reading now") or _("Not started")
            local state_button = button("status", state_copy .. " ›", statew, function() self:openTab("edit") end,
                false, nil, nil, { size = 13, radius = 20 })
            hero_actions[#hero_actions + 1] = gap(8); hero_actions[#hero_actions + 1] = state_button
            hero_focus[#hero_focus + 1] = state_button
        end
        hero[#hero + 1] = VS:new{ width = math.max(px(12), coverh - hero:getSize().h - hero_actions:getSize().h) }
        hero[#hero + 1] = hero_actions
        hero:resetLayout()
        self.layout[#self.layout + 1] = hero_focus
        local jacket = H:new{ align = "top", cover, gap(22), hero }
        if fixed_hero then
            top[#top + 1] = space(20); top[#top + 1] = jacket; top[#top + 1] = space(24)
            self.body_focus = { from = #self.layout + 1 }
        else
            top[#top + 1] = space(12)
            body[#body + 1] = jacket; body[#body + 1] = space(24)
            self.body_focus = { from = 2 }
        end
        if context and context.recap then
            local remember = button("recap", context.recap_label .. " ›", w,
                function() context.recap(function() self:onClose() end) end, false, nil, nil, { height = 32 })
            body[#body + 1] = remember; body[#body + 1] = space(8)
            self.layout[#self.layout + 1] = { remember }
        end
        local facts = {}
        local function fact(label, value) value = clean(value, 512); if value ~= "" then facts[#facts + 1] = { _(label), value } end end
        if clean(book.series_name or book.series) ~= "" and tonumber(book.series_num) then
            fact("In series", string.format(_("Volume %s"), book.series_num))
        else fact("Series", book.series_name or book.series) end
        fact("Language", languageLabel(book))
        local pages = pageCount(book)
        if pages then fact("Pages", tostring(pages)) end
        fact("Format", clean(book.format) ~= "" and book.format:upper() or (book.filepath:match("%.([^./]+)$") or ""):upper())
        if #facts > 0 then
            body[#body + 1] = rule(w); body[#body + 1] = space(14)
            local wide = w >= px(390)
            local cellw = wide and math.floor((w - (#facts - 1) * px(25)) / #facts) or w
            local strip = wide and H:new{ align = "top" } or V:new{ align = "left" }
            local cells, cellh = {}, 0
            for i, value in ipairs(facts) do
                cells[i] = V:new{ align = "left", text(value[2], 16, true, cellw, px(44)), space(3),
                    text(value[1], 12, false, cellw, nil, muted) }
                cellh = math.max(cellh, cells[i]:getSize().h)
            end
            for i, cell in ipairs(cells) do
                if i > 1 then
                    if wide then strip[#strip + 1] = gap(12); strip[#strip + 1] = rule(px(1), cellh); strip[#strip + 1] = gap(12)
                    else strip[#strip + 1] = space(10) end
                end
                strip[#strip + 1] = cell
            end
            body[#body + 1] = strip; body[#body + 1] = space(14); body[#body + 1] = rule(w)
        end
        body[#body + 1] = space(24)
        local base = M.bookPageFontSize()
        body[#body + 1] = text(description ~= "" and description or _("No description available."), base, false, w, px(base * 6), muted)
        if description ~= "" then body[#body + 1] = space(6); body[#body + 1] = rowButton("description", _("Full description"), "description") end
        body[#body + 1] = space(22)
        for section_i, section in ipairs(M.tagSections(owner, book, self, true)) do
            local source = section_i == 1 and (section.title == _("Comic tags") and section.title or _("From EPUB")) or _("Optional")
            if section_i == 1 then
                body[#body + 1] = text(source, 12, false, w, nil, muted, "right")
            else
                body[#body + 1] = H:new{ align = "center", text("BookOrbit", 16, true, math.floor(w * .6)),
                    text(source, 12, false, w - math.floor(w * .6), nil, muted, "right") }
            end
            body[#body + 1] = space(10)
            local line, focus, used, lines, visible = H:new{ align = "center" }, {}, 0, 1, 0
            local function flush()
                if #focus > 0 then body[#body + 1] = line; self.layout[#self.layout + 1] = focus; body[#body + 1] = space(7) end
                line, focus, used = H:new{ align = "center" }, {}, 0
            end
            for i, pill in ipairs(section.pills) do
                if not pill.link then
                    local probe = require("ui/widget/textwidget"):new{ text = clean(pill.label, 800), face = Font:getFace("cfont", 13) }
                    local width = math.min(w, probe:getSize().w + px(24)); probe:free()
                    if used > 0 and used + px(8) + width > w then flush(); lines = lines + 1 end
                    if lines > 2 then break end
                    local b = button("tag:" .. section_i .. ":" .. i, pill.label, width, pill.on_tap, false, pill.on_hold,
                        nil, { size = 13, radius = 20, height = 24 })
                    if used > 0 then line[#line + 1] = gap(8); used = used + px(8) end
                    line[#line + 1] = b; focus[#focus + 1] = b; used = used + width; visible = visible + 1
                end
            end
            flush()
            if visible == 0 then
                local note = section_i > 1 and _("Open tag tools to load BookOrbit tags.")
                    or not book.filepath:lower():match("%.epub$") and _("Genres and collections are available in tag tools.")
                    or section.loaded and _("No separate EPUB tags. Genres and collections are available in tag tools.")
                    or _("EPUB tags are not cached yet. Open tag tools to read them.")
                body[#body + 1] = text(note, 13, false, w, nil, muted)
            end
            body[#body + 1] = space(8)
        end
        -- Explicit refresh, online loads and similarity tools stay in Tags.
        body[#body + 1] = rowButton("tags", _("View all tags"), "tags"); body[#body + 1] = space(20)
        body[#body + 1] = rule(w); body[#body + 1] = space(10)
        local more, more_focus = H:new{ align = "center" }, {}
        local morew = math.floor(w / 3)
        for _i, action in ipairs{{ "reviews", "Reviews" }, { "information", "File information" }, { "cover", "Cover" }} do
            local b = button(action[1], _(action[2]), morew, function() self:openTab(action[1]) end, false, nil, nil,
                { size = 13, plain = true, height = 24 })
            more[#more + 1] = b; more_focus[#more_focus + 1] = b
        end
        body[#body + 1] = more; self.layout[#self.layout + 1] = more_focus
        self.body_focus.to = #self.layout
        local footer = V:new{ align = "left" }
        if not fixed_hero then
            local quick = button("read", read_copy, inner, open, true, nil, nil, { height = 28, pad_v = 4 })
            footer[#footer + 1] = space(8); footer[#footer + 1] = quick
            self.layout[#self.layout + 1] = { quick }
        end
        local maxh = math.max(1, sh - 2 * pad - top:getSize().h - footer:getSize().h)
        self.cropping_widget = Scroll:new{ dimen = Geom:new{ w = inner, h = maxh }, show_parent = self, body }
        self[1] = Frame:new{ padding = pad, margin = 0, bordersize = 0, background = BB.COLOR_WHITE,
            V:new{ align = "left", top, self.cropping_widget, footer } }
        self.dimen = Geom:new{ x = 0, y = 0, w = sw, h = sh }
        self.ges_events.BookOverviewInput = {}
        for _i, gesture in ipairs{ "tap", "hold", "hold_release", "swipe", "multiswipe", "pan", "pan_release" } do
            self.ges_events.BookOverviewInput[#self.ges_events.BookOverviewInput + 1] =
                require("ui/gesturerange"):new{ ges = gesture, range = self.dimen }
        end
        self.key_events.Close = {{ "Back" }, { "Esc" }}
        self.selected = { x = 1, y = 1 }
    end
    function Page:init()
        self.navigation = UI._simpleui_navigation_generation
        if owner._orbituiDetailCover then
            local success, bb, owned = pcall(owner._orbituiDetailCover, owner, book, px(132))
            if success and bb then
                local valid, cw, ch = pcall(function() return bb:getWidth(), bb:getHeight() end)
                if valid and type(cw) == "number" and type(ch) == "number" and cw > 0 and ch > 0 then self.cover, self.owned_cover = bb, owned
                elseif owned then bb:free() end
            end
        end
        self:rebuild()
    end
    local page = Page:new{}; UI:show(page); return page
end

-- Content drafts touch one native collection only, never book files, metadata,
-- favourites, remote lists or the membership of any other collection.
function M.collectionDraft(name, collections)
    local original = collections.coll[name]
    local settings = collections.coll_settings[name]
    if not original or not settings or name == collections.default_collection_name
            or (settings.folders and next(settings.folders)) then return nil, "managed" end
    local baseline, changes = {}, {}
    for file in pairs(original) do baseline[file] = true end
    local draft = { changes = changes, baseline = baseline }
    function draft:contains(file)
        if changes[file] ~= nil then return changes[file] end
        return baseline[file] == true
    end
    function draft:toggle(file)
        local value = not self:contains(file)
        if value == (baseline[file] == true) then changes[file] = nil
        else changes[file] = value end
    end
    function draft:counts()
        local add, remove = 0, 0
        for _file, value in pairs(changes) do
            if value then add = add + 1 else remove = remove + 1 end
        end
        return add, remove
    end
    function draft:save()
        if collections.coll[name] ~= original or collections.coll_settings[name] ~= settings
                or (settings.folders and next(settings.folders)) then return nil, "conflict" end
        local attrs = {}
        for file, value in pairs(changes) do
            if (original[file] ~= nil) ~= (baseline[file] == true) then return nil, "conflict" end
            if value then
                attrs[file] = require("libs/libkoreader-lfs").attributes(file)
                if not attrs[file] or attrs[file].mode ~= "file" then return nil, "missing" end
            end
        end
        if next(changes) == nil then return true end
        local backup = {}
        for file, entry in pairs(original) do backup[file] = entry end
        local ok, err = pcall(function()
            for file, value in pairs(changes) do
                if value then collections:addItem(file, name, attrs[file])
                else collections:removeItem(file, name, true) end
            end
            collections:write({ [name] = true })
        end)
        if not ok then
            -- Restore in-memory state on a native write error; keep the draft
            -- open so the reader can retry/cancel. Native storage owns disk IO.
            for file in pairs(original) do original[file] = nil end
            for file, entry in pairs(backup) do original[file] = entry end
            require("logger").warn("OrbitUI collection save:", err)
            return nil, "write"
        end
        return true
    end
    return draft
end

function M.collection(name, opts)
    opts = opts or {}
    local _ = require("core/orbitui_i18n")
    local UI = require("ui/uimanager")
    local Modal = require("lib/bookshelf_library_modal")
    local text_ok, Text = pcall(require, "infra/sui_text")
    local display_name = text_ok and Text.truncate(name, 48) or name
    local collections = require("readcollection")
    local draft = M.collectionDraft(name, collections)
    if not draft then
        Context.notify(_("This collection is managed by KOReader. Use its collection settings.")); return
    end
    local Repo = require("lib/bookshelf_book_repository")
    local Search = require("core/orbitui_search")
    local records, known, visible, query, tab, sort = {}, {}, {}, "", "members", "title"
    local modal, retired = nil, false
    local navigation = UI._simpleui_navigation_generation
    local function current() return not retired and navigation == UI._simpleui_navigation_generation end
    local function add(records_to_add)
        for _i, book in ipairs(records_to_add or {}) do
            local file = book.filepath
            if type(file) == "string" and file:sub(1, 1) == "/" and not known[file] then
                known[file] = book; records[#records + 1] = book
            end
        end
    end
    local ok, books = pcall(Repo.getBySource, { kind = "collection", id = name }, nil, nil,
        0, math.huge, nil, { light_only = true })
    if not ok then Context.notify(_("Could not load books.")); return end
    add(books)
    -- Keep missing/out-of-root entries removable; never drop them on Save.
    for file, entry in pairs(collections.coll[name]) do
        add({ { filepath = file, title = entry.text or file:match("([^/]+)$") } })
    end
    local function recompute()
        visible = {}
        local q = Search.lower(query)
        for _i, book in ipairs(records) do
            local file = book.filepath
            local author = book.author or book.authors or ""
            if type(author) == "table" then author = table.concat(author, ", ") end
            local text = Search.lower((book.title or file) .. " " .. author .. " " .. file)
            local include = tab == "members" and (draft.baseline[file] or draft:contains(file))
                or tab == "add" and not draft.baseline[file] and q ~= ""
                or tab == "changes" and draft.changes[file] ~= nil
            local matches = true
            for word in q:gmatch("%S+") do
                if not text:find(word, 1, true) then matches = false; break end
            end
            if include and matches then visible[#visible + 1] = book end
        end
        Search.sortBooks(visible, sort, query)
    end
    local function close() if current() then modal:onClose() end end
    local views = { { key = "members", label = _("In collection") },
        { key = "add", label = _("Add books") }, { key = "changes", label = _("Changes") } }
    local function save()
        if not current() then return end
        local saved, err = draft:save()
        if not saved then
            Context.notify(_(err == "conflict" and "This collection changed. Close and reopen the editor."
                or err == "missing" and "A selected book is no longer available. No changes were saved."
                or "Could not save the collection. Your draft is still open.")); return
        end
        close()
        Repo.invalidateBookCache("collections")
        Context.refresh()
        if opts.on_saved then opts.on_saved() end
        Context.notify(_("Collection updated."))
    end
    recompute()
    modal = Modal:new{ _sui_keep_homescreen = true, config = {
        title = _("Manage books"),
        sheet = { subtitle = display_name,
            status = function()
                local plus, minus = draft:counts()
                return string.format(_("%d to add · %d to remove. Changes apply only when you Save."), plus, minus)
            end,
            filters = {{ title = _("Sort by"), label_func = function() return _(sort == "title" and "Title" or "Author") end,
                on_tap = function()
                    if not current() then return end
                    sort = sort == "title" and "author" or "title"
                    modal.page = 1; recompute(); modal:refresh()
                end }},
            actions = function() return {
                { label = _("Cancel"), on_tap = close },
                { label = _("Save"), primary = true, on_tap = save,
                    enabled_when = function() return current() and next(draft.changes) ~= nil end },
            } end,
        },
        tabs = views,
        on_tab_change = function(key)
            if not current() then return end
            tab, query = key, ""
            recompute()
        end,
        search_placeholder = function() return _("Title, author or filename") end,
        search_min_chars = 1,
        on_search_submit = function(value)
            if not current() then return end
            value = value or "" -- native clear/short-query callback supplies nil
            if tab == "add" and value:find("%S") then
                local success, matches = pcall(Repo.searchBooks, value, nil)
                if not success then Context.notify(_("Could not load books.")); return end
                add(matches)
            end
            query = value; recompute()
        end,
        grid_cols = 1, cells_per_page = 5,
        empty_state = function(width, height)
            local copy = tab == "changes" and query == "" and _("No changes to show.")
                or tab == "add" and query == "" and _("Search to find books to add.") or _("No matches.")
            return Modal.sheetRow({ title = copy, chevron = false }, { w = width, h = height })
        end,
        item_count = function() return #visible end,
        item_at = function(index) return visible[index] end,
        cell_renderer = function(book, dimen)
            local author = book.author or book.authors
            if type(author) == "table" then author = table.concat(author, ", ") end
            local change = draft.changes[book.filepath]
            local checked
            if change == nil then checked = draft:contains(book.filepath) end
            return Modal.sheetRow({ title = book.title or book.filepath, subtitle = author, cover = true,
                file = book.filepath, checked = checked,
                trailing = change == false and _("To remove") or change == true and _("To add") or nil }, dimen)
        end,
        on_cell_tap = function(book)
            if not current() then return end
            draft:toggle(book.filepath); recompute(); modal:refresh()
        end,
        on_closed = function() retired = true end,
    } }
    UI:show(modal)
    return modal, draft
end

local function readerCallable(fn)
    local mt = type(fn) == "table" and getmetatable(fn)
    return type(fn) == "function" or type(mt) == "table" and type(mt.__call) == "function"
end
local function readerPlugin(ui, name)
    local plugin = rawget(ui, name)
    local loader = package.loaded.pluginloader
    if not plugin and loader and readerCallable(loader.getPluginInstance) then
        local ok, found = pcall(loader.getPluginInstance, loader, name)
        if ok then plugin = found end
    end
    if type(plugin) == "table" and plugin.ui == ui and plugin.disabled ~= true and plugin._disabled ~= true then
        return plugin
    end
end

local highlight_key = "orbitui_highlight_menu_order"
local highlight_pin = "02_orbitui_pin_reference"
local highlight_more = "zz_orbitui_highlight_more"
local highlight_back = "00_orbitui_highlight_back"
local highlight_edit = "zzz_orbitui_highlight_customize"
local koa_slot_format = "90_%02d_koassistant_slot"
local koa_first_slot = koa_slot_format:format(1)
local koa_action_prefix = "orbitui:koassistant:"
local highlight_default = { "01_select", "02_highlight", highlight_pin, "03_copy", "04_add_note", "06_dictionary" }
local highlight_labels = {
    ["01_select"] = "Select", ["02_highlight"] = "Highlight", [highlight_pin] = "Pin reference",
    ["03_copy"] = "Copy", ["04_add_note"] = "Add note", ["05_wikipedia"] = "Wikipedia",
    ["06_dictionary"] = "Dictionary", ["07_translate"] = "Translate", ["12_search"] = "Search",
}
local conditional_highlight_labels = {
    ["08_share_text"] = "Share Text", ["09_view_html"] = "View HTML",
    ["10_user_dict"] = "Hyphenate", ["11_follow_link"] = "Follow Link",
}
local observed_highlight_labels = setmetatable({}, { __mode = "k" })

local function highlightActionId(id)
    return type(id) == "string" and #id > 0 and #id <= 128 and not id:find("%c")
        and id ~= highlight_back and id ~= highlight_more and id ~= highlight_edit
        and not id:match("^90_%d+_koassistant_slot$")
end

local function koaHighlightIds(reader, registered)
    if not registered[koa_first_slot] then return {} end
    local plugin = readerPlugin(reader, "koassistant")
    local service = plugin and plugin.action_service
    local resolve = type(service) == "table" and service.getHighlightMenuActionObjects
    if not readerCallable(resolve) then return {} end
    local ok, actions = pcall(resolve, service, true, reader.document.file)
    local ids = {}
    if ok and type(actions) == "table" then
        for i, action in ipairs(actions) do
            local slot = koa_slot_format:format(i)
            if registered[slot] and type(action) == "table" and type(action.id) == "string" and action.id ~= "" then
                local id = koa_action_prefix .. action.id
                if highlightActionId(id) then ids[slot] = id end
            end
        end
    end
    return ids
end

local function rememberHighlightLabel(labels, id, slot, text, registered)
    if id and type(text) == "string" and #text <= 160 and text:find("%S") then
        labels[id] = { text = text:gsub("%s+", " "), slot = slot, factory = registered[slot] }
    end
end

local function observeHighlightActions(highlight, registered, rendered)
    local dialog = highlight.highlight_dialog
    local layout = dialog and dialog.buttontable and dialog.buttontable.buttons_layout
    local visible_text = {}
    for i, row in ipairs(dialog and dialog.buttons or {}) do
        local widgets = layout and layout[i]
        for j, button in ipairs(row) do
            -- Some plugins supply text_func instead of text. Use the native button's resolved label.
            local widget = widgets and widgets[j]
            visible_text[button] = widget and widget.text or button.text
        end
    end
    local labels, koa_ids = {}, nil
    for slot, button in pairs(rendered) do
        local text = visible_text[button]
        if type(text) == "string" and #text <= 160 and text:find("%S") then
            local id = slot
            if slot:match("^90_%d+_koassistant_slot$") then
                koa_ids = koa_ids or koaHighlightIds(highlight.ui, registered)
                id = koa_ids[slot]
            end
            rememberHighlightLabel(labels, id, slot, text, registered)
        end
    end
    observed_highlight_labels[registered] = labels
end

local function highlightOrder()
    local saved = G_reader_settings and G_reader_settings:readSetting(highlight_key)
    if type(saved) ~= "table" or #saved > #highlight_default then return highlight_default end
    local seen = {}
    local count = #saved
    for i, id in pairs(saved) do
        if type(i) ~= "number" or i < 1 or i > count or i % 1 ~= 0
                or not highlightActionId(id) or seen[id] then return highlight_default end
        seen[id] = true
    end
    for i = 1, count do if not saved[i] then return highlight_default end end
    return saved
end

-- FingerTips uses the same bar builder on release and after a handle
-- drag. Let it resolve applicable buttons and own the widget and gestures.
-- Only a highlight instance attached to OrbitUI supplies a page layout.
local function attachFingerTips(highlight, edit)
    local bundled = highlight.ui and highlight.ui._orbitui_fingertips
    local Bar = bundled and package.loaded["orbitui/fingertips/bar"] or package.loaded.fingertips_bar
    if type(Bar) ~= "table" or not readerCallable(Bar.makeSets) or not readerCallable(Bar.nextSet) then return end
    if not Bar._orbitui_make_sets then
        local original = Bar.makeSets
        function Bar:makeSets(...)
            local layout = self.hl and self.hl._orbitui_fingertips_layout
            if layout and type(self.actions) == "table" then return layout(self) end
            return original(self, ...)
        end
        Bar._orbitui_make_sets = true
    end
    local function layout(bar)
        local registered = highlight._highlight_buttons
        local koa_ids = koaHighlightIds(highlight.ui, registered)
        local buttons, labels = {}, {}
        for _, entry in ipairs(bar.actions) do
            local id = koa_ids[entry.id] or entry.id
            buttons[id] = entry.button
            if highlightActionId(id) and not highlight_labels[id] then
                local label = entry.button.text
                if not label and entry.button.text_func then
                    local ok, value = pcall(entry.button.text_func)
                    if ok then label = value end
                end
                rememberHighlightLabel(labels, id, entry.id, label, registered)
            end
        end
        observed_highlight_labels[registered] = labels
        local first, rest = {}, {}
        for _, id in ipairs(highlightOrder()) do
            if buttons[id] then
                first[#first + 1] = buttons[id]
                buttons[id] = nil
            end
        end
        for _, entry in ipairs(bar.actions) do
            if buttons[koa_ids[entry.id] or entry.id] then rest[#rest + 1] = entry.button end
        end
        local _ = require("core/orbitui_i18n")
        rest[#rest + 1] = { text = _("Customize text selection menu"), callback = edit }
        local sets = #first > 0 and { first } or {}
        for i = 1, #rest, 7 do
            local page = {}
            for j = i, math.min(i + 6, #rest) do page[#page + 1] = rest[j] end
            sets[#sets + 1] = page
        end
        bar.sets, bar.rows, bar.cols = sets, 2, 4
        if #sets > 1 then
            local more = { text = _("More…"), callback = function()
                require("ui/uimanager"):nextTick(function()
                    if highlight.highlight_dialog == bar then bar:nextSet() end
                end)
            end }
            for _, page in ipairs(sets) do page[#page + 1] = more end
        end
    end
    highlight._orbitui_fingertips_layout = layout
    return layout
end

-- KOReader uses the same translated label/key pairs in the new-highlight,
-- existing-highlight and book-default pickers. Give only this reader a copy.
local highlight_names_key = "orbitui_highlight_names"
function M.applyHighlightNames(highlight)
    if not highlight or type(highlight.highlight_colors) ~= "table" then return end
    local names = G_reader_settings:readSetting(highlight_names_key)
    if type(names) ~= "table" or not next(names) then
        if highlight._orbitui_native_colors then
            highlight.highlight_colors = highlight._orbitui_original_colors
            highlight._orbitui_native_colors, highlight._orbitui_original_colors = nil, nil
        end
        return
    end
    if not highlight._orbitui_native_colors then
        highlight._orbitui_original_colors = rawget(highlight, "highlight_colors")
        highlight._orbitui_native_colors = highlight.highlight_colors
    end
    local colors = {}
    for i, pair in ipairs(highlight._orbitui_native_colors) do
        local name = names[pair[2]]
        if type(name) == "string" and name:find("%S") then
            local labeled = {}
            for k, v in pairs(pair) do labeled[k] = v end
            labeled[1], colors[i] = name, labeled
        else colors[i] = pair end
    end
    highlight.highlight_colors = colors
end

local function highlightNameItems(highlight, changed, live)
    local _ = require("core/orbitui_i18n")
    local UI = require("ui/uimanager")
    local rows = {}
    for _i, pair in ipairs(highlight._orbitui_native_colors or highlight.highlight_colors) do
        local key, label = pair[2], pair[1]
        rows[#rows + 1] = {
            text_func = function()
                local names = G_reader_settings:readSetting(highlight_names_key)
                local name = type(names) == "table" and names[key]
                return type(name) == "string" and label .. " · " .. name or label
            end,
            callback = function(menu)
                local names = G_reader_settings:readSetting(highlight_names_key)
                local dialog
                dialog = require("ui/widget/inputdialog"):new{
                    title = label, input = type(names) == "table" and names[key] or "",
                    input_hint = label, buttons = {{
                        { text = _("Cancel"), callback = function() UI:close(dialog) end },
                        { text = _("Save"), is_enter_default = true, callback = function()
                            local fresh = G_reader_settings:readSetting(highlight_names_key)
                            local updated = {}
                            if type(fresh) == "table" then for k,v in pairs(fresh) do updated[k] = v end end
                            local value = dialog:getInputText():gsub("%s+", " "):match("^%s*(.-)%s*$")
                            updated[key] = value ~= "" and value or nil
                            G_reader_settings:saveSetting(highlight_names_key, updated)
                            if live then M.applyHighlightNames(live) end
                            UI:close(dialog)
                            if menu and menu.updateItems then menu:updateItems() else changed() end
                        end },
                    }},
                }
                UI:show(dialog)
                dialog:onShowKeyboard()
            end,
        }
    end
    return rows
end

function M.highlightMenuItems(changed)
    local _ = require("core/orbitui_i18n")
    local R = package.loaded["apps/reader/readerui"]
    local highlight = R and R.instance and R.instance.highlight
    local registered = highlight and highlight._highlight_buttons
    local observed = registered and observed_highlight_labels[registered]
    local labels, ids = {}, {}
    for id, name in pairs(highlight_labels) do labels[id] = _(name) end
    for id, name in pairs(conditional_highlight_labels) do
        if registered and registered[id] then labels[id] = _(name) end
    end
    for id, entry in pairs(observed or {}) do
        if entry.factory == registered[entry.slot] then labels[id] = entry.text end
    end
    for id in pairs(labels) do ids[#ids + 1] = id end
    table.sort(ids)
    local active = highlightOrder()
    local function save(id, position)
        if not G_reader_settings or highlightOrder() ~= active then return end
        local order = {}
        for i, action in ipairs(active) do order[i] = action end
        if not id then
            table.remove(order, position)
        else
            for i, action in ipairs(order) do
                if action == id then order[i] = order[position]; break end
            end
            order[position] = id
        end
        G_reader_settings:saveSetting(highlight_key, order)
        changed()
    end
    local function picker(position)
        local rows = {}
        if active[position] then
            rows[1] = { text = _("Remove"), callback = function() save(nil, position) end }
        end
        for _, id in ipairs(ids) do
            local action = id
            local elsewhere
            for i, current in ipairs(active) do if current == action then elsewhere = i; break end end
            if active[position] or not elsewhere then
                rows[#rows + 1] = { text = labels[action], radio = true,
                    checked_func = function() return active[position] == action end,
                    callback = function()
                        if active[position] ~= action then save(action, position) end
                    end }
            end
        end
        return rows
    end
    local rows = { { text = _("Tap a slot to change its action."), enabled = false } }
    for position, id in ipairs(active) do
        local slot = position
        local label = labels[id] or string.format(_("Unavailable action (%s)"), id)
        rows[#rows + 1] = { text = string.format("%d. %s", slot, label),
            sub_item_table_func = function() return picker(slot) end }
    end
    if #active < #highlight_default then
        rows[#rows + 1] = { text = _("Add action…"),
            sub_item_table_func = function() return picker(#active + 1) end }
    end
    rows[#rows + 1] = { text = _("Restore defaults"), enabled_func = function() return active ~= highlight_default end,
        callback = function()
            if not G_reader_settings or highlightOrder() ~= active then return end
            G_reader_settings:delSetting(highlight_key)
            changed()
        end }
    local palette = highlight
    if not palette then
        local ok, class = pcall(require, "apps/reader/modules/readerhighlight")
        if ok then palette = class end
    end
    if palette and type(palette.highlight_colors) == "table" then
        rows[#rows + 1] = { text = _("Highlight color names"),
            sub_item_table_func = function() return highlightNameItems(palette, changed, highlight) end }
    end
    rows[#rows + 1] = { text = _("About the text selection menu"), callback = function()
        Context.notify(_("Choose an action for each position. Choosing one already in the menu swaps the two.")
            .. "\n\n" .. _("To choose from the actions your plugins offer, select text and open More…, then customize the menu from there."))
    end }
    return rows
end

-- Reader reference drawer. Kept lazy in this existing book-panel adapter to
-- retain the API-1 installed path budget. No Aleph implementation or assets.
function M.readerPins()
    if M._reader_pins then return M._reader_pins end
    local P = {}
    M._reader_pins = P
    local _ = require("core/orbitui_i18n")
    local UI = require("ui/uimanager")
    local states = setmetatable({}, { __mode = "k" })
    local KEY, BUTTON, LIMIT = "orbitui_reader_pins", highlight_pin, 12
    local function notify(text) Context.notify(_(text)) end
    local function integer(n, max)
        return type(n) == "number" and n >= 1 and n <= (max or 1e9) and n == math.floor(n)
    end
    local function short(s, max) return type(s) == "string" and #s > 0 and #s <= max end
    local function truncate(text, n)
        while n > 0 do
            local next_byte = text:byte(n + 1)
            if not next_byte or next_byte < 128 or next_byte >= 192 then break end
            n = n - 1
        end
        return text:sub(1, n)
    end
    local function live(s)
        local R = package.loaded["apps/reader/readerui"]
        local top = UI:getTopmostVisibleWidget()
        local name = top and top.name
        if name == "bookshelf" or name == "homescreen" or name == "filemanager" then return false end
        return not s.closed and not s.sleeping and s.ui.document == s.document
            and s.ui.doc_settings == s.settings and (not R or R.instance == s.ui)
            and UI:isWidgetShown(s.ui)
    end
    local function store(s)
        local data = s.settings:readSetting(KEY)
        if data == nil then return { version = 1, next_id = 1, entries = {} } end
        -- Unknown/corrupt versions are preserved, not repaired or overwritten.
        if type(data) ~= "table" or data.version ~= 1 or not integer(data.next_id)
                or type(data.entries) ~= "table" or #data.entries > LIMIT then return end
        local seen, count = {}, 0
        for k, entry in pairs(data.entries) do
            if not integer(k, #data.entries) or type(entry) ~= "table" or not integer(entry.id)
                    or seen[entry.id] or entry.id >= data.next_id
                    or (entry.engine ~= "rolling" and entry.engine ~= "paging")
                    or (entry.engine == "rolling" and not short(entry.location, 4096))
                    or (entry.engine == "paging" and not integer(entry.location))
                    or (entry.kind ~= "page" and entry.kind ~= "text" and entry.kind ~= "image")
                    or (entry.kind == "text" and not short(entry.text, 4096))
                    or (entry.text ~= nil and not short(entry.text, 4096))
                    or (entry.digest ~= nil and not short(entry.digest, 256)) then return end
            if entry.kind == "image" and (not short(entry.image_key, 64) or #entry.image_key ~= 64
                    or entry.image_key:find("[^0-9a-f]") or not integer(entry.slot, LIMIT)) then return end
            seen[entry.id] = true
            count = count + 1
        end
        if count ~= #data.entries then return end
        return data
    end
    local function clone(data)
        local result = { version = 1, next_id = data.next_id, entries = {} }
        for i, entry in ipairs(data.entries) do
            local copy = {}; for k, v in pairs(entry) do copy[k] = v end
            result.entries[i] = copy
        end
        return result
    end
    local function save(s, data)
        if not live(s) then return false end
        local ok, result = pcall(s.settings.saveSetting, s.settings, KEY, data)
        if not ok or result == false then notify("Could not save the reference. Nothing was removed."); return false end
        -- Only this namespaced setting; native ReaderUI owns normal flushing.
        return true
    end
    local function page(s, entry)
        if (s.ui.rolling and "rolling" or "paging") ~= entry.engine then return end
        local digest = s.settings:readSetting("partial_md5_checksum")
        if entry.digest and entry.digest ~= digest then return end
        local ok, p = pcall(function()
            local n = entry.engine == "rolling" and s.document:getPageFromXPointer(entry.location) or entry.location
            return integer(n) and n <= s.document:getPageCount() and n or nil
        end)
        if ok then return p end
    end
    local function snapshotPath(entry)
        local dir = require("datastorage"):getSettingsDir()
        local fs = require("libs/libkoreader-lfs")
        for _, part in ipairs{ "orbitui", "reader-pins", entry.image_key } do
            dir = dir .. "/" .. part
            local a = fs.symlinkattributes(dir)
            if not a or a.mode ~= "directory" then return end
        end
        return dir .. "/slot" .. entry.slot .. ".png"
    end
    local function removeSnapshot(entry)
        if entry.kind ~= "image" then return end
        local path = snapshotPath(entry)
        if not path then return end
        local attrs = require("libs/libkoreader-lfs").symlinkattributes(path)
        if attrs and attrs.mode == "file" then os.remove(path) end
    end
    local function releasePreview(w)
        local child = w.preview and w.preview[1]
        if child and child.free then child:free() end
        if w.bb then w.bb:free(); w.bb = nil end
    end
    local function cancelPreview(s)
        if s.batch and s.ui.thumbnail then s.ui.thumbnail:cancelPageThumbnailRequests(s.batch) end
        s.batch = nil
    end
    local function closeWindow(s, key)
        local w = s[key]
        if w then s[key] = nil; UI:close(w) end
    end
    local function track(s, key, widget)
        s[key] = widget
        local original = widget.onCloseWidget
        widget.onCloseWidget = function(this, ...)
            if s[key] == this then s[key] = nil end
            if original then return original(this, ...) end
        end
        return widget
    end
    function P.disarm(s)
        if s.expiry then UI:unschedule(s.expiry); s.expiry = nil end
        s.armed = nil
        if s.hold_wrapper and s.ui.highlight.onHold == s.hold_wrapper then
            s.ui.highlight.onHold = s.hold_original
        end
        s.hold_wrapper, s.hold_original = nil, nil
    end
    function P.retire(ui, detach)
        local s = states[ui]; if not s then return end
        P.disarm(s); cancelPreview(s)
        for _, key in ipairs{ "viewer", "drawer", "list", "confirm" } do closeWindow(s, key) end
        if detach then
            s.closed = true
            local h = ui.highlight
            if h and h._highlight_buttons and h._highlight_buttons[BUTTON] == s.button then
                h:removeFromHighlightDialog(BUTTON)
            end
            if h and s.menu_wrapper and h.onShowHighlightMenu == s.menu_wrapper then
                h.onShowHighlightMenu = s.menu_original
            end
            if h and h._orbitui_fingertips_layout == s.fingertips_layout then h._orbitui_fingertips_layout = nil end
            states[ui] = nil
        end
    end
    function P.event(handler, ui)
        local s = states[ui]; if not s then return end
        if handler == "onCloseDocument" or handler == "onTeardown" then P.retire(ui, true)
        elseif handler == "onSuspend" then P.retire(ui); s.sleeping = true
        elseif handler == "onResume" then s.sleeping = false -- never reopen a retired panel
        elseif handler == "onSetRotationMode" or handler == "onScreenResize"
                or handler == "onChangeSize" or handler == "onDocumentRerendered"
                or handler == "onShowBookshelf" or handler == "onOpenBookshelfProfile"
                or handler == "onShowHomescreen" or handler == "onGoHome" then P.retire(ui) end
    end
    local function capture(s, text, location)
        if not live(s) then return end
        local engine = s.ui.rolling and "rolling" or "paging"
        if not location then
            local ok, current = pcall(function()
                return s.ui.rolling and s.document:getXPointer() or s.ui:getCurrentPage()
            end)
            if not ok then return end
            location = current
        end
        if (engine == "rolling" and not short(location, 4096)) or (engine == "paging" and not integer(location)) then return end
        local ok_page, page = pcall(function()
            return engine == "rolling" and s.document:getPageFromXPointer(location) or location
        end)
        return { engine = engine, location = location, page_hint = ok_page and integer(page) and page or nil,
            kind = text and "text" or "page",
            text = text and truncate(text, 4096) or nil, digest = s.settings:readSetting("partial_md5_checksum") }
    end
    local function append(s, entry)
        local data = store(s)
        if not data then notify("Saved references use an unsupported format. They were left untouched."); return false end
        for _, old in ipairs(data.entries) do
            if entry.kind ~= "image" and old.kind == entry.kind and old.engine == entry.engine
                    and old.location == entry.location and old.text == entry.text then
                notify("This reference is already pinned."); return false
            end
        end
        if #data.entries >= LIMIT or data.next_id >= 1e9 then notify("This book already has 12 references. Remove one first."); return false end
        data = clone(data); entry.id = data.next_id; data.next_id = data.next_id + 1
        table.insert(data.entries, entry)
        if save(s, data) then notify("Reference pinned. Open Pinned references in the reading menu."); return true end
        return false
    end
    function P.pin(ui, text, location)
        if text ~= nil and (type(text) ~= "string" or #text == 0) then return false end
        local s = P.attach(ui)
        local entry = s and capture(s, text, location)
        return entry and append(s, entry) or false
    end
    local function imageSnapshot(s, position)
        local entry = capture(s); if not entry then return false end
        local data = store(s)
        if not data then notify("Saved references use an unsupported format. They were left untouched."); return false end
        if #data.entries >= LIMIT then notify("This book already has 12 references. Remove one first."); return false end
        local image, scaled, filename
        local ok = pcall(function()
            image = s.document:getImageFromPosition(position, false, false)
            assert(image and type(image) ~= "function" and image.getWidth and image.getHeight, "No static image")
            local w, h = image:getWidth(), image:getHeight()
            assert(integer(w, 16384) and integer(h, 16384) and w * h <= 4 * 1024 * 1024, "Image too large")
            local ratio = math.min(1, 1024 / w, 1024 / h)
            scaled = require("ui/renderimage"):scaleBlitBuffer(image,
                math.max(1, math.floor(w * ratio)), math.max(1, math.floor(h * ratio)), false)
            assert(scaled, "Scaling failed")
            entry.image_key = require("ffi/sha2").sha256(s.document.file)
            local fs = require("libs/libkoreader-lfs")
            local dir = require("datastorage"):getSettingsDir()
            for _, part in ipairs{ "orbitui", "reader-pins", entry.image_key } do
                dir = dir .. "/" .. part
                local a = fs.symlinkattributes(dir)
                assert(not a or a.mode == "directory", "Snapshot folder is not a plain directory")
                if not a then assert(fs.mkdir(dir), "Cannot create snapshot folder") end
            end
            for slot = 1, LIMIT do
                entry.slot = slot
                local path = snapshotPath(entry)
                if not fs.symlinkattributes(path) then filename = path; break end
            end
            assert(filename, "Snapshot slots full")
            assert(scaled:writePNG(filename) ~= false, "PNG write failed")
            local attr = fs.symlinkattributes(filename)
            assert(attr and attr.mode == "file" and attr.size > 0 and attr.size <= 2 * 1024 * 1024, "Snapshot too large")
        end)
        if scaled and scaled ~= image then scaled:free() end
        if type(image) == "function" then pcall(image, false) -- defensive scalable-image release
        elseif image and image.free then image:free() end
        if not ok then
            if filename then os.remove(filename) end -- only the newly created, never adopted, file
            notify("Could not pin this image. Use Pin current page instead. Static EPUB images up to 4 megapixels are supported.")
            return false
        end
        entry.kind = "image"
        if append(s, entry) then return true end
        removeSnapshot(entry)
        return false
    end
    function P.armImage(ui)
        local s = P.attach(ui)
        if not s or not live(s) or not ui.rolling or not ui.highlight
                or type(ui.highlight.onHold) ~= "function" then return false end
        local arm = {}
        P.retire(ui); s.armed = arm
        local generation = UI._simpleui_navigation_generation
        local highlight = ui.highlight
        s.hold_original = highlight.onHold
        local original = s.hold_original
        local wrapper
        wrapper = function(this, ...)
            if s.armed ~= arm then return original(this, ...) end
            local _arg, ges = ...
            P.disarm(s)
            if not live(s) or generation ~= UI._simpleui_navigation_generation then return false end
            local pos = ges and ges.pos and ui.view:screenToPageTransform(ges.pos)
            if not pos then notify("No image here. Try Pin current page instead."); return true end
            imageSnapshot(s, pos)
            return true
        end
        s.hold_wrapper = wrapper; highlight.onHold = wrapper
        s.expiry = function() if s.armed == arm then P.disarm(s) end end
        UI:scheduleIn(30, s.expiry)
        notify("Long-press an EPUB image within 30 seconds to pin a local copy. Ordinary image viewing is unchanged afterwards.")
        return true
    end
    function P.attach(ui)
        if not ui or not ui.document or not ui.doc_settings then return end
        if states[ui] then return states[ui] end
        local s = { ui = ui, document = ui.document, settings = ui.doc_settings }
        states[ui] = s
        local h = ui.highlight
        if h and h.addToHighlightDialog and h.removeFromHighlightDialog
                and h._highlight_buttons and not h._highlight_buttons[BUTTON] then
            s.button = function(this)
                return { text = _("Pin reference"), callback = function()
                    if not live(s) then return end
                    local selected = this.selected_text
                    if not selected or not short(selected.text, 65536) then return end
                    local loc = s.ui.rolling and type(selected.pos0) == "string" and selected.pos0 or nil
                    if not P.pin(ui, selected.text, loc) then return end
                    if this.highlight_dialog then UI:close(this.highlight_dialog); this.highlight_dialog = nil end
                    this:clear()
                end }
            end
            h:addToHighlightDialog(BUTTON, s.button)
            if h._highlight_buttons["02_highlight"] and type(h.onShowHighlightMenu) == "function"
                    and not h._highlight_buttons[highlight_more] then
                local native = h.onShowHighlightMenu
                s.menu_original = rawget(h, "onShowHighlightMenu")
                local function edit()
                    if not live(s) or not h.selected_text then return end
                    h:onClose()
                    require("adapters/orbitui_settings").open("highlight_menu")
                end
                s.fingertips_layout = attachFingerTips(h, edit)
                local fingertips_inside = s.fingertips_layout and h._fingertips_wrapped
                local show
                show = function(this, index, expanded)
                    if not live(s) or not this.selected_text then return native(this, index) end
                    if index == nil and not expanded then
                        local ft = ui._orbitui_fingertips or readerPlugin(ui, "fingertips")
                        if ft and ft.enabled then
                            -- With lift only, let the next handler see all registered actions.
                            if ft.show_menu == false then return native(this, index) end
                            if fingertips_inside and this.hold_pos and readerCallable(ft.getLineBoxes) then
                                local ok, boxes = pcall(ft.getLineBoxes, ft)
                                if ok and boxes then return native(this, index) end
                            end
                        end
                    end
                    local all = this._highlight_buttons
                    local subset, rendered = {}, {}
                    if expanded then
                        for id, spec in pairs(all) do
                            if type(id) == "string" and not highlight_labels[id] and type(spec) == "function"
                                    and (highlightActionId(id) or id:match("^90_%d+_koassistant_slot$")) then
                                local slot, factory = id, spec
                                subset[id] = function(...)
                                    local button = factory(...)
                                    rendered[slot] = button
                                    return button
                                end
                            elseif id ~= highlight_more and id ~= highlight_back and id ~= highlight_edit then
                                subset[id] = spec
                            end
                        end
                        subset[highlight_edit] = function()
                            return { text = _("Customize text selection menu"), callback = edit }
                        end
                    else
                        local order = highlightOrder()
                        local koa_slots, koa_first_button
                        for i, id in ipairs(order) do
                            local key = order == highlight_default and id or string.format("%02d_%s", i, id)
                            if id:sub(1, #koa_action_prefix) == koa_action_prefix then
                                local action = id
                                subset[key] = function(...)
                                    if not koa_slots then
                                        koa_slots = {}
                                        -- KOAssistant refreshes its action list in the first slot's factory.
                                        koa_first_button = all[koa_first_slot] and all[koa_first_slot](...)
                                        if koa_first_button and koa_first_button.text ~= "" then
                                            for slot, action_id in pairs(koaHighlightIds(ui, all)) do
                                                koa_slots[action_id] = slot
                                            end
                                        end
                                    end
                                    local slot = koa_slots[action]
                                    if slot == koa_first_slot then return koa_first_button end
                                    if slot then return all[slot](...) end
                                    return { text = "", show_in_highlight_dialog_func = function() return false end }
                                end
                            else
                                subset[key] = all[id]
                            end
                        end
                    end
                    subset[expanded and highlight_back or highlight_more] = function()
                        return { text = expanded and _("Back") or _("More…"), callback = function()
                            if not live(s) or not this.selected_text then return end
                            if this.highlight_dialog then UI:close(this.highlight_dialog); this.highlight_dialog = nil end
                            show(this, index, not expanded)
                        end }
                    end
                    this._highlight_buttons = subset
                    local ok, value = pcall(native, this, index)
                    this._highlight_buttons = all
                    if not ok then error(value, 0) end
                    if expanded then observeHighlightActions(this, all, rendered) end
                    return value
                end
                s.menu_wrapper = show
                h.onShowHighlightMenu = show
            end
        end
        return s
    end
    local function entryById(s, id)
        local data = store(s)
        for i, entry in ipairs(data and data.entries or {}) do if entry.id == id then return entry, i, data end end
    end
    function P.remove(ui, id)
        local s = states[ui]; if not s or not live(s) then return false end
        local entry, i, data = entryById(s, id); if not entry then return false end
        data = clone(data); table.remove(data.entries, i)
        if not save(s, data) then return false end
        local shared = false
        for _, other in ipairs(data.entries) do
            if entry.kind == "image" and other.image_key == entry.image_key and other.slot == entry.slot then shared = true end
        end
        if not shared then removeSnapshot(entry) end
        return true
    end
    function P.jump(ui, id)
        local s = states[ui]; if not s or not live(s) then return false end
        local entry = entryById(s, id)
        if not entry or not page(s, entry) then notify("This reference cannot be located in the current book layout."); return false end
        P.retire(ui)
        ui.link:addCurrentLocationToStack()
        if entry.engine == "rolling" then ui.rolling:onGotoXPointer(entry.location)
        else ui.paging:onGotoPage(entry.location) end
        return true
    end
    function P.list(ui)
        local s = P.attach(ui); if not s or not live(s) then return end
        P.retire(ui)
        local data = store(s)
        if not data then notify("Saved references use an unsupported format. They were left untouched."); return end
        local buttons, list = {}, nil
        for i = #data.entries, 1, -1 do
            local entry = data.entries[i]
            local label = entry.kind == "image" and _("Image") or entry.kind == "text" and _("Text excerpt") or _("Page")
            local n = page(s, entry)
            buttons[#buttons + 1] = {{ text = label .. " · " .. (n and tostring(n) or "?")
                .. (entry.text and (" · " .. truncate(entry.text, 80):gsub("%s+", " ")) or ""),
                callback = function()
                    if s.list == list then closeWindow(s, "list"); P.show(ui, entry.id) end
                end }}
        end
        if #buttons == 0 then buttons[1] = {{ text = _("No references pinned in this book."), enabled = false }} end
        buttons[#buttons + 1] = {{ text = _("Pin current page"), callback = function()
            if s.list == list then closeWindow(s, "list"); P.pin(ui) end
        end }, { text = _("Close"), callback = function() if s.list == list then closeWindow(s, "list") end end }}
        list = require("ui/widget/buttondialog"):new{ title = _("Pinned references"), buttons = buttons,
            width = math.floor(require("device").screen:getWidth() * .85), rows_per_page = 6 }
        track(s, "list", list)
        UI:show(s.list)
    end
    function P.show(ui, id)
        local s = P.attach(ui); if not s or not live(s) then return end
        local data = store(s)
        if not data then notify("Saved references use an unsupported format. They were left untouched."); return end
        if #data.entries == 0 then return P.list(ui) end
        local entry, index = entryById(s, id or data.entries[#data.entries].id)
        if not entry then return end
        P.retire(ui)
        local Screen = require("device").screen
        local Geom = require("ui/geometry")
        local w = math.floor(Screen:getWidth() * .74)
        local h = math.floor(Screen:getHeight() * .9)
        local pad = math.max(4, Screen:scaleBySize(8))
        local inner = w - pad * 2 - 2
        local W = require("ui/widget/focusmanager")
        local window = W:new{ name = "orbitui_reader_pin_drawer", modal = true }
        s.drawer = window
        local generation = UI._simpleui_navigation_generation
        local function active()
            return s.drawer == window and not window.closed and live(s)
                and generation == UI._simpleui_navigation_generation
        end
        local function textWidget(text, height)
            return require("ui/widget/textboxwidget"):new{ text = text, width = inner, height = height,
                height_adjust = false, height_overflow_show_ellipsis = true,
                face = require("ui/font"):getFace("smallinfofont") }
        end
        local page_number = page(s, entry)
        local heading = textWidget(string.format("%s · %d/%d · %s %s", _("Pinned references"), index,
            #data.entries, _("Page"), page_number and tostring(page_number) or "?"), Screen:scaleBySize(45))
        local function button(text, callback, enabled) return { text = _(text), callback = function()
            if active() then callback() end
        end, enabled = enabled ~= false } end
        local controls = require("ui/widget/buttontable"):new{ width = inner, buttons = {
            { button("Previous", function() P.show(ui, data.entries[index == 1 and #data.entries or index - 1].id) end),
              button("Next", function() P.show(ui, data.entries[index == #data.entries and 1 or index + 1].id) end),
              button("List", function() P.list(ui) end) },
            { button("Go to page", function() P.jump(ui, entry.id) end, page_number ~= nil),
              button("Expand reference", function()
                if entry.kind == "text" then
                    local viewer = require("ui/widget/textviewer"):new{ title = _("Text excerpt"), text = entry.text }
                    UI:show(track(s, "viewer", viewer)); return
                end
                if not window.bb then notify("The preview is not ready. Close and reopen the drawer to retry."); return end
                local image = window.bb:copy()
                track(s, "viewer", require("ui/widget/imageviewer"):new{ image = image,
                    image_disposable = true, title_text = _("Pinned references"), fullscreen = true })
                UI:show(s.viewer)
              end) },
            { button("Remove reference", function()
                local confirm
                confirm = require("ui/widget/confirmbox"):new{ text = _("Remove this reference? Bookmarks are not affected."),
                    ok_callback = function()
                        if s.confirm == confirm then s.confirm = nil end
                        if active() and P.remove(ui, entry.id) then P.show(ui) end
                    end }
                UI:show(track(s, "confirm", confirm))
              end), button("Close", function() closeWindow(s, "drawer") end) },
        } }
        window.layout = controls.layout
        local preview_h = h - pad * 2 - 2 - heading:getSize().h - controls:getSize().h
        if preview_h < Screen:scaleBySize(50) then
            s.drawer = nil
            if heading.free then heading:free() end
            if controls.free then controls:free() end
            return P.list(ui) -- native scrolling list on unusually short screens
        end
        window.preview = require("ui/widget/container/centercontainer"):new{
            dimen = Geom:new{ w = inner, h = preview_h },
            textWidget(entry.kind == "text" and entry.text or _("Loading reference…"), preview_h),
        }
        local clip = require("lib/bookshelf_clip_container"):new{ w = inner, h = preview_h, window.preview }
        local frame = require("ui/widget/container/framecontainer"):new{ padding = pad, margin = 0, bordersize = 1,
            background = require("ffi/blitbuffer").COLOR_WHITE,
            require("ui/widget/verticalgroup"):new{ align = "left", heading, clip, controls },
        }
        window[1] = require("ui/widget/container/rightcontainer"):new{
            dimen = Geom:new{ w = Screen:getWidth(), h = Screen:getHeight() }, allow_mirroring = false, frame }
        window.onClose = function()
            if s.drawer == window then closeWindow(s, "drawer") end
            return true
        end
        window.onCloseWidget = function()
            if window.closed then return end
            window.closed = true
            if s.drawer == window then s.drawer = nil end
            if s.batch == window.batch then cancelPreview(s) end
            releasePreview(window)
            UI:setDirty(nil, "flashui")
        end
        window.key_events = window.key_events or {}
        window.key_events.Close = {{ require("device").input.group.Back }}
        window.ges_events = { Outside = { require("ui/gesturerange"):new{
            ges = "tap", range = Geom:new{ x = 0, y = 0, w = Screen:getWidth(), h = Screen:getHeight() } } } }
        window.onOutside = function(_, _arg, ges)
            if ges.pos.x < Screen:getWidth() - w then window:onClose() end
            return true
        end
        UI:show(window)
        local function showImage(image)
            if not active() then if image then image:free() end; return end
            releasePreview(window)
            window.bb = image
            window.preview[1] = image and require("ui/widget/imagewidget"):new{
                image = image, image_disposable = false, width = inner, height = preview_h,
                scale_factor = 0, original_in_nightmode = entry.kind == "image",
            } or textWidget(_("Preview unavailable. You can still use Go to page if the location is valid."), preview_h)
            UI:setDirty(window, "ui")
        end
        if entry.kind == "image" then
            local path = snapshotPath(entry)
            local a = path and require("libs/libkoreader-lfs").symlinkattributes(path)
            local ok, image = pcall(function()
                if a and a.mode == "file" and a.size <= 2 * 1024 * 1024 then
                    return require("ui/renderimage"):renderImageFile(path, false, math.min(inner, 1024), math.min(preview_h, 1024))
                end
            end)
            showImage(ok and image or nil)
        elseif entry.kind == "page" then
            if page_number and ui.thumbnail and ui.thumbnail.getPageThumbnail then
                local batch = {}; s.batch = batch; window.batch = batch
                local ok = pcall(ui.thumbnail.getPageThumbnail, ui.thumbnail, page_number,
                    math.max(1, math.min(inner, 1024)), math.max(1, math.min(preview_h, 1024)), batch,
                    function(tile, returned)
                        if returned ~= s.batch or not active() then return end
                        -- Copy cache-owned pixels: eviction/other native requesters retain ownership.
                        local copied, image = pcall(function() return tile and tile.bb and tile.bb:copy() end)
                        showImage(copied and image or nil)
                    end)
                if not ok then cancelPreview(s); showImage(nil) end
            else showImage(nil) end
        end
        return window
    end
    return P
end

-- Optional, already-instantiated reader integrations. Never require a plugin,
-- activate a disabled one, inspect its keys or run an AI action while probing.
local reader_ai_key = "orbitui_reader_ai"
local reader_ai_labels = { auto = "Automatic (X-Ray first)", xray = "X-Ray", koassistant = "KOAssistant", off = "Hide" }
-- KOReader dispatches touches through toast overlays to the foreground panel.
local function readerForeground(UI, below)
    if UI.topdown_widgets_iter then
        local found = below == nil
        for widget in UI:topdown_widgets_iter() do
            if found and not widget.invisible and not widget.toast then return widget end
            if widget == below then found = true end
        end
    elseif not below then
        return UI:getTopmostVisibleWidget()
    end
end
function M.readerAIChoice()
    local value = G_reader_settings and G_reader_settings:readSetting(reader_ai_key)
    return reader_ai_labels[value] and value or "auto"
end
function M.readerAI(ui)
    local choice = M.readerAIChoice()
    if choice == "off" or not ui or not ui.document then return end
    local function find(name)
        local p = readerPlugin(ui, name)
        if not p then return end
        if name == "xray" and readerCallable(p.showFullXRayMenu) then return p end
        if name == "koassistant" and readerCallable(p.showCacheActionPopup) and readerCallable(p.executeBookLevelAction)
                and type(p.action_service) == "table" and readerCallable(p.action_service.getAction) then return p end
    end
    for _, name in ipairs(choice == "auto" and { "xray", "koassistant" } or { choice }) do
        local p = find(name)
        if p then return { id = name, label = name == "xray" and "X-Ray" or "X-Ray · KOAssistant", plugin = p } end
    end
    if choice ~= "auto" then return { id = choice, label = reader_ai_labels[choice], unavailable = true } end
end

local function cachedReaderXray(ui, selected)
    if not (selected and selected.id == "koassistant" and selected.plugin and ui.document) then return end
    -- KOAssistant owns lookup and spoiler rules. Do not look at staged
    -- checkpoints or load a provider that has not registered in this session.
    local cache = package.loaded["koassistant.artifacts.action_cache"] or package.loaded.koassistant_action_cache
    if not (cache and readerCallable(cache.getXrayCache)) then return end
    local ok, entry = pcall(cache.getXrayCache, ui.document.file)
    if ok and type(entry) == "table" and type(entry.result) == "string" and entry.result ~= "" then
        return entry
    end
end

function M.readerXrayDetails(ui, selected)
    local entry = cachedReaderXray(ui, selected)
    if not entry then return end
    local coverage
    local percent = tonumber(entry.progress_decimal)
    if not entry.intro and entry.source_mode ~= "ai_knowledge" then
        if entry.full_document then coverage = 100
        elseif percent and percent >= 0 and percent <= 1 then coverage = math.floor(percent * 100 + 0.5) end
    end
    return coverage, not entry.intro and readerCallable(selected.plugin.showCacheViewer)
        and entry.result:match("^%s*{") ~= nil
end

function M.openReaderXrayMentions(ui, selected)
    local reader = package.loaded["apps/reader/readerui"]
    if not (reader and reader.instance == ui) then return end
    local fresh = M.readerAI(ui)
    if not (fresh and selected and fresh.plugin == selected.plugin and readerCallable(fresh.plugin.showCacheViewer)) then return end
    local entry = cachedReaderXray(ui, fresh)
    if not entry or entry.intro or not entry.result:match("^%s*{") then return end
    local file = ui.document.file
    local module = "koassistant.xray.xray_browser"
    local previous = package.loaded[module] and package.loaded[module].menu
    -- This opens only the installed cache, leaving the host's reveal prompts,
    -- chapter selection, excerpts and navigation entirely with KOAssistant.
    fresh.plugin:showCacheViewer{ name = "X-Ray", key = "_xray_cache", data = entry, file = file }
    local browser = package.loaded[module]
    if browser and browser.ui == ui and browser.menu and browser.menu ~= previous
            and readerCallable(browser.showMentions) then return browser:showMentions() end
end

local reader_shortcuts = {
    { "reader_hid", "hidpassthrough", "Bluetooth", { "onHIDPassthroughToggle", "toggle" } },
    { "reader_sync", "syncery", "Sync now", { "syncNow" } },
    { "reader_sync_progress", "syncery", "Syncery progress", { "onSynceryProgressBrowser" } },
}
local function shortcut(ui, spec)
    local plugin = readerPlugin(ui, spec[2])
    if plugin then
        for _, method in ipairs(spec[4]) do
            if readerCallable(plugin[method]) then return plugin, plugin[method] end
        end
    end
end

local function shortcutLabel(plugin, spec)
    local _ = require("core/orbitui_i18n")
    local text = _(spec[3])
    if spec[1] == "reader_hid" and readerCallable(plugin.isRunning) then
        local ok, running = pcall(plugin.isRunning, plugin)
        if ok then text = text .. " · " .. (running and _("On") or _("Off")) end
    end
    return text
end

local function readerComicProps(file, base)
    if not file:lower():match("%.cb[zr7t]$") then return base end
    local Providers = require("features/library/sui_metadata_providers")
    local info = Providers.mergeComicInfo(file, base)
    if info == base then return base end
    local BookInfo = require("apps/filemanager/filemanagerbookinfo")
    local props = BookInfo.extendProps(info, file)
    props.display_title = props.title or info.title
    return props
end

-- Scope the dictionary change to a shown lookup in this reader, including
-- older KOReader releases whose button specifications are local to init().
local reader_dictionary, dictionary_buttons = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
function M.attachDictionary(ui)
    local dictionary = ui.dictionary
    if not dictionary or reader_dictionary[ui] or not readerCallable(dictionary.showDict) then return end
    local original = rawget(dictionary, "showDict")
    local show = dictionary.showDict
    local UI = require("ui/uimanager")
    local wrapper = function(this, ...)
        local result = show(this, ...)
        local window = this.dict_window
        if not window or window.ui ~= ui or not window.highlight or not window.button_table
                or not window.onClose or not UI:isWidgetShown(window) then return result end
        local button = window.button_table:getButtonById("highlight")
        if not button or not readerCallable(button.callback) or dictionary_buttons[button] then return result end
        local callback = button.callback
        local function save()
            if not reader_dictionary[ui] then return callback() end
            if not UI:isWidgetShown(window) or not ui.document then return end
            if not window.save_highlight then callback() end
            if window.save_highlight then window:onClose() end
        end
        dictionary_buttons[button] = true
        button.callback = save
        return result
    end
    reader_dictionary[ui] = { dictionary = dictionary, original = original, wrapper = wrapper }
    dictionary.showDict = wrapper
end

local function detachDictionary(ui)
    local state = ui and reader_dictionary[ui]
    if not state then return end
    if state.dictionary.showDict == state.wrapper then state.dictionary.showDict = state.original end
    reader_dictionary[ui] = nil
end
function M.openReaderAI(ui, selected)
    local current = M.readerAI(ui)
    local R = package.loaded["apps/reader/readerui"]
    if not selected or not current or current.unavailable or current.plugin ~= selected.plugin
            or current.id ~= selected.id or not R or R.instance ~= ui then return false end
    local p, file = current.plugin, ui.document.file
    if current.id == "xray" then p:showFullXRayMenu(); return true end
    local action = p.action_service:getAction("book", "xray")
    -- An edited/custom action must not turn a navigation shortcut into an
    -- immediate model request. The native cache/scope popup owns consent.
    if type(action) ~= "table" or action.cache_as_xray ~= true or action.enabled == false then return false end
    p:showCacheActionPopup(action, "xray", function()
        local fresh = M.readerAI(ui)
        if R.instance == ui and ui.document and ui.document.file == file
                and fresh and fresh.plugin == p and fresh.id == "koassistant" then p:executeBookLevelAction("xray") end
    end)
    return true
end
function M.readerAIItems(changed)
    local _ = require("core/orbitui_i18n")
    local rows = {{ text = _("X-Ray in the reader panel"), enabled = false }, {
        text = _("Automatic uses active X-Ray first, then KOAssistant. Opening the panel never generates AI data."), enabled = false }}
    for _i, value in ipairs{ "auto", "xray", "koassistant", "off" } do
        local choice = value
        rows[#rows + 1] = { text = _(reader_ai_labels[choice]), radio = true,
            checked_func = function() return M.readerAIChoice() == choice end,
            callback = function()
                if not G_reader_settings then return end
                G_reader_settings:saveSetting(reader_ai_key, choice)
                if changed then changed() end
            end }
    end
    return rows
end

local bookmark_colors = {
    { "red", "Red", "#ca4f43", "#4b4b4b" }, { "orange", "Orange", "#d98a38", "#858585" },
    { "yellow", "Yellow", "#e9c34d", "#c5c5c5" }, { "green", "Green", "#5e985d", "#666666" },
    { "blue", "Blue", "#4b78b1", "#505050" }, { "purple", "Purple", "#8d62a7", "#727272" },
}
local bookmark_palette = {}
for _, color in ipairs(bookmark_colors) do bookmark_palette[color[1]] = color end
local bookmark_key = "orbitui_bookmark_color"
local last_bookmark_key = "orbitui_last_bookmark_color"

local function pageBookmark(ui, page)
    local bm = ui.bookmark
    if not (bm and ui.annotation and ui.annotation.annotations and bm.getDogearBookmarkIndex) then return end
    local index = bm:getDogearBookmarkIndex(page or bm:getCurrentPageNumber())
    local item = index and ui.annotation.annotations[index]
    if item and not item.drawer then return item, index end
end

function M.attachBookmarkColors(ui)
    local bm, dogear = ui.bookmark, ui.view and ui.view.dogear
    if not (bm and dogear and readerCallable(bm.toggleBookmark) and readerCallable(bm.getDogearBookmarkIndex)
            and ui.annotation) or bm._orbitui_bookmark_colors then return end
    bm._orbitui_bookmark_colors = true
    local toggle = bm.toggleBookmark
    function bm:toggleBookmark(page, ...)
        local ok, position = pcall(function()
            if not page then return self:getCurrentPageNumber() end
            return ui.rolling and ui.document:getPageXPointer(page) or page
        end)
        local last = G_reader_settings:readSetting(last_bookmark_key)
        local result = toggle(self, page, ...)
        if ok and position and bookmark_palette[last] then
            local item = pageBookmark(ui, position)
            if item and item[bookmark_key] == nil then item[bookmark_key] = last end
        end
        return result
    end

    local paint, screen = dogear.paintTo, require("device").screen
    function dogear:paintTo(bb, x, y)
        local item = pageBookmark(ui)
        local color = item and bookmark_palette[item[bookmark_key]]
        local icon, size = self.icon, self.dogear_size
        if not (color and icon and self[1] and self[1].dimen and size) then return paint(self, bb, x, y) end
        local mirrored = require("ui/bidi").mirroredUILayout()
        x = mirrored and x or x + self[1].dimen.w - size
        y = y + (self.dogear_y_offset or 0)
        -- KOReader may not have painted the native icon yet, for example
        -- when adding the first bookmark after opening a book.
        if not icon.dimen then icon.dimen = require("ui/geometry"):new{ w = size, h = size } end
        icon.dimen.x, icon.dimen.y = x, y
        -- Draw the small ribbon inside KOReader's own refresh rectangle.
        -- Use the same shape in grayscale and keep a dark edge for contrast.
        local BB = require("ffi/blitbuffer")
        local tone = screen.isColorEnabled and not screen:isColorEnabled() and color[4] or color[3]
        if self._orbitui_ribbon_tone ~= tone then
            self._orbitui_ribbon_tone, self._orbitui_ribbon_ink = tone, BB.colorFromString(tone)
        end
        local paintColor = bb.paintRectRGB32 or bb.paintRect
        local w, h = math.max(2, math.floor(size * .53)), math.max(3, math.floor(size * .84))
        local left = mirrored and x + 1 or x + size - w - 1
        local notch = math.max(1, math.floor(w * .26))
        for row = 0, h - 1 do
            local cut = math.max(0, row - (h - notch - 1))
            if cut == 0 then
                bb:paintRect(left, y + row, w, 1, BB.COLOR_BLACK)
                if row > 0 and row < h - notch - 1 and w > 2 then
                    paintColor(bb, left + 1, y + row, w - 2, 1, self._orbitui_ribbon_ink)
                end
            else
                local tip = math.floor(w / 2) - cut
                if tip > 0 then
                    bb:paintRect(left, y + row, tip, 1, BB.COLOR_BLACK)
                    bb:paintRect(left + w - tip, y + row, tip, 1, BB.COLOR_BLACK)
                end
            end
        end
    end
end

function M.bookmarkColorPicker(ui, item, done)
    if not (ui.bookmark and ui.annotation and ui.document and ui.bookmark._orbitui_bookmark_colors) then return end
    local _ = require("core/orbitui_i18n")
    local UI = require("ui/uimanager")
    local dialog, doc = nil, ui.document
    local function choose(color)
        UI:close(dialog)
        if ui.document ~= doc then return end
        local index
        if item then
            for i, entry in ipairs(ui.annotation.annotations) do if item == entry then index = i; break end end
            if not index then return end
        else
            item, index = pageBookmark(ui)
        end
        G_reader_settings:saveSetting(last_bookmark_key, color)
        if not item then
            ui.bookmark:onToggleBookmark()
            item, index = pageBookmark(ui)
        end
        if item and item[bookmark_key] ~= color then
            item[bookmark_key] = color
            ui:handleEvent(require("ui/event"):new("AnnotationsModified", { item, index_modified = index, modify_datetime = true }))
        end
        UI:setDirty(ui, "ui")
        if done then done() end
    end
    local rows = {}
    for i = 1, #bookmark_colors, 2 do
        local row = {}
        for j = i, math.min(i + 1, #bookmark_colors) do
            local spec = bookmark_colors[j]
            row[#row + 1] = { text = _(spec[2]), callback = function() choose(spec[1]) end }
        end
        rows[#rows + 1] = row
    end
    rows[#rows + 1] = { { text = _("Default color"), callback = function() choose(nil) end },
        { text = _("Cancel"), callback = function() UI:close(dialog) end } }
    dialog = require("ui/widget/buttondialog"):new{ title = _("Bookmark color"), buttons = rows }
    UI:show(dialog)
    return dialog
end

function M.showColoredBookmarks(ui, color)
    local _ = require("core/orbitui_i18n")
    local UI = require("ui/uimanager")
    local bm, doc = ui.bookmark, ui.document
    local list, items = nil, {}
    local function filter()
        local picker
        local function pick(id)
            UI:close(picker)
            UI:close(list)
            if ui.document == doc then M.showColoredBookmarks(ui, id) end
        end
        local rows = {{ text = _("All colors"), callback = function() pick() end }}
        for _i, spec in ipairs(bookmark_colors) do
            local id = spec[1]
            rows[#rows + 1] = { text = _(spec[2]), callback = function() pick(id) end }
        end
        picker = require("ui/widget/menu"):new{ title = _("Filter by bookmark color"), item_table = rows, is_popout = true }
        function picker:onMenuSelect(item) if item.callback then item.callback() end end
        function picker:onClose() UI:close(self); return true end
        UI:show(picker)
    end
    items[1] = { text = _("Filter by bookmark color") .. " ›", callback = filter }
    items[2] = { text = _("Color current page bookmark…"), callback = function()
        if ui.document ~= doc then return end
        M.bookmarkColorPicker(ui, nil, function() UI:close(list); M.showColoredBookmarks(ui, color) end)
    end }
    for _i, entry in ipairs(ui.annotation.annotations or {}) do
        local spec = not entry.drawer and bookmark_palette[entry[bookmark_key]]
        if spec and (not color or color == spec[1]) then
            local item = entry
            items[#items + 1] = { text = _(spec[2]) .. " · " .. (item.chapter or _("Bookmark")),
                mandatory = bm:getBookmarkPageString(item.page), callback = function()
                    if ui.document ~= doc then return end
                    UI:close(list); ui.link:addCurrentLocationToStack(); bm:gotoBookmark(item.page)
                end, hold_callback = function()
                    if ui.document ~= doc then return end
                    M.bookmarkColorPicker(ui, item, function() UI:close(list); M.showColoredBookmarks(ui, color) end)
                end }
        end
    end
    if #items == 2 then items[3] = { text = _("No colored bookmarks."), dim = true } end
    local spec = bookmark_palette[color]
    list = require("ui/widget/menu"):new{ title = spec and _(spec[2]) or _("Colored bookmarks"),
        item_table = items, covers_fullscreen = true }
    function list:onMenuSelect(item) if item.callback then item.callback() end end
    function list:onMenuHold(item) if item.hold_callback then item.hold_callback(); return true end end
    function list:onClose() UI:close(self); return true end
    UI:show(list)
    return list
end

local reader_bottom_key = "orbitui_reader_bottom_panel"
local footer_color_key = "orbitui_reader_footer_color"
local footer_hooks = setmetatable({}, { __mode = "k" })
local function footerApply(footer)
    if not footer.footer_text then return end
    local color = G_reader_settings and G_reader_settings:readSetting(footer_color_key)
    if type(color) ~= "string" or not color:match("^#%x%x%x%x%x%x$") then return end
    local BB = require("ffi/blitbuffer")
    local ink = BB.colorFromString(color)
    local Screen = require("device").screen
    if ink and Screen.isColorEnabled and not Screen:isColorEnabled() then ink = ink:getColor8() end
    if ink then footer.footer_text.fgcolor = ink end
end

function M.attachFooter(ui)
    local footer = ui.view and ui.view.footer
    if not footer or not readerCallable(footer.updateFooterFont) or footer_hooks[ui] then return end
    local native = footer.updateFooterFont
    local hook = function(this, ...)
        native(this, ...)
        footerApply(this)
    end
    footer_hooks[ui] = { footer = footer, hook = hook, original = rawget(footer, "updateFooterFont") }
    footer.updateFooterFont = hook
    footerApply(footer)
end

local function detachFooter(ui)
    local state = ui and footer_hooks[ui]
    if not state then return end
    if state.footer.updateFooterFont == state.hook then state.footer.updateFooterFont = state.original end
    footer_hooks[ui] = nil
end

local function footerForOptions(ui)
    local footer = ui.view and ui.view.footer
    if footer and footer.footer_text and footer.settings and footer.default_settings
            and readerCallable(footer.refreshFooter) and readerCallable(footer.updateFooterFont) then return footer end
end
local function footerOptions(ui)
    local footer = footerForOptions(ui)
    if not footer or not G_reader_settings then return end
    local UI, Screen = require("ui/uimanager"), require("device").screen
    local _ = require("core/orbitui_i18n")
    local R = package.loaded["apps/reader/readerui"]
    local document = ui.document
    local function live()
        return R and R.instance == ui and ui.document == document and ui.view and ui.view.footer == footer
    end
    local dialog
    local function apply(key, value)
        if not live() then return end
        -- Use the same settings and methods as KOReader's status-bar menu.
        local settings = {}
        for name, current in pairs(footer.settings) do settings[name] = current end
        settings[key] = value
        footer.settings = settings
        G_reader_settings:saveSetting("footer", settings)
        if key == "container_bottom_padding" then footer.bottom_padding = Screen:scaleBySize(value)
        else footer:updateFooterFont() end
        footer:refreshFooter(true, true)
    end
    local colors = {}
    local function setColor(value)
        if not live() then return end
        G_reader_settings:saveSetting(footer_color_key, value)
        footer:updateFooterFont()
        footerApply(footer)
        footer:refreshFooter(true, false)
    end
    for _i, choice in ipairs{ { "Light gray", "#777777" }, { "Gray", "#555555" }, { "Black", "#000000" } } do
        local label, color = choice[1], choice[2]
        colors[#colors + 1] = { text = _(label), callback = function() UI:close(dialog); setColor(color) end }
    end
    local custom = { text = _("Default"), callback = function() UI:close(dialog); setColor(nil) end }
    local color_row = { custom }
    if Screen.isColorEnabled and Screen:isColorEnabled() then
        color_row[#color_row + 1] = { text = _("Custom colour…"), callback = function()
            UI:close(dialog)
            local input
            input = require("ui/widget/inputdialog"):new{
                title = _("Status bar colour (#RRGGBB)"), input = G_reader_settings:readSetting(footer_color_key) or "#000000",
                buttons = {{{ text = _("Cancel"), callback = function() UI:close(input) end },
                    { text = _("Apply"), callback = function()
                        local hex = input:getInputText()
                        local r, g, b = tostring(hex):match("^#(%x%x)(%x%x)(%x%x)$")
                        if not r or .2126 * tonumber(r, 16) + .7152 * tonumber(g, 16) + .0722 * tonumber(b, 16) > 127 then
                            Context.notify(_("Choose a darker colour in #RRGGBB format.")); return
                        end
                        UI:close(input); setColor(hex)
                    end }}},
            }
            UI:show(input); input:onShowKeyboard()
        end }
    end
    dialog = require("ui/widget/buttondialog"):new{ title = _("Reader status bar"), buttons = {
        colors, color_row,
        {{ text = _("Regular"), callback = function() UI:close(dialog); apply("text_font_bold", false) end },
         { text = _("Bold"), callback = function() UI:close(dialog); apply("text_font_bold", true) end }},
        {{ text = _("Distance from bottom…"), callback = function()
            UI:close(dialog)
            UI:show(require("ui/widget/spinwidget"):new{ title_text = _("Distance from bottom"),
                value = footer.settings.container_bottom_padding, value_min = 0, value_max = 49, value_step = 1,
                default_value = footer.default_settings.container_bottom_padding,
                callback = function(spin) apply("container_bottom_padding", spin.value) end })
        end }},
    }}
    UI:show(dialog)
end

function M.readerBottomEnabled()
    return not G_reader_settings or G_reader_settings:readSetting(reader_bottom_key) ~= false
end
function M.readerPanelItems(changed)
    local _ = require("core/orbitui_i18n")
    local rows = {{ text = _("Use OrbitUI as the bottom menu"), checked_func = M.readerBottomEnabled,
        callback = function()
            if not G_reader_settings then return end
            G_reader_settings:saveSetting(reader_bottom_key, not M.readerBottomEnabled())
            if changed then changed() end
        end }, { text = _("Reading settings… opens KOReader's original bottom menu. Turn this switch off to keep the original bottom gestures."),
        enabled = false }}
    local device = require("device")
    if device.isTouchDevice and device:isTouchDevice() then
        for _, row in ipairs(require("adapters/orbitui_fingertips").menuItems()) do rows[#rows + 1] = row end
    end
    for _i, row in ipairs(M.readerAIItems(changed)) do rows[#rows + 1] = row end
    return rows
end

-- Redirect only the two gesture-entry methods on this reader's config instance.
-- Keep native zones, activation preferences, keyboard/Dispatcher ShowConfigMenu
-- and the actual config dialog untouched. No class/global hook or default write.
function M.readerBottomMenu()
    if M._reader_bottom then return M._reader_bottom end
    local B, states, sleeping = {}, setmetatable({}, { __mode = "k" }), false
    M._reader_bottom = B
    local function current(s)
        local R = package.loaded["apps/reader/readerui"]
        return R and R.instance == s.ui and s.ui.config == s.config
            and s.ui.document == s.document and s.ui.doc_settings == s.settings
            and s.document.file == s.file
    end
    function B.detach(ui)
        local s = states[ui]; if not s then return end
        s.detached = true; states[ui] = nil
        for method, entry in pairs(s.methods) do
            if s.config[method] == entry.wrapper then s.config[method] = entry.raw end
        end
    end
    function B.event(handler, ui)
        if handler == "onSuspend" then sleeping = true
        elseif handler == "onResume" then sleeping = false
        elseif handler == "onShowingReader" then for owner in pairs(states) do B.detach(owner) end
        elseif handler == "onCloseDocument" or handler == "onTeardown" then B.detach(ui) end
    end
    function B.attach(ui)
        if not ui or type(ui.config) ~= "table" or ui.config.ui ~= ui or not ui.document or not ui.doc_settings then return end
        local old = states[ui]
        if old and current(old) then return end
        B.detach(ui)
        local config = ui.config
        if not readerCallable(config.onTapShowConfigMenu) or not readerCallable(config.onSwipeShowConfigMenu) then return end
        local s = { ui = ui, config = config, document = ui.document, file = ui.document.file,
            settings = ui.doc_settings, methods = {} }
        states[ui] = s
        local UI = require("ui/uimanager")
        local function event(name)
            if readerCallable(ui.handleEvent) then ui:handleEvent(require("ui/event"):new(name)) end
        end
        local function open()
            if sleeping or not UI:isWidgetShown(ui) or UI:getTopmostVisibleWidget() ~= ui then return end
            local hinted = false
            local ok, window = pcall(function()
                if ui.keyselection and readerCallable(ui.keyselection.stopHighlightIndicator) then
                    ui.keyselection:stopHighlightIndicator(true)
                end
                hinted = true; event("DisableHinting")
                return M.readerTools().show(ui)
            end)
            local function restore()
                if hinted then
                    hinted = false
                    if current(s) then pcall(event, "RestoreHinting") end
                end
            end
            if ok and window then
                local original = window.onCloseWidget
                window.onCloseWidget = function(this, ...)
                    restore()
                    if original then return original(this, ...) end
                end
                -- Native ReaderConfig consumes an in-flight pan too. Do not
                -- leave a page scroll running underneath the modal sheet.
                pcall(event, "HandledAsSwipe")
                return true
            end
            restore()
            if M._reader_tools then pcall(M._reader_tools.retire, ui) end
            if not ok then require("logger").warn("OrbitUI bottom menu unavailable; retaining native menu:", window) end
            return false
        end
        for _i, method in ipairs{ "onTapShowConfigMenu", "onSwipeShowConfigMenu" } do
            local entry = { original = config[method], raw = rawget(config, method) }
            s.methods[method] = entry
            local swipe = method == "onSwipeShowConfigMenu"
            entry.wrapper = function(owner, ...)
                if owner ~= config or not current(s) then return end
                if sleeping or not UI:isWidgetShown(ui) or UI:getTopmostVisibleWidget() ~= ui then return end
                if s.detached or not M.readerBottomEnabled() then return entry.original(owner, ...) end
                local gesture = ...
                if swipe and (owner.activation_menu == "tap" or not gesture or gesture.direction ~= "north")
                        or not swipe and owner.activation_menu == "swipe" then return entry.original(owner, ...) end
                local opened = open()
                if opened == false and current(s) and UI:isWidgetShown(ui) and UI:getTopmostVisibleWidget() == ui then
                    return entry.original(owner, ...) -- Failed renderer: retain the native escape hatch.
                end
                return opened
            end
            config[method] = entry.wrapper
        end
    end
    return B
end

-- Native bottom sheet. Only presentation belongs here: controller-owned
-- callbacks retain all reader/history/confirmation checks. No work in paint,
-- no cover extraction, plugin loading or reading-data writes.
function M.readerSheet(options)
    local UI, Screen = require("ui/uimanager"), require("device").screen
    local BB, Geom, Font = require("ffi/blitbuffer"), require("ui/geometry"), require("ui/font")
    local Frame, Text = require("ui/widget/container/framecontainer"), require("ui/widget/textboxwidget")
    local V, H = require("ui/widget/verticalgroup"), require("ui/widget/horizontalgroup")
    local VS, HS = require("ui/widget/verticalspan"), require("ui/widget/horizontalspan")
    local Button, Center = require("ui/widget/button"), require("ui/widget/container/centercontainer")
    local _ = require("core/orbitui_i18n")
    local px = function(n) return math.max(1, Screen:scaleBySize(n)) end
    local source = debug.getinfo(1, "S").source
    local root = source:match("^@(.+)/adapters/[^/]+$") or "."
    local Sheet = require("ui/widget/focusmanager"):extend{ name = "orbitui_reader_panel", modal = true }
    local function clean(value)
        if type(value) == "table" then
            local names = {}; for i = 1, math.min(4, #value) do if type(value[i]) == "string" then names[#names + 1] = value[i] end end
            value = table.concat(names, ", ")
        end
        if type(value) ~= "string" then return "" end
        value = value:gsub("[%c]", " ")
        if #value <= 512 then return value end
        local n = 512
        while value:byte(n + 1) and value:byte(n + 1) >= 128 and value:byte(n + 1) < 192 do n = n - 1 end
        return value:sub(1, n) .. "…"
    end
    local function call(owner, method, ...)
        if not owner or not readerCallable(owner[method]) then return end
        local ok, value = pcall(owner[method], owner, ...)
        if ok then return value end
    end
    local function number(value)
        return type(value) == "number" and value == value and value >= 0 and value <= 1e8 and value or nil
    end
    local function position(ui, file)
        local p = {}
        if not ui or not ui.document or ui.document.file ~= file then return p end
        p.page, p.count = number(call(ui, "getCurrentPage")), number(call(ui.document, "getPageCount"))
        if not p.page or not p.count or p.count == 0 or p.page > p.count then return p end
        p.percent = p.page / p.count
        p.chapter = clean(call(ui.toc, "getTocTitleByPage", p.page))
        p.chapter_left = number(call(ui.toc, "getChapterPagesLeft", p.page, true))
        local left = number(call(ui.document, "getTotalPagesLeft", p.page)) or (p.count - p.page)
        -- Same live formatter/page-flow semantics as KOReader's footer. Never
        -- query statistics/history here, nor display its default (unobserved)
        -- half-max-sec speed as if it were a measured estimate.
        local stats = ui.statistics
        if not stats or stats.ui ~= ui or stats.document ~= ui.document or not stats.is_doc
                or not stats.settings or not stats.settings.is_enabled
                or not number(stats.avg_time) or stats.avg_time <= 0
                or ((number(stats.book_read_pages) or 0) + (number(stats.mem_read_pages) or 0)) == 0 then return p end
        if left <= p.count then p.book_time = clean(call(stats, "getTimeForPages", left)) end
        if p.chapter_left and p.chapter_left <= p.count then
            p.chapter_time = clean(call(stats, "getTimeForPages", p.chapter_left))
        end
        return p
    end
    function Sheet:close() if not self.closed then UI:close(self) end end
    function Sheet:onClose() self:close(); return true end
    function Sheet:onOutside(_, gesture)
        if not self.panel_rect:contains(gesture.pos) then self:close() end
        return true
    end
    function Sheet:onSuspend() self:close() end
    function Sheet:onScreenResize() self:close() end
    Sheet.onSetRotationMode = Sheet.onScreenResize
    function Sheet:onCloseWidget() self.closed = true; UI:setDirty("all", "ui") end
    function Sheet:getButtonById(id) return self.native_buttons[id] end
    function Sheet:rebuild(reserve_scrollbar)
        if self[1] then self[1]:free(); self[1] = nil end
        self.layout, self.native_buttons = {}, {}
        self.revision = (self.revision or 0) + 1
        local revision = self.revision
        local sw, sh = Screen:getWidth(), Screen:getHeight()
        local margin, border = px(10), px(1)
        local width = math.min(px(620), sw - 2 * margin)
        local compact = sh < px(430)
        local pad = math.min(px(compact and 10 or 18), math.floor(width / 16))
        local inner = width - 2 * (pad + border)
        local function space(n) return VS:new{ width = px(n) } end
        local function gap(n) return HS:new{ width = px(n) } end
        local function text(copy, size, bold, w, maxh, color, alignment)
            local opts = { text = clean(copy), width = w, face = Font:getFace("cfont", size), bold = bold,
                fgcolor = color or BB.COLOR_BLACK, bgcolor = color and color == BB.COLOR_WHITE and BB.COLOR_BLACK or BB.COLOR_WHITE,
                alignment = alignment or "left",
                height_overflow_show_ellipsis = true }
            local widget = Text:new(opts)
            if maxh and widget:getSize().h > maxh then
                widget:free(); opts.height, opts.height_adjust = maxh, false; widget = Text:new(opts)
            end
            return widget
        end
        local function cover(file, w, h)
            -- Borrow a strong reference only from the already-loaded RAM cache.
            -- A cache miss stays a placeholder; never open an EPUB or a database.
            local cached = package.loaded["infra/sui_cover_cache"]
            local bb = call(cached, "get", file)
            local bw, bh = number(call(bb, "getWidth")), number(call(bb, "getHeight"))
            local child
            if bw and bh and bw > 0 and bh > 0 then
                local ratio = math.min(1, w / bw, h / bh)
                child = require("ui/widget/imagewidget"):new{ image = bb, image_disposable = false,
                    width = math.max(1, math.floor(bw * ratio)), height = math.max(1, math.floor(bh * ratio)) }
            else
                child = text(_("Book"), 12, false, w - px(4), h, BB.COLOR_DARK_GRAY)
            end
            return Center:new{ dimen = Geom:new{ w = w, h = h }, child }
        end
        local function progress(w, pct)
            return require("ui/widget/progresswidget"):new{ width = w, height = px(3),
                percentage = math.max(0, math.min(1, number(pct) or 0)), margin_h = 0, margin_v = 0,
                bordersize = 0, bgcolor = BB.COLOR_LIGHT_GRAY, fillcolor = BB.COLOR_BLACK }
        end
        local function icon(name, size)
            return require("ui/widget/iconwidget"):new{ file = root .. "/assets/material-symbols/icons/300/" .. name .. ".svg",
                width = px(size or 22), height = px(size or 22) }
        end
        local function rule(w)
            return Frame:new{ padding = 0, padding_bottom = px(1), bordersize = 0, background = BB.COLOR_LIGHT_GRAY,
                HS:new{ width = w } }
        end
        local specs = {}
        for _, row in ipairs(self.buttons) do for _, spec in ipairs(row) do if spec.id then specs[spec.id] = spec end end end
        local function button(id, copy, w, h, primary, content, cb, style)
            local spec = specs[id] or {}
            local enabled = spec.enabled ~= false
            style = style or {}
            local b = Button:new{ text = copy, width = w,
                height = math.max(h, content and content:getSize().h or 0), padding_h = style.pad_h and px(style.pad_h) or 0,
                padding_v = px(style.pad_v or 7), margin = 0, bordersize = style.outline and px(1) or 0,
                radius = px(style.radius or 8), background = primary and BB.COLOR_BLACK or nil,
                text_font_size = style.font or 13, text_font_bold = primary or false,
                avoid_text_truncation = false, enabled = enabled,
                callback = function()
                    if self.closed or self.revision ~= revision or not UI:isWidgetShown(self)
                            or readerForeground(UI) ~= self then return end
                    if cb then cb() elseif spec.callback then spec.callback() end
                end,
                hold_callback = spec.hold_callback and function()
                    if not self.closed and self.revision == revision and readerForeground(UI) == self then
                        return spec.hold_callback()
                    end
                end or nil }
            if content then
                b.label_widget:free(); b.label_widget = content; b.label_container[1] = content
            elseif primary then b.label_widget.fgcolor, b.label_widget.bgcolor = BB.COLOR_WHITE, BB.COLOR_BLACK end
            self.native_buttons[id] = b
            return b
        end
        local top = V:new{ align = "left" }
        local closew, coverw, coverh = px(34), px(compact and 36 or 48), px(compact and 48 or 72)
        local headw = inner - coverw - closew - px(14)
        local p = self.position
        local headtext = V:new{ align = "left", text(self.title, compact and 18 or 20, true, headw, px(compact and 27 or 54)) }
        if not compact then
            headtext[#headtext + 1] = space(3)
            headtext[#headtext + 1] = text(self.author, 14, false, headw, px(21), BB.COLOR_DARK_GRAY)
        end
        if p.percent then
            headtext[#headtext + 1] = space(6)
            headtext[#headtext + 1] = Frame:new{ padding = 0, padding_left = px(8), padding_right = px(8),
                padding_top = px(3), padding_bottom = px(3), bordersize = 0, radius = px(10), background = BB.COLOR_BLACK,
                text(string.format("%s · %.0f %%", _("Reading now"), p.percent * 100), 11, true,
                    math.min(headw - px(16), px(106)), px(17), BB.COLOR_WHITE) }
        end
        if compact and p.book_time and p.book_time ~= "" then
            headtext[#headtext + 1] = space(3)
            headtext[#headtext + 1] = text(string.format(_("About %s left"), p.book_time), 11, false,
                headw, px(18), BB.COLOR_DARK_GRAY)
        end
        local close = button("close", "", closew, px(24), false, icon("close", 20))
        top[#top + 1] = H:new{ align = "top", cover(self.file, coverw, coverh), gap(14), headtext, close }
        self.layout[#self.layout + 1] = { close }
        if not compact and p.percent then
            top[#top + 1] = space(14)
            local boxw = inner - px(26)
            local function positionRow(art, heading, value, estimate)
                local words = V:new{ align = "left",
                    H:new{ align = "center", text(heading, 12, false, math.floor(boxw * .52), px(20)),
                        text(value, 12, true, boxw - math.floor(boxw * .52) - px(28), px(20), nil, "right") } }
                if estimate and estimate ~= "" then
                    words[#words + 1] = space(3)
                    words[#words + 1] = text(string.format(_("About %s left"), estimate), 11, false,
                        boxw - px(28), px(18), BB.COLOR_DARK_GRAY, "right")
                end
                return H:new{ align = "center", icon(art, 18), gap(10), words }
            end
            local facts = V:new{ align = "left", space(9), positionRow("menu_book", _("This book"),
                string.format(_("Page %d of %d"), p.page, p.count), p.book_time) }
            if p.chapter ~= "" then
                facts[#facts + 1] = space(9); facts[#facts + 1] = rule(boxw); facts[#facts + 1] = space(9)
                facts[#facts + 1] = positionRow("bookmark", p.chapter,
                    p.chapter_left and string.format(_("%d pages left"), p.chapter_left) or "", p.chapter_time)
            end
            if not p.book_time or p.book_time == "" then
                facts[#facts + 1] = space(5)
                facts[#facts + 1] = text(_("More reading statistics are needed to estimate time left."), 11, false,
                    boxw, px(32), BB.COLOR_DARK_GRAY)
            end
            facts[#facts + 1] = space(9)
            top[#top + 1] = Frame:new{ padding = 0, padding_left = px(12), padding_right = px(12),
                bordersize = px(1), color = BB.COLOR_DARK_GRAY, radius = px(12), facts }
        end
        top[#top + 1] = space(compact and 8 or 14)
        local tabw = math.floor((inner - 2 * border) / 2)
        -- Selected tabs stay readable and actionable, never native disabled gray.
        local tabs = {}
        for _i, id in ipairs{ "tools", "ongoing" } do
            local spec = specs[id]; local was = spec.enabled; spec.enabled = true
            local label = id == "tools" and _("This book") or (_("Also reading") .. (#self.books > 0 and (" | " .. #self.books) or ""))
            tabs[#tabs + 1] = button(id, label, id == "tools" and tabw or inner - 2 * border - tabw,
                px(22), self.tab == id, nil, nil, { radius = 9 })
            spec.enabled = was
        end
        top[#top + 1] = Frame:new{ padding = 0, bordersize = border, radius = px(10),
            H:new{ align = "center", tabs[1], tabs[2] } }
        self.layout[#self.layout + 1] = tabs
        top[#top + 1] = space(compact and 8 or 14)
        local body = V:new{ align = "left" }
        -- The native class retains its own (possibly pre-rotation) scaled bar
        -- width. Scaling 18 again can also round differently from 3 * scale(6),
        -- leaving a one-pixel overflow and an unwanted horizontal scrollbar.
        local scrollbarw = reserve_scrollbar and require("ui/widget/container/scrollablecontainer"):getScrollbarWidth() or 0
        local bodyw = inner - scrollbarw
        local function append(widget) body[#body + 1] = widget end
        local function richRow(id, heading, detail, art, rowh)
            local spec = specs[id] or {}
            local fg = spec.enabled == false and BB.COLOR_DARK_GRAY or BB.COLOR_BLACK
            local labelw = bodyw - art:getSize().w - px(40)
            if type(detail) == "string" then detail = text(detail, 11, false, labelw, px(25), fg) end
            local label = V:new{ align = "left", text(heading, 14, detail ~= nil, labelw, px(detail and 42 or 24), fg) }
            if detail then label[#label + 1] = space(3); label[#label + 1] = detail end
            local content = H:new{ align = "center", art, gap(12), label, gap(12),
                text("›", 22, false, px(16), px(30), fg) }
            return button(id, "", bodyw, px(rowh), false, content)
        end
        if self.tab == "tools" then
            local tiles, focus = H:new{ align = "center" }, {}
            local tilew = math.floor((bodyw - px(16)) / 3)
            for i, id in ipairs{ "toc", "bookmark", "search" } do
                local spec = specs[id]
                local label = i == 1 and _("Contents") or spec.text
                local content = V:new{ align = "center", icon(({ "menu_book", "bookmark", "search" })[i]), space(8),
                    text(label, 12, false, tilew - 2 * (px(6) + px(1)), px(34), spec.enabled == false and BB.COLOR_DARK_GRAY or nil, "center") }
                local b = button(id, "", tilew, px(62), false, content, nil, { outline = true, pad_h = 6, radius = 11 })
                if i > 1 then tiles[#tiles + 1] = gap(8) end
                tiles[#tiles + 1] = b; focus[#focus + 1] = b
            end
            append(tiles); self.layout[#self.layout + 1] = focus
            local have_row = false
            for _, row in ipairs{ { "bookinfo", "info" }, { "pins", "collections_bookmark" }, { "previous_volume", "menu_book" }, { "bookmark_colors", "bookmark" },
                    { "gotopage", "auto_stories" }, { "config", "settings" }, { "reader_ai", "manage_search" },
                    { "reader_mentions", "manage_search" }, { "reader_footer", "settings" } } do
                local spec = specs[row[1]]
                if spec then
                    append(have_row and rule(bodyw) or space(8)); have_row = true
                    local b = richRow(row[1], spec.text, spec.subtitle,
                        Center:new{ dimen = Geom:new{ w = px(32), h = px(30) }, icon(row[2]) }, 36)
                    append(b); self.layout[#self.layout + 1] = { b }
                end
            end
            local quick = {}
            for _i, spec in ipairs(reader_shortcuts) do
                if specs[spec[1]] then quick[#quick + 1] = specs[spec[1]] end
            end
            if #quick > 0 then
                local row, focus = H:new{ align = "center" }, {}
                local width = math.floor((bodyw - px(8) * (#quick - 1)) / #quick)
                for i, spec in ipairs(quick) do
                    if i > 1 then row[#row + 1] = gap(8) end
                    local label = text(spec.text, 11, false, width - px(10), px(36), nil, "center")
                    local b = button(spec.id, "", width, px(36), false, label, nil, { outline = true })
                    row[#row + 1], focus[#focus + 1] = b, b
                end
                append(space(8)); append(row); self.layout[#self.layout + 1] = focus
            end
        else
            local pages = math.max(1, math.ceil(#self.books / 4))
            self.page = math.min(self.page or 1, pages)
            for i = (self.page - 1) * 4 + 1, math.min(#self.books, self.page * 4) do
                local book = self.books[i]
                local labelw = bodyw - px(76)
                local detail = V:new{ align = "left", text((book.author ~= "" and (book.author .. " · ") or "")
                    .. string.format("%.0f%%", book.percent * 100), 11, false, labelw, px(18), BB.COLOR_DARK_GRAY),
                    space(5), progress(labelw, book.percent) }
                local b = richRow("book:" .. book.file, book.title, detail, cover(book.file, px(36), px(54)), 54)
                append(b); append(rule(bodyw)); self.layout[#self.layout + 1] = { b }
            end
            if pages > 1 then
                local function turn(delta) self.page = self.page + delta; self:rebuild(); UI:setDirty(self, "ui") end
                local prev = button("prev", "‹", px(42), px(24), false, nil, function() if self.page > 1 then turn(-1) end end)
                local nextb = button("next", "›", px(42), px(24), false, nil, function() if self.page < pages then turn(1) end end)
                append(H:new{ align = "center", text(string.format(_("%d–%d of %d"), (self.page - 1) * 4 + 1,
                    math.min(#self.books, self.page * 4), #self.books), 11, false,
                    bodyw - px(84), px(23), BB.COLOR_DARK_GRAY), prev, nextb })
                self.layout[#self.layout + 1] = { prev, nextb }
            end
            local status = specs.state_status
            if status then
                append(space(6))
                local summary = self.phase == "ready" and #self.books > 0 and (self.missing > 0
                    and (self.missing == 1 and _("One record could not be checked")
                        or string.format(_("%d records could not be checked"), self.missing)) or _("About this list")) or status.text
                local note = Text:new{ text = summary, width = bodyw - px(58), face = Font:getFace("cfont", 11),
                    height = px(32), height_adjust = false, height_overflow_show_ellipsis = true,
                    fgcolor = BB.COLOR_DARK_GRAY, bgcolor = BB.COLOR_WHITE }
                -- The controller may pause beneath a foreign modal. Update only
                -- this label; never rebuild/raise the sheet over that modal.
                local full_status = status.text
                function note:setText(copy) full_status = clean(copy); Text.setText(self, full_status) end
                local info = button("list_info", "", bodyw, px(32), false,
                    H:new{ align = "center", icon("info", 16), gap(10), note, gap(10), text("›", 18, false, px(22), px(24)) },
                    function()
                        local scope = _("Up to 12 unfinished books from the latest 200 history entries. Only local files are checked.")
                        local copy = full_status == scope and scope or full_status .. "\n\n" .. scope
                        if self.missing > 0 then copy = copy .. "\n\n" .. string.format(_("%d reading-data records were unavailable."), self.missing) end
                        UI:show(require("ui/widget/infomessage"):new{ text = copy })
                    end)
                self.native_buttons.state_status = note; append(info); self.layout[#self.layout + 1] = { info }
            end
        end
        local footer = V:new{ align = "left", space(compact and 6 or 12), rule(inner) }
        local refreshw = specs.refresh and px(46) or 0
        if specs.library then
            local libw = inner - refreshw - (specs.refresh and px(1) or 0)
            local lib = button("library", "", libw, px(30), false, H:new{ align = "center", icon("library_books", 20), gap(12),
                text(_("Library"), 13, false, libw - px(60), px(24)), text("›", 20, false, px(28), px(26)) })
            local row = H:new{ align = "center", lib }
            local focus = { lib }
            if specs.refresh then
                local refresh = button("refresh", "", refreshw, px(30), false, icon("refresh", 22))
                row[#row + 1] = Frame:new{ padding = 0, padding_right = px(1), bordersize = 0,
                    background = BB.COLOR_LIGHT_GRAY, VS:new{ width = px(30) } }
                row[#row + 1] = refresh; focus[#focus + 1] = refresh
            end
            footer[#footer + 1] = row; self.layout[#self.layout + 1] = focus
        elseif specs.refresh then
            local refresh = button("refresh", _("Refresh"), inner, px(24))
            footer[#footer + 1] = refresh; self.layout[#self.layout + 1] = { refresh }
        end
        local maxbody = math.max(px(24), sh - margin - 2 * (pad + border) - top:getSize().h - footer:getSize().h)
        local content = body
        self.cropping_widget = nil
        if body:getSize().h > maxbody then
            if not reserve_scrollbar then top:free(); body:free(); footer:free(); return self:rebuild(true) end
            content = require("ui/widget/container/scrollablecontainer"):new{
                dimen = Geom:new{ w = inner, h = maxbody }, show_parent = self, body }
            self.cropping_widget = content
        end
        self[1] = Frame:new{ padding = pad, bordersize = border, radius = px(16), background = BB.COLOR_WHITE,
            V:new{ align = "left", top, content, footer } }
        local size = self[1]:getSize()
        self.panel_rect = Geom:new{ x = math.floor((sw - size.w) / 2), y = sh - size.h, w = size.w, h = size.h }
        self.dimen = Geom:new{ x = 0, y = 0, w = sw, h = sh }
        self.ges_events.Outside = { require("ui/gesturerange"):new{ ges = "tap", range = self.dimen } }
        self.key_events.Close = {{ "Back" }, { "Esc" }}
        self.selected = { x = 1, y = 1 }
    end
    function Sheet:paintTo(bb, x, y) self[1]:paintTo(bb, self.panel_rect.x + (x or 0), self.panel_rect.y + (y or 0)) end
    function Sheet:init() self.position = position(self.ui, self.file); self:rebuild() end
    return Sheet:new(options)
end

-- Explicit reader tools / Also reading. No global reader/menu replacement.
function M.readerTools()
    if M._reader_tools then return M._reader_tools end
    local T = {}
    M._reader_tools = T
    local _ = require("core/orbitui_i18n")
    local UI = require("ui/uimanager")
    local states = setmetatable({}, { __mode = "k" })
    local asleep = false
    local actions = {
        { "toc", "onShowToc", "Table of contents" },
        { "bookmark", "onShowBookmark", "Bookmarks" },
        { "search", "onShowFulltextSearchInput", "Search in book" },
        { "bookinfo", "onShowBookInfo", "Book information" },
        { "pins", nil, "Pinned references" },
        { "gotopage", "onShowGotoDialog", "Go to page" },
        { "config", "onShowConfigMenu", "Reading settings…" },
    }
    local function callable(fn)
        return type(fn) == "function" or type(fn) == "table" and type((getmetatable(fn) or {}).__call) == "function"
    end
    local function clip(text, length)
        text = type(text) == "string" and text:gsub("[%c]", " ") or ""
        if #text <= length then return text end
        while length > 0 do
            local b = text:byte(length + 1)
            if not b or b < 128 or b >= 192 then break end
            length = length - 1
        end
        return text:sub(1, length) .. "…"
    end
    local function localFile(file)
        return type(file) == "string" and file:sub(1, 1) == "/" and #file <= 4096
            and not file:find("[%c]") and not file:find("/%.%./")
    end
    local function notify(text) Context.notify(_(text)) end
    local function sameReader(s)
        local R = package.loaded["apps/reader/readerui"]
        return not asleep and not s.closed and states[s.ui] == s and R and R.instance == s.ui
            and s.ui.document == s.document and s.document.file == s.file
            and s.ui.doc_settings == s.settings and UI:isWidgetShown(s.ui)
    end
    local function live(s)
        return sameReader(s) and s.generation == UI._simpleui_navigation_generation
    end
    local function foreground(s, allowed)
        local top = readerForeground(UI)
        return states[s.ui] == s and s.window and UI:isWidgetShown(s.window)
            and (top == s.window or allowed ~= nil and top == allowed)
    end
    local function active(s, allowed) return live(s) and foreground(s, allowed) end
    local function cancel(s)
        if s.job then s.job.cancelled = true; UI:unschedule(s.job.step); s.job = nil end
    end
    function T.retire(ui)
        local s = states[ui]; if not s then return end
        s.closed = true; states[ui] = nil; s.confirm_token = nil; cancel(s)
        for _, key in ipairs{ "confirm", "window" } do
            local w = s[key]; s[key] = nil; if w then UI:close(w) end
        end
    end
    function T.event(handler, ui)
        if handler == "onSuspend" or handler == "onShowingReader" then
            if handler == "onSuspend" then asleep = true end
            for owner in pairs(states) do T.retire(owner) end
        elseif handler == "onResume" then asleep = false
        elseif handler == "onCloseDocument" or handler == "onTeardown" or handler == "onSetRotationMode"
                or handler == "onScreenResize" or handler == "onChangeSize" or handler == "onDocumentRerendered"
                or handler == "onShowBookshelf" or handler == "onOpenBookshelfProfile"
                or handler == "onShowHomescreen" or handler == "onGoHome" then T.retire(ui) end
    end
    local function stamp(file)
        local a = require("libs/libkoreader-lfs").attributes(file)
        if a and a.mode == "file" then return tostring(a.modification) .. ":" .. tostring(a.size) end
    end
    local function plainSettings(DS, path, max)
        if not localFile(path) then return end
        local a = require("libs/libkoreader-lfs").symlinkattributes(path)
        if a and a.mode == "file" and type(a.size) == "number" and a.size > 0 and a.size <= max then
            -- Native light reader, never DocSettings:open/close/flush/repair.
            return DS.openSettingsFile(path)
        end
    end
    local function readBook(file)
        local before = stamp(file); if not before then return end
        local DS = require("docsettings")
        local source = DS:findSidecarFile(file)
        local ds = plainSettings(DS, source, 512 * 1024); if not ds then return end
        local pct = ds:readSetting("percent_finished")
        local summary, props = ds:readSetting("summary") or {}, ds:readSetting("doc_props") or {}
        if type(pct) ~= "number" or pct ~= pct or type(summary) ~= "table" or type(props) ~= "table" then return end
        if pct <= 0 or pct >= 1 then return false end
        if summary.status == "complete" or summary.status == "finished" or summary.status == "abandoned" then return false end
        if file:lower():match("%.cb[zr7t]$") then
            local ok, comic = pcall(function()
                return require("features/library/sui_metadata_providers").mergeComicInfo(file, props)
            end)
            if ok then props = comic end
        end
        local custom = DS.findCustomMetadataFile and DS:findCustomMetadataFile(file)
        if custom then
            local cds = plainSettings(DS, custom, 256 * 1024)
            local overrides = cds and cds:readSetting("custom_props")
            if type(overrides) == "table" then
                props = { title = overrides.title ~= nil and overrides.title or props.title,
                    authors = overrides.authors ~= nil and overrides.authors or props.authors }
            end
        end
        if before ~= stamp(file) then return end
        local author = props.authors
        if type(author) == "table" then
            local names = {}; for i = 1, math.min(#author, 4) do if type(author[i]) == "string" then names[#names + 1] = author[i] end end
            author = table.concat(names, ", ")
        end
        return { file = file, stamp = before, percent = pct, author = clip(author, 160),
            title = clip(props.title, 160) ~= "" and clip(props.title, 160) or clip(file:match("([^/]+)$"), 160) }
    end
    local function historyRecord(file, time)
        local hist = require("readhistory").hist or {}
        local Hidden = require("features/library/sui_recent_hidden")
        if Hidden.isHidden(file) or require("modules/module_books_shared").isHiddenFile(file) then return false end
        for i = 1, math.min(#hist, 200) do
            local entry = hist[i]
            if type(entry) == "table" and entry.file == file and entry.time == time and not entry.dim then return true end
        end
        return false
    end
    local function failure(id, err)
        require("logger").warn("OrbitUI reader panel action failed:", id, err)
        notify("This reader tool is unavailable. Use KOReader's normal menu instead.")
    end
    local function open(s, entry)
        if not active(s) then return end
        local function commit(allowed)
            if not active(s, allowed) then return end
            local ok, fresh = pcall(function()
                if historyRecord(entry.file, entry.time) then return readBook(entry.file) end
            end)
            if not ok or not fresh or fresh.stamp ~= entry.stamp then
                notify("This book or its reading status changed. Refresh Also reading before opening it."); return
            end
            local R = package.loaded["apps/reader/readerui"]
            -- No Home prepareReturn override: switching from a reader preserves
            -- the existing origin. Native ShowingReader/close/ReaderReady owns
            -- saving, profile autoexec and normal external progress sync.
            if s.confirm == allowed then s.confirm = nil end -- native ConfirmBox closes itself after OK
            T.retire(s.ui)
            if M._reader_pins then M._reader_pins.retire(s.ui) end
            local opened, err = pcall(function() R:showReader(entry.file) end)
            if not opened then failure("open", err) end
        end
        if G_reader_settings and G_reader_settings:isTrue("file_ask_to_open") then
            local token = {}; s.confirm_token = token
            local confirm = require("ui/widget/confirmbox"):new{
                text = _("Open this book?") .. "\n\n" .. entry.title,
                ok_callback = function()
                    if s.confirm_token == token then s.confirm_token = nil; commit(s.confirm) end
                end,
                cancel_callback = function() if s.confirm_token == token then s.confirm_token = nil end end,
            }
            s.confirm = confirm
            local native = confirm.onCloseWidget
            confirm.onCloseWidget = function(this, ...)
                if s.confirm == this then s.confirm = nil end
                if native then return native(this, ...) end
            end
            UI:show(confirm)
        else commit() end
    end
    local function action(s, entry)
        if not active(s) then return end
        if entry[1] == "pins" then
            T.retire(s.ui); M.readerPins().show(s.ui); return
        end
        local target = s.ui[entry[1]]
        if not target or not callable(target[entry[2]]) then failure(entry[1], "missing handler"); return end
        T.retire(s.ui)
        local ok, err = pcall(function()
            if entry[1] == "bookinfo" and s.file:lower():match("%.cb[zr7t]$") and target.show then
                local base = s.ui.doc_props or {}
                local props = readerComicProps(s.file, base)
                if props ~= base then
                    props.pages = s.settings:readSetting("doc_pages")
                    return target:show(s.settings, props)
                end
            end
            return target[entry[2]](target)
        end)
        if not ok then failure(entry[1], err) end
    end
    local function draw(s)
        local rows, window = {}, nil
        local function button(id, text, callback, enabled)
            return { id = id, text = text, enabled = enabled ~= false, callback = function()
                if s.window ~= window or not foreground(s) then return end
                if id == "close" or live(s) then return callback() end
                -- A fresh tab or refresh may recover an old navigation snapshot,
                -- but only over the same reader. Never reuse a stale book action.
                if (id == "tools" or id == "ongoing" or id == "refresh") and sameReader(s)
                        and readerForeground(UI, window) == s.ui then return callback() end
                T.retire(s.ui)
            end }
        end
        rows[1] = {
            button("tools", _("Tools"), function() T.show(s.ui) end, s.tab ~= "tools"),
            button("ongoing", _("Also reading"), function() T.show(s.ui, "ongoing") end, s.tab ~= "ongoing"),
        }
        if s.tab == "tools" then
            for i = 1, #actions, 2 do
                local row = {}
                for j = i, math.min(i + 1, #actions) do
                    local entry = actions[j]
                    local target = s.ui[entry[1]]
                    local spec = button(entry[1], _(entry[3]), function() action(s, entry) end,
                        entry[1] == "pins" or target and callable(target[entry[2]]) or false)
                    if entry[1] == "bookmark" and target and target._orbitui_bookmark_colors then
                        spec.hold_callback = button("bookmark_color", "", function()
                            T.retire(s.ui); M.bookmarkColorPicker(s.ui)
                        end).callback
                    end
                    row[#row + 1] = spec
                end
                rows[#rows + 1] = row
            end
            local props = s.ui.doc_props or {}
            local repo = package.loaded["lib/bookshelf_book_repository"]
            local indexed = repo and repo.cachedTagInfo and repo.cachedTagInfo(s.file)
            if props.series or props.series_name or (s.ui.document.info or {}).series or indexed and indexed.series_name then
                rows[#rows + 1] = { button("previous_volume", _("Previously in this series"), function()
                    T.retire(s.ui)
                    require("adapters/orbitui_next_volume").showPrevious(s.file)
                end) }
            end
            if s.ui.bookmark and s.ui.bookmark._orbitui_bookmark_colors then
                rows[#rows + 1] = { button("bookmark_colors", _("Colored bookmarks"), function()
                    T.retire(s.ui); M.showColoredBookmarks(s.ui)
                end) }
            end
            local selected = M.readerAI(s.ui)
            if selected then
                local coverage, has_mentions = M.readerXrayDetails(s.ui, selected)
                local xr_row = button("reader_ai", _(selected.label)
                    .. (selected.unavailable and (" · " .. _("Unavailable")) or ""), function()
                    local fresh = M.readerAI(s.ui)
                    if not fresh or fresh.plugin ~= selected.plugin or fresh.id ~= selected.id or fresh.unavailable then
                        notify("The selected X-Ray integration is unavailable. Check OrbitUI settings."); return
                    end
                    T.retire(s.ui)
                    local ok, result = pcall(M.openReaderAI, s.ui, selected)
                    if not ok or not result then failure("reader_ai", "unavailable integration") end
                end, not selected.unavailable)
                if coverage then xr_row.subtitle = string.format(_("Covers up to %d%%"), coverage) end
                rows[#rows + 1] = { xr_row }
                if has_mentions then
                    rows[#rows + 1] = { button("reader_mentions", _("X-Ray mentions"), function()
                        T.retire(s.ui)
                        local ok, err = pcall(M.openReaderXrayMentions, s.ui, selected)
                        if not ok then failure("reader_mentions", err) end
                    end) }
                end
            end
            local quick = {}
            for _i, spec in ipairs(reader_shortcuts) do
                local item = spec
                local plugin, handler = shortcut(s.ui, item)
                if plugin then
                    quick[#quick + 1] = button(item[1], shortcutLabel(plugin, item), function()
                        local current, invoke = shortcut(s.ui, item)
                        if current ~= plugin or invoke ~= handler then return end
                        T.retire(s.ui)
                        local ok, err = pcall(invoke, current)
                        if not ok then failure(item[1], err) end
                    end)
                end
            end
            if #quick > 0 then rows[#rows + 1] = quick end
            if footerForOptions(s.ui) then
                rows[#rows + 1] = { button("reader_footer", _("Reader status bar"), function()
                    T.retire(s.ui); footerOptions(s.ui)
                end) }
            end
        else
            for _, book in ipairs(s.books) do
                local entry = book
                rows[#rows + 1] = { button("book:" .. entry.file,
                    string.format("%s · %.0f%%", entry.title, entry.percent * 100), function() open(s, entry) end) }
            end
            local status = s.phase == "loading" and _("Checking recent reading data…")
                or s.phase == "paused" and _("Preparation paused. Tap Refresh to retry.")
                or s.phase == "error" and _("Could not read recent books. Tap Refresh to retry.")
                or #s.books == 0 and _("No other unfinished books in the checked recent files.")
                or _("Up to 12 unfinished books from the latest 200 history entries. Only local files are checked.")
            rows[#rows + 1] = {{ id = "state_status", text = status, enabled = false }}
            if s.missing > 0 then rows[#rows + 1] = {{
                text = string.format(_("%d reading-data records were unavailable."), s.missing), enabled = false }} end
            rows[#rows + 1] = { button("refresh", _("Refresh"), function() T.show(s.ui, "ongoing") end) }
        end
        if callable(s.ui.onClose) and callable(s.ui.showFileManager) then
            rows[#rows + 1] = { button("library", _("Library"), function()
                T.retire(s.ui)
                local ok, err = pcall(function()
                    -- Same native route as ReaderMenu's file-manager shortcut.
                    s.ui:onClose(); s.ui:showFileManager(s.file)
                end)
                if not ok then failure("library", err) end
            end) }
        end
        rows[#rows + 1] = { button("close", _("Close"), function() T.retire(s.ui) end) }
        local Screen = require("device").screen
        local props = type(s.ui.doc_props) == "table" and s.ui.doc_props or {}
        local ok_props, comic_props = pcall(readerComicProps, s.file, props)
        if ok_props then props = comic_props end
        local title = clip(props.display_title or props.title, 160)
        if title == "" then title = clip(s.file:match("([^/]+)$"), 160) end
        local ok, sheet = pcall(M.readerSheet, { title = title, ui = s.ui, author = props.authors,
            file = s.file, books = s.books, tab = s.tab, phase = s.phase, missing = s.missing, buttons = rows })
        if ok then window = sheet else
            require("logger").warn("OrbitUI reader sheet unavailable; using native dialog:", sheet)
            window = require("ui/widget/buttondialog"):new{ name = "orbitui_reader_panel",
                title = _("Reader panel") .. "\n" .. title,
                buttons = rows, width = math.floor(math.min(Screen:getWidth(), Screen:getHeight()) * .9), rows_per_page = 6 }
        end
        local original = window.onCloseWidget
        window.onCloseWidget = function(this, ...)
            if s.window == this then s.window = nil; cancel(s); s.closed = true; states[s.ui] = nil end
            if original then return original(this, ...) end
        end
        local old = s.window; s.window = window
        UI:show(window)
        if old then UI:close(old) end -- old close cannot retire its replacement
        return window
    end
    local function prepare(s)
        local job = { index = 1, seen = { [s.file] = true }, records = {} }
        s.job = job
        local clock = require("ui/time")
        local function pause()
            cancel(s); s.phase = "paused"
            local b = s.window and s.window.getButtonById and s.window:getButtonById("state_status")
            if b and b.setText then b:setText(_("Preparation paused. Tap Refresh to retry.")); UI:setDirty(s.window, "ui") end
        end
        job.step = function()
            if job.cancelled or s.job ~= job then return end
            if not live(s) then T.retire(s.ui); return end
            if not active(s) then pause(); return end
            local ok, err = pcall(function()
                local hist = require("readhistory").hist
                if type(hist) ~= "table" then error("missing reading history") end
                if not job.history then
                    job.history = hist
                    for i = 1, math.min(#hist, 200) do
                        local e = hist[i]
                        job.records[i] = type(e) == "table" and { file = e.file, time = e.time, dim = e.dim } or false
                    end
                end
                assert(hist == job.history, "reading history replaced")
                local start, count = clock.now(), 0
                local Hidden = require("features/library/sui_recent_hidden")
                local SH = require("modules/module_books_shared")
                while job.index <= #job.records and #s.books < 12 do
                    local record, current = job.records[job.index], hist[job.index]
                    job.index = job.index + 1; count = count + 1
                    if record then
                        assert(type(current) == "table" and current.file == record.file
                            and current.time == record.time and current.dim == record.dim, "reading history changed")
                        local file = record.file
                        if localFile(file) and not job.seen[file] and not record.dim
                                and not Hidden.isHidden(file) and not SH.isHiddenFile(file) then
                            job.seen[file] = true
                            local read, book = pcall(readBook, file)
                            if read and book then book.time = record.time; s.books[#s.books + 1] = book
                            elseif not read or book == nil then s.missing = s.missing + 1 end
                        end
                    end
                    if count >= 4 or clock.to_us(clock.since(start)) >= 8000 then break end
                end
            end)
            if not ok then
                require("logger").warn("OrbitUI reader panel preparation failed:", err)
                cancel(s); s.phase = "error"; draw(s)
            elseif job.index > #job.records or #s.books >= 12 then
                cancel(s); s.phase = "ready"; draw(s)
            else UI:scheduleIn(.01, job.step) end
        end
        UI:scheduleIn(.01, job.step)
    end
    function T.show(ui, tab)
        if not ui or not ui.document or not ui.doc_settings or not localFile(ui.document.file) then return end
        T.retire(ui)
        local s = { ui = ui, document = ui.document, file = ui.document.file, settings = ui.doc_settings,
            generation = UI._simpleui_navigation_generation, tab = tab == "ongoing" and "ongoing" or "tools",
            phase = "loading", books = {}, missing = 0 }
        states[ui] = s
        if not live(s) then states[ui] = nil; return end
        local top = readerForeground(UI)
        if top and (top.name == "bookshelf" or top.name == "homescreen" or top.name == "filemanager") then states[ui] = nil; return end
        if M._reader_pins then M._reader_pins.retire(ui) end
        local window = draw(s)
        if s.tab == "ongoing" then prepare(s) end
        return window
    end
    return T
end

function M.readerToolsEvent(handler, ui)
    if handler == "onCloseDocument" or handler == "onTeardown" then
        detachDictionary(ui)
        detachFooter(ui)
    end
    if M._reader_bottom then M._reader_bottom.event(handler, ui) end
    if M._reader_tools then M._reader_tools.event(handler, ui) end
end

function M.readerPinEvent(handler, ui)
    if M._reader_pins then M._reader_pins.event(handler, ui) end
end

return M
