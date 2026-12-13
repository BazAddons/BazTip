-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: the health bar on unit tooltips
--
-- The game hangs it below the tooltip, outside the frame. BazTip can move
-- it inside, along the bottom edge, with room made for it, or hide it -
-- for players only, or for everyone.
--
-- Hiding fades it rather than hiding it: the game shows and hides the bar
-- itself while it watches a unit's health, and fading leaves that alone.
---------------------------------------------------------------------------
local host = BazTip

local Bar = {}
host.HealthBar = Bar

-- Inside: the bar's gap from the tooltip's edges, and the room added
-- below the text to hold it.
local INSET, ROOM = 7, 10

local function Readable(value)
    return value ~= nil and not (issecretvalue and issecretvalue(value))
end

local function IsPlayer(tip)
    local ok, _, unit = pcall(tip.GetUnit, tip)
    if not (ok and Readable(unit)) then return false end
    local fine, player = pcall(UnitIsPlayer, unit)
    return fine and Readable(player) and player == true
end

local function Hidden(tip)
    local mode = host:Get("healthBar")
    if mode == "hide" then return true end
    if mode == "hidePlayers" then return IsPlayer(tip) end
    return false
end

local function ClearRoom(tip)
    if tip.bazTipBarRoom then
        tip.bazTipBarRoom = nil
        tip:SetPadding(0, 0)
    end
end

function Bar:Apply(tip)
    local bar = tip.StatusBar
    if not bar or (tip.IsForbidden and tip:IsForbidden()) then return end
    local hidden = Hidden(tip)
    bar:SetAlpha(hidden and 0 or 1)
    local inside = host:Get("healthBar") ~= "below" and not hidden and bar:IsShown()
    bar:ClearAllPoints()
    if inside then
        bar:SetPoint("BOTTOMLEFT", tip, "BOTTOMLEFT", INSET, INSET)
        bar:SetPoint("BOTTOMRIGHT", tip, "BOTTOMRIGHT", -INSET, INSET)
        tip.bazTipBarRoom = true
        tip:SetPadding(0, ROOM)
    else
        -- Where the game puts it.
        bar:SetPoint("TOPLEFT", tip, "BOTTOMLEFT", 2, -1)
        bar:SetPoint("TOPRIGHT", tip, "BOTTOMRIGHT", -2, -1)
        ClearRoom(tip)
    end
end

local watched = setmetatable({}, { __mode = "k" })

function Bar:Watch(tip)
    local bar = tip and tip.StatusBar
    if not bar or watched[tip] then return end
    watched[tip] = true
    bar:HookScript("OnShow", function() Bar:Apply(tip) end)
    bar:HookScript("OnHide", function() ClearRoom(tip) end)
    tip:HookScript("OnShow", function(self) Bar:Apply(self) end)
    tip:HookScript("OnHide", function(self) self.bazTipBarRoom = nil end)
end

function Bar:ApplyAll()
    for tip in pairs(watched) do
        if tip:IsShown() then self:Apply(tip) end
    end
end

host:OnInitialize(function()
    for _, name in ipairs({ "GameTooltip", "ItemRefTooltip" }) do Bar:Watch(_G[name]) end
    -- The tooltip can move from one unit to another while it stays open.
    if TooltipDataProcessor and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tip)
            if watched[tip] then Bar:Apply(tip) end
        end)
    end
end)

host:OnSettingChanged(function(key)
    if key == "healthBar" or key == "*" then Bar:ApplyAll() end
end)
