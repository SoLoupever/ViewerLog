# ViewerLog API

ViewerLog stores data for every character on the account and shares it through one global table, `ViewerLogAPI`. The core provides characters, settings and storage. Optional `ViewerLog_*` modules add their own functions to the same table.

This reference covers API version **2** (`ViewerLogAPI.API_VERSION`), which increases on every breaking change to the API or to the saved data format.

- [Getting started](#getting-started)
- [Rules](#rules)
- [Core functions](#core-functions)
- [Events](#events)
- [Module functions](#module-functions)
- [Character data](#character-data)
- [Settings](#settings)
- [Writing a module](#writing-a-module)
- [Slash commands](#slash-commands)

## Getting started

Declare ViewerLog in your `.toc` so that it loads first. List each module you use as well.

```toc
## OptionalDeps: ViewerLog, ViewerLog_Items, ViewerLog_Monnaie
```

Use `RequiredDeps` instead if your addon cannot work without ViewerLog.

```lua
local VL = _G.ViewerLogAPI
if not VL or VL.API_VERSION < 2 then return end

-- Print the level and gold of every known character.
VL.ForEachCharacter(function(charName, realmName, charData)
    local gold = VL.GetGold and VL.GetGold(charName, realmName) or 0
    print(charName, realmName, charData.level or "?", GetMoneyString(gold))
end)
```

## Rules

- **Call functions with a dot**, not a colon: `VL.GetCharacter(...)`.
- **Do not modify returned tables.** They are the saved data itself, not copies. The exceptions are your own `GetModuleData` table and fields your module owns.
- **Test module functions before calling them.** They are `nil` when the module is missing or disabled.
- **Expect missing fields.** Data appears only after a character has logged in with the matching module, and some of it needs a window to be opened (bank, mailbox, auction house, profession).
- **Names are as the game returns them:** `UnitName("player")` and `GetRealmName()`, including spaces in realm names. A character key is `"Name@Realm"`.

## Core functions

Always available once ViewerLog is loaded.

### State

| Function | Returns | Description |
|---|---|---|
| `API_VERSION` | number | API version. This is a value, not a function. |
| `IsReady()` | boolean | True once the database table exists. |
| `OpenOptionsPanel()` | nothing | Opens the settings panel. Does nothing before `PLAYER_LOGIN`. |
| `GetSetting(key)` | any or nil | Reads a [setting](#settings), or its default value. |

### Characters

| Function | Returns | Description |
|---|---|---|
| `GetAllCharacters()` | string[] | Keys of all known characters, unsorted. |
| `ForEachCharacter(cb)` | nothing | Calls `cb(charName, realmName, charData)` for each character, unsorted. |
| `GetCharacter(charName, realmName)` | charData or nil | Looks up one character. |
| `GetCharacterByKey(key)` | charData or nil | Same, from a `"Name@Realm"` key. `key` must be a string. |
| `GetCurrentCharacterKey()` | string or nil | Key of the logged-in character. |
| `GetCurrentCharData()` | charData, realmName, charName | Data of the logged-in character, **created if missing**. Returns nil if the name or realm is not known yet. |
| `EnsureCharacter(charName, realmName)` | charData or nil | Like `GetCharacter`, but **creates** an empty character if unknown. Meant for data imports. |
| `DeleteCharacter(realmName, charName)` | boolean | **Permanently deletes** a character and fires `CHARACTER_DELETED`. Returns false if it was not found. |
| `GetReputations(charName, realmName)` | table or nil | Reputations by faction ID. Filled by [ViewerLog_Reput](#viewerlog_reput). |
| `IsRealm(key, value)` | boolean | True if a root entry of `ViewerLogDB` is a realm. Rarely needed: use `ForEachCharacter`. |

> `DeleteCharacter` takes the **realm first**. `GetCharacter` and `EnsureCharacter` take the character first.

### Storage

`GetModuleData(name)` returns a persistent table reserved for one module, created on first use. It returns nil if `name` is not a non-empty string. Use your addon name to avoid collisions; `guild`, `housing`, `items` and `monnaie` are already taken.

```lua
local store = VL.GetModuleData("MyAddon")
store.lastRun = time()
```

### Localization

| Function | Returns | Description |
|---|---|---|
| `GetLang()` | string | Client locale, such as `"enUS"`. |
| `NewTranslator(tag, locales)` | function | Creates a function that translates a key using your own tables. |
| `L(key)` | string | Translates one of ViewerLog's own texts. |

A translator looks in the client locale, then in `enUS`, and finally returns `"[tag:key]"`.

```lua
local L = VL.NewTranslator("MyAddon", {
    enUS = { HELLO = "Hello" },
    frFR = { HELLO = "Bonjour" },
})
print(L("HELLO"))
```

## Events

`RegisterCallback(event, fn)` calls `fn` each time the event fires. It returns true, or false if an argument has the wrong type. Unknown event names are accepted but never fire. Callbacks cannot be removed. An error in one callback does not stop the others.

| Event | Arguments | Fired |
|---|---|---|
| `CHARACTER_DELETED` | `realmName, charName` | After a character has been deleted. |

```lua
VL.RegisterCallback("CHARACTER_DELETED", function(realmName, charName)
    print(charName .. "@" .. realmName .. " was deleted")
end)
```

## Module functions

### ViewerLog_Items

Bags, banks, mail, auctions and the item index.

| Function | Returns | Description |
|---|---|---|
| `GetBags(charName, realmName)` | container or nil | Bags 0 to 5. |
| `GetBank(charName, realmName)` | container or nil | Character bank tabs. |
| `GetWarbandBank()` | container or nil | Warband bank tabs. |
| `GetMailInfo(charName, realmName)` | table or nil | `{ count, expiresAt }`. `count` is the number of attached stacks; `expiresAt` is when the first mail expires (Unix time). |
| `GetTooltipEntry(itemID)` | entry or nil | Who owns an item. Refreshes the index first if needed. **Use this one.** |
| `GetInventoryInfo(itemID)` | entry or nil | Same entry without refreshing, so it can be missing or out of date. |
| `RegisterIndexSource(name, rebuild)` | boolean | Adds your own item source to the index. |
| `InvalidateIndex(sources)` | nothing | Marks sources to rebuild, for example `{ warband = true }`. Built-in names are `chars` and `warband`; ViewerLog_Guild adds `guild`. |
| `RefreshIndex()` | nothing | Marks every source to rebuild. |
| `ScanItems()` | nothing | Scans bags, and any bank that is currently open. |

A **container** is `container[bagID][slot] = { id, count, link }`. Empty slots are absent.

An **index entry** has this shape:

```lua
{
    chars = {
        ["Name@Realm"] = {
            char, realm, class, faction,
            bagCount, bankCount, mailCount, auctionCount,
        },
    },
    warbandCount = 0,
    sources = {                 -- nil if no custom source holds the item
        MySource = {
            total  = 12,
            labels = { ["Vault 1"] = 12 },  -- nil if no label was given
        },
    },
}
```

To add a source, call `add(itemID, count, label)` for every item. `label` is optional.

```lua
VL.RegisterIndexSource("MySource", function(add)
    for itemID, count in pairs(myItems) do
        add(itemID, count, "Vault 1")
    end
end)

-- When myItems changes:
VL.InvalidateIndex({ MySource = true })
```

### ViewerLog_CharState

| Function | Returns | Description |
|---|---|---|
| `GetEstimatedRestedPct(charName, realmName)` | number or nil | Estimated rested XP, from 0 to 150 percent of the level. Includes offline gains if the character logged out in a rest area. Nil if unknown or empty. |

### ViewerLog_Monnaie

Gold and currencies. Amounts of gold are in copper.

| Function | Returns | Description |
|---|---|---|
| `GetGold(charName, realmName)` | number | Character gold. 0 if unknown. |
| `GetWarbandGold()` | number | Warband bank gold. 0 if unknown. |
| `GetCurrencies(charName, realmName)` | table or nil | `[currencyID] = { name, quantity, icon, updatedAt }`. |
| `ScanCurrencies(debounce)` | nothing | Scans the current character now, or after 1.5 s if `debounce` is true. |

### ViewerLog_Reput

| Function | Returns | Description |
|---|---|---|
| `GetBestReputationCharacter(factionID)` | charName, realmName, class, reputation | Most advanced character for a faction. Nil if none is known. |
| `ScanReputations(debounce, full)` | nothing | Without arguments, runs a full scan immediately. If `debounce` is true, waits 2 s, then refreshes known factions; `full` forces a full scan. |

Read the data with the core function `GetReputations`. Each entry contains:

| Field | Description |
|---|---|
| `name`, `updatedAt` | Faction name, and time of the last change. |
| `reaction`, `standing`, `bottom`, `top` | Standing level (1 to 8), current value, and bounds of that level. |
| `isAccountWide` | True if shared by the whole account. |
| `expansionGroup`, `expansionOrder` | Header the faction is listed under, and its position. |
| `isMajor`, `isUnlocked`, `renown`, `renownEarned`, `renownCap`, `maxRenown` | Renown factions only. |
| `paragonValue`, `paragonCap`, `paragonLevel`, `paragonReady` | Paragon factions only. `paragonReady` means that a reward is waiting. |

### ViewerLog_Professions

| Function | Returns | Description |
|---|---|---|
| `RegisterProfessionsCallback(fn)` | nothing | Calls `fn()` without arguments after each profession scan. An error in `fn` is not caught. |
| `ScanBasicProfessions()` | nothing | Updates profession names and ranks. |
| `ScanAllProfessions()` | nothing | Also updates expansion tiers. Details need an open profession window. |
| `GetWoodCounts()` | total, byItem | Lumber in the current character's bags and the Warband bank. `byItem` is `[itemID] = count`. Needs ViewerLog_Items. |
| `GetWoodExpansions()` | table[] | Lumber per expansion, oldest first: `{ expansion, color = { r, g, b }, items = { { id, name } } }`. |
| `GetWoodItemName(itemID)` | string | Localized name if cached by the game, otherwise the French name, or `"?"` if the item is not lumber. |

Profession data is in [`charData.professions`](#character-data).

### ViewerLog_Recette

| Function | Returns | Description |
|---|---|---|
| `GetRecipes(charName, realmName)` | table or nil | Recipes by localized profession name. |
| `ScanOpenProfessionRecipes(debounce)` | nothing | Scans the open profession now, or after 1 s if `debounce` is true. |

```lua
recipes["Alchemy"] = {
    total = 120, known = 85, updatedAt = 1790000000, formatVersion = 2,
    entries = { [recipeID] = { name, icon, learned, tier } },
}
```

The game only lists the expansion tier being viewed, so `entries` grows as the player opens each tier.

### ViewerLog_Housing

| Function | Returns | Description |
|---|---|---|
| `GetHousingRecipes(charName, realmName)` | table or nil | Housing decor recipes by profession name. |
| `OpenHousingModelViewer(recipe, anchor)` | nothing | Opens the 3D preview of a recipe taken from `defs`, next to the `anchor` frame. |
| `HideHousingModelViewer()` | nothing | Closes the preview. |

```lua
housing["Alchemy"] = {
    total = 70, knownCount = 12,
    known = { [itemID] = true },            -- true or false
    defs  = {                               -- by expansion
        Midnight = { { name, itemID, spellID, decorID } },  -- decorID is optional
    },
}
```

### ViewerLog_Guild

Contents and gold of scanned guild banks.

| Function | Returns | Description |
|---|---|---|
| `GetAllGuilds()` | table or nil | All scanned guilds: `[guildKey] = guild`. Nil if none has been scanned. |
| `GetGuild(guildKey)` | guild or nil | Looks up one guild. |
| `DeleteGuildData(guildKey)` | boolean | **Permanently deletes** the saved bank of a guild. Returns false if it was not found. |
| `ScanGuildBank()` | nothing | Scans and saves the open guild bank. Does nothing if it is closed. |

A `guildKey` is `"GuildName-Realm"`, using the guild's own realm. A **guild** has this shape:

```lua
{
    guildName, realm, guildLeader,
    scannedBy,                      -- character who scanned the bank
    scanTime,                       -- Unix time
    money   = 0,                    -- in copper
    details = { visited = true },
    tabs = {
        [tabIndex] = {
            name, icon,
            isViewable,             -- false if the scanning character cannot see the tab
            items = { [slot] = { id, count, link, quality, icon } },
        },
    },
}
```

The bank is saved when the player closes it. If [ViewerLog_Items](#viewerlog_items) is installed, guild items are also in the index, under `entry.sources.guild`, with guild names as labels.

ViewerLog_Tooltip and ViewerLog_Reminder add no function to the API.

## Character data

Fields of a `charData` table. Any of them can be nil. Prefer the matching function when there is one.

| Field | Written by | Content |
|---|---|---|
| `level`, `class`, `faction` | Core | Level, class token (`"MAGE"`), and `"Horde"`, `"Alliance"` or `"Neutral"`. |
| `guild` | Core | Guild name, or nil. |
| `lastLogin` | Core | Last time the character entered the world (Unix time). |
| `bags`, `bank` | Items | Containers, see [ViewerLog_Items](#viewerlog_items). |
| `mail`, `mailExpiresAt` | Items | List of `{ id, count }`, and expiry of the first mail. |
| `auctions` | Items | Active auctions: `[itemID] = count`. |
| `gear`, `equipIlvl` | CharState | Item link data and item level, by slot name (`"HEADSLOT"`). |
| `ilvl`, `timePlayed` | CharState | Average equipped item level, and total time played in seconds. |
| `rested`, `maxXP` | CharState | `{ currentRestedXP, currentXP, maxXP, isRestingArea, updatedAt }`, and XP needed for the level. |
| `gold`, `currencies` | Monnaie | See [ViewerLog_Monnaie](#viewerlog_monnaie). |
| `reputations` | Reput | See [ViewerLog_Reput](#viewerlog_reput). |
| `professions` | Professions | List of `{ name, icon, skillLine, secondary, basicRank, basicMax, tiers, scanned, lastScan, knownRecipes }`. |
| `professions[i].tiers` | Professions | List of `{ name, level, max, manual }`. Only a basic tier until `scanned` is true. |
| `professions[i].knownRecipes` | Housing | Known housing recipes: `[itemID] = boolean`. |
| `recipes` | Recette | See [ViewerLog_Recette](#viewerlog_recette). |
| `reminderEvents` | Reminder | Calendar events the character signed up for: list of `{ id, title, startsAt }`. |

## Settings

Keys accepted by `GetSetting`. The user changes them in the settings panel; the API cannot write them. Unless noted, the default is nil, which means off.

| Key | Meaning |
|---|---|
| `disableTooltip` | Hides ViewerLog's tooltip additions. |
| `tooltipCharLimit` | Maximum number of characters in a tooltip. Default: 5. |
| `hideTooltipIcons`, `hideGuildTooltip`, `hideWarbandTooltip`, `hideRealmTooltip` | Hide one part of the tooltip. |
| `tooltipOnShift` | Shows the tooltip additions only while Shift is held. The settings panel has no option for it. |
| `disableEventReminder`, `disableMailReminder` | Turn off a ViewerLog_Reminder message. |
| `theme` | Panel theme: `"hybrid"` or `"blizzard"`. Nil means `"hybrid"`. |
| `panelWidth`, `panelHeight`, `minimap` | Panel size, and minimap button state. |

## Writing a module

A module reads and writes through the API, never through `ViewerLogDB` directly. It adds its functions to the shared table when it loads.

```toc
## Interface: 120107
## Title: ViewerLog [Example]
## RequiredDeps: ViewerLog

Init.lua
```

```lua
-- Init.lua
local addonName, ns = ...
local VL = _G.ViewerLogAPI

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function()
    local charData = VL.GetCurrentCharData()
    if charData then
        charData.exampleZone = GetRealZoneText()   -- a field only this module writes
    end
end)

function VL.GetExampleZone(charName, realmName)
    local charData = VL.GetCharacter(charName, realmName)
    return charData and charData.exampleZone
end
```

- Per-character data goes in `charData`, and is deleted with the character.
- Account-wide data goes in `GetModuleData(name)`. If it refers to characters, clean it up on `CHARACTER_DELETED`.
- Choose field and function names that no other module uses.

## Slash commands

| Command | Effect |
|---|---|
| `/vl` or `/viewerlog` | Lists the commands. |
| `/vl options` | Opens the settings panel. Also `opt` and `config`. |
| `/vl scan` | Scans items and professions. |
| `/vl reput` | Scans reputations. |
| `/vl guild` | Scans the open guild bank. |
| `/vlhousing` | ViewerLog_Housing commands: `scan`, `debug`, `2d`. |
