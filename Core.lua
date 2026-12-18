local addonName, addon = ...
local L = addon.L
local descriptionKeyBinding = "CLICK ForeverNPCAbilitiesDescriptionKeyButton:LeftButton"
local defaultSpellIconSize = 16
local minimumSpellIconSize = 8
local maximumSpellIconSize = 32
local defaultAbilityIconBorderStyle = "MATCH_DISPEL_FRAME"

local dispelBorderAtlases = {
    curse = {
        noIcon = "ui-debuff-border-curse-noicon",
        withIcon = "ui-debuff-border-curse-icon",
    },
    disease = {
        noIcon = "ui-debuff-border-disease-noicon",
        withIcon = "ui-debuff-border-disease-icon",
    },
    magic = {
        noIcon = "ui-debuff-border-magic-noicon",
        withIcon = "ui-debuff-border-magic-icon",
    },
    physical = {
        noIcon = "ui-debuff-border-bleed-noicon",
        withIcon = "ui-debuff-border-bleed-icon",
    },
    poison = {
        noIcon = "ui-debuff-border-poison-noicon",
        withIcon = "ui-debuff-border-poison-icon",
    },
}

local abilityIconBorderStyles = {
    NONE = {
        label = "None",
    },
    QUICKSLOT = {
        label = "Quickslot frame",
        texture = "Interface\\Buttons\\UI-Quickslot2",
        scale = 64 / 37,
    },
    AURA_ICON_FRAME = {
        label = "Aura frame",
        atlas = "ui-debuff-border-default-noicon",
        previewAtlas = "ui-debuff-border-default-noicon",
        dispelAtlases = {
            curse = dispelBorderAtlases.curse.noIcon,
            disease = dispelBorderAtlases.disease.noIcon,
            magic = dispelBorderAtlases.magic.noIcon,
            physical = dispelBorderAtlases.physical.noIcon,
            poison = dispelBorderAtlases.poison.noIcon,
        },
        scale = 4 / 3,
        tint = false,
    },
    MATCH_DISPEL_FRAME = {
        label = "Aura icon frame",
        atlas = "ui-debuff-border-default-noicon",
        previewAtlas = dispelBorderAtlases.curse.withIcon,
        dispelAtlases = {
            curse = dispelBorderAtlases.curse.withIcon,
            disease = dispelBorderAtlases.disease.withIcon,
            magic = dispelBorderAtlases.magic.withIcon,
            physical = dispelBorderAtlases.physical.withIcon,
            poison = dispelBorderAtlases.poison.withIcon,
        },
        scale = 4 / 3,
        tint = false,
    },
}

local abilityIconBorderStyleOrder = {
    "NONE",
    "QUICKSLOT",
    "AURA_ICON_FRAME",
    "MATCH_DISPEL_FRAME",
}

addon.AbilityIconBorderStyles = abilityIconBorderStyles
addon.AbilityIconBorderStyleOrder = abilityIconBorderStyleOrder

local defaultAbilityColors = {
    name = {r = 1, g = 0.82, b = 0},
    description = {r = 1, g = 1, b = 1},
    details = {r = 0.85, g = 0.85, b = 0.85},
    poison = {r = 0.596078, g = 0.870588, b = 0},
    curse = {r = 0.690196, g = 0.196078, b = 0.909804},
    disease = {r = 0.913725, g = 0.447059, b = 0.090196},
    magic = {r = 0, g = 0.482353, b = 0.956863},
    physical = {r = 0.898039, g = 0.011765, b = 0.086275},
}

local previousDefaultAbilityColors = {
    poison = {{r = 0, g = 1, b = 0}},
    curse = {{r = 0.65, g = 0.35, b = 1}},
    disease = {{r = 0.75, g = 0.48, b = 0.24}},
    magic = {
        {r = 0.35, g = 0.65, b = 1},
        {r = 0, g = 0.462745, b = 0.921569},
    },
    physical = {{r = 1, g = 0.25, b = 0.25}},
}

local function migrateDefaultAbilityColors(colors)
    for key, previousColors in pairs(previousDefaultAbilityColors) do
        local color = colors[key]
        if type(color) == "table" then
            for _, previousColor in ipairs(previousColors) do
                if color.r == previousColor.r
                    and color.g == previousColor.g
                    and color.b == previousColor.b
                then
                    local defaultColor = defaultAbilityColors[key]
                    color.r = defaultColor.r
                    color.g = defaultColor.g
                    color.b = defaultColor.b
                    break
                end
            end
        end
    end
end

local function isSecretValue(value)
    return type(issecretvalue) == "function" and issecretvalue(value)
end

local abilityNameColorByDispelType = {
    poison = "poison",
    curse = "curse",
    disease = "disease",
    magic = "magic",
}

local database
local state = addon.State
local abilityIconBorders = setmetatable({}, {__mode = "k"})

local function hideAbilityIconBorders(tooltip)
    for _, border in pairs(abilityIconBorders[tooltip] or {}) do
        border:Hide()
    end
end

