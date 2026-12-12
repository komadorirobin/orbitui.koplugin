local Index = require("core/orbitui_series_index")
local H = require("tests/helpers")
local function digest(value)
    local hash = 13
    for i = 1, #value do hash = (hash * 37 + value:byte(i)) % 100000007 end
    return ("%x"):format(hash)
end
local function series(rows)
    local index, statuses = Index.new(), {}
    for i, row in ipairs(rows) do
        local path = row.path or "/books/"..i..".epub"
        statuses[path] = row
        Index.add(index,path,{series_name=row[1],series_num=row[2],author=row.author or "A"})
    end
    return Index.activity(index,function(file)
        local row=statuses[file]
        return row.pct,row[3]
    end)
end
H.test("series status respects pauses, missing numbers and multiple editions",function()
    local groups = series{
        {"B",1,"on_hold",pct=.5},{"B",2},{"A",1,"reading"},{"C",1,"finished"},{"C","01"},{"C",2,pct=1},
        {"D",1,"complete"},{"D",1.5},{"E",1},{"E",2},{"F",nil,"abandoned"},
        {"G",nil,"complete"},{"A",1,"complete",author="Other"},
    }
    H.eq(#groups,8)
    local expected = {"reading","caught_up","paused","caught_up","available","unstarted","paused","caught_up"}
    local open=0
    for i, group in ipairs(groups) do
        H.eq(group.state,expected[i])
        assert(Index.matches(group,expected[i]))
        if Index.matches(group,"to_read") then open=open+1 end
    end
    H.eq(open,3)
    H.eq(#groups[4].volumes,2)
    H.eq(#groups[4].books,3)
end)
H.test("new arrivals require a baseline and group by author and number rather than path",function()
    local first=Index.arrivals(series{{"A",1,"complete"},{"A",2}},nil,false,digest)
    assert(first.first and #first.files==0)
    local groups=series{
        {"A",1,"complete"},{"A","02",path="/moved.epub"},{"A",3},{"A",3},{"A",3.5},
        {"A",4,"complete"},{"B",1},{"A",1,author="B"},{"C",nil},{"A",5,"reading"},
    }
    local now=Index.arrivals(groups,Index.previous(first.snapshot),false,digest)
    H.eq(#now.files,2)
    H.eq(now.by_file[now.files[1]].book.number,3)
    H.eq(now.by_file[now.files[2]].book.number,3.5)
    H.eq(#Index.arrivals(groups,Index.previous(first.snapshot),true,digest).files,4)
    H.eq(#Index.arrivals(groups,Index.previous(now.snapshot),false,digest).files,0)
    H.eq(#Index.arrivals(groups,Index.previous(""),true,digest).files,5)
end)
H.test("large index keeps the independent series and yields during progress and comparisons",function()
    local index = Index.new()
    for i=1,160 do for j=1,20 do
        Index.add(index,"/"..i.."/"..j,{series_name="Saga "..i,series_num=j})
    end end
    local count=0
    local function step() count=count+1 end
    local groups=Index.activity(index,function(file)
        if file:match("/1$") then return 1, "complete" end
    end,step)
    local delta=Index.arrivals(groups,{},false,digest,step)
    H.eq(#delta.files,3040); H.eq(count,6400)
end)

-- Drive the real card lifecycle with a cooperative walk and a private
-- DataStorage. Never touch the user's KOReader cache.
local tasks, owner, top, refreshes, epoch, visits, closed, skipped, n, card
local profile = { key = "comics", label = "Manga", roots = { "/manga" } }
local ui = {
    scheduleIn = function(_, _, fn) tasks[#tasks+1] = fn end,
    nextTick = function(_, fn) tasks[#tasks+1] = fn end,
    unschedule = function(_, fn)
        for i = #tasks, 1, -1 do if tasks[i] == fn then table.remove(tasks, i) end end
    end,
    isWidgetShown = function(_, w) return w == owner end,
    getTopmostVisibleWidget = function() return top end,
}
local function step() assert(table.remove(tasks, 1), "no task")() end
local function drain()
    for i=1,100 do if #tasks == 0 then return end; step() end
    error("task did not stop")
end
local repo = {
    cacheEpoch = function() return epoch end,
    readProgress = function(file) if file == "/manga/1" then return 1, "complete" end end,
    visitSeriesFiles = function(_, work, collect)
        visits = visits + 1
        work.dir_handle = { close = function() closed = closed + 1 end }
        coroutine.yield()
        work.dir_handle:close()
        work.dir_handle = nil
        for i=1,n do
            collect("/manga/"..i, {series_name="Saga", series_num=i, author="Author"})
            work.checkpoint()
        end
        return skipped
    end,
}
package.loaded["ui/uimanager"] = ui
package.loaded["ui/time"] = { now=function() return 0 end, since=function() return 1 end, to_us=tonumber }
package.loaded["device"] = {}
package.loaded["ffi/sha2"] = {sha256=digest}
package.loaded["lib/bookshelf_book_repository"] = repo
package.loaded["lib/bookshelf_settings_store"] = { read=function() return 3 end }
package.loaded["lib/bookshelf_profiles"] = { list=function() return {profile} end }
package.loaded["infra/sui_store"] = {readSetting=function() end}
package.loaded["lib/bookshelf_clip_container"] = H.widget():extend{ paintTo=function() end, free=function() end }
package.loaded["ui/widget/textboxwidget"] = H.widget()
package.loaded["ui/font"] = {getFace=function() return {} end}
package.loaded["engines/sui_book_grid"] = { makeModule=function(spec)
    return {getGridHeight=function() return 100 end, build=function(_, ctx)
        if #spec.getFileList(ctx)>0 then return {} end
    end}
end }
local mod = require("adapters/orbitui_series_activity").module()
local function build(preview)
    local ctx = { _screen_widget=setmetatable({}, {__index=owner}), pfx="test_",
        orbitui_dashboard_hosted=true, preview=preview, refresh_fn=function() refreshes=refreshes+1 end }
    local old = card
    card = mod.build(500,ctx)
    if old then old:free() end
    card:paintTo()
    return ctx
end
local function reset()
    tasks, owner, card = {}, {}, nil
    top, epoch, visits, refreshes, closed, skipped, n = owner, 1, 0, 0, 0, 0, 1
end
H.test("preview, page changes, interrupted walks and partial results never advance a visit",function()
    reset()
    package.loaded.datastorage = { getDataDir=function() error("unexpected disk access") end }
    build(true)
    H.eq(#tasks,0); H.eq(visits,0)
    build(); H.eq(visits,0)
    step(); card:free()
    H.eq(closed,1); H.eq(#tasks,0); H.eq(refreshes,0)
    build(); step(); owner._current_page = 2; drain()
    H.eq(closed,2); H.eq(refreshes,0)
    skipped=1
    build(); drain(); build()
    H.eq(owner._orbitui_arrivals.phase,"incomplete")
    H.eq(#tasks,0); H.eq(refreshes,1)
end)

H.test("only visible results are saved and the full dashboard list remains reachable",function()
    reset()
    local pipe = assert(io.popen("mktemp -d"))
    local dir = assert(pipe:read("*l")); pipe:close()
    assert(dir:match("^/[%w%._/%-]+$"))
    local ok = os.execute("mkdir "..dir.."/cache")
    assert(ok==true or ok==0)
    package.loaded.datastorage = { getDataDir=function() return dir end }
    local key = digest(table.concat({"test_","comics","3","/manga"},"\0"))
    local path = dir.."/cache/orbitui-arrivals-"..key..".v1"
    local function read()
        local f = io.open(path,"rb")
        if not f then return end
        local data = f:read("*a"); f:close()
        return data
    end
    build(); drain(); H.eq(read(),nil)
    build(); top={}; drain(); H.eq(read(),nil)
    top=owner; card:paintTo(); epoch=epoch+1; drain(); H.eq(read(),nil)
    build(); drain(); build(); drain()
    local baseline = assert(read())
    ui._simpleui_navigation_generation = 2
    n=64
    build(); drain()
    local ctx=build(); drain()
    H.eq(ctx.orbitui_heading_suffix," (63) ›")
    local rows
    package.loaded["lib/bookshelf_menu_host"] = {show=function(opts) rows=opts.item_table end}
    ctx._orbitui_show_arrivals()
    H.eq(#rows,2)
    H.eq(rows[2].sub_item_table_func()[3].text,"Saga  #64 · Author")
    assert(read() ~= baseline)
    n, epoch = 1, epoch+1
    build(); drain(); build(); drain()
    H.eq(read(),baseline)
    assert(os.remove(path)); assert(os.remove(dir.."/cache")); assert(os.remove(dir))
end)
H.test("leaving a loading spine shelf never caches the temporary empty list",function()
    reset()
    local chip = { source = { kind="orbitui_smart_manga", mode="caught_up" } }
    package.loaded["lib/bookshelf_profiles"].get = function() return profile end
    owner.profile = profile
    function owner:_profileChip() return chip end
    function owner:_fetchChipItems() return {"regular"}, 1 end
    function owner:_spineCachedFetch(count)
        local items, hint = self:_fetchChipItems(count,true)
        self._spine_fetch_cache = { at=100, items=items }
        return items, hint
    end
    require("adapters/orbitui_series_boxes").widget(owner)
    owner:_spineCachedFetch(10)
    H.eq(owner._spine_fetch_cache.at,0)
    step()
    chip = { source = { kind="latest" } }
    H.eq(owner:_spineCachedFetch(10)[1],"regular")
    H.eq(owner._spine_fetch_cache.at,100)
    drain()
    H.eq(closed,1); H.eq(owner._orbitui_activity.phase,"idle")
end)
H.finish()
