local WidgetContainer = require("ui/widget/container/widgetcontainer")
local UIManager = require("ui/uimanager")
local logger = require("logger")
local Guard = require("core/orbitui_guard")
local Runtime = require("core/orbitui_runtime")
local Host = require("core/orbitui_host")
local root = assert(debug.getinfo(1, "S").source:match("^@(.+)/core/orbitui_plugin%.lua$"))
local Updates = require("adapters/orbitui_updates")

local OrbitUI = WidgetContainer:extend{ name = "orbitui", is_doc_only = false }
local startup_error
local first_host = true

-- Install the resolver during discovery: plugins such as MyAnimeList may
-- require Bookshelf helpers before OrbitUI's instance is initialized.
local ok, err = pcall(function()
    local allowed, reason = Guard.check()
    assert(allowed, reason)
    local _backup, existing_host = require("core/orbitui_backup").ensure()
    require("adapters/orbitui_setup").prepare(existing_host)
    Runtime.install(root)
end)
if not ok then startup_error = tostring(err) end

function OrbitUI:notify(message)
    UIManager:show(require("ui/widget/infomessage"):new{ text = message })
end

function OrbitUI:init()
    local at_launch = first_host
    first_host = false
    self.ui.menu:registerToMainMenu(self)
    local ready, failure = pcall(function()
        assert(not startup_error, startup_error)
        local allowed, reason = Guard.check(self.ui)
        assert(allowed, reason)
        Host.attach(self, Runtime.classes(root), require("pluginloader"), root)
        require("adapters/orbitui_settings").registerMenu()
        require("adapters/orbitui_setup").started(self)
        if at_launch and not self.ui.document then
            local start = G_reader_settings and G_reader_settings:readSetting("start_with")
            if type(start) == "string" and start:match("^orbitui_dock:") then
                require("adapters/orbitui_navbar").startDockView(self, start)
            end
        end
        if self.ui.document then
            require("adapters/orbitui_fingertips").attach(self.ui, require("pluginloader"))
        end
        UIManager:nextTick(function() Updates.started() end)
    end)
    if not ready then
        Host.abort(self, require("pluginloader"))
        self._orbitui_error = tostring(failure)
        logger.err("OrbitUI initialization failed:", self._orbitui_error)
        UIManager:nextTick(function()
            self:notify("OrbitUI could not start.\n\n" .. self._orbitui_error
                .. "\n\nDisable OrbitUI and restart before returning to the standalone plugins.")
        end)
    end
end

function OrbitUI:propagateEvent(event)
    return Host.propagate(self, event, function(name, failure)
        logger.err("OrbitUI component handler failed:", name, event.handler, failure)
    end)
end

function OrbitUI:onTeardown()
    require("adapters/orbitui_setup").stopped(self)
    Host.detach(self, require("pluginloader"))
end

function OrbitUI:onSaveSettings()
    if not self._orbitui_error and self.ui and self.ui.document then
        local ok, failure = pcall(require("adapters/orbitui_book_panel").rememberChapter, self.ui)
        if not ok then logger.dbg("OrbitUI chapter unavailable:", failure) end
    end
end

function OrbitUI:onCloseDocument()
    self:onSaveSettings()
    if self.ui._orbitui_fingertips then require("adapters/orbitui_fingertips").detach(self.ui) end
end

function OrbitUI:onReaderReady()
    if self._orbitui_error or not self.ui.document then return end
    local panel = require("adapters/orbitui_book_panel")
    panel.readerPins().attach(self.ui)
    panel.readerBottomMenu().attach(self.ui)
    panel.attachDictionary(self.ui)
    panel.attachFooter(self.ui)
    panel.applyHighlightNames(self.ui.highlight)
    panel.attachBookmarkColors(self.ui)
    require("adapters/orbitui_next_volume").install(self.ui)
    local Dispatcher = require("dispatcher")
    local _ = require("core/orbitui_i18n")
    Dispatcher:registerAction("orbitui_reader_pins", { category = "none", event = "OrbitUIReaderPins",
        title = _("OrbitUI: pinned references"), reader = true })
    Dispatcher:registerAction("orbitui_pin_page", { category = "none", event = "OrbitUIPinPage",
        title = _("OrbitUI: pin current page"), reader = true })
    Dispatcher:registerAction("orbitui_reader_panel", { category = "none", event = "OrbitUIReaderPanel",
        title = _("OrbitUI: reader panel"), reader = true })
end

function OrbitUI:onOrbitUIReaderPanel()
    if not self._orbitui_error and self.ui.document then
        require("adapters/orbitui_book_panel").readerTools().show(self.ui)
    end
end

function OrbitUI:onOrbitUIReaderPins()
    if not self._orbitui_error and self.ui.document then
        require("adapters/orbitui_book_panel").readerPins().show(self.ui)
    end
end

function OrbitUI:onOrbitUIPinPage()
    if not self._orbitui_error and self.ui.document then
        require("adapters/orbitui_book_panel").readerPins().pin(self.ui)
    end
end

function OrbitUI:addToMainMenu(items)
    if self._orbitui_error then
        items.orbitui_settings = { text = "OrbitUI", sorting_hint = "tools", sub_item_table = {
            { text = require("core/orbitui_i18n")("Startup error"), callback = function()
                self:notify(self._orbitui_error)
            end },
            { text = Updates.menuLabel, callback = Updates.show },
        } }
    else
        items.orbitui_settings = require("adapters/orbitui_settings").menuEntry()
    end
    if not self._orbitui_error and self.ui.document then
        local _ = require("core/orbitui_i18n")
        items.orbitui_reader_panel = { text = _("Reader panel"), sorting_hint = "tools",
            callback = function() self:onOrbitUIReaderPanel() end }
        items.orbitui_reader_pins = { text = _("Pinned references"), sorting_hint = "tools",
            sub_item_table = {
                { text = _("Open reference drawer"), callback = function() self:onOrbitUIReaderPins() end },
                { text = _("Reference list"), callback = function()
                    require("adapters/orbitui_book_panel").readerPins().list(self.ui)
                end },
                { text = _("Pin current page"), callback = function() self:onOrbitUIPinPage() end },
                { text = _("Pin an EPUB image…"), enabled = self.ui.rolling ~= nil,
                    callback = function() require("adapters/orbitui_book_panel").readerPins().armImage(self.ui) end },
            } }
    end
end

return OrbitUI
