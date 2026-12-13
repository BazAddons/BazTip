-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: host
--
-- Saved settings, slash commands and start-up. Tooltips.lua gives the
-- game's tooltips the BazSkin look; Position.lua decides where they open.
---------------------------------------------------------------------------
local addonName, private = ...
BazTip = {}
local host = BazTip
host.name = addonName

local function Metadata(field)
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or _G.GetAddOnMetadata
    return get and get(addonName, field)
end
host.version = Metadata("Version") or "dev"

local initialized = false
local loginCallbacks = {}
function host:QueueForLogin(callback)
    if initialized then callback() else loginCallbacks[#loginCallbacks + 1] = callback end
end

host.fontSettings = {}
private.BazSettings:Install(host, { addonName = addonName, fontSettings = host.fontSettings })
host.Theme = host.Skin.Theme

---------------------------------------------------------------------------
-- Saved settings
---------------------------------------------------------------------------

-- Filled by Settings.lua, beside the control that changes each one.
host.defaults = {}

local function Copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = Copy(item) end
    return result
end
host.Copy = Copy

function host:Get(key)
    local db = BazTipDB
    local value = db and db[key]
    if value == nil then return self.defaults[key] end
    return value
end

local listeners = {}
function host:OnSettingChanged(callback) listeners[#listeners + 1] = callback end

function host:Set(key, value)
    BazTipDB[key] = value
    if key == "fontFace" then self.fontSettings.fontFace = value; self.Theme.RefreshFontObjects() end
    for _, callback in ipairs(listeners) do callback(key, value) end
end

function host:ResetSettings()
    local keep = { launcherMode = BazTipDB.launcherMode, minimap = BazTipDB.minimap, minimapAngle = BazTipDB.minimapAngle }
    wipe(BazTipDB)
    for key, value in pairs(keep) do BazTipDB[key] = value end
    for key, value in pairs(self.defaults) do BazTipDB[key] = Copy(value) end
    self.fontSettings.fontFace = BazTipDB.fontFace
    self.Theme.RefreshFontObjects()
    for _, callback in ipairs(listeners) do callback("*") end
end

---------------------------------------------------------------------------
-- Suite plumbing expected by the shared settings library
---------------------------------------------------------------------------

local moduleInfo = { config = { title = "BazTip" } }
function host:GetModule(name)
    if name == addonName then return moduleInfo end
end

function host:Print(message)
    print("|cffffcc66BazTip|r: " .. tostring(message))
end

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------

host.commands = {}
function host:AddCommand(name, desc, handler)
    self.commands[name] = { desc = desc, handler = handler }
end

function host:Command(message)
    local command, rest = (message or ""):match("^%s*(%S*)%s*(.-)%s*$")
    command = (command or ""):lower()
    if command == "" or command == "settings" or command == "options" then return self:ShowOptions() end
    local entry = self.commands[command]
    if entry then return entry.handler(rest) end
    self:Print("Commands:")
    local names = {}
    for name in pairs(self.commands) do names[#names + 1] = name end
    table.sort(names)
    print("  |cffffd100/baztip|r  open settings")
    for _, name in ipairs(names) do
        print(("  |cffffd100/baztip %s|r  %s"):format(name, self.commands[name].desc))
    end
end

---------------------------------------------------------------------------
-- Start-up
---------------------------------------------------------------------------

local initializers = {}
function host:OnInitialize(callback) initializers[#initializers + 1] = callback end

function host:Initialize()
    if initialized then return end
    BazTipDB = type(BazTipDB) == "table" and BazTipDB or {}
    for key, value in pairs(self.defaults) do
        if BazTipDB[key] == nil or type(BazTipDB[key]) ~= type(value) then BazTipDB[key] = Copy(value) end
    end
    self.fontSettings.fontFace = BazTipDB.fontFace
    self.Theme.RefreshFontObjects()
    initialized = true

    SLASH_BAZTIP1, SLASH_BAZTIP2 = "/baztip", "/btip"
    SlashCmdList.BAZTIP = function(msg) self:Command(msg) end

    for _, callback in ipairs(initializers) do callback() end
    for _, callback in ipairs(loginCallbacks) do callback() end
    loginCallbacks = {}
end

function host:IsReady() return initialized end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" or (event == "ADDON_LOADED" and name == addonName and IsLoggedIn()) then
        host:Initialize()
    end
end)
