local addonName, ns = ...

-- Textes ajoutés au noyau (complète les tables de locales/Locales_*.lua).

local EXTRA = {
    frFR = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip nécessite ViewerLog_Items : l'infobulle ne se chargera pas tant que Objets est désactivé.",
        DEP_ITEMS_ON_NOTE  = "ViewerLog_Items a aussi été activé : ViewerLog_Tooltip en a besoin.",
    },
    enUS = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip requires ViewerLog_Items: the tooltip will not load while Items is disabled.",
        DEP_ITEMS_ON_NOTE  = "ViewerLog_Items was also enabled: ViewerLog_Tooltip requires it.",
    },
    esES = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip necesita ViewerLog_Items: la descripción emergente no se cargará mientras Objetos esté desactivado.",
        DEP_ITEMS_ON_NOTE  = "También se ha activado ViewerLog_Items: ViewerLog_Tooltip lo necesita.",
    },
    esMX = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip necesita ViewerLog_Items: la descripción emergente no se cargará mientras Objetos esté desactivado.",
        DEP_ITEMS_ON_NOTE  = "También se activó ViewerLog_Items: ViewerLog_Tooltip lo necesita.",
    },
    deDE = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip benötigt ViewerLog_Items: Der Tooltip wird nicht geladen, solange Gegenstände deaktiviert ist.",
        DEP_ITEMS_ON_NOTE  = "ViewerLog_Items wurde ebenfalls aktiviert: ViewerLog_Tooltip benötigt es.",
    },
    itIT = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip richiede ViewerLog_Items: il tooltip non verrà caricato finché Oggetti è disattivato.",
        DEP_ITEMS_ON_NOTE  = "È stato attivato anche ViewerLog_Items: ViewerLog_Tooltip ne ha bisogno.",
    },
    ptBR = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip requer ViewerLog_Items: a dica não será carregada enquanto Itens estiver desativado.",
        DEP_ITEMS_ON_NOTE  = "ViewerLog_Items também foi ativado: ViewerLog_Tooltip precisa dele.",
    },
    ruRU = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip требует ViewerLog_Items: подсказка не загрузится, пока модуль предметов отключён.",
        DEP_ITEMS_ON_NOTE  = "ViewerLog_Items тоже включён: он нужен для ViewerLog_Tooltip.",
    },
    koKR = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip에는 ViewerLog_Items가 필요합니다. 아이템 모듈이 꺼져 있으면 툴팁이 로드되지 않습니다.",
        DEP_ITEMS_ON_NOTE  = "ViewerLog_Items도 활성화했습니다. ViewerLog_Tooltip에 필요합니다.",
    },
    zhCN = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip 需要 ViewerLog_Items：物品模块禁用时不会加载鼠标提示。",
        DEP_ITEMS_ON_NOTE  = "已同时启用 ViewerLog_Items：ViewerLog_Tooltip 需要它。",
    },
    zhTW = {
        DEP_ITEMS_OFF_NOTE = "ViewerLog_Tooltip 需要 ViewerLog_Items：物品模組停用時不會載入滑鼠提示。",
        DEP_ITEMS_ON_NOTE  = "已同時啟用 ViewerLog_Items：ViewerLog_Tooltip 需要它。",
    },
}

for lang, texts in pairs(EXTRA) do
    local t = ns.locales[lang]
    if t then
        for k, v in pairs(texts) do t[k] = v end
    end
end
