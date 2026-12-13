-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: the BazSkin look on the game's tooltips
--
-- Every tooltip built from the game's shared template draws its frame
-- through SharedTooltip_SetBackdropStyle, on load and again each time it
-- hides. Hooking that reaches all of them, including tooltips from addons
-- that load later. The game's frame art (the NineSlice) is faded out
-- rather than hidden, because the game shows it again on every restyle;
-- BazSkin's border is drawn underneath the text in its place.
---------------------------------------------------------------------------
local _, private = ...
local host = BazTip
local Skin = private.BazSkin

local Tips = {}
host.Tooltips = Tips

-- Tooltips that exist before BazTip loads and may not restyle again
-- before they are first seen.
local KNOWN = {
    "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2",
    "ItemRefShoppingTooltip1", "ItemRefShoppingTooltip2", "NamePlateTooltip",
    "SmallTextTooltip", "WorldMapTooltip",
}

-- The game's tooltip fonts, and their sizes as the game set them.
local FONTS = { "GameTooltipHeaderText", "GameTooltipText", "GameTooltipTextSmall" }
local baseFonts = {}

local skinned = setmetatable({}, { __mode = "k" })

local function IsTooltip(tip)
    return type(tip) == "table" and tip.GetObjectType and tip:GetObjectType() == "GameTooltip"
        and tip.NineSlice and not (tip.IsForbidden and tip:IsForbidden())
end

-- Draws one tooltip the way the settings say.
function Tips:Refresh(tip)
    local border = skinned[tip]
    if not border then return end
    local embedded = tip.IsEmbedded == true
    local on = host:Get("skin") and not embedded
    tip.NineSlice:SetAlpha(on and 0 or 1)
    border:SetShown(on)
    if on then
        border:SetFrameLevel(tip:GetFrameLevel())
        border:SetLook(1, host:Get("bgOpacity"))
    end
    local scale = host:Get("scale")
    if not embedded and tip:GetScale() ~= scale then tip:SetScale(scale) end
end

function Tips:Skin(tip)
    if skinned[tip] or not IsTooltip(tip) then return end
    skinned[tip] = Skin.CreateBorder(tip, { fillAlpha = host:Get("bgOpacity") })
    tip:HookScript("OnShow", function(self) Tips:Refresh(self) end)
    self:Refresh(tip)
end

function Tips:RefreshAll()
    for tip in pairs(skinned) do self:Refresh(tip) end
end

-- The chosen font's file, or nil for the game's own.
function Tips:FontFile()
    local key = host:Get("fontFace")
    if key == "game" then return nil end
    for _, face in ipairs(host.Theme.FontFaces()) do
        if face.key == key then return face.path end
    end
end

-- Tooltip text, sized from the game's own sizes so changes never compound.
function Tips:ApplyFonts()
    local factor = host:Get("textSize")
    local chosen = self:FontFile()
    for _, name in ipairs(FONTS) do
        local font = _G[name]
        if font and font.GetFont then
            if not baseFonts[name] then baseFonts[name] = { font:GetFont() } end
            local file, size, flags = unpack(baseFonts[name])
            if file and size then
                local scaled = math.floor(size * factor + 0.5)
                if not (chosen and font:SetFont(chosen, scaled, flags or "")) then
                    font:SetFont(file, scaled, flags or "")
                end
            end
        end
    end
end

host:OnInitialize(function()
    for _, name in ipairs(KNOWN) do Tips:Skin(_G[name]) end
    hooksecurefunc("SharedTooltip_SetBackdropStyle", function(tip)
        if not IsTooltip(tip) then return end
        if skinned[tip] then Tips:Refresh(tip) else Tips:Skin(tip) end
    end)
    Tips:ApplyFonts()
end)

local LOOK = { skin = true, scale = true, bgOpacity = true, ["*"] = true }
host:OnSettingChanged(function(key)
    if LOOK[key] then Tips:RefreshAll() end
    if key == "textSize" or key == "fontFace" or key == "*" then Tips:ApplyFonts() end
end)
