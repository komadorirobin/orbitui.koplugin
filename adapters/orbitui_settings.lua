-- Task-oriented settings shell. Search uses static bilingual descriptors, never
-- values/credentials or eagerly built provider/native menus. Original callbacks
-- and stores remain the only preference writers.
local M = {}
local _ = require("core/orbitui_i18n")
local Context = require("core/orbitui_context")
local settings_request = 0
local start_ref = setmetatable({}, { __mode = "v" })
local function beginRequest()
    settings_request = settings_request + 1
    local old = start_ref.current
    start_ref.current = nil
    if old and not old._orbitui_closed then require("ui/uimanager"):close(old) end
end
-- BEGIN GENERATED SETTINGS SEARCH TERMS
local native_terms = {
    bookshelf_advanced = {
        "+ Add new shelf",
        "Accept",
        "Add a line",
        "Add a line (maximum reached)",
        "Adjust shelf/top panel size",
        "Advanced",
        "Alignment",
        "Apply",
        "Author",
        "Behavior",
        "Bookshelf guide",
        "Browse and install theme packs…",
        "Cancel",
        "Center",
        "Check for updates",
        "Collections",
        "Cover display",
        "Cover search sources",
        "Covers and ornaments contrast boost",
        "Covers and spine shelves",
        "Covers only",
        "Custom branch",
        "Default",
        "Delete",
        "Description search sources",
        "Detect manga",
        "Developer updates",
        "Done",
        "Download the user guide from its website and read it on this device, with no connection needed.",
        "Edge: bottom",
        "Edge: top",
        "Edit top panel content",
        "Find author images online…",
        "Flexible shelf widths",
        "Folder",
        "Follow KOReader",
        "Font size",
        "Full-screen button",
        "Genres",
        "Genres from calibre only",
        "Hardcover",
        "How many rows of tag pills the top panel shows before the rest collapse into a tappable +N button.",
        "Image contrast",
        "In the start menu",
        "In the top panel",
        "Installed: v",
        "Launcher buttons",
        "Left",
        "Library & search",
        "List view",
        "MangaDex",
        "Master branch",
        "Maximum tag rows",
        "Minimum start menu width",
        "Minimum start menu width: default",
        "Modules",
        "Move down",
        "Move up",
        "New shelf",
        "Notify on wake when update available",
        "Off",
        "On the shelf",
        "Online tools",
        "Pack editor…",
        "Pagination footer bottom margin",
        "Pagination footer top margin",
        "Performance tweaks",
        "Read calibre metadata.calibre",
        "Reinstall selected channel",
        "Reset",
        "Reset shelf menu to defaults",
        "Reset to latest stable release",
        "Reset top panel content to defaults",
        "Right",
        "Rounded corners",
        "Rows, columns and view are set per shelf:",
        "Series",
        "Set",
        "Show Hardcover rating when a book has one",
        "Show on covers",
        "Show on spine shelves",
        "Show tags line",
        "Show your stars on all books",
        "Show your stars on rated and finished books",
        "Show your stars on rated books only",
        "Side: left",
        "Side: right",
        "Spine shelves only",
        "Stable release",
        "Start menu",
        "Tags font size",
        "Tap a line for its options, long-press to turn it on or off.",
        "Tap a shelf to edit it. Long-press to show or hide it.",
        "Tap a star to rate",
        "Test branch",
        "Text size",
        "Update available",
        "Update channel",
        "Uppercase labels",
        "View changelog",
        "Wallpaper brightness",
        "Wallpaper contrast",
        "Where a book's Search online looks for a description. With every source off, Search online is greyed out.",
        "Where a book's Search online looks for covers. With every source off, Search online is greyed out.",
        "While reading",
        "long-press a shelf, then open View mode.",
        "never",
    },
    bookshelf_text = {
        "...",
        "Apply",
        "Cancel",
        "Cover badge size",
        "Cover badges",
        "Cover captions",
        "Cover captions font scale",
        "Default",
        "List text",
        "Modal tab label font scale",
        "Modal tabs",
        "Modules",
        "Pagination bottom margin",
        "Pagination footer",
        "Pagination footer font scale",
        "Pagination top margin",
        "Shelf menu",
        "Shelf menu font scale",
        "Spine text",
        "Spine text size",
        "Stack & folder label scale",
        "Stack & folder labels",
        "Start menu",
        "Start menu font scale",
        "Text size",
        "Top panel",
        "Top panel font scale",
    },
    covers = {
        "(default)",
        "All stacks",
        "Always",
        "Author",
        "Bookmark style",
        "Both",
        "Both, for books you are reading or have on hold; the pages alone for the rest.",
        "Completed book badge",
        "Count: printed pages first",
        "Count: your reading settings",
        "Cover captions",
        "Cover opening effect",
        "Custom",
        "Custom…",
        "Extract page counts…",
        "Fade finished books",
        "Faded cover",
        "Find page counts for books that do not have one yet.",
        "Finished / Total",
        "Folders only",
        "Groups only",
        "Heart (favorite)",
        "How far through you are, for books you are reading or have on hold. Other books show no badge.",
        "How folders and stacks are drawn on any shelf that has not chosen its own. Long-press a shelf to override it there.",
        "Never",
        "No cover drop shadow",
        "None",
        "Number only",
        "Off",
        "On spine shelves, books facing out show their series number in the corner, as covers do. The spines keep theirs at the foot.",
        "On-hold display",
        "Page badge",
        "Pages",
        "Pause badge",
        "Pause badge + faded cover",
        "Percent read",
        "Percent read and pages",
        "Progress bars",
        "Reading bookmarks",
        "Series",
        "Show \"220\" rather than \"220 p\".",
        "Show author below series",
        "Show count on series boxes",
        "Show on books facing out",
        "Show series #",
        "Small tick box",
        "Square cover corners",
        "Stack count badge",
        "Stack count format",
        "Star (favorite)",
        "Stars (rating)",
        "Tallest cover shape",
        "The author's name under each series stack. Folder title styles that print the series name below the tile keep that line for the name.",
        "Title",
        "Total",
        "True cover aspect ratio",
        "Within series folder",
    },
    hardcover = {
        "API key",
        "Auto-link all books",
        "Auto-link editions",
        "Auto-link report",
        "Best guess (title & author)",
        "Cached Hardcover ratings: unavailable",
        "Cancel",
        "Clear cache (keeps links)",
        "Download covers from Hardcover",
        "Exact match (ISBN / Hardcover id)",
        "Fetch ratings and review counts for linked books in the background. Open Hardcover activity to follow or stop the update.",
        "Hardcover activity",
        "Hardcover cache cleared",
        "Hardcover genres used",
        "Hardcover's request limit was reached. Try again later to continue linking.",
        "How many of a book's Hardcover genres to use for tag pills and the genre shelves/stacks.",
        "Manage Hardcover data",
        "No books to scan.",
        "No unlinked books to auto-link.",
        "Not connected to Hardcover",
        "Re-scan all books with edition IDs",
        "Refresh linked book details",
        "Refresh ratings only",
        "Remove all",
        "Remove all Hardcover data",
        "Remove all downloaded Hardcover covers?\n\nEach book's original cover is restored; links, descriptions and ratings are kept.",
        "Remove covers",
        "Remove downloaded covers",
        "Set",
        "Show Hardcover ratings",
        "Stopped after three books in a row could not be looked up. Check the connection and run it again.",
        "Use Hardcover metadata",
        "Use Hardcover rating if no user rating",
        "not signed in",
        "signed in, no API key",
    },
    maintenance = {
        "\"Latest\" folder walk depth",
        "(none)",
        "Author name formatting",
        "Auto",
        "Bottom to top",
        "Bulk selection mode",
        "Choose image library folder",
        "Create, rename, reorder and delete collections. Also reachable from collection shelves and stacks.",
        "Extract page counts…",
        "First Last",
        "Hide single-book series and genres",
        "How deep to scan your library folder for newly-added books. Higher values take longer on a cold start.",
        "Ignore The, A, An when sorting",
        "Image library",
        "Include folder names in search results",
        "Include genres and tags in search results",
        "Last, First",
        "Manage collections…",
        "Nested series",
        "Off",
        "Scan all library metadata",
        "Series.Sub series",
        "Series: Sub series",
        "Show each book in one group only",
        "Sort Chinese text by pinyin",
        "Spine text direction",
        "Split at a dot",
        "Split at a dot or colon",
        "Top to bottom",
    },
    panel = {
        "All",
        "Author",
        "Authors",
        "Book",
        "Bookshelf tokens",
        "Cancel",
        "Close",
        "Default",
        "Description",
        "Device",
        "Disabled",
        "Enabled",
        "Help",
        "Insert token",
        "Logic",
        "Metadata",
        "Module font scale",
        "Progress",
        "Rating (interactive)",
        "Save",
        "Search tokens…",
        "Size",
        "Star size",
        "Status line",
        "Style",
        "Subtitle",
        "Tags (interactive)",
        "Time",
        "Title",
    },
    reader = {
        "Adds the Bookshelf menu button to the reader. Takes effect the next time you open a book.",
        "Adds the modules button to the reader, in the corner opposite the menu button. Takes effect the next time you open a book.",
        "Bookshelf gestures",
        "Closing book notification",
        "Currently reading",
        "Double tap to open books",
        "Fast",
        "Footer bar",
        "Full screen animation",
        "Hide",
        "Invisible buttons",
        "Launcher button position and size",
        "Modules",
        "Normal",
        "Off",
        "Open with a double tap",
        "Open with a single tap",
        "Page turn animation",
        "Show",
        "Show menu button",
        "Show modules button",
        "Show status line",
        "Show the book's details",
        "Smooth",
        "Start menu animation",
        "Tap a book in full screen shelves",
        "The bar along the bottom of the shelf, with the menu button and the page arrows.",
        "The bar with the menu button and the page arrows.",
        "Top panel starts with",
        "Use the screen's own sweep",
    },
    safety = {
        "Android safe mode",
        "Auto",
        "Auto (follow KOReader's refresh rate)",
        "Clear cover cache",
        "Close books in the background",
        "Color panel dithering",
        "Cover cache",
        "Cover cache budget",
        "Cover cache cleared",
        "Disable spine mode shadows",
        "Ghostbusters",
        "MB",
        "Off",
        "Plank designs: none in use",
        "Pre-warm shelf cache",
        "Preload Bookshelf while reading (experimental)",
        "Show preload indicator while reading",
    },
    themes = {
        "Auto",
        "Auto (follow night mode)",
        "Background",
        "Badge colors",
        "Black",
        "Blur wallpaper behind panels",
        "Bookmark color",
        "Border color",
        "Choose wallpaper folder",
        "Color behind wallpaper",
        "Color of the ring drawn around the selected book or the one you are currently reading. Default black.",
        "Colors",
        "Cover shadow color",
        "Dark",
        "Dark gray",
        "Default",
        "Favorite heart color",
        "Favorite star color",
        "Finished bookmark color",
        "First, so you see them",
        "Folder",
        "Folder label colors",
        "Gray",
        "Heavy",
        "Invert wallpaper when dark",
        "Last, so your shelf stays put",
        "Light",
        "Light gray",
        "Low",
        "Moderate",
        "Module background",
        "Module border",
        "None",
        "Other shelves: all default",
        "Panel behind Covers shelves",
        "Panel colors",
        "Progress bar",
        "Progress bar track",
        "Rating stars",
        "Remove the backgrounds behind text below covers and the pagination bar. The book information panel and chip bar keep their panel shading.",
        "Reset to default colors",
        "Same as wallpaper",
        "Selected shelf colors",
        "Selection outline color",
        "Shelf",
        "Shelf menu background",
        "Shelf plank color",
        "Solid",
        "Text",
        "Text ink",
        "The frame around covers and the border of badges. Default black.",
        "The page-count badge on a cover: its background and its text. Long-press to clear.",
        "The plank the Spines style stands its books on: a plain color, the built-in oak, or a plank from an ornament pack.",
        "The rating stars in the top panel and in list rows. Left unset they follow the text color. Long-press to clear.",
        "The thin line around each module card. Left unset it follows the text color. Long-press to clear.",
        "Transparent",
        "Transparent book titles and page indicator",
        "White",
        "color",
        "first",
        "last",
    },
}
-- END GENERATED SETTINGS SEARCH TERMS
local nodes = {
    { "home", "Home", nil, "home", "homescreen hemskärm startsida simpleui" },
    { "home_layout", "Layout & modules", "home", "home", "layout moduler widgets bento kolumner columns pages sidor", screen = "pages" },
    { "home_screens", "Custom screens", "home", "screens", "egna anpassade skärmar screens", screen = "custom_screens" },
    { "home_dashboard", "Reading dashboard", "home", "screens", "läsöversikt statistik mål goals kortfärger accenter tonade färg card colours colors accents tinted moduler plugins silverfish traca genvägar shortcuts lägg till add module" },
    { "home_shelves", "Library shelves on Home", "home", "home", "bokhyllor carousel karusell bokrad book row" },
    { "home_options", "Wallpaper, presets & behaviour", "home", "home", "bakgrund wallpaper förinställningar beteende fast book closing", screen = "home_screen_settings" },
    { "home_critter", "Tiny Critter", "home", "screens", "kompis följeslagare companion", screen = "critter_settings" },
    { "bookshelf", "Library", nil, "mixed", "bookshelf bibliotek böcker books manga prosa" },
    { "libraries", "Libraries & shelves", "bookshelf", "mixed", "biblioteksavdelningar profiler profiles mappar folders chip chips filters filter sortering sorting ordna bibliotek order libraries ordna chip order chips placera före place before källa source seriekontroll series check saknade volymer missing volumes dubbletter duplicates smart mangahylla smart manga shelf seriefilter" },
    { "book_search", "Search books", "bookshelf", "mixed", "böcker boksökning books library search stavfel typo accent diakritiska" },
    { "tag_index", "Tags and indexing", "bookshelf", "bookshelf", "taggar tags epub indexera indexering indexing omläsning reread uppdatera pause pausa fortsätt resume" },
    { "book_overview", "Book information page", "bookshelf", "navigation", "bokinfo bokinformation boksida luftig klassisk flikar airy classic tabs overview layout" },
    { "panel", "Book panel at the top", "bookshelf", "bookshelf", "toppanel hero bokinformation baksidestext tags interactive" },
    { "covers", "Covers & book information", "bookshelf", "bookshelf", "omslag upplösning resolution metadata indexering indexing" },
    { "themes", "Themes, backgrounds & ornaments", "bookshelf", "theme", "tema färger colors bakgrund wallpaper plank hyllplan dekorationer Bakgrund bakom mapptext Folder overlay background" },
    { "preset", "Shelf preset", "bookshelf", "bookshelf", "classic klassisk minimal bokboxar series boxes kanzenban" },
    { "shelf_size", "Shelf size & top panel", "bookshelf", "bookshelf", "hyllstorlek rader kolumner rows columns layout hero storlek" },
    { "bookshelf_text", "Fonts & text size", "bookshelf", "bookshelf", "typsnitt teckenstorlek font size text" },
    { "bookshelf_advanced", "Advanced library settings", "bookshelf", "mixed", "listvy list view micromodules mikromoduler beteende behavior start menu sökning search" },
    { "navigation", "Dock & interface", nil, "navigation", "navigation navigationsrad bottenmeny knappar buttons dock navbar bars pagination" },
    { "dock", "Edit dock", "navigation", "navigation", "docka genvägar shortcuts add remove replace reorder lägga till ta bort ersätt ordna show hide dock in bookshelf visa dölj dockan i bookshelf show dock in bookorbit visa dockan i bookorbit" },
    { "bookshelf_navigation", "Library shortcut", "navigation", "navigation", "bookshelf navigationsrad mål profile profil prose comics manga" },
    { "bars", "Bars, buttons & start view", "navigation", "screens", "status titelrad title navigation pagination startvy", screen = "bars_settings" },
    { "quick_controls", "Quick controls", "navigation", "navigation", "snabbkontroller ljus belysning färgtemperatur warmth wifi wi-fi batteri klocka statusfält toppmenyn status light battery clock top menu" },
    { "interface", "Icons, fonts & shared appearance", "navigation", "screens", "ikoner icon font färger colors stil style", screen = "style_settings" },
    { "file_browser", "File browser appearance", "navigation", "file_browser", "filhanteraren mappar mosaik file manager browser mosaic", screen = "library_settings" },
    { "quick_actions", "Custom quick actions", "navigation", "screens", "snabbåtgärder gester gestures shortcuts", screen = "quick_actions_settings" },
    { "reader", "Opening books & returning", "navigation", "bookshelf", "läsare reader bokstängning close return återgång hot park" },
    { "reader_menu", "Reader menu: fast return to Library", "reader", "navigation", "arkivskåp arkivknapp snabbstängning stäng boken file browser cabinet close button reader menu fast return" },
    { "integrations", "Integrations", nil, "integrations", "bookorbit hardcover myanimelist mal synk sync kopplingar" },
    { "reader_panel", "Reader panel & X-Ray", "integrations", "integrations", "läsarpanel bottenpanel bottenmeny läsinställningar marginaler bottom menu reading settings margins xray x-ray koassistant ai automatiskt automatic plugin fingertips textmarkering handtag handles selection" },
    { "highlight_menu", "Customize text selection menu", "reader_panel", "system", "markera markeringsmeny textmarkering ordval ordbok dictionary highlight translate översätt fler copy" },
    { "bookorbit", "BookOrbit", "integrations", "integrations", "vill läsa want to read lokalt local taggar tags ångra öppning undo opening hardcover server api patch sync synk achievements prestationer API-nyckel" },
    { "connections", "Connections & help", "integrations", "integrations", "bookorbit myanimelist mal anslutningar credentials" },
    { "hardcover", "Hardcover book information", "integrations", "bookshelf", "hardcover enrichment berikning api betyg rating omslag" },
    { "addons", "Ornament add-ons", "integrations", "bookshelf", "ornament tillägg packs paket download hämta" },
    { "system", "System & maintenance", nil, "system", "system underhåll uppdatering update backup återställning restore felsökning diagnostics" },
    { "updates", "Update OrbitUI", "system", "system", "uppdatera update version rollback återställ tidigare" },
    { "maintenance", "Covers, metadata & troubleshooting", "system", "bookshelf", "saknade suddiga omslag cache index scan extrahera metadata felsökning" },
    { "safety", "Android safety & advanced cache settings", "performance", "bookshelf", "android safe mode säkerhetsläge prestanda performance mutex crash krasch cache" },
    { "performance", "Speed, memory & diagnostics", "system", "system", "snabbhetsläge snabb prestanda minne adaptiv responsive adaptive benchmark diagnostik rapport mätning measurement memory latency" },
    { "quick_start", "Home, Library & dock guide", "system", "system", "introduktion guide komma igång hem simpleui bookshelf bibliotek profil chip navigation" },
    { "setup", "Setup guide", "system", "system", "startguide inställningar setup startvy" },
    { "recovery", "Backup & recovery information", "system", "system", "säkerhetskopia återställning backup restore settings" },
    { "backup", "Export & restore settings", "system", "system", "exportera importera backup restore säkerhetskopiera återställning" },
    { "about", "About OrbitUI", "system", "system", "om version attribution credits bookorbit license terms licens villkor" },
}
local by_id = {}
for _i, n in ipairs(nodes) do
    n.id, n.label, n.parent, n.scope, n.aliases = n[1], n[2], n[3], n[4], n[5]
    by_id[n.id] = n
