-- Per-scan primary series index. Never add fields to Bookshelf's shared
-- records, keep covers, or use a spelling heuristic to join real series.
local M = {}
local lower = require("core/orbitui_search").lower

local function clean(value)
    if type(value) == "string" then return value:match("^%s*(.-)%s*$") end
    return type(value) == "number" and tostring(value) or ""
end

local function number(raw)
    if not (raw:match("^%d+$") or raw:match("^%d+%.%d+$")) then return end
    local n = tonumber(raw)
    -- Avoid rounding huge identifiers into duplicate volume numbers.
    if n and n < 9007199254740992 then return n end
end

local function less(a, b)
    if a.number ~= b.number then return (a.number or math.huge) < (b.number or math.huge) end
    return a.filepath < b.filepath
end

-- Only an explicit, isolated volume marker is evidence. Never infer a
-- number from a year, chapter, ISBN, directory or a multi-volume range.
local function volumeHint(path)
    local stem = path:match("([^/]+)%.[^./]+$") or ""
    local s = stem:lower():gsub("volume", "vol"):gsub("volym", "vol")
    local digits, rest = s:match("%f[%a]vol%.?%s*#?%s*(%d+)(.*)$")
    if digits and (rest:match("^%s*$") or rest:find("^%s*[%[(]"))
            and not rest:find("%f[%a]vol") then
        return number(digits)
    end
end

function M.new()
    return { series = {}, files = {}, count = 0, by_name = {} }
end

