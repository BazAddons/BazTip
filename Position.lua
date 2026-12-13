-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: where tooltips open
--
-- Only tooltips the game would put in its default spot are moved: the
-- ones that go through GameTooltip_SetDefaultAnchor (units in the world,
-- most bag and map hovers). A tooltip a button anchors beside itself
-- stays there.
---------------------------------------------------------------------------
local _, private = ...
local host = BazTip

local Position = {}
host.Position = Position

local POINTS = {
    TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
    RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}

-- The point of the marker a tooltip hangs from: the one chosen, or on
-- Automatic the corner nearest the screen edge, so tooltips grow towards
-- the middle and never off screen.
function Position:Corner()
    local chosen = host:Get("growFrom")
    if POINTS[chosen] then return chosen end
    local x, y = self.marker:GetCenter()
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    if not (x and y) then return "BOTTOMRIGHT" end
    local scale = self.marker:GetEffectiveScale() / UIParent:GetEffectiveScale()
    x, y = x * scale, y * scale
    return (y > h / 2 and "TOP" or "BOTTOM") .. (x > w / 2 and "RIGHT" or "LEFT")
end

function Position:CreateMarker()
    self.marker = host:CreateMarker({
        name = "BazTipMarker",
        title = "BazTip",
        strata = "DIALOG",
        fit = true,
        active = function() return host:Get("anchor") == "custom" end,
        watch = { "anchor" },
    })
end

function Position:Apply() self.marker:Apply() end
function Position:Reset() self.marker:Reset() end

-- Runs after the game has placed the tooltip in its default spot.
function Position.Place(tip, parent)
    if not tip or (tip.IsForbidden and tip:IsForbidden()) then return end
    local mode = host:Get("anchor")
    if mode == "mouse" then
        tip:SetOwner(parent, "ANCHOR_CURSOR")
    elseif mode == "custom" then
        local corner = Position:Corner()
        tip:ClearAllPoints()
        tip:SetPoint(corner, Position.marker, corner)
    end
end

host:OnInitialize(function()
    Position:CreateMarker()
    Position:Apply()
    hooksecurefunc("GameTooltip_SetDefaultAnchor", Position.Place)
    host:AddCommand("unlock", "show the marker to move tooltips", function()
        host:Set("anchor", "custom")
        host:Set("locked", false)
    end)
    host:AddCommand("lock", "hide the tooltip marker", function() host:Set("locked", true) end)
end)
