local addonName, ns = ...

-- Public API, available as _G.ViewerLogAPI. Full reference: docs/API.md.
-- Returned tables are live references to the saved data: treat them as
-- read-only. Only scanners write to them.

-- ── Helpers ───────────────────────────────────────────────────

local function SplitKey(key)
    return key:match("^(.+)@(.+)$")
end

-- ── General state ──────────────────────────────────────────────────

--- True once the database table exists.
---@return boolean
function ns.IsReady()
    return ViewerLogDB ~= nil
end

--- Opens the ViewerLog settings panel (no effect before PLAYER_LOGIN).
function ns.OpenOptionsPanel()
    if ns.OpenOptions then ns.OpenOptions() end
end

-- ── Settings ──────────────────────────────────────────────────────
--- Reads a user setting, falling back to its default value.
---@param key string
---@return any value nil when the setting is unset and has no default
function ns.GetSetting(key)
    local v = ViewerLogDB.settings and ViewerLogDB.settings[key]
    if v == nil then return ns.SETTING_DEFAULTS[key] end
    return v
end

-- ── Per-module storage ───────────────────────────────────────────
--- Persistent table owned by a module (ViewerLogDB.modules[name]), created on
--- demand. A module must only write to its own table.
---@param name string
---@return table|nil data nil when name is not a non-empty string
function ns.GetModuleData(name)
    if type(name) ~= "string" or name == "" then return nil end
    local mods = ViewerLogDB.modules
    if not mods then
        mods = {}
        ViewerLogDB.modules = mods
    end
    local data = mods[name]
    if not data then
        data = {}
        mods[name] = data
    end
    return data
end

-- ── Callbacks ─────────────────────────────────────────────────────
-- Events: CHARACTER_DELETED(realmName, charName).
local listeners = {}

--- Subscribes to a ViewerLog event. There is no way to unsubscribe.
---@param event string
---@param fn function
---@return boolean registered false when an argument has the wrong type
function ns.RegisterCallback(event, fn)
    if type(event) ~= "string" or type(fn) ~= "function" then return false end
    local list = listeners[event]
    if not list then
        list = {}
        listeners[event] = list
    end
    list[#list + 1] = fn
    return true
end

local function Fire(event, ...)
    local list = listeners[event]
    if not list then return end
    for i = 1, #list do
        local ok, err = pcall(list[i], ...)
        if not ok then geterrorhandler()(err) end
    end
end

-- ── Characters ───────────────────────────────────────────────────

--- Calls cb once per known character, in no particular order.
---@param cb fun(charName: string, realmName: string, charData: table)
function ns.ForEachCharacter(cb)
    for realmName, realmData in pairs(ViewerLogDB) do
        if ns.IsRealm(realmName, realmData) then
            for charName, charData in pairs(realmData) do
                if type(charData) == "table" then cb(charName, realmName, charData) end
            end
        end
    end
end

--- Keys of all known characters, as "Name@Realm", in no particular order.
---@return string[]
function ns.GetAllCharacters()
    local list = {}
    for realmName, realmData in pairs(ViewerLogDB) do
        if ns.IsRealm(realmName, realmData) then
            for charName, charData in pairs(realmData) do
                if type(charData) == "table" then
                    list[#list + 1] = charName .. "@" .. realmName
                end
            end
        end
    end
    return list
end

---@param key string "Name@Realm"
---@return table|nil charData
function ns.GetCharacterByKey(key)
    local charName, realmName = SplitKey(key)
    if not charName then return nil end
    return ViewerLogDB[realmName] and ViewerLogDB[realmName][charName]
end

---@param charName string
---@param realmName string
---@return table|nil charData
function ns.GetCharacter(charName, realmName)
    return ViewerLogDB[realmName] and ViewerLogDB[realmName][charName]
end

--- Character table, created empty when unknown. Meant for importing data from
--- another addon; scanners use GetCurrentCharData instead.
---@param charName string
---@param realmName string
---@return table|nil charData nil when an argument is missing
function ns.EnsureCharacter(charName, realmName)
    if not charName or not realmName then return nil end
    local realm = ViewerLogDB[realmName]
    if not realm then
        realm = {}
        ViewerLogDB[realmName] = realm
    end
    local data = realm[charName]
    if not data then
        data = {}
        realm[charName] = data
    end
    return data
end

-- ── Current character ────────────────────────────────────────────

---@return string|nil key "Name@Realm"
function ns.GetCurrentCharacterKey()
    local player = UnitName("player")
    local realm  = GetRealmName()
    if player and realm then
        return player .. "@" .. realm
    end
    return nil
end

-- ── Reputations ───────────────────────────────────────────────────
--- Reputations scanned by ViewerLog_Reput, keyed by factionID.
--- Entry fields are listed in docs/API.md.
---@param charName string
---@param realmName string
---@return table<number, table>|nil
function ns.GetReputations(charName, realmName)
    local d = ns.GetCharacter(charName, realmName)
    return d and d.reputations
end

-- ── Deletion ───────────────────────────────────────────────────

--- Permanently deletes a character, then fires CHARACTER_DELETED.
--- Argument order is realm first, unlike GetCharacter.
---@param realm string
---@param char string
---@return boolean deleted
function ns.DeleteCharacter(realm, char)
    if not realm or not char then return false end
    if ViewerLogDB[realm] and ViewerLogDB[realm][char] then
        ViewerLogDB[realm][char] = nil
        if not next(ViewerLogDB[realm]) then
            ViewerLogDB[realm] = nil
        end
        Fire("CHARACTER_DELETED", realm, char)
        return true
    end
    return false
end

-- ── Public API table ──────────────────────────────────────────────
-- Fills _G.ViewerLogAPI (created empty by core/Init.lua). Only these functions
-- are exposed; the internal namespace (ns) stays private.
local pub = _G.ViewerLogAPI
pub.API_VERSION                 = ns.API_VERSION
pub.L                           = ns.L
pub.GetLang                     = ns.GetLang
pub.NewTranslator               = ns.NewTranslator
pub.IsReady                     = ns.IsReady
pub.IsRealm                     = ns.IsRealm
pub.OpenOptionsPanel            = ns.OpenOptionsPanel
pub.GetAllCharacters            = ns.GetAllCharacters
pub.GetCharacterByKey           = ns.GetCharacterByKey
pub.GetCharacter                = ns.GetCharacter
pub.EnsureCharacter             = ns.EnsureCharacter
pub.ForEachCharacter            = ns.ForEachCharacter
pub.RegisterCallback            = ns.RegisterCallback
pub.GetCurrentCharData          = ns.GetCurrentCharData
pub.GetSetting                  = ns.GetSetting
pub.GetModuleData               = ns.GetModuleData
pub.DeleteCharacter             = ns.DeleteCharacter
pub.GetCurrentCharacterKey      = ns.GetCurrentCharacterKey
pub.GetReputations              = ns.GetReputations
-- Optional modules add their own functions (GetBags, GetGold, ScanReputations...)
-- to this table when they load. Test that a function exists before calling it.