function M.add(index, path, meta)
    if type(path) ~= "string" or path:sub(1,1) ~= "/" or index.files[path] then return end
    meta = meta or {}
    if meta.is_remote then return end
    local name, author, raw = clean(meta.series_name), clean(meta.author), clean(meta.series_num)
    local book = { filepath = path, title = clean(meta.title), name = name,
        author = author, raw = raw, number = number(raw), hint = volumeHint(path) }
    index.files[path] = book
    index.count = index.count + 1
    if name == "" then return book end
    local authors = index.by_name[name]
    if not authors then authors = {}; index.by_name[name] = authors end
    local key = lower(author)
    local group = authors[key]
    if not group then
        group = { name = name, author = author, sort = lower(name), books = {} }
        authors[key] = group
        index.series[#index.series+1] = group
    end
    group.books[#group.books+1] = book
    return book
end

local function groupLess(a, b)
    if a.sort ~= b.sort then return a.sort < b.sort end
    if a.name ~= b.name then return a.name < b.name end
    return a.author < b.author
end

-- Group by logical volume, but retain every local edition for a box drill.
-- An unread duplicate must not put a completed series back on the shelf.
local function rank(pct, status)
    pct = tonumber(pct) or 0
    if status == "complete" or status == "finished" or pct >= 1 then return 4 end
    if status == "on_hold" or status == "abandoned" or status == "paused" then return 2 end
    if status == "reading" or pct > 0 then return 3 end
    return 1
end

-- Only series with a name participate. An unnumbered member can count toward
-- reading status, but cannot establish a newly acquired volume number.
function M.activity(index, progress, checkpoint)
    checkpoint = checkpoint or function() end
    table.sort(index.series, groupLess)
    for _, group in ipairs(index.series) do
        table.sort(group.books, less)
        local volumes, previous = {}, nil
        for _, book in ipairs(group.books) do
            local score = rank(progress(book.filepath))
            if not previous or not book.number or previous.book.number ~= book.number then
                previous = { book = book, score = score }
                volumes[#volumes+1] = previous
            elseif score > previous.score then
                previous.book, previous.score = book, score
            end
            checkpoint()
        end
        local counts = { 0, 0, 0, 0 }
        for _, v in ipairs(volumes) do counts[v.score] = counts[v.score] + 1 end
        group.volumes = volumes
        group.state = counts[3] > 0 and "reading" or counts[2] > 0 and "paused"
            or counts[1] == 0 and "caught_up" or counts[4] > 0 and "available" or "unstarted"
    end
    return index.series
end

function M.matches(group, mode)
    if not mode or mode == "to_read" then
        return group.state == "reading" or group.state == "available" or group.state == "unstarted"
    end
    return group.state == mode
end

-- A small, deterministic snapshot per screen and library. Use a digest of
-- series + author and the canonical numbers, not paths or file timestamps.
-- Replacing an edition, renaming a file and moving a folder aren't arrivals.
function M.arrivals(groups, previous, include_all, digest, checkpoint)
    local snapshot, files, by_file = {}, {}, {}
    for _, group in ipairs(groups) do
        local key = digest(group.name .. "\0" .. lower(group.author))
        local old = previous and previous[key]
        local numbers = {}
        for _, v in ipairs(group.volumes) do
            local book = v.book
            if book.number then
                local n = tostring(book.number)
                numbers[#numbers+1] = n
                if previous and v.score == 1 and (include_all or group.state ~= "unstarted")
                        and not (old and old[n]) then
                    files[#files+1] = book.filepath
                    by_file[book.filepath] = { book = book, group = group }
                end
            end
            if checkpoint then checkpoint() end
        end
        if #numbers > 0 then snapshot[#snapshot+1] = key .. " " .. table.concat(numbers, ",") .. "\n" end
    end
    return { files = files, by_file = by_file, first = previous == nil, snapshot = table.concat(snapshot) }
end

function M.previous(snapshot)
    if type(snapshot) ~= "string" then return end
    local seen = {}
    for key, numbers in snapshot:gmatch("(%x+) ([^\n]+)\n") do
        local row = {}
        for n in numbers:gmatch("[^,]+") do row[n] = true end
        seen[key] = row
    end
    return seen
end

-- Count ranges, never enumerate all the missing numbers up to a bad index.
-- Specials and fractional extras don't establish the beginning/end of a run.
local function checkGroup(report, group, checkpoint)
    local prior, run
    for _, book in ipairs(group.books) do
        checkpoint()
        local n = book.number
        if not n or (book.hint and book.hint ~= n) then
            table.insert(report.numbering, book)
        end
        if n then
            if run and run.number == n then
                if #run.books == 1 then table.insert(report.duplicates, run) end
                table.insert(run.books, book)
            else
                run = { group = group, number = n, books = { book } }
                if n >= 1 and n == math.floor(n) then
                    if prior and n > prior.number + 1 then
                        table.insert(report.gaps, { group = group, first = prior.number + 1,
                            last = n - 1, books = { prior, book } })
                    end
                    prior = book
                end
            end
        end
    end
end

function M.review(index, links, checkpoint)
    checkpoint = checkpoint or function() end
    local report = { gaps = {}, duplicates = {}, numbering = {}, splits = {},
        standalone = {}, unlinked = links and {} or nil }
    local variants = {}
    table.sort(index.series, groupLess)
    for _, group in ipairs(index.series) do
        checkpoint()
        table.sort(group.books, less)
        checkGroup(report, group, checkpoint)
        -- The shelf may display a colon for an underscore. Keep the actual
        -- values here so the reader can see which spelling needs editing.
        local spelling = group.sort:gsub("[%s%p]+", "")
        if spelling ~= "" then
            local key = lower(group.author) .. "\0" .. spelling
            local names = variants[key]
            if not names then names = {}; variants[key] = names end
            names[#names+1] = group
            if #names == 2 then table.insert(report.splits, names) end
        end
    end
    for path, book in pairs(index.files) do
        checkpoint()
        if book.name == "" then
            -- A standalone title is informational, never a missing volume.
            local list = book.raw == "" and not book.hint and report.standalone or report.numbering
            list[#list+1] = book
        end
        if links and not links[path] and (book.name ~= "" or book.raw ~= "" or book.hint) then
            table.insert(report.unlinked, book)
        end
    end
    local function bySeries(a, b)
        if a.name ~= b.name then return a.name < b.name end
        if a.author ~= b.author then return a.author < b.author end
        return less(a,b)
    end
    table.sort(report.numbering, bySeries)
    table.sort(report.standalone, bySeries)
    if links then table.sort(report.unlinked, bySeries) end
    return report
end

return M
