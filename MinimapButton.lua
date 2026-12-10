local _, addon = ...
local L = addon.L

local iconPath = "Interface\\AddOns\\ForeverNPCAbilities\\icon.tga"
local defaultAngle = 220

local button

local function colorHint(text)
    return (text:gsub("^([^:]+:)", "|cff66ccff%1|r"))
end
local function getAngle()
    local angle = type(ForeverNPCAbilitiesDB) == "table" and ForeverNPCAbilitiesDB.minimapAngle
    return type(angle) == "number" and angle or defaultAngle
end

local function updatePosition()
    local radius = (Minimap:GetWidth() / 2) + 5
    local angle = math.rad(getAngle())
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function updateAngleFromCursor()
    local scale = Minimap:GetEffectiveScale()
    local cursorX, cursorY = GetCursorPosition()
    local centerX, centerY = Minimap:GetCenter()
    local angle = math.deg(math.atan2(cursorY / scale - centerY, cursorX / scale - centerX))
    if type(ForeverNPCAbilitiesDB) == "table" then
        ForeverNPCAbilitiesDB.minimapAngle = angle % 360
    end
    updatePosition()
end

local function openOptions()
    if Settings and type(Settings.OpenToCategory) == "function" and addon.OptionsCategory then
        local id = addon.OptionsCategory.GetID and addon.OptionsCategory:GetID() or addon.OptionsCategory
        Settings.OpenToCategory(id)
    elseif type(InterfaceOptionsFrame_OpenToCategory) == "function" and addon.OptionsPanel then
        InterfaceOptionsFrame_OpenToCategory(addon.OptionsPanel)
        InterfaceOptionsFrame_OpenToCategory(addon.OptionsPanel)
    end
end

local function createButton()
    button = CreateFrame("Button", "ForeverNPCAbilitiesMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetSize(20, 20)
    background:SetPoint("CENTER", 0, 1)
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(19, 19)
    icon:SetPoint("CENTER", 0, 1)
    icon:SetTexture(iconPath)
    if icon.AddMaskTexture and button.CreateMaskTexture then
        local mask = button:CreateMaskTexture()
        mask:SetAllPoints(icon)
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        icon:AddMaskTexture(mask)
    end

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    button:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then
            openOptions()
        else
            addon.ToggleDungeonWindow()
        end
    end)
    button:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", updateAngleFromCursor)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Forever NPC Abilities", 1, 0.82, 0)
        GameTooltip:AddLine(colorHint(L["LMB: Instance Abilities"]), 1, 1, 1)
        GameTooltip:AddLine(colorHint(L["RMB: Options"]), 1, 1, 1)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    updatePosition()
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    createButton()
end)
