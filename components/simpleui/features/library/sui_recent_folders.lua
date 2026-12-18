-- sui_recent_folders.lua — Simple UI
-- The library folders opened most recently, newest first, and opening one of
-- them from any screen (the reader, a screen or the library).
--
-- Public API
-- ----------
--   RecentFolders.isEnabled()   -- off by default
--   RecentFolders.setEnabled(on)  -- turning it off forgets the recorded folders
--   RecentFolders.record(path)  -- called on every path change of the file manager
--   RecentFolders.list(limit)   -- existing folders, newest first, home folder left out
--   RecentFolders.open(path)    -- shows `path` in the library

local ffiUtil         = require("ffi/util")
local UIManager       = require("ui/uimanager")
local lfs             = require("libs/libkoreader-lfs")
local filemanagerutil = require("apps/filemanager/filemanagerutil")
local SUISettings     = require("infra/sui_store")
local VirtualPath     = require("features/library/sui_virtual_path")

local M = {}

local KEY        = "simpleui_recent_folders"
local ENABLED    = "simpleui_recent_folders_enabled"
-- Kept above the number shown so folders removed from disk leave room.
local MAX_STORED = 4

local function _homeDir()
    local home = filemanagerutil.getHomeFolder and filemanagerutil.getHomeFolder()
        or G_reader_settings:readSetting("home_dir") or require("device").home_dir
    -- PathChanged carries the real path. Android can store a symlink such as
    -- /sdcard in home_dir even though FileChooser reports /storage/emulated/0.
    if home then return ffiUtil.realpath(home) or (home:gsub("(.)/$", "%1")) end
end

function M.isEnabled()
    return SUISettings:isTrue(ENABLED)
end

function M.setEnabled(on)
    if not on then SUISettings:delNoFlush(KEY) end
    SUISettings:set(ENABLED, on == true)
end

-- Moves `path` to the front of the list. The home folder and the virtual
-- library paths (author/series/tag browser, flat view) are left out. Written
-- without a flush: the plugin's FlushSettings handler persists it.
function M.record(path)
    if not M.isEnabled() then return end
    if type(path) ~= "string" or path == "" or VirtualPath.isVirtual(path) then return end
    path = path:gsub("(.)/$", "%1")
    if path == _homeDir() then return end
    local old = SUISettings:get(KEY) or {}
    if old[1] == path then return end
    local new = { path }
    for _, p in ipairs(old) do
        if #new >= MAX_STORED then break end
        if p ~= path then new[#new + 1] = p end
    end
    SUISettings:setNoFlush(KEY, new)
end

-- Up to `limit` recorded folders that still exist, newest first.
function M.list(limit)
    if not M.isEnabled() then return {} end
    local home, out = _homeDir(), {}
    for _, p in ipairs(SUISettings:get(KEY) or {}) do
        if #out >= limit then break end
        if p ~= home and lfs.attributes(p, "mode") == "directory" then
            out[#out + 1] = p
        end
    end
    return out
end

-- Shows `path` in the library: goes to the Library first, which leaves the
-- reader or the open screen, then opens the folder.
function M.open(path)
    local QA     = require("features/sui_quickactions")
    local plugin = QA.resolveSimpleUIPlugin()
    if not plugin or plugin._simpleui_suspended or not M.isEnabled()
            or lfs.attributes(path, "mode") ~= "directory" then return end
    local GroupActions = require("features/library/sui_group_actions")
    local RUI = package.loaded["apps/reader/readerui"]
    local from_reader = RUI and RUI.instance
    plugin:_navigate("home", plugin.ui, nil, false)
    if from_reader then
        -- Leaving the reader finishes the file manager on a scheduled tick;
        -- open the folder one beat later, as the router replays actions.
        local generation = UIManager._simpleui_navigation_generation
        UIManager:scheduleIn(0.05, function()
            -- A new navigation, another book or disabling history wins.
            if generation ~= UIManager._simpleui_navigation_generation or RUI.instance
                    or not M.isEnabled() or lfs.attributes(path, "mode") ~= "directory" then return end
            local live = QA.resolveSimpleUIPlugin()
            if live and not live._simpleui_suspended and live.active_action == "home" then
                GroupActions.openFolder(path)
            end
        end)
    else
        GroupActions.openFolder(path)
    end
end

return M
