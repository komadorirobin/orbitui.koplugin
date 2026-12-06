package.path = "./?.lua;" .. package.path
local H = require("tests/helpers")
local Next = require("adapters/orbitui_next_volume")
local Log = require("adapters/orbitui_reading_log")

H.test("previous volume excludes the current edition, later volumes, other authors and missing files", function()
    local current = {filepath="three", series_num=3, author="Author"}
    local function book(path, n, author) return {filepath=path, series_num=n, author=author or "Author"} end
    local previous = book("two",2)
    H.eq(Next.previousBook(current,{book("one",1),book("missing",2.5),book("different",2.7,"B"),
        book("edition",3),book("future",4),previous},function(fp) return fp~="missing" end),previous)
    local data = {partial_md5_checksum="a", orbitui_reader_pins={version=1,entries={
        {kind="text",text="my clue",digest="a"}, {kind="text",text="wrong file",digest="b"},
        {kind="page",page_hint=14}}}, annotations={}}
    for i=1,5 do data.annotations[i]={pos0="x",text="quote "..i,datetime="2026-01-0"..i} end
    local lines=table.concat(Next.previousNotes({readSetting=function(_,k) return data[k] end}),"|")
    assert(lines:find("my clue",1,true) and not lines:find("wrong file",1,true) and lines:find("Page 14",1,true))
    assert(lines:find("quote 5.-quote 4.-quote 3") and not lines:find("quote 2"))
end)

H.test("a leap-day anniversary uses the previous February and fifteen local calendar days", function()
    local lo, hi=Log.anniversaryRange(os.time{year=2024,month=2,day=29,hour=15})
    H.eq(os.date("%F %H",lo),"2023-02-21 00"); H.eq(os.date("%F %H",hi),"2023-03-08 00")
end)

H.test("reader-local palette changes actual picker labels without changing shared keys or other colors", function()
    local Panel=require("adapters/orbitui_book_panel")
    local saved={blue="Ledtrådar"}; G_reader_settings={readSetting=function(_,k) if k=="orbitui_highlight_names" then return saved end end}
    local native={{"Red","red"},{"Blue","blue"}}
    local h={highlight_colors=native}
    Panel.applyHighlightNames(h)
    H.eq(h.highlight_colors[1][1],"Red"); H.eq(h.highlight_colors[2][1],"Ledtrådar")
    H.eq(h.highlight_colors[2][2],"blue"); H.eq(native[2][1],"Blue")
    saved={}; Panel.applyHighlightNames(h); H.eq(h.highlight_colors[2][1],"Blue")
end)

