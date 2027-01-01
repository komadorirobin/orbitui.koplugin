-- Real SimpleUI SettingsWindow, MenuTable, ListRow, input and navigation.
-- Only KOReader display/font/filesystem/network boundaries are substituted;
-- builder warnings and callbacks swallowed by native pcall must fail tests.
local root = os.getenv("ORBITUI_TEST_ROOT") or "."
package.path = root .. "/?.lua;./?.lua;" .. package.path
local H = require("tests/helpers")
local language, saved, warnings, notices, windows = "en", {}, {}, {}, {}
G_reader_settings = { readSetting = function(_, k) return k == "language" and language or saved[k] end }
local tr = require("core/orbitui_i18n")
local W = H.widget()
package.loaded["infra/sui_overlap_group"] = W
function W:getSize() return self.dimen or { w = self.width or 10, h = self.height or 20 } end
local VG, HG = W:extend{}, W:extend{}
function VG:getSize()
    local w, h = 0, 0
    for _, child in ipairs(self) do local d = child:getSize(); w = math.max(w, d.w); h = h + d.h end
    return { w = w, h = h }
end
function HG:getSize()
    local w, h = 0, 0
    for _, child in ipairs(self) do local d = child:getSize(); w = w + d.w; h = math.max(h, d.h) end
    return { w = w, h = h }
end
local Text = W:extend{}
function Text:init() assert(type(self.text) == "string", "native text must be a string") end
local Screen = { getWidth = function() return 1264 end, getHeight = function() return 1680 end,
    scaleBySize = function(_, n) return n end }
package.loaded.device = { screen = Screen, hasKeys = function() return false end, hasDPad = function() return false end,
    isTouchDevice = function() return true end }
