-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: settings page
---------------------------------------------------------------------------
local host = BazTip

local INTRO = "Tooltips with a slim copper border. Choose how big they are, how solid their background is, and where they open. "
    .. "Choose Where I choose under Position, then untick Lock position to drag them anywhere."

function host:RegisterBlizzardSettings()
    if self.settingsRegistered then return end
    self.settingsRegistered = true
    self:RegisterOptionsTable(self.name, { name = "BazTip", type = "group", args = {} })
    self:AddToSettings(self.name, "BazTip")
    local key = self.name .. "-General"
    self:RegisterOptionsTable(key, function()
        return self:BuildOptionsTableFromSpec(self.name, { name = "General", headers = true, intro = INTRO })
    end)
    self:AddToSettings(key, "General", self.name, 1)
end

function host:ShowOptions()
    self:OpenOptionsPanel(self.name)
end

host:OnInitialize(function() host:RegisterBlizzardSettings() end)

-- Keep an open settings page in step with changes made elsewhere
-- (slash commands, dragging the marker).
host:OnSettingChanged(function()
    if host.RefreshVisibleOptions then host:RefreshVisibleOptions() end
end)
