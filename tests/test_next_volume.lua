local root = os.getenv("ORBITUI_TEST_ROOT") or "."
package.path = root .. "/?.lua;" .. package.path
local H = require("tests/helpers")
local Next = require("adapters/orbitui_next_volume")
local function volume(n, fp, author)
    return { series_num = n, filepath = fp, author = author or "A" }
end
local function exists(path) return path ~= "gone" end
H.test("continue in local volume order, including fractional volumes and duplicate editions", function()
    local current = volume("4", "current")
    local a, b = volume(4.5, "a"), volume("4.5", "b")
    local chosen, gap = Next.nextBook(current, {volume(4, "edition"), b, volume(5, "next"), a}, exists)
    H.eq(chosen, a); H.eq(gap, nil)
end)
H.test("a missing installment is explicit and foreign series and stale files are excluded", function()
    local current, six = volume(4, "current"), volume("6", "six")
    local chosen, gap = Next.nextBook(current, {volume(5, "foreign", "B"), six, volume(5, "gone")}, exists)
    H.eq(chosen, six); H.eq(gap, 5)
    H.eq(Next.nextBook(six, {six}, exists), nil)
    H.eq(Next.nextBook(volume(nil, "unknown"), {six}, exists), nil)
end)
H.test("automatic completion uses the native action once and respects a later opt-out", function()
    local hook, summary, writes = nil, {status="reading"}, 0
    local values = {end_document_auto_mark=false}
    G_reader_settings = {
        isTrue = function(_, key) return values[key] == true end,
        saveSetting = function(_, key, value) values[key] = value end,
    }
    package.loaded["infra/sui_window_hooks"] = { POINT={SHOW="show"}, ORDER={show={NATIVE_SHEETS=5}},
        register=function(step) hook = step.intercept end }
    local reader = {document={file="single.epub"}, doc_settings={readSetting=function() return summary end}}
    reader.status = {ui=reader, markBook=function(_, force)
        writes = writes + 1
        summary.status = (force or summary.status ~= "complete") and "complete" or "reading"
    end}
    package.loaded["apps/reader/readerui"] = {instance=reader}
    package.loaded["lib/bookshelf_book_repository"] = {lightMetaFor=function() return {} end}
    package.loaded.gettext = function(key) return "translated " .. key end
    Next.install(reader)
    H.eq(values.end_document_auto_mark, true); H.eq(writes, 0)
    local mark = reader.status.markBook
    Next.install(reader)
    H.eq(reader.status.markBook, mark)
    reader.status:markBook(true); reader.status:markBook(true)
    H.eq(summary.status, "complete"); H.eq(writes, 1)

    local toggle = {text_func=function() return package.loaded.gettext("Mark as reading") end}
    local other = {text="Another plugin"}
    local function dialog()
        return {name="end_document", buttons={{other},{toggle},{other}}, layout={},
            addWidget=function() error("standalone book has no sequel") end,
            reinit=function(self) H.eq(self.layout,nil); self.rebuilt=true end}
    end
    local d = dialog()
    hook(d); hook(d)
    H.eq(#d.buttons,2); H.eq(d.buttons[1][1],other); H.eq(d.buttons[2][1],other); H.eq(d.rebuilt,true)
    values.end_document_auto_mark = nil -- native menu uses nil for off
    Next.install(reader); H.eq(values.end_document_auto_mark,nil)
    d=dialog(); hook(d); H.eq(#d.buttons,3); H.eq(d.rebuilt,nil)
    reader.status:markBook(); H.eq(summary.status,"reading")
end)
H.finish()
