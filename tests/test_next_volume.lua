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
H.finish()
