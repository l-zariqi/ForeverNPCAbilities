local addonName, addon = ...
local L = addon.L

function addon.InitializeOptions()

local descriptionKeyBinding = "CLICK ForeverNPCAbilitiesDescriptionKeyButton:LeftButton"
local defaultSpellIconSize = 16
local minimumSpellIconSize = 8
local maximumSpellIconSize = 32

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

local function getDatabase()
    if type(ForeverNPCAbilitiesDB) ~= "table" then
        ForeverNPCAbilitiesDB = {}
    end
    if ForeverNPCAbilitiesDB.language ~= "enUS" and ForeverNPCAbilitiesDB.language ~= "deDE" then
        ForeverNPCAbilitiesDB.language = "AUTO"
    end
    if type(ForeverNPCAbilitiesDB.enabled) ~= "boolean" then
        ForeverNPCAbilitiesDB.enabled = true
    end
    if type(ForeverNPCAbilitiesDB.alwaysShowDescriptions) ~= "boolean" then
        ForeverNPCAbilitiesDB.alwaysShowDescriptions = false
    end
    if type(ForeverNPCAbilitiesDB.hideMinimapButton) ~= "boolean" then
        ForeverNPCAbilitiesDB.hideMinimapButton = false
    end
    if type(ForeverNPCAbilitiesDB.hideAbilityIcons) ~= "boolean" then
        ForeverNPCAbilitiesDB.hideAbilityIcons = false
    end
    if type(ForeverNPCAbilitiesDB.showEnemyUnits) ~= "boolean" then
        ForeverNPCAbilitiesDB.showEnemyUnits = true
    end
    if type(ForeverNPCAbilitiesDB.showFriendlyUnits) ~= "boolean" then
        ForeverNPCAbilitiesDB.showFriendlyUnits = true
    end
    if type(ForeverNPCAbilitiesDB.showNeutralUnits) ~= "boolean" then
        ForeverNPCAbilitiesDB.showNeutralUnits = true
    end
    if type(ForeverNPCAbilitiesDB.hideKnownAbilitiesLine) ~= "boolean" then
        ForeverNPCAbilitiesDB.hideKnownAbilitiesLine = false
    end
    if ForeverNPCAbilitiesDB.abilitySortOrder ~= "ALPHABETICAL" and ForeverNPCAbilitiesDB.abilitySortOrder ~= "ID" then
        ForeverNPCAbilitiesDB.abilitySortOrder = "DEFAULT"
    end
    if type(ForeverNPCAbilitiesDB.colorAbilityNames) ~= "boolean" then
        ForeverNPCAbilitiesDB.colorAbilityNames = true
    end
    if ForeverNPCAbilitiesDB.showAbilityIconBorders == false then
        ForeverNPCAbilitiesDB.abilityIconBorderStyle = "NONE"
    end
    ForeverNPCAbilitiesDB.showAbilityIconBorders = nil
    if not addon.AbilityIconBorderStyles[ForeverNPCAbilitiesDB.abilityIconBorderStyle] then
        ForeverNPCAbilitiesDB.abilityIconBorderStyle = "MATCH_DISPEL_FRAME"
    end
    if type(ForeverNPCAbilitiesDB.spellIconSize) ~= "number" then
        ForeverNPCAbilitiesDB.spellIconSize = defaultSpellIconSize
    else
        ForeverNPCAbilitiesDB.spellIconSize = math.max(
            minimumSpellIconSize,
            math.min(maximumSpellIconSize, math.floor(ForeverNPCAbilitiesDB.spellIconSize + 0.5))
        )
    end
    local opacity = ForeverNPCAbilitiesDB.dungeonBackgroundOpacity
    if type(opacity) ~= "number" or opacity ~= opacity then
        ForeverNPCAbilitiesDB.dungeonBackgroundOpacity = 100
    else
        ForeverNPCAbilitiesDB.dungeonBackgroundOpacity = math.max(0, math.min(100, math.floor(opacity + 0.5)))
    end
    if ForeverNPCAbilitiesDB.hotkeyMode ~= "TOGGLE" then
        ForeverNPCAbilitiesDB.hotkeyMode = "HOLD"
    end
    if type(ForeverNPCAbilitiesDB.learned) ~= "table" then
        ForeverNPCAbilitiesDB.learned = {}
    end
    if type(ForeverNPCAbilitiesDB.details) ~= "table" then
        ForeverNPCAbilitiesDB.details = {}
    end
    if type(ForeverNPCAbilitiesDB.colors) ~= "table" then
        ForeverNPCAbilitiesDB.colors = {}
    end
    migrateDefaultAbilityColors(ForeverNPCAbilitiesDB.colors)
    local previousNameColor = ForeverNPCAbilitiesDB.colors.name
    if type(previousNameColor) == "table"
        and previousNameColor.r == 1
        and previousNameColor.g == 1
        and previousNameColor.b == 1
    then
        previousNameColor.r = defaultAbilityColors.name.r
        previousNameColor.g = defaultAbilityColors.name.g
        previousNameColor.b = defaultAbilityColors.name.b
    end
    local previousDescriptionColor = ForeverNPCAbilitiesDB.colors.description
    if type(previousDescriptionColor) == "table"
        and previousDescriptionColor.r == 1
        and previousDescriptionColor.g == 0.82
        and previousDescriptionColor.b == 0
    then
        previousDescriptionColor.r = defaultAbilityColors.description.r
        previousDescriptionColor.g = defaultAbilityColors.description.g
        previousDescriptionColor.b = defaultAbilityColors.description.b
    end
    if ForeverNPCAbilitiesDB.detailDisplayMode ~= "KEY" and ForeverNPCAbilitiesDB.detailDisplayMode ~= "NEVER" then
        ForeverNPCAbilitiesDB.detailDisplayMode = "ALWAYS"
    end
    if ForeverNPCAbilitiesDB.detailLayout ~= "INLINE" and ForeverNPCAbilitiesDB.detailLayout ~= "UNDER" then
        ForeverNPCAbilitiesDB.detailLayout = "UNDER"
    end
    for _, key in ipairs({"range", "castTime", "spellSchool", "dispelType", "cooldown", "cost"}) do
        if type(ForeverNPCAbilitiesDB.details[key]) ~= "boolean" then
            ForeverNPCAbilitiesDB.details[key] = false
        end
    end
    for key, defaultColor in pairs(defaultAbilityColors) do
        local color = ForeverNPCAbilitiesDB.colors[key]
        if type(color) ~= "table" then
            ForeverNPCAbilitiesDB.colors[key] = {r = defaultColor.r, g = defaultColor.g, b = defaultColor.b}
        else
            if type(color.r) ~= "number" then
                color.r = defaultColor.r
            end
            if type(color.g) ~= "number" then
                color.g = defaultColor.g
            end
            if type(color.b) ~= "number" then
                color.b = defaultColor.b
            end
        end
    end
    return ForeverNPCAbilitiesDB
