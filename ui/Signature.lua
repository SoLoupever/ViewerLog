local addonName, ns = ...

ns.UI = ns.UI or {}

local PINK = { 1.00, 0.41, 0.71 }

function ns.UI.BuildSignature(parent, title)
    local author = C_AddOns.GetAddOnMetadata(addonName, "Author")
    if not author then return end

    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    fs:SetPoint("BOTTOMLEFT", title, "BOTTOMRIGHT", 6, 1)
    fs:SetText(string.format(ns.L("TITLE_BY"), author))
    fs:SetTextColor(PINK[1], PINK[2], PINK[3])
    return fs
end
