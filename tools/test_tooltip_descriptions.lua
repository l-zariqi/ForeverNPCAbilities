local frames = {}
local hooks = {}
local lines = {}
local currentNpcID = 262397

GameTooltip = {
    HasScript = function(_, name) return name == "OnTooltipSetUnit" end,
    HookScript = function(_, name, callback) hooks[name] = callback end,
    GetUnit = function() return "Test NPC", "target" end,
    AddLine = function(_, text) lines[#lines + 1] = text end,
    Show = function() end,
    IsShown = function() return false end,
}

function CreateFrame()
    local frame = {scripts = {}, events = {}}
    function frame:SetScript(name, callback) self.scripts[name] = callback end
    function frame:RegisterEvent(name) self.events[name] = true end
    function frame:SetSize() end
    function frame:SetPoint() end
    function frame:SetAlpha() end
    function frame:RegisterForClicks() end
    function frame:Show() end
    frames[#frames + 1] = frame
    return frame
end

function UnitExists() return true end
function UnitCanAttack() return true end
function UnitReaction() return 1 end
function UnitIsFriend() return false end
function UnitGUID() return "Creature-0-0-0-0-" .. currentNpcID .. "-00000000" end
function GetBindingKey() return nil end

ForeverNPCAbilitiesDB = {
    language = arg and arg[2],
    enabled = true,
    learned = {
        [262397] = {
            [1604] = "Dazed",
            [7] = "dAzEd",
            [8] = "Observed ability",
        },
    },
    alwaysShowDescriptions = true,
    abilitySortOrder = "invalid",
    abilityIconBorderStyle = "NONE",
    detailDisplayMode = "NEVER",
    details = {range = true, castTime = true, spellSchool = true, dispelType = true},
}
local savedDatabase = ForeverNPCAbilitiesDB
ForeverNPCAbilitiesDB = nil
ForeverNPCAbilitiesSpellData = {
    en = {
        [1] = {description = "Bundled description"},
        [3] = {description = "Bundled override"},
        [5] = {name = "Classic", description = "Classic description"},
        [6] = {description = ""},
    },
}
ForeverNPCAbilitiesNpcData = {
    [262397] = {classic_spell_ids = {5}},
}
ForeverNPCAbilitiesWagoExtraDetails = {
    [5] = {cooldown_ms = 2500, cost = 85, power_type = 0},
    [8] = {cooldown_ms = 3000, cost = 20, power_type = 3},
}
C_Spell = {
    GetSpellDescription = function(id)
        if id == 2 then return "Client description" end
        if id == 3 then return "Client override" end
        if id == 6 then return "Empty fallback description" end
    end,
}

local addon = {
    State = {},
    Abilities = {
        [262397] = {
            {name = "Bundled", spellID = 1, fallbackDescription = "Unused bundled fallback"},
            {name = "Client", spellID = 2, fallbackDescription = "Unused client fallback"},
            {name = "Explicit", spellID = 3, description = "Explicit description"},
            {name = "Unavailable", spellID = 4},
            {name = "Empty", spellID = 6, description = ""},
            {name = "Dazed", spellID = 1604},
            {name = "Localized daze", spellID = 1604},
            "Dazed",
            "Piercing Howl",
        },
    },
}

function GetLocale() return (arg and arg[1]) or "enUS" end
assert(loadfile("Locales.lua"))("ForeverNPCAbilities", addon)
assert(loadfile("Locales/DE.lua"))("ForeverNPCAbilities", addon)
assert(loadfile("Core.lua"))("ForeverNPCAbilities", addon)
ForeverNPCAbilitiesDB = savedDatabase
for _, frame in ipairs(frames) do
    if frame.events.ADDON_LOADED then
        frame.scripts.OnEvent(frame, "ADDON_LOADED", "ForeverNPCAbilities")
    end
end

assert(ForeverNPCAbilitiesDB.detailDisplayMode == "ALWAYS")
for _, key in ipairs({"range", "castTime", "spellSchool", "dispelType"}) do
    assert(ForeverNPCAbilitiesDB.details[key] == false)
end
ForeverNPCAbilitiesDB.detailDisplayMode = "KEY"
ForeverNPCAbilitiesDB.details.range = true
for _, frame in ipairs(frames) do
    if frame.events.ADDON_LOADED then
        frame.scripts.OnEvent(frame, "ADDON_LOADED", "ForeverNPCAbilities")
    end
end
assert(ForeverNPCAbilitiesDB.detailDisplayMode == "KEY" and ForeverNPCAbilitiesDB.details.range)
ForeverNPCAbilitiesDB.details.range = false

local function hasLine(expected)
    for _, line in ipairs(lines) do
        if line == expected then return true end
    end
    return false
end

local function hasAbility(expected)
    for _, line in ipairs(lines) do
        if line == expected or line:match("|t (.+)$") == expected then return true end
    end
    return false
end

hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Bundled description"))
assert(hasLine("Client description"))
assert(hasLine("Explicit description"))
assert(hasLine("Classic description"))
assert(hasLine("Empty fallback description"))
assert(not hasLine("Bundled override"))
assert(not hasLine("Client override"))
assert(not hasLine("Unused bundled fallback"))
assert(not hasLine("Unused client fallback"))
assert(hasLine("Unavailable"))
assert(not hasLine("Dazed"))
assert(not hasLine("dAzEd"))
assert(not hasLine("Localized daze"))
assert(hasLine("Piercing Howl"))
assert(hasLine("Observed ability"))

lines = {}
UnitGUID = function() error("Roster lookup must not inspect a live unit") end
ForeverNPCAbilitiesDB.enabled = false
assert(addon.RenderNpcAbilities(GameTooltip, 262397))
assert(hasLine("Bundled") and hasLine("Observed ability"))
assert(not hasLine("Dazed"))
lines = {}
assert(addon.RenderNpcAbilities(GameTooltip, 262397, true))
assert(not hasLine("Known abilities:") and hasLine("Bundled"))
lines = {}
assert(addon.RenderNpcAbilities(GameTooltip, 262397, false))
assert(hasLine("Known abilities:"))
ForeverNPCAbilitiesDB.hideKnownAbilitiesLine = true
lines = {}
assert(addon.RenderNpcAbilities(GameTooltip, 262397, false))
assert(not hasLine("Known abilities:"))
ForeverNPCAbilitiesDB.hideKnownAbilitiesLine = false
lines = {}
assert(not addon.RenderNpcAbilities(GameTooltip, 999999))
ForeverNPCAbilitiesDB.enabled = true
UnitGUID = function() return "Creature-0-0-0-0-" .. currentNpcID .. "-00000000" end
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = true
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Known abilities:"))
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = false

local originalExists, originalAttack, originalReaction, originalFriend = UnitExists, UnitCanAttack, UnitReaction, UnitIsFriend
local restricted = {}
function issecretvalue(value) return rawequal(value, restricted) end
addon.State.debugEnabled = true
for _, which in ipairs({"exists", "attack", "reaction", "friend"}) do
    UnitExists = function() return which == "exists" and restricted or true end
    UnitCanAttack = function() return which == "attack" and restricted or false end
    UnitReaction = function() return which == "reaction" and restricted or 1 end
    UnitIsFriend = function() return which == "friend" and restricted or false end
    lines = {}
    hooks.OnTooltipSetUnit(GameTooltip)
    assert(hasLine("FNA debug: unit visibility is restricted"), which)
    assert(not hasLine("Known abilities:"), which)
end
UnitExists, UnitCanAttack, UnitReaction, UnitIsFriend = originalExists, originalAttack, originalReaction, originalFriend
issecretvalue = nil
addon.State.debugEnabled = false

assert(ForeverNPCAbilitiesDB.abilitySortOrder == "DEFAULT")
addon.Abilities[80000] = {
    {name = "Zulu", spellID = 50},
    {name = "beta", spellID = "2"},
    {name = "Gamma", spellID = 2},
    "Alpha",
}
ForeverNPCAbilitiesDB.learned[80000] = {[30] = "zeta", [10] = "Bravo", [12] = "aardvark", invalid = "Charlie"}
currentNpcID = 80000
local function assertOrder(expected)
    lines = {}
    hooks.OnTooltipSetUnit(GameTooltip)
    local actual = {}
    for _, line in ipairs(lines) do
        if line == "Known abilities:" or line == "Observed in combat"
            or line == "Zulu" or line == "beta" or line == "Gamma" or line == "Alpha"
            or line == "zeta" or line == "Bravo" or line == "Charlie" or line == "aardvark" then
            actual[#actual + 1] = line
        end
    end
    assert(table.concat(actual, "|") == expected, table.concat(actual, "|"))
end
assertOrder("Known abilities:|Zulu|beta|Gamma|Alpha|Observed in combat|Bravo|Charlie|aardvark|zeta")
ForeverNPCAbilitiesDB.abilitySortOrder = "ALPHABETICAL"
assertOrder("Known abilities:|Alpha|beta|Gamma|Zulu|Observed in combat|aardvark|Bravo|Charlie|zeta")
local comparisons = 0
function strcmputf8i(left, right)
    comparisons = comparisons + 1
    left, right = string.lower(left), string.lower(right)
    if left == right then return 0 end
    return left < right and -1 or 1
end
assertOrder("Known abilities:|Alpha|beta|Gamma|Zulu|Observed in combat|aardvark|Bravo|Charlie|zeta")
assert(comparisons > 0)
strcmputf8i = nil
ForeverNPCAbilitiesDB.abilitySortOrder = "ID"
assertOrder("Known abilities:|beta|Gamma|Zulu|Alpha|Observed in combat|Bravo|aardvark|zeta|Charlie")
addon.Abilities[80004] = {{name = "First", spellID = 900001}, {name = "Second", spellID = 900002}}
ForeverNPCAbilitiesSpellData.de = {[900001] = {name = "Zweite"}, [900002] = {name = "Anfang"}}
addon.spellLocale = "de"
ForeverNPCAbilitiesDB.abilitySortOrder = "ALPHABETICAL"
currentNpcID = 80004
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(lines[2] == "Anfang" and lines[3] == "Zweite")
addon.spellLocale = "en"
ForeverNPCAbilitiesSpellData.de = nil
ForeverNPCAbilitiesDB.abilitySortOrder = "DEFAULT"
currentNpcID = 262397

ForeverNPCAbilitiesSpellData.en[1229741] = {name = "Camp Benefits"}
ForeverNPCAbilitiesSpellData.en[1326064] = {name = "Vigilant"}
ForeverNPCAbilitiesSpellData.en[43958] = {name = "You're Infected!"}
ForeverNPCAbilitiesSpellData.en[1327082] = {name = "You're Infected!"}
ForeverNPCAbilitiesSpellData.en[999004] = {name = "Other ability"}
ForeverNPCAbilitiesNpcData[80001] = {classic_spell_ids = {1229741, 1326064, 43958, 1327082, 999004}}
addon.Abilities[80001] = {
    {name = "Lagervorteile", spellID = 1229741},
    {name = "Wachsam", spellID = 1326064},
    {name = "Localized infection", spellID = "43958"},
}
ForeverNPCAbilitiesDB.learned[80001] = {
    ["1229741"] = "Observed camp",
    [1326064] = "Observed vigilant",
    ["1327082"] = "Observed infection",
    [999005] = "Observed other",
}
currentNpcID = 80001
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Other ability") and hasLine("Observed other"))
for _, name in ipairs({"Camp Benefits", "Vigilant", "You're Infected!", "Lagervorteile", "Wachsam", "Localized infection", "Observed camp", "Observed vigilant", "Observed infection"}) do
    assert(not hasLine(name), name)
end
addon.Abilities[80002] = {{name = "Vigilant", spellID = 999006}}
addon.Abilities[80002][2] = {name = "You're Infected!", spellID = 999007}
currentNpcID = 80002
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Vigilant"), "unrelated spell IDs should not be excluded by name")
assert(hasLine("You're Infected!"), "unrelated infection spell IDs should not be excluded by name")
ForeverNPCAbilitiesNpcData[80003] = {classic_spell_ids = {1229741, 1326064, 43958, 1327082}}
ForeverNPCAbilitiesDB.learned[80003] = {[1229741] = "Camp Benefits", [1326064] = "Vigilant", [43958] = "You're Infected!"}
currentNpcID = 80003
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(not hasLine("Known abilities:") and not hasLine("Observed in combat"))
currentNpcID = 262397

ForeverNPCAbilitiesSpellData.en[26683] = {name = "Get Gosssip, Test"}
ForeverNPCAbilitiesSpellData.en[26684] = {name = "Get Gossip, Male"}
ForeverNPCAbilitiesSpellData.en[26685] = {name = "Get Gossip, Female"}
ForeverNPCAbilitiesSpellData.en[1297670] = {name = "Test"}
ForeverNPCAbilitiesNpcData[3084] = {classic_spell_ids = {26683, 26684, 26685, 1297670}}
addon.Abilities[80005] = {
    {name = "Localized gossip", spellID = "26683"},
    {name = "Get Gosssip, Test", spellID = 999008},
}
ForeverNPCAbilitiesDB.learned[80005] = {
    ["26683"] = "Observed localized gossip",
    [999010] = "Other observed ability",
}
currentNpcID = 3084
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(not hasLine("Get Gosssip, Test"))
assert(hasLine("Get Gossip, Male") and hasLine("Get Gossip, Female") and hasLine("Test"))
currentNpcID = 80005
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Get Gosssip, Test") and hasLine("Other observed ability"))
for _, name in ipairs({"Localized gossip", "Observed localized gossip"}) do
    assert(not hasLine(name), name)
end
ForeverNPCAbilitiesNpcData[80006] = {classic_spell_ids = {26683}}
ForeverNPCAbilitiesDB.learned[80006] = {[26683] = "Get Gosssip, Test"}
currentNpcID = 80006
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(not hasLine("Known abilities:") and not hasLine("Observed in combat"))
currentNpcID = 262397

ForeverNPCAbilitiesDB.detailDisplayMode = "ALWAYS"
ForeverNPCAbilitiesDB.detailLayout = "UNDER"
ForeverNPCAbilitiesDB.details.cooldown = true
ForeverNPCAbilitiesDB.details.cost = true
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Cooldown: 2.5 seconds"))
assert(hasLine("Cost: 85 Mana"))
assert(hasLine("Cooldown: 3 seconds"))
assert(hasLine("Cost: 20 Energy"))
ForeverNPCAbilitiesDB.detailLayout = "INLINE"
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
local inlineExtra = false
for _, line in ipairs(lines) do
    if line:find("Cooldown: 2.5 s, Cost: 85 Mana", 1, true) then inlineExtra = true end
end
assert(inlineExtra)
ForeverNPCAbilitiesDB.details.cooldown = false
ForeverNPCAbilitiesDB.details.cost = false

addon.Abilities[262397][#addon.Abilities[262397] + 1] = {
    name = "Imported", spellID = 99999, fallbackDescription = "Imported description",
    iconName = "spell_fire_fire", schoolMask = 12,
}
ForeverNPCAbilitiesDB.details.spellSchool = true
ForeverNPCAbilitiesDB.detailDisplayMode = "ALWAYS"
ForeverNPCAbilitiesDB.detailLayout = "UNDER"
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Imported description"))
assert(hasLine("|TInterface\\Icons\\spell_fire_fire:16:16:0:0:64:64:4:60:4:60|t Imported"))
assert(hasLine("Spell school: Fire/Nature"))
ForeverNPCAbilitiesDB.hideAbilityIcons = true
lines = {}
assert(addon.RenderNpcAbilities(GameTooltip, 262397))
assert(hasAbility("Imported"))
for _, line in ipairs(lines) do
    assert(not line:find("|T", 1, true), "ability icons should be hidden")
end
ForeverNPCAbilitiesDB.hideAbilityIcons = false
ForeverNPCAbilitiesDB.details.spellSchool = false

lines = {}
ForeverNPCAbilitiesDB.alwaysShowDescriptions = false
hooks.OnTooltipSetUnit(GameTooltip)
assert(not hasLine("Bundled description"))
assert(not hasLine("Client description"))
assert(not hasLine("Explicit description"))
assert(not hasLine("Classic description"))
assert(not hasLine("Empty fallback description"))

addon.State.descriptionKeyDown = true
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Bundled description"))
assert(hasLine("Client description"))
assert(hasLine("Explicit description"))
assert(hasLine("Classic description"))
assert(hasLine("Empty fallback description"))

assert(loadfile("Database/runtime/EN_spell_metadata.lua"))("ForeverNPCAbilities", addon)
assert(loadfile("Database/runtime/spell_details.lua"))()
assert(loadfile("Database/runtime/DE_spell_metadata.lua"))("ForeverNPCAbilities", addon)
assert(loadfile("Database/runtime/EN_spell_descriptions.lua"))()
assert(loadfile("Database/runtime/DE_spell_descriptions.lua"))()
assert(loadfile("Database/runtime/npc_spells.lua"))()
addon.SpellLocaleLoaders.deDE()
do
    local originalMode = ForeverNPCAbilitiesDB.detailDisplayMode
    local originalDescriptions = ForeverNPCAbilitiesDB.alwaysShowDescriptions
    local originalKeyDown = addon.State.descriptionKeyDown
    ForeverNPCAbilitiesDB.detailDisplayMode = "NEVER"
    ForeverNPCAbilitiesDB.alwaysShowDescriptions = false
    addon.State.descriptionKeyDown = false
    ForeverNPCAbilitiesDB.learned[10436] = {[118] = "Polymorph", [16867] = "Different curse name"}
    addon.Abilities[10436] = {{name = "Manual unrelated ability", spellID = 865}}
    lines = {}
    addon.RenderNpcAbilities(GameTooltip, 10436, true)
    for _, name in ipairs({"Banshee Curse", "Banshee Wail", "Possess", "Silence"}) do
        assert(hasAbility(name), name)
    end
    assert(#lines == 4, "Baroness Anastari should show exactly four abilities")
    assert(ForeverNPCAbilitiesDB.learned[10436][118] == "Polymorph")
    addon.Abilities[10436] = nil
    ForeverNPCAbilitiesDB.learned[10436] = nil
    ForeverNPCAbilitiesDB.detailDisplayMode = originalMode
    ForeverNPCAbilitiesDB.alwaysShowDescriptions = originalDescriptions
    addon.State.descriptionKeyDown = originalKeyDown
end
local previousGerman = addon.isGerman
local previousSpellLocale = addon.spellLocale
for _, german in ipairs({false, true}) do
    addon.isGerman = german
    addon.spellLocale = german and "de" or "en"
    for _, example in ipairs({
        {8524, "Intellect reduced by 20%.", "Intelligenz um 20% verringert."},
        {8534, "Inflicts nature damage every 5 sec and prevents health regeneration.",
            "Alle 5 Sek. Naturschaden zugefügt.Verhindert die Gesundheitsregeneration."},
        {6517, "Fire damage inflicted every 3 sec.", "Alle 3 Sek. Feuerschaden zugefügt."},
        {14304, "Physical damage dealt is increased.\nAttack speed increased by 30%.",
            "Verursachter körperlicher Schaden erhöht.\nAngriffstempo um 30% erhöht."},
        {13842, "Causes Nature damage to attacker on hit.",
            "Verursacht beim Angreifer bei einem Treffer Naturschaden."},
        {4029, "Time between attacks increased by 50%.",
            "Zeit zwischen Angriffen um 50% erhöht."},
    }) do
        currentNpcID = example[1]
        lines = {}
        hooks.OnTooltipSetUnit(GameTooltip)
        assert(hasLine(german and example[3] or example[2]))
    end
end
addon.isGerman = previousGerman
addon.spellLocale = previousSpellLocale
ForeverNPCAbilitiesSpellData.xx = {[16567] = {name = "Locale test name"}}
ForeverNPCAbilitiesWagoDescriptions.xx = {[16567] = "Locale test description"}
addon.spellLocale = "xx"
currentNpcID = 8524
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasAbility("Locale test name") and hasLine("Locale test description"))
addon.spellLocale = previousSpellLocale
ForeverNPCAbilitiesSpellData.xx = nil
ForeverNPCAbilitiesWagoDescriptions.xx = nil
for _, example in ipairs({
    {254560, {"Curse of Agony"}},
    {256798, {"Flame Shock"}},
    {256749, {"Enrage"}},
    {257017, {"Tendon Rip"}},
    {259269, {"Fevered Fatigue"}},
    {263071, {"Hamstring"}},
}) do
    currentNpcID = example[1]
    lines = {}
    hooks.OnTooltipSetUnit(GameTooltip)
    for _, name in ipairs(example[2]) do assert(hasAbility(name), name) end
    assert(not hasLine("Dazed"))
end
currentNpcID = 254560
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine(ForeverNPCAbilitiesWagoDescriptions.en[14868]))

assert(loadfile("Database/legacy/EN_spell_metadata.lua"))()
local generatedAddon = {}
assert(loadfile("Database/runtime/wowhead_npc_abilities.lua"))("ForeverNPCAbilities", generatedAddon)
local mergedAddon = {Abilities = {[259758] = {{name = "Manual", spellID = 1}}}}
assert(loadfile("Database/runtime/wowhead_npc_abilities.lua"))("ForeverNPCAbilities", mergedAddon)
assert(mergedAddon.Abilities[259758][1].name == "Manual")
assert(mergedAddon.Abilities[259758][3].name == "Smash")
assert(generatedAddon.Abilities[259758][2].name == "Smash")
assert(generatedAddon.Abilities[259758][3].name == "War Stomp")
assert(generatedAddon.Abilities[259758][4] == nil)
addon.Abilities[259758] = generatedAddon.Abilities[259758]
currentNpcID = 259758
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasAbility("Smash"))
assert(hasAbility("War Stomp"))
assert(not hasAbility("Shoot"))
assert(not hasLine("Dazed"))

currentNpcID = 9460
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasAbility("Net"))
assert(not hasAbility("Shoot"))

