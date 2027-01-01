package.path = "./?.lua;./?/init.lua;" .. package.path
package.loaded["util"] = { trim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end }
package.loaded["ui/uimanager"] = {}
package.loaded["ui/widget/focusmanager"] = { extend = function(_, t) return t end }
package.loaded["infra/sui_aa_paint"] = {}
package.loaded["engines/sui_cover_warp"] = {}
package.loaded["engines/sui_cover_shadow"] = {}
package.loaded["engines/sui_cover_placeholder"] = {}
package.loaded["features/library/sui_cover_widgets"] = {}
package.loaded["features/sui_module_chrome"] = {}

local files = {
    "/books/one.epub",
    "/books/two.epub",
    "/books/three.epub",
    "/books/four.epub",
    "/books/five.epub",
    "/books/six.epub",
    "/books/seven.epub",
}

package.loaded["ffi/blitbuffer"] = {}
package.loaded["ui/bidi"] = {}
package.loaded["device"] = {
    screen = {
        getWidth = function() return 1000 end,
        getHeight = function() return 1400 end,
        scaleBySize = function(_self, value) return value end,
    },
}
package.loaded["ui/font"] = {}
package.loaded["ui/widget/container/centercontainer"] = {}
package.loaded["ui/widget/container/framecontainer"] = {}
package.loaded["ui/geometry"] = {}
package.loaded["ui/gesturerange"] = {}
package.loaded["ui/widget/container/inputcontainer"] = {}
package.loaded["infra/sui_overlap_group"] = {}
package.loaded["ui/widget/textboxwidget"] = {}
package.loaded["ui/widget/textwidget"] = {}
package.loaded["ui/widget/verticalgroup"] = {}
package.loaded["infra/sui_i18n"] = {
    translate = function(value) return value end,
    ngettext = function(one, many, count) return count == 1 and one or many end,
}
package.loaded["logger"] = { warn = function() end, dbg = function() end }
package.loaded["infra/sui_config"] = { declareTextVariants = function() end }
package.loaded["infra/sui_core"] = {
    PAD = 1,
    PAD2 = 1,
    SIDE_PAD = 0,
    getInnerW = function() return 1000 end,
    CLR_TEXT_SUB = 0,
}
package.loaded["infra/sui_store"] = {
    readSetting = function() return nil end,
    nilOrTrue = function() return true end,
}
package.loaded["features/sui_style"] = {}
package.loaded["integrations/sui_bookorbit_want"] = {
    getCachedFiles = function()
        local copy = {}
        for i, path in ipairs(files) do copy[i] = path end
        return copy
    end,
}

local CoverDeck = dofile("modules/module_coverdeck.lua")
local result = CoverDeck.getSourceFileList("bookorbit_want", {})
assert(#result == 7, "BookOrbit Cover Deck source must not be capped at five books")
for i, path in ipairs(files) do assert(result[i] == path) end

print("PASS 1  FAIL 0")