local function addAbilityIconBorder(tooltip, lineIndex, iconSize, r, g, b, dispelColorKey)
    local tooltipName = tooltip:GetName()
    local line = tooltipName and _G[tooltipName .. "TextLeft" .. lineIndex]
    if not line then
        return
    end

    local borders = abilityIconBorders[tooltip]
    if not borders then
        borders = {}
        abilityIconBorders[tooltip] = borders
    end
    local border = borders[lineIndex]
    if not border then
        border = CreateFrame("Frame", nil, tooltip)
        border:SetFrameLevel(tooltip:GetFrameLevel() + 1)
        border:SetSize(iconSize, iconSize)

        border.texture = border:CreateTexture(nil, "OVERLAY")
        border.texture:SetPoint("CENTER")
        borders[lineIndex] = border
    end

    local style = abilityIconBorderStyles[database.abilityIconBorderStyle]
    if style.atlas then
        local atlas = style.dispelAtlases and style.dispelAtlases[dispelColorKey] or style.atlas
        border.texture:SetAtlas(atlas)
    else
        border.texture:SetTexture(style.texture)
    end
    border.texture:SetBlendMode(style.blendMode or "BLEND")
    border:SetSize(iconSize, iconSize)
    border.texture:SetSize(iconSize * style.scale, iconSize * style.scale)
    border.texture:SetVertexColor(r, g, b)
    if style.tint == false then
        border.texture:SetVertexColor(1, 1, 1)
    end
    border:ClearAllPoints()
    border:SetPoint("TOPLEFT", line, "TOPLEFT", 0, 0)
    border:Show()
end

local function normalizeTooltipLineFont(tooltip, lineIndex)
    local tooltipName = tooltip:GetName()
    local line = tooltipName and _G[tooltipName .. "TextLeft" .. lineIndex]
    if not line then
        return
    end
    if line.SetFontObject and _G.GameTooltipText then
        line:SetFontObject(_G.GameTooltipText)
    elseif line.SetFont and _G.GameTooltipText and _G.GameTooltipText.GetFont then
        local font, size, flags = _G.GameTooltipText:GetFont()
        if font then
            line:SetFont(font, size, flags)
        end
    end
end

if GameTooltip:HasScript("OnHide") then
    GameTooltip:HookScript("OnHide", hideAbilityIconBorders)
end
if GameTooltip:HasScript("OnTooltipCleared") then
    GameTooltip:HookScript("OnTooltipCleared", hideAbilityIconBorders)
end

local function getAbilityColor(colorKey)
    if type(database) ~= "table" then
        local defaultColor = defaultAbilityColors[colorKey] or defaultAbilityColors.name
        return defaultColor.r, defaultColor.g, defaultColor.b
    end

    if type(database.colors) ~= "table" then
        database.colors = {}
    end
    migrateDefaultAbilityColors(database.colors)
    local previousNameColor = database.colors.name
    if type(previousNameColor) == "table"
        and previousNameColor.r == 1
        and previousNameColor.g == 1
        and previousNameColor.b == 1
    then
        previousNameColor.r = defaultAbilityColors.name.r
        previousNameColor.g = defaultAbilityColors.name.g
        previousNameColor.b = defaultAbilityColors.name.b
    end
    local previousDescriptionColor = database.colors.description
    if type(previousDescriptionColor) == "table"
        and previousDescriptionColor.r == 1
        and previousDescriptionColor.g == 0.82
        and previousDescriptionColor.b == 0
    then
        previousDescriptionColor.r = defaultAbilityColors.description.r
        previousDescriptionColor.g = defaultAbilityColors.description.g
        previousDescriptionColor.b = defaultAbilityColors.description.b
    end

    for key, defaultColor in pairs(defaultAbilityColors) do
        if type(database.colors[key]) ~= "table" then
            database.colors[key] = {r = defaultColor.r, g = defaultColor.g, b = defaultColor.b}
        else
            if type(database.colors[key].r) ~= "number" then
                database.colors[key].r = defaultColor.r
            end
            if type(database.colors[key].g) ~= "number" then
                database.colors[key].g = defaultColor.g
            end
            if type(database.colors[key].b) ~= "number" then
                database.colors[key].b = defaultColor.b
            end
        end
    end

    local color = database.colors[colorKey] or defaultAbilityColors[colorKey]
    return color.r, color.g, color.b
end

