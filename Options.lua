-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: settings page
---------------------------------------------------------------------------
local host = BazTip

local INTRO = "Tooltips in the Baz Suite's look. Choose how big they are, how solid their background is, and where they open. "
    .. "Choose Where I choose under Position, then untick Lock position to drag them anywhere."

-- The shared builder carries the common option fields. Ordering and live
-- sliders live on our entries, so copy them across.
local function WithExtras(options)
    local byKey = {}
    for _, entry in ipairs(host.settingsSpec.entries) do byKey[entry.key] = entry end
    for key, widget in pairs(options.args or {}) do
        local entry = byKey[key]
        if entry and entry.sorting then widget.sorting = entry.sorting end
        if entry and entry.live then widget.live = true end
    end
    return options
end

function host:RegisterBlizzardSettings()
    if self.settingsRegistered then return end
    self.settingsRegistered = true
    self:RegisterOptionsTable(self.name, { name = "BazTip", type = "group", args = {} })
    self:AddToSettings(self.name, "BazTip")
    local key = self.name .. "-General"
    self:RegisterOptionsTable(key, function()
        return WithExtras(self:BuildOptionsTableFromSpec(self.name, { name = "General", headers = true, intro = INTRO }))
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