end

local function getAbilityColor(colorKey)
    local colors = getDatabase().colors
    local defaultColor = defaultAbilityColors[colorKey]
    local color = colors[colorKey]
    if type(color) ~= "table" then
        return defaultColor.r, defaultColor.g, defaultColor.b
    end
    return color.r or defaultColor.r, color.g or defaultColor.g, color.b or defaultColor.b
end

local refreshCurrentTooltip
local refreshTooltipPreview

local updateBorderStylePreviews

local function setAbilityColor(colorKey, r, g, b)
    local colors = getDatabase().colors
    colors[colorKey] = {
        r = r,
        g = g,
        b = b,
    }
    if updateBorderStylePreviews then
        updateBorderStylePreviews()
    end
    refreshCurrentTooltip()
end

local function resetAbilityColors()
    local colors = getDatabase().colors
    for key, defaultColor in pairs(defaultAbilityColors) do
        colors[key] = {
            r = defaultColor.r,
            g = defaultColor.g,
            b = defaultColor.b,
        }
    end
    if updateBorderStylePreviews then
        updateBorderStylePreviews()
    end
    refreshCurrentTooltip()
end

local function getBindingText()
    local modifier = getDatabase().descriptionModifier
    if modifier then
        return modifier
    end

    local key1, key2 = GetBindingKey(descriptionKeyBinding)
    if key1 and key2 then
        return key1 .. L[" or "] .. key2
    end
    return key1 or key2 or L["Not set"]
end

local function updateBindingText(button)
    button:SetText(L["Description key: "] .. getBindingText())
    if refreshTooltipPreview then
        refreshTooltipPreview()
    end
end

local function clearBinding()
    local key1, key2 = GetBindingKey(descriptionKeyBinding)
    if key1 then
        SetBinding(key1)
    end
    if key2 then
        SetBinding(key2)
    end
    SaveBindings(GetCurrentBindingSet())
end

local function saveBinding(key)
    clearBinding()
    if key and not SetBinding(key, descriptionKeyBinding) then
        DEFAULT_CHAT_FRAME:AddMessage(L["Forever NPC Abilities: could not assign that key."])
        return false
    end
    SaveBindings(GetCurrentBindingSet())
    getDatabase().descriptionModifier = nil
    return true
end

local function saveModifier(modifier)
    clearBinding()
    getDatabase().descriptionModifier = modifier
    return true
end

local optionsPanel = CreateFrame("Frame")
optionsPanel.name = "Forever NPC Abilities"
optionsPanel:Hide()

local optionsScrollFrame = CreateFrame("ScrollFrame", nil, optionsPanel, "UIPanelScrollFrameTemplate")
optionsScrollFrame:SetPoint("TOPLEFT", optionsPanel, "TOPLEFT", 0, 0)
optionsScrollFrame:SetPoint("BOTTOMRIGHT", optionsPanel, "BOTTOMRIGHT", -26, 0)
optionsScrollFrame:EnableMouseWheel(true)
optionsScrollFrame:SetScript("OnMouseWheel", function(self, delta)
    local scrollRange = self:GetVerticalScrollRange()
    local scrollStep = 32
    local scrollPosition = self:GetVerticalScroll() - delta * scrollStep
    self:SetVerticalScroll(math.max(0, math.min(scrollRange, scrollPosition)))
end)

local contentPanel = CreateFrame("Frame", nil, optionsScrollFrame)
contentPanel:SetHeight(1370)
optionsScrollFrame:SetScrollChild(contentPanel)

local sectionSpacing = 20

local function setOptionTooltip(frame, title, text)
    frame:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(text, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

local function createCycleControl(name, choices, getValue, setValue, title, text)
    local control = CreateFrame("Frame", name, contentPanel, "SettingsDropdownWithButtonsTemplate")
    control:SetSize(240, 25)
    control:EnableMouse(true)
    setOptionTooltip(control, title, text)

    local dropdown = control.Dropdown
    dropdown:SetWidth(179)
    setOptionTooltip(dropdown, title, text)
    control.PreviousButton = control.DecrementButton
    control.NextButton = control.IncrementButton

    -- Keep the existing wraparound behavior when the native menu updates its steppers.
    function control:SetSteppersEnabled()
        self.DecrementButton:Enable()
        self.IncrementButton:Enable()
    end

    dropdown:SetupMenu(function(_, menu)
        for _, choice in ipairs(choices) do
            menu:CreateRadio(choice.text, function(value)
                return getValue() == value
            end, function(value)
                setValue(value)
            end, choice.value)
        end
    end)

    function control:Refresh()
        dropdown:GenerateMenu()
    end

    local function setupArrow(button, direction)
        setOptionTooltip(button, title, text)
        button:SetScript("OnClick", function()
            local current = getValue()
            local nextIndex = 1
            for index, choice in ipairs(choices) do
                if choice.value == current then
                    nextIndex = (index - 1 + direction) % #choices + 1
                    break
                end
            end
            setValue(choices[nextIndex].value)
            control:Refresh()
        end)
    end

    setupArrow(control.PreviousButton, -1)
    setupArrow(control.NextButton, 1)
    control:SetScript("OnShow", control.Refresh)
    control:Refresh()
    return control
end

local title = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("Forever NPC Abilities")

local titleUnderline = contentPanel:CreateTexture(nil, "ARTWORK")
titleUnderline:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 12, -8)
titleUnderline:SetHeight(1)
titleUnderline:SetAtlas("Options_HorizontalDivider")

