local Index = require("core/orbitui_series_index")
local index = Index.new()
local function add(file,name,n,author)
    return Index.add(index, "/m/"..file, { series_name=name, series_num=n, author=author or "A" })
end
add("4.epub","Aria: Blue","4")
add("one.epub","Aria: Blue","1")
add("special.cbz","Aria: Blue",1.5)
add("zero.epub","Aria: Blue",0)
add("second.edition","Aria: Blue","04")
add("bad.cbz","Aria: Blue","IV")
add("missing.cbz","Aria: Blue")
add("new.cbz","Aria_ Blue","6")
add("other.epub","Aria: Blue",3,"B")
add("unknown.epub",nil,2)
add("unrelated.epub",nil,nil)
add("zero.epub","Unrelated",42)
assert(not Index.add(index,"https://remote/book",{}))
assert(not Index.add(index,"/m/ignore",{ is_remote=true }))
local checks = 0
local r = Index.review(index,{ ["/m/zero.epub"]=true },function() checks=checks+1 end)
assert(index.count==11 and #index.series==3 and checks>11)
assert(#r.gaps==1 and r.gaps[1].first==2 and r.gaps[1].last==3)
assert(r.gaps[1].books[1].number==1 and r.gaps[1].books[2].number==4)
assert(#r.duplicates==1 and #r.duplicates[1].books==2 and r.duplicates[1].number==4)
assert(#r.splits==1 and #r.splits[1]==2 and #r.numbering==3)
assert(#r.standalone==1 and #r.unlinked==9)
assert(not Index.review(index).unlinked)
local special = Index.new()
for i,n in ipairs({ 0, 3, 3.5, 4, 1000000000, -1, "NaN", "1e27" }) do
    Index.add(special,"/a/"..i,{series_name="Saga",series_num=n})
end
local s = Index.review(special)
assert(#s.gaps==1 and s.gaps[1].first==5 and s.gaps[1].last==999999999)
assert(#s.numbering==3 and #s.duplicates==0)
local hinted = Index.new()
for _,name in ipairs({"Vol. 02", "Volume 1-3", "Vol 1.5", "2024", "Volym 4"}) do
    Index.add(hinted,"/m/"..name..".cbz",{series_name="Saga",series_num=1})
end
assert(#Index.review(hinted).numbering==2)
print("PASS internal gaps, alternate editions, fractional specials, missing data and split series")

-- Exercise the cooperative repository walk against multiple, overlapping
-- roots and the cache-replacement case. Never scan an unconfigured root.
local repo = {}
local fs = { attributes=function(path)
    if path~="/absent" then return path:match("%.epub$") and "file" or "directory" end
end }
package.loaded["libs/libkoreader-lfs"]=fs
local f=assert(io.open("components/bookshelf/lib/bookshelf_book_repository.lua"))
local source=f:read("*a"); f:close()
local method=assert(source:match("function Repo%.visitSeriesFiles%b().-\nend"))
local walks, seen, cache, replaced = {}, {}, {}, false
local env=setmetatable({
    Repo=repo, BookshelfSettings={read=function() return 7 end}, _walk_cache=cache,
    cachedWalk=function(root,depth,work,read_only)
        assert(depth==7 and read_only)
        walks[#walks+1]=root
        local items={{fp="/m/one.epub"},"/m/4.epub","/m/broken"}
        cache[root..":7"]={list=items}
        return replaced and {} or items
    end,
    _getLightMetaCache=function(root,depth)
        assert(root=="/m" and depth==7)
        return index.files
    end,
    _lightMetaForFp=function(map,fp)
        if fp=="/m/broken" then error("broken") end
        return map[fp]
    end,
},{__index=_G})
if setfenv then setfenv(assert(loadstring(method)),env)() else assert(load(method,"visit","t",env))() end
repo.cacheEpoch=function() return 1 end
local work={checkpoint=function() end}
assert(repo.visitSeriesFiles({"/m","/m/sub","/absent"},work,function(fp,meta)
    assert(not seen[fp] and meta==index.files[fp])
    seen[fp]=true
end)==2)
assert(#walks==2 and seen["/m/one.epub"] and seen["/m/4.epub"])
replaced=true
assert(repo.visitSeriesFiles({"/m"},work,error)==nil)
print("PASS scoped library walk, overlapping roots, unavailable metadata and invalidation")

local tasks, top, now, saved, shown, user = {},nil,0,nil,nil,"test"
local ui={
    scheduleIn=function(_,delay,fn) assert(delay>0); tasks[#tasks+1]=fn end,
    unschedule=function(_,fn) for i=#tasks,1,-1 do if tasks[i]==fn then table.remove(tasks,i) end end end,
    isWidgetShown=function() return true end,
    getTopmostVisibleWidget=function() return top end,
    show=function(_,w) shown=w end,
}
local function drain()
    local n=0
    while #tasks>0 do n=n+1;assert(n<300); table.remove(tasks,1)() end
end
package.loaded["ui/uimanager"]=ui
package.loaded["ui/time"]={now=function() return now end, since=function(t) return now-t end, to_us=function(t) return t end}
package.loaded["ui/widget/textviewer"]={new=function(_,t) return t end}
package.loaded["apps/filemanager/filemanager"]={instance={bookinfo={show=function(_,path) saved=path end}}}
local menu={}
function menu.show(opts)
    top={}
    return {options=opts, _menu=top, _refresh=function(self) assert(not self._closed) end}
end
function menu.close(h) h._closed=true; h.options.close_callback() end
package.loaded["lib/bookshelf_menu_host"]=menu
package.loaded["lib/bookshelf_profiles"]={get=function(k) assert(k=="comics"); return {label="Manga",roots={"/m"}} end}
package.loaded["lib/bookshelf_book_repository"]=repo
local closed
function repo.visitSeriesFiles(roots,work,visit)
    assert(#roots==1 and roots[1]=="/m")
    work.dir_handle={close=function() closed=true end}
    for i=1,130 do
        now=now+1000
        work.checkpoint(i,130)
        visit("/m/"..i..".epub",{series_name="A",series_num=(i==2 and 3 or i)})
    end
    work.dir_handle=nil
    return 0
end
local plugin={isLoggedIn=function() return true end}
package.loaded["adapters/orbitui_bookorbit_rows"]={account=function(feature)
    assert(feature=="enabled"); return user,nil,plugin
end}
package.loaded.bookorbit_state_manager={
    generation=function() return 1 end,
    session=function() return {books={{file="/m/1.epub",bookId=1},
        {file="/m/2.epub",fileId=70},{file="/m/3.epub",bookId=0}}} end,
}
local Check=require("adapters/orbitui_series_check")
local cancel=Check.show("comics")
table.remove(tasks,1)()
cancel.options.item_table[2].callback()
assert(closed and #tasks==0)
local screen=Check.show("comics")
local overlay=top;top={}
table.remove(tasks,1)();assert(#tasks==1)
top=overlay;drain()
local rows=screen.options.item_table
assert(rows[1].text=="130 files · 1 series" and rows[2].text=="Gaps in volume numbering  (1)")
assert(rows[3].text=="Repeated volume numbers  (1)" and rows[6].text=="Volumes without a BookOrbit link  (128)")
local pages=rows[6].sub_item_table_func()
assert(#pages==3 and #pages[3].sub_item_table_func()==8)
local file=rows[2].sub_item_table_func()[1].sub_item_table_func()[2]
file.callback()
shown.buttons_table[1][1].callback()
assert(saved=="/m/1.epub")
user=nil
assert(rows[6].sub_item_table_func()[1].text:match("BookOrbit changed"))
G_reader_settings={readSetting=function() return "sv_SE" end}
local sv=Check.show("comics");drain()
assert(sv.options.title=="Seriekontroll · Manga")
assert(sv.options.item_table[1].text=="130 filer · 1 serie")
assert(sv.options.item_table[6].text=="BookOrbit-länkar har inte kontrollerats")
assert(sv.options.item_table[7].text=="Kontrollera igen")
print("PASS cancel, pause, report drilldown, edit handoff, BookOrbit logout, English and Swedish")

local profiles=package.loaded["lib/bookshelf_profiles"]
profiles.list=function() return {{key="prose",label="Böcker"},{key="comics",label="Manga"}} end
assert(Check.chooseLibrary().options.item_table[2].text=="Manga")
package.loaded["lib/bookshelf_widget"]={live={profile_key="comics"}}
function repo.visitSeriesFiles(roots,work,visit)
    assert(roots[1]=="/m")
    visit("/m/1.epub",{series_name="Saga",series_num=1})
    return 1
end
local active=Check.chooseLibrary();drain()
assert(active.options.item_table[1].text=="1 fil · 1 serie")
assert(active.options.item_table[2].text:find("Ofullständig kontroll",1,true))
print("PASS quick action library selection and a partial single-volume scan")
