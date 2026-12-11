-- bookshelf_epub_metadata.lua
-- Small, cached EPUB OPF helpers for metadata that KOReader's
-- BookInfoManager currently flattens away (notably creator roles,
-- illustrators, and EPUB 3 title refinements such as subtitles).

local EpubMetadata = {}

local function _shellQuote(s)
    return "'" .. tostring(s or ""):gsub("'", "'\\''") .. "'"
end

local function _xmlDecode(s)
    if not s then return "" end
    return (s:gsub("&lt;", "<")
             :gsub("&gt;", ">")
             :gsub("&quot;", "\"")
             :gsub("&apos;", "'")
             :gsub("&amp;", "&"))
end

local function _trim(s)
    return tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function _cleanText(s)
    s = _xmlDecode(tostring(s or ""):gsub("<[^>]+>", ""))
    s = s:gsub("%s+", " ")
    return _trim(s)
end

local function _attr(attrs, name)
    if type(attrs) ~= "string" then return nil end
    local pattern_dq = name .. '%s*=%s*"([^"]+)"'
    local pattern_sq = name .. "%s*=%s*'([^']+)'"
    return attrs:match(pattern_dq) or attrs:match(pattern_sq)
end

local function _normaliseRole(role)
    role = _trim(_xmlDecode(role or "")):lower()
    role = role:gsub("^marc:relators:", "")
               :gsub("^marc:relators#", "")
               :gsub("^http://id%.loc%.gov/vocabulary/relators/", "")
    return role
end

local function _isAuthorRole(role)
    role = _normaliseRole(role)
    return role == "aut" or role == "author"
end

local function _copyList(list)
    if type(list) ~= "table" then return nil end
    local out = {}
    for i, v in ipairs(list) do out[i] = v end
    return out
end

