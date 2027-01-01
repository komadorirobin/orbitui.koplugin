-- sui_placeholder_patches.lua — Simple UI
-- Grid items build their no-cover widget from a class local to the native
-- grid menu. Swapping that upvalue renders the shared generated cover
-- (engines/sui_cover_placeholder.lua) instead. Independent of the folder
-- cover toggle.

local util        = require("util")
local HookState   = require("infra/sui_hook_state")
local ItemClasses = require("features/library/sui_cover_item_classes")

local M = {}

local _placeholder_class

-- Adapter exposing the constructor contract of the native class.
local function _placeholderClass()
    if _placeholder_class then return _placeholder_class end
    local Placeholder = require("engines/sui_cover_placeholder")
    _placeholder_class = {
        new = function(_, opts)
            local w, h  = Placeholder.fitSize(opts.width, opts.height)
            local title = opts.title or (opts.filename and (util.splitFileNameSuffix(opts.filename)))
            local cover = Placeholder.build(w, h, title, opts.authors or nil)
            cover.dim = opts.file_deleted
            return cover
        end,
    }
    return _placeholder_class
end

-- The unwrapped native update: the upvalue lives on the original function,
-- not on the folder-cover wrapper.
local function _nativeUpdate(MosaicMenuItem)
    return HookState.original(MosaicMenuItem, ItemClasses.MOSAIC_STATE, "update") or MosaicMenuItem.update
end

function M.install()
    local MosaicMenuItem, userpatch = ItemClasses.mosaic()
    if not MosaicMenuItem or MosaicMenuItem._simpleui_placeholder_n then return end

    local update = _nativeUpdate(MosaicMenuItem)
    local native, idx = userpatch.getUpValue(update, "FakeCover")
    if not native then return end

    local replacement = _placeholderClass()
    debug.setupvalue(update, idx, replacement)
    MosaicMenuItem._simpleui_placeholder_update = update
    MosaicMenuItem._simpleui_placeholder_class = replacement
    MosaicMenuItem._simpleui_placeholder_n    = idx
    MosaicMenuItem._simpleui_placeholder_orig = native
end

function M.uninstall()
    local MosaicMenuItem = ItemClasses.mosaic()
    if not (MosaicMenuItem and MosaicMenuItem._simpleui_placeholder_n) then return end

    -- Restore the exact function we patched, and only while we still own its
    -- upvalue. Another plugin may have wrapped update or replaced FakeCover.
    local update = MosaicMenuItem._simpleui_placeholder_update
    local idx = MosaicMenuItem._simpleui_placeholder_n
    if update then
        local name, value = debug.getupvalue(update, idx)
        if name == "FakeCover" and value == MosaicMenuItem._simpleui_placeholder_class then
            debug.setupvalue(update, idx, MosaicMenuItem._simpleui_placeholder_orig)
        end
    end
    MosaicMenuItem._simpleui_placeholder_n    = nil
    MosaicMenuItem._simpleui_placeholder_orig = nil
    MosaicMenuItem._simpleui_placeholder_update = nil
    MosaicMenuItem._simpleui_placeholder_class = nil
end

return M
