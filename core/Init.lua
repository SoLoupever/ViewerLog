local addonName, ns = ...

-- Init : namespace, base de données et utilitaires partagés.

ViewerLogDB = ViewerLogDB or {}

-- Table publique, peuplée par api/API.lua une fois les scanners chargés.
_G.ViewerLogAPI = {}

-- Version du contrat d'API publique (≠ version .toc). À incrémenter sur
-- tout changement cassant de l'API ou du format ViewerLogDB.
ns.API_VERSION = 2

-- Valeurs par défaut des réglages (source unique, lue par GetSetting).
ns.SETTING_DEFAULTS = {
    tooltipCharLimit = 5,
}

-- ── Clés réservées dans ViewerLogDB (non-realms) ────────────

local RESERVED_KEYS = {
    settings                = true,
    warbandCustomCategories = true,
    -- Héritées d'anciennes SavedVariables
    profFileIDs             = true,
    disable2DPreview        = true,
    hiddenExpansions        = true,
    hiddenProfessions       = true,
    woodPanelEnabled        = true,
    -- Stockage par module (cf. ns.GetModuleData)
    modules                 = true,
    -- Anciennes clés racine des modules (jamais des royaumes)
    guilds                  = true,
    guildsDedupVersion      = true,
    housing                 = true,
    warbandBank             = true,
    warbandGold             = true,
}

-- ── Migration : clés racines héritées → ViewerLogDB.modules[nom] ──
-- string = table entière reprise telle quelle ; table = { champ = cléRacine }.
local LEGACY_MODULE_KEYS = {
    guild   = { guilds = "guilds", dedupVersion = "guildsDedupVersion" },
    housing = "housing",
    items   = { warbandBank = "warbandBank" },
    monnaie = { warbandGold = "warbandGold" },
}

-- Reprend value dans dst[key] sans écraser l'existant : si les deux sont des
-- tables, seules les entrées manquantes sont ajoutées.
local function Adopt(dst, key, value)
    local current = dst[key]
    if current == nil then
        dst[key] = value
    elseif type(current) == "table" and type(value) == "table" then
        for k, v in pairs(value) do
            if current[k] == nil then current[k] = v end
        end
    end
end

-- Appelée sur ADDON_LOADED (core/Events.lua) : les SavedVariables sont lues
-- après l'exécution des fichiers, ViewerLogDB est encore vide avant.
function ns.MigrateLegacyKeys()
    local db = ViewerLogDB
    db.modules = db.modules or {}
    local mods = db.modules
    local hadGuilds = db.guilds ~= nil

    for name, legacy in pairs(LEGACY_MODULE_KEYS) do
        if type(legacy) == "string" then
            if db[legacy] ~= nil then
                Adopt(mods, name, db[legacy])
                db[legacy] = nil
            end
        else
            for field, rootKey in pairs(legacy) do
                if db[rootKey] ~= nil then
                    mods[name] = mods[name] or {}
                    Adopt(mods[name], field, db[rootKey])
                    db[rootKey] = nil
                end
            end
        end
    end

    -- Guildes reprises : ViewerLog_Guild refait son dédoublonnage au login.
    if hadGuilds then mods.guild.dedupVersion = nil end
end

-- true si la clé est un royaume de joueurs.
function ns.IsRealm(key, value)
    if RESERVED_KEYS[key]      then return false end
    if type(value) ~= "table"  then return false end
    return true
end

-- (charData, realm, player) du perso connecté ; crée les entrées manquantes.
function ns.GetCurrentCharData()
    local realm  = GetRealmName()
    local player = UnitName("player")
    if not realm or realm == "" or not player or player == "" then
        return nil, nil, nil
    end
    ViewerLogDB[realm]         = ViewerLogDB[realm] or {}
    ViewerLogDB[realm][player] = ViewerLogDB[realm][player] or {}
    return ViewerLogDB[realm][player], realm, player
end

-- ── Commandes slash ──────────────────────────────────────────

SLASH_VIEWERLOG1 = "/vl"
SLASH_VIEWERLOG2 = "/viewerlog"

SlashCmdList["VIEWERLOG"] = function(msg)
    msg = msg and strtrim(msg:lower()) or ""
    -- Scans des dépendances : posés sur _G.ViewerLogAPI une fois chargées.
    local vlAPI = _G.ViewerLogAPI

    if msg == "options" or msg == "opt" or msg == "config" then
        if ns.OpenOptions then ns.OpenOptions() end

    elseif msg == "scan" then
        if vlAPI and vlAPI.ScanItems then vlAPI.ScanItems() end
        if vlAPI and vlAPI.ScanBasicProfessions then vlAPI.ScanBasicProfessions() end
        print("|cff9955ff[ViewerLog]|r " .. ns.L("SLASH_SCAN_DONE"))

    elseif msg == "reput" then
        if vlAPI and vlAPI.ScanReputations then
            vlAPI.ScanReputations()
            print("|cff9955ff[ViewerLog]|r " .. ns.L("SLASH_REPUT_SCAN_DONE"))
        else
            print("|cff9955ff[ViewerLog]|r " .. ns.L("SLASH_REPUT_NONE"))
        end

    elseif msg == "guild" then
        if vlAPI and vlAPI.ScanGuildBank then
            vlAPI.ScanGuildBank()
            print("|cff9955ff[ViewerLog]|r " .. ns.L("SLASH_GUILD_SCAN_STARTED"))
        else
            print("|cff9955ff[ViewerLog]|r " .. ns.L("SLASH_GUILD_NONE_OPEN"))
        end

    else
        print("|cff9955ff[ViewerLog]|r" .. ns.L("SLASH_HELP_OPTIONS"))
        print("|cff9955ff[ViewerLog]|r" .. ns.L("SLASH_HELP_SCAN"))
        print("|cff9955ff[ViewerLog]|r" .. ns.L("SLASH_HELP_REPUT"))
        print("|cff9955ff[ViewerLog]|r" .. ns.L("SLASH_HELP_GUILD"))
    end
end