addon.Abilities[42] = {"Dazed"}
ForeverNPCAbilitiesDB.learned[42] = {[1604] = "Dazed"}
currentNpcID = 42
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(not hasLine("Known abilities:"))
assert(not hasLine("Observed in combat"))
assert(not hasLine("Dazed"))
assert(not addon.NpcHasAbilities(42))

local preview = {lines = {}}
function preview:ClearLines() self.lines = {} end
function preview:SetText(text) self.lines[1] = {text = text} end
function preview:AddLine(text, r, g, b)
    self.lines[#self.lines + 1] = {text = text, r = r, g = g, b = b}
end
function preview:GetName() return nil end
function preview:NumLines() return #self.lines end
function preview:Show() self.shown = true end
local function previewHas(text)
    for _, line in ipairs(preview.lines) do
        if line.text == text then return true end
    end
    return false
end
ForeverNPCAbilitiesDB.descriptionModifier = "SHIFT"
ForeverNPCAbilitiesDB.alwaysShowDescriptions = false
ForeverNPCAbilitiesDB.detailDisplayMode = "KEY"
ForeverNPCAbilitiesDB.detailLayout = "UNDER"
ForeverNPCAbilitiesDB.details.range = true
ForeverNPCAbilitiesDB.spellIconSize = 24
local magicPreview = {spellID = 589, texture = "Interface\\Icons\\Spell_Shadow_ShadowWordPain"}
addon.RenderTooltipPreview(preview, false, magicPreview)
assert(preview.shown and previewHas("Known abilities:") and previewHas("(SHIFT for details)"))
assert(not previewHas("Range: 30 yards ") and not previewHas(ForeverNPCAbilitiesSpellData.en[589].description))
assert(preview.lines[3].text:find(":24:24", 1, true))
assert(preview.lines[3].text:find("Shadow Word: Pain", 1, true))
addon.RenderTooltipPreview(preview, true, magicPreview)
assert(previewHas("Range: 30 yards ") and previewHas(ForeverNPCAbilitiesSpellData.en[589].description))
assert(not previewHas("(SHIFT for details)"))
ForeverNPCAbilitiesDB.hideKnownAbilitiesLine = true
ForeverNPCAbilitiesDB.alwaysShowDescriptions = true
ForeverNPCAbilitiesDB.detailLayout = "INLINE"
ForeverNPCAbilitiesDB.colors.magic = {r = 0.1, g = 0.2, b = 0.3}
addon.RenderTooltipPreview(preview, true, magicPreview)
assert(not previewHas("Known abilities:") and not previewHas("Range: 30 yards "))
assert(preview.lines[2].text:find("30 yd", 1, true))
assert(preview.lines[2].r == 0.1 and preview.lines[2].g == 0.2 and preview.lines[2].b == 0.3)

for _, choice in ipairs({
    {133, "Fireball", "name"}, {6546, "Rend", "physical"},
    {3427, "Infected Wound", "disease"}, {14868, "Curse of Agony", "curse"},
    {744, "Poison", "poison"}, {589, "Shadow Word: Pain", "magic"},
}) do
    local color = ForeverNPCAbilitiesDB.colors[choice[3]]
    addon.RenderTooltipPreview(preview, true, {spellID = choice[1], texture = "fallback-icon"})
    assert(preview.lines[2].text:find(choice[2], 1, true))
    assert(preview.lines[2].r == color.r and preview.lines[2].g == color.g and preview.lines[2].b == color.b)
    assert(previewHas(ForeverNPCAbilitiesSpellData.en[choice[1]].description))
end

local originalCurseDescription = ForeverNPCAbilitiesSpellData.en[14868].description
ForeverNPCAbilitiesSpellData.en[14868].description = nil
addon.RenderTooltipPreview(preview, true, {spellID = 14868})
assert(previewHas(ForeverNPCAbilitiesWagoDescriptions.en[14868]))
ForeverNPCAbilitiesSpellData.en[14868].description = originalCurseDescription

ForeverNPCAbilitiesSpellData.en[999002] = {name = "Wago fallback"}
ForeverNPCAbilitiesSpellData.en[999003] = {name = "Client fallback"}
ForeverNPCAbilitiesWagoDescriptions.en[999002] = "Wago fallback description"
ForeverNPCAbilitiesWagoDescriptions.en[999003] = "Less precise Wago description"
local originalGetDescription = C_Spell.GetSpellDescription
C_Spell.GetSpellDescription = function(id)
    if id == 999003 then return "Client fallback description" end
    return originalGetDescription(id)
end
ForeverNPCAbilitiesDB.alwaysShowDescriptions = false
addon.RenderTooltipPreview(preview, false, {spellID = 999002})
assert(not previewHas("Wago fallback description"))
addon.RenderTooltipPreview(preview, true, {spellID = 999002})
assert(previewHas("Wago fallback description"))
addon.RenderTooltipPreview(preview, true, {spellID = 999003})
assert(previewHas("Client fallback description") and not previewHas("Less precise Wago description"))
C_Spell.GetSpellDescription = originalGetDescription
ForeverNPCAbilitiesDB.alwaysShowDescriptions = true

local borders = {}
function CreateFrame(_, _, parent)
    local border = {parent = parent}
    function border:SetFrameLevel() end
    function border:SetSize() end
    function border:ClearAllPoints() end
    function border:SetPoint() end
    function border:Show() self.shown = true end
    function border:Hide() self.shown = false end
    function border:CreateTexture()
        return {
            SetPoint = function() end,
            SetAtlas = function(self, atlas) self.atlas = atlas end,
            SetTexture = function() end,
            SetBlendMode = function() end,
            SetSize = function() end,
            SetVertexColor = function() end,
        }
    end
    borders[#borders + 1] = border
    return border
end
for index = 1, 16 do
    _G["TestPreviewTextLeft" .. index] = {}
    _G["TestGameTooltipTextLeft" .. index] = {}
end
function preview:GetName() return "TestPreview" end
function preview:GetFrameLevel() return 1 end
function GameTooltip:GetName() return "TestGameTooltip" end
function GameTooltip:GetFrameLevel() return 1 end
function GameTooltip:NumLines() return #lines end
C_Spell.GetSpellTexture = function() return "test-icon" end
ForeverNPCAbilitiesDB.abilityIconBorderStyle = "MATCH_DISPEL_FRAME"
for _, choice in ipairs({
    {133, "ui-debuff-border-default-noicon"},
    {6546, "ui-debuff-border-bleed-icon"},
    {3427, "ui-debuff-border-disease-icon"},
    {14868, "ui-debuff-border-curse-icon"},
    {744, "ui-debuff-border-poison-icon"},
    {589, "ui-debuff-border-magic-icon"},
}) do
    addon.RenderTooltipPreview(preview, true, {spellID = choice[1], texture = "fallback-icon"})
    assert(borders[#borders].texture.atlas == choice[2])
end
ForeverNPCAbilitiesDB.abilityIconBorderStyle = "QUICKSLOT"
addon.RenderTooltipPreview(preview, true, magicPreview)
local previewBorder = borders[#borders]
assert(previewBorder.parent == preview and previewBorder.shown)
addon.Abilities[43] = {{name = "Shadow Word: Pain", spellID = 589}}
currentNpcID = 43
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
local liveBorder = borders[#borders]
assert(liveBorder ~= previewBorder and liveBorder.parent == GameTooltip and liveBorder.shown)
addon.RenderTooltipPreview(preview, false, magicPreview)
assert(previewBorder.shown and liveBorder.shown)
ForeverNPCAbilitiesDB.abilityIconBorderStyle = "NONE"
addon.RenderTooltipPreview(preview, false, magicPreview)
assert(not previewBorder.shown and liveBorder.shown)

print("Tooltip ability and description tests passed.")
