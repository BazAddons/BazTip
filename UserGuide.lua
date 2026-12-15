-- SPDX-License-Identifier: MIT
---------------------------------------------------------------------------
-- BazTip: user manual
---------------------------------------------------------------------------
local host = BazTip

host:RegisterUserGuide(host.name, {
    title = "BazTip",
    intro = "Tooltips with a slim copper border, sized and placed where you want them.",
    pages = {
        { title = "Getting started", blocks = {
            { type = "lead", text = "BazTip restyles the game's tooltips. It doesn't add new ones or change what they say." },
            { type = "paragraph", text = "Every tooltip gets a slim copper border and a dark fill. That includes item, spell, unit and map tooltips, and tooltips from other addons too." },
            { type = "paragraph", text = "You choose how big they are, how solid the background is, the font and text size, what happens to the health bar, and where tooltips open." },
            { type = "h3", text = "Opening the settings" },
            { type = "list", items = {
                "Type **/baztip** or **/btip**.",
                "Click the BazTip minimap button, or pick BazTip from the addon compartment menu.",
                "Or go to Options > AddOns > BazTip > General.",
            } },
            { type = "note", style = "info", text = "Changes show up right away, even while you drag a slider. Hover something with the settings open to see the result." },
        } },

        { title = "Look", blocks = {
            { type = "paragraph", text = "The **Look** section sets how tooltips appear." },
            { type = "table", columns = { "Setting", "What it does" }, rows = {
                { "{setting:skin}", "The copper border and dark fill. Untick it to keep the game's own tooltip art." },
                { "{setting:scale}", "Makes the whole tooltip bigger or smaller, text and all. 50% to 200%." },
                { "{setting:bgOpacity}", "How solid the dark fill is. The border always stays solid." },
                { "{setting:textSize}", "Just the text, from 70% to 150%, without scaling the rest of the tooltip." },
            } },
            { type = "paragraph", text = "Size, font and position still work with {setting:skin} turned off. Only the border and fill go away." },
            { type = "note", style = "info", text = "{setting:bgOpacity} is grayed out while {setting:skin} is off, since there is no dark fill to change." },
            { type = "paragraph", text = "A small tooltip shown inside another one, like the item preview in some quest and reward tooltips, keeps the game's look and size so it fits its parent." },
        } },

        { title = "Font", blocks = {
            { type = "paragraph", text = "{setting:fontFace} picks the typeface for all tooltip text. It starts on DorisPP, BazTip's own font." },
            { type = "list", items = {
                "**Game default** - the game's normal tooltip font.",
                "**DorisPP** - only offered where it has the letters for your game's language.",
                "The game's other fonts, such as **Narrow**, **Morpheus** and **Skurri**, where your language supports them.",
            } },
            { type = "paragraph", text = "Fonts that would look the same as one already on the list are left off, so every choice is a real change." },
            { type = "note", style = "tip", text = "Want your own font? Make a folder named **Fonts** inside the BazTip addon folder and put a font file in it named **Custom.ttf**. Restart the game (a reload is not enough) and **Your own font** appears on the list. Keep a copy, since updating the addon can replace the folder." },
        } },

        { title = "Health bar", blocks = {
            { type = "paragraph", text = "Tooltips for players and creatures show a health bar. {setting:healthBar} decides where it goes." },
            { type = "table", columns = { "Choice", "Result" }, rows = {
                { "**Inside the tooltip**", "Along the bottom edge, inside the border. The tooltip grows a little to make room. This is the default." },
                { "**Below the tooltip (the game's way)**", "Hangs under the tooltip, outside the frame, as the game normally shows it." },
                { "**Hidden for players**", "No bar on other players. Creatures and NPCs keep theirs." },
                { "**Hidden**", "No health bar on any tooltip." },
            } },
            { type = "note", style = "tip", text = "**Hidden for players** is handy in cities, where you mostly hover players and their health rarely matters." },
        } },

        { title = "Where tooltips open", blocks = {
            { type = "paragraph", text = "The **Position** section sets where tooltips appear. {setting:anchor} has three choices." },
            { type = "table", columns = { "Choice", "Where they open" }, rows = {
                { "**Where the game puts them**", "The bottom-right corner, or wherever you moved tooltips in Edit Mode. The default." },
                { "**At the mouse**", "Right next to your cursor, following it as you move." },
                { "**Where I choose**", "Pinned to a spot you pick by dragging BazTip's marker." },
            } },
            { type = "note", style = "info", text = "This covers tooltips the game would put in its usual spot: units in the world, and most bag and map hovers. A tooltip that belongs to a button, like an action button's, still opens beside that button." },
        } },

        { title = "Placing tooltips yourself", blocks = {
            { type = "h4", text = "Moving the marker" },
            { type = "list", items = {
                "Set {setting:anchor} to **Where I choose**.",
                "Untick {setting:locked}. A small BazTip box appears on screen.",
                "Drag the box to where you want tooltips.",
                "Right-click the box, or tick {setting:locked} again, to lock it and hide it.",
            } },
            { type = "note", style = "tip", text = "Shortcut: type **/baztip unlock** or right-click the BazTip minimap button. Either one switches to **Where I choose** and shows the marker in one step. Right-click the minimap button again to lock." },
            { type = "h4", text = "Which way they grow" },
            { type = "paragraph", text = "{setting:growFrom} picks which point of the marker tooltips are pinned to. They grow away from that point. **Top left**, for example, grows down and to the right." },
            { type = "paragraph", text = "**Automatic** uses the marker's corner nearest the screen edge, so tooltips always grow toward the middle and never run off screen." },
            { type = "paragraph", text = "{setting:resetPosition} puts the marker back near the bottom-right corner." },
            { type = "caption", text = "{setting:growFrom}, {setting:locked} and {setting:resetPosition} only work while {setting:anchor} is set to **Where I choose**." },
        } },

        { title = "Launcher, commands and resetting", blocks = {
            { type = "h4", text = "Settings launcher" },
            { type = "paragraph", text = "{setting:launcherMode} chooses where BazTip's settings open from: the **Minimap button**, the **Addon compartment menu**, or **Off**. Slash commands always work, whatever you choose." },
            { type = "list", items = {
                "Left-click the button to open settings.",
                "Right-click it to start or stop moving tooltips.",
            } },
            { type = "h4", text = "Commands" },
            { type = "table", columns = { "Command", "What it does" }, rows = {
                { "**/baztip**", "Open settings. **/btip** works the same everywhere." },
                { "**/baztip unlock**", "Switch to **Where I choose** and show the marker." },
                { "**/baztip lock**", "Lock the marker and hide it." },
                { "**/baztip errors**", "Show any error reports, ready to copy and send in." },
                { "**/baztip help**", "List the commands." },
            } },
            { type = "h4", text = "Start over" },
            { type = "paragraph", text = "{setting:resetAll} puts everything back to its default, including the marker's spot. It asks first." },
            { type = "note", style = "info", text = "A reset keeps your {setting:launcherMode} choice, so the minimap button stays where you left it." },
        } },
    },
})