function EpubMetadata.extractAuthorCreatorsFromOpf(opf)
    if type(opf) ~= "string" or opf == "" then return nil end

    -- EPUB 3 commonly stores roles as:
    --   <dc:creator id="creator01">Name</dc:creator>
    --   <meta refines="#creator01" property="role">aut</meta>
    local refined_roles = {}
    -- Require whitespace after the tag name so the outer <metadata> element
    -- cannot be mistaken for a <meta> element.
    for attrs, value in opf:gmatch(
            "<%s*[%w_%-:]-meta%s+([^>]*)>(.-)</%s*[%w_%-:]-meta%s*>") do
        local property = (_attr(attrs, "property") or ""):lower()
        local refines = _attr(attrs, "refines")
        if property == "role" and refines then
            local id = refines:gsub("^#", "")
            refined_roles[id] = _normaliseRole(value)
        end
    end

    local authors, seen = {}, {}
    local function add(name)
        name = _cleanText(name)
        if name ~= "" and not seen[name] then
            seen[name] = true
            authors[#authors + 1] = name
        end
    end

    for attrs, value in opf:gmatch("<%s*[%w_%-:]*creator([^>]*)>(.-)</%s*[%w_%-:]*creator%s*>") do
        local role = _attr(attrs, "opf:role") or _attr(attrs, "role")
        local id = _attr(attrs, "id")
        if (not role or role == "") and id then
            role = refined_roles[id]
        end
        if _isAuthorRole(role) then
            add(value)
        end
    end

    return #authors > 0 and authors or nil
end

-- EPUB 3 represents a subtitle as another dc:title whose id is refined by a
-- title-type meta entry. BookOrbit writes this standards-based form:
--
--   <dc:title id="t-sub">The Strength of the Hashira</dc:title>
--   <meta refines="#t-sub" property="title-type">subtitle</meta>
--
-- KOReader's BookInfoManager currently keeps only the main title, so retain
-- the refinement here. The BookOrbit custom meta fallback supports files
-- written by older/intermediate versions without guessing that an arbitrary
-- second, untyped dc:title is a subtitle.
function EpubMetadata.extractSubtitleFromOpf(opf)
    if type(opf) ~= "string" or opf == "" then return nil end

    local subtitle_ids = {}
    local property_subtitle
    for attrs, value in opf:gmatch(
            "<%s*[%w_%-:]-meta%s+([^>]*)>(.-)</%s*[%w_%-:]-meta%s*>") do
        local property = (_attr(attrs, "property") or ""):lower()
        local refines = _attr(attrs, "refines")
        local cleaned = _cleanText(value)
        if property == "title-type" and refines and cleaned:lower() == "subtitle" then
            subtitle_ids[refines:gsub("^#", "")] = true
        elseif property == "bookorbit:subtitle" and cleaned ~= "" then
            property_subtitle = cleaned
        end
    end

    for attrs, value in opf:gmatch("<%s*[%w_%-:]*title([^>]*)>(.-)</%s*[%w_%-:]*title%s*>") do
        local id = _attr(attrs, "id")
        if id and subtitle_ids[id] then
            local subtitle = _cleanText(value)
            if subtitle ~= "" then return subtitle end
        end
    end

    if property_subtitle then return property_subtitle end

    for attrs in opf:gmatch("<%s*[%w_%-:]-meta%s+([^>]*)/?>") do
        local name = (_attr(attrs, "name") or ""):lower()
        if name == "bookorbit:subtitle" then
            local subtitle = _cleanText(_attr(attrs, "content"))
            if subtitle ~= "" then return subtitle end
        end
    end
    return nil
end

-- BookOrbit writes custom contributor metadata as property meta elements.
-- Prefer those explicit fields, then fall back to standard EPUB contributor
-- roles so files produced by other metadata editors work too.
local function _extractContributorFromOpf(opf, custom_property, accepted_roles)
    if type(opf) ~= "string" or opf == "" then return nil end

    local refined_roles = {}
    for attrs, value in opf:gmatch(
            "<%s*[%w_%-:]-meta%s+([^>]*)>(.-)</%s*[%w_%-:]-meta%s*>") do
        local property = (_attr(attrs, "property") or ""):lower()
        local cleaned = _cleanText(value)
        if property == custom_property and cleaned ~= "" then
            return cleaned
        end
        local refines = _attr(attrs, "refines")
        if property == "role" and refines then
            refined_roles[refines:gsub("^#", "")] = _normaliseRole(value)
        end
    end

    -- Also accept the legacy name/content spelling if BookOrbit or another
    -- editor serialises custom fields as an EPUB 2-style self-closing meta.
    for attrs in opf:gmatch("<%s*[%w_%-:]-meta%s+([^>]*)/?>") do
        local name = (_attr(attrs, "name") or ""):lower()
        if name == custom_property then
            local contributor = _cleanText(_attr(attrs, "content"))
            if contributor ~= "" then return contributor end
        end
    end

    local function fromElements(element)
        local pattern = "<%s*[%w_%-:]*" .. element
            .. "([^>]*)>(.-)</%s*[%w_%-:]*" .. element .. "%s*>"
        for attrs, value in opf:gmatch(pattern) do
            local role = _attr(attrs, "opf:role") or _attr(attrs, "role")
            local id = _attr(attrs, "id")
            if (not role or role == "") and id then role = refined_roles[id] end
            role = _normaliseRole(role)
            if accepted_roles[role] then
                local contributor = _cleanText(value)
                if contributor ~= "" then return contributor end
            end
        end
    end

    return fromElements("contributor") or fromElements("creator")
end

function EpubMetadata.extractIllustratorFromOpf(opf)
    return _extractContributorFromOpf(opf, "bookorbit:custom:illustrator", {
        ill = true, illustrator = true,
    })
end

function EpubMetadata.extractTranslatorFromOpf(opf)
    return _extractContributorFromOpf(opf, "bookorbit:custom:translator", {
        trl = true, translator = true,
    })
end

-- KOReader's BookInfoManager understands the older Calibre series fields, but
-- some BookOrbit exports contain only EPUB 3 collection refinements:
--
--   <meta id="s1" property="belongs-to-collection">Series name</meta>
--   <meta refines="#s1" property="collection-type">series</meta>
--   <meta refines="#s1" property="group-position">27</meta>
--
-- Keep the collection id association intact so an unrelated collection or
-- anthology is never mistaken for the book's numbered series.
function EpubMetadata.extractSeriesFromOpf(opf)
    if type(opf) ~= "string" or opf == "" then return nil end

    local collections, collection_order, collection_types, positions = {}, {}, {}, {}
    for attrs, value in opf:gmatch(
            "<%s*[%w_%-:]-meta%s+([^>]*)>(.-)</%s*[%w_%-:]-meta%s*>") do
        local property = (_attr(attrs, "property") or ""):lower()
        local refines = _attr(attrs, "refines")
        local id = _attr(attrs, "id")
        local cleaned = _cleanText(value)
        if property == "belongs-to-collection" and id and cleaned ~= "" then
            if not collections[id] then collection_order[#collection_order + 1] = id end
            collections[id] = cleaned
        elseif refines then
            local target = refines:gsub("^#", "")
            if property == "collection-type" then
                collection_types[target] = cleaned:lower()
            elseif property == "group-position" and cleaned ~= "" then
                positions[target] = cleaned
            end
        end
    end

    for _, id in ipairs(collection_order) do
        if collection_types[id] == "series" then
            return collections[id], positions[id]
        end
    end

    -- EPUB 2 / Calibre compatibility. Attribute order is deliberately ignored.
    local calibre_name, calibre_index
    for attrs in opf:gmatch("<%s*[%w_%-:]-meta%s+([^>]*)/?>") do
        local name = (_attr(attrs, "name") or ""):lower()
        if name == "calibre:series" then
            local value = _cleanText(_attr(attrs, "content"))
            if value ~= "" then calibre_name = value end
        elseif name == "calibre:series_index" then
            local value = _cleanText(_attr(attrs, "content"))
            if value ~= "" then calibre_index = value end
        end
    end
    return calibre_name, calibre_index
end

local function _readCommand(cmd, max_bytes)
    local ok, fh = pcall(io.popen, cmd, "r")
    if not ok or not fh then return nil end
    local chunks, total = {}, 0
    for line in fh:lines() do
        total = total + #line
        if max_bytes and total > max_bytes then fh:close(); return nil end
        chunks[#chunks + 1] = line
    end
    fh:close()
    return #chunks > 0 and table.concat(chunks, "\n") or nil
end

local CONTAINER, CONTAINER_MAX, OPF_MAX = "META-INF/container.xml", 128 * 1024, 1024 * 1024
local function declaredPath(container)
    if not container then return end
    local path = container:match('<%s*rootfile[^>]-full%-path%s*=%s*"([^"]+)"')
              or container:match("<%s*rootfile[^>]-full%-path%s*=%s*'([^']+)'")
    if path and path ~= "" then return _xmlDecode(path) end
end

-- Read both members through one archive handle. Most EPUBs put the container
-- first, so stop at the declared package rather than listing every page.
local function archiveOpf(reader, filepath)
    if not reader:open(filepath) then return end
    local function read(entry, limit)
        local size = tonumber(entry.size)
        if entry.mode ~= "file" or not size or size <= 0 or size > limit then return end
        local data = reader:extractToMemory(entry.path)
        if data and #data == size then return data end
    end
    local wanted, first, count = nil, nil, 0
    for entry in reader:iterate() do
        count = count + 1
        if count > 20000 then return end
        if entry.path == CONTAINER then
            wanted = declaredPath(read(entry, CONTAINER_MAX))
        elseif not first and entry.path:sub(-4):lower() == ".opf" then
            first = entry
        end
        -- Reader:seek also handles packages placed before container.xml.
        if wanted and reader.entries[wanted] then return read(reader.entries[wanted], OPF_MAX) end
    end
    if reader.err then return end
    if wanted then
        local decoded = wanted:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
        first = reader.entries[decoded]
    end
    if first then return read(first, OPF_MAX) end
end

local function _readOpfPath(filepath)
    local path = declaredPath(_readCommand(
        "unzip -p " .. _shellQuote(filepath) .. " META-INF/container.xml 2>/dev/null",
        CONTAINER_MAX))
    if path then return path end

    local listing = _readCommand(
        "unzip -lqq " .. _shellQuote(filepath) .. " '*.opf' 2>/dev/null",
        256 * 1024)
    if not listing then return nil end
    for line in listing:gmatch("[^\n]+") do
        local path = line:match("%s+%d+%s+%S+%s+%S+%s+(.+%.opf)$")
                  or line:match("([^%s].-%.opf)$")
        if path then return path end
    end
    return nil
end

local function _readOpfFromEpub(filepath)
    local available, archiver = pcall(require, "ffi/archiver")
    if available and archiver.Reader and archiver.Reader.extractToMemory then
        local reader = archiver.Reader:new()
        local ok, opf = pcall(archiveOpf, reader, filepath)
        pcall(reader.close, reader)
        if ok then return opf end
    end
    -- Compatibility path for older runtimes without the native reader.
    local opf_path = _readOpfPath(filepath)
    if not opf_path then return nil end
    return _readCommand(
        "unzip -p " .. _shellQuote(filepath) .. " " .. _shellQuote(opf_path) .. " 2>/dev/null",
        OPF_MAX)
end

local _cache = {}
local _disk = require("lib/bookshelf_keyed_cache").new("epub_metadata", 1)

local function _statKey(filepath)
    local ok, lfs = pcall(require, "libs/libkoreader-lfs")
    if not ok or not lfs then return nil end
    local attr = lfs.attributes(filepath)
    if type(attr) == "table" then
        if attr.modification and attr.size then
            return tostring(attr.modification) .. ":" .. tostring(attr.size)
        end
        return nil
    end
    local mtime = lfs.attributes(filepath, "modification")
    local size = lfs.attributes(filepath, "size")
    if mtime and size then return tostring(mtime) .. ":" .. tostring(size) end
end

local fields = { "subtitle", "illustrator", "translator", "series_name", "series_num" }
local function validEntry(entry, stat_key)
    if type(entry) ~= "table" or entry.stat_key ~= stat_key or entry.parsed ~= true then
        return false
    end
    local bytes = #stat_key
    for _, field in ipairs(fields) do
        if entry[field] ~= nil then
            if type(entry[field]) ~= "string" then return false end
            bytes = bytes + #entry[field]
        end
    end
    if entry.authors ~= nil then
        if type(entry.authors) ~= "table" then return false end
        for _, author in pairs(entry.authors) do
            if type(author) ~= "string" then return false end
            bytes = bytes + #author + 8
        end
    end
    return true, bytes
end

-- A numbered shelf may otherwise open thousands of tiny cache files after
-- every restart. Keep one disposable, bounded copy in the same versioned
-- store. The per-book entry still works alone, including after a failed save.
-- Delay the bulk read until a real scan and never store a failed extraction.
local SNAPSHOT, MIN_SCAN, MAX_BOOKS = "orbitui-epub-scan-v1", 16, 4096
local batch, misses, pending = nil, 0, false

local function snapshotEntry(fp, stamp)
    if not batch then
        misses = misses + 1
        if misses < MIN_SCAN then return end
        batch = _disk.read(SNAPSHOT) or {}
    end
    local entry = batch[fp]
    if validEntry(entry, stamp) then return entry end
end

local function saveScanLater()
    local ui = package.loaded["ui/uimanager"]
    if not batch or pending or not (ui and ui.scheduleIn) then return end
    pending = true
    local current = batch
    ui:scheduleIn(1, function()
        if current ~= batch then return end -- cleared while pending
        pending = false
        local reader = package.loaded["apps/reader/readerui"]
        if reader and reader.instance then return end
        local snapshot, count, budget = {}, 0, 2 * 1024 * 1024 -- text bytes
        -- Prefer books actually used this session, then retain other shelves.
        for _, entries in ipairs({ _cache, batch }) do
            for fp, entry in pairs(entries) do
                if count >= MAX_BOOKS then break end
                if not snapshot[fp] and type(fp) == "string" and type(entry) == "table"
                        and type(entry.stat_key) == "string" then
                    local valid, bytes = validEntry(entry, entry.stat_key)
                    if valid and #fp + bytes <= budget then
                        budget = budget - #fp - bytes
                        snapshot[fp], count = entry, count + 1
                    end
                end
            end
        end
        _disk.write(SNAPSHOT, snapshot)
        batch = snapshot
    end)
end

local function _metadataForFile(filepath)
    local stat_key = _statKey(filepath)
    local cached = _cache[filepath]
    if cached and cached.stat_key == stat_key
            and (cached.parsed or os.time() < (cached.retry_after or 0)) then return cached end
    if stat_key then
        local hit = snapshotEntry(filepath, stat_key)
        if hit then
            _cache[filepath] = hit
            return hit
        end
        local saved = _disk.read(filepath)
        if validEntry(saved, stat_key) then
            _cache[filepath] = saved
            saveScanLater()
            return saved
        end
    end

    local entry = { stat_key = stat_key }
    local ok, opf = pcall(_readOpfFromEpub, filepath)
    if ok and opf then
        entry.authors = EpubMetadata.extractAuthorCreatorsFromOpf(opf)
        entry.subtitle = EpubMetadata.extractSubtitleFromOpf(opf)
        entry.illustrator = EpubMetadata.extractIllustratorFromOpf(opf)
        entry.translator = EpubMetadata.extractTranslatorFromOpf(opf)
        entry.series_name, entry.series_num = EpubMetadata.extractSeriesFromOpf(opf)
        entry.parsed = true
        if stat_key then
            if _statKey(filepath) ~= stat_key then return entry end
            _disk.write(filepath, entry)
            saveScanLater()
        end
    else
        -- Missing files or a transient unzip failure must not become a
        -- persistent negative cache entry.
        entry.retry_after = os.time() + 60
    end
    _cache[filepath] = entry
    return entry
end

local function isEpub(filepath)
    return type(filepath) == "string" and filepath:sub(-5):lower() == ".epub"
end

function EpubMetadata.authorCreatorsForFile(filepath)
    if not isEpub(filepath) then
        return nil
    end

    return _copyList(_metadataForFile(filepath).authors)
end

function EpubMetadata.subtitleForFile(filepath)
    if not isEpub(filepath) then
        return nil
    end
    return _metadataForFile(filepath).subtitle
end

function EpubMetadata.illustratorForFile(filepath)
    if not isEpub(filepath) then
        return nil
    end
    return _metadataForFile(filepath).illustrator
end

function EpubMetadata.translatorForFile(filepath)
    if not isEpub(filepath) then
        return nil
    end
    return _metadataForFile(filepath).translator
end

function EpubMetadata.seriesForFile(filepath)
    if not isEpub(filepath) then
        return nil
    end
    local metadata = _metadataForFile(filepath)
    return metadata.series_name, metadata.series_num
end

function EpubMetadata.invalidate(filepath)
    if filepath then
        _cache[filepath] = nil
        _disk.remove(filepath)
        if batch then batch[filepath] = nil end
        _disk.remove(SNAPSHOT)
    else
        batch, misses, pending = nil, 0, false
        _cache = {}
        _disk.clear()
    end
end

return EpubMetadata