end
local regions = {
    { "title", "Show title" }, { "subtitle", "Show subtitle" },
    { "author", "Show author" }, { "description", "Show description" },
    { "rating", "Show rating" }, { "metadata", "Show extra book information" },
    { "progress", "Show reading progress" }, { "tags", "Show labels" },
}
local categories = {
    { "show_genres", "Show genres", "genre genrer genres tags facklitteratur fiction" },
    { "show_series", "Show series labels", "serie series tags" },
    { "show_author", "Show author labels", "författare author tags" },
    { "show_collections", "Show collection labels", "samlingar collections tags" },
    { "show_folder", "Show folder labels", "mapp folder tags" },
}
for _i, list in ipairs({ regions, categories }) do
    for _i, e in ipairs(list) do
        local n = { id = "panel_" .. e[1], label = e[2], parent = "panel",
            scope = "bookshelf", aliases = e[3] or e[1], target = e[1] }
        nodes[#nodes + 1] = n; by_id[n.id] = n
    end
end
local scopes = {
    home = "Changes your Home screen.",
    screens = "Applies to the screens named in each setting.",
    bookshelf = "Applies to all libraries in OrbitUI.",
    file_browser = "Applies to KOReader’s file browser.",
    navigation = "Applies to: shared OrbitUI navigation",
    theme = "Applies to: the selected theme and shelves using it",
    integrations = "Applies to: the selected integration",
    system = "Applies to: this OrbitUI installation",
    mixed = "Scope is shown inside each settings page",
}
function M.scopeRow(scope, name)
    local text
    if scope == "library" then text = string.format(_("Applies to library: %s"), name or "")
    elseif scope == "shelf" then text = string.format(_("Applies only to shelf: %s"), name or "")
    else
        local label = assert(scopes[scope], "Unknown settings scope")
        text = _(label)
    end
    return { orbitui_id = "scope", text = text, keep_menu_open = true,
        callback = function() Context.notify(text .. "\n\n" ..
            _("Opening settings does not change saved choices. Each control keeps its existing scope.")) end }
end
local function scopedControls(source, scope, depth)
    depth = depth or 0
    local rows = {}
    for key, value in pairs(source or {}) do rows[key] = value end
    if depth > 8 then return rows end
    for index, original in ipairs(source or {}) do
        local row = {}
        for key, value in pairs(original) do row[key] = value end
        local child_scope = row.orbitui_scope or scope
        if child_scope == "mixed" and row.orbitui_id
                and (row.orbitui_id:match("^settings%.") or row.orbitui_id:match("^hero%.")) then
            child_scope = "bookshelf"
        end
        local build = original.sub_item_table_func
        if build or original.sub_item_table then
            row.sub_item_table = nil
            row.sub_item_table_func = function(...)
                local sub = build and build(...) or original.sub_item_table
                if type(sub) ~= "table" then return sub end
                local decorated = scopedControls(sub, child_scope, depth + 1)
                if not decorated[1] or decorated[1].orbitui_id ~= "scope" then
                    table.insert(decorated, 1, M.scopeRow(child_scope))
                end
                return decorated
            end
        end
        rows[index] = row
    end
    return rows
end
function M.locationHeader(title, parent, opts)
    return function(menu_host)
        local routes = { { label = _("OrbitUI settings"), callback = function() M.show() end } }
        local chain, node = {}, by_id[parent]
        while node do table.insert(chain, 1, node); node = by_id[node.parent] end
        for _i, item in ipairs(chain) do
            local id = item.id
            routes[#routes + 1] = { label = _(item.label), callback = function()
                M.open(id, { profile = opts and opts.profile })
            end }
        end
        local labels = {}
        for _, route in ipairs(routes) do labels[#labels + 1] = route.label end
        for index, level in ipairs(menu_host._stack or {}) do
            local depth = index
            labels[#labels + 1] = index == 1 and title:gsub("^.- / ", "") or level.title
            routes[#routes + 1] = { label = labels[#labels], depth = depth }
        end
        return { text = _("You are here") .. ": " .. table.concat(labels, " › "),
            sub_item_table_func = function()
                local choices = {}
                for _, route in ipairs(routes) do
                    local destination = route
                    choices[#choices + 1] = { text = destination.label, callback = function(shim)
                        if menu_host._closed then return end
                        if destination.depth then
                            while #menu_host._stack > destination.depth do menu_host:_pop() end
                        else shim.closeMenu(); destination.callback() end
                    end }
                end
                return choices
            end }
    end
end
local function host(title, rows, parent, opts)
    local on_back = opts and opts.return_to
    if not on_back and parent then on_back = function()
        if parent == "__root__" then M.show() else M.open(parent, { profile = opts and opts.profile }) end
    end end
    return require("lib/bookshelf_menu_host").show{ title = title, item_table = rows,
        level_header = M.locationHeader(title, parent, opts),
        on_back = on_back, parent_title = on_back and ((opts and opts.return_label)
            or (by_id[parent] and _(by_id[parent].label)) or _("OrbitUI settings")),
        close_callback = function() require("adapters/orbitui_appearance").refreshVisible() end }
end
local function nativeSettings(node, opts)
    local back = opts and opts.return_to or function() M.open(node.parent) end
    return require("screens/sui_settings_window"):show(nil, { { id = node.screen } },
        { orbitui_back_to_parent = true, orbitui_on_back = back, orbitui_title = _(node.label) })
end
local function children(id, close, opts)
    local rows = {}
    for _i, n in ipairs(nodes) do
        if n.parent == id then
            local target = n.id
            rows[#rows + 1] = { orbitui_id = target, text = _(n.label), orbitui_navigation = true,
                callback = function()
                    if close then close() end
                    M.open(target, { profile = opts and opts.profile })
                end }
        end
    end
    return rows
end
function M.catalog()
    local rows = {}
    for _i, n in ipairs(nodes) do
        local path, current = {}, n
        while current do
            table.insert(path, 1, current.label); current = by_id[current.parent]
        end
        local terms = {}
        for _i, term in ipairs(native_terms[n.id] or {}) do terms[#terms + 1] = term end
        rows[#rows + 1] = { id = n.id, label = n.label, path = path, scope = n.scope, aliases = n.aliases, terms = terms }
    end
    return rows
end
local function fold(s)
    return tostring(s or ""):gsub("Å", "å"):gsub("Ä", "ä"):gsub("Ö", "ö"):lower()
end
function M.find(query)
    local words = {}
    query = fold(query):sub(1, 200)
    for word in query:gmatch("%S+") do words[#words + 1] = word end
    if #words == 0 then return {} end
    local hits = {}
    for index, item in ipairs(M.catalog()) do
        local text = { item.label, _(item.label, "sv"), item.aliases or "" }
        for _i, term in ipairs(item.terms) do text[#text + 1] = term; text[#text + 1] = _(term, "sv") end
        for _i, part in ipairs(item.path) do text[#text + 1] = part; text[#text + 1] = _(part, "sv") end
        local haystack, matched = fold(table.concat(text, " ")), true
        for _i, word in ipairs(words) do
            if not haystack:find(word, 1, true) then matched = false; break end
        end
        if matched then
            local label, score = fold(item.label .. " " .. _(item.label, "sv")), 0
            for _i, word in ipairs(words) do if label:find(word, 1, true) then score = score + 10 end end
            if label:find(query, 1, true) then score = score + 50 end
            item.score, item.index = score, index
            hits[#hits + 1] = item
        end
    end
    table.sort(hits, function(a, b) return a.score > b.score or (a.score == b.score and a.index < b.index) end)
    local truncated = #hits > 40
    while #hits > 40 do table.remove(hits) end
    return hits, truncated
end
local find = M.find
function M.find(...)
    return require("core/orbitui_host").measure("settings", find, ...)
end
function M.search(query, opts)
    beginRequest()
    if query == nil then
        local dialog
        local UI = require("ui/uimanager")
        local request = settings_request
        dialog = require("ui/widget/inputdialog"):new{
            title = _("Search settings"), input = "", input_hint = _("For example: genres, covers, navigation"),
            buttons = {{ { text = _("Cancel"), id = "close", callback = function()
                    UI:close(dialog)
                    if request == settings_request and opts and opts.cancel_to then opts.cancel_to() end
                end },
                { text = _("Search"), is_enter_default = true, callback = function()
                    if request ~= settings_request then return end
                    local text = dialog:getInputText(); UI:close(dialog); M.search(text, opts)
                end } }},
        }
        UI:show(dialog); dialog:onShowKeyboard(); return dialog
    end
    local rows, result_host = { M.scopeRow("mixed") }
    local matches, truncated = M.find(query)
    for _i, item in ipairs(matches) do
        local id, path = item.id, {}
        for _i, part in ipairs(item.path) do path[#path + 1] = _(part) end
        rows[#rows + 1] = { orbitui_id = id, text = table.concat(path, " / "), callback = function()
            if result_host then require("lib/bookshelf_menu_host").close(result_host) end
            M.open(id, { profile = opts and opts.profile, return_label = _("Search settings"),
                return_to = function() M.search(query, opts) end })
        end }
    end
    if truncated then rows[#rows + 1] = { text = _("Showing the first 40 settings. Narrow your search for more specific results."),
        enabled_func = function() return false end } end
    if #rows == 1 then rows[#rows + 1] = { text = _("No matching settings. Try a shorter word or a category name."),
        enabled_func = function() return false end } end
    result_host = host(_("Search settings"), rows, "__root__", opts and opts.cancel_to
        and { return_to = opts.cancel_to, return_label = opts.cancel_label })
    return result_host
end
local function withSettings(profile, action)
    local request = settings_request
    local plugin = Context.plugin("bookshelf")
    local widget = plugin and plugin._widget
    local function ready(w)
        if request ~= settings_request then return end
        local S = require("lib/bookshelf_settings")
        S._bw, S._plugin = w, Context.plugin("bookshelf"); action(S, w)
    end
    if widget and not widget._closed and (profile == nil or widget.profile_key == profile)
            and require("ui/uimanager"):isWidgetShown(widget) then return ready(widget) end
    return Context.withShelf(profile, ready, { is_current = function() return request == settings_request end })
end
local function originalSettings(S, wanted)
    local rows = S:_settingsSubItems()
    if not wanted then return rows end
    local selected = {}
    for _i, row in ipairs(rows) do if wanted[row.orbitui_id] then selected[#selected + 1] = row end end
    return selected
end

local function appendBookshelfExtensions(rows, plugin)
    local native_ids = plugin and plugin._orbitui_native_menu_ids
    if not native_ids then return end
    local extensions = {}
    for _, id in ipairs(plugin.MENU_ORDER or {}) do
        if not native_ids[id] then extensions[#extensions + 1] = id end
    end
    if #extensions == 0 then return end
    local items = {}
    local ok, err = pcall(plugin.buildMenuItems, plugin, items)
    if not ok then
        require("logger").warn("OrbitUI: Bookshelf extension menu failed:", err)
        return
    end
    for _, id in ipairs(extensions) do
        if type(items[id]) == "table" then rows[#rows + 1] = items[id] end
    end
end
function M.panelItems(S)
    local R, rows = require("lib/bookshelf_hero_regions"), {}
    local tags = {}
    for _i, row in ipairs(S:_tagsRegionSubItems()) do tags[row.orbitui_id or "unknown"] = row end
    for _i, e in ipairs(regions) do
        local key, label = e[1], e[2]
        rows[#rows + 1] = { orbitui_id = key, text = _(label), keep_menu_open = true,
            checked_func = function() return not R.read()[key].disabled end,
            callback = function(menu)
                if key == "tags" and tags["tags.enabled"] then tags["tags.enabled"].callback(menu)
                else S:_toggleRegionEnabled(key, menu) end
            end }
    end
    for _i, e in ipairs(categories) do
        if tags[e[1]] then
            local field, native = e[1], tags[e[1]]
            local row = {}; for k, v in pairs(tags[e[1]]) do row[k] = v end
            row.text = _(e[2])
            row.checked_func = function() return not R.read().tags.disabled and native.checked_func() end
            row.callback = function(menu)
                if R.read().tags.disabled and tags["tags.enabled"] then
                    tags["tags.enabled"].callback(menu)
                    if not native.checked_func() then native.callback(menu) end
                else native.callback(menu) end
            end
            if field == "show_genres" then table.insert(rows, 5, row) else rows[#rows + 1] = row end
        end
    end
    rows[#rows + 1] = { text = _("About label switches"), callback = function()
        Context.notify(_("Enabling a label also enables the labels line. Other saved category choices are kept. This changes only the book panel, not book metadata or shelf filters."))
    end }
    rows[#rows + 1] = { orbitui_id = "advanced", text = _("Advanced: text templates, fonts & alignment"),
        sub_item_table_func = function() return S:_heroSubItems() end }
    return rows
end
function M.library(profile, appearance, page, target, opts)
    beginRequest()
    page = page or (appearance and "themes" or "bookshelf_advanced")
    return withSettings(profile, function(S)
        local rows = { M.scopeRow(page == "themes" and "theme" or "bookshelf") }
        local native
        if page == "panel" then native = M.panelItems(S)
        elseif page == "themes" then native = require("lib/bookshelf_theme_menu").items(S)
        elseif page == "covers" then native = originalSettings(S, { ["settings.covers"] = true })
        elseif page == "bookshelf_text" then native = originalSettings(S, { ["settings.text"] = true, ["settings.font"] = true })
        elseif page == "maintenance" then native = S:_librarySubItems()
        elseif page == "safety" then native = S:_performanceSubItems()
        elseif page == "reader" then native = {
            require("adapters/orbitui_libraries").readerMenuSetting(),
            { text = _("Bookshelf behaviour"), sub_item_table_func = function() return S:_behaviourSubItems() end },
            { text = _("While reading"), sub_item_table_func = function() return S:_whileReadingSubItems() end },
        }
        elseif page == "hardcover" then native = S:_hardcoverSubItems()
        else native = originalSettings(S) end
        if page == "bookshelf_advanced" then
            native[#native + 1] = {
                text = _("Online tools"),
                sub_item_table_func = function() return require("lib/bookshelf_online_menu").items(S) end,
            }
            appendBookshelfExtensions(native, S._plugin)
        end
        for _i, row in ipairs(scopedControls(native, page == "themes" and "theme"
                or page == "bookshelf_advanced" and "mixed" or "bookshelf")) do
            if not target or row.orbitui_id == target then rows[#rows + 1] = row end
        end
        if target then rows[#rows + 1] = { text = _("All book-panel settings"), callback = function(menu)
            menu.closeMenu(); M.library(profile, nil, "panel")
        end } end
        if page == "bookshelf_advanced" then rows[1] = M.scopeRow("mixed") end
        local title = by_id[page] and _(by_id[page].label) or _("Bookshelf")
        return host(_("OrbitUI settings") .. " / " .. title, rows,
            by_id[page] and by_id[page].parent or "bookshelf", opts or { profile = profile })
    end)
end
function M.performanceItems()
    local Host = require("core/orbitui_host")
    return {
        { text = _("Performance profile"), sub_item_table_func = function()
            local rows = {}
            for _i, choice in ipairs({
                { "existing", "Keep existing behaviour", "Uses your saved animation, cache and preload choices without a shared runtime cap." },
                { "adaptive", "Adaptive memory", "Reduces retained cover-cache entries when memory is low or the reader is visible. Keeps image quality, saved budgets and the active shelf for fast return." },
                { "responsive", "Responsive", "Also disables Bookshelf wipe animations and speculative next-page/chip preload. Cold page loads may take longer. Visible Android covers and reader-return preparation keep their safe existing path." },
            }) do
                local id = choice[1]
                rows[#rows + 1] = { text = _(choice[2]), help_text = _(choice[3]), radio = true,
                    checked_func = function() return Host.performanceMode() == id end,
                    keep_menu_open = true, callback = function() Host.setPerformanceMode(id) end }
            end
            return rows
        end },
        { text = _("Measure performance"), checked_func = Host.isMeasuring, keep_menu_open = true,
            help_text = _("Measure local calls and the last eight library opens through their first paint. The report includes observed jobs and memory use. Samples stay on this device until reset or restart."),
            callback = function() Host.setMeasuring(not Host.isMeasuring()) end },
        { text = _("View performance report"), callback = function()
            require("ui/uimanager"):show(require("ui/widget/textviewer"):new{
                title = _("OrbitUI performance report"), text = Host.performanceReport() })
        end },
        { text = _("Copy performance report"), callback = function()
            local input = require("device").input
            if input and type(input.setClipboardText) == "function" then
                local ok, result = pcall(input.setClipboardText, input, Host.performanceReport())
                if ok and result ~= false then Context.notify(_("Performance report copied.")); return end
            end
            Context.notify(_("Clipboard unavailable. Use View performance report instead."))
        end },
        { text = _("Reset measurements"), keep_menu_open = true, callback = Host.resetMeasurements,
            help_text = _("Clears only in-memory timing samples. Books, reading data, settings and cover caches are kept.") },
        { text = _("How to compare performance"), callback = function()
            Context.notify(_("Use the same library, profile, chip, book and cover settings. Measure a first visit separately, then repeat warm operations ten times: Home, shelf paging, book open and fast return. Compare the existing and optional profiles separately. These call timings do not measure panel refresh or deferred work; confirm responsiveness and cover quality on the device."))
        end },
    }
end

function M.quickStartItems(close)
    local rows = {{ text = _("About this guide"), callback = function()
        Context.notify(_("Home shows your dashboard and cards. Library is where you browse books and shelves. The dock holds shortcuts and is shared between these views."))
    end }}
    for _i, step in ipairs({
        { "1. Choose library folders and chips", "libraries", "Choose a library profile, then edit each chip's Source/Folder. Library folders (advanced) define the whole profile's scope, not just one chip." },
        { "2. Choose your dock shortcuts", "dock", "Long-press a dock shortcut to add, replace or remove it." },
        { "3. Customize Home", "home_dashboard", "Choose which cards and book sources to show on Home." },
        { "4. Check fast reader return", "reader_menu", "Open a book from the chosen shelf and use the cabinet/file-browser button in the reading menu. A safe prepared shelf returns to its profile, chip and position; otherwise the book closes normally." },
    }) do
        local id = step[2]
        rows[#rows + 1] = { text = _(step[1]), help_text = _(step[3]), callback = function()
            if close then close() end
            M.open(id)
        end }
    end
    return rows
end
local category_groups = {
    navigation = {
        { "Dock", "dock", "bookshelf_navigation" },
        { "Shared interface", "bars", "interface", "quick_controls", "quick_actions", "reader" },
        { "File browser", "file_browser" },
    },
    home = {{ "Layout & content", "home_layout", "home_screens", "home_dashboard", "home_shelves" },
        { "Appearance & behaviour", "home_options", "home_critter" }},
    bookshelf = {{ "Library", "libraries", "book_search", "tag_index" },
        { "Appearance", "shelf_size", "book_overview", "panel", "covers", "themes", "preset", "bookshelf_text", "bookshelf_advanced" }},
    integrations = {{ "Reading & sync", "bookorbit", "reader_panel", "hardcover", "connections" },
        { "Library add-ons", "addons" }},
    system = {{ "Maintenance", "updates", "maintenance", "performance", "backup" },
        { "Help", "quick_start", "setup", "recovery", "about" }},
}
local descriptions = {
    home = "Dashboard, cards and Home wallpaper",
    bookshelf = "Library folders, shelves, covers and themes",
    navigation = "Dock shortcuts, bars and shared appearance",
    integrations = "BookOrbit, Hardcover and add-ons",
    system = "Updates, performance and troubleshooting",
}
local category_icons = {
    dock = "tune", bookshelf_navigation = "shelves", bars = "view_agenda", reader = "menu_book", interface = "format_size",
    quick_controls = "tune", quick_actions = "power_settings_new", home_layout = "grid_view", home_screens = "view_carousel",
    home_dashboard = "view_agenda", home_shelves = "shelves", home_options = "image", home_critter = "extension",
    file_browser = "folder",
    libraries = "shelves", book_search = "search", tag_index = "bookmark", book_overview = "menu_book",
    panel = "view_agenda", covers = "image", themes = "image", preset = "view_carousel", bookshelf_text = "format_size",
    bookshelf_advanced = "settings", bookorbit = "sync", reader_panel = "menu_book", hardcover = "auto_stories",
    connections = "link", addons = "apps", updates = "refresh", maintenance = "tune", performance = "settings",
    quick_start = "menu_book", setup = "help", recovery = "history", backup = "history", about = "info",
    shelf_size = "grid_view",
}
local function categorySheet(n, opts, Modal)
    local UI = require("ui/uimanager")
    local rows, panel = {}, nil
    local function navigate(fn)
        UI:close(panel)
        return fn()
    end
    for _i, section in ipairs(category_groups[n.id]) do
        for i = 2, #section do
            local child = by_id[section[i]]
            rows[#rows + 1] = { id = child.id, title = _(child.label),
                group = i == 2 and _(section[1]) or nil, icon = category_icons[child.id],
                subtitle = child.id == "bookshelf_navigation" and _("Choose where the library button leads.") or nil,
                action = function() navigate(function() return M.open(child.id, { profile = opts and opts.profile }) end) end }
        end
    end
    local back = opts and opts.return_to or M.show
    local function returnHere() return M.open(n.id, opts) end
    panel = Modal.showSheet{
        title = _(n.label), subtitle = _(descriptions[n.id]), back = opts and opts.return_label or _("OrbitUI settings"),
        on_back = function() navigate(back) end, rows = rows, row_height = 65, max_rows = 8,
        action_icon = "search", action = { label = _("Search settings"), on_tap = function()
            navigate(function()
                return M.search(nil, { profile = opts and opts.profile, cancel_to = returnHere, cancel_label = _(n.label) })
            end)
        end },
        on_closed = function() require("adapters/orbitui_appearance").refreshVisible() end,
    }
    return panel
end

-- Load notices and source only on request, from the active OTA slot.
local function showAbout()
    local root = assert(debug.getinfo(1, "S").source:match("^@(.+)/adapters/orbitui_settings%.lua$"))
    local Boot = require("orbitui_bootstrap")
    local UI = require("ui/uimanager")
    local TextViewer = require("ui/widget/textviewer")
    local project = "https://github.com/bookorbit/bookorbit"
    local function read(path)
        return Boot.read(root .. "/" .. path, 128 * 1024)
    end
    local function document(title, text)
        if not text then return Context.notify(_("Document unavailable.")) end
        UI:show(TextViewer:new{ title = title, text = text, force_txt = true })
    end
    local function terms()
        local notice = read("assets/vector-icons/NOTICE.txt")
        local start = notice and notice:find("BookOrbit integration shortcut", 1, true)
        document(_("BookOrbit notices and terms"), start and notice:sub(start))
    end
    local function source()
        local mono = read("assets/integrations/bookorbit-mono.svg")
        local color = read("assets/integrations/bookorbit-color.svg")
        document(_("Icon source"), mono and color and
            "bookorbit-mono.svg\n\n" .. mono .. "\nbookorbit-color.svg\n\n" .. color)
    end
    local about = TextViewer:new{
        title = _("About OrbitUI") .. " " .. Boot.version(root),
        text = table.concat({
            _("OrbitUI builds on SimpleUI and Bookshelf for KOReader."),
            _("BookOrbit dock icon"),
            "Copyright (C) 2025-2026 neon.\nAdditional copyright is held by the respective BookOrbit contributors.",
            "Original project: " .. project,
            "Licensed under the GNU Affero General Public License, version 3 only, with additional terms. " ..
                "This software is provided without warranty. You may redistribute and modify it under those terms.",
            _("Outline icons by alxhslm, adapted for the dock on 2027-01-02."),
            "This is a modified version of BookOrbit and is not an official BookOrbit release.",
        }, "\n\n"),
        buttons_table = {
            {{ text = "Powered by BookOrbit", callback = function()
                require("lib/bookshelf_link_panel").openLink(project)
            end }},
            {
                { text = _("Terms"), callback = terms },
                { text = _("License"), callback = function() document("GNU AGPLv3", read("LICENSE")) end },
                { text = _("Icon source"), callback = source },
            },
        },
        add_default_buttons = false,
    }
    UI:show(about)
    return about
end

function M.open(id, opts)
    beginRequest()
    if id == "home_advanced" then id = "home_options" end
    local n = assert(by_id[id], "Unknown settings page")
    local profile = opts and opts.profile
    if category_groups[id] then
        local ok, Modal = pcall(require, "lib/bookshelf_library_modal")
        if ok and Modal.showSheet then return categorySheet(n, opts, Modal) end
    end
    if n.target then return M.library(profile, nil, "panel", n.target, opts) end
    if n.screen then return nativeSettings(n, opts) end
    if id == "shelf_size" then return withSettings(profile, function(S) return S:_openLayoutEditor() end) end
    if id == "dock" then return require("adapters/orbitui_navbar").editDock(opts and opts.return_to
        or function() M.open("navigation") end) end
    if id == "about" then return showAbout() end
    if id == "reader_menu" then
        return host(_(n.label), { M.scopeRow("navigation"),
            require("adapters/orbitui_libraries").readerMenuSetting() }, "reader", opts)
    end
    if id == "book_search" then return require("core/orbitui_search").show() end
    if id == "tag_index" then return require("core/orbitui_search").tagIndex() end
    if id == "updates" then return require("adapters/orbitui_updates").show() end
    if id == "setup" then return require("adapters/orbitui_setup").show() end
    if id == "preset" then return require("adapters/orbitui_appearance").show() end
    if id == "addons" then return require("adapters/orbitui_addons").show() end
    if id == "recovery" then return Context.notify(_("Updates and code rollback keep current settings and reading progress. The first-run snapshot covers selected UI settings and links, not your books or a complete device backup. Back up KOReader's data directory separately. Opening this page does not run a backup or restore.")) end
    if id == "panel" or id == "themes" or id == "covers" or id == "bookshelf_text" or id == "maintenance"
            or id == "safety" or id == "reader" or id == "hardcover" or id == "bookshelf_advanced" then
        return M.library(profile, nil, id, nil, opts)
    end
    local current
    local function close() if current then require("lib/bookshelf_menu_host").close(current) end end
    local rows, extra = { M.scopeRow(n.scope) }
    if id == "backup" then extra = require("features/sui_backup").makeMenuItems()
    elseif id == "quick_controls" then extra = require("adapters/orbitui_navbar").quickControlsItems(close)
    elseif id == "libraries" then extra = require("adapters/orbitui_library_settings").items()
    elseif id == "home_dashboard" then extra = require("adapters/orbitui_dashboard").menuItems()
    elseif id == "home_shelves" then extra = require("adapters/orbitui_home_shelves").menuItems()
    elseif id == "bookshelf_navigation" then extra = require("adapters/orbitui_library_settings").navigationItems()
    elseif id == "connections" then extra = require("adapters/orbitui_integrations").items()
    elseif id == "bookorbit" then extra = require("adapters/orbitui_integrations").bookOrbitItems(close)
    elseif id == "reader_panel" then
        extra = require("adapters/orbitui_book_panel").readerPanelItems(function()
            close(); M.open("reader_panel", opts)
        end)
        for _, row in ipairs(children(id, close, opts)) do extra[#extra + 1] = row end
    elseif id == "highlight_menu" then extra = require("adapters/orbitui_book_panel").highlightMenuItems(function()
        close(); M.open("highlight_menu", opts)
    end)
    elseif id == "book_overview" then extra = require("adapters/orbitui_book_panel").bookPageItems(function()
        close(); M.open("book_overview", opts)
    end)
    elseif id == "performance" then
        extra = M.performanceItems()
        for _i, row in ipairs(children(id, close, opts)) do extra[#extra + 1] = row end
    elseif id == "quick_start" then extra = M.quickStartItems(close)
    else extra = children(id, close, opts) end
    for _i, row in ipairs(extra or {}) do rows[#rows + 1] = row end
    local title = id == "highlight_menu" and _(n.label) or _("OrbitUI settings") .. " / " .. _(n.label)
    current = host(title, rows, n.parent or "__root__", opts); return current
end
local function restartItem(close)
    local device = package.loaded.device
    if not device then return end
    local android = device.isAndroid and device:isAndroid()
    local restart = device.canRestart and device:canRestart()
    if not restart and not android then return end
    return {
        orbitui_id = "restart", text = restart and _("Restart KOReader") or _("Close KOReader"),
        callback = function()
            if close then close() end
            local UI = require("ui/uimanager")
            if restart then
                return UI:askForRestart(_("Restart KOReader now?"))
            end
            UI:show(require("ui/widget/confirmbox"):new{
                text = _("Close KOReader, then reopen it from Android to finish restarting."),
                ok_text = _("Close KOReader"),
                ok_callback = function() UI:broadcastEvent(require("ui/event"):new("Exit")) end,
            })
        end,
    }
end

function M.items(close)
    local rows = { { orbitui_id = "search", text = _("Search settings"), callback = function()
        if close then close() end; M.search()
    end } }
    for _i, row in ipairs(children(nil, close)) do rows[#rows + 1] = row end
    rows[#rows + 1] = restartItem(close)
    return rows
end
function M.showList(opts)
    beginRequest()
    local current
    current = host(_("OrbitUI settings"), M.items(function()
        if current then require("lib/bookshelf_menu_host").close(current) end
    end), nil, opts)
    return current
end

-- Presentation only: no native settings/provider builders, current values or
-- preference writes are needed to describe the five existing destinations.
local start_cards = {
    { "home", "home" },
    { "bookshelf", "shelves" },
    { "navigation", "tune" },
    { "integrations", "extension" },
    { "system", "settings" },
}
function M.startCards()
    local cards = {}
    for _i, card in ipairs(start_cards) do
        cards[#cards + 1] = { id = card[1], text = _(by_id[card[1]].label),
            icon = card[2], description = _(descriptions[card[1]]) }
    end
    return cards
end

-- All inputs are measured pixels, not assumptions about device DPI. The
-- caller measures wrapped labels at the chosen column width, including room
-- for the native keyboard focus ring. Short screens page instead of clipping.
function M.startLayout(width, height, gap, min_width, min_height, count)
    local cols = width >= 2 * min_width + gap and 2 or 1
    local rows = math.min(math.ceil(count / cols), math.floor((height + gap) / (min_height + gap)))
    if rows < 1 then return nil end
    return { cols = cols, rows = rows, per_page = rows * cols,
        cell_w = math.floor((width - (cols - 1) * gap) / cols),
        area_h = rows * min_height + (rows - 1) * gap }
end

local function cardBody(card, width, deps, with_icon)
    local Screen, Space, BFont = deps.Screen, deps.Space, deps.BFont
    local title_face, title_bold = BFont:getFace("cfont", 20, { bold = true })
    local body_face = BFont:getFace("cfont", 14)
    local icon_h = Screen:scaleBySize(30)
    local icon
    if with_icon then
        local ok, result = pcall(function()
            return require("ui/widget/iconwidget"):new{
                file = require("core/orbitui_icons").imageFile("material:" .. card.icon .. ":300"),
                width = icon_h, height = icon_h, alpha = true, is_icon = true,
            }
        end)
        if ok then icon = result end
    end
    return deps.VerticalGroup:new{ align = "left",
        icon or deps.VerticalSpan:new{ width = icon_h },
        deps.VerticalSpan:new{ width = Space.px(8) },
        deps.TextBox:new{ text = card.text, face = title_face, bold = title_bold,
            width = width, fgcolor = deps.BB.COLOR_BLACK },
        deps.VerticalSpan:new{ width = Space.px(6) },
        deps.TextBox:new{ text = card.description, face = body_face,
            width = width, fgcolor = deps.BB.COLOR_DARK_GRAY },
    }
end

local function showCards(request, initial_page, initial_focus)
    local deps = {
        Screen = require("device").screen, Space = require("lib/bookshelf_space"),
        BFont = require("lib/bookshelf_fonts"), BB = require("ffi/blitbuffer"),
        VerticalGroup = require("ui/widget/verticalgroup"), VerticalSpan = require("ui/widget/verticalspan"),
        TextBox = require("ui/widget/textboxwidget"),
    }
    local Base = require("lib/bookshelf_library_modal")
    local Frame = require("ui/widget/container/framecontainer")
    local Top = require("ui/widget/container/topcontainer")
    local HG = require("ui/widget/horizontalgroup")
    local HS = require("ui/widget/horizontalspan")
    local Geom = require("ui/geometry")
    local UI = require("ui/uimanager")
    local cards, modal = M.startCards()
    local gap = Base.gridGap()
    local border = deps.Screen:scaleBySize(1)
    local padding = deps.Space.px(14)
    local inset = padding + border
    local layout
    local function current()
        return request == settings_request and modal and not modal._orbitui_closed
            and start_ref.current == modal
    end
    local function choose(id)
        if not current() then return end
        if id == "search" then return M.search(nil, { cancel_to = M.show }) end
        if id == "list" then return M.showList({ return_to = M.show, return_label = _("Category cards") }) end
        return M.open(id)
    end
    local function padded(widget)
        return HG:new{ align = "center", HS:new{ width = gap }, widget, HS:new{ width = gap } }
    end
    local Start = Base:extend{ name = "orbitui_settings_start" }
    -- Reuse the native modal's grid gestures, D-pad/footer focus, pagination,
    -- keyboard cleanup and close repaint. Only this instance's presentation
    -- changes; no component or KOReader widget class is monkey-patched.
    function Start:refresh()
        local cw = self.content_w
        local face, bold = deps.BFont:getFace("cfont", 22, { bold = true })
        local title = deps.TextBox:new{ text = _("OrbitUI settings"), face = face,
            bold = bold, width = cw, fgcolor = deps.BB.COLOR_BLACK }
        local footer = self:_renderFooter(cw)
        -- Reserve the measured pager even on a one-page screen: stable chrome
        -- avoids jumping cards when orientation or font scale changes.
        layout = layout or { per_page = #cards }
        local pager = self:_renderPagination(cw)
        local remaining = deps.Screen:getHeight() - title:getSize().h - footer:getSize().h
            - pager:getSize().h - 6 * gap - 2 * require("ui/size").border.window
        local min_width = deps.Screen:scaleBySize(220)
        local cols = cw >= 2 * min_width + gap and 2 or 1
        local cell_w = math.floor((cw - (cols - 1) * gap) / cols)
        local focus_inset = 2 * deps.Screen:scaleBySize(2)
        local text_w = cell_w - 2 * inset - focus_inset
        assert(text_w >= deps.Screen:scaleBySize(70), "Settings card width unavailable")
        local min_height = 0
        for _i, card in ipairs(cards) do
            local body = cardBody(card, text_w, deps, false)
            min_height = math.max(min_height, body:getSize().h + 2 * inset + focus_inset)
            body:free()
        end
        layout = assert(M.startLayout(cw, remaining, gap, min_width, min_height, #cards),
            "Settings card height unavailable")
        -- The provisional pager is no longer needed; render it with the final
        -- page size (native paging/focus use the same per_page).
        -- Native single-page pagination is a stateless VerticalSpan, which
        -- has no free method. Multi-page containers still release resources.
        if pager.free then pager:free() end
        local grid = self:_renderGridArea(cw, layout.area_h)
        pager = self:_renderPagination(cw)
        local old = self._shown_rect
        local previous = self.frame[1]
        self.frame[1] = deps.VerticalGroup:new{ align = "left",
            deps.VerticalSpan:new{ width = gap }, padded(title),
            deps.VerticalSpan:new{ width = gap }, padded(grid),
            deps.VerticalSpan:new{ width = gap }, padded(pager),
            deps.VerticalSpan:new{ width = gap }, padded(footer),
        }
        if previous then previous:free() end
        self:_repaintIfResized(old)
        if self._focus_zone == "footer" and self._footer_layout then
            local row = self._footer_layout[self._footer_row or 1]
            local button = row and row[self._footer_col or 1]
            if button then button:onFocus() end
        end
        self:_dirty()
    end
    function Start:onSetDimensions()
        if current() then M.show({ page = self.page, focus = self._dpad_idx }) end
        return true
    end
    modal = Start:new{ page = initial_page or 1, config = {
        title = _("OrbitUI settings"), no_search = true,
        grid_cols = function() return layout and layout.cols or 1 end,
        cells_per_page = function() return layout and layout.per_page or #cards end,
        item_count = function() return #cards end,
        item_at = function(i) return cards[i] end,
        focus_on_key = function() return initial_focus or 1 end,
        cell_renderer = function(card, dimen)
            local body = cardBody(card, dimen.w - 2 * inset, deps, true)
            return Frame:new{ bordersize = border, padding = padding, margin = 0,
                radius = deps.Space.px(7), background = deps.BB.COLOR_WHITE,
                color = deps.BB.COLOR_BLACK,
                Top:new{ dimen = Geom:new{ w = dimen.w - 2 * inset, h = dimen.h - 2 * inset }, body },
            }
        end,
        on_cell_tap = function(card) choose(card.id) end,
        footer_rows = {
            {{ key = "search", label = _("Search settings"), on_tap = function() choose("search") end }},
            {{ key = "list", label = _("List view"), on_tap = function() choose("list") end },
             { key = "close", label = _("Close"), on_tap = function() if current() then UI:close(modal) end end }},
        },
        on_closed = function()
            if modal then modal._orbitui_closed = true end
            if start_ref.current == modal then start_ref.current = nil end
        end,
    } }
    start_ref.current = modal
    UI:show(modal)
    return modal
end

function M.show(opts)
    beginRequest()
    local ok, modal = pcall(showCards, settings_request, opts and opts.page, opts and opts.focus)
    if ok then return modal end
    -- Unsupported/very small UI configurations retain the complete old menu,
    -- not a blank screen or an installation/settings migration.
    local logger = package.loaded.logger
    if logger then logger.warn("OrbitUI: settings cards unavailable; using the settings list", modal) end
    return M.showList()
end

function M.menuEntry()
    return { text = "OrbitUI", sorting_hint = "tools", callback = function() M.show() end }
end

function M.registerMenu()
    local hooks = require("infra/sui_menu_hooks")
    hooks.register{ id = "orbitui_settings_tab", order = hooks.ORDER.MENU_HIDE - 1,
        prepare = function(menu)
            local tabs = menu.tab_item_table
            if not tabs or tabs._orbitui_settings_tab or not (menu.ui and menu.ui.simpleui
                    and menu.ui.simpleui._orbitui_owned) then return end
            local MenuSorter = require("ui/menusorter")
            local item = MenuSorter:findById(tabs, "orbitui_settings")
            if not item or not item.callback then return end
            local function removeEntry(list)
                for index, entry in ipairs(list) do
                    if entry == item then table.remove(list, index); return true end
                    if removeEntry(entry.sub_item_table or entry) then return true end
                end
            end
            if not removeEntry(tabs) then return end
            tabs._orbitui_settings_tab = true
            item.text = _("OrbitUI settings")
            item.separator = true
            local tab = { id = "orbitui_settings_tab", icon = "appbar.contrast", text = "OrbitUI", item }
            for _, row in ipairs(M.items()) do
                row.id = "orbitui_menu_" .. row.orbitui_id
                tab[#tab + 1] = row
            end
            -- The quick actions panel inserts itself first after menu hiding.
            table.insert(tabs, 1, tab)
        end,
        mount = function(menu)
            if menu.ui and menu.ui.simpleui and menu.ui.simpleui._orbitui_owned then
                require("adapters/orbitui_navbar").adaptTopMenuFooter(menu.menu_container and menu.menu_container[1])
            end
        end,
    }
end
function M.heroMenu(widget, book)
    beginRequest()
    local dialog
    local UI = require("ui/uimanager")
    local function close() UI:close(dialog) end
    dialog = require("ui/widget/buttondialog"):new{
        title = _("Book panel at the top"), buttons = {
            {{ text = _("Customize book panel"), callback = function() close(); M.open("panel", { profile = widget.profile_key }) end }},
            {{ text = _("Book details & actions"), callback = function() close(); widget:_showBookDetail(book, { active = "edit" }) end }},
            {{ text = _("Cancel"), callback = close }},
        },
    }
    UI:show(dialog); return dialog
end
function M.homeTitles(titles, state)
    titles.__root__ = _("OrbitUI settings")
    titles.home_screen_settings = _("Home")
    titles.library_settings = _("File browser appearance")
    titles.bars_settings = _("Bars, buttons & start view")
    titles.style_settings = _("Icons, fonts & shared appearance")
    titles.quick_actions_settings = _("Custom quick actions")
    local original = titles.pages
    titles.pages = function(...)
        local title = type(original) == "function" and original(...) or original or _("Layout & modules")
        local scope = state.screen_id == "hs" and _("Home")
            or string.format(_("Screen: %s"), state.screen_name or state.screen_id or "")
        return title .. " — " .. scope
    end
end
return M
