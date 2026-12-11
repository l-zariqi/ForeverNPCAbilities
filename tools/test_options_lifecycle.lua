local frames = {}
local methods = {}
local frameMeta = {__index = methods}

local function newFrame(parent, name, template)
    local frame = setmetatable({
        parent = parent,
        children = {},
        scripts = {},
        shown = true,
        name = name,
        template = template,
    }, frameMeta)
    if parent then
        parent.children[#parent.children + 1] = frame
    end
    frames[#frames + 1] = frame
    return frame
end

local function isVisible(frame)
    return frame.shown and (not frame.parent or isVisible(frame.parent))
end

local function notifyShown(frame)
    if not isVisible(frame) then
        return
    end
    if frame.scripts.OnShow then
        frame.scripts.OnShow(frame)
    end
    for _, child in ipairs(frame.children) do
        notifyShown(child)
    end
end

function methods:SetScript(event, callback) self.scripts[event] = callback end
function methods:HookScript(event, callback)
    local original = self.scripts[event]
    self.scripts[event] = function(...)
        if original then original(...) end
        callback(...)
    end
end
function methods:Hide()
    local wasVisible = isVisible(self)
    self.shown = false
    if wasVisible and self.scripts.OnHide then
        self.scripts.OnHide(self)
    end
end
function methods:Show()
    local wasVisible = isVisible(self)
    self.shown = true
    if not wasVisible then
        notifyShown(self)
    end
end
function methods:SetScrollChild(child)
    assert(child.parent == self, "scroll child must be parented to the scroll frame")
    self.scrollChild = child
end
function methods:CreateFontString() return newFrame(self) end
function methods:CreateTexture(_, layer)
    local texture = newFrame(self)
    texture.drawLayer = layer
    return texture
end
function methods:SetText(text) self.text = text end
function methods:SetChecked(value) self.checked = value end
function methods:GetChecked() return self.checked end
function methods:IsVisible() return isVisible(self) end
function methods:SetOwner(owner, anchor) self.owner, self.anchor = owner, anchor end
function methods:ClearAllPoints() self.point = nil end
function methods:SetVertexColor(...) self.vertexColor = {...} end
function methods:SetColorTexture(...) self.color = {...} end
function methods:SetTextColor(...) self.textColor = {...} end
function methods:SetTexture(texture) self.texture = texture end
function methods:SetAtlas(atlas) self.atlas = atlas end
function methods:SetSize(width, height) self.width, self.height = width, height end
function methods:SetPoint(...) self.point = {...} end
function methods:SetNormalTexture(texture)
    self.normalTexture = texture
    self.normalTextureObject = newFrame(self)
    self.normalTextureObject.drawLayer = "ARTWORK"
end
function methods:GetNormalTexture() return self.normalTextureObject end
function methods:SetDrawLayer(layer) self.drawLayer = layer end
function methods:SetWidth(width) self.width = width end
function methods:SetHeight(height) self.height = height end
function methods:GetWidth() return self.width or 600 end
function methods:EnableMouse(enabled) self.mouseEnabled = enabled end
function methods:Enable() self.enabled = true end
function methods:EnableKeyboard(enabled) self.keyboardEnabled = enabled end
function methods:SetPropagateKeyboardInput(propagate) self.propagateKeyboard = propagate end
function methods:SetValue(value)
    self.value = value
    if self.scripts.OnValueChanged then
        self.scripts.OnValueChanged(self, value)
    end
end

function methods:SetupMenu(generator)
    self.menuGenerator = generator
    self:GenerateMenu()
end
function methods:GenerateMenu()
    local menu = {entries = {}}
    function menu:CreateRadio(text, isSelected, setSelected, value)
        self.entries[#self.entries + 1] = {
            text = text, isSelected = isSelected, setSelected = setSelected, value = value,
        }
    end
    self.menuGenerator(self, menu)
    self.entries = menu.entries
    for _, entry in ipairs(self.entries) do
        if entry.isSelected(entry.value) then
            self.text = entry.text
            self.parent:SetSteppersEnabled()
            return
        end
    end
    self.text = nil
end
function methods:Pick(value)
    for _, entry in ipairs(self.entries) do
        if entry.value == value then
            entry.setSelected(value)
            self:GenerateMenu()
            return
        end
    end
    error("menu entry not found")
end

MinimalSliderWithSteppersMixin = {
    Event = {OnValueChanged = "OnValueChanged"},
    Label = {Left = 1, Right = 2, Top = 3, Min = 4, Max = 5},
}

for _, method in ipairs({
    "SetAllPoints", "EnableMouseWheel", "SetJustifyH",
    "RegisterForClicks", "SetTexCoord", "SetBlendMode",
    "SetHighlightTexture", "SetMinMaxValues", "SetValueStep",
    "SetObeyStepOnDrag",
}) do
    methods[method] = function() end
end

function CreateFrame(_, name, parent, template)
    local frame = newFrame(parent, name, template)
    if template == "InterfaceOptionsCheckButtonTemplate" then
        frame.Text = newFrame(frame)
    elseif template == "MinimalSliderWithSteppersTemplate" then
        frame.Slider = newFrame(frame)
        frame.Back = newFrame(frame)
        frame.Forward = newFrame(frame)
        frame.Labels = {}
        for index = 1, 5 do
            frame.Labels[index] = newFrame(frame)
        end
        frame.RightText = frame.Labels[MinimalSliderWithSteppersMixin.Label.Right]
        frame.MinText = frame.Labels[MinimalSliderWithSteppersMixin.Label.Min]
        frame.MaxText = frame.Labels[MinimalSliderWithSteppersMixin.Label.Max]
        frame.Slider.scripts.OnEnter = function(self) self.nativeHover = true end
        frame.Slider.scripts.OnLeave = function(self) self.nativeHover = false end
        function frame:Init(value, minimum, maximum, steps, formatters)
            self.minimum, self.maximum, self.step = minimum, maximum, (maximum - minimum) / steps
            self.formatters = formatters
            local function update(value)
                for label, formatter in pairs(self.formatters) do
                    self.Labels[label]:SetText(formatter(value))
                end
            end
            self.Slider.value = value
            update(value)
            self.Slider:SetScript("OnValueChanged", function(_, changedValue)
                update(changedValue)
                if self.callback then self.callback(self, changedValue) end
            end)
        end
        function frame.Slider:SetValue(value)
            value = math.max(frame.minimum, math.min(frame.maximum, value))
            value = frame.minimum + math.floor((value - frame.minimum) / frame.step + 0.5) * frame.step
            if self.value ~= value then
                methods.SetValue(self, value)
            end
        end
        function frame:SetValue(value) self.Slider:SetValue(value) end
        function frame:RegisterCallback(event, callback)
            assert(event == MinimalSliderWithSteppersMixin.Event.OnValueChanged)
            self.callback = callback
        end
        frame.Back:SetScript("OnClick", function() frame:SetValue(frame.Slider.value - frame.step) end)
        frame.Forward:SetScript("OnClick", function() frame:SetValue(frame.Slider.value + frame.step) end)
    elseif template == "SettingsDropdownWithButtonsTemplate" then
        frame.Dropdown = newFrame(frame, nil, "WowStyle2DropdownTemplate")
        frame.DecrementButton = newFrame(frame, nil, "WowStyle2IconButtonTemplate")
        frame.IncrementButton = newFrame(frame, nil, "WowStyle2IconButtonTemplate")
        frame.DecrementButton.normalAtlas = "common-dropdown-icon-back"
        frame.DecrementButton.disabledAtlas = "common-dropdown-icon-back-disabled"
        frame.IncrementButton.normalAtlas = "common-dropdown-icon-next"
        frame.IncrementButton.disabledAtlas = "common-dropdown-icon-next-disabled"
        for _, child in ipairs({frame.Dropdown, frame.DecrementButton, frame.IncrementButton}) do
            child.scripts.OnEnter = function(self) self.nativeHover = true end
            child.scripts.OnLeave = function(self) self.nativeHover = false end
        end
    elseif template == "UIMenuButtonStretchTemplate" then
        frame.scripts.OnShow = function(self) self.nativeShow = true end
        frame.scripts.OnEnter = function(self) self.nativeHover = true end
        frame.scripts.OnLeave = function(self) self.nativeHover = false end
    end
    if name then
        _G[name] = frame
    end
    return frame
end

local boundKey
function GetBindingKey() return boundKey end
function SetBinding(key, action)
    if action then boundKey = key else boundKey = nil end
    return true
end
function SaveBindings() end
function GetCurrentBindingSet() return 1 end
function IsControlKeyDown() return false end
function IsAltKeyDown() return false end
function IsShiftKeyDown() return false end
DEFAULT_CHAT_FRAME = {AddMessage = function() end}
GameTooltip = {
    IsShown = function() return false end,
    SetOwner = function() end,
    SetText = function(self, ...) self.heading = {...} end,
    AddLine = function(self, ...) self.description = {...} end,
    Show = function() end,
    Hide = function() end,
}
Settings = {
    RegisterCanvasLayoutCategory = function(frame) return {frame = frame} end,
    RegisterAddOnCategory = function() end,
}
StaticPopupDialogs = {}
local shownPopup
function StaticPopup_Show(name) shownPopup = name end
local reloaded = false
function ReloadUI() reloaded = true end
YES, NO = "Yes", "No"

local addonHotkeyMode
local previewCalls = {}
local minimapVisibilityUpdates = 0
local addon = {
    AbilityIconBorderStyles = {
        NONE = {label = "None"},
        QUICKSLOT = {label = "Quickslot frame", texture = "test", scale = 1},
    },
    AbilityIconBorderStyleOrder = {"NONE", "QUICKSLOT"},
    SetHotkeyMode = function(mode) addonHotkeyMode = mode end,
    UpdateMinimapButtonVisibility = function() minimapVisibilityUpdates = minimapVisibilityUpdates + 1 end,
    RenderTooltipPreview = function(tooltip, keyActive, spell)
        previewCalls[#previewCalls + 1] = {tooltip = tooltip, keyActive = keyActive, spell = spell}
    end,
}
ForeverNPCAbilitiesDB = {
    enabled = true,
    showEnemyUnits = true,
    showFriendlyUnits = false,
    hotkeyMode = "TOGGLE",
    abilitySortOrder = "invalid",
    detailDisplayMode = "ALWAYS",
    detailLayout = "INLINE",
    abilityIconBorderStyle = "NONE",
    spellIconSize = 23,
    details = {range = true},
    colors = {name = {r = 0.3, g = 0.4, b = 0.5}},
}

local savedDatabase = ForeverNPCAbilitiesDB
if arg and arg[1] == "deDE" then
    savedDatabase.language = "deDE"
end
ForeverNPCAbilitiesDB = nil
function GetLocale() return "enUS" end
assert(loadfile("Locales.lua"))("ForeverNPCAbilities", addon)
assert(loadfile("Locales/DE.lua"))("ForeverNPCAbilities", addon)
assert(loadfile("Options.lua"))("ForeverNPCAbilities", addon)
assert(not addon.OptionsPanel)
ForeverNPCAbilitiesDB = savedDatabase
addon.InitializeLocale()
addon.InitializeOptions()

local sortDropdown = ForeverNPCAbilitiesSortDropdown
assert(ForeverNPCAbilitiesDB.abilitySortOrder == "DEFAULT")
assert(sortDropdown.Dropdown.entries[1].value == "DEFAULT")
assert(sortDropdown.Dropdown.entries[2].value == "ALPHABETICAL")
assert(sortDropdown.Dropdown.entries[3].value == "ID")
sortDropdown.NextButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.abilitySortOrder == "ALPHABETICAL")
sortDropdown.Dropdown:Pick("ID")
assert(ForeverNPCAbilitiesDB.abilitySortOrder == "ID")
sortDropdown.NextButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.abilitySortOrder == "DEFAULT")

if arg and arg[1] == "deDE" then
    assert(sortDropdown.Dropdown.text == "Standard")
    assert(sortDropdown.Dropdown.entries[2].text == "Alphabetisch")
    assert(ForeverNPCAbilitiesLanguageDropdown.Dropdown.text == "Deutsch")
    local selector = ForeverNPCAbilitiesPreviewSpellDropdown
    assert(selector.Dropdown.text == "Normal")
    assert(selector.Dropdown.entries[1].text == "Normal" and selector.Dropdown.entries[2].text == "Magie")
    selector.NextButton.scripts.OnClick()
    assert(selector.Dropdown.text == "Magie")
    selector.NextButton.scripts.OnClick()
    assert(selector.Dropdown.text == "Blutung")
    local found = false
    for _, frame in ipairs(frames) do
        if frame.Text and frame.Text.text == "Fähigkeitsbeschreibungen immer anzeigen" then
            found = true
        end
    end
    assert(found, "options should use the saved German language")
    print("German options startup test passed")
    return
end

local function findByText(text)
    for _, frame in ipairs(frames) do
        if frame.Text and frame.Text.text == text then
            return frame
        end
    end
    error("frame not found: " .. text)
end

local enemy = findByText("Enemy units")
local friendly = findByText("Friendly units")
local range = findByText("Show Range")
local hideKnown = findByText('Hide the "Known abilities" line')
local alwaysShowDescriptions = findByText("Always show ability descriptions")
local hideMinimapButton = findByText("Hide minimap button")
local hideAbilityIcons = findByText("Hide ability icons")
local colorNames = findByText("Color ability names by dispel type")
local previewKey = findByText("Preview description")
local tooltipPreview = ForeverNPCAbilitiesOptionsPreview
local previewDropdown = ForeverNPCAbilitiesPreviewSpellDropdown
assert(tooltipPreview.template == "GameTooltipTemplate")
assert(previewDropdown.point[2].text == "Tooltip preview" and previewDropdown.point[3] == "BOTTOMLEFT")
assert(previewKey.point[2] == previewDropdown and previewKey.point[3] == "BOTTOMLEFT")
assert(tooltipPreview.point[2] == previewKey and tooltipPreview.point[3] == "BOTTOMLEFT")
assert(previewDropdown.Dropdown.text == "Normal")
assert(previewDropdown.Dropdown.entries[1].text == "Normal" and previewDropdown.Dropdown.entries[2].text == "Magic")
for _, frame in ipairs(frames) do
    assert(not frame.Text or frame.Text.text ~= "Enable NPC ability tooltips")
end
assert(colorNames.point[2] == alwaysShowDescriptions and colorNames.point[3] == "BOTTOMLEFT")
assert(hideKnown.point[2] == colorNames and hideKnown.point[3] == "BOTTOMLEFT")
assert(hideMinimapButton.point[2] == hideKnown and hideMinimapButton.point[3] == "BOTTOMLEFT")
assert(hideAbilityIcons.point[2] == hideMinimapButton and hideAbilityIcons.point[3] == "BOTTOMLEFT")
local slider = ForeverNPCAbilitiesIconSizeSlider
local dungeonOpacitySlider = ForeverNPCAbilitiesDungeonOpacitySlider
assert(dungeonOpacitySlider.minimum == 0 and dungeonOpacitySlider.maximum == 100)
assert(dungeonOpacitySlider.Slider.value == 100 and dungeonOpacitySlider.RightText.text == "100%")
local appearanceUpdates = 0
addon.UpdateDungeonWindowAppearance = function() appearanceUpdates = appearanceUpdates + 1 end
dungeonOpacitySlider:SetValue(0)
assert(ForeverNPCAbilitiesDB.dungeonBackgroundOpacity == 0 and appearanceUpdates == 1)
dungeonOpacitySlider:SetValue(50)
assert(ForeverNPCAbilitiesDB.dungeonBackgroundOpacity == 50 and appearanceUpdates == 2)
assert(slider.template == "MinimalSliderWithSteppersTemplate")
assert(slider.width == 240 and slider.minimum == 8 and slider.maximum == 32 and slider.step == 1)
assert(slider.MinText.text == "8" and slider.MaxText.text == "32")
assert(slider.MinText.point[1] == "TOP" and slider.MinText.point[2] == slider.Slider)
assert(slider.MinText.point[3] == "BOTTOMLEFT" and slider.MinText.point[5] == -4)
assert(slider.MaxText.point[1] == "TOP" and slider.MaxText.point[2] == slider.Slider)
assert(slider.MaxText.point[3] == "BOTTOMRIGHT" and slider.MaxText.point[5] == -4)
local resetIconSizeButton
for _, frame in ipairs(frames) do
    if frame.text == "Reset size to default" then
        resetIconSizeButton = frame
        break
    end
end
assert(resetIconSizeButton and resetIconSizeButton.point[1] == "TOPLEFT")
assert(resetIconSizeButton.point[2] == slider and resetIconSizeButton.point[3] == "BOTTOMLEFT")
assert(resetIconSizeButton.point[5] < 0)
local title, titleUnderline
for _, frame in ipairs(frames) do
    if frame.text == "Forever NPC Abilities" then
        title = frame
        break
    end
end
for _, frame in ipairs(frames) do
    if frame.point and frame.point[2] == title and frame.atlas == "Options_HorizontalDivider" then
        titleUnderline = frame
        break
    end
end
assert(title and titleUnderline)
local languageDropdown = ForeverNPCAbilitiesLanguageDropdown
assert(languageDropdown.point[2].text == "Language")
local tooltipPreviewLabel = previewDropdown.point[2]
assert(tooltipPreviewLabel.point[1] == "TOPLEFT" and tooltipPreviewLabel.point[2] == languageDropdown.point[2])
assert(tooltipPreviewLabel.point[3] == "TOPLEFT" and tooltipPreviewLabel.point[5] == 0)
assert(enemy.point[2].point[2] == languageDropdown)
assert(languageDropdown.Dropdown.text == "Automatic" and ForeverNPCAbilitiesDB.language == "AUTO")
languageDropdown.PreviousButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.language == "deDE" and languageDropdown.Dropdown.text == "German")
assert(shownPopup == "FOREVER_NPC_ABILITIES_RELOAD_LANGUAGE")
StaticPopupDialogs[shownPopup].OnAccept()
assert(reloaded)
shownPopup = nil
languageDropdown:Refresh()
assert(not shownPopup)
languageDropdown.PreviousButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.language == "enUS" and languageDropdown.Dropdown.text == "English")
languageDropdown.PreviousButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.language == "AUTO" and languageDropdown.Dropdown.text == "Automatic")
local borderLabel, previewLabel
for _, frame in ipairs(frames) do
    if frame.text == "Ability icon border texture" then
        borderLabel = frame
    elseif frame.text == "Preview (click to select)" then
        previewLabel = frame
    end