local function getNpcIDFromGUID(guid)
    if type(guid) ~= "string" or isSecretValue(guid) then
        return nil
    end

    local npcID = guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
        or guid:match("^Vehicle%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    if npcID then
        return tonumber(npcID)
    end

    local legacyID = guid:match("^0xF130(%x%x%x%x)")
    if legacyID then
        return tonumber(legacyID, 16)
    end
end

local function getNpcID(unit)
    return getNpcIDFromGUID(UnitGUID(unit))
end

local excludedSpellIDs = {
    [1604] = true,
    [26683] = true,
    [43958] = true,
    [1229451] = true,
    [1229741] = true,
    [1326064] = true,
    [1327082] = true,
}

local function isExcludedAbility(name, spellID)
    return excludedSpellIDs[tonumber(spellID)]
        or (type(name) == "string" and string.lower(name) == "dazed")
end

local function getSpellTexture(spellID)
    if not spellID then
        return nil
    end

    if C_Spell and type(C_Spell.GetSpellTexture) == "function" then
        local texture = C_Spell.GetSpellTexture(spellID)
        if texture then
            return texture
        end
    end

    if type(GetSpellTexture) == "function" then
        return GetSpellTexture(spellID)
    end
end

local function getSpellDescription(spellID)
    if not spellID then
        return nil
    end

    if C_Spell and type(C_Spell.GetSpellDescription) == "function" then
        local description = C_Spell.GetSpellDescription(spellID)
        if type(description) == "string" and description ~= "" then
            return description
        end
    end

    if type(GetSpellDescription) == "function" then
        local description = GetSpellDescription(spellID)
        if type(description) == "string" and description ~= "" then
            return description
        end
    end

    local descriptions = ForeverNPCAbilitiesWagoDescriptions
    if descriptions then
        local localized = descriptions[addon.spellLocale]
        return (localized and localized[spellID]) or (descriptions.en and descriptions.en[spellID])
    end
end

local function schoolNameFromMask(mask)
    if type(mask) ~= "number" or mask == 0 then
        return nil
    end

    local schools = {
        {mask = 1, name = L["Physical"]},
        {mask = 2, name = L["Holy"]},
        {mask = 4, name = L["Fire"]},
        {mask = 8, name = L["Nature"]},
        {mask = 16, name = L["Frost"]},
        {mask = 32, name = L["Shadow"]},
        {mask = 64, name = L["Arcane"]},
    }
    local names = {}
    for _, school in ipairs(schools) do
        if mask % (school.mask * 2) >= school.mask then
            names[#names + 1] = school.name
        end
    end
    return #names > 0 and table.concat(names, "/") or nil
end

local function getSpellSchool(spellID)
    if not spellID then
        return nil
    end

    local schoolMasks = ForeverNPCAbilitiesSpellSchools
    local mask = schoolMasks and schoolMasks[spellID]
    if not mask and database and database.spellSchools then
        mask = database.spellSchools[spellID]
    end
    return schoolNameFromMask(mask)
end

local function getSpellEffectData(spellID)
    local englishSpells = ForeverNPCAbilitiesSpellData and ForeverNPCAbilitiesSpellData.en
    return englishSpells and englishSpells[spellID]
end

local function getExtraDetails(spellID)
    local data = ForeverNPCAbilitiesWagoExtraDetails
    local record = data and data[spellID]
    if not record then
        return nil, nil
    end
    local seconds = record.cooldown_ms and record.cooldown_ms / 1000
    local cooldown = seconds and string.format("%g %s", seconds, seconds == 1 and "second" or "seconds")
    local powerTypes = {[0] = L["Mana"], [2] = L["Focus"], [3] = L["Energy"]}
    local resource = powerTypes[record.power_type]
    local cost = resource and record.cost and (tostring(record.cost) .. " " .. resource)
    return cooldown, cost
end

local function getLocalizedSpell(spellID)
    local localized = addon.spellLocale ~= "en" and ForeverNPCAbilitiesSpellData
        and ForeverNPCAbilitiesSpellData[addon.spellLocale]
    return localized and spellID and localized[tonumber(spellID)]
end

local function getAbilityNameColorKey(ability)
    local mechanic = type(ability.mechanic) == "string" and string.lower(ability.mechanic) or ""
    local description = type(ability.description) == "string" and string.lower(ability.description) or ""
    if mechanic == "bleeding"
        or description:find("bleed", 1, true)
        or description:find("blutung", 1, true)
        or description:find("blutet", 1, true)
    then
        return "physical"
    end

    local dispelType = type(ability.dispelType) == "string" and string.lower(ability.dispelType) or ""
    local colorKey = abilityNameColorByDispelType[dispelType]
    if colorKey then
        return colorKey
    end

    return "name"
end

local function formatBinding(binding)
    local parts = {}
    local labels = {
        CTRL = "CTRL",
        ALT = "ALT",
        SHIFT = "SHIFT",
    }
    for part in binding:gmatch("[^-]+") do
        parts[#parts + 1] = labels[part] or part
    end
    return table.concat(parts, "+")
end

local function getDescriptionKeyLabel()
    if database and database.descriptionModifier then
        return formatBinding(database.descriptionModifier)
    end

    local key1, key2 = GetBindingKey(descriptionKeyBinding)
    if key1 and key2 then
        return formatBinding(key1) .. L[" or "] .. formatBinding(key2)
    end
    local key = key1 or key2
    return key and formatBinding(key) or nil
end

local function formatInlineDetail(value)
    local localized = addon.LocalizeDetail(value, true)
    if localized then
        return localized
    end
    return tostring(value):gsub("%a+", function(word)
        local unit = string.lower(word)
        if unit == "yard" or unit == "yards" then
            return "yd"
        elseif unit == "second" or unit == "seconds" then
            return "s"
        end
        return word
    end):gsub("%s+$", "")
end

local function localizeDetail(value)
    return addon.LocalizeDetail(value) or value
end

local function addAbilityLine(tooltip, ability, keyActive)
    if keyActive == nil then
        keyActive = state.descriptionKeyDown
    end
    local iconSize = database.spellIconSize or defaultSpellIconSize
    iconSize = math.max(minimumSpellIconSize, math.min(maximumSpellIconSize, iconSize))
    local icon = database.hideAbilityIcons ~= true and ability.texture
        and ("|T" .. tostring(ability.texture) .. ":" .. iconSize .. ":" .. iconSize .. ":0:0:64:64:4:60:4:60|t ")
        or ""
    local details = database.details
    local showDetails = database.detailDisplayMode == "ALWAYS"
        or (database.detailDisplayMode == "KEY" and keyActive)
    local detailR, detailG, detailB = getAbilityColor("details")
    local inlineDetails = {}
    local underneathDetails = {}
    if details and showDetails then
        if details.range and ability.range and ability.range ~= "" then
            if database.detailLayout == "INLINE" then
                inlineDetails[#inlineDetails + 1] = formatInlineDetail(ability.range)
            else
                underneathDetails[#underneathDetails + 1] = L["Range: "] .. localizeDetail(ability.range)
            end
        end
        if details.castTime and ability.castTime and ability.castTime ~= "" then
            if database.detailLayout == "INLINE" then
                inlineDetails[#inlineDetails + 1] = formatInlineDetail(ability.castTime)
            else
                underneathDetails[#underneathDetails + 1] = L["Cast time: "] .. localizeDetail(ability.castTime)
            end
        end
        if details.spellSchool and ability.spellSchool and ability.spellSchool ~= "" then
            if database.detailLayout == "INLINE" then
                inlineDetails[#inlineDetails + 1] = ability.spellSchool
            else
                underneathDetails[#underneathDetails + 1] = L["Spell school: "] .. ability.spellSchool
            end
        end
        if details.dispelType and ability.dispelType and ability.dispelType ~= "" then
            if database.detailLayout == "INLINE" then
                inlineDetails[#inlineDetails + 1] = localizeDetail(ability.dispelType)
            else
                underneathDetails[#underneathDetails + 1] = L["Dispel type: "] .. localizeDetail(ability.dispelType)
            end
        end
        if details.cooldown and ability.cooldown then
            if database.detailLayout == "INLINE" then
                inlineDetails[#inlineDetails + 1] = L["Cooldown: "] .. formatInlineDetail(ability.cooldown)
            else
                underneathDetails[#underneathDetails + 1] = L["Cooldown: "] .. localizeDetail(ability.cooldown)
            end
        end
        if details.cost and ability.cost then
            if database.detailLayout == "INLINE" then
                inlineDetails[#inlineDetails + 1] = L["Cost: "] .. ability.cost
            else
                underneathDetails[#underneathDetails + 1] = L["Cost: "] .. ability.cost
            end
        end
    end
    local nameColorKey = database.colorAbilityNames and getAbilityNameColorKey(ability) or "name"
    local nameR, nameG, nameB = getAbilityColor(nameColorKey)
    local nameText = icon .. ability.name
    if #inlineDetails > 0 then
        nameText = nameText
            .. string.format(
                " |cFF%02X%02X%02X(%s)|r",
                math.floor(detailR * 255 + 0.5),
                math.floor(detailG * 255 + 0.5),
                math.floor(detailB * 255 + 0.5),
                table.concat(inlineDetails, ", ")
            )
    end
    tooltip:AddLine(nameText, nameR, nameG, nameB, true)
    normalizeTooltipLineFont(tooltip, tooltip:NumLines())
    if icon ~= "" and database.abilityIconBorderStyle ~= "NONE" then
        addAbilityIconBorder(
            tooltip,
            tooltip:NumLines(),
            iconSize,
            nameR,
            nameG,
            nameB,
            getAbilityNameColorKey(ability)
        )
    end
    for _, detail in ipairs(underneathDetails) do
        tooltip:AddLine(detail, detailR, detailG, detailB, true)
        normalizeTooltipLineFont(tooltip, tooltip:NumLines())
    end
    local descriptionR, descriptionG, descriptionB = getAbilityColor("description")
    if (database.alwaysShowDescriptions or keyActive)
        and ability.description
        and ability.description ~= ""
    then
        tooltip:AddLine(ability.description, descriptionR, descriptionG, descriptionB, true)
        normalizeTooltipLineFont(tooltip, tooltip:NumLines())
    end
end

local function addDescriptionKeyHint(tooltip, keyActive)
    local detailsNeedKey = database.detailDisplayMode == "KEY"
        and (database.details.range or database.details.castTime
            or database.details.spellSchool or database.details.dispelType
            or database.details.cooldown or database.details.cost)
    local descriptionKey = (not database.alwaysShowDescriptions or detailsNeedKey)
        and not keyActive and getDescriptionKeyLabel()
    if descriptionKey then
        tooltip:AddLine(string.format(L["(%s for details)"], descriptionKey), 0.8, 0.8, 0.8, true)
        normalizeTooltipLineFont(tooltip, tooltip:NumLines())
    end
end

function addon.RenderTooltipPreview(tooltip, keyActive, previewSpell)
    hideAbilityIconBorders(tooltip)
    tooltip:ClearLines()
    tooltip:SetText(L["Example NPC"], 1, 1, 1)

    local spellID = previewSpell.spellID
    local spell = getSpellEffectData(spellID)
    local localizedSpell = getLocalizedSpell(spellID)
    local cooldown, cost = getExtraDetails(spellID)
    local description = localizedSpell and localizedSpell.description
    if not description and addon.spellLocale ~= "en" then
        description = getSpellDescription(spellID)
    end
    description = description or spell.description or getSpellDescription(spellID)
    if not database.hideKnownAbilitiesLine then
        local r, g, b = getAbilityColor("details")
        tooltip:AddLine(L["Known abilities:"], r, g, b, true)
    end
    addAbilityLine(tooltip, {
        name = (localizedSpell and localizedSpell.name) or spell.name,
        description = description,
        texture = getSpellTexture(spellID) or previewSpell.texture,
        range = spell.range,
        castTime = spell.cast_time,
        spellSchool = getSpellSchool(spellID),
        dispelType = spell.dispel_type,
        mechanic = spell.mechanic,
        cooldown = cooldown,
        cost = cost,
    }, keyActive)
    addDescriptionKeyHint(tooltip, keyActive)
    tooltip:Show()
end

local function refreshGameTooltip()
    if addon.RefreshDungeonWindow then
        addon.RefreshDungeonWindow()
    end
    if addon.RefreshInstancePreview then
        addon.RefreshInstancePreview()
    end
    if not GameTooltip:IsShown() then
        return
    end

    local _, unit = GameTooltip:GetUnit()
    if not isSecretValue(unit) and unit then
        local exists = UnitExists(unit)
        if not isSecretValue(exists) and exists then
            GameTooltip:SetUnit(unit)
        end
    end
end

local renderNpcAbilities

local function appendAbilities(tooltip, tooltipData)
    if tooltip ~= GameTooltip then
        return
    end

    hideAbilityIconBorders(tooltip)

    if not database or not database.enabled then
        return
    end

    local _, unit = tooltip:GetUnit()
    if isSecretValue(unit) then
        unit = nil
    end
    local function restrictedVisibility()
        if state.debugEnabled then
            tooltip:AddLine("FNA debug: unit visibility is restricted", 0.5, 0.8, 1, true)
            tooltip:Show()
        end
    end
    if unit then
        local exists = UnitExists(unit)
        if isSecretValue(exists) then
            restrictedVisibility()
            return
        end
        if not exists then
            unit = nil
        end
    end

    if unit then
        local isEnemy = UnitCanAttack("player", unit)
        if isSecretValue(isEnemy) then
            restrictedVisibility()
            return
        end
        local isNeutral = false
        if not isEnemy then
            local reaction = UnitReaction("player", unit)
            if isSecretValue(reaction) then
                restrictedVisibility()
                return
            end
            isNeutral = reaction == 4
        end
        local isFriendly = false
        if not isNeutral then
            isFriendly = UnitIsFriend("player", unit)
            if isSecretValue(isFriendly) then
                restrictedVisibility()
                return
            end
        end
        if (isEnemy and not database.showEnemyUnits)
            or (isFriendly and not database.showFriendlyUnits)
            or (isNeutral and not database.showNeutralUnits)
            or (not isEnemy and not isFriendly and not isNeutral)
        then
            return
        end
    elseif not database.showEnemyUnits
        or not database.showFriendlyUnits
        or not database.showNeutralUnits
    then
        if state.debugEnabled then
            tooltip:AddLine("FNA debug: cannot apply unit visibility filters", 0.5, 0.8, 1, true)
            tooltip:Show()
        end
        return
    end

    local tooltipGUID = tooltipData and tooltipData.guid
    local npcID = getNpcIDFromGUID(tooltipGUID)
    if not npcID and unit then
        npcID = getNpcID(unit)
    end
    if not npcID then
        if state.debugEnabled then
            local reason = isSecretValue(tooltipGUID)
                and "NPC identity is restricted"
                or "unable to resolve NPC ID"
            tooltip:AddLine("FNA debug: " .. reason, 0.5, 0.8, 1, true)
            tooltip:Show()
        end
        return
    end

    renderNpcAbilities(tooltip, npcID)
end

renderNpcAbilities = function(tooltip, npcID, hideKnownAbilitiesLine)
    database = type(database) == "table" and database
        or (type(ForeverNPCAbilitiesDB) == "table" and ForeverNPCAbilitiesDB)
    if type(database) ~= "table" then
        database = {}
    end
    local knownAbilities = {}
    local knownNames = {}
    local npcData = ForeverNPCAbilitiesNpcData and ForeverNPCAbilitiesNpcData[npcID]
    local function addKnownAbility(name, spellID, description, metadata)
        if type(name) ~= "string" or name == "" or isExcludedAbility(name, spellID) then
            return
        end
        local normalizedName = string.lower(name)
        local existing = knownNames[normalizedName]
        metadata = metadata or {}
        local effectData = getSpellEffectData(spellID)
        local localizedSpell = getLocalizedSpell(spellID)
        if localizedSpell then
            -- English name/description stay the fallback; prefer the client's
            -- own localized text over bundled English when none is bundled.
            local englishName = name
            name = localizedSpell.name or name
            normalizedName = string.lower(name)
            existing = knownNames[normalizedName] or knownNames[string.lower(englishName)]
            description = localizedSpell.description or getSpellDescription(spellID) or description
        elseif addon.spellLocale ~= "en" and spellID then
            local clientDescription = getSpellDescription(spellID)
            if clientDescription then
                description = clientDescription
            end
        end
        if type(description) ~= "string" or description == "" then
            description = effectData and effectData.description
            if type(description) ~= "string" or description == "" then
                description = getSpellDescription(spellID)
            end
        end
        if type(description) ~= "string" or description == "" then
            description = metadata.fallbackDescription
        end
        local texture = getSpellTexture(spellID)
        local cooldown, cost = getExtraDetails(spellID)
        if not texture and type(metadata.iconName) == "string" and metadata.iconName ~= "" then
            texture = "Interface\\Icons\\" .. metadata.iconName
        end
        local spellSchool = metadata.spellSchool or getSpellSchool(spellID)
            or schoolNameFromMask(metadata.schoolMask)
        if not existing then
            existing = {
                name = name,
                spellID = spellID,
                description = description,
                texture = texture,
                range = metadata.range,
                castTime = metadata.castTime,
                spellSchool = spellSchool,
                dispelType = metadata.dispelType or (effectData and effectData.dispel_type),
                mechanic = metadata.mechanic or (effectData and effectData.mechanic),
                cooldown = cooldown,
                cost = cost,
            }
            knownNames[normalizedName] = existing
            knownAbilities[#knownAbilities + 1] = existing
        else
            existing.description = existing.description or description
            existing.spellID = existing.spellID or spellID
            existing.texture = existing.texture or texture
            existing.range = existing.range or metadata.range
            existing.castTime = existing.castTime or metadata.castTime
            existing.spellSchool = existing.spellSchool or spellSchool
            existing.dispelType = existing.dispelType or metadata.dispelType or (effectData and effectData.dispel_type)
            existing.mechanic = existing.mechanic or metadata.mechanic or (effectData and effectData.mechanic)
            existing.cooldown = existing.cooldown or cooldown
            existing.cost = existing.cost or cost
        end
    end

    local manualAbilities = addon.Abilities[npcID]
    if type(manualAbilities) == "table" and not (npcData and npcData.only_listed_spells) then
        for _, ability in ipairs(manualAbilities) do
            if type(ability) == "table" then
                addKnownAbility(ability.name, ability.spellID, ability.description, ability)
            else
                addKnownAbility(ability)
            end
        end
    end

    local englishSpells = ForeverNPCAbilitiesSpellData and ForeverNPCAbilitiesSpellData.en
    if npcData and type(npcData.classic_spell_ids) == "table" and type(englishSpells) == "table" then
        for _, spellID in ipairs(npcData.classic_spell_ids) do
            local spell = englishSpells[spellID]
            local spellName = spell and spell.name
            if not spellName and C_Spell and type(C_Spell.GetSpellName) == "function" then
                spellName = C_Spell.GetSpellName(spellID)
            end
            if not spellName and type(GetSpellInfo) == "function" then
                spellName = GetSpellInfo(spellID)
            end
            addKnownAbility(
                spellName,
                spellID,
                (spell and spell.description) or getSpellDescription(spellID),
                {
                    range = spell and spell.range,
                    castTime = spell and spell.cast_time,
                    spellSchool = getSpellSchool(spellID),
                    dispelType = spell and spell.dispel_type,
                    mechanic = spell and spell.mechanic,
                }
            )
        end
    end

    local function alphabetical(left, right)
        if type(strcmputf8i) == "function" then
            local comparison = strcmputf8i(left.name, right.name)
            if comparison ~= 0 then
                return comparison < 0
            end
            return left.name < right.name
        end
        local leftName, rightName = string.lower(left.name), string.lower(right.name)
        if leftName ~= rightName then
            return leftName < rightName
        end
        return left.name < right.name
    end
    local function byID(left, right)
        local leftID, rightID = tonumber(left.spellID), tonumber(right.spellID)
        if leftID ~= rightID then
            if not leftID then return false end
            if not rightID then return true end
            return leftID < rightID
        end
        return alphabetical(left, right)
    end

    if database.abilitySortOrder == "ALPHABETICAL" then
        table.sort(knownAbilities, alphabetical)
    elseif database.abilitySortOrder == "ID" then
        table.sort(knownAbilities, byID)
    end

    local observedSpells = database.learned[npcID]
    local shownNames = {}
    local hasKnownAbilities = #knownAbilities > 0

    if hasKnownAbilities then
        if not database.hideKnownAbilitiesLine and not hideKnownAbilitiesLine then
            local detailsR, detailsG, detailsB = getAbilityColor("details")
            tooltip:AddLine(L["Known abilities:"], detailsR, detailsG, detailsB, true)
            normalizeTooltipLineFont(tooltip, tooltip:NumLines())
        end
        for _, ability in ipairs(knownAbilities) do
            addAbilityLine(tooltip, ability)
            shownNames[string.lower(ability.name)] = true
        end
    end

    local newObservedSpells = {}
    if type(observedSpells) == "table" and not (npcData and npcData.only_listed_spells) then
        for spellID, spellName in pairs(observedSpells) do
            local normalizedName = type(spellName) == "string" and string.lower(spellName)
            if normalizedName and spellName ~= ""
                and not isExcludedAbility(spellName, spellID)
                and not shownNames[normalizedName]
            then
                local numericSpellID = tonumber(spellID)
                local effectData = getSpellEffectData(numericSpellID)
                local cooldown, cost = getExtraDetails(numericSpellID)
                newObservedSpells[#newObservedSpells + 1] = {
                    name = spellName,
                    spellID = numericSpellID,
                    description = getSpellDescription(numericSpellID),
                    texture = getSpellTexture(numericSpellID),
                    spellSchool = getSpellSchool(numericSpellID),
                    dispelType = effectData and effectData.dispel_type,
                    mechanic = effectData and effectData.mechanic,
                    cooldown = cooldown,
                    cost = cost,
                }
                shownNames[normalizedName] = true
            end
        end
    end

    if state.debugEnabled then
        local learnedCount = 0
        if type(observedSpells) == "table" then
            for _ in pairs(observedSpells) do
                learnedCount = learnedCount + 1
            end
        end
        tooltip:AddLine(
            string.format(
                "FNA debug: NPC %d, %d cataloged, %d observed",
                npcID,
                #knownAbilities,
                learnedCount
            ),
            0.5,
            0.8,
            1,
            true
        )
        tooltip:Show()
    end

    if #newObservedSpells > 0 then
        if database.abilitySortOrder == "ID" then
            table.sort(newObservedSpells, byID)
        elseif database.abilitySortOrder == "ALPHABETICAL" then
            table.sort(newObservedSpells, alphabetical)
        else
            table.sort(newObservedSpells, function(left, right)
                return left.name < right.name
            end)
        end
        tooltip:AddLine(L["Observed in combat"], 1, 0.82, 0)
        normalizeTooltipLineFont(tooltip, tooltip:NumLines())
        for _, ability in ipairs(newObservedSpells) do
            addAbilityLine(tooltip, ability)
        end
    end

    local hasAbilities = hasKnownAbilities or #newObservedSpells > 0
    if hasAbilities then
        addDescriptionKeyHint(tooltip, state.descriptionKeyDown)
    end

    if hasAbilities then
        tooltip:Show()
    end
    return hasAbilities
end

function addon.RenderNpcAbilities(tooltip, npcID, hideKnownAbilitiesLine)
    hideAbilityIconBorders(tooltip)
    return renderNpcAbilities(tooltip, npcID, hideKnownAbilitiesLine)
end

function addon.NpcHasAbilities(npcID)
    local npcData = ForeverNPCAbilitiesNpcData and ForeverNPCAbilitiesNpcData[npcID]
    if not (npcData and npcData.only_listed_spells)
        and type(addon.Abilities) == "table"
        and type(addon.Abilities[npcID]) == "table"
    then
        for _, ability in ipairs(addon.Abilities[npcID]) do
            local name = type(ability) == "table" and ability.name or ability
            local spellID = type(ability) == "table" and ability.spellID or nil
            if type(name) == "string" and name ~= "" and not isExcludedAbility(name, spellID) then
                return true
            end
        end
    end

    if type(npcData) == "table" then
        if type(npcData.classic_spell_ids) == "table" then
            for _, spellID in ipairs(npcData.classic_spell_ids) do
                if not isExcludedAbility(nil, spellID) then
                    return true
                end
            end
        end
        if type(npcData.sod_spell_ids) == "table" then
            for _, spellID in ipairs(npcData.sod_spell_ids) do
                if not isExcludedAbility(nil, spellID) then
                    return true
                end
            end
        end
    end

    local learned = type(ForeverNPCAbilitiesDB) == "table"
        and type(ForeverNPCAbilitiesDB.learned) == "table"
        and ForeverNPCAbilitiesDB.learned[npcID]
    if not (npcData and npcData.only_listed_spells) and type(learned) == "table" then
        for spellID, spellName in pairs(learned) do
            if type(spellName) == "string" and spellName ~= ""
                and not isExcludedAbility(spellName, spellID)
            then
                return true
            end
        end
    end
    return false
end

if type(GameTooltip.GetPrimaryTooltipData) == "function"
    and TooltipDataProcessor
    and type(TooltipDataProcessor.AddTooltipPostCall) == "function"
    and Enum
    and Enum.TooltipDataType
    and Enum.TooltipDataType.Unit
then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, appendAbilities)
    state.tooltipHookRegistered = true
    state.tooltipHookMethod = "registered (tooltip data)"
elseif GameTooltip:HasScript("OnTooltipSetUnit") then
    GameTooltip:HookScript("OnTooltipSetUnit", appendAbilities)
    state.tooltipHookRegistered = true
    state.tooltipHookMethod = "registered (legacy script)"
else
    state.tooltipHookMethod = "unsupported by this client"
end

local descriptionKeyFrame = CreateFrame("Frame")
local descriptionInputLatched = false
local modifierKeys = {
    CTRL = {LCTRL = true, RCTRL = true},
    ALT = {LALT = true, RALT = true},
    SHIFT = {LSHIFT = true, RSHIFT = true},
}

local function isDescriptionKeyDown()
    if database and database.descriptionModifier == "CTRL" then
        return IsControlKeyDown()
    elseif database and database.descriptionModifier == "ALT" then
        return IsAltKeyDown()
    elseif database and database.descriptionModifier == "SHIFT" then
        return IsShiftKeyDown()
    end

    local key1, key2 = GetBindingKey(descriptionKeyBinding)
    for _, binding in ipairs({key1, key2}) do
        if binding then
            local key = binding
            local needsControl = key:match("^CTRL%-") ~= nil
            local needsAlt = key:match("^ALT%-") ~= nil
            local needsShift = key:match("^SHIFT%-") ~= nil
            key = key:gsub("^CTRL%-", ""):gsub("^ALT%-", ""):gsub("^SHIFT%-", "")

            if IsKeyDown(key)
                and (not needsControl or IsControlKeyDown())
                and (not needsAlt or IsAltKeyDown())
                and (not needsShift or IsShiftKeyDown())
            then
                return true
            end
        end
    end
    return false
end

local function updateDescriptionKeyState()
    local isDown = isDescriptionKeyDown()
    if isDown then
        return
    end

    descriptionKeyFrame:SetScript("OnUpdate", nil)
    descriptionInputLatched = false
    if database.hotkeyMode ~= "TOGGLE" and state.descriptionKeyDown then
        state.descriptionKeyDown = false
        refreshGameTooltip()
    end
end

local function activateDescriptionKey()
    if not descriptionInputLatched then
        descriptionInputLatched = true
        if database.hotkeyMode == "TOGGLE" then
            state.descriptionKeyDown = not state.descriptionKeyDown
        else
            state.descriptionKeyDown = true
        end
        refreshGameTooltip()
    end
    descriptionKeyFrame:SetScript("OnUpdate", updateDescriptionKeyState)
end

local descriptionKeyButton = CreateFrame("Button", "ForeverNPCAbilitiesDescriptionKeyButton", UIParent)
descriptionKeyButton:SetSize(1, 1)
descriptionKeyButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
descriptionKeyButton:SetAlpha(0)
descriptionKeyButton:RegisterForClicks("AnyDown")
descriptionKeyButton:SetScript("OnClick", activateDescriptionKey)
descriptionKeyButton:Show()

descriptionKeyFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
descriptionKeyFrame:SetScript("OnEvent", function(_, _, key, keyState)
    if not database or not database.descriptionModifier then
        return
    end

    local configuredModifierKeys = modifierKeys[database.descriptionModifier]
    if not configuredModifierKeys or not configuredModifierKeys[key] then
        return
    end

    if keyState == 1 and isDescriptionKeyDown() then
        activateDescriptionKey()
    elseif keyState == 0 then
        updateDescriptionKeyState()
    end
end)

function addon.SetHotkeyMode(mode)
    if not database then
        return
    end
    database.hotkeyMode = mode == "TOGGLE" and "TOGGLE" or "HOLD"
    descriptionInputLatched = false
    state.descriptionKeyDown = false
    descriptionKeyFrame:SetScript("OnUpdate", nil)
    refreshGameTooltip()
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(_, _, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end

    addon.InitializeLocale()
    for _, style in pairs(abilityIconBorderStyles) do
        style.label = L[style.label]
    end
    if type(ForeverNPCAbilitiesDB) ~= "table" then
        ForeverNPCAbilitiesDB = {}
    end
    if type(ForeverNPCAbilitiesDB.enabled) ~= "boolean" then
        ForeverNPCAbilitiesDB.enabled = true
    end
    if type(ForeverNPCAbilitiesDB.learned) ~= "table" then
        ForeverNPCAbilitiesDB.learned = {}
    end
    if addon.InitializeOptions then
        addon.InitializeOptions()
        addon.InitializeOptions = nil
    end
    database = ForeverNPCAbilitiesDB
    if type(database.showEnemyUnits) ~= "boolean" then
        database.showEnemyUnits = true
    end
    if type(database.showFriendlyUnits) ~= "boolean" then
        database.showFriendlyUnits = true
    end
    if type(database.showNeutralUnits) ~= "boolean" then
        database.showNeutralUnits = true
    end
    if type(database.hideKnownAbilitiesLine) ~= "boolean" then
        database.hideKnownAbilitiesLine = false
    end
    if type(database.hideAbilityIcons) ~= "boolean" then
        database.hideAbilityIcons = false
    end
    if database.abilitySortOrder ~= "ALPHABETICAL" and database.abilitySortOrder ~= "ID" then
        database.abilitySortOrder = "DEFAULT"
    end
    if type(database.colorAbilityNames) ~= "boolean" then
        database.colorAbilityNames = true
    end
    if database.showAbilityIconBorders == false then
        database.abilityIconBorderStyle = "NONE"
    end
    database.showAbilityIconBorders = nil
    if not abilityIconBorderStyles[database.abilityIconBorderStyle] then
        database.abilityIconBorderStyle = defaultAbilityIconBorderStyle
    end
    if type(database.spellIconSize) ~= "number" then
        database.spellIconSize = defaultSpellIconSize
    else
        database.spellIconSize = math.max(
            minimumSpellIconSize,
            math.min(maximumSpellIconSize, math.floor(database.spellIconSize + 0.5))
        )
    end
    if type(database.details) ~= "table" then
        database.details = {}
    end
    if type(database.colors) ~= "table" then
        database.colors = {}
    end
    migrateDefaultAbilityColors(database.colors)
    if database.detailDisplayMode == "NEVER" then
        for _, key in ipairs({"range", "castTime", "spellSchool", "dispelType", "cooldown", "cost"}) do
            database.details[key] = false
        end
        database.detailDisplayMode = "ALWAYS"
    elseif database.detailDisplayMode ~= "KEY" then
        database.detailDisplayMode = "ALWAYS"
    end
    if database.detailLayout ~= "INLINE" and database.detailLayout ~= "UNDER" then
        database.detailLayout = "UNDER"
    end
    for _, key in ipairs({"range", "castTime", "spellSchool", "dispelType", "cooldown", "cost"}) do
        if type(database.details[key]) ~= "boolean" then
            database.details[key] = false
        end
    end
    for key, defaultColor in pairs(defaultAbilityColors) do
        if type(database.colors[key]) ~= "table" then
            database.colors[key] = {r = defaultColor.r, g = defaultColor.g, b = defaultColor.b}
        else
            if type(database.colors[key].r) ~= "number" then
                database.colors[key].r = defaultColor.r
            end
            if type(database.colors[key].g) ~= "number" then
                database.colors[key].g = defaultColor.g
            end
            if type(database.colors[key].b) ~= "number" then
                database.colors[key].b = defaultColor.b
            end
        end
    end
    if type(database.spellSchools) ~= "table" then
        database.spellSchools = {}
    end
    local legacyKey1, legacyKey2 = GetBindingKey("FNA_SHOW_DESCRIPTIONS")
    local migratedBinding = false
    if legacyKey1 and SetBinding(legacyKey1, descriptionKeyBinding) then
        migratedBinding = true
    end
    if legacyKey2 and legacyKey2 ~= legacyKey1 and SetBinding(legacyKey2, descriptionKeyBinding) then
        migratedBinding = true
    end
    if migratedBinding then
        SaveBindings(GetCurrentBindingSet())
    end
end)

local npcDataCount = 0
for _ in pairs(ForeverNPCAbilitiesNpcData or {}) do
    npcDataCount = npcDataCount + 1
end
state.npcDataCount = npcDataCount
state.coreLoaded = true
