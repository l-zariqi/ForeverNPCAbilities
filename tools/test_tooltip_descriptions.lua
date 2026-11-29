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

local manualAddon = {}
assert(loadfile("Abilities.lua"))("ForeverNPCAbilities", manualAddon)
assert(manualAddon.Abilities[254560][1].name == "Curse of Agony")
assert(manualAddon.Abilities[254560][1].spellID == 14868)
addon.Abilities[254560] = manualAddon.Abilities[254560]
assert(loadfile("Database/Abilities/enUS.lua"))()
currentNpcID = 254560
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Curse of Agony"))
assert(hasLine(ForeverNPCAbilitiesSpellData.en[14868].description))

assert(manualAddon.Abilities[256798][1].name == "Flame Shock")
assert(manualAddon.Abilities[256798][1].spellID == 15039)
addon.Abilities[256798] = manualAddon.Abilities[256798]
currentNpcID = 256798
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Flame Shock"))
assert(hasLine(ForeverNPCAbilitiesSpellData.en[15039].description))

assert(manualAddon.Abilities[256749][1].name == "Enrage")
assert(manualAddon.Abilities[256749][1].spellID == 8599)
addon.Abilities[256749] = manualAddon.Abilities[256749]
currentNpcID = 256749
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Enrage"))
assert(not hasLine("Dazed"))

assert(manualAddon.Abilities[263071][1].name == "Enrage")
assert(manualAddon.Abilities[263071][1].spellID == 8599)
assert(manualAddon.Abilities[263071][2].name == "Hamstring")
assert(manualAddon.Abilities[263071][2].spellID == 9080)
assert(manualAddon.Abilities[263071][3].name == "Wind Strike")
assert(manualAddon.Abilities[263071][3].spellID == 1270400)
addon.Abilities[263071] = manualAddon.Abilities[263071]
currentNpcID = 263071
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Enrage"))
assert(hasLine("Hamstring"))
assert(hasLine("Wind Strike"))
assert(not hasLine("Dazed"))

local generatedAddon = {Abilities = {}}
assert(loadfile("Database/wowheadAbilities.lua"))("ForeverNPCAbilities", generatedAddon)
local mergedAddon = {Abilities = {[259758] = {{name = "Manual", spellID = 1}}}}
assert(loadfile("Database/wowheadAbilities.lua"))("ForeverNPCAbilities", mergedAddon)
assert(mergedAddon.Abilities[259758][1].name == "Manual")
assert(mergedAddon.Abilities[259758][3].name == "Smash")
assert(generatedAddon.Abilities[259758][2].name == "Smash")
assert(generatedAddon.Abilities[259758][3].name == "War Stomp")
assert(generatedAddon.Abilities[259758][4].name == "Shoot")
assert(generatedAddon.Abilities[259758][4].spellID == 1316579)
addon.Abilities[259758] = generatedAddon.Abilities[259758]
currentNpcID = 259758
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasAbility("Smash"))
assert(hasAbility("War Stomp"))
assert(hasAbility("Shoot"))
assert(not hasLine("Dazed"))

assert(manualAddon.Abilities[257017][1].name == "Tendon Rip")
assert(manualAddon.Abilities[257017][1].spellID == 3604)
addon.Abilities[257017] = manualAddon.Abilities[257017]
currentNpcID = 257017
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Tendon Rip"))
assert(hasLine("Reduces an enemy's movement speed by 71% for 8 sec."))

assert(manualAddon.Abilities[259269][1].name == "Fevered Fatigue")
assert(manualAddon.Abilities[259269][1].spellID == 8139)
addon.Abilities[259269] = manualAddon.Abilities[259269]
currentNpcID = 259269
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(hasLine("Fevered Fatigue"))
assert(hasLine(ForeverNPCAbilitiesSpellData.en[8139].description))

addon.Abilities[42] = {"Dazed"}
ForeverNPCAbilitiesDB.learned[42] = {[1604] = "Dazed"}
currentNpcID = 42
lines = {}
hooks.OnTooltipSetUnit(GameTooltip)
assert(not hasLine("Known abilities:"))
assert(not hasLine("Observed in combat"))
assert(not hasLine("Dazed"))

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
