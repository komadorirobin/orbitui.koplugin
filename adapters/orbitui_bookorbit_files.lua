local _ = require("core/orbitui_i18n")
local Rows = require("adapters/orbitui_bookorbit_rows")
local M = {}

-- Compare the exact delivery file, never the book ID, cover timestamp or
-- another format of the same book. BookOrbit's manifest uses partial MD5.
function M.fileStatus(file, path, digest, delivery_changed)
    if not path then return "Download" end
    local expected = file.fileHash
    if type(expected) == "string" and #expected == 32 and expected:match("^%x+$") then
        local ok, actual = pcall(digest, path)
        if ok and type(actual) == "string" and #actual == 32 and actual:match("^%x+$") then
            return actual:lower() == expected:lower() and "On device" or "Update available"
        end
    end
    return delivery_changed and "Update available" or "On device"
end

-- A new server selection invalidates BookOrbit's current-variant lookup.
-- The old delivery marker still locates that exact account/file/variant.
local function localCopy(catalog, file)
    local path = catalog:onDeviceFilePath(file)
    if path or not file.selection or not file.downloadVariant then return path end
    local markers = catalog.settings.catalog_downloaded_variants
    if type(markers) ~= "table" then return end
    local key = require("bookorbit_delivery").key(catalog.client)
        .. "|" .. tostring(file.id) .. "|" .. file.downloadVariant
    local previous = markers[key]
    if type(previous) == "table" and type(previous.path) == "string" and Rows.fileExists(previous.path) then
        return previous.path, type(previous.selection) == "string" and previous.selection ~= file.selection
    end
end

local function fileMenu(catalog, detail, current)
    if not current() then return end
    if not catalog:refreshOnDevice() then
        return require("core/orbitui_context").notify(_("Checking files on this device. Try again shortly."))
    end
    local UI = require("ui/uimanager")
    local dialog, buttons = nil, {}
    local function active()
        return current() and catalog.current_context and catalog.current_context.detail == detail
    end
    for _i, file in ipairs(catalog:supportedFiles(detail)) do
        local path, changed = localCopy(catalog, file)
        local status = M.fileStatus(file, path, require("util").partialMD5, changed)
        local filename = file.filename or file.devicePath
        local label = type(filename) == "string" and filename:match("([^/]+)$") or catalog:fileLabel(file)
        buttons[#buttons + 1] = {{ text = label .. " · " .. _(status, nil, "bookorbit-file"), callback = function()
            UI:close(dialog)
            if not active() then return end
            if status == "On device" then
                local actual = localCopy(catalog, file)
                if actual then catalog:openDownloadedFile(actual) end
                return
            end
            if not require("ui/network/manager"):isConnected() then
                return require("core/orbitui_context").notify(_("Connect to BookOrbit to download this file."))
            end
            catalog:showDownloadDialog(detail, file)
        end }}
    end
    buttons[#buttons + 1] = {{ text = _("Close"), callback = function() UI:close(dialog) end }}
    dialog = require("ui/widget/buttondialog"):new{ title = detail.title, buttons = buttons }
    UI:show(dialog)
end

local function attach(catalog, current)
    if catalog._orbitui_files then catalog._orbitui_files = current; return end
    if not (catalog.detailMenuItems and catalog.detailRun
            and catalog.showDownloadDialog and catalog.onDeviceFilePath and catalog.openDownloadedFile) then return end
    catalog._orbitui_files = current
    local menu, run = catalog.detailMenuItems, catalog.detailRun
    function catalog:detailMenuItems(model, detail)
        local items = menu(self, model, detail)
        if not self._orbitui_files() then return items end
        for i, item in ipairs(items) do
            if item.action and item.action.kind == "download-options" then
                -- Keep the native download options and all other menu actions.
                local row = { icon = "download", label = _("Files on this device"), action = { kind = "orbitui-files", current = self._orbitui_files, detail = detail } }
                table.insert(items, i, row)
                table.insert(self._detail_menu_items, i, { icon = row.icon, label = row.label })
                break
            end
        end
        return items
    end
    function catalog:detailRun(action, ...)
        if action and action.kind == "orbitui-files" then
            if self.current_context and self.current_context.detail == action.detail and action.current() then
                return fileMenu(self, action.detail, action.current)
            end
            return
        end
        return run(self, action, ...)
    end
end

function M.install(hooks)
    hooks.register{ id = "orbitui_catalog_files", point = hooks.POINT.SHOW,
        order = hooks.ORDER.show.NATIVE_SHEETS, intercept = function(widget)
            local owner = widget and widget._manager
            if type(owner) ~= "table" or owner.catalog_browser ~= widget or not widget.detailMenuItems then return end
            local account, _, plugin = Rows.account("enabled")
            if account and plugin == owner then
                attach(widget, function()
                    return owner.catalog_browser == widget and Rows.account("enabled") == account
                end)
            end
        end }
end

function M.open(source)
    local feature = source == "want" and "want" or type(source) == "table" and "rows" or "enabled"
    local account, err, plugin = Rows.account(feature)
    if not account or not plugin.browseCatalog then return require("core/orbitui_context").notify(Rows.message(err or "unsupported")) end
    if type(source) == "table" and source.account ~= account then
        return require("core/orbitui_context").notify(Rows.message("account"))
    end
    local existed = plugin.catalog_browser
    plugin:browseCatalog(true)
    local catalog = plugin.catalog_browser
    if not catalog then return end
    local function current()
        return plugin.catalog_browser == catalog and Rows.account(feature) == account
    end
    attach(catalog, current)
    if not source or not catalog.loadBooks then return end
    local params, title
    if source == "want" then params, title = { readStatus = "want_to_read" }, _("Want to read [BookOrbit]")
    elseif catalog.paramsForEntry then params, title = catalog:paramsForEntry(source.section, source), source.title end
    if not params then return end
    local function openShelf()
        if current() then catalog:loadBooks(params, title, true) end
    end
    if not existed and catalog.refreshDashboardOnOpen then
        -- The new browser has already queued its initial Home request. Open
        -- this shelf in that slot so a late Home response cannot replace it.
        local original = catalog.refreshDashboardOnOpen
        catalog.refreshDashboardOnOpen = function(self)
            self.refreshDashboardOnOpen = original
            openShelf()
        end
    else openShelf() end
end

return M
