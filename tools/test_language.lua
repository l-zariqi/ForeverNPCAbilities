local clientLocale
function GetLocale() return clientLocale end

local function check(client, language, isGerman)
    clientLocale = client
    ForeverNPCAbilitiesDB = nil
    ForeverNPCAbilitiesSpellData = {en = {}}
    local addon = {}
    assert(loadfile("Locales.lua"))("ForeverNPCAbilities", addon)
    assert(loadfile("Locales/DE.lua"))("ForeverNPCAbilities", addon)
    assert(loadfile("Database/runtime/DE_spell_metadata.lua"))("ForeverNPCAbilities", addon)
    assert(ForeverNPCAbilitiesSpellData.de == nil)
    ForeverNPCAbilitiesDB = language and {language = language} or nil
    addon.InitializeLocale()
    assert(addon.isGerman == isGerman, client .. " / " .. tostring(language))
    assert(addon.L["Known abilities:"] == (isGerman and "Bekannte Fähigkeiten:" or "Known abilities:"))
    assert(addon.L["LMB: Instance Abilities"] == (isGerman and "LMT: Instanz-Fähigkeiten" or "LMB: Instance Abilities"))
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
local addon = {}
assert(loadfile("Locales.lua"))("ForeverNPCAbilities", addon)
addon.LocaleTranslations.xxXX = {["Known abilities:"] = "Example translation"}
addon.activeLocale = "xxXX"
assert(addon.L["Known abilities:"] == "Example translation")
assert(addon.L["Missing translation"] == "Missing translation")
print("Language selection tests passed")
