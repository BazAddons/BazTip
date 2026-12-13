-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: every setting, in one spec
--
-- Each entry names its default here, beside the control that changes it.
---------------------------------------------------------------------------
local host = BazTip

local spec = { sections = {}, entries = {} }
host.settingsSpec = spec

local function Section(key, label, order) spec.sections[key] = { label = label, order = order } end

local order = 0
local function Add(section, key, label, kind, default, extra)
    order = order + 1
    local entry = extra or {}
    entry.key, entry.label, entry.type, entry.section, entry.order = key, label, kind, section, order
    if default ~= nil then
        host.defaults[key] = default
        entry.get = entry.get or function() return host:Get(key) end
        entry.set = entry.set or function(_, value) host:Set(key, value) end
    end
    spec.entries[#spec.entries + 1] = entry
    return entry
end

local function Button(section, key, label, func, extra)
    local entry = extra or {}
    entry.func = func
    return Add(section, key, label, "execute", nil, entry)
end

---------------------------------------------------------------------------
-- Look
---------------------------------------------------------------------------

Section("look", "Look", 1)
Add("look", "skin", "BazSkin look", "toggle", true, {
    desc = "Gives every tooltip the Baz Suite's slim copper border and dark fill. Untick to keep the game's own tooltip art; size and position settings still apply.",
})
Add("look", "scale", "Tooltip size", "slider", 1, { min = 0.5, max = 2, step = 0.05, format = "percent", live = true,
    desc = "How big tooltips are, text and all." })
Add("look", "bgOpacity", "Background opacity", "slider", 0.9, { min = 0, max = 1, step = 0.05, format = "percent", live = true,
    disabled = function() return not host:Get("skin") end,
    desc = "How solid the dark fill behind the text is. The border stays solid." })
Add("look", "textSize", "Text size", "slider", 1, { min = 0.7, max = 1.5, step = 0.05, format = "percent", live = true,
    desc = "Tooltip text on its own, without changing the tooltip's size." })

Add("look", "fontFace", "Font", "select", "baz", {
    values = function()
        local values = { game = "Game default" }
        for _, face in ipairs(host.Theme.FontFaces()) do values[face.key] = face.key == "baz" and "DorisPP (Baz Suite)" or face.label end
        return values
    end,
    desc = "The font for all tooltip text. DorisPP is only offered where it has the letters for your game's language.",
})
Add("look", "healthBar", "Health bar", "select", "inside", {
    values = { inside = "Inside the tooltip", below = "Below the tooltip (the game's way)", hidePlayers = "Hidden for players", hide = "Hidden" },
    sorting = { "inside", "below", "hidePlayers", "hide" },
    desc = "The health bar on tooltips for players and creatures. Inside puts it along the tooltip's bottom edge, within the border. "
        .. "Hidden for players keeps it for creatures and NPCs.",
})

---------------------------------------------------------------------------
-- Position
---------------------------------------------------------------------------

Section("position", "Position", 2)
Add("position", "anchor", "Show tooltips", "select", "default", {
    values = { default = "Where the game puts them", mouse = "At the mouse", custom = "Where I choose" },
    sorting = { "default", "mouse", "custom" },
    desc = "Where the game puts them: the bottom-right corner, or wherever you moved them in Edit Mode. "
        .. "At the mouse: next to your cursor. Where I choose: drag BazTip's marker anywhere. "
        .. "Tooltips that belong to a button, like an action button's, stay beside it either way.",
})
Add("position", "growFrom", "Grow from", "select", "auto", {
    values = {
        auto = "Automatic",
        TOPLEFT = "Top left (grows down and right)", TOP = "Top (grows down)", TOPRIGHT = "Top right (grows down and left)",
        LEFT = "Left (grows right)", CENTER = "Center (grows every way)", RIGHT = "Right (grows left)",
        BOTTOMLEFT = "Bottom left (grows up and right)", BOTTOM = "Bottom (grows up)", BOTTOMRIGHT = "Bottom right (grows up and left)",
    },
    sorting = { "auto", "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" },
    disabled = function() return host:Get("anchor") ~= "custom" end,
    desc = "Which point of the marker tooltips are pinned to; they grow away from it. "
        .. "Automatic picks the corner nearest the screen edge, so tooltips always grow towards the middle.",
})
Add("position", "locked", "Lock position", "toggle", true, {
    disabled = function() return host:Get("anchor") ~= "custom" end,
    desc = "Untick to show the marker. Drag it where you want tooltips, then right-click it or tick this again. "
        .. "Tooltips grow away from the screen edge nearest the marker. Also /baztip unlock.",
})
Button("position", "resetPosition", "Reset position", function() host.Position:Reset() end, {
    disabled = function() return host:Get("anchor") ~= "custom" end,
})
host.defaults.position = { point = "BOTTOMRIGHT", relativePoint = "BOTTOMRIGHT", x = -95, y = 110 }

---------------------------------------------------------------------------
-- Reset
---------------------------------------------------------------------------

Section("reset", "Start over", 90)
Button("reset", "resetAll", "Reset all BazTip settings", function() host:ResetSettings() end, {
    confirm = true, confirmText = "Reset every BazTip setting to its default? Your launcher choice is kept.",
})

host.defaults.fontFace = host.defaults.fontFace or "baz"
host:RegisterSettingsSpec(host.name, spec)
