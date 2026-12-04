local function load(path, addon)
    assert(loadfile(path))("ForeverNPCAbilities", addon)
end

local function sameTable(expected, actual, label)
    assert(type(expected) == "table" and type(actual) == "table", label)
    for key, value in pairs(expected) do
        if type(value) == "table" then
            sameTable(value, actual[key], label .. "[" .. tostring(key) .. "]")
        else
            assert(actual[key] == value, label .. "[" .. tostring(key) .. "]")
        end
    end
    for key in pairs(actual) do
        assert(expected[key] ~= nil, label .. ": unexpected key " .. tostring(key))
    end
end

local baseline = {}
load("Database/legacy/wago_spell_metadata_combined.lua", baseline)
baseline.LoadGermanSpells()
local previousEnglish = ForeverNPCAbilitiesSpellData.en
local previousGerman = ForeverNPCAbilitiesSpellData.de
local previousSchools = ForeverNPCAbilitiesSpellSchools
load("Database/legacy/wago_spell_descriptions_combined.lua", baseline)
local previousDescriptions = ForeverNPCAbilitiesWagoDescriptions

local current = {SpellLocaleLoaders = {}}
load("Database/runtime/EN_spell_metadata.lua", current)
load("Database/runtime/spell_details.lua", current)
load("Database/runtime/DE_spell_metadata.lua", current)
local english = ForeverNPCAbilitiesSpellData.en
sameTable(previousEnglish, english, "English metadata")
sameTable(previousSchools, ForeverNPCAbilitiesSpellSchools, "spell schools")
assert(ForeverNPCAbilitiesSpellData.de == nil)
current.SpellLocaleLoaders.deDE()
assert(ForeverNPCAbilitiesSpellData.en == english)
sameTable(previousEnglish, english, "English after German load")
sameTable(previousGerman, ForeverNPCAbilitiesSpellData.de, "German metadata")

load("Database/runtime/EN_spell_descriptions.lua", current)
load("Database/runtime/DE_spell_descriptions.lua", current)
for spellID, entry in pairs(previousDescriptions) do
    assert(ForeverNPCAbilitiesWagoDescriptions.en[spellID] == entry.en, "English description " .. spellID)
    assert(ForeverNPCAbilitiesWagoDescriptions.de[spellID] == entry.de, "German description " .. spellID)
end
for _, language in ipairs({"en", "de"}) do
    for spellID, text in pairs(ForeverNPCAbilitiesWagoDescriptions[language]) do
        if previousDescriptions[spellID] and previousDescriptions[spellID][language] then
            assert(previousDescriptions[spellID][language] == text,
                   "Changed " .. language .. " description " .. spellID)
        end
    end
end
print("All spell data preserved across locale split.")
