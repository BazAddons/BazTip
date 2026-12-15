-- Loads BazTip the way the client would and drives it through its paths.
-- Run with: python tests/run.py
local function check(cond, message) if not cond then error(message, 2) end end

BazTip.AddToSettings = function() end
TestFire("ADDON_LOADED", "BazTip")
TestFire("PLAYER_LOGIN")
check(BazTip:IsReady(), "initialized")
check(SlashCmdList.BAZTIP, "slash command registered")

-- The settings page builds, with live sliders.
local page = BazTip._optionsTables["BazTip-General"]
check(page, "settings page registered")
local options = page.func()
check(options.args.scale and options.args.scale.live, "size slider is live")
check(options.args.anchor and options.args.launcherMode, "position and launcher settings shown")
check(BazTip._userGuides and BazTip._userGuides.BazTip and #BazTip._userGuides.BazTip.pages >= 5, "user manual written")
check(#BazTip:UserGuideProblems(BazTip.name) == 0, "every setting the manual names exists")

-- Known tooltips wear BazSkin; the game's frame art is faded out.
local Tips = BazTip.Tooltips
check(GameTooltip.NineSlice:GetAlpha() == 0, "game art faded on GameTooltip")
check(ShoppingTooltip2.NineSlice:GetAlpha() == 0, "comparison tooltips skinned")

-- A tooltip the game restyles later is picked up by the hook, and a
-- restyle (which shows the game's art again) keeps it faded.
SharedTooltip_SetBackdropStyle(TestLateTooltip)
check(TestLateTooltip.NineSlice:GetAlpha() == 0, "later tooltip skinned")
SharedTooltip_SetBackdropStyle(GameTooltip)
check(GameTooltip.NineSlice:GetAlpha() == 0, "restyle keeps the game art faded")

-- Embedded tooltips (inside another tooltip) are left alone.
local embedded = CreateFrame("GameTooltip", "TestEmbedded", GameTooltip)
embedded.NineSlice = CreateFrame("Frame", nil, embedded)
embedded.IsEmbedded = true
SharedTooltip_SetBackdropStyle(embedded, nil, true)
check(embedded.NineSlice:GetAlpha() ~= 0 and embedded:GetScale() == 1, "embedded tooltip untouched")

-- Size and turning the look off.
BazTip:Set("scale", 1.25)
check(GameTooltip:GetScale() == 1.25, "size applied")
BazTip:Set("skin", false)
check(GameTooltip.NineSlice:GetAlpha() == 1, "game art back when the look is off")
BazTip:Set("skin", true)
check(GameTooltip.NineSlice:GetAlpha() == 0, "look back on")

-- Text size scales from the game's sizes and never compounds.
BazTip:Set("textSize", 1.5)
BazTip:Set("textSize", 1.5)
check(select(2, GameTooltipHeaderText:GetFont()) == 21, "header text 14 -> 21")
check(select(2, GameTooltipText:GetFont()) == 18, "body text 12 -> 18")
BazTip:Set("textSize", 1)
check(select(2, GameTooltipText:GetFont()) == 12, "text size restored")

-- Font: DorisPP by default, the game's own on request.
check(options.args.fontFace, "font choice shown")
local face = GameTooltipText:GetFont()
check(face:find("DORISBR"), "tooltips use DorisPP: " .. tostring(face))
BazTip:Set("fontFace", "game")
check(GameTooltipText:GetFont() == "Fonts\\FRIZQT__.TTF", "game font restored")
BazTip:Set("fontFace", "baz")

-- Health bar: inside by default, with room made for it.
local bar = GameTooltip.StatusBar
GameTooltip:Show()
TestTooltipUnit = "player"
bar:Show()
BazTip.HealthBar:Apply(GameTooltip)
check(bar:GetPoint(1) == "BOTTOMLEFT" and GameTooltip.padding == 10 and bar:GetAlpha() == 1, "bar inside the tooltip")
BazTip:Set("healthBar", "below")
check(bar:GetPoint(1) == "TOPLEFT" and GameTooltip.padding == 0, "bar below, room removed")
BazTip:Set("healthBar", "hidePlayers")
check(bar:GetAlpha() == 0 and GameTooltip.padding == 0, "hidden on a player")
TestTooltipUnit = "npc"
BazTip.HealthBar:Apply(GameTooltip)
check(bar:GetAlpha() == 1 and GameTooltip.padding == 10, "kept, inside, on a creature")
BazTip:Set("healthBar", "hide")
check(bar:GetAlpha() == 0 and GameTooltip.padding == 0, "hidden for everyone")
BazTip:Set("healthBar", "inside")
bar:Hide(); bar.scripts.OnHide(bar)
check(GameTooltip.padding == 0, "bar hidden: its room removed")
GameTooltip.padding = 33 -- an item tooltip's own padding
BazTip.HealthBar:Apply(GameTooltip)
check(GameTooltip.padding == 33, "no bar: the game's padding is left alone")
GameTooltip:Hide()

-- Position: the game's spot by default.
local owner = CreateFrame("Frame", "TestOwner", UIParent)
GameTooltip_SetDefaultAnchor(GameTooltip, owner)
check(GameTooltip.anchor == "ANCHOR_NONE" and GameTooltip:GetPoint(1) == "BOTTOMRIGHT", "default spot kept")

-- At the mouse.
BazTip:Set("anchor", "mouse")
GameTooltip_SetDefaultAnchor(GameTooltip, owner)
check(GameTooltip.anchor == "ANCHOR_CURSOR" and GameTooltip.owner == owner, "follows the mouse")

-- Where I choose: hangs from the marker's corner nearest the screen edge.
BazTip:Set("anchor", "custom")
local marker = BazTip.Position.marker
check(not marker.box:IsShown(), "marker hidden while locked")
SlashCmdList.BAZTIP("unlock")
check(marker.box:IsShown() and not BazTip:Get("locked"), "unlock shows the marker")
check(marker:GetWidth() >= marker.box.hint:GetStringWidth() + 20, "marker fits its hint")
GameTooltip_SetDefaultAnchor(GameTooltip, owner)
local point, relativeTo, relativePoint = GameTooltip:GetPoint(1)
check(point == "BOTTOMLEFT" and relativeTo == marker and relativePoint == "BOTTOMLEFT", "hangs from the marker's lower-left corner")
check(GameTooltip:GetNumPoints() == 1, "game's own point cleared")
BazTip:Set("growFrom", "TOPRIGHT")
GameTooltip_SetDefaultAnchor(GameTooltip, owner)
check(GameTooltip:GetPoint(1) == "TOPRIGHT" and select(3, GameTooltip:GetPoint(1)) == "TOPRIGHT", "grows from the chosen corner")
BazTip:Set("growFrom", "BOTTOM")
GameTooltip_SetDefaultAnchor(GameTooltip, owner)
check(GameTooltip:GetPoint(1) == "BOTTOM", "grows from an edge")
check(#BazTip.settingsSpec.entries > 0, "spec")
for _, entry in ipairs(BazTip.settingsSpec.entries) do
    if entry.key == "growFrom" then check(#entry.sorting == 10, "ten grow-from choices") end
end
BazTip:Set("growFrom", "auto")
marker.scripts.OnMouseUp(marker, "RightButton")
check(BazTip:Get("locked") and not marker.box:IsShown(), "right-click locks")

-- Dragging saves the spot; reset brings back the default.
marker:ClearAllPoints()
marker:SetPoint("CENTER", UIParent, "CENTER", 10, 20)
marker.scripts.OnDragStop(marker)
check(BazTip:Get("position").x == 10, "dragged spot saved")
BazTip.Position:Reset()
check(BazTip:Get("position").point == "BOTTOMRIGHT" and BazTip:Get("position") ~= BazTip.defaults.position, "reset copies the default")

-- Launcher right-click toggles moving.
BazTip.launcher.options.click("RightButton")
check(marker.box:IsShown(), "launcher right-click unlocks")
BazTip.launcher.options.click("RightButton")
check(not marker.box:IsShown(), "and locks again")

-- Reset all.
BazTip:ResetSettings()
check(BazTip:Get("anchor") == "default" and GameTooltip:GetScale() == 1, "reset all")

print("smoke test passed")
