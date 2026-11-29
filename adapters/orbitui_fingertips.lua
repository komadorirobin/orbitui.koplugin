local M = {}
local key = "fingertips_enabled"
local menu_key = "fingertips_menu"

local function standalone(loader)
    for _, class in ipairs(loader and loader.enabled_plugins or {}) do
        if class.name == "fingertips" then return class end
    end
end

function M.attach(ui, loader)
    if not (ui and ui.document and ui.highlight and ui.view and ui.view.registerViewModule)
            or ui._orbitui_fingertips or ui.fingertips or ui.highlight._fingertips_wrapped then return end
    local device = require("device")
    if not (device.isTouchDevice and device:isTouchDevice()) then return end
    -- Reader plugins are instantiated in path order. The enabled class list
    -- is complete even when the standalone instance has not been created yet.
    if standalone(loader) then return end
    local instance = require("orbitui/fingertips/main"):new{ ui = ui }
    ui._orbitui_fingertips = instance
    instance:onReaderReady()
end

function M.detach(ui)
    local instance = ui and ui._orbitui_fingertips
    if instance then
        instance:detach()
        ui._orbitui_fingertips = nil
    end
end

function M.menuItems()
    local _ = require("core/orbitui_i18n")
    local reader = package.loaded["apps/reader/readerui"]
    local ui = reader and reader.instance
    local ft = ui and (ui._orbitui_fingertips or ui.fingertips)
    local fm = package.loaded["apps/filemanager/filemanager"]
    local home_ft = fm and fm.instance and fm.instance.fingertips
    local external = standalone(package.loaded.pluginloader)
    -- Standalone 0.1 is reader-only and does not implement the menu switch.
    local supports_menu = (ft and ft.show_menu ~= nil) or (not ft and (not external or not external.is_doc_only))
    local function enabled() return G_reader_settings:readSetting(key) ~= false end
    local function menuEnabled() return not supports_menu or G_reader_settings:readSetting(menu_key) ~= false end
    local function canArrange() return ft ~= nil and ft.enabled and menuEnabled() and ft.showArrange ~= nil end
    return {
        { text = _("FingerTips text selection"), checked_func = enabled, keep_menu_open = true,
            help_text = _("Show the text above your finger while selecting, then drag the handles to adjust it."),
            callback = function()
                local on = not enabled()
                G_reader_settings:saveSetting(key, on)
                if home_ft then home_ft.enabled = on end
                if ft then
                    ft.enabled = on
                    if not on then ft:closeBar(); ft.phase = nil; ft:update() end
                end
            end },
        { text = _("Use FingerTips menu"), checked_func = menuEnabled, keep_menu_open = true,
            enabled_func = function() return enabled() and supports_menu end,
            help_text = supports_menu
                and _("Turn this off to keep the text above your finger and open the full highlight menu when you release.")
                or _("Update your standalone FingerTips installation to version 0.2.0 or later to choose the menu."),
            callback = function()
                if not enabled() or not supports_menu then return end
                local on = not menuEnabled()
                G_reader_settings:saveSetting(menu_key, on)
                if home_ft then home_ft.show_menu = on end
                if ft then
                    ft.show_menu = on
                    if not on then ft:closeBar() end
                end
            end },
        { text = _("Show or hide selection actions"), enabled_func = canArrange,
            help_text = _("Open a book and enable the FingerTips menu to choose its actions."),
            callback = function() if canArrange() then ft:showArrange() end end },
    }
end

return M
