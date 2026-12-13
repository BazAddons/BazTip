-- SPDX-License-Identifier: GPL-2.0-or-later
---------------------------------------------------------------------------
-- BazTip: host
--
-- Saved settings, slash commands and start-up come from BazLib's BazHost.
-- Tooltips.lua gives the game's tooltips the BazSkin look; Position.lua
-- decides where they open.
---------------------------------------------------------------------------
local _, private = ...
BazTip = private.BazHost:Create({
    title = "BazTip",
    db = "BazTipDB",
    slash = { "/baztip", "/btip" },
})
