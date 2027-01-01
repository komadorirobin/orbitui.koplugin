-- Native widgets, not a screenshot: each book retains its own open/hold action.
local Model = require("core/orbitui_dashboard")
local _ = require("core/orbitui_i18n")
local Geom = require("ui/geometry")
local Frame = require("ui/widget/container/framecontainer")
local Input = require("ui/widget/container/inputcontainer")
local Overlap = require("ui/widget/overlapgroup")
local GestureRange = require("ui/gesturerange")
local BB = require("ffi/blitbuffer")
local UI = require("infra/sui_core")
local Style = require("features/sui_style")
local SH = require("modules/module_books_shared")
local Device = require("device")
local Screen = Device.screen

local M = {}
local Dashboard = Input:extend{}
local cover_colours = setmetatable({}, { __mode = "k" })
local cover_colour_count = 0

function M.colourSupported()
    return Screen.isColorScreen and Screen:isColorScreen()
        and Screen.isColorEnabled and Screen:isColorEnabled()
        and BB.ColorRGB32 ~= nil and BB.isColor8 ~= nil or false
end

-- Find the borrowed ImageWidget bitmap in the native cover/shadow containers.
-- Never hold an extra strong reference, mutate, scale, invert or free it.
function M.coverColour(image)
    local visited = 0
    local function find(node, depth)
        if type(node) ~= "table" or depth > 5 or visited >= 24 then return end
        visited = visited + 1
        local bb = node.image
        if (type(bb) == "table" or type(bb) == "cdata") and bb.getPixel and bb.getWidth and bb.getHeight then return bb end
        for i = 1, math.min(#node, 8) do
            local found = find(node[i], depth + 1)
            if found then return found end
        end
    end
    local ok, result = pcall(function()
        local bb = find(image, 0)
        if not bb then return nil end
        if cover_colours[bb] ~= nil then return cover_colours[bb] or nil end
        local colour = Model.coverColour(bb:getWidth(), bb:getHeight(), function(x, y)
            local c = bb:getPixel(x, y):getColorRGB32()
            return c.r, c.g, c.b, c.alpha
        end)
        if cover_colour_count >= 32 then cover_colours, cover_colour_count = setmetatable({}, { __mode = "k" }), 0 end
        cover_colours[bb], cover_colour_count = colour or false, cover_colour_count + 1
        return colour
    end)
    return ok and result or nil
end

-- These decorative frames have no content; text/covers are separate siblings.
-- Explicit RGB fills/borders also work with older FrameContainer implementations
-- whose plain paintRoundedRect/paintBorder lose chroma with a C blitter.
function M.paintColourCard(frame, bb, x, y)
    local Colour = require("lib/bookshelf_color")
    frame.dimen.x, frame.dimen.y = x, y
    Colour.paintRoundedRect(bb, x, y, frame.width, frame.height, frame.background, frame.radius + frame.bordersize)
    Colour.paintBorder(bb, x, y, frame.width, frame.height, frame.bordersize, frame.color, frame.radius,
        not G_reader_settings or G_reader_settings:nilOrTrue("anti_alias_ui"))
end
local MONTHS = { "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December" }

local function rect(x, y, w, h) return { x = x, y = y, w = w, h = h } end

local function hit(area, x, y)
    return x >= area.x and x < area.x + area.w and y >= area.y and y < area.y + area.h
        and (not area.contains or area.contains(x - area.x, y - area.y))
end

local function secondsToNextMinute()
    return 60 - os.time() % 60
end

function Dashboard:modulesVisible(generation)
    if self._disposed or self._modules_suspended or generation ~= self._module_generation then return false end
    if require("device").screen_saver_mode then return false end
    local owner = self._dashboard_ctx and self._dashboard_ctx._screen_widget
    if owner and (owner._suspended or owner._parked) then return false end
    local ui = require("ui/uimanager")
    return not (owner and ui.getTopmostVisibleWidget) or ui:getTopmostVisibleWidget() == owner
end

function Dashboard:onSuspend()
    self._modules_suspended = true
    if self._module_tick then require("ui/uimanager"):unschedule(self._module_tick) end
end

function Dashboard:onResume()
    self._modules_suspended = false
    if self._module_tick then
        local ui = require("ui/uimanager")
        ui:unschedule(self._module_tick)
        ui:scheduleIn(0, self._module_tick)
    end
end

local function makeCover(fp, r, ctx)
    local image = SH.getBookCover(fp, r.w, r.h, false)
    if not image then
        local book = SH.getBookData(fp, ctx.prefetched and ctx.prefetched[fp], { skip_description = true })
        image = SH.coverPlaceholder(book.title, book.authors, r.w, r.h, false)
    end
    return image
end

function Dashboard:propagateEvent(event)
    -- KOReader normally gives children the tap first. A hosted module may
    -- have its own book-opening handler underneath the confirmation strip.
    if self._dashboard_data and self._dashboard_data.preview and event.handler == "onGesture" then return false end
    return Input.propagateEvent(self, event)
end

function Dashboard:onDashboardTap(_, ges)
    if not ges or not ges.pos then return end
    local x, y = ges.pos.x - self.dimen.x, ges.pos.y - self.dimen.y
    local actions = self._preview_actions or self._actions
    for i = #actions, 1, -1 do
        local action = actions[i]
        if hit(action, x, y) then action.tap(x - action.x, y - action.y); return true end
    end
    if self._dashboard_data.preview then return true end
end

function Dashboard:onDashboardHold(_, ges)
    if self._dashboard_data.preview then return true end
    self._held = nil
    if not ges or not ges.pos then return end
    local x, y = ges.pos.x - self.dimen.x, ges.pos.y - self.dimen.y
    return self:_holdAt(x, y)
end

function Dashboard:_holdAt(x, y, focused)
    local edit_enabled = require("infra/sui_store"):readSetting("simpleui_hs_settings_on_hold") ~= false
    local card
    if edit_enabled then
        for id, area in pairs(self._plan.cards or {}) do
            if hit(area, x, y) then
                card = id == "ladder" and "hero" or id
                break
            end
        end
    end
    for i = #self._actions, 1, -1 do
        local action = self._actions[i]
        if action.hold and (action == focused or not focused and hit(action, x, y)) then
            self._held = function() action.hold(card) end
            return true
        end
    end
    if not edit_enabled then return end
    self._held = function() self:editModules(card) end
    return true
end

function Dashboard:onDashboardHoldRelease()
    if not self._held then return end
    local held = self._held
    self._held = nil
    held()
    return true
end

-- A dashboard is a single touch widget. Expose its current action rectangles
-- to the Home focus scope without adding gesture handlers or copying the
-- layout. Paint the rings last, above covers, including overlapping fan books.
local function actionStop(widget, action)
    local stop = require("ui/widget/widget"):new{ dimen = Geom:new{ w = action.w, h = action.h } }
    local x, y = math.floor(action.w / 2), math.floor(action.h / 2)
    local function current()
        local actions = widget._preview_actions or widget._actions
        return not widget._disposed and actions[stop.index] == action
    end
    return require("engines/sui_focus").stop(stop, {
        on_select = function()
            if current() then action.tap(x, y) end
        end,
        on_hold = function()
            if current() and not widget._dashboard_data.preview then
                widget._held = nil
                widget:_holdAt(action.x + x, action.y + y, action)
                widget:onDashboardHoldRelease()
            end
        end,
    })
end

function Dashboard:paintTo(bb, x, y)
    if self.skip_paint or not self[1] then return end
    Input.paintTo(self, bb, x, y)
    -- InputContainer paints child 1. Only key users need the additional
    -- children, which can change independently when a single row repaints.
    local count = 0
    if Device.hasDPad and Device:hasDPad() then
        for i, action in ipairs(self._preview_actions or self._actions) do
            local stop = action.stop or actionStop(self, action)
            action.stop, stop.index = stop, i
            self[i + 1] = stop
            stop:paintTo(bb, x + action.x, y + action.y)
            count = i
        end
    end
    for i = #self, count + 2, -1 do self[i] = nil end
end

function Dashboard:editModules(id, close_book_menu)
    if self._disposed then return end
    local generation = self._module_generation
    local ctx = self._dashboard_ctx
    local native_settings
    local goal = self._dashboard_data.goal
    if ctx.open_settings_fn and (id == "streak" or id == "goal" and goal and (tonumber(goal.target) or 0) > 0) then
        native_settings = function(item)
            return ctx.open_settings_fn(id == "streak" and "reading_stats" or goal.module or "hardcover", item)
        end
    end
    local editor = require("adapters/orbitui_dashboard_settings")
    local show = close_book_menu and editor.showReplacement or editor.show
    show(ctx.pfx, { preview_owner = ctx._screen_widget, native_settings = native_settings, refresh_fn = function(layout_changed)
        if self._disposed or generation ~= self._module_generation then return end
        local owner = ctx._screen_widget
        -- The new layout can ask for statistics or recent books that were
        -- hidden in the classic layout's cached context.
        if layout_changed and owner and owner._refreshImmediate then owner:_refreshImmediate(false)
        elseif ctx.refresh_fn then ctx.refresh_fn() end
    end }, id, close_book_menu)
end

function Dashboard:free(full)
    if self._disposed then return end
    self._disposed = true
    if self._module_tick then require("ui/uimanager"):unschedule(self._module_tick) end
    Input.free(self, full)
end

-- SimpleUI routes interior swipes here, keeping screen-edge gestures intact.
function Dashboard:onSwipe(_, ges)
    if not ges or not ges.pos or (ges.direction ~= "west" and ges.direction ~= "east") then return end
    local x, y = ges.pos.x - self.dimen.x, ges.pos.y - self.dimen.y
    for _, area in ipairs(self._swipe_areas) do
        if hit(area, x, y) then
            self._held = nil
            area.turn(ges.direction == "west" and 1 or -1)
            -- Consume at either end too: never turn a Home page by accident.
            return true
        end
    end
end

function Dashboard:replaceContent(ctx, data)
    local old = self[1]
    if self._module_tick then require("ui/uimanager"):unschedule(self._module_tick); self._module_tick = nil end
    local current_file = data.current and data.current.file
    if self._focus_source ~= current_file then self._focus_file = nil end
    self._focus_source = current_file
    self._dashboard_ctx, self._dashboard_data = ctx, data
    self._actions, self._cover_slots, self._held, self._preview_actions = {}, {}, nil, nil
    self._module_cover_slots = {}
    self._hero_apply_colour = nil
    self._swipe_areas = {}
    self._module_generation = (self._module_generation or 0) + 1
    local owner = ctx._screen_widget
    local p = Model.plan(self.dimen.w, self.dimen.h, data.config,
        self._module_page or owner and owner._orbitui_dashboard_module_page, data.layout)
    self._module_page, self._plan = p.page, p
    if data.preview and not p.cards[data.preview.id] then
        for page = 1, p.pages do
            local other = Model.plan(self.dimen.w, self.dimen.h, data.config, page, data.layout)
            if other.cards[data.preview.id] or data.preview.id == "hero" and other.cards.ladder then
                p = other
                break
            end
        end
        self._module_page, self._plan = p.page, p
    end
    if owner and not data.preview then owner._orbitui_dashboard_module_page = p.page end
    self[1] = M.content(self, p, ctx, data)
    if old then old:free() end
end

function Dashboard:refreshCovers()
    local changed, all_done = false, true
    for _, slot in ipairs(self._cover_slots) do
        local image = SH.getBookCover(slot.file, slot.area.w, slot.area.h, false)
        if image then
            if slot.wrap then image = slot.wrap(image) end
            local bounds = slot.bounds or slot.area
            image.overlap_offset = { bounds.x, bounds.y }
            local parent = slot.parent or self[1]
            local old = parent[slot.index]
            parent[slot.index] = image
            old:free()
            if slot.hero and self._hero_apply_colour then self._hero_apply_colour(image) end
            changed = true
        else
            local config = package.loaded["infra/sui_config"]
            if not (config and config.isCoverMissing and config.isCoverMissing(slot.file)) then all_done = false end
        end
    end
    for _, slot in ipairs(self._module_cover_slots or {}) do
        if not slot.child or not slot.clip or slot.clip.failed or slot.clip.disposed then slot.done = true end
        if not slot.done and self:modulesVisible(self._module_generation) and slot.child and slot.clip and not slot.clip.failed and not slot.clip.disposed
                and slot.def and type(slot.def.updateCovers) == "function" then
            local ok, done, updated = pcall(slot.def.updateCovers, slot.child, slot.args)
            slot.done = not ok or done == true
            if ok and (updated == true or updated == nil and done) then changed = true end
        end
        if not slot.done and slot.def and type(slot.def.updateCovers) == "function" then all_done = false end
    end
    return changed, all_done
end

function M.content(widget, p, ctx, data)
    local root = Overlap:new{ dimen = Geom:new{ w = p.w, h = p.h }, allow_mirroring = false }
    local target, card_scope = root, nil
    local ink, paper, muted = BB.COLOR_BLACK, BB.COLOR_WHITE, BB.COLOR_DARK_GRAY
    local coloured = Model.colourMode(data.colour) ~= "off" and M.colourSupported()
    widget.dithered = coloured or nil
    local Accent = coloured and require("infra/sui_accent")
    local function colours(key, cover_hex)
        return coloured and Model.cardColours(key, data.colour, Screen.night_mode, cover_hex) or nil
    end
    local function native(hex) return hex and Accent.toColor(hex) end
    local function px(n) return math.max(1, math.floor(n * p.scale)) end
    local function add(child, x, y)
        child.overlap_offset = { x, y }
        target[#target + 1] = child
        return child
    end
    local function box(r, fill, border, key)
        local palette = colours(key)
        local stroke = px(p.cover_row and 2 or 1)
        local frame = Frame:new{
            dimen = Geom:new{ w = r.w, h = r.h }, width = r.w, height = r.h,
            margin = 0, padding = 0, radius = px(12), bordersize = stroke,
            background = fill or (palette and native(palette.fill)) or paper,
            color = p.cover_row and BB.COLOR_DARK_GRAY or border or (palette and native(palette.border)) or BB.COLOR_GRAY,
            Overlap:new{ dimen = Geom:new{ w = r.w - 2 * stroke, h = r.h - 2 * stroke } },
        }
        if coloured then frame.paintTo = M.paintColourCard end
        return add(frame, r.x, r.y)
    end
    local font_family
    if p.cover_row then
        local fonts = require("infra/sui_fonts")
        if not require("infra/sui_store"):readSetting(fonts.KEY_ENABLED) then
            font_family = fonts.FAMILY
        end
    end
    local function textFace(size, bold, italic)
        -- Geometry is already in device pixels; Font:getFace scales by DPI.
        local dpi = Screen:scaleBySize(1000) / 1000
        local face, widget_bold = Style.getStyledFace(font_family, math.max(7, size * p.scale) / dpi,
            italic and "italic" or bold == true and "bold" or "regular")
        -- Pass through KOReader's lighter, synthesized bold on the regular face.
        return face, type(bold) == "string" and bold or widget_bold
    end
    local function lineHeight(face)
        return math.floor(face.size * 1.3 + .5)
    end
    local function textBlockHeight(face, lines)
        local line_h = lineHeight(face)
        local glyph_h = face.ftsize:getHeightAndAscender()
        return lines * line_h + math.max(0, math.ceil(glyph_h - line_h))
    end
    local function text(value, x, y, w, size, bold, color, lines, fit_height, alignment, italic)
        if w < 1 then return end
        local face, is_bold = textFace(size, bold, italic)
        local args = { text = tostring(value or ""), face = face, bold = is_bold,
            fgcolor = color or ink, width = math.floor(w), max_width = math.floor(w) }
        if lines then
            args.max_lines, args.height_adjust = lines, fit_height or false
            args.height = (fit_height and lineHeight(face) or math.ceil(face.size * 1.3)) * lines
            args.height_overflow_show_ellipsis = true
            args.alignment = alignment
            return add(UI.makeTextBox(args, true), x, y)
        end
        return add(UI.makeColoredText(args), x, y)
    end
    local function action(r, tap, hold)
        local item = rect(r.x, r.y, r.w, r.h)
        item.tap, item.hold, item.contains = tap, hold, r.contains
        item.row_card = card_scope
        widget._actions[#widget._actions + 1] = item
    end
    local function settings(id)
        return function() if ctx.open_settings_fn then ctx.open_settings_fn(id) end end
    end
    local function cardTap(id, normal)
        local map = data.config and data.config.tap_actions
        local ref = map and map[id]
        if ref == nil then return normal end
        return function(...)
            if ref == false then return end
            if ctx.on_qa_tap and require("adapters/orbitui_dashboard_sources").resolveModule{ kind = "action", ref = ref } then
                ctx.on_qa_tap(ref)
            elseif normal then normal(...) end
        end
    end
    local function openLog(tab, card)
        local palette = colours(card)
        return require("adapters/orbitui_reading_log").open{
            tab = tab, accent = palette and palette.accent,
            get_goal = function()
                if data.goal and not (data.config and data.config.goal == "bookorbit") then return data.goal end
                return require("adapters/orbitui_dashboard").readGoal(ctx, data.config, true)
            end,
        }
    end
    local function bookHold(fp, module, card, fan)
        if not ctx.hold_fn then return end
        local replace = card and { text = _("Replace module…"),
            callback = function(close) widget:editModules(card, close) end }
        if card == "hero" then
            replace.presentation = function(close)
                require("adapters/orbitui_dashboard_settings").presentationItem(ctx.pfx, close).callback()
            end
            replace.presentation_label = _("Ongoing book display")
        end
        if fan and ctx.open_fn then
            replace = replace or {}
            replace.recap_label = _("Where was I?")
            replace.recap = function(close)
                close()
                require("adapters/orbitui_book_panel").showReadingRecap(fp, ctx.open_fn)
            end
        end
        return ctx.hold_fn(fp, module, replace)
    end
    local function bookAction(r, fp)
        action(r, function() if ctx.open_fn then ctx.open_fn(fp) end end,
            function(card) bookHold(fp, Model.id, card) end)
    end
    local function bar(x, y, w, value, dark, key)
        local palette = colours(key)
        add(UI.progressBar(math.max(1, math.floor(w)), Model.fraction(value), px(4),
            dark and paper or (palette and native(palette.accent)) or ink,
            dark and BB.COLOR_DARK_GRAY or BB.COLOR_LIGHT_GRAY), x, y)
    end
    local function cover(fp, r, hero, column_tap)
        local image = makeCover(fp, r, ctx)
        if image then
            add(image, r.x, r.y)
            widget._cover_slots[#widget._cover_slots + 1] = {
                file = fp, area = r, index = #target, parent = target, hero = hero, row_card = card_scope }
        end
        if not column_tap then bookAction(r, fp) end
        return image
    end
    local function title(label, r, dark)
        return text(label, r.x + p.pad, r.y + p.pad, r.w - p.pad * 2, 13, true, dark and paper or ink)
    end
    local function heading(key, fallback)
        return Model.heading(data.headings, key, fallback)
    end

    local header_start = #target + 1
    local date = os.date("*t")
    local header_left = p.cover_row and p.pad or 0
    local header_width = p.w - px(112) - header_left
    text(_(Model.greeting(date.hour)), header_left, 0, header_width, 23, true)
    text(string.format("%d %s %d", date.day, _(MONTHS[date.month]), date.year),
        header_left, px(30), header_width, 16, true)
    local search = rect(p.w - px(54), 0, px(54), px(52))
    -- The native search icon has padding inside its SVG viewBox.
    local search_size = px(24)
    local search_icon = Style.slotIconWidget("sui_search", search_size, ink)
        or require("ui/widget/iconwidget"):new{
            icon = "appbar.search", width = search_size, height = search_size,
        }
    search_icon.alpha = true
    local measured = search_icon:getSize()
    add(search_icon,
        search.x + math.floor((search.w - measured.w) / 2),
        search.y + math.floor((search.h - measured.h) / 2))
    action(search, function() require("core/orbitui_search").show() end)

    local add_area = rect(p.w - px(108), 0, px(48), px(52))
    local plus_size, stroke = px(16), px(1.5)
    local inset = math.floor((plus_size - stroke) / 2)
    local plus_x = add_area.x + math.floor((add_area.w - plus_size) / 2)
    local plus_y = add_area.y + math.floor((add_area.h - plus_size) / 2)
    add(UI.solidBar(plus_size, stroke, ink), plus_x, plus_y + inset)
    add(UI.solidBar(stroke, plus_size, ink), plus_x + inset, plus_y)
    action(add_area, function() widget:editModules("add") end)
    if (p.pages or 1) > 1 then
        -- These are dashboard pages, independent of Home and book-row pagers.
        local row = math.max(26, math.floor(p.header_h * .40))
        local y = p.header_h - row
        text(string.format("%d / %d", p.page, p.pages), p.w / 2 - px(25), y, px(55), 14, true)
        local function turn(delta)
            local next_page = math.max(1, math.min(p.pages, p.page + delta))
            if next_page == p.page then return end
            widget._module_page = next_page
            widget:replaceContent(ctx, data)
            require("ui/uimanager"):setDirty(ctx._screen_widget or widget, "ui", widget.dimen)
        end
        text("<", 0, y, px(42), 21, true, p.page > 1 and ink or muted)
        text(">", p.w - px(42), y, px(42), 21, true, p.page < p.pages and ink or muted)
        action(rect(0, y, px(54), row), function() turn(-1) end)
        action(rect(p.w - px(54), y, px(54), row), function() turn(1) end)
    end
    if ctx.has_wallpaper then
        local wp = require("features/sui_wallpaper")
        if wp.orbituiWallpaperInk then
            local surface = ctx.module_surface
            for i = header_start, #target do
                local child = target[i]
                local is_search = child == search_icon
                local paint = child.paintTo
                local original = child._fg or child.color
                function child:paintTo(bb, x, y)
                    local size = self:getSize()
                    local fg, dim, outline = wp:orbituiWallpaperInk(surface, x, y, size.w, size.h)
                    if not fg then return paint(self, bb, x, y) end
                    if self._inner then
                        if outline then
                            self._fg = outline
                            paint(self, bb, x - 1, y)
                            paint(self, bb, x + 1, y)
                            paint(self, bb, x, y - 1)
                            paint(self, bb, x, y + 1)
                        end
                        self._fg = original == muted and dim or fg
                    elseif is_search then
                        if fg ~= ink then return UI.paintInkIcon(self, bb, x, y, fg, paint) end
                    else
                        self.color = fg
                    end
                    paint(self, bb, x, y)
                    if self._inner then self._fg = original else self.color = original end
                end
            end
        end
    end

    local r = p.ladder
    local featured = data.featured and (r or p.hero)
    if featured then
        local Display = require("adapters/orbitui_ongoing_display")
        local Silverfish = require("adapters/orbitui_silverfish")
        local pet = p.ladder and Silverfish.snapshot()
        local area = featured
        local surface = box(area, nil, nil, "hero").background
        local tap = cardTap("hero")
        if tap then action(area, tap) end
        local group_index = #root + 1
        local function draw()
            for _, entries in ipairs({ widget._actions, widget._cover_slots, widget._swipe_areas }) do
                for i = #entries, 1, -1 do
                    if entries[i].row_card == "featured_books" then table.remove(entries, i) end
                end
            end
            local previous, scope = target, card_scope
            local group = Overlap:new{ dimen = Geom:new{ w = p.w, h = p.h }, allow_mirroring = false }
            target, card_scope = group, "featured_books"
            Display.draw({
                px = px, text = text, action = action, bar = bar, pad = p.pad, muted = muted, pet = pet,
                byline_ink = BB.COLOR_GRAY_6,
                line = function(size, bold, italic) return textBlockHeight(textFace(size, bold, italic), 1) end,
                textWidth = function(value, size, bold)
                    local face, weight = textFace(size, bold)
                    local probe = UI.makeColoredText{ text = value, face = face, bold = weight, width = p.w }
                    local width = probe:getSize().w
                    probe:free()
                    return width
                end,
                seeAll = function() require("adapters/orbitui_dashboard").showOngoing(ctx) end,
                rule = function(x, y, w) add(UI.solidBar(w, px(1), BB.COLOR_LIGHT_GRAY), x, y) end,
                sprite = function(value, size, x, y) add(Silverfish.spriteWidget(value, size, size, surface), x, y) end,
                openPet = Silverfish.openPet,
                bookAction = bookAction,
                open = function(file) if ctx.open_fn then ctx.open_fn(file) end end,
                hold = function(file, card) bookHold(file, Model.id, card, data.config.ongoing_style == "fan") end,
                swipe = function(bounds, turn)
                    local swipe = rect(bounds.x, bounds.y, bounds.w, bounds.h)
                    swipe.turn, swipe.row_card = turn, card_scope
                    widget._swipe_areas[#widget._swipe_areas + 1] = swipe
                end,
                button = function(b, size)
                    local frame = box(b, surface, ink)
                    frame.radius = px(5)
                    text(_("Read on") .. "  →", b.x, b.y + math.floor((b.h - textBlockHeight(textFace(size, true), 1)) / 2),
                        b.w, size, true, ink, 1, true, "center")
                end,
                cover = function(file, raw, bounds, wrap)
                    local image = SH.getBookCover(file, raw.w, raw.h, false)
                    local missing = not image
                    if missing then
                        local meta = SH.getBookData(file, ctx.prefetched and ctx.prefetched[file], { skip_description = true })
                        image = SH.coverPlaceholder(meta.title, meta.authors, raw.w, raw.h, false)
                    end
                    if image then
                        add(wrap and wrap(image) or image, bounds.x, bounds.y)
                        if missing then
                            widget._cover_slots[#widget._cover_slots + 1] = { file = file, area = raw,
                                bounds = bounds, wrap = wrap, index = #target, parent = group, row_card = card_scope }
                        end
                    end
                end,
            }, area, data, widget._focus_file, function(file)
                if widget._disposed or root ~= widget[1] then return end
                widget._focus_file = file
                local old = root[group_index]
                root[group_index] = draw()
                old:free()
                require("ui/uimanager"):setDirty(ctx._screen_widget or widget, "ui", Geom:new{
                    x = widget.dimen.x + area.x, y = widget.dimen.y + area.y, w = area.w, h = area.h })
            end)
            target, card_scope = previous, scope
            group.overlap_offset = { 0, 0 }
            return group
        end
        root[group_index] = draw()
    elseif r and p.cover_row then
        local Silverfish = require("adapters/orbitui_silverfish")
        local pet = Silverfish.snapshot()
        box(r, paper, nil, "hero")
        local tap = cardTap("hero")
        if tap then action(r, tap) end
        local left, right = r.x + p.pad, r.x + r.w - p.pad
        local width = right - left
        local top, bottom = r.y + p.pad, r.y + r.h - p.pad
        local see_all = text(_("See all") .. " ›", left, top, width, 13, true)
        local see_size = see_all:getSize()
        see_all.overlap_offset[1] = right - see_size.w
        local cover_top = top + math.max(px(21), see_size.h + px(5))
        action(rect(math.max(left, right - see_size.w - px(11)), r.y + px(3),
            math.min(width, see_size.w + px(11)), cover_top - r.y - px(3)), function()
            require("adapters/orbitui_dashboard").showOngoing(ctx)
        end)
        local gap = px(10)
        local caption_size, time_size, book_size = 14, 14, 18
        local time_bold = data.time_left and require("ui/font").FORCE_SYNTHETIZED_BOLD
        local pet_name_size, pet_detail_size = 16, 13
        local caption_h = textBlockHeight(textFace(caption_size, true), 1)
        local time_h = data.time_left and textBlockHeight(textFace(time_size, time_bold), 1) + px(2) or 0
        local book_h = data.current and textBlockHeight(textFace(book_size, true), 2) or 0
        local name_h = pet and textBlockHeight(textFace(pet_name_size, true), 1) or 0
        local detail_h = pet and textBlockHeight(textFace(pet_detail_size, false), 1) or 0
        local pet_h = pet and name_h + 2 * detail_h + 2 * px(3) or 0
        local footer_h = math.max(time_h + book_h, pet_h)
        local footer_y = footer_h > 0 and bottom - footer_h - gap or bottom
        local caption_y = footer_y - caption_h - px(5)
        local cover_base = caption_y - px(5)
        local count = data.config.cover_row_count
        local cover_w = math.min(math.floor((width - (count - 1) * gap) / count),
            math.floor((cover_base - cover_top) * 2 / 3))
        local cover_h = math.floor(cover_w * 3 / 2)
        local free_w = width - count * cover_w
        local intervals = math.max(1, count - 1)
        local title_caption = data.config.cover_row_caption == "title"
        local function column(book, index)
            local x = left + (index - 1) * cover_w + math.floor((index - 1) * free_w / intervals)
            cover(book.file, rect(x, cover_base - cover_h, cover_w, cover_h), false, true)
            if title_caption then
                text(Model.normalizeHeading(book.data.title), x, caption_y, cover_w, caption_size, true, ink)
            else
                local percent = math.floor(Model.fraction(book.data.percent) * 100 + .5)
                text(string.format("%d %%", percent), x, caption_y, cover_w, caption_size, true, ink, 1, true)
            end
            bookAction(rect(x, cover_base - cover_h, cover_w, footer_y - cover_base + cover_h), book.file)
        end
        if cover_w >= px(12) then
            if data.current then column(data.current, 1) end
            local offset = data.current and 1 or 0
            for i, book in ipairs(data.ongoing) do column(book, i + offset) end
        end
        if not data.current and #data.ongoing == 0 then
            text(_("Open a book to start reading."), left, cover_top, width, 15, false, muted, 2)
        end
        if footer_h > 0 and footer_y >= top then
            add(UI.solidBar(width, px(1.5), BB.COLOR_DARK_GRAY), left, footer_y)
            local y = footer_y + gap
            local book_w = pet and math.floor(width * .49) or width
            if data.current then
                if data.time_left then text(data.time_left, left, y, book_w, time_size, time_bold, ink, 1, true) end
                text(data.current.data.title, left, y + time_h, book_w, book_size, true, ink, 2, true)
                bookAction(rect(left, footer_y, book_w, bottom - footer_y), data.current.file)
            end
            if pet then
                local pet_x = data.current and left + book_w + gap or left
                local sprite_w = math.max(1, math.min(footer_h, math.floor((right - pet_x) / 4)))
                local text_right = right - sprite_w - px(5)
                local line_gap = math.floor((footer_h - name_h - 2 * detail_h) / 2)
                local function rightLabel(value, yy, size, bold)
                    text(value, pet_x, yy, text_right - pet_x, size, bold, ink, 1, true, "right")
                end
                rightLabel(pet.name, y, pet_name_size, true)
                rightLabel(pet.stage, y + name_h + line_gap, pet_detail_size)
                rightLabel(Silverfish.formatStats(pet), bottom - detail_h, pet_detail_size)
                add(Silverfish.spriteWidget(pet, sprite_w, footer_h, paper), right - sprite_w, y)
                action(rect(pet_x, footer_y, right - pet_x, bottom - footer_y), function() Silverfish.openPet(pet) end)
            end
        end
    elseif r then
        local Silverfish = require("adapters/orbitui_silverfish")
        local pet = Silverfish.snapshot()
        box(r, paper, BB.COLOR_LIGHT_GRAY, "hero")
        local tap = cardTap("hero")
        if tap then action(r, tap) end
        local left, right = r.x + p.pad, r.x + r.w - p.pad
        local cover_top, bottom = r.y + p.pad, r.y + r.h - p.pad
        local gap = math.max(3, px(10))
        local first_w = math.floor((right - left - 3 * gap) * .30)
        local other_x = left + first_w + gap
        local other_w = math.floor((right - other_x - 2 * gap) / 3)
        local has_footer = pet or data.time_left
        local foot_h = has_footer and math.max(30, px(48)) or 0
        local foot_y = bottom - foot_h
        local pct_y = foot_y - math.max(14, px(22))
        local author = data.current and require("infra/sui_text").formatAuthors(data.current.data.authors)
        local title_size, author_size = 15, 14
        local author_gap = px(2)
        local title_h = textBlockHeight(textFace(title_size, true), 2)
        local author_h = author and (textBlockHeight(textFace(author_size, false), 1) + author_gap) or 0
        -- Reserve two lines plus the current book's author so all percentages
        -- stay aligned, even when the first title wraps.
        local title_y = pct_y - title_h - author_h - px(4)
        local base = title_y - px(6)
        local cover_h = math.min(base - cover_top, math.floor(first_w * 1.35))
        local step = math.min(px(18), math.floor(cover_h / 6))
        local compact = cover_h < 22 or other_w < 26

        local columns, free_w = {}, right - left - other_w
        for i = 1, 4 do
            local w = i == 1 and first_w or other_w
            local h = compact and 0 or math.min(cover_h - step * (i - 1), math.floor(w * 1.35))
            local cw = math.floor(h * 2 / 3)
            columns[i] = { x = i == 1 and left or other_x + (i - 2) * (other_w + gap),
                w = w, cover_w = cw, cover_h = h }
            if i < 4 then free_w = free_w - cw end
        end
        if not compact then
            -- Equalise the gaps between cover edges while reserving a full title
            -- column on the right. Reuse the anchors for text and hit targets.
            local x = left
            for i, col in ipairs(columns) do
                col.x = x
                if i < 4 then
                    local spacing = math.floor(free_w * i / 3) - math.floor(free_w * (i - 1) / 3)
                    col.w = col.cover_w + spacing - gap
                    x = x + col.cover_w + spacing
                end
            end
            first_w, other_x = columns[1].w, columns[2].x
        end
        local function column(book, index)
            local col = columns[index]
            local x, w = col.x, col.w
            local is_current = index == 1
            if not compact then
                cover(book.file, rect(x, base - col.cover_h, col.cover_w, col.cover_h), false, true)
            end
            local y = compact and cover_top or title_y
            local title_label = text(book.data.title, x, y, w, title_size, true, ink, 2, true)
            if is_current and author and title_label and not compact then
                text(author, x, y + title_label:getSize().h + author_gap, w, author_size, false, ink, 1, true)
            end
            local progress = math.floor(Model.fraction(book.data.percent) * 100 + .5)
            if not compact then text(string.format("%d %%", progress), x, pct_y, w, 13, false) end
            bookAction(rect(x, cover_top, w, math.max(1, (is_current and bottom or foot_y) - cover_top)), book.file)
        end
        if data.current then column(data.current, 1)
        else text(_("Open a book to start reading."), left, cover_top, first_w, 13, false, muted, 2) end
        if #data.ongoing == 0 then
            text(_("No other books in progress."), other_x, cover_top, right - other_x, 13, false, muted, 2)
        end
        for i, book in ipairs(data.ongoing) do column(book, i + 1) end

        if has_footer and not compact then
            add(UI.solidBar(right - left, px(1), BB.COLOR_LIGHT_GRAY), left, foot_y)
            if data.time_left then text(data.time_left, left, foot_y + px(11), first_w, 15, true) end
            if pet then
                local sprite_w = px(31)
                local tx = right - sprite_w - gap
                local function rightLabel(value, y, size, bold)
                    local label = text(value, other_x, y, tx - other_x, size, bold)
                    if label then label.overlap_offset[1] = tx - math.min(tx - other_x, label:getSize().w) end
                end
                rightLabel(pet.name .. "  " .. pet.stage, foot_y + px(6), 13, true)
                rightLabel(Silverfish.formatStats(pet), foot_y + px(25), 14)
                add(Silverfish.spriteWidget(pet, sprite_w, foot_h - px(5), paper), right - sprite_w, foot_y + px(5))
                action(rect(other_x, foot_y, right - other_x, foot_h), function() Silverfish.openPet(pet) end)
            end
        end
    end

    -- Hero: covers stay in colour; only the surrounding card is dark.
    -- Night cards share light ink on a dark surface. The day-only hero
    -- emphasis must not become a bright white hole when the frame inverts.
    local dark = data.dark and not Screen.night_mode
    r = p.hero
    if r and not featured then
    local hero_frame = box(r, dark and ink or nil, dark and ink or nil, "hero")
    local hero_tap = cardTap("hero")
    if hero_tap then action(r, hero_tap) end
    if coloured then
        widget._hero_apply_colour = function(image)
            local palette = colours("hero", M.coverColour(image))
            hero_frame.background = (dark and native(palette.deep)) or (not dark and native(palette.fill)) or (dark and ink or paper)
            hero_frame.color = dark and hero_frame.background or native(palette.border)
        end
    end
    local label = data.current and data.current.data.status == "complete" and "Last opened" or "Continue reading"
    title(heading("hero", _(label)), r, dark)
    if data.current then
        local bd = data.current.data
        local h = r.h - p.pad * 2 - px(28)
        local cw = math.floor(math.min(h * 2 / 3, r.w * 0.40))
        local ch = math.floor(cw * 3 / 2)
        local cr = rect(r.x + p.pad, r.y + r.h - p.pad - ch, cw, ch)
        local hero_image = cover(data.current.file, cr, true)
        if widget._hero_apply_colour then widget._hero_apply_colour(hero_image) end
        local tx, ty = cr.x + cw + px(12), r.y + p.pad + px(34)
        local tw = r.x + r.w - p.pad - tx
        text(bd.title, tx, ty, tw, 18, true, dark and paper or ink, 2)
        text(require("infra/sui_text").formatAuthors(bd.authors) or "",
            tx, ty + px(53), tw, 13, false, dark and paper or muted, 2)
        local by = r.y + r.h - p.pad - px(35)
        bar(tx, by, tw, bd.percent, dark, "hero")
        text(string.format("%d%%", math.floor(Model.fraction(bd.percent) * 100 + 0.5)),
            tx, by + px(11), tw, 14, true, dark and paper or ink)
        bookAction(rect(tx, ty, tw, r.y + r.h - p.pad - ty), data.current.file)
    else
        text(_("Open a book to start reading."), r.x + p.pad, r.y + px(60),
            r.w - p.pad * 2, 17, false, dark and paper or ink, 3)
    end
    end

    local stats = data.stats
    local cover_summary = p.cover_row and p.cover_front
    local function summaryChart(key, x, y, w, bottom)
        local available = bottom - y
        if available < 6 then return end
        local palette = colours(key)
        local color = palette and native(palette.accent) or muted
        if key == "streak" and type(stats.streak_week) == "table" and #stats.streak_week >= 7 then
            local Charts = require("engines/sui_stats_charts")
            local size, gap = Charts.fitDots(7, w, available, px(12))
            if size then
                local recent = { (table.unpack or unpack)(stats.streak_week, #stats.streak_week - 6) }
                add(Charts.weekDots{ states = recent, size = size, gap = gap, color = color }, x, bottom - size)
            end
        elseif key == "week" and type(stats.week_series) == "table" then
            local today = (date.wday - 2) % 7 + 1
            local monday = os.date("%Y-%m-%d", os.time{
                year = date.year, month = date.month, day = date.day - today + 1, hour = 12,
            })
            local series = stats.week_series
            if series.start == monday and type(series.secs) == "table" and #series.secs == 7 then
                local Charts = require("engines/sui_stats_charts")
                local bar_w, gap = Charts.fitBars(7, w, px(19))
                if bar_w then
                    local chart = Charts.bars{
                        values = series.secs, bar_w = bar_w, gap = gap,
                        avail_h = math.min(available, px(29)), color = color, highlight = today,
                    }
                    if chart then add(chart, x, bottom - chart:getSize().h) end
                end
            end
        end
    end
    local tiles = {
        { "Pages today", tostring(stats.today_pages or 0), "pages", "pages_today" },
        { "Reading today", p.cover_front and stats.today_secs == nil and "—"
            or Model.duration(stats.today_secs, p.cover_front), "reading time", "reading_today" },
        { "Reading streak", cover_summary and stats.streak == nil and "—" or tostring(stats.streak or 0),
            stats.streak == 1 and "day in a row" or "days in a row", "streak" },
        { "This week", cover_summary and stats.week_secs == nil and "—"
            or Model.duration(stats.week_secs, cover_summary), "reading time", "week" },
    }
    local remote_stats = {}
    for i, tile in ipairs(tiles) do
        r = p.stats[i] or p.cards and p.cards[tile[4]]
        if r then
        local key = tile[4]
        box(r, nil, nil, key)
        local source = data.stat_sources and data.stat_sources[key]
        local note
        if source then
            remote_stats[key] = "bookorbit"
            if source == "unavailable" then
                tile[2], note = "—", _("No BookOrbit data")
            elseif source == "bookorbit" and data.stat_info and data.stat_info.as_of then
                if key == "reading_today" then tile[1] = "Reading time" end
                if key == "week" then tile[1] = "Weekly total" end
                note = string.format(_("As of %s"), data.stat_info.as_of)
            end
        end
        local label = heading(key, _(tile[1]))
        if source == "local" then label = label .. " · KOReader" end
        local opens_log = key == "streak"
        local has_override = data.config and data.config.tap_actions and data.config.tap_actions[key] ~= nil
        if opens_log and not has_override then
            local arrow_w = px(16)
            text(label, r.x + p.pad, r.y + p.pad, r.w - 2 * p.pad - arrow_w, 13, true)
            text("›", r.x + r.w - p.pad - arrow_w, r.y + p.pad, arrow_w, 16, true)
        else
            title(label, r)
        end
        if p.cover_front then
            local x, y, w = r.x + p.pad, r.y + p.pad + math.max(17, px(27)), r.w - p.pad * 2
            local amount = text(tile[2], x, y, w, 25, true)
            if cover_summary and amount then
                local size = amount:getSize()
                if tile[4] == "streak" and stats.streak ~= nil then
                    local offset = size.w + px(6)
                    local unit = text(_(stats.streak == 1 and "day" or "days"), x + offset, y, w - offset, 15, false)
                    if unit then
                        unit.overlap_offset[2] = y + (amount._inner or amount):getBaseline()
                            - (unit._inner or unit):getBaseline()
                    end
                end
                if not note then summaryChart(key, x, y + size.h + px(4), w, r.y + r.h - p.pad) end
            end
        else
            text(tile[2], r.x + p.pad, r.y + math.floor(r.h * 0.40), r.w - p.pad * 2, 23, true)
        end
        if note and r.w - 2 * p.pad < 10 * math.max(7, 11 * p.scale) then
            note = source == "unavailable" and "BookOrbit" or data.stat_info.as_of
        end
        if note or not p.cover_front then
            text(note or _(tile[3]), r.x + p.pad, r.y + r.h - p.pad - px(15), r.w - p.pad * 2, 11, false, muted)
        end
        local edit_stats = settings("reading_stats")
        local open = opens_log and function() return openLog("log", "streak") end or edit_stats
        local hold = not data.config and opens_log and require("infra/sui_store"):readSetting("simpleui_hs_settings_on_hold") ~= false
            and edit_stats or nil
        action(r, cardTap(key, open), hold)
        end
    end

    r = p.ongoing
    if r then
    box(r, nil, nil, "ongoing")
    local ongoing_tap = cardTap("ongoing")
    if ongoing_tap then action(r, ongoing_tap) end
    title(heading("ongoing", _("Also reading")), r)
    if #data.ongoing == 0 then
        text(_("No other books in progress."), r.x + p.pad, r.y + px(46),
            r.w - p.pad * 2, 14, false, muted, 3)
    else
        local rh = math.floor((r.h - 2 * p.pad - px(25)) / 3)
        for i, book in ipairs(data.ongoing) do
            local y = r.y + p.pad + px(26) + (i - 1) * rh
            local ch, cw = rh - px(5), math.floor((rh - px(5)) * 2 / 3)
            cover(book.file, rect(r.x + p.pad, y, cw, ch))
            local tx = r.x + p.pad + cw + px(10)
            local tw = r.x + r.w - p.pad - tx
            text(book.data.title, tx, y, tw, 13, true)
            local pct = string.format("%d%%", math.floor(Model.fraction(book.data.percent) * 100 + 0.5))
            bar(tx, y + rh - px(15), tw - px(37), book.data.percent, false, "ongoing")
            text(pct, tx + tw - px(32), y + rh - px(21), px(32), 10, false, muted)
            bookAction(rect(tx, y, tw, rh), book.file)
        end
    end
    end

    r = p.goal
    if r then
    box(r, nil, nil, "goal")
    local goal = data.goal
    title(heading("goal", goal and goal.title and goal.title ~= "" and goal.title
        or _("Reading goal") .. " " .. date.year), r)
    if goal then
        local unit = ({ book = "books", books = "books", page = "pages", pages = "pages",
            hour = "hours", minute = "minutes" })[goal.metric] or "completed"
        local value, target = tonumber(goal.value) or 0, tonumber(goal.target) or 0
        local x, w = r.x + p.pad, r.w - p.pad * 2
        local caption = target <= 0 and _("Set a reading goal") or (value >= target and _("Goal reached") or Model.goalPaceCaption(goal) or goal.source)
        local progress = target > 0 and value / target or 0
        local count = string.format("%s / %s", value, target > 0 and tostring(target) or "-")
        if p.cover_front then
            local y = r.y + p.pad + math.max(17, px(27))
            local amount = text(count, x, y, w, 25, true)
            local offset = amount and amount:getSize().w + px(7) or 0
            if not p.cover_row and w - offset > px(24) then
                text(_(unit), x + offset, y + px(9), w - offset, 12, false, muted)
            end
            local by = math.max(y + math.max(16, px(32)), r.y + r.h - p.pad - px(25))
            if by + math.max(17, px(25)) <= r.y + r.h then
                bar(x, by, w, progress, false, "goal")
                text(caption, x, by + px(7), w, 13, false)
            end
        else
            text(count, x, r.y + px(43), w, 28, true)
            text(_(unit), x, r.y + px(80), w, 13, false, muted)
            bar(x, r.y + r.h - p.pad - px(30), w, progress, false, "goal")
            text(caption, x, r.y + r.h - p.pad - px(19), w, 13, false)
        end
    else
        text(_("No cached goal yet. Tap to configure."), r.x + p.pad,
            r.y + (p.cover_front and p.pad + math.max(17, px(27)) or px(46)),
            r.w - p.pad * 2, 14, false, muted, 3)
    end
    local configure = settings(goal and goal.module or "hardcover")
    local has_target = goal and (tonumber(goal.target) or 0) > 0
    action(r, cardTap("goal", has_target and function() openLog("goal", "goal") end or configure),
        not data.config and has_target and require("infra/sui_store"):readSetting("simpleui_hs_settings_on_hold") ~= false and configure or nil)
    end

    local owner = ctx._screen_widget or widget
    owner._orbitui_dashboard_pages = owner._orbitui_dashboard_pages or {}
    owner._orbitui_dashboard_sources = owner._orbitui_dashboard_sources or {}
    local function shelf(key, label, files, failed, module, extra)
        local area = extra and p.cards[key] or p[key]
        if not area then return end
        local source = extra and extra.source or data.config and data.config.sources[key]
        if source then
            local identity = extra and table.concat({ source.account, source.section, source.id, extra.view }, ":") or Model.sourceKey(source)
            if owner._orbitui_dashboard_sources[key] ~= identity then
                owner._orbitui_dashboard_pages[key] = 1
                owner._orbitui_dashboard_sources[key] = identity
            end
        end
        local stacked = p.cover_row and not extra
        box(area, stacked and paper or nil, nil, key)
        local custom_tap = cardTap(key)
        if custom_tap and not extra then action(area, custom_tap) end
        local compact = extra and area.h < px(160)
        local cover_top = px(compact and 22 or extra and 65 or 34)
        local cols, rows = 3, 1
        if extra then
            local unit = Screen:scaleBySize(100) / 100
            local body_h = area.h - 2 * p.pad - cover_top
            local layout = Model.cardLayout(area.w - p.pad * 2, body_h, unit)
            if extra.view == "carousel" then
                cols = 1
            else
                cols = layout.columns
                if #files > cols * layout.rows then
                    layout = Model.cardLayout(area.w - p.pad * 2, body_h - px(compact and 27 or 48), unit)
                end
                rows = math.min(layout.rows, math.max(1, math.ceil(#files / cols)))
            end
        end
        local count = rows * cols
        local pages = math.max(1, math.ceil(#files / count))
        local page = math.min(pages, math.max(1, owner._orbitui_dashboard_pages[key] or 1))
        owner._orbitui_dashboard_pages[key] = page
        local nav_h = pages > 1 and px(compact and 27 or 48) or 0
        local bottom_pad = pages > 1 and px(4) or p.pad
        local nav_y = area.y + area.h - bottom_pad - nav_h
        local function turn(delta)
            local next_page = math.max(1, math.min(pages, page + delta))
            if next_page == page then return end
            owner._orbitui_dashboard_pages[key] = next_page
            if extra then extra.redraw() else widget:replaceContent(ctx, data) end
            require("ui/uimanager"):setDirty(ctx._screen_widget or widget, "ui", widget.dimen)
        end
        local swipe_area = rect(area.x, area.y, area.w, area.h)
        swipe_area.turn, swipe_area.row_card = turn, card_scope
        widget._swipe_areas[#widget._swipe_areas + 1] = swipe_area
        if stacked then
            local x, w = area.x + p.pad, area.w - 2 * p.pad
            local label_h = math.max(px(40), textBlockHeight(textFace(15, true), 1))
            local footer_pad = math.max(px(4), p.pad - px(6))
            local footer_y = area.y + area.h - footer_pad - label_h
            local control_w = pages > 1 and px(39) or 0
            text(heading(key, label), x, footer_y + px(7), w - 2 * control_w, 15, true)
            for i, control in ipairs({ { "‹", -1, page > 1 }, { "›", 1, page < pages } }) do
                if control[3] then
                    local control_x = x + w - (3 - i) * control_w
                    local arrow = text(control[1], control_x, footer_y, control_w, 24, true)
                    arrow.overlap_offset[1] = control_x + math.floor((control_w - arrow:getSize().w) / 2)
                    action(rect(control_x, footer_y, control_w, label_h), function() turn(control[2]) end)
                end
            end
            if #files == 0 then
                text(failed and _("Could not load books.") or _("No books to show yet."),
                    x, area.y + p.pad + px(8), w, 14, false, muted, 2)
                if not custom_tap then action(area, settings(data.config and Model.id or module)) end
                return
            end
            local base = footer_y - px(3)
            local cw = math.floor(math.min(w * .385, (base - area.y - p.pad) * 2 / 3))
            if cw < px(6) then return end
            local offset = math.floor(cw * .78)
            -- Paint back to front so the cover and tap order match where they overlap.
            for i = count, 1, -1 do
                local fp = files[(page - 1) * count + i]
                if fp then
                    local ww = math.max(1, math.floor(cw * (1 - (i - 1) * .08)))
                    local hh = math.floor(ww * 3 / 2)
                    cover(fp, rect(x + (i - 1) * offset, base - hh, ww, hh))
                end
            end
            return
        end
        text(heading(key, label), area.x + p.pad, area.y + p.pad, area.w - 2 * p.pad, 13, true)
        if extra then
            local tap = cardTap(key, function() require("adapters/orbitui_bookorbit_files").open(extra.source) end)
            action(area, tap)
            if not compact then
                text("[BookOrbit] " .. extra.caption, area.x + p.pad, area.y + p.pad + px(22), area.w - 2 * p.pad, 10, false, muted)
            end
        end
        if pages > 1 then
            local inner_w = area.w - 2 * p.pad
            local button_w = math.min(px(52), math.floor(inner_w / 3))
            local indicator_w = math.min(px(76), inner_w - 2 * button_w)
            local nav_x = area.x + math.floor((area.w - 2 * button_w - indicator_w) / 2)
            local function centered(value, x, width, size, color)
                local label_widget = text(value, x, nav_y, width, size, false, color)
                local label_size = label_widget:getSize()
                label_widget.overlap_offset = {
                    x + math.floor((width - label_size.w) / 2),
                    nav_y + math.floor((nav_h - label_size.h) / 2),
                }
            end
            centered("<", nav_x, button_w, compact and 19 or 28, page > 1 and ink or BB.COLOR_LIGHT_GRAY)
            centered(string.format("%d/%d", page, pages), nav_x + button_w, indicator_w, 16, ink)
            centered(">", nav_x + button_w + indicator_w, button_w, compact and 19 or 28,
                page < pages and ink or BB.COLOR_LIGHT_GRAY)
            action(rect(nav_x, nav_y, button_w, nav_h), function() turn(-1) end)
            action(rect(nav_x + button_w + indicator_w, nav_y, button_w, nav_h), function() turn(1) end)
        end
        if #files == 0 then
            text(extra and (extra.error and require("adapters/orbitui_bookorbit_rows").message(extra.error)
                    or _("No linked books from this source on this device."))
                    or (failed and _("Could not load books.") or _("No books to show yet.")),
                area.x + p.pad, area.y + px(compact and 32 or extra and 75 or 50), area.w - p.pad * 2, 14, false, muted, compact and 2 or 3)
            if not extra and not custom_tap then action(area, settings(data.config and Model.id or module)) end
            return
        end
        local slot_w = math.max(1, math.floor((area.w - 2 * p.pad - (cols - 1) * p.gap) / cols))
        local max_h = math.max(3, math.floor((nav_y - area.y - p.pad - cover_top - (rows - 1) * p.gap) / rows))
        local cw = math.floor(math.min(slot_w, max_h * 2 / 3))
        local ch = math.floor(cw * 3 / 2)
        for i = 1, count do
            local fp = files[(page - 1) * count + i]
            if fp and (not extra or require("adapters/orbitui_bookorbit_rows").fileExists(fp)) then
                local width = p.cover_front and not extra and math.max(1, math.floor(cw * (1 - (i - 1) * .06))) or cw
                local height = math.floor(width * 3 / 2)
                local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
                cover(fp, rect(area.x + p.pad + col * (slot_w + p.gap) + math.floor((slot_w - width) / 2),
                    area.y + cover_top + p.pad + row * (max_h + p.gap) + math.floor((max_h - ch) / 2) + ch - height, width, height))
            end
        end
    end
    shelf("want", data.source_labels and data.source_labels.want or _("BookOrbit Want to Read"), data.want, data.want_error, "bookorbit_want")
    shelf("new", data.source_labels and data.source_labels.new or _("Recently added"), data.new, data.new_error, "new_books")
    local Sources = require("adapters/orbitui_dashboard_sources")
    local generation = widget._module_generation
    local ticks = {}
    if next(remote_stats) and not data.preview then
        local function current() return widget:modulesVisible(generation) end
        local function redraw()
            if not current() then return end
            require("adapters/orbitui_dashboard").updateStats(widget, ctx, true)
            require("ui/uimanager"):setDirty(ctx._screen_widget or widget, "ui", widget.dimen)
        end
        local function refreshStats()
            require("adapters/orbitui_bookorbit_stats").refresh(remote_stats, data.stat_info, current, redraw)
        end
        ticks[#ticks + 1] = refreshStats
        require("ui/uimanager"):nextTick(refreshStats)
    end
    for _i, entry in ipairs(data.config and data.config.modules or {}) do
        local area = p.cards[entry.id]
        if area then
            local selected = entry
            if entry.kind == "bookorbit" and entry.source then
                local Rows = require("adapters/orbitui_bookorbit_rows")
                local index, group, redraw
                local function draw()
                    for _, list in ipairs({ widget._actions, widget._cover_slots, widget._swipe_areas }) do
                        for i = #list, 1, -1 do if list[i].row_card == selected.id then table.remove(list, i) end end
                    end
                    local previous = target
                    group = Overlap:new{ dimen = Geom:new{ w = p.w, h = p.h }, allow_mirroring = false }
                    group.overlap_offset = { 0, 0 }
                    target, card_scope = group, selected.id
                    local snapshot = Rows.snapshot(selected.source)
                    shelf(selected.id, (selected.label or selected.source and selected.source.title or _("Source")) .. " [BookOrbit]",
                        snapshot.files, nil, nil, { source = selected.source, view = selected.view,
                            caption = Rows.caption(snapshot), error = snapshot.error, redraw = function() redraw() end })
                    target, card_scope = previous, nil
                    return group
                end
                redraw = function()
                    if not widget:modulesVisible(generation) then return end
                    local old = group
                    root[index] = draw()
                    old:free()
                    local d = widget.dimen
                    require("ui/uimanager"):setDirty(ctx._screen_widget or widget, "ui",
                        Geom:new{ x = (d.x or 0) + area.x, y = (d.y or 0) + area.y, w = area.w, h = area.h })
                end
                root[#root + 1] = draw(); index = #root
                -- Schedule after building. No network or ID-map construction
                -- in paint; retired/hidden cards cannot commit or redraw Home.
                local function refreshRow()
                    if not widget:modulesVisible(generation) then return end
                    Rows.refresh(selected.source, { source_required = true,
                        current = function() return widget:modulesVisible(generation) end,
                        on_done = function(result)
                            if result.error ~= "stale" then redraw() end
                        end })
                end
                ticks[#ticks + 1] = refreshRow
                require("ui/uimanager"):nextTick(refreshRow)
            else
            local card_background = box(area, nil, nil, entry.id).background
            local show_heading = Sources.moduleHeadingVisible(entry)
            local label = entry.label or entry.ref
            local heading_widget = show_heading and title(label, area)
            local suffix = ""
            local inset, top = p.pad, show_heading and math.max(px(32), p.pad * 2) or p.pad
            local w, h = math.max(1, area.w - inset * 2), math.max(1, area.h - top - inset)
            local args, pending, building, index, clip, def, regions, refreshModule
            local cover_slot = {}
            widget._module_cover_slots[#widget._module_cover_slots + 1] = cover_slot
            local revision = 0
            local function makeClip()
                revision = revision + 1
                local born = revision
                args = {}
                for k, v in pairs(ctx) do args[k] = v end
                args.orbitui_card_background = card_background
                if selected.kind == "simpleui" and ctx.hold_fn then
                    args.hold_fn = function(fp, module)
                        local enabled = require("infra/sui_store"):readSetting("simpleui_hs_settings_on_hold") ~= false
                        return bookHold(fp, module, enabled and selected.id or nil)
                    end
                end
                args.refresh_fn = function() if born == revision then refreshModule() end end
                building = true
                local child, child_args
                child, def, regions, child_args = Sources.buildModule(selected, w, h, args)
                local next_suffix = child_args and child_args.orbitui_heading_suffix or ""
                if heading_widget and suffix ~= next_suffix then
                    suffix = next_suffix
                    UI.updateColoredText(heading_widget, label .. suffix)
                end
                building = false
                local fallback = UI.makeTextBox{ text = selected.kind == "action" and def and _("Tap to open")
                        or (def and def.is_book_mod and _("No books to show yet."))
                        or _("Module unavailable. Long-press to configure."),
                    face = Style.getStyledFace(nil, 14 / (Screen:scaleBySize(1000) / 1000), "regular"),
                    width = w, max_lines = 3, height_adjust = true, bgcolor = card_background }
                local guarded = Sources.moduleContainer(child, fallback, w, h, card_background, true)
                guarded.pass_holds = selected.kind == "simpleui" and def and def.is_book_mod
                cover_slot.child, cover_slot.clip, cover_slot.def, cover_slot.args = child, guarded, def, child_args
                cover_slot.done = nil
                return guarded
            end
            refreshModule = function()
                if building or pending or not widget:modulesVisible(generation) then return end
                pending = true
                require("ui/uimanager"):nextTick(function()
                    pending = false
                    if not widget:modulesVisible(generation) then return end
                    local previous, old_suffix = clip, suffix
                    clip = makeClip()
                    clip.overlap_offset = { area.x + inset, area.y + top }
                    root[index] = clip
                    previous:free()
                    local d = widget.dimen
                    local include_heading = old_suffix ~= suffix
                    require("ui/uimanager"):setDirty(ctx._screen_widget or widget, "ui",
                        Geom:new{ x = (d.x or 0) + area.x + inset,
                            y = (d.y or 0) + area.y + (include_heading and inset or top),
                            w = w, h = include_heading and area.h - 2 * inset or h })
                end)
            end
            clip = makeClip()
            if clip[1] ~= clip.fallback and def and (def.on_minute or def.wants_minute_tick
                    or selected.kind == "simpleui" and def.scheduleRefresh) then
                ticks[#ticks + 1] = function() Sources.tickModule(selected, def, refreshModule) end
            end
            add(clip, area.x + inset, area.y + top)
            index = #root
            action(area, cardTap(selected.id, function(x, y)
                if not def or clip.failed then widget:editModules(selected.id)
                else
                    Sources.tapModule(selected, def, cover_slot.args or args, regions,
                        clip:childPoint(x - inset, y - top))
                end
            end))
            end
        end
    end
    if #ticks > 0 then
        widget._module_tick = function()
            if widget._disposed or generation ~= widget._module_generation then return end
            local owner = ctx._screen_widget
            if widget._modules_suspended or owner and owner._suspended or require("device").screen_saver_mode then return end
            if widget:modulesVisible(generation) then
                for _, tick in ipairs(ticks) do
                    if not widget:modulesVisible(generation) then break end
                    tick()
                end
            end
            if not widget._disposed and not widget._modules_suspended and generation == widget._module_generation then
                require("ui/uimanager"):scheduleIn(secondsToNextMinute(), widget._module_tick)
            end
        end
        require("ui/uimanager"):scheduleIn(secondsToNextMinute(), widget._module_tick)
    end
    if p.cards and not next(p.cards) then
        text(_(data.config.unsupported and "This dashboard needs a newer OrbitUI version."
            or "No cards selected. Tap to configure."), p.pad, p.header_h + p.gap,
            p.w - 2 * p.pad, 16, false, muted, 3)
        action(rect(0, p.header_h, p.w, p.h - p.header_h), settings(Model.id))
    end
    if data.preview then
        local preview = data.preview
        local slot = p.cards[preview.id] or preview.id == "hero" and p.cards.ladder
        local h = math.min(p.h, math.max(px(36), Screen:scaleBySize(32)))
        local w = math.min(p.w, math.max(slot and slot.w or 0, px(180)))
        local x = math.min(slot and slot.x or 0, p.w - w)
        local y = slot and slot.y + slot.h or p.header_h
        if y + h > p.h then y = math.max(0, (slot and slot.y or p.h) - h) end
        -- Draw outside the candidate slot so even the smallest card keeps
        -- its real dimensions. A preview tap must never launch its book.
        widget._actions, widget._swipe_areas = {}, {}
        for i, label in ipairs({ _("Undo"), _("Keep") }) do
            local keep = i == 2
            local left = x + math.floor((i - 1) * w / 2)
            local b = rect(left, y, x + math.floor(i * w / 2) - left, h)
            box(b, keep and ink or paper)
            text(label, b.x, y + math.max(1, math.floor((h - px(22)) / 2)), b.w, 16, true,
                keep and paper or ink, 1, false, "center")
            action(b, function() preview.finish(keep) end)
        end
        widget._preview_actions = { widget._actions[1], widget._actions[2] }
    end
    return root
end

function M.build(w, h, ctx, data)
    local widget = Dashboard:new{ dimen = Geom:new{ w = w, h = h } }
    widget.ges_events = {
        DashboardTap = { GestureRange:new{ ges = "tap", range = function() return widget.dimen end } },
        DashboardHold = { GestureRange:new{ ges = "hold", range = function() return widget.dimen end } },
        DashboardHoldRelease = { GestureRange:new{ ges = "hold_release", range = function() return widget.dimen end } },
    }
    widget:replaceContent(ctx, data)
    return widget
end

return M
