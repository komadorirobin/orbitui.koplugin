-- On Android an unsuccessful stat of custom_metadata.lua on removable media
-- can cost much more than a successful stat of its parent. Remember only a
-- confirmed ENOENT, and always check the directory again before reusing it.
local M = {}
local limit = 8192
local entries, count, pending, file

local function loadEntries()
    entries, count = {}, 0
    local ok, loaded = pcall(function()
        file = require("lib/bookshelf_paths").cacheFile("orbitui-custom-absence-v1.json")
        local raw = require("orbitui_bootstrap").read(file, 4 * 1024 * 1024)
        return raw and require("rapidjson").decode(raw)
    end)
    if ok and type(loaded) == "table" then
        for path, stamp in pairs(loaded) do
            if type(path) == "string" and type(stamp) == "string" then
                entries[path], count = stamp, count + 1
                if count == limit then break end
            end
        end
    end
end

local function saveLater()
    local ui = package.loaded["ui/uimanager"]
    if pending or not file or not (ui and ui.scheduleIn) then return end
    pending = true
    ui:scheduleIn(1, function()
        pending = nil
        pcall(function()
            require("orbitui_bootstrap").atomicWrite(file, require("rapidjson").encode(entries))
        end)
    end)
end

function M.find(dir, fs)
    if not entries then loadEntries() end
    local attr = fs.attributes(dir)
    local stamp
    -- FAT can report times with two-second precision. Never learn or trust
    -- absence in a directory still inside that timestamp's write window.
    if type(attr) == "table" and attr.mode == "directory" and attr.modification and attr.change
            and math.max(attr.modification, attr.change) + 2 < os.time() then
        stamp = table.concat({ attr.modification, attr.change, attr.dev or 0, attr.ino or 0, attr.size or 0 }, ":")
        if entries[dir] == stamp then return end
    end
    local path = dir .. "/custom_metadata.lua"
    local mode, _, errno = fs.attributes(path, "mode")
    if mode == "file" then return path end
    if stamp and errno == 2 then
        if not entries[dir] then
            if count >= limit then entries[next(entries)] = nil else count = count + 1 end
        end
        entries[dir] = stamp
        saveLater()
    end
end

return M
