local clientLocale
function GetLocale() return clientLocale end

local function check(client, language, isGerman)
    clientLocale = client
    ForeverNPCAbilitiesDB = nil
    ForeverNPCAbilitiesSpellData = {en = {}}
    local addon = {}
    assert(loadfile("Locales.lua"))("ForeverNPCAbilities", addon)
    assert(loadfile("Database/Abilities/deDE.lua"))("ForeverNPCAbilities", addon)
    assert(ForeverNPCAbilitiesSpellData.de == nil)
    ForeverNPCAbilitiesDB = language and {language = language} or nil
    addon.InitializeLocale()
    assert(addon.isGerman == isGerman, client .. " / " .. tostring(language))
    assert(addon.L["Known abilities:"] == (isGerman and "Bekannte Fähigkeiten:" or "Known abilities:"))
    assert((ForeverNPCAbilitiesSpellData.de ~= nil) == isGerman)
    if isGerman then
        assert(ForeverNPCAbilitiesSpellData.de[9080].name == "Kniesehne")
    end
end

check("enUS", nil, false)
check("deDE", nil, true)
check("frFR", "AUTO", false)
check("deDE", "AUTO", true)
check("enUS", "deDE", true)
check("deDE", "enUS", false)
check("deDE", "invalid", true)
print("Language selection tests passed")
