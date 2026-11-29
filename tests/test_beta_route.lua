local H = require("tests/helpers")
H.test("beta route accepts actual target paints, waits for input and distinguishes the repeat visit", function()
    local start = os.tmpname()
    os.remove(start)
    assert(os.execute("mkdir -p '" .. start .. "/cache'"))
    local clock, visible, paint, event = 0
    local timers = {}
    local home = { _body = { { dimen = { x=0,y=0,w=5,h=5 }, _has_cover_picture=true, onTapBook=true } } }
    local shelf = {}
    local input = { waitEvent = function() end }
    local screen = { bb = {} }
    local function draw() clock = clock + 2 end
    home.paintTo, shelf.paintTo = draw, draw
    local ui = { sendEvent = function() end, getTopmostVisibleWidget = function() return visible end,
        _repaint = function() if paint then visible:paintTo(screen.bb) end end,
        scheduleIn = function(_,_,fn) timers[#timers+1] = fn end }
    package.loaded["screens/sui_homescreen"] = { _instance = home }
    package.loaded["lib/bookshelf_widget"] = {live=shelf}
    package.loaded["core/orbitui_host"] = { shelfMilestones = function() return true,true,true end }
    package.loaded["ui/uimanager"] = ui
    package.loaded.device = {input=input,screen=screen}
    package.loaded.datastorage = { getDataDir=function() return start end }
    package.loaded["ui/time"] = {now=function() return clock end,since=function(t) return clock-t end,to_us=function(v) return v*1000 end}
    local original = ui.sendEvent
    dofile("scripts/2-orbitui-beta-route.lua")
    visible, event = home, {handler="onGesture",args={{ges="tap"}}}
    for pass=1,2 do
        for _,to in ipairs{"Library","Manga","Series box","Home"} do
            ui:sendEvent(event)
            visible=to=="Home" and home or shelf
            shelf.profile_key=to=="Library" and "prose" or "comics"
            shelf._drilldown_path=to=="Series box" and {{kind="series",payload={_series_box=true}}} or {}
            paint=false; ui:_repaint(); input:waitEvent()
            clock=clock+4; paint=true; ui:_repaint()
            clock=clock+3; input:waitEvent()
        end
    end
    H.eq(ui.sendEvent,original)
    for _,tick in ipairs(timers) do tick() end
    local path=start .. "/cache/orbitui-beta-route.csv"
    local f=assert(io.open(path)); local result=f:read("*a"); f:close()
    H.eq(select(2,result:gsub("\n","")),9)
    assert(result:find("first,Series box,6.0,6.0,6.0,9.0",1,true))
    assert(result:find("repeat,Home,6.0,6.0,6.0,9.0",1,true))
    os.remove(path); os.remove(start.."/cache"); os.remove(start)
end)
H.finish()
