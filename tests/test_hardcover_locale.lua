local H = dofile("tests/helpers.lua")
package.path = "./components/simpleui/?.lua;" .. package.path

local Widget = H.widget()
function Widget:getSize() return { w = 30, h = 12 } end
for _, name in ipairs({
    "geometry", "widget/container/framecontainer", "widget/container/rightcontainer",
    "widget/horizontalgroup", "widget/horizontalspan", "widget/linewidget", "widget/overlapgroup",
    "widget/textwidget", "widget/verticalgroup", "widget/verticalspan", "widget/inputdialog",
}) do package.loaded["ui/" .. name] = Widget end
local dialog
package.loaded["ui/uimanager"] = { show = function(_, widget) dialog = widget end }
package.loaded["device"] = { screen = { scaleBySize = function(_, n) return n end } }
package.loaded["ffi/blitbuffer"] = { gray = function(n) return n end }
package.loaded["ui/font"] = { getFace = function() return {} end }
package.loaded.logger = { info = function() end, warn = error }
package.loaded.util = { trim = function(s) return (s:gsub("^%s*(.-)%s*$", "%1")) end }
package.loaded["infra/sui_paths"] = { getPluginDir = function() return "./components/simpleui/" end }
package.loaded["infra/sui_core"] = { PAD = 4, PAD2 = 2,
    makeAlphaTextBox = function(opts) return Widget:new(opts) end }
package.loaded["infra/sui_config"] = {
    getModuleScale = function() return 1 end,
    isLabelHidden = function() return true end,
    makeLabelToggleItem = function(_, _, _, tr) return { text = tr("Show section label") } end,
    makeScaleItem = function(opts) return opts end,
}
local goal = {}
package.loaded.rapidjson = { decode = function() return goal end }
local settings = {}
G_reader_settings = {
    readSetting = function(_, key) return settings[key] end,
    saveSetting = function(_, key, value) settings[key] = value end,
}
local systemTime = os.time
local now = systemTime{ year = 2026, month = 5, day = 15, hour = 12 }
os.time = function(t) return t and systemTime(t) or now end
local systemDate = os.date
os.date = function(fmt, t) return systemDate(fmt, t or now) end

local function labels(widget, result)
    result = result or {}
    if widget.text then result[widget.text] = true end
    for _, child in ipairs(widget) do labels(child, result) end
    return result
end

for _, lang in ipairs({ "en", "sv" }) do
    local function expect(en, sv) return lang == "sv" and sv or en end
    settings = { language = lang, simpleui_hc_cache_time = now }
    package.loaded["infra/sui_datenames"] = nil
    package.loaded["modules/module_hardcover"] = nil
    local I18n = require("infra/sui_i18n")
    I18n.reset()
    local HC = require("modules/module_hardcover")
    local function build() return labels(HC.build(800, {})) end

    H.test("Hardcover settings and dialogs in " .. lang, function()
        local menu = HC.getMenuItems({ _ = I18n.translate, refresh = function() end })
        local function item(en, sv)
            local target = expect(en, sv)
            for _, entry in ipairs(menu) do
                if (entry.text or entry.text_func()) == target then return entry end
            end
            error("Missing menu item: " .. target)
        end
        local layout = item("Type", "Typ").sub_item_table
        H.eq(layout[1].text, expect("Card", "Kort"))
        H.eq(layout[2].text, expect("Row", "Rad"))
        item("Scale", "Skala")
        item("Text Size", "Textstorlek")
        item("API key: (not set)", "API-nyckel: (ej angiven)").callback()
        H.eq(dialog.title, expect("Hardcover API key", "Hardcover API-nyckel"))
        H.eq(dialog.description, expect("hardcover.app → Settings → Developer", "hardcover.app → Inställningar → Utvecklare"))
        H.eq(dialog.buttons[1][1].text, expect("Cancel", "Avbryt"))
        H.eq(dialog.buttons[1][2].text, expect("Save", "Spara"))
        assert(build()[expect("Hardcover: enter your API key in the module settings.",
            "Hardcover: ange API-nyckel i modulinställningarna.")])
        settings.simpleui_hc_api_key = "test-1234"
        item("API key: ****1234", "API-nyckel: ****1234")
        assert(item("Refresh now", "Uppdatera nu").enabled_func())
        item("Refresh interval: 60 min", "Uppdateringsintervall: 60 min").callback()
        H.eq(dialog.title, expect("Refresh interval (minutes)", "Uppdateringsintervall (minuter)"))
        assert(build()[expect("Hardcover: fetching data…", "Hardcover: hämtar data…")])
    end)

    for _, layout in ipairs({ "card", "row" }) do
        H.test("Hardcover " .. layout .. " goals in " .. lang, function()
            settings.simpleui_hc_cache_data, settings.simpleui_hc_layout = "fixture", layout
            goal = { description = "2026 Reading Goal", start_date = "2026-05-01",
                end_date = "2026-05-29", progress = 4, goal = 8, metric = "book" }
            local function shows(en, sv)
                local text = expect(en, sv)
                assert(build()[text], layout .. " is missing: " .. text)
            end
            shows("2026 Reading Goal", "Läsmål för 2026")
            shows("On track.", "I fas.")
            if layout == "card" then
                shows("4 of 8 books", "4 av 8 böcker")
                shows("1 May 2026 – 29 May 2026", "1 maj 2026 – 29 maj 2026")
            else
                shows("4 / 8 books", "4 / 8 böcker")
            end
            goal.progress = 6
            shows("2 books ahead of schedule.", "2 böcker före schemat.")
            goal.progress, goal.metric = 2, "page"
            shows("2 pages behind schedule.", "2 sidor efter schemat.")
            goal.end_date, goal.goal = "2026-05-10", 3
            shows("Ended – 1 page left", "Avslutad – 1 sida kvar")
            goal.description, goal.goal, goal.progress = "Höstens böcker", 1, 1
            shows("Höstens böcker", "Höstens böcker")
            shows("🎉 Goal achieved!", "🎉 Mål uppnått!")
            if layout == "card" then shows("1 of 1 page", "1 av 1 sida")
            else shows("1 / 1 page", "1 / 1 sida") end
        end)
    end
end
H.finish()
