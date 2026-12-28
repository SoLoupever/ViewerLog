local addonName, ns = ...

ns.UI = ns.UI or {}

-- Partagé par la minimap et LDB
ns.UI.launcher = {
    type    = "launcher",
    label   = "ViewerLog",
    tocname = addonName,
    icon    = "Interface\\AddOns\\ViewerLog\\assets\\logo_vl.blp",
    OnClick = function(_, btn)
        if btn == "LeftButton" and ns.UI.TogglePanel then
            ns.UI.TogglePanel()
        end
    end,
    OnTooltipShow = function(tt)
        tt:AddLine("|cff9955ffViewer|r|cffccaaffLog|r")
        tt:AddLine("|cff808080" .. ns.L("MINIMAP_TT_CLICK") .. "|r", 1, 1, 1)
    end,
}