local function setContentWidth(width)
    contentPanel:SetWidth(width)
    titleUnderline:SetWidth(math.max(1, width - 44))
end

optionsScrollFrame:SetScript("OnSizeChanged", function(self, width)
    setContentWidth(width)
end)

local description = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
description:SetPoint("TOPLEFT", titleUnderline, "BOTTOMLEFT", -12, -12)
description:SetWidth(580)
description:SetJustifyH("LEFT")
-- description:SetText("Set a key to hold while hovering over an NPC to show ability descriptions.")

local languageLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
languageLabel:SetPoint("TOPLEFT", description, "BOTTOMLEFT", 0, -16)
languageLabel:SetText(L["Language"])

StaticPopupDialogs["FOREVER_NPC_ABILITIES_RELOAD_LANGUAGE"] = {
    text = L["The language change will take effect after reloading the UI. Reload now?"],
    button1 = YES,
    button2 = NO,
    OnAccept = function() ReloadUI() end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}

local languageDropdown = createCycleControl(
    "ForeverNPCAbilitiesLanguageDropdown",
    {
        {value = "AUTO", text = L["Automatic"]},
        {value = "enUS", text = L["English"]},
        {value = "deDE", text = L["German"]},
    },
    function() return getDatabase().language end,
    function(value)
        getDatabase().language = value
        StaticPopup_Show("FOREVER_NPC_ABILITIES_RELOAD_LANGUAGE")
    end,
    L["Language"],
    L["Choose the addon language. Automatic uses the game client's language. Changes take effect after reloading the UI."]
)
languageDropdown:SetPoint("TOPLEFT", languageLabel, "BOTTOMLEFT", 8, -4)

local tooltipPreviewLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
tooltipPreviewLabel:SetPoint("TOPLEFT", languageLabel, "TOPLEFT", 304, 0)
tooltipPreviewLabel:SetText(L["Tooltip preview"])

