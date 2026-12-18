local frames = {}
local timers = {}
C_Timer = {After = function(_, callback) timers[#timers + 1] = callback end}
local function runTimers()
    local pending = timers
    timers = {}
    for _, callback in ipairs(pending) do callback() end
end
local methods = {}
local meta = {__index = methods}
function CreateFrame(kind, name, parent, template)
    local frame = setmetatable({
        kind = kind, name = name, parent = parent, template = template,
        scripts = {}, shown = true, lines = {},
    }, meta)
    if template == "SettingsFrameTemplate" then
        frame.Bg = setmetatable({}, meta)
        frame.NineSlice = setmetatable({Text = setmetatable({shown = true}, meta)}, meta)
        frame.ClosePanelButton = setmetatable({scripts = {}}, meta)
    elseif template == "GameTooltipTemplate" then
        frame.NineSlice = setmetatable({alpha = 1}, meta)
    elseif template == "UIPanelScrollFrameTemplate" then
        frame.ScrollBar = setmetatable({}, meta)
    elseif template == "SettingsDropdownWithButtonsTemplate" then
        frame.Dropdown = CreateFrame("Frame", nil, frame)
        frame.DecrementButton = CreateFrame("Button", nil, frame)
        frame.IncrementButton = CreateFrame("Button", nil, frame)
    end
    frames[#frames + 1] = frame
    return frame
end

function methods:SetSize(width, height) self.width, self.height = width, height end
function methods:SetResizable(value) self.resizable = value end
function methods:SetClampedToScreen(value) self.clamped = value end
function methods:SetResizeBounds(...) self.bounds = {...} end
function methods:GetWidth() return self.width or 330 end
function methods:GetHeight()
    return self.height or (self.template == "GameTooltipTemplate" and (20 + #self.lines * 12)) or 400
end
function methods:IsMouseOver() return self.mouseOver == true end
function methods:GetAlpha() return self.alpha or 1 end
function methods:SetAttribute(key, value) self.attributes = self.attributes or {}; self.attributes[key] = value end
function methods:GetCenter() return self.centerX, self.centerY end
function methods:GetFrameStrata()
    return self.strata or (self.parent and self.parent:GetFrameStrata()) or "MEDIUM"
end
function methods:SetFrameStrata(value) self.strata = value end
function methods:GetFrameLevel()
    return self.level or (self.parent and self.parent:GetFrameLevel() + 1) or 1
end
function methods:SetFrameLevel(value) self.level = value end
function methods:SetNormalTexture() end
function methods:SetHighlightTexture() end
function methods:SetPushedTexture() end
function methods:StartSizing(point) self.sizing = point end
function methods:SetPoint(...) self.point = {...} end
function methods:ClearAllPoints()
    self.point = nil
    if self.sizeChangeOnClear and self.scripts.OnSizeChanged then
        self.scripts.OnSizeChanged(self, 0, self:GetHeight())
    end
end
function methods:SetMovable() end
function methods:EnableMouse() end
function methods:RegisterForClicks() end
function methods:EnableMouseWheel() end
function methods:SetJustifyH() end
function methods:SetTextColor(...) self.textColor = {...} end
function methods:RegisterForDrag() end
function methods:RegisterUnitEvent(event, unit) self.registeredEvent, self.registeredUnit = event, unit end
function methods:RegisterEvent(event) self.events = self.events or {}; self.events[event] = true end
function methods:UnregisterAllEvents() self.events = {} end
function methods:StartMoving() end
function methods:StopMovingOrSizing() end
function methods:SetScript(event, callback) self.scripts[event] = callback end
function methods:SetText(text) self.text = text; self.lines = {text} end
function methods:CreateFontString(name)
    local fontString = setmetatable({lines = {}, name = name}, meta)
    if name then _G[name] = fontString end
    return fontString
end
function methods:CreateTexture() return setmetatable({shown = true}, meta) end
function methods:SetMask(mask) self.mask = mask end
function methods:SetTexture(texture) self.texture = texture end
function methods:SetAtlas(atlas) self.atlas = atlas end
function methods:SetTexCoord(...) self.texCoord = {...} end
function SetPortraitTextureFromCreatureDisplayID(texture, id) texture.displayID = id end
function methods:SetScrollChild(child) self.scrollChild = child end
function methods:SetOwner(owner)
    self.owner = owner
    self.ownerWasShown = owner:IsShown()
    self.point = nil
    self.strata = "TOOLTIP"
end
function methods:SetWidth(width) self.width = width end
function methods:SetHeight(height) self.height = height end
function methods:SetAlpha(value) self.alpha = value end
function methods:Enable() self.enabled = true end
function methods:Disable() self.enabled = false end
function methods:SetDefaultText(text) self.defaultText = text end
function methods:SetupMenu(generator) self.menuGenerator = generator; self:GenerateMenu() end
function methods:GenerateMenu()
    local menu = {entries = {}, titles = {}}
    function menu:SetScrollMode(height) self.scrollHeight = height end
    function menu:CreateTitle(text) self.titles[#self.titles + 1] = text end
    function menu:CreateRadio(text, isSelected, setSelected, value)
        self.entries[#self.entries + 1] = {text = text, isSelected = isSelected, setSelected = setSelected, value = value}
    end
    self.menuGenerator(self, menu)
    self.entries, self.titles, self.scrollHeight = menu.entries, menu.titles, menu.scrollHeight
    for _, entry in ipairs(self.entries) do
        if entry.isSelected(entry.value) then
            self.text = entry.text
            if self.parent.SetSteppersEnabled then self.parent:SetSteppersEnabled() end
            return
        end
    end
    self.text = self.defaultText
end
function methods:SetVerticalScroll(value) self.scroll = value end
function methods:GetVerticalScroll() return self.scroll or 0 end
function methods:GetVerticalScrollRange() return 100 end
function methods:ClearLines() self.lines = {} end
function methods:AddLine(text) self.lines[#self.lines + 1] = text end
function methods:LockHighlight() self.highlighted = true end
function methods:UnlockHighlight() self.highlighted = false end
function methods:Show()
    local wasShown = self.shown
    self.shown = true
    if not wasShown and self.scripts and self.scripts.OnShow then self.scripts.OnShow(self) end
end
function methods:Hide()
    self.shown = false
    if self.scripts and self.scripts.OnHide then self.scripts.OnHide(self) end
    for _, frame in ipairs(frames) do
        if frame.owner == self then
            frame.owner = nil
            frame.shown = false
        end
    end
end
function methods:IsShown() return self.shown end

UIParent = {GetWidth = function() return 1920 end, GetHeight = function() return 1080 end,
    GetCenter = function() return 960, 540 end,
    GetFrameStrata = function() return "MEDIUM" end, GetFrameLevel = function() return 0 end}
UISpecialFrames = {}
ForeverNPCAbilitiesDB = {}
local playerLevel = 15
function GetQuestDifficultyColor(level)
    if level >= playerLevel + 5 then return {r = 1, g = 0, b = 0} end
    if level >= playerLevel + 3 then return {r = 1, g = 0.5, b = 0} end
    if level >= playerLevel - 4 then return {r = 1, g = 1, b = 0} end
    if level >= playerLevel - 9 then return {r = 0, g = 1, b = 0} end
    return {r = 0.5, g = 0.5, b = 0.5}
end
local renders = {}
local lastHideKnownAbilitiesLine
local addon = {
    L = setmetatable({}, {__index = function(_, key) return key end}),
    RenderNpcAbilities = function(tooltip, id, hideKnownAbilitiesLine)
        renders[#renders + 1] = id
        lastHideKnownAbilitiesLine = hideKnownAbilitiesLine
        if id == 11320 or id == 3586 then return false end
        tooltip:AddLine("Ability")
        tooltip:Show()
        return true
    end,
}
local savedMetadata = {}
assert(loadfile("Database/runtime/instance_npc_metadata.lua"))("ForeverNPCAbilities", savedMetadata)
assert(savedMetadata.InstanceNpcMetadata[11517][1] == 11611)
assert(savedMetadata.InstanceNpcMetadata[10184][1] == 8570)
assert(savedMetadata.InstanceNpcMetadata[213334][1] == nil and savedMetadata.InstanceNpcMetadata[213334][2] == 9999)
addon.InstanceNpcMetadata = {
    [11517] = {11611, 16, 16, 1},
    [11318] = {11609, 13, 15, 1},
}
assert(loadfile("InstanceNpcDisplay.lua"))("ForeverNPCAbilities", addon)

local function fireLogin()
    for _, frame in ipairs(frames) do
        if frame.events and frame.events.PLAYER_LOGIN then
            frame.scripts.OnEvent(frame, "PLAYER_LOGIN")
            return
        end
    end
    error("PLAYER_LOGIN handler not found")
end

assert(loadfile("DungeonWindow.lua"))("ForeverNPCAbilities", addon)
fireLogin()
assert(ForeverNPCAbilitiesDB.dungeonWindowOpen == nil)
for _, frame in ipairs(frames) do
    assert(frame.name ~= "ForeverNPCAbilitiesDungeonWindow")
end
addon.ToggleDungeonWindow()
runTimers()
local window, tooltip, selector, instanceDropdown, mobList
for _, frame in ipairs(frames) do
    if frame.name == "ForeverNPCAbilitiesDungeonWindow" then window = frame end
    if frame.name == "ForeverNPCAbilitiesDungeonTooltip" then tooltip = frame end
    if frame.name == "ForeverNPCAbilitiesDungeonSelector" then selector = frame end
    if frame.name == "ForeverNPCAbilitiesInstanceDropdown" then instanceDropdown = frame end
    if frame.name == "ForeverNPCAbilitiesMobList" then mobList = frame end
end
local scroll = tooltip and tooltip.parent
assert(window and mobList and window:IsShown() and #UISpecialFrames == 0)
assert(mobList.shown and not selector.shown and not scroll.shown)
local defaultRow, defaultTooltip
for _, frame in ipairs(frames) do
    if frame.kind == "Button" and frame.parent == mobList.scrollChild and frame.npcIndex == 1 then
        defaultRow = frame
    elseif frame.name == "ForeverNPCAbilitiesMobTooltip" then
        defaultTooltip = frame
    end
end
assert(defaultRow and defaultRow.label.text == "Oggleflint" and defaultTooltip)
defaultRow.scripts.OnEnter(defaultRow)
assert(defaultTooltip.shown and defaultTooltip.lines[1] == "Oggleflint" and renders[#renders] == 11517)
defaultRow.scripts.OnLeave(defaultRow)
ForeverNPCAbilitiesDB.dungeonLayout = "CLASSIC"
addon.UpdateDungeonWindowLayout()
runTimers()
assert(selector.shown and scroll.shown and not mobList.shown)
assert(ForeverNPCAbilitiesDB.dungeonWindowOpen == true)
window:Hide()
assert(ForeverNPCAbilitiesDB.dungeonWindowOpen == true)
window:Show()
assert(window.template == "SettingsFrameTemplate" and not window.NineSlice.Text:IsShown())
assert(window.TitleText.text == "Instance Abilities")
assert(window.resizable and window.width == 400 and window.height == 480)
assert(window.clamped and window.point[1] == "CENTER" and window.point[2] == nil)
assert(window.bounds[1] == 200 and window.bounds[2] == 200)
window.width = 200
window.scripts.OnSizeChanged(window, 200)
assert(instanceDropdown.width == 160 and selector.width == 160 and selector.Dropdown.width == 99)
window.width = 400
window.scripts.OnSizeChanged(window, 400)
assert(instanceDropdown.width == 240 and selector.Dropdown.width == 179)
assert(scroll.point[1] == "BOTTOMRIGHT" and scroll.point[2] == -30 and scroll.point[3] == 8)
assert(scroll.ScrollBar.point[1] == "BOTTOMLEFT" and scroll.ScrollBar.point[2] == scroll
    and scroll.ScrollBar.point[3] == "BOTTOMRIGHT" and scroll.ScrollBar.point[4] == 6 and scroll.ScrollBar.point[5] == 36)
assert(window.Bg.alpha == 1 and window.NineSlice.alpha == 1 and tooltip.NineSlice.alpha == 1)
assert(window.ClosePanelButton.alpha == 1 and scroll.ScrollBar.alpha == 1)
ForeverNPCAbilitiesDB.dungeonBackgroundOpacity = 0
addon.UpdateDungeonWindowAppearance()
assert(window.Bg.alpha == 0 and window.NineSlice.alpha == 0 and tooltip.NineSlice.alpha == 1)
assert(window.ClosePanelButton.alpha == 0 and scroll.ScrollBar.alpha == 0)
assert(window.TitleText.alpha == nil)
ForeverNPCAbilitiesDB.dungeonBackgroundOpacity = 50
addon.UpdateDungeonWindowAppearance()
assert(window.Bg.alpha == 0.5 and window.NineSlice.alpha == 0.5 and tooltip.NineSlice.alpha == 1)
assert(window.ClosePanelButton.alpha == 0.5 and scroll.ScrollBar.alpha == 0.5)
ForeverNPCAbilitiesDB.dungeonHideNpcName = true
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = true
addon.RefreshDungeonWindow()
assert(tooltip.lines[1] == "Ability" and #tooltip.lines == 1 and lastHideKnownAbilitiesLine == true)
ForeverNPCAbilitiesDB.dungeonHideNpcName = false
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = false
addon.RefreshDungeonWindow()
assert(tooltip.lines[1] == "Oggleflint" and lastHideKnownAbilitiesLine == false)
ForeverNPCAbilitiesDB.dungeonShowAbilitiesTooltipFrame = true
addon.UpdateDungeonWindowAppearance()
assert(tooltip.NineSlice.alpha == 1 and tooltip.lines[2] == "Ability")
ForeverNPCAbilitiesDB.dungeonShowAbilitiesTooltipFrame = false
addon.UpdateDungeonWindowAppearance()
assert(tooltip.NineSlice.alpha == 0)
assert(selector.Dropdown.text == "Oggleflint" and renders[#renders] == 11517)
local ragefireLabel = "|cffffffffRagefire Chasm (|r|cffffff0013|r|cffffffff-|r|cffff800018|r|cffffffff)|r"
assert(instanceDropdown.text == ragefireLabel and instanceDropdown.entries[1].text == ragefireLabel)
assert(window.registeredEvent == "UNIT_LEVEL" and window.registeredUnit == "player")
assert(instanceDropdown.scrollHeight == 360)
assert(instanceDropdown.titles[1] == "Dungeons" and instanceDropdown.titles[2] == "Raids")
local expectedInstances = {
    "Ragefire Chasm", "The Hall of Thanes", "Ruins of Lordaeron", "Wailing Caverns",
    "The Deadmines", "Shadowfang Keep", "Excavation Site: Wetlands", "Blackfathom Deeps",
    "The Stockade", "Scarlet Monastery - Graveyard", "City of Dalaran", "Razorfen Kraul",
    "Gnomeregan", "Scarlet Monastery - Library", "Scarlet Monastery - Armory",
    "The Drowned City", "Scarlet Monastery - Cathedral", "Razorfen Downs", "Krol'dok Stronghold",
    "Uldaman", "Zul'Farrak", "Maraudon", "Alcaz Prison", "The Temple of Atal'Hakkar",
    "Blackrock Depths", "Lower Blackrock Spire", "Blackmaw Hold", "Dire Maul East",
    "Upper Blackrock Spire", "Shaper's Terrace", "Dire Maul West", "Dire Maul North",
    "Scholomance", "Stratholme - Living", "Stratholme - Undead",
    "Hyjal Summit", "Barrow Deeps", "Onyxia's Lair",
}
assert(#instanceDropdown.entries == #expectedInstances)
for index, expected in ipairs(expectedInstances) do
    assert(instanceDropdown.entries[index].value.name == expected)
    if index <= 35 then
        assert(instanceDropdown.entries[index].text:find("|cff", 1, true))
        assert(instanceDropdown.entries[index].text:find("|cffffffff-|r", 1, true))
    elseif expected == "Hyjal Summit" or expected == "Barrow Deeps" or expected == "Onyxia's Lair" then
        assert(instanceDropdown.entries[index].text:find("|cffffffff60|r", 1, true))
        assert(not instanceDropdown.entries[index].text:find("|cffffffff60|r|cffffffff-|r", 1, true))
    else
        assert(instanceDropdown.entries[index].text == "|cffffffff" .. expected .. "|r")
    end
end
assert(tooltip.lines[1] == "Oggleflint" and tooltip.lines[2] == "Ability")
assert(tooltip.owner == window and tooltip.ownerWasShown and tooltip.shown)
assert(tooltip:GetFrameStrata() == scroll:GetFrameStrata())
assert(tooltip:GetFrameLevel() > scroll:GetFrameLevel())
assert(tooltip.point[1] == "TOPLEFT" and tooltip.point[2] == scroll and tooltip.point[3] == "TOPLEFT")
assert(#selector.Dropdown.entries == 11)
assert(selector.Dropdown.titles[1] == "Bosses" and selector.Dropdown.titles[2] == "Trash mobs")
selector.DecrementButton.scripts.OnClick()
assert(selector.Dropdown.text == "Searing Blade Warlock" and renders[#renders] == 11324)
selector.IncrementButton.scripts.OnClick()
assert(selector.Dropdown.text == "Oggleflint" and renders[#renders] == 11517)
scroll.scroll = 100
tooltip.owner = nil
selector.Dropdown.entries[6].setSelected(6)
assert(selector.Dropdown.text == "Ragefire Shaman" and renders[#renders] == 11319 and scroll.scroll == 0)
assert(tooltip.owner == window and tooltip.point[2] == scroll)
assert(tooltip:GetFrameStrata() == scroll:GetFrameStrata())
assert(tooltip.NineSlice.alpha == 1)
window.ClosePanelButton.scripts.OnClick()
assert(not window:IsShown() and ForeverNPCAbilitiesDB.dungeonWindowOpen == false)
addon.ToggleDungeonWindow()
assert(window:IsShown() and ForeverNPCAbilitiesDB.dungeonWindowOpen == true)
selector.IncrementButton.scripts.OnClick()
assert(selector.Dropdown.text == "Earthborer" and tooltip.lines[2] == "No abilities are available for this NPC.")
local deadmines = instanceDropdown.entries[5]
scroll.scroll = 100
deadmines.setSelected(deadmines.value)
assert(selector.Dropdown.text == "Rhahk'Zor" and renders[#renders] == 644 and scroll.scroll == 0)
assert(#selector.Dropdown.entries == 25 and selector.Dropdown.scrollHeight == 360)
assert(selector.Dropdown.titles[1] == "Bosses" and selector.Dropdown.titles[2] == "Trash mobs")
selector.Dropdown.entries[2].setSelected(2)
assert(selector.Dropdown.text == "Sneed's Shredder" and renders[#renders] == 642)
selector.IncrementButton.scripts.OnClick()
assert(selector.Dropdown.text == "Sneed" and renders[#renders] == 643)
selector.Dropdown.entries[9].setSelected(9)
assert(selector.Dropdown.text == "Miner Johnson" and renders[#renders] == 3586)
assert(tooltip.lines[2] == "No abilities are available for this NPC.")
selector.IncrementButton.scripts.OnClick()
assert(selector.Dropdown.text == "Defias Miner" and renders[#renders] == 598)
selector.Dropdown.entries[25].setSelected(25)
assert(selector.Dropdown.text == "Defias Wizard" and renders[#renders] == 4418)
selector.IncrementButton.scripts.OnClick()
assert(selector.Dropdown.text == "Rhahk'Zor" and renders[#renders] == 644)

local newRosters = {
    {index = 2, bosses = {261306, 261316, 261311, 261319}, count = 12, firstTrash = 263389},
    {index = 3, bosses = {250483, 250660, 256035, 250631, 256097, 250657}, count = 33, firstTrash = 250484},
    {index = 4, bosses = {3653, 3671, 3669, 3670, 3674, 3673, 5775, 3654}, count = 23, firstTrash = 3636},
}
for _, roster in ipairs(newRosters) do
    local instance = instanceDropdown.entries[roster.index]
    instance.setSelected(instance.value)
    assert(#selector.Dropdown.entries == roster.count and selector.Dropdown.scrollHeight == 360)
    assert(selector.Dropdown.titles[1] == "Bosses" and selector.Dropdown.titles[2] == "Trash mobs")
    for index, npcID in ipairs(roster.bosses) do
        selector.Dropdown.entries[index].setSelected(index)
        assert(renders[#renders] == npcID)
    end
    local firstTrash = #roster.bosses + 1
    selector.Dropdown.entries[firstTrash].setSelected(firstTrash)
    assert(renders[#renders] == roster.firstTrash)
    selector.Dropdown.entries[roster.count].setSelected(roster.count)
    selector.IncrementButton.scripts.OnClick()
    assert(renders[#renders] == roster.bosses[1])
end

for _, case in ipairs({
    {index = 6, name = "Shadowfang Keep", count = 37, first = 3914, trashTitle = "Trash mobs"},
    {index = 15, name = "Scarlet Monastery - Armory", count = 35, first = 3975, trashTitle = "Trash mobs (all wings)"},
    {index = 19, name = "Krol'dok Stronghold", count = 22, first = 262716, trashTitle = "Trash mobs"},
}) do
    local instance = instanceDropdown.entries[case.index]
    assert(instance.value.name == case.name)
    instance.setSelected(instance.value)
    assert(#selector.Dropdown.entries == case.count and selector.Dropdown.titles[1] == "Bosses")
    assert(selector.Dropdown.titles[2] == case.trashTitle)
    selector.Dropdown.entries[1].setSelected(1)
    assert(renders[#renders] == case.first)
end

local onyxiasLair = instanceDropdown.entries[38]
onyxiasLair.setSelected(onyxiasLair.value)
assert(selector.Dropdown.text == "Onyxia" and renders[#renders] == 10184)
assert(#selector.Dropdown.entries == 1 and selector.Dropdown.titles[1] == "Bosses")
selector.IncrementButton.scripts.OnClick()
assert(selector.Dropdown.text == "Onyxia" and renders[#renders] == 10184)

local imported = {}
assert(loadfile("Database/runtime/wowhead_npc_abilities.lua"))("ForeverNPCAbilities", imported)
for npcID, spellID in pairs({[261306] = 13860, [263397] = 1294260, [250483] = 3358,
    [255964] = 1266681, [3671] = 700, [3840] = 8040, [11517] = 5532, [644] = 6304}) do
    local found = false
    for _, ability in ipairs(imported.Abilities[npcID] or {}) do
        if ability.spellID == spellID then found = true end
    end
    assert(found, "Missing imported ability " .. spellID .. " for NPC " .. npcID)
end

local raid = instanceDropdown.entries[36]
raid.setSelected(raid.value)
assert(instanceDropdown.text == "|cffffffffHyjal Summit|r")
assert(#selector.Dropdown.entries == 93)
local barrow = instanceDropdown.entries[37]
barrow.setSelected(barrow.value)
assert(instanceDropdown.text == "|cffffffffBarrow Deeps|r")
assert(#selector.Dropdown.entries == 75)
local ragefire = instanceDropdown.entries[1]
ragefire.setSelected(ragefire.value)
assert(instanceDropdown.text == ragefireLabel)
assert(selector.Dropdown.enabled and selector.DecrementButton.enabled and selector.IncrementButton.enabled)
assert(selector.Dropdown.text == "Oggleflint" and renders[#renders] == 11517)
playerLevel = 60
window.scripts.OnEvent(window, "UNIT_LEVEL", "player")
assert(instanceDropdown.text == "|cffffffffRagefire Chasm (|r|cff80808013|r|cffffffff-|r|cff80808018|r|cffffffff)|r")
assert(instanceDropdown.entries[1].text == instanceDropdown.text)
assert(instanceDropdown.entries[35].text:find("|cffffff0058|r", 1, true))
assert(instanceDropdown.entries[35].text:find("|cffffff0060|r", 1, true))
playerLevel = 15
window.scripts.OnEvent(window, "UNIT_LEVEL", "player")
assert(instanceDropdown.text == ragefireLabel)
selector.Dropdown.entries[7].setSelected(7)
assert(renders[#renders] == 11320)
window.centerX, window.centerY = 1160, 440
window.scripts.OnDragStop(window)
assert(ForeverNPCAbilitiesDB.dungeonWindowPosition.x == 200 and ForeverNPCAbilitiesDB.dungeonWindowPosition.y == -100)
local grip
for _, frame in ipairs(frames) do
    if frame.parent == window and frame.scripts.OnMouseDown then grip = frame end
end
grip.scripts.OnMouseDown(grip)
assert(window.sizing == "BOTTOMRIGHT")
window.width, window.height = 900, 700
window.centerX, window.centerY = 1200, 410
grip.scripts.OnMouseUp(grip)
assert(ForeverNPCAbilitiesDB.dungeonWindowSize.width == 900 and ForeverNPCAbilitiesDB.dungeonWindowSize.height == 700)
assert(ForeverNPCAbilitiesDB.dungeonWindowPosition.x == 240 and ForeverNPCAbilitiesDB.dungeonWindowPosition.y == -130)
scroll.width = 500
for _, frame in ipairs(frames) do
    if frame.scripts.OnSizeChanged then frame.scripts.OnSizeChanged(frame, 500, 400) end
end
runTimers()
assert(tooltip.width == 500)
addon.ToggleDungeonWindow()
assert(not window:IsShown())
assert(not tooltip.owner)
playerLevel = 60
local count = #renders
addon.RefreshDungeonWindow()
assert(#renders == count)
addon.ToggleDungeonWindow()
assert(window:IsShown() and #renders == count + 1 and renders[#renders] == 11320)
assert(instanceDropdown.text == "|cffffffffRagefire Chasm (|r|cff80808013|r|cffffffff-|r|cff80808018|r|cffffffff)|r")
assert(tooltip.owner == window and tooltip.ownerWasShown and tooltip.shown)
assert(tooltip.point[2] == scroll and tooltip.lines[2] == "No abilities are available for this NPC.")
assert(tooltip.NineSlice.alpha == 1)

ForeverNPCAbilitiesDB.dungeonLayout = "LIST_PANEL"
scroll.width = 0
scroll.sizeChangeOnClear = true
local countBeforeLayout = #renders
addon.UpdateDungeonWindowLayout()
scroll.sizeChangeOnClear = false
scroll.scripts.OnSizeChanged(scroll, 0, 400)
assert(#renders == countBeforeLayout)
runTimers()
assert(#renders == countBeforeLayout)
scroll.width = 160
scroll.scripts.OnSizeChanged(scroll, 160, 400)
assert(#renders == countBeforeLayout)
runTimers()
assert(#renders == countBeforeLayout + 1 and tooltip.width == 160)
assert(mobList.shown and scroll.shown and not selector.shown)
local rows = {}
for _, frame in ipairs(frames) do
    if frame.kind == "Button" and frame.parent == mobList.scrollChild then
        rows[#rows + 1] = frame
    end
end
assert(#rows >= 11 and rows[1].label.text == "Oggleflint")
ForeverNPCAbilitiesDB.dungeonShowNpcPortraits = true
ForeverNPCAbilitiesDB.dungeonShowNpcLevels = true
addon.UpdateDungeonWindowNpcRows()
assert(rows[1].portrait.shown and rows[1].portrait.displayID == 11611)
assert(rows[1].level.text == "16" and rows[1].classification.texture == "Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
assert(rows[5].portrait.displayID == 11609 and rows[5].level.text == "13-15")
assert(rows[5].classification.atlas == "nameplates-icon-elite-gold")
playerLevel = 15
addon.UpdateDungeonWindowNpcRows()
assert(rows[1].level.textColor[1] == 1 and rows[1].level.textColor[2] == 1 and rows[1].level.textColor[3] == 0)
assert(rows[5].level.textColor[2] == 1 and rows[5].level.textColor[3] == 0)
playerLevel = 60
addon.UpdateDungeonWindowNpcRows()
assert(rows[5].level.textColor[1] == 0.5)
assert(not rows[2].portrait.shown and not rows[2].level.shown)
addon.InstanceNpcMetadata[11520] = {123, 9999, 9999, 3}
addon.UpdateDungeonWindowNpcRows()
assert(rows[2].level.text == "??" and rows[2].classification.shown and rows[2].level.textColor[2] == 0)
addon.InstanceNpcMetadata[11318][4] = 2
addon.UpdateDungeonWindowNpcRows()
assert(rows[5].classification.atlas == "nameplates-icon-elite-silver")
ForeverNPCAbilitiesDB.dungeonShowNpcPortraits = false
ForeverNPCAbilitiesDB.dungeonShowNpcLevels = false
addon.UpdateDungeonWindowNpcRows()
assert(not rows[1].portrait.shown and not rows[1].level.shown and not rows[1].classification.shown)
assert(tooltip.lines[1] == "Earthborer")
rows[1].scripts.OnEnter(rows[1])
assert(tooltip.lines[1] == "Oggleflint" and renders[#renders] == 11517)
scroll.scroll = 100
rows[1].scripts.OnLeave(rows[1])
assert(tooltip.lines[1] == "Earthborer" and scroll.scroll == 0)
rows[2].scripts.OnEnter(rows[2])
rows[2].scripts.OnClick(rows[2], "RightButton")
assert(rows[2].highlighted and tooltip.lines[1] == "Taragaman the Hungerer")
rows[1].scripts.OnEnter(rows[1])
assert(tooltip.lines[1] == "Oggleflint")
rows[1].scripts.OnLeave(rows[1])
assert(tooltip.lines[1] == "Taragaman the Hungerer")
mobList.scroll = 50
deadmines.setSelected(deadmines.value)
assert(mobList.scroll == 0 and rows[1].label.text == "Rhahk'Zor")
assert(tooltip.lines[1] == "Rhahk'Zor")
assert(instanceDropdown.text:find("Deadmines"))
placeholder.setSelected(placeholder.value)
assert(not rows[1].shown and mobList.scrollChild.height >= 44)
assert(tooltip.lines[1] == "No NPCs have been added for this instance yet.")

ForeverNPCAbilitiesDB.dungeonLayout = "LIST_COMBINED"
ForeverNPCAbilitiesDB.dungeonShowAbilitiesTooltipFrame = true
addon.UpdateDungeonWindowLayout()
runTimers()
assert(mobList.shown and not scroll.shown and not selector.shown)
ragefire.setSelected(ragefire.value)
local mobTooltip
for _, frame in ipairs(frames) do
    if frame.name == "ForeverNPCAbilitiesMobTooltip" then mobTooltip = frame end
end
rows[1].scripts.OnEnter(rows[1])
assert(mobTooltip.shown and mobTooltip.owner == rows[1] and mobTooltip.lines[1] == "Oggleflint")
assert(mobTooltip.NineSlice.alpha == 1 and tooltip.NineSlice.alpha == 0)
ForeverNPCAbilitiesDB.dungeonHideNpcName = true
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = true
addon.RefreshDungeonWindow()
assert(mobTooltip.lines[1] == "Ability" and lastHideKnownAbilitiesLine == true)
ForeverNPCAbilitiesDB.dungeonHideNpcName = false
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = false
rows[1].scripts.OnLeave(rows[1])
assert(not mobTooltip.shown)
ForeverNPCAbilitiesDB.dungeonHideNpcName = true
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = true
rows[7].scripts.OnEnter(rows[7])
assert(#mobTooltip.lines == 1 and mobTooltip.lines[1] == "No abilities are available for this NPC.")
assert(rows[1].label.text == "Oggleflint")
ForeverNPCAbilitiesDB.dungeonHideNpcName = false
ForeverNPCAbilitiesDB.dungeonHideKnownAbilitiesLine = false
rows[7].scripts.OnLeave(rows[7])
rows[2].scripts.OnEnter(rows[2])
addon.ToggleDungeonWindow()
assert(not mobTooltip.shown)
addon.ToggleDungeonWindow()
assert(not mobTooltip.shown)

ForeverNPCAbilitiesDB.dungeonLayout = "LIST_COMBINED"
addon.UpdateDungeonWindowLayout()
runTimers()
assert(mobList.shown and not scroll.shown and not selector.shown)
window.scripts.OnEnter(window)
assert(ForeverNPCAbilitiesMobListHint and ForeverNPCAbilitiesMobListHint.shown)
assert(ForeverNPCAbilitiesMobListHint.text == "Left-click: target | Right-click: show abilities")
assert(mobList.point and mobList.point[#mobList.point] == 28)
for _ = 1, 110 do runTimers() end
assert(not ForeverNPCAbilitiesMobListHint.shown)
assert(mobList.point and mobList.point[#mobList.point] == 8)
local collapsedHeight = mobList.scrollChild.height
rows[1].scripts.OnEnter(rows[1])
assert(not mobTooltip.shown)
rows[1].scripts.OnClick(rows[1], "RightButton")
runTimers()
local firstInline = rows[1].abilityTooltip
assert(firstInline and firstInline.shown and firstInline.lines[1] == "Oggleflint")
assert(mobList.point and mobList.point[#mobList.point] == 8)
rows[1].scripts.OnEnter(rows[1])
assert(not mobTooltip.shown)
assert(firstInline.name == "ForeverNPCAbilitiesDungeonListTooltip1" and firstInline.clamped == false)
assert(firstInline.owner == mobList.scrollChild and firstInline.point[5] == -44)
assert(rows[2].point[5] == -44 - firstInline:GetHeight() - 4)
assert(mobList.scrollChild.height == collapsedHeight + firstInline:GetHeight() + 4)
rows[2].scripts.OnClick(rows[2])
runTimers()
assert(firstInline.shown and rows[2].abilityTooltip.shown)
assert(rows[2].abilityTooltip.lines[1] == "Taragaman the Hungerer")
rows[1].scripts.OnClick(rows[1], "RightButton")
runTimers()
assert(not firstInline.shown and rows[2].abilityTooltip.shown and rows[2].point[5] == -44)
ForeverNPCAbilitiesDB.dungeonHideNpcName = true
addon.RefreshDungeonWindow()
runTimers()
assert(rows[2].abilityTooltip.lines[1] == "Ability")
ForeverNPCAbilitiesDB.dungeonHideNpcName = false
mobList.width = 200
mobList.scripts.OnSizeChanged(mobList, 200)
runTimers()
assert(rows[2].abilityTooltip.width == 192 and rows[2].abilityTooltip.lines[1] == "Taragaman the Hungerer")
rows[2].scripts.OnClick(rows[2], "RightButton")
runTimers()
assert(not rows[2].abilityTooltip.shown and mobList.scrollChild.height == collapsedHeight)
deadmines.setSelected(deadmines.value)
runTimers()
assert(not rows[2].abilityTooltip.shown and rows[1].label.text == "Rhahk'Zor")
rows[1].scripts.OnClick(rows[1], "RightButton")
runTimers()
assert(rows[1].abilityTooltip.shown and rows[1].abilityTooltip.lines[1] == "Rhahk'Zor")
ragefire.setSelected(ragefire.value)
runTimers()
assert(not rows[1].abilityTooltip.shown)

ForeverNPCAbilitiesDB.dungeonLayout = "CLASSIC"
addon.UpdateDungeonWindowLayout()
runTimers()
assert(selector.shown and scroll.shown and not mobList.shown)
assert(tooltip.lines[1] == "Oggleflint" and tooltip.NineSlice.alpha == 1)
ForeverNPCAbilitiesDB.dungeonShowAbilitiesTooltipFrame = false
addon.UpdateDungeonWindowAppearance()

frames = {}
UISpecialFrames = {}
ForeverNPCAbilitiesDB.dungeonWindowSize = {width = 210, height = 210}
ForeverNPCAbilitiesDB.dungeonBackgroundOpacity = 0
ForeverNPCAbilitiesDB.dungeonLayout = "LIST_COMBINED"
local restoredAddon = {L = addon.L, RenderNpcAbilities = addon.RenderNpcAbilities}
assert(loadfile("InstanceNpcDisplay.lua"))("ForeverNPCAbilities", restoredAddon)
assert(loadfile("DungeonWindow.lua"))("ForeverNPCAbilities", restoredAddon)
fireLogin()
runTimers()
local restoredWindow
for _, frame in ipairs(frames) do
    if frame.name == "ForeverNPCAbilitiesDungeonWindow" then
        restoredWindow = frame
        assert(frame:IsShown() and ForeverNPCAbilitiesDB.dungeonWindowOpen == true)
        assert(frame.width == 210 and frame.height == 210)
        assert(frame.clamped and frame.point[1] == "CENTER" and frame.point[2] == UIParent
            and frame.point[3] == "CENTER" and frame.point[4] == 240 and frame.point[5] == -130)
        assert(frame.Bg.alpha == 0 and frame.NineSlice.alpha == 0)
        assert(frame.ClosePanelButton.alpha == 0)
    elseif frame.kind == "ScrollFrame" then
        assert(frame.ScrollBar.alpha == 0)
        if frame.name == "ForeverNPCAbilitiesMobList" then assert(frame.shown) end
    elseif frame.name == "ForeverNPCAbilitiesDungeonTooltip" then
        assert(frame.NineSlice.alpha == 1)
    elseif frame.name == "ForeverNPCAbilitiesDungeonSelector" then
        assert(not frame.shown)
    end
end
assert(restoredWindow)
restoredWindow.ClosePanelButton.scripts.OnClick()
assert(not restoredWindow:IsShown() and ForeverNPCAbilitiesDB.dungeonWindowOpen == false)

frames = {}
local closedAddon = {L = addon.L, RenderNpcAbilities = addon.RenderNpcAbilities}
assert(loadfile("InstanceNpcDisplay.lua"))("ForeverNPCAbilities", closedAddon)
assert(loadfile("DungeonWindow.lua"))("ForeverNPCAbilities", closedAddon)
fireLogin()
for _, frame in ipairs(frames) do
    assert(frame.name ~= "ForeverNPCAbilitiesDungeonWindow")
end
assert(ForeverNPCAbilitiesDB.dungeonWindowOpen == false)

closedAddon.ToggleDungeonWindow()
runTimers()
assert(ForeverNPCAbilitiesDB.dungeonWindowOpen == true)
frames = {}
ForeverNPCAbilitiesDB.dungeonLayout = "CLASSIC"
local classicRestoredAddon = {L = addon.L, RenderNpcAbilities = addon.RenderNpcAbilities}
assert(loadfile("InstanceNpcDisplay.lua"))("ForeverNPCAbilities", classicRestoredAddon)
assert(loadfile("DungeonWindow.lua"))("ForeverNPCAbilities", classicRestoredAddon)
fireLogin()
runTimers()
local classicRestoredTooltip
for _, frame in ipairs(frames) do
    if frame.name == "ForeverNPCAbilitiesDungeonTooltip" then classicRestoredTooltip = frame end
end
assert(classicRestoredTooltip and classicRestoredTooltip.lines[1] == "Oggleflint")

frames = {}
ForeverNPCAbilitiesDB.dungeonWindowPosition = {x = 0 / 0, y = 10}
local invalidPositionAddon = {L = addon.L, RenderNpcAbilities = addon.RenderNpcAbilities}
assert(loadfile("InstanceNpcDisplay.lua"))("ForeverNPCAbilities", invalidPositionAddon)
assert(loadfile("DungeonWindow.lua"))("ForeverNPCAbilities", invalidPositionAddon)
invalidPositionAddon.ToggleDungeonWindow()
runTimers()
fireLogin()
for _, frame in ipairs(frames) do
    if frame.name == "ForeverNPCAbilitiesDungeonWindow" then
        assert(frame:IsShown() and ForeverNPCAbilitiesDB.dungeonWindowOpen == true)
        assert(frame.point[1] == "CENTER" and frame.point[2] == nil)
    end
end

SlashCmdList = {}
DEFAULT_CHAT_FRAME = {AddMessage = function() end}
assert(loadfile("Commands.lua"))("ForeverNPCAbilities", addon)
local optionsOpened = false
addon.OpenOptions = function()
    optionsOpened = true
    return true
end
SlashCmdList.FNA(" options ")
assert(optionsOpened)
SlashCmdList.FNA("dungeon")
assert(not window:IsShown() and ForeverNPCAbilitiesDB.dungeonWindowOpen == false)
SlashCmdList.FNA("dungeon")
assert(window:IsShown() and ForeverNPCAbilitiesDB.dungeonWindowOpen == true)

do
    local function reloadWindow(open)
        frames = {}
        ForeverNPCAbilitiesDB.dungeonWindowOpen = open
        local reloaded = {L = addon.L, RenderNpcAbilities = addon.RenderNpcAbilities}
        assert(loadfile("InstanceNpcDisplay.lua"))("ForeverNPCAbilities", reloaded)
        assert(loadfile("DungeonWindow.lua"))("ForeverNPCAbilities", reloaded)
        fireLogin()
        if not open then reloaded.ToggleDungeonWindow() end
        runTimers()
        local dropdown, mobList
        for _, frame in ipairs(frames) do
            if frame.name == "ForeverNPCAbilitiesInstanceDropdown" then dropdown = frame end
            if frame.name == "ForeverNPCAbilitiesMobList" then mobList = frame end
        end
        return reloaded, dropdown, mobList
    end

    ForeverNPCAbilitiesDB.dungeonLayout = "LIST_COMBINED"
    local first, dropdown = reloadWindow(false)
    local entry = dropdown.entries[5]
    assert(entry.value.name == "The Deadmines")
    entry.setSelected(entry.value)
    assert(ForeverNPCAbilitiesDB.dungeonSelectedInstance == "The Deadmines")
    first.ToggleDungeonWindow()

    local _, closedDropdown, closedList = reloadWindow(false)
    assert(closedDropdown.text == closedDropdown.entries[5].text)
    local foundDeadmines = false
    for _, frame in ipairs(frames) do
        if frame.parent == closedList.scrollChild and frame.npcIndex == 1 then
            foundDeadmines = frame.label.text == "Rhahk'Zor"
        end
    end
    assert(foundDeadmines)

    local _, openDropdown = reloadWindow(true)
    assert(openDropdown.text == openDropdown.entries[5].text)
    local raid = openDropdown.entries[38]
    raid.setSelected(raid.value)
    local _, raidDropdown = reloadWindow(true)
    assert(raidDropdown.text == raidDropdown.entries[38].text)
    ForeverNPCAbilitiesDB.dungeonSelectedInstance = "Missing instance"
    local _, fallbackDropdown = reloadWindow(true)
    assert(fallbackDropdown.text == fallbackDropdown.entries[1].text)
end

print("Dungeon window tests passed.")
