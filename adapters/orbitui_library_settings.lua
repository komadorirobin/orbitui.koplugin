local M = {}
local Model = require("core/orbitui_libraries")
local _ = require("core/orbitui_i18n")
local function profiles() return require("lib/bookshelf_profiles") end
local function ui() return require("ui/uimanager") end
local watched = setmetatable({}, { __mode = "k" })
local function watch(build)
    local rows = build()
    watched[rows] = { build = build }
    return rows
end
local function refresh()
    for rows, observer in pairs(watched) do
        local fresh = observer.build()
        for i = #rows, 1, -1 do rows[i] = nil end
        for i, row in ipairs(fresh) do rows[i] = row end
        local host = observer.host and observer.host[1]
        if host and not host._closed then host._shim.updateItems() end
    end
end
local function changed()
    require("adapters/orbitui_libraries").changed()
    refresh()
end

local function input(title, value, save, allow_empty, exact)
    local dialog
    dialog = require("ui/widget/inputdialog"):new{
        title = title, input = value or "",
        buttons = {{
            { text = _("Cancel"), id = "close", callback = function() ui():close(dialog) end },
            { text = _("Save"), is_enter_default = true, callback = function()
                local text = dialog:getInputText() or ""
                if not exact then text = text:match("^%s*(.-)%s*$") end
                if text == "" and not allow_empty then return end
                ui():close(dialog)
                save(text)
            end },
        }},
    }
    ui():show(dialog)
    dialog:onShowKeyboard()
end

local function folder(start, save)
    local fs = require("libs/libkoreader-lfs")
    if not start or fs.attributes(start, "mode") ~= "directory" then
        start = G_reader_settings and G_reader_settings:readSetting("home_dir")
        if not start or fs.attributes(start, "mode") ~= "directory" then start = "/" end
    end
    ui():show(require("ui/widget/pathchooser"):new{
        path = start, select_directory = true, select_file = false, show_files = false,
        onConfirm = function(path) if Model.path(path) then save(Model.path(path)) end end,
    })
end

local function menu(title, rows)
    if type(rows) == "function" then rows = watch(rows) end
    local host = require("lib/bookshelf_menu_host").show{ title = title, item_table = rows }
    if watched[rows] then watched[rows].host = setmetatable({ host }, { __mode = "v" }) end
    return host
end

local function edit(key, fn)
    if profiles().edit(key, fn) then changed() end
end

local function indexOf(list, key)
    for i, item in ipairs(list) do
        if item.key == key then return i end
    end
end

-- Resolve both stable IDs against the latest inventory, never a saved row index.
local function place(list, key, neighbour, after)
    local from, to = indexOf(list, key), indexOf(list, neighbour)
    if not from or not to or from == to then return end
    local item = table.remove(list, from)
    to = indexOf(list, neighbour)
    table.insert(list, to + (after and 1 or 0), item)
end

local function position(index, count)
    return string.format(_("Position %d of %d"), index, count)
end

local function info(text)
    return { text = text, enabled_func = function() return false end }
end