H.test("scoped BookOrbit shelf opens remote books and waits for explicit actions on each identified file",function()
    local account, online, visible, opened, download, query="A",true
    local same, other=string.rep("a",32),string.rep("b",32)
    local file1={id=10,format="epub",fileHash=same}
    local file2={id=11,format="pdf",fileHash=other,selection="new",downloadVariant="original"}
    local file3={id=12,format="cbz"}
    local detail={id=1,title="Test",files={file1,file2,file3}}
    local catalog={current_context={detail=detail},client={},settings={catalog_downloaded_variants={
        ["current|11|original"]={path="/old",selection="old"},
    }}}
    function catalog:detailMenuItems()
        self._detail_menu_items={{label="Download options"}}
        return {{label="Download options",action={kind="download-options"}}}
    end
    function catalog:detailRun(action) return action.kind end
    function catalog:showDownloadDialog(d,f) H.eq(d,detail); download=f.id end
    function catalog:openDownloadedFile(path) opened=path end
    function catalog:refreshOnDevice() return true end
    function catalog:onDeviceFilePath(f) return f.id==10 and "/same" or nil end
    function catalog:fileLabel(f) return f.format end
    function catalog:supportedFiles(d) return d.files end
    function catalog:paramsForEntry(section,s) H.eq(section,"collections"); return {collectionId=s.id} end
    function catalog:loadBooks(params) query=params end
    function catalog:refreshDashboardOnOpen() error("unexpected unfiltered request") end
    local plugin={browseCatalog=function(self) self.catalog_browser=catalog end}
    package.loaded["adapters/orbitui_bookorbit_rows"]={account=function() return account,nil,plugin end,
        fileExists=function(p) return p=="/old" end, message=function(e) return e end}
    package.loaded.bookorbit_delivery={key=function() return "current" end}
    package.loaded.util={partialMD5=function() return same end}
    package.loaded["ui/network/manager"]={isConnected=function() return online end}
    package.loaded["ui/widget/buttondialog"]={new=function(_,t) return t end}
    package.loaded["ui/uimanager"]={show=function(_,t) visible=t end,close=function() visible=nil end}
    package.loaded["core/orbitui_context"]={notify=function() end}
    local Files=require("adapters/orbitui_bookorbit_files")
    Files.open{section="collections",id=47,account=account,title="My collection"}
    catalog:refreshDashboardOnOpen(); H.eq(query.collectionId,47)
    local items=catalog:detailMenuItems({},detail)
    H.eq(#items,2); H.eq(items[2].action.kind,"download-options")
    local function fileRows() catalog:detailRun(items[1].action); return visible.buttons end
    local rows=fileRows()
    H.eq(rows[1][1].text,"epub · On device"); H.eq(rows[2][1].text,"pdf · Update available")
    H.eq(rows[3][1].text,"cbz · Download"); H.eq(download,nil)
    rows[1][1].callback(); H.eq(opened,"/same")
    fileRows()[2][1].callback(); H.eq(download,11)
    download=nil; online=false; fileRows()[3][1].callback(); H.eq(download,nil)
    online=true; local stale=fileRows(); account="B"; stale[2][1].callback(); H.eq(download,nil)
    account="A"; fileRows()[3][1].callback(); H.eq(download,12)
    H.eq(Files.fileStatus({selection="v2"},"/old",function() error("no hash") end,true),"Update available")
    H.eq(Files.fileStatus({fileHash="unsupported"},"/same",function() error("no hash") end),"On device")
end)

H.test("an earlier volume's saved AI summary is scoped to the finished book and revealed only on tap",function()
    local current={filepath="current",series_name="Series",series_num=3,author="A"}
    local previous={filepath="previous",title="Volume two",series_num=2,author="A"}
    package.loaded["lib/bookshelf_book_repository"]={
        lightMetaFor=function() return current end, findGroup=function() return {books_meta={previous,current}} end}
    package.loaded["lib/bookshelf_profiles"]={scope=function() end,get=function() end,matchFile=function() end}
    package.loaded["libs/libkoreader-lfs"]={attributes=function(_,attr) return attr=="mode" and "file" or 1 end}
    local finished, verified, reads=false,true,0
    package.loaded.docsettings={findSidecarFile=function(_,f) H.eq(f,"previous"); return "previous.sdr" end,
        openSettingsFile=function() return {readSetting=function(_,k)
            if k=="summary" then return {status=finished and "complete" or "reading"} end
        end} end}
    package.loaded["core/orbitui_context"]={plugin=function(id) H.eq(id,"koassistant"); return {} end}
    package.loaded["koassistant.artifacts.action_cache"]={getSummaryCache=function(fp)
        reads=reads+1; H.eq(fp,"previous"); return {result="saved recap",used_book_text=verified,progress_decimal=1} end}
    local viewer
    package.loaded["ui/widget/textviewer"]={new=function(_,t) return t end}
    package.loaded["ui/uimanager"]={show=function(_,t) viewer=t end}
    Next.showPrevious("current"); H.eq(reads,0); H.eq(viewer.buttons_table,nil)
    finished=true; verified=false; Next.showPrevious("current"); H.eq(viewer.buttons_table,nil)
    verified=true; Next.showPrevious("current"); assert(not viewer.text:find("saved recap",1,true))
    viewer.buttons_table[1][1].callback(); H.eq(viewer.text,"saved recap")
end)

H.test("sync and anniversary cards are opt-in and registration never opens a database or network client",function()
    local registered={}
    require("adapters/orbitui_reading_cards").install{register=function(d) registered[d.id]=d end}
    for _,id in ipairs{"orbitui_sync_activity","orbitui_anniversary"} do
        H.eq(registered[id].default_on,false); H.eq(type(registered[id].on_tap),"function")
    end
end)
H.finish()
