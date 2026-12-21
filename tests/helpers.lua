local M = { count = 0 }

function M.eq(actual, expected, message)
    assert(actual == expected, (message or "Mismatch") .. ": expected " .. tostring(expected)
        .. ", got " .. tostring(actual))
end

function M.test(name, fn)
    local ok, err = pcall(fn)
    if not ok then error(name .. ": " .. tostring(err), 0) end
    M.count = M.count + 1
    print("PASS " .. name)
end

function M.finish()
    print("OrbitUI suite: " .. M.count .. " tests passed")
end

-- Exercise the real shared caches while keeping native KOReader services stubbed.
function M.simpleuiMemory()
    for _, name in ipairs({ "sui_accent", "sui_fonts", "sui_text_fit", "sui_span_grid", "sui_bento" }) do
        package.preload["infra/" .. name] = function() return dofile("components/simpleui/infra/" .. name .. ".lua") end
    end
    package.preload["infra/sui_text"] = function() return dofile("components/simpleui/infra/sui_text.lua") end
    package.preload["util"] = package.preload["util"] or function()
        return { trim = function(s) return (s:gsub("^%s*(.-)%s*$", "%1")) end,
            stringLower = string.lower }
    end
    package.preload["infra/sui_lru"] = function() return dofile("components/simpleui/infra/sui_lru.lua") end
    package.preload["infra/sui_memory"] = function() return dofile("components/simpleui/infra/sui_memory.lua") end
    package.loaded.logger = package.loaded.logger or { warn = function() end }
    package.loaded["ui/uimanager"] = package.loaded["ui/uimanager"] or {
        unschedule = function() end, scheduleIn = function() end,
    }
end

function M.root()
    local f = assert(io.popen("pwd"))
    local dir = assert(f:read("*l"))
    f:close()
    return dir
end

function M.widget()
    local Widget = {}
    function Widget:extend(o)
        self.__index = self
        return setmetatable(o or {}, self)
    end
    function Widget:new(o)
        o = self:extend(o)
        if o._init then o:_init() end
        if o.init then o:init() end
        return o
    end
    function Widget:setMaxWidth(width)
        self.max_width = width
        if self.free then self:free() end
    end
    function Widget:propagateEvent(event)
        for _, child in ipairs(self) do
            if child:handleEvent(event) then return true end
        end
        return false
    end
    function Widget:handleEvent(event)
        if self:propagateEvent(event) then return true end
        local handler = self[event.handler]
        if handler then
            local args = event.args or {}
            return handler(self, (unpack or table.unpack)(args, 1, args.n or #args))
        end
    end
    return Widget
end

-- Read production code from a source checkout or the exact bytes in the runtime ZIP.
function M.componentSource(root, name)
    local map = dofile(root .. "/core/orbitui_module_map.lua")
    local path = root .. "/" .. assert(map[name], name)
    local file = io.open(path, "rb")
    if not file then return assert(getmetatable(map).orbitui_embedded[name], path) end
    local source = file:read("*a")
    file:close()
    return source
end

-- Complete source or sealed API-1 component; only registered helpers may lack a file.
function M.componentModule(root, name)
    local map = dofile(root .. "/core/orbitui_module_map.lua")
    local path = root .. "/" .. assert(map[name], name)
    local file = io.open(path, "rb")
    local fn
    if file then file:close(); fn = assert(loadfile(path))
    else fn = assert((loadstring or load)(assert(getmetatable(map).orbitui_embedded[name], path), "@" .. path)) end
    return fn()
end

-- Keep the real focus logic and replace KOReader's native input base in host tests.
function M.simpleuiFocus(root, widget)
    local base = widget:extend{}
    function base:_init() self.key_events = self.key_events or {} end
    package.loaded["ui/widget/focusmanager"] = base
    package.loaded["infra/sui_aa_paint"] = package.loaded["infra/sui_aa_paint"] or {}
    package.loaded["engines/sui_focus_geom"] = M.componentModule(root, "engines/sui_focus_geom")
    package.loaded["engines/sui_focus"] = M.componentModule(root, "engines/sui_focus")
end

return M