local previewSpells = {
    {spellID = 133, label = L["Normal"], texture = "Interface\\Icons\\Spell_Fire_FlameBolt"},
    {spellID = 589, label = L["Magic"], texture = "Interface\\Icons\\Spell_Shadow_ShadowWordPain"},
    {spellID = 6546, label = L["Bleed"], texture = "Interface\\Icons\\Ability_Gouge"},
    {spellID = 3427, label = L["Disease"], texture = "Interface\\Icons\\Spell_Nature_NullifyDisease"},
    {spellID = 14868, label = L["Curse"], texture = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras"},
    {spellID = 744, label = L["Poison"], texture = "Interface\\Icons\\Ability_Poisons"},
}
local selectedPreviewSpell = previewSpells[1]
local previewChoices = {}
for _, spell in ipairs(previewSpells) do
    previewChoices[#previewChoices + 1] = {value = spell, text = spell.label}
end
local previewSpellDropdown = createCycleControl(
    "ForeverNPCAbilitiesPreviewSpellDropdown",
    previewChoices,
    function() return selectedPreviewSpell end,
    function(value)
        selectedPreviewSpell = value
        refreshTooltipPreview()
    end,
    L["Preview ability"],
    L["Choose the type of ability shown in the tooltip preview."]
)
previewSpellDropdown:SetPoint("TOPLEFT", tooltipPreviewLabel, "BOTTOMLEFT", 8, -4)

local previewKeyCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
previewKeyCheck:SetPoint("TOPLEFT", previewSpellDropdown, "BOTTOMLEFT", -12, -4)
previewKeyCheck.Text:SetText(L["Preview description"])
previewKeyCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(previewKeyCheck, L["Preview description"], L["Show the preview as if the description key were active."])

local tooltipPreview = CreateFrame("GameTooltip", "ForeverNPCAbilitiesOptionsPreview", contentPanel, "GameTooltipTemplate")
tooltipPreview:SetOwner(contentPanel, "ANCHOR_NONE")
tooltipPreview:ClearAllPoints()
tooltipPreview:SetPoint("TOPLEFT", previewKeyCheck, "BOTTOMLEFT", 4, -6)
tooltipPreview:SetWidth(240)

refreshTooltipPreview = function()
    if not optionsPanel:IsVisible() then
        return
    end
    tooltipPreview:SetOwner(contentPanel, "ANCHOR_NONE")
    tooltipPreview:ClearAllPoints()
    tooltipPreview:SetPoint("TOPLEFT", previewKeyCheck, "BOTTOMLEFT", 4, -6)
    addon.RenderTooltipPreview(tooltipPreview, not not previewKeyCheck:GetChecked(), selectedPreviewSpell)
end
previewKeyCheck:SetScript("OnClick", refreshTooltipPreview)

refreshCurrentTooltip = function()
    refreshTooltipPreview()
    if GameTooltip:IsShown() then
        local _, unit = GameTooltip:GetUnit()
        if not (type(issecretvalue) == "function" and issecretvalue(unit)) and unit then
            local exists = UnitExists(unit)
            if not (type(issecretvalue) == "function" and issecretvalue(exists)) and exists then
                GameTooltip:SetUnit(unit)
            end
        end
    end
end

local unitTypesLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
unitTypesLabel:SetPoint("TOPLEFT", languageDropdown, "BOTTOMLEFT", -8, -sectionSpacing)
unitTypesLabel:SetText(L["Show abilities for"])

local enemyUnitsCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
enemyUnitsCheck:SetPoint("TOPLEFT", unitTypesLabel, "BOTTOMLEFT", -4, -4)
enemyUnitsCheck.Text:SetText(L["Enemy units"])
enemyUnitsCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(enemyUnitsCheck, L["Enemy units"], L["Show known abilities for hostile NPCs."])
enemyUnitsCheck:SetScript("OnShow", function(self)
    self:SetChecked(getDatabase().showEnemyUnits)
end)
enemyUnitsCheck:SetScript("OnClick", function(self)
    getDatabase().showEnemyUnits = self:GetChecked()
    refreshCurrentTooltip()
end)

local friendlyUnitsCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
friendlyUnitsCheck:SetPoint("TOPLEFT", enemyUnitsCheck, "BOTTOMLEFT", 0, -4)
friendlyUnitsCheck.Text:SetText(L["Friendly units"])
friendlyUnitsCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(friendlyUnitsCheck, L["Friendly units"], L["Show known abilities for friendly NPCs."])
friendlyUnitsCheck:SetScript("OnShow", function(self)
    self:SetChecked(getDatabase().showFriendlyUnits)
end)
friendlyUnitsCheck:SetScript("OnClick", function(self)
    getDatabase().showFriendlyUnits = self:GetChecked()
    refreshCurrentTooltip()
end)

local neutralUnitsCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
neutralUnitsCheck:SetPoint("TOPLEFT", friendlyUnitsCheck, "BOTTOMLEFT", 0, -4)
neutralUnitsCheck.Text:SetText(L["Neutral units"])
neutralUnitsCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(neutralUnitsCheck, L["Neutral units"], L["Show known abilities for neutral NPCs."])
neutralUnitsCheck:SetScript("OnShow", function(self)
    self:SetChecked(getDatabase().showNeutralUnits)
end)
neutralUnitsCheck:SetScript("OnClick", function(self)
    getDatabase().showNeutralUnits = self:GetChecked()
    refreshCurrentTooltip()
end)

local hotkeyModeLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
hotkeyModeLabel:SetPoint("TOPLEFT", neutralUnitsCheck, "BOTTOMLEFT", 4, -sectionSpacing)
hotkeyModeLabel:SetText(L["Hotkey mode"])

local hotkeyModeDropdown = createCycleControl(
    "ForeverNPCAbilitiesHotkeyModeDropdown",
    {
        {value = "HOLD", text = L["Hold"]},
        {value = "TOGGLE", text = L["Toggle"]},
    },
    function() return getDatabase().hotkeyMode end,
    function(value)
        getDatabase().hotkeyMode = value
        if addon.SetHotkeyMode then
            addon.SetHotkeyMode(value)
        end
    end,
    L["Hotkey mode"],
    L["Hold mode shows descriptions only while the key is held. Toggle mode switches descriptions on or off each time the key is pressed."]
)
hotkeyModeDropdown:SetPoint("TOPLEFT", hotkeyModeLabel, "BOTTOMLEFT", 8, -4)

local bindingButton = CreateFrame("Button", nil, contentPanel, "UIMenuButtonStretchTemplate")
bindingButton:SetSize(hotkeyModeDropdown:GetWidth() + 16, 24)
bindingButton:SetPoint("TOPLEFT", hotkeyModeDropdown, "BOTTOMLEFT", -8, -8)
bindingButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
setOptionTooltip(bindingButton, L["Description key"], L["Choose the key used to show descriptions, or right-click to clear the binding."])
bindingButton:HookScript("OnShow", function(self)
    updateBindingText(self)
end)
bindingButton:SetScript("OnClick", function(self, mouseButton)
    if mouseButton == "RightButton" then
        saveModifier(nil)
        updateBindingText(self)
        return
    end

    self:EnableKeyboard(true)
    self:SetPropagateKeyboardInput(false)
    self:SetText(L["Press a key (Esc to cancel)"])
    self:SetScript("OnKeyDown", function(button, key)
        button:SetPropagateKeyboardInput(false)
        if key == "ESCAPE" then
            button:SetScript("OnKeyDown", nil)
            button:EnableKeyboard(false)
            updateBindingText(button)
            return
        end

        local modifierKeys = {
            LSHIFT = "SHIFT",
            RSHIFT = "SHIFT",
            LCTRL = "CTRL",
            RCTRL = "CTRL",
            LALT = "ALT",
            RALT = "ALT",
        }
        local modifier = modifierKeys[key]
        if modifier then
            button:SetScript("OnKeyDown", nil)
            button:EnableKeyboard(false)
            saveModifier(modifier)
            DEFAULT_CHAT_FRAME:AddMessage(string.format(L["Forever NPC Abilities description key set to %s."], modifier))
            updateBindingText(button)
            return
        end

        local modifiers = {}
        if IsControlKeyDown() then
            modifiers[#modifiers + 1] = "CTRL"
        end
        if IsAltKeyDown() then
            modifiers[#modifiers + 1] = "ALT"
        end
        if IsShiftKeyDown() then
            modifiers[#modifiers + 1] = "SHIFT"
        end
        modifiers[#modifiers + 1] = key
        local binding = table.concat(modifiers, "-")

        button:SetScript("OnKeyDown", nil)
        button:EnableKeyboard(false)
        if saveBinding(binding) then
            DEFAULT_CHAT_FRAME:AddMessage(string.format(L["Forever NPC Abilities description key set to %s."], binding))
        end
        updateBindingText(button)
    end)
end)

local bindingHelp = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
bindingHelp:SetPoint("TOPLEFT", bindingButton, "BOTTOMLEFT", 0, -8)
bindingHelp:SetWidth(580)
bindingHelp:SetJustifyH("LEFT")
bindingHelp:SetText(L["Click to assign a key, key combination, or modifier by itself. Right-click to clear it."])

local sortLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
sortLabel:SetPoint("TOPLEFT", bindingHelp, "BOTTOMLEFT", 0, -sectionSpacing)
sortLabel:SetText(L["Ability order"])

local sortDropdown = createCycleControl(
    "ForeverNPCAbilitiesSortDropdown",
    {
        {value = "DEFAULT", text = L["Default"]},
        {value = "ALPHABETICAL", text = L["Alphabetical"]},
        {value = "ID", text = L["ID"]},
    },
    function() return getDatabase().abilitySortOrder end,
    function(value)
        getDatabase().abilitySortOrder = value
        refreshCurrentTooltip()
    end,
    L["Ability order"],
    L["Sort known and observed abilities separately by their default order, name, or spell ID."]
)
sortDropdown:SetPoint("TOPLEFT", sortLabel, "BOTTOMLEFT", 8, -4)

local detailsLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
detailsLabel:SetPoint("TOPLEFT", sortDropdown, "BOTTOMLEFT", -8, -sectionSpacing)
detailsLabel:SetText(L["Ability details"])

local detailDisplayDropdown = createCycleControl(
    "ForeverNPCAbilitiesDetailDisplayDropdown",
    {
        {value = "ALWAYS", text = L["Always"]},
        {value = "KEY", text = L["While key is active"]},
    },
    function() return getDatabase().detailDisplayMode end,
    function(value)
        getDatabase().detailDisplayMode = value
        refreshCurrentTooltip()
    end,
    L["Ability detail display"],
    L["Choose whether enabled ability details are always shown or shown while the description key is active. Uncheck all details to hide them."]
)
detailDisplayDropdown:SetPoint("TOPLEFT", detailsLabel, "BOTTOMLEFT", 8, -4)

local detailLayoutDropdown = createCycleControl(
    "ForeverNPCAbilitiesDetailLayoutDropdown",
    {
        {value = "UNDER", text = L["Under name"]},
        {value = "INLINE", text = L["Inline"]},
    },
    function() return getDatabase().detailLayout end,
    function(value)
        getDatabase().detailLayout = value
        refreshCurrentTooltip()
    end,
    L["Ability detail layout"],
    L["Choose whether range, cast time, and spell school appear on the ability name line or underneath it."]
)
detailLayoutDropdown:SetPoint("TOPLEFT", detailDisplayDropdown, "BOTTOMLEFT", 0, -4)

local detailOptions = {
    {key = "range", label = L["Show Range"]},
    {key = "castTime", label = L["Show Cast time"]},
    {key = "spellSchool", label = L["Show Spell school"]},
    {key = "dispelType", label = L["Show Dispel type"]},
    {key = "cooldown", label = L["Show Cooldown"]},
    {key = "cost", label = L["Show Resource cost"]},
}

for index, option in ipairs(detailOptions) do
    local optionKey = option.key
    local checkbox = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
    checkbox:SetPoint("TOPLEFT", detailLayoutDropdown, "BOTTOMLEFT", -8, -4 - (index - 1) * 28)
    checkbox.Text:SetText(option.label)
    checkbox.Text:SetTextColor(1, 1, 1)
    local detailTooltips = {
        range = {L["Show Range"], L["Include the ability's range in its tooltip when range details are enabled."]},
        castTime = {L["Show Cast time"], L["Include the ability's cast time in its tooltip when cast-time details are enabled."]},
        spellSchool = {L["Show Spell school"], L["Include the ability's spell school in its tooltip when spell-school details are enabled."]},
        dispelType = {L["Show Dispel type"], L["Include the ability's dispel type, such as Magic, Poison, Curse, or Disease."]},
        cooldown = {L["Show Cooldown"], L["Include the ability's Wago cooldown when available."]},
        cost = {L["Show Resource cost"], L["Include the ability's Wago resource cost when available."]},
    }
    setOptionTooltip(checkbox, detailTooltips[optionKey][1], detailTooltips[optionKey][2])
    checkbox:SetScript("OnShow", function(self)
        self:SetChecked(getDatabase().details[optionKey])
    end)
    checkbox:SetScript("OnClick", function(self)
        getDatabase().details[optionKey] = self:GetChecked()
        refreshCurrentTooltip()
    end)
end

local alwaysShowDescriptionsCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
alwaysShowDescriptionsCheck:SetPoint("TOPLEFT", detailLayoutDropdown, "BOTTOMLEFT", -8, -4 - #detailOptions * 28)
alwaysShowDescriptionsCheck.Text:SetText(L["Always show ability descriptions"])
alwaysShowDescriptionsCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(alwaysShowDescriptionsCheck, L["Always show ability descriptions"], L["Show available ability descriptions without holding the description key."])
alwaysShowDescriptionsCheck:SetScript("OnShow", function(self)
    self:SetChecked(getDatabase().alwaysShowDescriptions)
end)
alwaysShowDescriptionsCheck:SetScript("OnClick", function(self)
    getDatabase().alwaysShowDescriptions = self:GetChecked()
    refreshCurrentTooltip()
end)

local appearanceOptions = {
    {
        key = "colorAbilityNames",
        label = L["Color ability names by dispel type"],
        tooltip = L["Use the poison, curse, disease, magic, and bleed colors for ability names."],
    },
}

local lastAppearanceCheck = alwaysShowDescriptionsCheck
for index, option in ipairs(appearanceOptions) do
    local optionKey = option.key
    local checkbox = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
    checkbox:SetPoint("TOPLEFT", alwaysShowDescriptionsCheck, "BOTTOMLEFT", 0, -4 - (index - 1) * 28)
    checkbox.Text:SetText(option.label)
    checkbox.Text:SetTextColor(1, 1, 1)
    setOptionTooltip(checkbox, option.label, option.tooltip)
    checkbox:SetScript("OnShow", function(self)
        self:SetChecked(getDatabase()[optionKey])
    end)
    checkbox:SetScript("OnClick", function(self)
        getDatabase()[optionKey] = self:GetChecked()
        refreshCurrentTooltip()
    end)
    lastAppearanceCheck = checkbox
end

local hideKnownAbilitiesLineCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
hideKnownAbilitiesLineCheck:SetPoint("TOPLEFT", lastAppearanceCheck, "BOTTOMLEFT", 0, -4)
hideKnownAbilitiesLineCheck.Text:SetText(L["Hide the \"Known abilities\" line"])
hideKnownAbilitiesLineCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(hideKnownAbilitiesLineCheck, L["Hide the \"Known abilities\" line"], L["Hide the heading above cataloged abilities in unit tooltips."])
hideKnownAbilitiesLineCheck:SetScript("OnShow", function(self)
    self:SetChecked(getDatabase().hideKnownAbilitiesLine)
end)
hideKnownAbilitiesLineCheck:SetScript("OnClick", function(self)
    getDatabase().hideKnownAbilitiesLine = self:GetChecked()
    refreshCurrentTooltip()
end)

local hideMinimapButtonCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
hideMinimapButtonCheck:SetPoint("TOPLEFT", hideKnownAbilitiesLineCheck, "BOTTOMLEFT", 0, -4)
hideMinimapButtonCheck.Text:SetText(L["Hide minimap button"])
hideMinimapButtonCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(hideMinimapButtonCheck, L["Hide minimap button"], L["Hide the addon button on the minimap."])
hideMinimapButtonCheck:SetScript("OnShow", function(self)
    self:SetChecked(getDatabase().hideMinimapButton)
end)
hideMinimapButtonCheck:SetScript("OnClick", function(self)
    getDatabase().hideMinimapButton = self:GetChecked()
    if addon.UpdateMinimapButtonVisibility then
        addon.UpdateMinimapButtonVisibility()
    end
end)

local hideAbilityIconsCheck = CreateFrame("CheckButton", nil, contentPanel, "InterfaceOptionsCheckButtonTemplate")
hideAbilityIconsCheck:SetPoint("TOPLEFT", hideMinimapButtonCheck, "BOTTOMLEFT", 0, -4)
hideAbilityIconsCheck.Text:SetText(L["Hide ability icons"])
hideAbilityIconsCheck.Text:SetTextColor(1, 1, 1)
setOptionTooltip(hideAbilityIconsCheck, L["Hide ability icons"], L["Hide spell icons shown beside abilities in NPC tooltips."])
hideAbilityIconsCheck:SetScript("OnShow", function(self)
    self:SetChecked(getDatabase().hideAbilityIcons)
end)
hideAbilityIconsCheck:SetScript("OnClick", function(self)
    getDatabase().hideAbilityIcons = self:GetChecked()
    refreshCurrentTooltip()
end)
lastAppearanceCheck = hideAbilityIconsCheck

local borderStyleLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
borderStyleLabel:SetPoint("TOPLEFT", lastAppearanceCheck, "BOTTOMLEFT", 0, -sectionSpacing)
borderStyleLabel:SetText(L["Ability icon border texture"])

local borderStyleChoices = {}
for _, value in ipairs(addon.AbilityIconBorderStyleOrder) do
    borderStyleChoices[#borderStyleChoices + 1] = {value = value, text = addon.AbilityIconBorderStyles[value].label}
end
local borderStyleDropdown = createCycleControl(
    "ForeverNPCAbilitiesBorderStyleDropdown",
    borderStyleChoices,
    function() return getDatabase().abilityIconBorderStyle end,
    function(value)
        getDatabase().abilityIconBorderStyle = value
        updateBorderStylePreviews()
        refreshCurrentTooltip()
    end,
    L["Ability icon border texture"],
    L["Choose the game texture used for ability icon borders, or select None to hide them."]
)
borderStyleDropdown:SetPoint("TOPLEFT", borderStyleLabel, "BOTTOMLEFT", 8, -4)

local borderPreviewLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
borderPreviewLabel:SetPoint("TOPLEFT", borderStyleDropdown, "BOTTOMLEFT", -8, -12)
borderPreviewLabel:SetText(L["Preview (click to select)"])
borderPreviewLabel:SetTextColor(1, 1, 1)

local borderPreviewContainer = CreateFrame("Frame", nil, contentPanel)
borderPreviewContainer:SetPoint("TOPLEFT", borderPreviewLabel, "BOTTOMLEFT", 0, -4)
local borderPreviewColumnCount = 5
local borderPreviewRowHeight = 64
borderPreviewContainer:SetSize(
    400,
    math.ceil(#addon.AbilityIconBorderStyleOrder / borderPreviewColumnCount) * borderPreviewRowHeight + 4
)

local borderPreviewButtons = {}
for index, styleKey in ipairs(addon.AbilityIconBorderStyleOrder) do
    local previewStyleKey = styleKey
    local style = addon.AbilityIconBorderStyles[styleKey]
    local row = math.floor((index - 1) / borderPreviewColumnCount)
    local column = (index - 1) % borderPreviewColumnCount
    local button = CreateFrame("Button", nil, borderPreviewContainer)
    button:SetSize(76, 64)
    button:SetPoint("TOPLEFT", borderPreviewContainer, "TOPLEFT", column * 78, -row * borderPreviewRowHeight)
    local tooltipText = styleKey == "NONE"
        and L["Click to hide ability icon borders."]
        or L["Click to use this border texture."]
    if style.dispelAtlases then
        tooltipText = tooltipText .. L[" In NPC tooltips, it uses the matching dispel frame, or the regular aura frame when no dispel type is known."]
    end
    setOptionTooltip(button, style.label, tooltipText)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("TOPLEFT", button, "TOPLEFT", 0, -2)
    icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    icon:SetTexCoord(4 / 64, 60 / 64, 4 / 64, 60 / 64)

    local glow = button:CreateTexture(nil, "BACKGROUND")
    glow:SetPoint("CENTER", icon, "CENTER")
    glow:SetSize(48, 48)
    glow:SetTexture("Interface\\AddOns\\ForeverNPCAbilities\\SelectionGlow")
    glow:SetVertexColor(1, 0.82, 0, 0.65)

    local border
    if styleKey ~= "NONE" then
        border = button:CreateTexture(nil, "OVERLAY")
        border:SetPoint("CENTER", icon, "CENTER")
        if style.previewAtlas then
            border:SetAtlas(style.previewAtlas)
        elseif style.atlas then
            border:SetAtlas(style.atlas)
        else
            border:SetTexture(style.texture)
        end
        border:SetBlendMode(style.blendMode or "BLEND")
        border:SetSize(24 * style.scale, 24 * style.scale)
    end

    local label = button:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetPoint("TOP", icon, "BOTTOM", 0, -6)
    label:SetSize(76, 28)
    label:SetJustifyH("CENTER")
    label:SetText(style.label)

    button:SetScript("OnClick", function()
        getDatabase().abilityIconBorderStyle = previewStyleKey
        borderStyleDropdown:Refresh()
        updateBorderStylePreviews()
        refreshCurrentTooltip()
    end)

    borderPreviewButtons[#borderPreviewButtons + 1] = {
        border = border,
        glow = glow,
        label = label,
        styleKey = previewStyleKey,
    }
end

updateBorderStylePreviews = function()
    local r, g, b = getAbilityColor("name")
    local selectedStyle = getDatabase().abilityIconBorderStyle
    for _, preview in ipairs(borderPreviewButtons) do
        local style = addon.AbilityIconBorderStyles[preview.styleKey]
        if preview.styleKey == selectedStyle then
            preview.glow:Show()
        else
            preview.glow:Hide()
        end
        if preview.border then
            if style.tint == false then
                preview.border:SetVertexColor(1, 1, 1)
            else
                preview.border:SetVertexColor(r, g, b)
            end
        end
        preview.label:SetTextColor(
            preview.styleKey == selectedStyle and 1 or 0.85,
            preview.styleKey == selectedStyle and 0.82 or 0.85,
            preview.styleKey == selectedStyle and 0 or 0.85
        )
    end
end
updateBorderStylePreviews()

local colorLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
colorLabel:SetPoint("TOPLEFT", borderPreviewContainer, "BOTTOMLEFT", 0, -sectionSpacing)
colorLabel:SetText(L["Tooltip colors"])

local function updateColorSwatch(button, colorKey)
    local r, g, b = getAbilityColor(colorKey)
    button.colorTexture:SetVertexColor(r, g, b)
end

local colorSwatches = {}
local colorOptions = {
    {key = "name", label = L["Ability name"]},
    {key = "description", label = L["Ability description"]},
    {key = "details", label = L["Ability details"]},
    {key = "poison", label = L["Poison names"]},
    {key = "curse", label = L["Curse names"]},
    {key = "disease", label = L["Disease names"]},
    {key = "magic", label = L["Magic names"]},
    {key = "physical", label = L["Bleed names"]},
}

local function openAbilityColorPicker(colorKey, swatch)
    local r, g, b = getAbilityColor(colorKey)
    local function applyColor()
        local newR, newG, newB = ColorPickerFrame:GetColorRGB()
        setAbilityColor(colorKey, newR, newG, newB)
        updateColorSwatch(swatch, colorKey)
    end
    local function cancelColor(previousValues)
        if previousValues then
            setAbilityColor(colorKey, previousValues.r, previousValues.g, previousValues.b)
            updateColorSwatch(swatch, colorKey)
        end
    end

    if type(ColorPickerFrame.SetupColorPickerAndShow) == "function" then
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r,
            g = g,
            b = b,
            hasOpacity = false,
            swatchFunc = applyColor,
            cancelFunc = cancelColor,
        })
    elseif type(ColorPickerFrame.SetColorRGB) == "function" then
        ColorPickerFrame:SetColorRGB(r, g, b)
        ColorPickerFrame.previousValues = {r = r, g = g, b = b}
        ColorPickerFrame.func = applyColor
        ColorPickerFrame.cancelFunc = cancelColor
        ColorPickerFrame:Show()
    else
        DEFAULT_CHAT_FRAME:AddMessage(L["Forever NPC Abilities: this client does not provide a supported color picker."])
    end
end

local colorColumnWidth = 190
local colorColumnCount = 3
for index, option in ipairs(colorOptions) do
    local label = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    label:SetText(option.label)
    label:SetTextColor(1, 1, 1)
    local row = math.floor((index - 1) / colorColumnCount)
    local column = (index - 1) % colorColumnCount
    label:SetPoint("TOPLEFT", colorLabel, "BOTTOMLEFT", column * colorColumnWidth + 22, -8 - row * 28)

    local swatch = CreateFrame("Button", nil, contentPanel)
    swatch:SetSize(16, 16)
    swatch:SetPoint("RIGHT", label, "LEFT", -6, 0)
    swatch:SetNormalTexture("Interface\\ChatFrame\\ChatFrameColorSwatch")
    swatch:GetNormalTexture():SetDrawLayer("BORDER")
    swatch:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    swatch.colorTexture = swatch:CreateTexture(nil, "ARTWORK")
    swatch.colorTexture:SetSize(10, 10)
    swatch.colorTexture:SetPoint("CENTER")
    swatch.colorTexture:SetTexture("Interface\\Buttons\\WHITE8X8")
    setOptionTooltip(swatch, option.label, string.format(L["Choose the color used for %s text in NPC tooltips."], addon.isGerman and option.label or string.lower(option.label)))
    swatch:SetScript("OnShow", function(self)
        updateColorSwatch(self, option.key)
    end)
    swatch:SetScript("OnClick", function()
        openAbilityColorPicker(option.key, swatch)
    end)
    updateColorSwatch(swatch, option.key)
    colorSwatches[option.key] = swatch
end

local resetColorsButton = CreateFrame("Button", nil, contentPanel, "UIPanelButtonTemplate")
resetColorsButton:SetSize(180, 24)
local colorRowCount = math.ceil(#colorOptions / colorColumnCount)
resetColorsButton:SetPoint("TOPLEFT", colorLabel, "BOTTOMLEFT", 0, -8 - colorRowCount * 28)
resetColorsButton:SetText(L["Reset colors to default"])
setOptionTooltip(resetColorsButton, L["Reset colors to default"], L["Restore the default tooltip text colors."])
resetColorsButton:SetScript("OnClick", function()
    resetAbilityColors()
    for key, swatch in pairs(colorSwatches) do
        updateColorSwatch(swatch, key)
    end
end)

local iconSizeLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
iconSizeLabel:SetPoint("TOPLEFT", resetColorsButton, "BOTTOMLEFT", 0, -sectionSpacing)
iconSizeLabel:SetText(L["Spell icon size"])

local iconSizeSlider = CreateFrame("Frame", "ForeverNPCAbilitiesIconSizeSlider", contentPanel, "MinimalSliderWithSteppersTemplate")
iconSizeSlider:SetPoint("TOPLEFT", iconSizeLabel, "BOTTOMLEFT", 0, -12)
iconSizeSlider:SetSize(240, 24)
local sliderLabel = MinimalSliderWithSteppersMixin.Label
iconSizeSlider:Init(getDatabase().spellIconSize, minimumSpellIconSize, maximumSpellIconSize,
    maximumSpellIconSize - minimumSpellIconSize, {
        [sliderLabel.Right] = function(value) return string.format("%d px", math.floor(value + 0.5)) end,
        [sliderLabel.Min] = function() return tostring(minimumSpellIconSize) end,
        [sliderLabel.Max] = function() return tostring(maximumSpellIconSize) end,
    })
iconSizeSlider.MinText:ClearAllPoints()
iconSizeSlider.MinText:SetPoint("TOP", iconSizeSlider.Slider, "BOTTOMLEFT", 0, -4)
iconSizeSlider.MaxText:ClearAllPoints()
iconSizeSlider.MaxText:SetPoint("TOP", iconSizeSlider.Slider, "BOTTOMRIGHT", 0, -4)
for _, frame in ipairs({iconSizeSlider.Slider, iconSizeSlider.Back, iconSizeSlider.Forward}) do
    setOptionTooltip(frame, L["Spell icon size"], L["Choose the size of spell icons shown beside abilities in NPC tooltips."])
end
iconSizeSlider:HookScript("OnShow", function(self)
    self:SetValue(getDatabase().spellIconSize)
end)
iconSizeSlider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
    local size = math.floor(value + 0.5)
    getDatabase().spellIconSize = size
    refreshCurrentTooltip()
end)

local resetIconSizeButton = CreateFrame("Button", nil, contentPanel, "UIPanelButtonTemplate")
resetIconSizeButton:SetSize(180, 24)
resetIconSizeButton:SetPoint("TOPLEFT", iconSizeSlider, "BOTTOMLEFT", 0, -24)
resetIconSizeButton:SetText(L["Reset size to default"])
setOptionTooltip(resetIconSizeButton, L["Reset spell icon size"], L["Restore the default spell icon size of 16 pixels."])
resetIconSizeButton:SetScript("OnClick", function()
    iconSizeSlider:SetValue(defaultSpellIconSize)
end)

local dungeonOpacityLabel = contentPanel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
dungeonOpacityLabel:SetPoint("TOPLEFT", resetIconSizeButton, "BOTTOMLEFT", 0, -sectionSpacing)
dungeonOpacityLabel:SetText(L["Instance window frame opacity"])

local dungeonOpacitySlider = CreateFrame("Frame", "ForeverNPCAbilitiesDungeonOpacitySlider", contentPanel, "MinimalSliderWithSteppersTemplate")
dungeonOpacitySlider:SetPoint("TOPLEFT", dungeonOpacityLabel, "BOTTOMLEFT", 0, -12)
dungeonOpacitySlider:SetSize(240, 24)
dungeonOpacitySlider:Init(getDatabase().dungeonBackgroundOpacity, 0, 100, 100, {
    [sliderLabel.Right] = function(value) return string.format("%d%%", math.floor(value + 0.5)) end,
    [sliderLabel.Min] = function() return "0%" end,
    [sliderLabel.Max] = function() return "100%" end,
})
dungeonOpacitySlider.MinText:ClearAllPoints()
dungeonOpacitySlider.MinText:SetPoint("TOP", dungeonOpacitySlider.Slider, "BOTTOMLEFT", 0, -4)
dungeonOpacitySlider.MaxText:ClearAllPoints()
dungeonOpacitySlider.MaxText:SetPoint("TOP", dungeonOpacitySlider.Slider, "BOTTOMRIGHT", 0, -4)
for _, frame in ipairs({dungeonOpacitySlider.Slider, dungeonOpacitySlider.Back, dungeonOpacitySlider.Forward}) do
    setOptionTooltip(frame, L["Instance window frame opacity"], L["Set the opacity of the background, border, close button, and scrollbar. Zero hides them."])
end
dungeonOpacitySlider:HookScript("OnShow", function(self)
    self:SetValue(getDatabase().dungeonBackgroundOpacity)
end)
dungeonOpacitySlider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
    getDatabase().dungeonBackgroundOpacity = math.floor(value + 0.5)
    if addon.UpdateDungeonWindowAppearance then
        addon.UpdateDungeonWindowAppearance()
    end
end)

optionsPanel:SetScript("OnShow", function()
    setContentWidth(optionsScrollFrame:GetWidth())
    updateBorderStylePreviews()
    refreshTooltipPreview()
end)

local category
if Settings and type(Settings.RegisterCanvasLayoutCategory) == "function"
    and type(Settings.RegisterAddOnCategory) == "function"
then
    category = Settings.RegisterCanvasLayoutCategory(optionsPanel, optionsPanel.name)
    Settings.RegisterAddOnCategory(category)
elseif type(InterfaceOptions_AddCategory) == "function" then
    InterfaceOptions_AddCategory(optionsPanel)
end

addon.OptionsPanel = optionsPanel
addon.OptionsCategory = category
function addon.OpenOptions()
    if Settings and type(Settings.OpenToCategory) == "function" and addon.OptionsCategory then
        local id = addon.OptionsCategory.GetID and addon.OptionsCategory:GetID() or addon.OptionsCategory
        Settings.OpenToCategory(id)
        return true
    elseif type(InterfaceOptionsFrame_OpenToCategory) == "function" and addon.OptionsPanel then
        InterfaceOptionsFrame_OpenToCategory(addon.OptionsPanel)
        InterfaceOptionsFrame_OpenToCategory(addon.OptionsPanel)
        return true
    end
    return false
end
end