end
local borderDropdown = ForeverNPCAbilitiesBorderStyleDropdown
local bindingButton
for _, frame in ipairs(frames) do
    if frame.template == "UIMenuButtonStretchTemplate" then
        bindingButton = frame
        break
    end
end
assert(bindingButton)
assert(bindingButton.width == ForeverNPCAbilitiesHotkeyModeDropdown.width + 16)
bindingButton.scripts.OnEnter(bindingButton)
assert(bindingButton.nativeHover)
bindingButton.scripts.OnLeave(bindingButton)
assert(not bindingButton.nativeHover)
assert(borderLabel and previewLabel)
assert(previewLabel.textColor[1] == 1 and previewLabel.textColor[2] == 1 and previewLabel.textColor[3] == 1)
assert(borderDropdown.point[2] == borderLabel and previewLabel.point[2] == borderDropdown)
assert(borderDropdown.point[4] + previewLabel.point[4] == 0)
local previewIcons, previewGlows = {}, {}
for _, frame in ipairs(frames) do
    if frame.texture == "Interface\\Icons\\INV_Misc_QuestionMark" then
        previewIcons[#previewIcons + 1] = frame
    elseif frame.texture == "Interface\\AddOns\\ForeverNPCAbilities\\SelectionGlow" then
        previewGlows[#previewGlows + 1] = frame
    end
end
assert(#previewIcons == 2 and #previewGlows == 2)
local firstIcon = previewIcons[1]
local firstButton = firstIcon.parent
local previewContainer = firstButton.parent
assert(previewContainer.point[2] == previewLabel and previewContainer.point[4] == 0)
assert(firstButton.point[2] == previewContainer and firstButton.point[4] == 0)
assert(firstIcon.point[1] == "TOPLEFT" and firstIcon.point[2] == firstButton and firstIcon.point[4] == 0)
for _, glow in ipairs(previewGlows) do
    assert(glow.vertexColor[1] == 1 and glow.vertexColor[2] == 0.82)
    assert(glow.vertexColor[3] == 0 and glow.vertexColor[4] == 0.65)
end
local sectionLabels = {
    ["Show abilities for"] = true,
    ["Hotkey mode"] = true,
    ["Ability details"] = true,
    ["Ability icon border texture"] = true,
    ["Tooltip colors"] = true,
    ["Spell icon size"] = true,
}
local sectionCount = 0
for _, frame in ipairs(frames) do
    if sectionLabels[frame.text] then
        assert(frame.point[5] < friendly.point[5], frame.text .. " needs more space than an option row")
        sectionLabels[frame.text] = nil
        sectionCount = sectionCount + 1
    end
end
assert(sectionCount == 6)
for _, dropdown in ipairs({
    languageDropdown,
    previewDropdown,
    ForeverNPCAbilitiesHotkeyModeDropdown,
    ForeverNPCAbilitiesDetailDisplayDropdown,
    ForeverNPCAbilitiesDetailLayoutDropdown,
    sortDropdown,
    borderDropdown,
}) do
    assert(dropdown.width == 240 and dropdown.height == 25)
    assert(dropdown.template == "SettingsDropdownWithButtonsTemplate")
    assert(dropdown.Dropdown.template == "WowStyle2DropdownTemplate" and dropdown.Dropdown.width == 179)
    assert(dropdown.PreviousButton.template == "WowStyle2IconButtonTemplate")
    assert(dropdown.NextButton.template == "WowStyle2IconButtonTemplate")
    assert(dropdown.PreviousButton.enabled and dropdown.NextButton.enabled)
    dropdown.PreviousButton.scripts.OnEnter(dropdown.PreviousButton)
    assert(GameTooltip.heading and GameTooltip.description)
    assert(dropdown.PreviousButton.nativeHover)
    dropdown.PreviousButton.scripts.OnLeave(dropdown.PreviousButton)
    assert(not dropdown.PreviousButton.nativeHover)
    dropdown.Dropdown.scripts.OnEnter(dropdown.Dropdown)
    assert(dropdown.Dropdown.nativeHover)
    dropdown.Dropdown.scripts.OnLeave(dropdown.Dropdown)
    assert(not dropdown.Dropdown.nativeHover)
end
local swatches = {}
for _, frame in ipairs(frames) do
    if frame.normalTexture == "Interface\\ChatFrame\\ChatFrameColorSwatch" then
        swatches[#swatches + 1] = frame
        assert(frame.point[1] == "RIGHT" and frame.point[3] == "LEFT")
        assert(frame.point[2].text and frame.point[4] < 0)
        assert(frame:GetNormalTexture().drawLayer == "BORDER")
        assert(frame.colorTexture.drawLayer == "ARTWORK")
    end
end
assert(#swatches == 8)
local nameSwatch = swatches[1]
local poisonSwatch = swatches[4]

alwaysShowDescriptions.scripts.OnEnter(alwaysShowDescriptions)
assert(GameTooltip.heading[1] == "Always show ability descriptions")
assert(GameTooltip.heading[2] == 1 and GameTooltip.heading[3] == 0.82 and GameTooltip.heading[4] == 0)
assert(GameTooltip.description[2] == 1 and GameTooltip.description[3] == 1 and GameTooltip.description[4] == 1)
assert(GameTooltip.description[5] == true)

assert(not isVisible(addon.OptionsPanel), "options must start hidden")
ForeverNPCAbilitiesDB.colors.name = {r = 0.6, g = 0.7, b = 0.8}
addon.OptionsPanel:Show()
assert(#previewCalls > 0 and previewCalls[#previewCalls].tooltip == tooltipPreview)
assert(tooltipPreview.point[2] == previewKey)
assert(previewCalls[#previewCalls].spell.spellID == 133)
previewKey:SetChecked(true)
previewKey.scripts.OnClick(previewKey)
assert(previewCalls[#previewCalls].keyActive == true)
for _, choice in ipairs({
    {589, "Magic"}, {6546, "Bleed"}, {3427, "Disease"},
    {14868, "Curse"}, {744, "Poison"}, {133, "Normal"},
}) do
    previewDropdown.NextButton.scripts.OnClick()
    assert(previewDropdown.Dropdown.text == choice[2])
    assert(previewCalls[#previewCalls].spell.spellID == choice[1])
    assert(previewCalls[#previewCalls].keyActive == true)
end
local poisonChoice = previewDropdown.Dropdown.entries[6].value
previewDropdown.Dropdown:Pick(poisonChoice)
assert(previewDropdown.Dropdown.text == "Poison")
assert(previewCalls[#previewCalls].spell.spellID == 744)
previewDropdown.NextButton.scripts.OnClick()
assert(previewDropdown.Dropdown.text == "Normal")
assert(bindingButton.nativeShow and bindingButton.text == "Description key: Not set")
bindingButton.scripts.OnClick(bindingButton, "LeftButton")
assert(bindingButton.keyboardEnabled and bindingButton.text == "Press a key (Esc to cancel)")
bindingButton.scripts.OnKeyDown(bindingButton, "ESCAPE")
assert(not bindingButton.keyboardEnabled and bindingButton.text == "Description key: Not set")
bindingButton.scripts.OnClick(bindingButton, "LeftButton")
bindingButton.scripts.OnKeyDown(bindingButton, "LSHIFT")
assert(not bindingButton.keyboardEnabled and bindingButton.text == "Description key: SHIFT")
bindingButton.scripts.OnClick(bindingButton, "RightButton")
assert(bindingButton.text == "Description key: Not set")
bindingButton.scripts.OnClick(bindingButton, "LeftButton")
bindingButton.scripts.OnKeyDown(bindingButton, "K")
assert(boundKey == "K" and bindingButton.text == "Description key: K")
bindingButton.scripts.OnClick(bindingButton, "RightButton")
assert(not boundKey and bindingButton.text == "Description key: Not set")
local initialUnderlineWidth = titleUnderline.width
local scrollFrame = titleUnderline.parent.parent
scrollFrame.scripts.OnSizeChanged(scrollFrame, scrollFrame:GetWidth() + 100)
assert(titleUnderline.width == initialUnderlineWidth + 100)
assert(enemy.checked == true and friendly.checked == false and alwaysShowDescriptions.checked == false)
assert(hideAbilityIcons.checked == false and ForeverNPCAbilitiesDB.hideAbilityIcons == false)
assert(hideMinimapButton.checked == false and ForeverNPCAbilitiesDB.hideMinimapButton == false)
hideMinimapButton:SetChecked(true)
hideMinimapButton.scripts.OnClick(hideMinimapButton)
assert(ForeverNPCAbilitiesDB.hideMinimapButton == true and minimapVisibilityUpdates == 1)
hideMinimapButton:SetChecked(false)
hideMinimapButton.scripts.OnClick(hideMinimapButton)
assert(ForeverNPCAbilitiesDB.hideMinimapButton == false and minimapVisibilityUpdates == 2)
local refreshedUnit
GameTooltip.IsShown = function() return true end
GameTooltip.GetUnit = function() return "Test NPC", "target" end
GameTooltip.SetUnit = function(_, unit) refreshedUnit = unit end
function UnitExists(unit) return unit == "target" end
alwaysShowDescriptions:SetChecked(true)
local previousPreviewCount = #previewCalls
alwaysShowDescriptions.scripts.OnClick(alwaysShowDescriptions)
assert(ForeverNPCAbilitiesDB.alwaysShowDescriptions == true)
assert(refreshedUnit == "target")
assert(#previewCalls > previousPreviewCount)
refreshedUnit = nil
hideAbilityIcons:SetChecked(true)
hideAbilityIcons.scripts.OnClick(hideAbilityIcons)
assert(ForeverNPCAbilitiesDB.hideAbilityIcons == true and refreshedUnit == "target")
hideAbilityIcons:SetChecked(false)
hideAbilityIcons.scripts.OnClick(hideAbilityIcons)
assert(ForeverNPCAbilitiesDB.hideAbilityIcons == false)
refreshedUnit = nil
sortDropdown.NextButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.abilitySortOrder == "ALPHABETICAL" and refreshedUnit == "target")
local restricted = {}
function issecretvalue(value) return rawequal(value, restricted) end
refreshedUnit = nil
GameTooltip.GetUnit = function() return "Test NPC", restricted end
function UnitExists() error("restricted unit must not be inspected") end
sortDropdown.NextButton.scripts.OnClick()
assert(not refreshedUnit)
GameTooltip.GetUnit = function() return "Test NPC", "target" end
function UnitExists() return restricted end
sortDropdown.NextButton.scripts.OnClick()
assert(not refreshedUnit)
issecretvalue = nil
function UnitExists(unit) return unit == "target" end
sortDropdown.NextButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.abilitySortOrder == "ALPHABETICAL")
GameTooltip.IsShown = function() return false end
assert(range.checked == true)
assert(ForeverNPCAbilitiesHotkeyModeDropdown.Dropdown.text == "Toggle")
assert(ForeverNPCAbilitiesDetailDisplayDropdown.Dropdown.text == "Always")
assert(ForeverNPCAbilitiesDetailLayoutDropdown.Dropdown.text == "Inline")
assert(ForeverNPCAbilitiesBorderStyleDropdown.Dropdown.text == "None")
assert(slider.Slider.value == 23 and slider.RightText.text == "23 px")
slider.Slider.scripts.OnEnter(slider.Slider)
assert(slider.Slider.nativeHover and GameTooltip.heading[1] == "Spell icon size")
slider.Slider.scripts.OnLeave(slider.Slider)
assert(not slider.Slider.nativeHover)
previousPreviewCount = #previewCalls
slider.Back.scripts.OnClick()
assert(slider.Slider.value == 22 and ForeverNPCAbilitiesDB.spellIconSize == 22)
assert(slider.RightText.text == "22 px" and #previewCalls > previousPreviewCount)
slider.Forward.scripts.OnClick()
assert(slider.Slider.value == 23 and ForeverNPCAbilitiesDB.spellIconSize == 23)
previousPreviewCount = #previewCalls
slider:SetValue(8)
assert(slider.Slider.value == 8)
assert(ForeverNPCAbilitiesDB.spellIconSize == 8 and #previewCalls > previousPreviewCount)
slider.Back.scripts.OnClick()
assert(slider.Slider.value == 8 and ForeverNPCAbilitiesDB.spellIconSize == 8)
slider:SetValue(32)
assert(slider.Slider.value == 32)
assert(ForeverNPCAbilitiesDB.spellIconSize == 32)
slider.Forward.scripts.OnClick()
assert(slider.Slider.value == 32 and ForeverNPCAbilitiesDB.spellIconSize == 32)
slider.Slider:SetValue(19.6)
assert(slider.Slider.value == 20 and slider.RightText.text == "20 px")
assert(ForeverNPCAbilitiesDB.spellIconSize == 20)
previousPreviewCount = #previewCalls
resetIconSizeButton.scripts.OnClick()
assert(slider.Slider.value == 16 and ForeverNPCAbilitiesDB.spellIconSize == 16)
assert(#previewCalls > previousPreviewCount)
assert(nameSwatch.colorTexture.vertexColor[1] == 0.6)
assert(poisonSwatch.colorTexture.vertexColor[2] == ForeverNPCAbilitiesDB.colors.poison.g)
assert(previewGlows[1].shown and not previewGlows[2].shown)
ForeverNPCAbilitiesHotkeyModeDropdown.NextButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.hotkeyMode == "HOLD" and addonHotkeyMode == "HOLD")
assert(ForeverNPCAbilitiesHotkeyModeDropdown.Dropdown.text == "Hold")
ForeverNPCAbilitiesDetailDisplayDropdown.NextButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.detailDisplayMode == "KEY")
assert(ForeverNPCAbilitiesDetailDisplayDropdown.Dropdown.text == "While key is active")
assert(previewCalls[#previewCalls].keyActive == true)
ForeverNPCAbilitiesDetailLayoutDropdown.PreviousButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.detailLayout == "UNDER" and ForeverNPCAbilitiesDetailLayoutDropdown.Dropdown.text == "Under name")
previousPreviewCount = #previewCalls
borderDropdown.NextButton.scripts.OnClick()
assert(ForeverNPCAbilitiesDB.abilityIconBorderStyle == "QUICKSLOT" and borderDropdown.Dropdown.text == "Quickslot frame")
assert(#previewCalls > previousPreviewCount)
assert(not previewGlows[1].shown and previewGlows[2].shown)
borderDropdown.PreviousButton.scripts.OnClick()
assert(previewGlows[1].shown and not previewGlows[2].shown)
previewIcons[2].parent.scripts.OnClick()
assert(not previewGlows[1].shown and previewGlows[2].shown)
assert(borderDropdown.Dropdown.text == "Quickslot frame")
previewIcons[1].parent.scripts.OnClick()

addon.OptionsPanel:Hide()
ForeverNPCAbilitiesDB.alwaysShowDescriptions = false
ForeverNPCAbilitiesDB.hotkeyMode = "HOLD"
ForeverNPCAbilitiesDB.details.range = false
ForeverNPCAbilitiesDB.spellIconSize = 18
ForeverNPCAbilitiesDB.dungeonBackgroundOpacity = 25
ForeverNPCAbilitiesDB.colors.name = {r = 0.2, g = 0.3, b = 0.4}
addon.OptionsPanel:Show()
assert(alwaysShowDescriptions.checked == false and range.checked == false)
assert(sortDropdown.Dropdown.text == "Alphabetical" and ForeverNPCAbilitiesDB.abilitySortOrder == "ALPHABETICAL")
assert(ForeverNPCAbilitiesHotkeyModeDropdown.Dropdown.text == "Hold")
assert(slider.Slider.value == 18 and slider.RightText.text == "18 px")
assert(dungeonOpacitySlider.Slider.value == 25 and dungeonOpacitySlider.RightText.text == "25%")
assert(nameSwatch.colorTexture.vertexColor[1] == 0.2)

ColorPickerFrame = {
    SetupColorPickerAndShow = function(self, info) self.info = info end,
    GetColorRGB = function() return 0.9, 0.1, 0.2 end,
}
nameSwatch.scripts.OnClick(nameSwatch)
previousPreviewCount = #previewCalls
ColorPickerFrame.info.swatchFunc()
assert(nameSwatch.colorTexture.vertexColor[1] == 0.9)
assert(ForeverNPCAbilitiesDB.colors.name.r == 0.9)
assert(#previewCalls > previousPreviewCount)
ColorPickerFrame.info.cancelFunc({r = 0.2, g = 0.3, b = 0.4})
assert(nameSwatch.colorTexture.vertexColor[1] == 0.2)
assert(ForeverNPCAbilitiesDB.colors.name.r == 0.2)

print("Options lifecycle tests passed")
