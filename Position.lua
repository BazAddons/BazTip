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
local Skin = private.BazSkin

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
    local marker = CreateFrame("Frame", "BazTipMarker", UIParent)
    marker:SetFrameStrata("DIALOG")
    marker:SetMovable(true)
    marker:SetClampedToScreen(true)
    marker:RegisterForDrag("LeftButton")
    marker:SetScript("OnDragStart", function(frame) frame:StartMoving() end)
    marker:SetScript("OnDragStop", function(frame)
        frame:StopMovingOrSizing()
        local point, _, relativePoint, x, y = frame:GetPoint(1)
        host:Set("position", { point = point, relativePoint = relativePoint, x = x, y = y })
    end)
    marker:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then host:Set("locked", true) end
    end)
    Skin.CreateBorder(marker, { fillAlpha = 0.9 })
    marker.title = marker:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    marker.title:SetPoint("CENTER", 0, 8)
    marker.title:SetText("BazTip")
    marker.hint = marker:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    marker.hint:SetPoint("TOP", marker.title, "BOTTOM", 0, -4)
    marker.hint:SetText("Drag to move  ·  Right-click to lock")
    self.marker = marker
    self:Fit()
end

-- Wide and tall enough for its text in whatever font it is drawn in.
function Position:Fit()
    local marker = self.marker
    local width = math.max(marker.title:GetStringWidth(), marker.hint:GetStringWidth())
    local height = marker.title:GetStringHeight() + marker.hint:GetStringHeight() + 4
    marker:SetSize(math.ceil(width) + 40, math.max(56, math.ceil(height) + 28))
end

function Position:Apply()
    local marker = self.marker
    local pos = host:Get("position")
    marker:ClearAllPoints()
    marker:SetPoint(pos.point or "BOTTOMRIGHT", UIParent, pos.relativePoint or pos.point or "BOTTOMRIGHT", pos.x or 0, pos.y or 0)
    local unlocked = host:Get("anchor") == "custom" and not host:Get("locked")
    marker:EnableMouse(unlocked)
    marker:SetShown(unlocked)
    if unlocked then self:Fit() end
end

function Position:Reset()
    host:Set("position", host.Copy(host.defaults.position))
end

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

local WATCH = { anchor = true, locked = true, position = true, ["*"] = true }
host:OnSettingChanged(function(key)
    if WATCH[key] and Position.marker then Position:Apply() end
end)
