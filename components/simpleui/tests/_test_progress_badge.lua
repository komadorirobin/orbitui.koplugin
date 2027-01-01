package.path = "./?.lua;./?/init.lua;" .. package.path
package.loaded.logger = { warn=function() end }

local function widget(_self, opts) return opts end
package.loaded["infra/sui_i18n"] = { translate = function(s) return s end }
for _, name in ipairs({
    "ui/bidi", "ffi/blitbuffer", "ui/widget/container/centercontainer",
    "ui/font", "ui/widget/container/framecontainer", "ui/geometry",
    "ui/widget/linewidget", "infra/sui_overlap_group", "ui/size",
    "ui/widget/textboxwidget", "ui/widget/textwidget", "ui/widget/verticalgroup",
    "ui/widget/verticalspan", "libs/libkoreader-lfs", "util", "infra/sui_config",
    "ui/widget/imagewidget", "ui/rendertext", "ui/uimanager",
}) do
    package.loaded[name] = { new = widget }
end
package.loaded["device"] = { screen = { scaleBySize = function(_self, value) return value end } }
package.loaded["features/sui_style"] = { BADGE_BORDER_SZ = 2, PROGRESS_BAR_H = 4,
    coverShadowOffset = function() return 0 end }
local library_color = "dark"
package.loaded["features/sui_cover_elements"] = { getColor = function() return library_color end }
local calls, last_desc = 0, nil
package.loaded["features/library/sui_foldercovers"] = {
    getBadgeColorProgress = function() return library_color end,
}
package.loaded["features/library/sui_cover_widgets"] = {
    PROGRESS_INSET = 0.09,
    buildProgressBadgeDesc = function(size, status, percent, color)
        calls = calls + 1
        last_desc = { size = size, status = status, percent = percent, color = color }
        return last_desc
    end,
    buildProgressBadgeWidget = function(desc)
        return { desc = desc, getSize = function() return { w = desc.size, h = desc.size + 2 } end }
    end,
}

package.loaded["infra/sui_config"].onBookInfoChanged = function() end
local Shared = dofile("modules/module_books_shared.lua")
-- Rotating a cover paints this entire framed widget into the requested slot.
local style = package.loaded["features/sui_style"]
style.COLOR = { text_primary = "black" }
local config = package.loaded["infra/sui_config"]
for _, border in ipairs({ 1, 2, 3 }) do
    style.BADGE_BORDER_SZ = border
    config.getStretchedCoverBB = function(_, w, h)
        assert(w == 100 - 2 * border and h == 150 - 2 * border)
        return {}
    end
    local frame = Shared.getBookCover("book.epub", 100, 150)
    assert(frame[1].width + 2 * frame.bordersize == frame.dimen.w)
    assert(frame[1].height + 2 * frame.bordersize == frame.dimen.h)
end
style.BADGE_BORDER_SZ = 2

local cover = {}
assert(Shared.applyProgressBadge(cover, { percent = 0 }, 100, 150) == cover)
assert(calls == 0, "unread covers must not gain a badge")

local progress = { percent = 0.52, status = "reading" }
local result = Shared.applyProgressBadge(cover, progress, 100, 150)
assert(result[1] == cover and result.dimen.w == 100 and result.dimen.h == 150)
assert(last_desc.size == 14 and last_desc.color == "dark")
assert(result[2][1].overlap_offset[1] == 77 and result[2][1].overlap_offset[2] == 0)

library_color = "light"
Shared.buildProgressBadgeWidget(progress, 20)
assert(last_desc.color == "light", "unset color follows the library")
Shared.buildProgressBadgeWidget(progress, 20, "dark")
assert(last_desc.color == "dark", "explicit color overrides the library")
Shared.buildProgressBadgeWidget(progress, 20, "light")
assert(last_desc.color == "light")

for _, status in ipairs({ "complete", "abandoned" }) do
    assert(Shared.buildProgressBadgeWidget({ percent = 0, status = status }, 14))
    assert(last_desc.status == status, "terminal status must reach the badge builder")
end

result = Shared.applyProgressBadge(cover, progress, 30, 120, nil, 100, 150)
assert(last_desc.size == 11, "peek badge uses full cover dimensions, not its narrow crop")
assert(result[2][1].overlap_offset[1] == 12 and result[2][1].overlap_offset[2] == 0)

local CW = package.loaded["features/library/sui_cover_widgets"]
local real_builder = CW.buildProgressBadgeWidget
CW.buildProgressBadgeWidget = function() return nil end
assert(Shared.applyProgressBadge(cover, progress, 100, 150) == cover)
CW.buildProgressBadgeWidget = real_builder

print("PASS shared progress badges")