local function orderMenu(title, selected, read, save, help)
    return menu(title, function()
        local list = read()
        local index = indexOf(list, selected) or (#list > 0 and 1)
        if not index then return {} end
        selected = list[index].key
        local rows = { info(list[index].label .. " — " .. position(index, #list)) }
        local function control(neighbour, after, boundary)
            if not neighbour then return info(_(boundary)) end
            local key, target = selected, neighbour.key
            return { text = string.format(_(after and "Place after %s" or "Place before %s"), neighbour.label),
                callback = function() save(key, target, after) end }
        end
        rows[#rows + 1] = control(list[index - 1], false, "Already first")
        rows[#rows + 1] = control(list[index + 1], true, "Already last")
        for i, item in ipairs(list) do
            local key = item.key
            rows[#rows + 1] = { text = string.format("%d. %s", i, item.label), radio = true,
                checked_func = function() return selected == key end,
                callback = function() selected = key; refresh() end }
        end
        rows[#rows + 1] = { text = _("About this order"), callback = function()
            require("core/orbitui_context").notify(_(help))
        end }
        return rows
    end)
end

function M.orderLibraries()
    return orderMenu(_("Order libraries"), nil, function() return profiles().list(true) end,
        function(key, target, after)
            edit(key, function(_, config) place(config.sections, key, target, after) end)
        end, "Tap a library to select it, then place it before or after its neighbour. The numbered list updates immediately. This orders library profiles, not navigation buttons. For equally specific matching folders, the first enabled library wins. No books are moved.")
end

function M.orderChips(key, selected)
    return orderMenu(_("Order chips"), selected, function()
        local section = profiles().get(key, true)
        return section and section.chips or {}
    end, function(id, target, after)
        edit(key, function(section) place(section.chips, id, target, after) end)
    end, "Tap a chip to select it, then place it before or after its neighbour. The numbered list updates immediately and matches the chip bar from left to right. No books are moved.")
end

local function covered(section, path)
    for _i, root in ipairs(section.roots) do
        if Model.contains(path, root) then return true end
    end
    return false
end

local function shelfFolder(key, id, old, path)
    local p = profiles()
    local section = p.get(key, true)
    local chip = p.chip(section, id)
    if not chip or chip.source.kind ~= "folder" or chip.source.id ~= old then return end
    if old == path then return end
    local function save()
        -- A chooser/confirmation may outlive the chip that opened it.
        local current = p.get(key, true)
        local target = p.chip(current, id)
        if not target or target.source.kind ~= "folder" or target.source.id ~= old then return end
        edit(key, function(s)
            p.chip(s, id).source.id = path
            if not covered(s, path) then s.roots[#s.roots + 1] = path end
        end)
    end
    if covered(section, path) then save(); return end
    ui():show(require("ui/widget/confirmbox"):new{
        text = string.format(_("Add %s to library '%s' and use it for this chip? This also includes the folder in library-wide search and reader-return matching. Other chip sources and existing library folders are kept. No files are moved."), path, section.label),
        ok_text = _("Add folder and use"), ok_callback = save,
    })
end

function M.folderItems(key)
    local p, rows = profiles(), {}
    local section = p.get(key, true)
    if not section then return rows end
    rows[#rows + 1] = { text = _("About library folders"), callback = function()
        require("core/orbitui_context").notify(_("These folders define the whole library, including search and reader-return matching. To change only one chip, open that chip's Folder setting. Replacing a library folder also remaps chip sources beneath it; no files are moved."))
    end }
    for _i, root in ipairs(section.roots) do
        local path = root
        rows[#rows + 1] = { text = _("Folder") .. ": " .. path, callback = function()
            folder(path, function(replacement)
                if replacement == path then return end
                ui():show(require("ui/widget/confirmbox"):new{
                    text = string.format(_("Replace library folder %s with %s? All chip sources beneath this folder will be remapped too. Book files are not moved."), path, replacement),
                    ok_text = _("Replace folder"), ok_callback = function()
                        local current = p.get(key, true)
                        for _i, existing in ipairs(current and current.roots or {}) do
                            if existing == path then
                                if p.relocateRoot(key, path, replacement) then changed() end
                                return
                            end
                        end
                    end,
                })
            end)
        end }
    end
    return rows
end

function M.folders(key)
    local section = profiles().get(key, true)
    if section then return menu(section.label .. " / " .. _("Library folders (advanced)"),
        function() return M.folderItems(key) end) end
end

local sourceLabels = { orbitui_smart_manga = "Smart manga shelf",
    folder = "Folder", latest = "Recently added", authors = "Authors", series = "Series",
    recent = "Recent", favorites = "Favorites", next = "Next unread in series", bookorbit_want = "BookOrbit Want to Read",
    orbitui_epub_tags = "Smart EPUB tag chip" }

local tagHelp = "This chip uses local EPUB tags, not genres, collections or server-only tags. Opening it checks cached tags without reading every EPUB. Indexed matches may be incomplete. Swipe down on the chip or choose Update tag matches to read missing or changed files. Stop keeps checked results. Matches update when you refresh; no books are copied, moved or edited."

function M.tagChip(opts)
    opts = opts or {}
    local Query, I = require("core/orbitui_shelf_query"), require("adapters/orbitui_integrations")
    local P = profiles()
    local target = opts.profile or (P.list()[1] or {}).key
    local existing = opts.id and P.chip(P.get(target), opts.id)
    if opts.id and (not existing or not Query.tagKey(existing.source)) then return end
    local source = existing and Model.copy(existing.source)
        or { kind = Query.tag_kind, version = 1, profile = target, scope = "library", rule = I.embeddedTagRule(opts.tag) }
    if not source.rule or not P.get(target) then
        require("core/orbitui_context").notify(_("Add a library before creating a tag chip.")); return
    end
    local name = existing and existing.label or opts.tag
    local expected = existing and Query.tagKey(existing.source)
    local expected_label = existing and existing.label
    local generation, host = ui()._simpleui_navigation_generation, nil
    local function current()
        if host and host._closed or generation ~= ui()._simpleui_navigation_generation
                or opts.is_current and not opts.is_current() or not P.get(target) then return false end
        if opts.id then
            local chip = P.chip(P.get(target), opts.id)
            if not chip or chip.label ~= expected_label or Query.tagKey(chip.source) ~= expected then return false end
        end
        return true
    end
    local function guarded(fn)
        return function(...) if current() then return fn(...) end end
    end
    local function addTag(tag)
        local rule = Model.copy(source.rule)
        rule.tags[#rule.tags + 1] = tag
        local valid = I.embeddedTagRule(rule)
        if valid then source.rule = valid; refresh()
        else require("core/orbitui_context").notify(_("Use 1–16 exact tag names, without empty names or control characters.")) end
    end
    local function build()
        if not current() then return {} end
        local rows = {
            info(_("EPUB tags (offline)")),
            { text = _("Name") .. ": " .. name, callback = guarded(function()
                input(_("Shelf name"), name, guarded(function(text) name = text; refresh() end))
            end) },
        }
        if not opts.id then
            rows[#rows + 1] = { text = _("Library") .. ": " .. P.get(target).label, sub_item_table_func = function()
                local out = {}
                for _i, profile in ipairs(P.list()) do
                    local key = profile.key
                    out[#out + 1] = { text = profile.label, radio = true, checked_func = function() return target == key end,
                        callback = guarded(function() target, source.profile = key, key; refresh() end) }
                end
                return out
            end }
        end
        rows[#rows + 1] = { text = _("Search scope") .. ": " .. _(source.scope == "library" and "Selected library" or "All local libraries"), sub_item_table = {
            { text = _("Selected library"), radio = true, checked_func = function() return source.scope == "library" end,
                callback = guarded(function() source.scope = "library"; refresh() end) },
            { text = _("All local libraries"), radio = true, checked_func = function() return source.scope == "all" end,
                callback = guarded(function() source.scope = "all"; refresh() end) },
        } }
        rows[#rows + 1] = { text = _("Match tags") .. ": " .. _(source.rule.mode == "all" and "All selected tags (AND)" or "At least one tag (OR)"), sub_item_table = {
            { text = _("All selected tags (AND)"), radio = true, checked_func = function() return source.rule.mode == "all" end,
                callback = guarded(function() source.rule.mode = "all"; refresh() end) },
            { text = _("At least one tag (OR)"), radio = true, checked_func = function() return source.rule.mode == "any" end,
                callback = guarded(function() source.rule.mode = "any"; refresh() end) },
        } }
        local picked = {}
        for _i, tag in ipairs(source.rule.tags) do
            picked[tag] = true
            rows[#rows + 1] = { text = _("Remove tag") .. ": " .. tag, enabled_func = function() return #source.rule.tags > 1 end,
                callback = guarded(function()
                    for i, value in ipairs(source.rule.tags) do if value == tag then table.remove(source.rule.tags, i); break end end
                    refresh()
                end) }
        end
        local additions = {{ text = _("Enter exact tag name…"), callback = guarded(function()
            input(_("Exact EPUB tag name"), "", guarded(addTag), false, true)
        end) }}
        for _i, tag in ipairs(opts.tags or {}) do
            if not picked[tag] then additions[#additions + 1] = { text = tag, callback = guarded(function() addTag(tag) end) } end
        end
        rows[#rows + 1] = { text = _("Add tag…"), sub_item_table = additions }
        rows[#rows + 1] = { text = _("About indexed matches"), callback = guarded(function()
            require("core/orbitui_context").notify(_(tagHelp))
        end) }
        rows[#rows + 1] = { text = _("Save chip"), callback = guarded(function()
            source.rule = I.embeddedTagRule(source.rule)
            if not source.rule then return end
            local saved_id = opts.id
            P.edit(target, function(section)
                if saved_id then
                    local chip = P.chip(section, saved_id)
                    local replacement = Model.copy(chip.source)
                    for _i, field in ipairs{ "kind", "version", "profile", "scope", "rule" } do
                        replacement[field] = Model.copy(source[field])
                    end
                    chip.source, chip.label = replacement, name
                else
                    local n, used = tonumber(section.next_shelf_id) or 1, {}
                    for _, chip in ipairs(section.chips) do used[chip.key] = true end
                    while used["shelf_" .. n] do n = n + 1 end
                    saved_id, section.next_shelf_id = "shelf_" .. n, n + 1
                    section.chips[#section.chips + 1] = { key = saved_id, label = name, source = Model.copy(source) }
                end
            end)
            require("lib/bookshelf_menu_host").close(host)
            changed()
            if opts.on_saved then opts.on_saved(target, saved_id) end
            require("core/orbitui_context").notify(_("Tag chip saved. Open it for indexed matches; swipe down to update missing tags."))
        end) }
        rows[#rows + 1] = { text = _("Cancel"), callback = function() require("lib/bookshelf_menu_host").close(host) end }
        return rows
    end
    host = menu(_(opts.id and "Edit tag chip" or "Create tag chip"), build)
    return host
end

local function nameShelf(key, draft, default_label, still_available)
    input(_("Shelf name"), default_label, function(label)
        if still_available and not still_available() then return end
        edit(key, function(section)
            local n = tonumber(section.next_shelf_id) or 1
            while indexOf(section.chips, "shelf_" .. n) do n = n + 1 end
            section.next_shelf_id = n + 1
            local chip = Model.copy(draft)
            chip.key, chip.label = "shelf_" .. n, label
            section.chips[#section.chips + 1] = chip
            local path = chip.source.kind == "folder" and chip.source.id
            if path and not covered(section, path) then section.roots[#section.roots + 1] = path end
        end)
    end)
end

local function registeredShelf(key, sources, kind)
    local spec = sources.get(kind)
    local function available() return spec and sources.get(kind) == spec and sources.isAvailable(kind) end
    if not available() then return end
    local draft = { source = { kind = kind } }
    local finished = false
    local function picked(accepted)
        if finished then return end
        finished = true
        if accepted == false or not available() or not profiles().get(key, true) then return end
        if type(draft.source) ~= "table" then return end
        draft.source.kind = kind
        if not draft.sort_priority and type(spec.sort_default) == "table" then
            draft.sort_priority = Model.copy(spec.sort_default)
        end
        if spec.new_shelf and not sources.call(spec, "new_shelf", draft) then return end
        if type(draft.source) ~= "table" or draft.source.kind ~= kind then return end
        local _, label = sources.call(spec, "shelf_name", draft.source)
        if type(label) ~= "string" or not label:match("%S") then label = sources.label(kind) or kind end
        if type(draft.label) == "string" and draft.label:match("%S") then label = draft.label end
        nameShelf(key, Model.copy(draft), label, available)
    end
    if spec.pick then sources.call(spec, "pick", draft, picked) else picked() end
end

local modes = {
    { "to_read", "Still to read" }, { "reading", "In progress" },
    { "available", "Next volume available" }, { "paused", "Paused series" },
    { "caught_up", "Caught up" }, { "unstarted", "Not started" },
}

local function modeItems(key, id)
    local rows, p = {}, profiles()
    for _i, pair in ipairs(modes) do
        local mode, label = pair[1], _(pair[2])
        rows[#rows+1] = { text = label, radio = true,
            checked_func = id and function()
                local c = p.chip(p.get(key, true), id)
                return c and c.source.mode == mode
            end or nil,
            callback = function()
                if not id then
                    nameShelf(key, { source = { kind = "orbitui_smart_manga", mode = mode } },
                        mode == "to_read" and _("Smart manga shelf") or label)
                else
                    edit(key, function(section)
                        local c = p.chip(section, id)
                        if c and c.source.kind == "orbitui_smart_manga" then c.source.mode = mode end
                    end)
                end
            end }
    end
    return rows
end

function M.smartFilter(key, id)
    return menu(_("Series filter"), function() return modeItems(key, id) end)
end

function M.addShelf(key)
    local section = profiles().get(key, true)
    if not section then return end
    local sources = require("lib/bookshelf_sources")
    local rows = { { text = _("Folder"), callback = function()
        folder(section.roots[1], function(path)
            nameShelf(key, { source = { kind = "folder", id = path } }, path:match("([^/]+)$") or path)
        end)
    end } }
    for _i, kind in ipairs({ "latest", "authors", "series", "recent", "favorites", "next", "bookorbit_want" }) do
        if not sources.get(kind) then
            local label = _(sourceLabels[kind])
            rows[#rows + 1] = { text = label, callback = function()
                nameShelf(key, { source = { kind = kind } }, label)
            end }
        end
    end
    rows[#rows+1] = { text = _("Smart manga shelf"), sub_item_table = modeItems(key) }
    for _, kind in ipairs(sources.pickerIds()) do
        if kind ~= "folder" then
            rows[#rows + 1] = { text = sources.label(kind) or kind,
                callback = function() registeredShelf(key, sources, kind) end }
        end
    end
    return menu(_("Add shelf"), rows)
end

function M.shelfItems(key, id)
    local p = profiles()
    local section = p.get(key, true)
    local chip = p.chip(section, id)
    if not chip then return {} end
    local function update(fn)
        edit(key, function(current)
            local target = p.chip(current, id)
            if target then fn(target, current) end
        end)
    end
    local sources = require("lib/bookshelf_sources")
    local kind = chip.source.kind
    local rows = {
        require("adapters/orbitui_settings").scopeRow("shelf", section.label .. " / " .. chip.label),
        { text = _("Rename"), callback = function()
            input(_("Shelf name"), chip.label, function(text) update(function(c) c.label = text end) end)
        end },
        info(_("Source") .. ": " .. (sources.label(kind) or _(sourceLabels[kind] or kind))),
    }
    if sources.isAvailable(kind) then
        local draft = Model.copy(chip)
        local spec = sources.get(kind)
        for row_index, group in ipairs(sources.editorRows(kind, draft) or {}) do
            for column, button in ipairs(group) do
                rows[#rows + 1] = { text = sources.buttonText(button, draft), callback = function()
                    local function current()
                        return p.chip(p.get(key, true), id) == chip and sources.get(kind) == spec
                            and sources.isAvailable(kind)
                    end
                    if not current() then return end
                    -- The picker can outlive this menu. Only its confirmation may write to the profile.
                    local working = Model.copy(chip)
                    local options = sources.editorRows(kind, working)
                    local choice = options and options[row_index] and options[row_index][column]
                    if not choice then return end
                    local finished = false
                    local function done(accepted)
                        if finished then return end
                        finished = true
                        if accepted == false or not current() or type(working.source) ~= "table"
                                or working.source.kind ~= kind then return end
                        if type(working.label) ~= "string" or not working.label:match("%S") then return end
                        edit(key, function(section)
                            local replacement = Model.copy(working)
                            replacement.key = id
                            section.chips[indexOf(section.chips, id)] = replacement
                        end)
                    end
                    sources.call(choice, "callback", working, done)
                end }
            end
        end
    end
    if chip.source.kind == "folder" then
        rows[#rows + 1] = { text = _("Folder") .. ": " .. chip.source.id, callback = function()
            folder(chip.source.id, function(path) shelfFolder(key, id, chip.source.id, path) end)
        end }
    end
    if kind == "orbitui_smart_manga" then
        rows[#rows+1] = { text = _("Series filter"), sub_item_table = modeItems(key, id) }
    end
    if chip.source.kind == "orbitui_epub_tags" then
        rows[#rows + 1] = info(require("core/orbitui_shelf_query").tagStatus(chip.source))
        rows[#rows + 1] = { text = _("Edit tag chip"), callback = function() M.tagChip{ profile = key, id = id } end }
        rows[#rows + 1] = { text = _("Update tag matches…"), callback = function()
            local Query = require("core/orbitui_shelf_query")
            local expected = Query.tagKey(chip.source)
            Query.tagRefresh(chip.source, { is_current = function()
                local current = p.chip(p.get(key), id)
                return current and Query.tagKey(current.source) == expected
            end })
        end }
        rows[#rows + 1] = { text = _("About indexed matches"), callback = function()
            require("core/orbitui_context").notify(_(tagHelp))
        end }
    end
    rows[#rows + 1] =
        { text = _("Appearance"), callback = function()
            require("core/orbitui_context").withShelf(key, function(widget) widget:_showProfileShelfStyle(id) end)
        end }
    rows[#rows + 1] = { text = position(indexOf(section.chips, id), #section.chips),
        callback = function() M.orderChips(key, id) end }
    if chip.kind == "folder" then
        rows[#rows + 1] = { text = _("Group subfolder as a box") .. ": " .. (chip.group_folder_name or _("Off")),
            callback = function()
                input(_("Subfolder name (empty disables grouping)"), chip.group_folder_name, function(text)
                    if text:find("/", 1, true) or text == "." or text == ".." then return end
                    update(function(c) c.group_folder_name = text ~= "" and text or nil end)
                end, true)
            end }
        rows[#rows + 1] = { text = _("Folder cards already show their titles"),
            checked_func = function() return chip.folders_only == true end,
            callback = function() update(function(c) c.folders_only = not c.folders_only end) end }
        rows[#rows + 1] = { text = _("Limit folder lists to three rows"),
            checked_func = function() return chip.folder_list_max == 3 end,
            callback = function() update(function(c) c.folder_list_max = c.folder_list_max ~= 3 and 3 or nil end) end }
    end
    rows[#rows + 1] = { text = _("Remove shelf"), enabled_func = function() return #section.chips > 1 end, callback = function()
        ui():show(require("ui/widget/confirmbox"):new{
            text = _("Remove this shelf? Books and saved appearance settings will not be deleted."),
            ok_text = _("Remove"), ok_callback = function()
                update(function(_, s)
                    if #s.chips <= 1 then return end
                    for i, c in ipairs(s.chips) do if c.key == id then table.remove(s.chips, i); break end end
                end)
            end,
        })
    end }
    return rows
end

function M.shelf(key, id)
    local section = profiles().get(key, true)
    local chip = profiles().chip(section, id)
    if chip then return menu(section.label .. " / " .. chip.label, function() return M.shelfItems(key, id) end) end
end

function M.sectionItems(key)
    local p, rows = profiles(), {}
    local section = p.get(key, true)
    if not section then return {} end
    rows[#rows + 1] = require("adapters/orbitui_settings").scopeRow("library", section.label)
    rows[#rows + 1] = { text = _("Series check"), orbitui_navigation = true,
        enabled_func = function() return p.get(key) ~= nil end,
        callback = function() require("adapters/orbitui_series_check").show(key) end }
    rows[#rows + 1] = { text = _("Rename"), callback = function()
        input(_("Library name"), section.label, function(text) edit(key, function(s) s.label = text end) end)
    end }
    rows[#rows + 1] = { text = _("Icon"), callback = function()
        require("features/sui_quickactions").showIconPicker(section.icon, function(icon)
            edit(key, function(s) s.icon = icon end)
        end, section.label, nil, nil, true)
    end }
    rows[#rows + 1] = { text = _("Enabled"), checked_func = function()
        return p.get(key, true).enabled ~= false
    end, callback = function() edit(key, function(s) s.enabled = s.enabled == false end) end }
    rows[#rows + 1] = { text = _("Order chips"), callback = function() M.orderChips(key) end }
    for _, chip in ipairs(section.chips) do
        local id = chip.key
        rows[#rows + 1] = { text = chip.label, callback = function() M.shelf(key, id) end }
    end
    rows[#rows + 1] = { text = _("Add shelf"), callback = function() M.addShelf(key) end }
    rows[#rows + 1] = { text = _("Library folders (advanced)"), callback = function() M.folders(key) end }
    rows[#rows + 1] = { text = _("Add to dock"), enabled_func = function()
        return p.get(key) ~= nil
    end, callback = function() M.addToBar(require("adapters/orbitui_libraries").actionId(key)) end }
    rows[#rows + 1] = { text = _("Use for Library shortcut"), enabled_func = function()
        return p.get(key) ~= nil
    end, callback = function()
        require("adapters/orbitui_libraries").setBookshelfTarget(key)
        M.addToBar(require("adapters/orbitui_navbar").bookshelf_action)
    end }
    return rows
end

function M.section(key)
    local section = profiles().get(key, true)
    if section then return menu(section.label, function() return M.sectionItems(key) end) end
end

local function items()
    local rows = {}
    for _i, section in ipairs(profiles().list(true)) do
        local key = section.key
        rows[#rows + 1] = { text = section.label .. (section.enabled == false and " (" .. _("Off") .. ")" or ""),
            callback = function() M.section(key) end }
    end
    rows[#rows + 1] = { text = _("Order libraries"), callback = M.orderLibraries }
    rows[#rows + 1] = { text = _("Add library section"), callback = function()
        input(_("Library name"), "", function(label)
            folder(nil, function(path) profiles().add(label, path); changed() end)
        end)
    end }
    return rows
end

function M.items() return watch(items) end

function M.addToBar(id)
    return require("adapters/orbitui_navbar").addShortcut(id)
end

function M.destinationItems()
    local Libraries = require("adapters/orbitui_libraries")
    local rows = { { text = _("Library (no fixed profile)"), radio = true,
        checked_func = function() return Libraries.bookshelfTarget() == nil end,
        callback = function() Libraries.setBookshelfTarget(nil) end } }
    for _i, section in ipairs(profiles().list()) do
        local key = section.key
        rows[#rows + 1] = { text = _(section.label), radio = true,
            checked_func = function() return Libraries.bookshelfTarget() == key end,
            callback = function() Libraries.setBookshelfTarget(key) end }
    end
    return rows
end

function M.navigationItems()
    local Libraries, Nav = require("adapters/orbitui_libraries"), require("adapters/orbitui_navbar")
    return {
        { text = _("Show Library in the dock"), checked_func = function()
            return Nav.hasAction(Nav.bookshelf_action)
        end, callback = function()
            if Nav.hasAction(Nav.bookshelf_action) then
                if not Nav.setAction(Nav.bookshelf_action, false) then
                    require("core/orbitui_context").notify(_("Keep at least two navigation buttons, or one with the page navigator."))
                end
            else M.addToBar(Nav.bookshelf_action) end
        end },
        { text_func = function()
            local key = Libraries.bookshelfTarget()
            local section = key and profiles().get(key)
            return _("Destination") .. ": " .. (key == nil and _("Library (no fixed profile)")
                or section and _(section.label) or _("Unavailable profile"))
        end, sub_item_table_func = M.destinationItems },
        { text = _("Profiles and chips"), sub_item_table_func = M.items },
    }
end

function M.navigation() return menu(_("Library shortcut"), M.navigationItems) end

function M.missingProfile(key)
    local rows = {
        { text = string.format(_("Profile '%s' is missing or disabled on this device."), tostring(key)),
            enabled_func = function() return false end },
        { text = _("Open Bookshelf"), callback = function(host)
            host.closeMenu()
            require("features/sui_quickactions").openBookshelfProfile(nil, {})
        end },
        { text = _("Configure Bookshelf navigation"), sub_item_table_func = M.navigationItems },
    }
    return menu(_("Bookshelf profile unavailable"), rows)
end

return M