for _, path in ipairs{
    "container/bottomcontainer", "container/centercontainer", "container/framecontainer",
    "container/inputcontainer", "container/leftcontainer", "container/rightcontainer",
    "linewidget", "overlapgroup", "verticalspan", "horizontalspan", "buttondialog", "eventlistener", "sortwidget",
} do package.loaded["ui/widget/" .. path] = W end
package.loaded["ui/widget/verticalgroup"], package.loaded["ui/widget/horizontalgroup"] = VG, HG
package.loaded["ui/widget/textwidget"], package.loaded["ui/widget/textboxwidget"] = Text, Text
package.loaded["ui/geometry"], package.loaded["ui/gesturerange"] = W, W
package.loaded["ui/bidi"] = {}
package.loaded["ui/font"] = { getFace = function(_, _, size) return { size = size } end }
package.loaded["ui/size"] = { padding = { large = 10 }, line = { thin = 1 } }
package.loaded["ffi/blitbuffer"], package.loaded["ffi/util"] = {}, { template = function(s) return s end }
package.loaded.logger = { dbg = function() end, warn = function(...)
    warnings[#warnings + 1] = table.concat({...}, " ")
end }
local sheet, confirmation
local function showConfirmation(_, widget) confirmation = widget end
package.loaded["ui/uimanager"] = { nextTick = function() end, setDirty = function() end,
    show = showConfirmation,
    close = function(_, widget)
        widget.closed = true
        if widget.config and widget.config.sheet.on_closed then widget.config.sheet.on_closed() end
    end }
package.loaded["ui/widget/confirmbox"] = W
package.loaded["lib/bookshelf_library_modal"] = { showSheet = function(config)
    sheet = { config = { sheet = config }, refresh = function() end }
    return sheet
end }
package.loaded["infra/sui_backdrop"] = { RoundedFrame = W }
package.loaded["infra/sui_i18n"] = { translate = tr }
package.loaded["infra/sui_datenames"] = {}
package.loaded["features/sui_style"] = { BORDER_SZ = 1, FACE_REGULAR = "regular", FACE_ICONS = "icons",
    FS_BODY = 20, FS_DETAIL = 16, FS_CAPTION = 16, FS_TITLE = 24,
    COLOR = { text_primary = "black", text_dim = "gray", gray_strong = "gray" },
    accent = function(c) return c end, icon = function(s) return s end,
    selectionIcon = function(_, selected) return selected and "checked" or "unchecked" end }
package.loaded["infra/sui_core"] = {
    getPortraitDims = function() return 1264, 1680 end, getLandscapeFactor = function() return 1 end,
    makeAccentText = function(o) return Text:new(o) end,
    makeColoredText = function(o) return Text:new(o) end,
    runWithTapFeedback = function(_, fn) return fn() end,
}
package.loaded["infra/sui_config"] = { isNavpagerEnabled = function() return false end }
package.loaded["infra/sui_layout"] = { load = function() return { pages = {} } end }
package.loaded["features/dialogs/sui_bento_sheet"], package.loaded["infra/sui_bento"] = {}, {}
package.loaded["modules/moduleregistry"] = { list = function() return {} end }
package.loaded["lib/bookshelf_start_menu_modules"] = { keys = function() return {} end }
package.loaded["features/sui_quickactions"] = { allIds=function() return {} end, getCustomQAList=function() return {} end }
package.loaded["infra/sui_store"] = {
    readSetting = function(_, k) return saved[k] end,
    saveSetting = function(_, k, v) saved[k] = v end,
}
package.loaded["core/orbitui_context"] = { notify = function(t) notices[#notices + 1] = t end }

H.simpleuiFocus(root, W)
local SUI = H.componentModule(root, "engines/sui_window")
package.loaded["engines/sui_window"] = SUI
-- Retain native new/_repaint/navigation/menu/rows/input, but intercept the
-- display attachment and final frame composition (not native text shaping).
function SUI:show() self._wrapper = require("engines/sui_focus").Scope:new{}; windows[#windows + 1] = self; self:_repaint(); return self end
function SUI:_maxPageHeight() return self._modal_h - 100 end
function SUI:_rebuildFrame(_, rows) self.rows = rows end
package.loaded["screens/settings/sui_settings_refresh"] = H.componentModule(root, "screens/settings/sui_settings_refresh")
package.loaded["screens/sui_settings_window"] = H.componentModule(root, "screens/sui_settings_window")
local Settings = require("adapters/orbitui_dashboard_settings")
local Dashboard = require("adapters/orbitui_dashboard")
local Store = require("adapters/orbitui_module_store")
local StoreModel = require("core/orbitui_module_store")
local catalog, finish, requests, selected, verifications, row_error, row_files = {}, nil, 0, nil, 0, nil, {}
local source = { account = string.rep("a", 64), section = "collections", id = 7, title = "日常 · Slice of life" }
package.loaded["adapters/orbitui_bookorbit_rows"] = {
    catalog = function() return catalog, nil, #catalog > 0 and 1794132000 or nil end,
    refresh = function(_, opts) requests = requests + 1; finish = opts.on_done end,
    snapshot = function() return { files = row_files, error = row_error } end, caption = function() return "Cached" end,
}
Store.store = function() return { catalog = function() return StoreModel.bundled() end,
    status = function() verifications = verifications + 1; return "missing" end } end
local function reset(lang)
    language, saved, warnings, notices, windows = lang or "en", {}, {}, {}, {}
    catalog, finish, requests, selected, verifications, row_error, row_files = {}, nil, 0, nil, 0, nil, {}
    sheet, confirmation = nil, nil
    package.loaded["ui/uimanager"].show = showConfirmation
end
local function text(widget)
    if widget.text then return widget.text end
    for _, child in ipairs(widget) do local t = text(child); if t then return t end end
end
local function row(win, title)
    local function contains(widget)
        if widget.text == title then return true end
        for _, child in ipairs(widget) do if contains(child) then return true end end
        return false
    end
    for _, widget in ipairs(win.rows) do if contains(widget) then return widget end end
    error("Missing visible row: " .. title .. "; " .. table.concat(warnings, " / "))
end
local function tap(win, title)
    local r = row(win, title)
    assert(r[1].onTap, "Expected a tappable native row: " .. title)
    r[1]:onTap()
end
local function healthy(win, count)
    H.eq(#warnings, 0, table.concat(warnings, " / "))
    H.eq(#win.rows, count)
end
local function openSources()
    return package.loaded["screens/sui_settings_window"]:show(nil, {{ id = "nested_menu", params = {
        title = tr("BookOrbit shelves and smartscopes"), items_func = function(ctx)
            return {{ text = tr("BookOrbit shelves and smartscopes"), sub_item_table_func = function()
                return Settings.bookOrbitSources(ctx.repaint, function(s) selected = s end)
            end }}
        end,
    } }})
end
for _, lang in ipairs{ "en", "sv" } do
    H.test(lang .. ": replace a built-in card, cancel, restore and reject delayed confirmations", function()
        reset(lang)
        catalog = { source }
        local pfx, refreshed = "simpleui_hs_", 0
        local ctx = { refresh_fn = function(full) assert(full); refreshed = refreshed + 1 end }
        local parent
        local function open(id)
            parent = Settings.show(pfx, ctx, id)
            if parent.config then
                local original, replacement
                for _, item in ipairs(parent.config.sheet.rows) do
                    if item.title == tr("When tapped") then original = item end
                    if item.title == tr("Replace module…") then replacement = item end
                end
                assert(original and original.action)
                assert(replacement).action()
            else
                row(parent, tr("Arrange cards"))
                tap(parent, tr("Replace module…"))
            end
            return windows[#windows]
        end
        local win = open("week")
        tap(win, tr("BookOrbit shelves and smartscopes"))
        local choose = row(win, tr("Shelf") .. ": " .. source.title)[1].onTap
        win:close(); assert(not parent._closed); choose()
        H.eq(#Dashboard.readConfig(pfx).modules, 0); H.eq(refreshed, 0)
        win = open("week"); tap(win, tr("BookOrbit shelves and smartscopes"))
        tap(win, tr("Shelf") .. ": " .. source.title)
        assert(win._closed and parent._closed); H.eq(refreshed, 1)
        local id = Dashboard.readConfig(pfx).modules[1].id
        H.eq(Dashboard.readConfig(pfx).modules[1].slot, "week")

        local registry = package.loaded["lib/bookshelf_start_menu_modules"]
        local keys, get = registry.keys, registry.get
        registry.keys = function() return { "online" } end
        registry.get = function() return { title = "Online", render = function() end, network = { "example.invalid" } } end
        win = open(id); tap(win, tr("Shelf modules (Bookshelf)")); tap(win, "Online")
        H.eq(confirmation.text, tr("This module uses the network. Use it here?") .. "\nexample.invalid")
        local accept = confirmation.ok_callback
        win:close(); accept(); H.eq(Dashboard.readConfig(pfx).modules[1].id, id)
        win = open(id); tap(win, tr("Shelf modules (Bookshelf)")); tap(win, "Online")
        confirmation.ok_callback()
        assert(win._closed and parent.closed); H.eq(refreshed, 2)
        local placed = Dashboard.readConfig(pfx).modules[1]; H.eq(placed.slot, "week")
        win = open(placed.id); tap(win, string.format(tr("Restore %s"), tr("This week")))
        assert(win._closed); H.eq(refreshed, 3)
        H.eq(#Dashboard.readConfig(pfx).modules, 0); H.eq(#warnings, 0)
        registry.keys, registry.get = keys, get
    end)
    H.test(lang .. ": achievements are a direct choice, and moving them requires confirmation", function()
        reset(lang)
        local pfx, refreshed = "simpleui_hs_", 0
        local ctx = { refresh_fn = function() refreshed = refreshed + 1 end }
        local function pick(target)
            local parent = Settings.show(pfx, ctx, target)
            tap(parent, tr("Replace module…"))
            local picker = windows[#windows]
            tap(picker, tr("BookOrbit achievements"))
            return picker
        end
        local picker = pick("week")
        local entry = Dashboard.readConfig(pfx).modules[1]
        H.eq(entry.id, "module:simpleui:orbitui_bookorbit_achievements")
        H.eq(entry.slot, "week"); H.eq(requests, 0); assert(picker._closed)
        Dashboard.editConfig(pfx, function(c) c.tap_actions[entry.id] = false end, function() end)
        picker = pick("want"); H.eq(confirmation.ok_text, tr("Move here"))
        H.eq(Dashboard.readConfig(pfx).modules[1].slot, "week")
        picker:close(); confirmation.ok_callback()
        H.eq(refreshed, 1); H.eq(Dashboard.readConfig(pfx).modules[1].slot, "week")
        picker = pick("want"); confirmation.ok_callback()
        local config = Dashboard.readConfig(pfx)
        H.eq(#config.modules, 1); H.eq(config.modules[1].slot, "want")
        H.eq(config.tap_actions[entry.id], false); H.eq(refreshed, 2)
        assert(picker._closed)
    end)
    H.test(lang .. ": native add shows feedback and a checked source; retained repeated taps never duplicate it", function()
        reset(lang);catalog = { source }
        local pfx, refreshed = "simpleui_hs_", 0
        local panel = Settings.show(pfx, { refresh_fn=function() refreshed=refreshed+1 end }, "add")
        local spec = panel.config.sheet
        H.eq(spec.rows[1].group, tr("Modules on this device")); H.eq(spec.rows[4].group, tr("Book sources"))
        H.eq(spec.action.label, tr("Get more modules…"))
        spec.rows[4].action()
        local win = windows[#windows]
        local chosen=row(win,tr("Shelf") .. ": " .. source.title)[1].onTap
        chosen();H.eq(#Dashboard.readConfig(pfx).modules,1)
        H.eq(notices[1],string.format(tr("Card added: %s"),source.title))
        local sources=Settings.pickerItems(function() end,pfx)[4].sub_item_table_func()
        H.eq(sources[4].checked_func(),true)
        chosen();tap(win,tr("Shelf") .. ": " .. source.title)
        H.eq(#Dashboard.readConfig(pfx).modules,1)
        H.eq(notices[#notices],tr("This source already has a card. Manage it in Cards and content."))
        H.eq(requests,0);H.eq(refreshed,0);healthy(win,4)
        H.eq(#win._nav_stack,1);assert(win._on_back)
        win:_goBack();assert(win._closed);H.eq(refreshed,0)
        spec.on_back();H.eq(refreshed,1)
    end)
    H.test(lang .. ": source identity is account/type/id scoped, ignores renames and preserves independent placements", function()
        reset(lang);catalog={source}
        local pfx="simpleui_hs_"
        assert(Settings.add({kind="bookorbit",source=source},function() end,pfx))
        assert(Settings.add({kind="bookorbit",source=source,label="Existing duplicate"},function() end,pfx))
        local function choose(s,prefix)
            catalog={s};local rows=Settings.pickerItems(function() end,prefix)[4].sub_item_table_func()
            rows[4].callback();return rows[4].checked_func()
        end
        local renamed={account=source.account,section=source.section,id=source.id,title="Renamed"}
        H.eq(choose(renamed,pfx),true);H.eq(#Dashboard.readConfig(pfx).modules,2)
        local scope={account=source.account,section="smart-scopes",id=source.id,title=source.title}
        choose(scope,pfx);H.eq(#Dashboard.readConfig(pfx).modules,3)
        local account={account=string.rep("b",64),section=source.section,id=source.id,title=source.title}
        choose(account,pfx);H.eq(#Dashboard.readConfig(pfx).modules,4)
        choose(source,"other_");H.eq(#Dashboard.readConfig("other_").modules,1)
        H.eq(#Dashboard.readConfig(pfx).modules,4);H.eq(requests,0)
    end)
    H.test(lang .. ": remove asks once, returns to cards and old callbacks cannot delete again", function()
        reset(lang);local pfx="simpleui_hs_"
        assert(Settings.add({kind="bookorbit",source=source},function() end,pfx))
        local id=Dashboard.readConfig(pfx).modules[1].id
        local title=source.title .. " [BookOrbit]"
        local win=Settings.show(pfx,{},nil)
        -- Native rendering probes child menus to infer radio labels: that must not remove anything.
        H.eq(#Dashboard.readConfig(pfx).modules,1);row(win,title)
        tap(win,title);H.eq(#Dashboard.readConfig(pfx).modules,1)
        local depth=#win._nav_stack
        H.eq(sheet.config.sheet.action.label,tr("Remove card…"))
        sheet.config.sheet.action.on_tap();H.eq(#Dashboard.readConfig(pfx).modules,1)
        H.eq(confirmation.ok_text,tr("Remove card"))
        local remove=confirmation.ok_callback
        remove();H.eq(#Dashboard.readConfig(pfx).modules,0)
        assert(sheet.closed);H.eq(#win._nav_stack,depth);H.eq(notices[1],tr("Card removed."));H.eq(#warnings,0)
        H.eq(pcall(row,win,title),false)
        local config=saved[pfx .. "orbitui_dashboard_config"]
        remove();H.eq(saved[pfx .. "orbitui_dashboard_config"],config);H.eq(#notices,1)
        local rows=Settings.moduleItems(id,function() error("removed card must not edit") end,pfx)
        H.eq(#rows,1);H.eq(rows[1].text,tr("Card removed."));H.eq(rows[1].callback,nil)
        assert(Settings.add({kind="bookorbit",source=source},function() end,pfx))
        remove();H.eq(#Dashboard.readConfig(pfx).modules,1);H.eq(#notices,1)
    end)
    H.test(lang .. ": removing one existing duplicate preserves its peer, other prefixes and non-card data", function()
        reset(lang);local pfx="simpleui_hs_"
        for i=1,2 do assert(Settings.add({kind="bookorbit",source=source},function() end,pfx)) end
        assert(Settings.add({kind="bookorbit",source=source},function() end,"other_"))
        saved.foreign_sync={keep=true}
        local c=Dashboard.readConfig(pfx);local removed,kept=c.modules[1].id,c.modules[2].id
        local other=saved.other_orbitui_dashboard_config
        local editor=Settings.show(pfx,{},removed)
        editor.config.sheet.action.on_tap()
        local remove=confirmation.ok_callback;remove()
        c=Dashboard.readConfig(pfx);H.eq(#c.modules,1);H.eq(c.modules[1].id,kept)
        H.eq(require("core/orbitui_dashboard").module(c,removed),nil)
        H.eq(saved.other_orbitui_dashboard_config,other);H.eq(saved.foreign_sync.keep,true)
        H.eq(#warnings,0,table.concat(warnings," / "));assert(editor.closed)
        assert(Settings.add({kind="bookorbit",source=source},function() end,pfx))
        H.eq(Dashboard.readConfig(pfx).modules[2].id,removed)
        remove();H.eq(#Dashboard.readConfig(pfx).modules,2)
    end)
    H.test(lang .. ": failed saves never report success or leave the remove screen; actual source errors alone show unavailable", function()
        reset(lang);local pfx="simpleui_hs_";catalog={source}
        Dashboard.readConfig(pfx)
        local st=package.loaded["infra/sui_store"];local save=st.saveSetting
        local rows=Settings.pickerItems(function() end,pfx)[4].sub_item_table_func()
        st.saveSetting=function() error("simulated save failure") end
        rows[4].callback();H.eq(#Dashboard.readConfig(pfx).modules,0)
        H.eq(notices[1],tr("Could not add the card. Check the card limit and reopen the menu."))
        st.saveSetting=save;assert(Settings.add({kind="bookorbit",source=source},function() end,pfx))
        local id=Dashboard.readConfig(pfx).modules[1].id
        local win=Settings.show(pfx,{},nil);row(win,source.title .. " [BookOrbit]")
        row_error="offline";win:_repaint();row(win,source.title .. " [BookOrbit] · " .. tr("Unavailable"))
        row_files={"/cached.epub"};win:_repaint();row(win,source.title .. " [BookOrbit]")
        row_error=nil;win:_repaint();tap(win,source.title .. " [BookOrbit]")
        local depth=#win._nav_stack;st.saveSetting=function() error("simulated save failure") end
        sheet.config.sheet.action.on_tap();confirmation.ok_callback()
        H.eq(#Dashboard.readConfig(pfx).modules,1);H.eq(#win._nav_stack,depth)
        H.eq(notices[#notices],tr("Could not remove the card. Reopen the menu and try again."))
        assert(not sheet.closed);H.eq(#warnings,0)
        st.saveSetting=save
        for _,value in ipairs(notices) do assert(not value:find("simulated",1,true)) end
    end)
    H.test(lang .. ": retained add callbacks respect full and future layouts without success or data loss", function()
        reset(lang);local pfx="simpleui_hs_";catalog={source}
        local choose=Settings.pickerItems(function() end,pfx)[4].sub_item_table_func()[4].callback
        local config=Dashboard.readConfig(pfx)
        local model=require("core/orbitui_dashboard")
        for i=1,model.module_limit do
            local ref="card-" .. i;local id=model.moduleId("action",ref)
            config.modules[i]={id=id,kind="action",ref=ref};config.order[#config.order+1]=id
        end
        saved[pfx .. "orbitui_dashboard_config"]=config;choose()
        H.eq(#Dashboard.readConfig(pfx).modules,model.module_limit)
        H.eq(saved[pfx .. "orbitui_dashboard_config"],config)
        local future={version=99,keep={unchanged=true}}
        saved[pfx .. "orbitui_dashboard_config"]=future;choose()
        H.eq(saved[pfx .. "orbitui_dashboard_config"],future)
        H.eq(#notices,2)
        for _,notice in ipairs(notices) do H.eq(notice,tr("Could not add the card. Check the card limit and reopen the menu.")) end
    end)
    H.test(lang .. ": opening the source submenu with an existing cache does not throw from native tap", function()
        reset(lang); catalog = { source }
        local win = openSources(); healthy(win, 1)
        tap(win, tr("BookOrbit shelves and smartscopes")); healthy(win, 4)
        tap(win, tr("Shelf") .. ": " .. source.title); H.eq(selected, source)
        H.eq(requests, 0)
    end)
    H.test(lang .. ": shelf refresh renders saved sources; back/reenter and selection do not crash", function()
        reset(lang)
        local win = openSources()
        tap(win, tr("BookOrbit shelves and smartscopes")); healthy(win, 3)
        tap(win, tr("Refresh shelves and smartscopes")); H.eq(requests, 1)
        catalog = { source,
            { account = source.account, section = "libraries", id = 2, title = "Books" },
            { account = source.account, section = "smart-scopes", id = 9, title = "Manga" } }
        finish{ ok = true }; healthy(win, 6)
        H.eq(#notices, 1); H.eq(notices[1], tr("BookOrbit sources refreshed. Select a source below."))
        notices = {} -- dismiss notification; list still has all three types
        row(win, tr("Library") .. ": Books"); row(win, tr("Smartscope") .. ": Manga")
        win:pop(); healthy(win, 1)
        tap(win, tr("BookOrbit shelves and smartscopes")); healthy(win, 6)
        tap(win, tr("Shelf") .. ": " .. source.title); H.eq(selected, source)
        win:close()
        win = openSources(); tap(win, tr("BookOrbit shelves and smartscopes")); healthy(win, 6)
        H.eq(requests, 1, "cached reopening must not request the network")
    end)
    H.test(lang .. ": module library renders both plugins, native submenus and details", function()
        reset(lang)
        Store.show(); local win = assert(windows[1], "Module window not shown")
        healthy(win, 3); H.eq(verifications, 2)
        local label = "Silverfish 2.0.2 · " .. tr("KOReader emulator test")
        tap(win, label); healthy(win, 3)
        row(win, tr("Information and test scope")); row(win, tr("Not installed")); row(win, tr("Install plugin"))
        package.loaded["ui/widget/textviewer"] = W
        local viewer
        package.loaded["ui/uimanager"].show = function(_, w) viewer = w end
        tap(win, tr("Information and test scope"))
        assert(viewer and viewer.text:find("Silverfish 2.0.2", 1, true), "native callback was swallowed")
        win:pop(); healthy(win, 3); H.eq(verifications, 2)
        win:close()
        local picker = Settings.show("simpleui_hs_", {}, "add")
        picker.config.sheet.action.on_tap()
        local from_picker = windows[2]
        healthy(from_picker, 3); H.eq(verifications, 4)
        H.eq(#from_picker._nav_stack, 1); assert(from_picker._on_back)
        local clock = lang == "sv" and "Litterär klocka" or "Literary Clock"
        tap(from_picker, clock .. " 0.1.1 · " .. tr("KOReader emulator test"))
        healthy(from_picker, 4); H.eq(#from_picker._nav_stack, 2)
        row(from_picker, tr("Credits and licence"))
        from_picker:pop(); healthy(from_picker, 3)
        from_picker:_goBack(); assert(from_picker._closed and not picker.closed)
    end)
    H.test(lang .. ": BookOrbit display menu builds both choices and persists the selected mode", function()
        reset(lang)
        assert(Settings.add({ kind = "bookorbit", source = source }, function() end, "simpleui_hs_"))
        local id = Dashboard.readConfig("simpleui_hs_").modules[1].id
        local editor = Settings.show("simpleui_hs_", {}, id)
        for _, item in ipairs(editor.config.sheet.rows) do
            if item.title == tr("Display") then item.action(); break end
        end
        local win = windows[#windows]; healthy(win, 2)
        row(win, tr("Cover row")); tap(win, tr("Carousel")); healthy(win, 2)
        H.eq(Dashboard.readConfig("simpleui_hs_").modules[1].view, "carousel")
        tap(win, tr("Cover row")); H.eq(Dashboard.readConfig("simpleui_hs_").modules[1].view, "row")
    end)
end
H.finish()
