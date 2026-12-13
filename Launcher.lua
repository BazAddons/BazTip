-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: where its settings open from (BazLib's launcher): a minimap
-- button, the addon compartment menu, or off.
---------------------------------------------------------------------------
local _, private = ...
local host = BazTip
host.launcher = private.BazLauncher:Create({
    name = "BazTip", icon = "Interface\\Icons\\INV_Misc_Note_01",
    version = function() return host.version end,
    store = function() return BazTipDB end,
    click = function(button)
        if button == "RightButton" then
            local unlocked = host:Get("anchor") == "custom" and not host:Get("locked")
            if unlocked then host:Set("locked", true) else host:Set("anchor", "custom"); host:Set("locked", false) end
        else
            host:ShowOptions()
        end
    end,
    hints = { "Click for settings", "Right-click to move tooltips" },
})
host.launcher:AddToSettings(host.settingsSpec)
host:OnInitialize(function() host.launcher:Initialize() end)
