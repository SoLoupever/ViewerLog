local addonName, ns = ...

-- Langue active + fabrique de traducteurs partagée par toute la suite.

local LOCALE = GetLocale()

function ns.GetLang()
    return LOCALE
end

-- Retourne L(key) pour une table de locales ; repli enUS puis "[tag:key]".
function ns.NewTranslator(tag, locales)
    return function(key)
        local t = locales[LOCALE] or locales.enUS
        local v = t and t[key] or (locales.enUS and locales.enUS[key])
        return v or ("[" .. tag .. ":" .. tostring(key) .. "]")
    end
end

-- Textes du noyau : une table par langue, remplie par locales/*.lua.
ns.locales = {}
ns.L = ns.NewTranslator("VL", ns.locales)
