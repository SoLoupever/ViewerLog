local addonName, ns = ...

-- Langue active + fabrique de traducteurs partagée par toute la suite.

-- Réglage ViewerLog, puis langue héritée d'AltViewerLog, puis client.
function ns.GetLang()
    local s = ViewerLogDB and ViewerLogDB.settings
    if s and s.lang then return s.lang end
    local alt = _G.AltViewerLogDB
    return (alt and alt.settings and alt.settings.lang) or GetLocale()
end

-- Retourne L(key) pour une table de locales ; repli enUS puis "[tag:key]".
function ns.NewTranslator(tag, locales)
    return function(key)
        local t = locales[ns.GetLang()] or locales.enUS
        local v = t and t[key] or (locales.enUS and locales.enUS[key])
        return v or ("[" .. tag .. ":" .. tostring(key) .. "]")
    end
end
