local E = unpack(ElvUI)
local EP = LibStub('LibElvUIPlugin-1.0')

local print = print
local ReloadUI = ReloadUI
local stformat = string.format
local CreateFrame = CreateFrame
local GameMenuButtonLogout = GameMenuButtonLogout
local GameMenuFrame = GameMenuFrame
local HideUIPanel = HideUIPanel
local InCombatLockdown = InCombatLockdown
local hooksecurefunc = hooksecurefunc
local addonName, Private = ...
local L = Private.L

local resolution = ({ GetScreenResolutions() })[GetCurrentResolution()] or '2560x1440'
local screenWidth, screenHeight = strsplit('x', resolution)
screenWidth, screenHeight = tonumber(screenWidth) or 2560, tonumber(screenHeight) or 1440

Private.Name = '|cff40c7ebMerfinUI|r'
Private.Version = GetAddOnMetadata(addonName, 'Version') or '0'
Private.Resolution = screenWidth >= 2530 and 'QUAD_HD' or 'FULL_HD'
Private.ScreenHeight = screenHeight
Private.Font = 'Merfin Font 1'
Private.Texture = 'Merfin Main Texture'
Private.AceProfileName = stformat('%s - %s', UnitName('player'), GetRealmName())
Private.MerfinProfileName = 'MerfinUI (' .. Private.ScreenHeight .. ') v' .. Private.Version

local MUI = E:NewModule(addonName, 'AceConsole-3.0')

function Private:Print(msg)
	print(stformat('%s: %s', Private.Name, msg))
end

E.PopupDialogs.MUI_RELOAD = {
	text = L['Reload required. Continue?'],
	button1 = ACCEPT,
	button2 = CANCEL,
	OnAccept = ReloadUI,
	whileDead = 1,
	hideOnEscape = 1,
}

function Private.OpenOptions()
	E:ToggleOptions('MUI')
end

local function ClickGameMenu()
	Private.OpenOptions()

	if not InCombatLockdown() then
		HideUIPanel(GameMenuFrame)
	end
end

local function PositionGameMenuButton()
	local point, relativeTo, relativePoint, xOfs, yOfs = GameMenuButtonLogout:GetPoint()
	if relativeTo ~= GameMenuFrame.ElvUI then
		return
	end

	local button = GameMenuFrame.MerfinUI
	button:ClearAllPoints()
	button:Point('TOP', relativeTo, 'BOTTOM', 0, -1)
	GameMenuButtonLogout:ClearAllPoints()
	GameMenuButtonLogout:SetPoint(point, button, relativePoint, xOfs, yOfs)
end

local function SetupGameMenuButton()
	if not E.private.MUI.general.profileSettings.gameMenu.show then
		return
	end

	local button = CreateFrame('Button', 'MerfinUI_GameMenuButton', GameMenuFrame, 'GameMenuButtonTemplate')
	button:SetText(Private.Name)
	button:SetSize(GameMenuButtonLogout:GetSize())
	button:SetScript('OnClick', ClickGameMenu)
	GameMenuFrame.MerfinUI = button

	hooksecurefunc(E, 'PositionGameMenuButton', PositionGameMenuButton)
end

function MUI:Toggles(msg)
	msg = strtrim(msg or ''):lower()

	if msg == '' or msg == 'install' then
		Private.QueueInstaller(Private.InstallerData)
	elseif msg == 'qinstall' then
		Private.QueueInstaller(Private.InstallerQuick)
	elseif msg == 'config' then
		Private.OpenOptions()
	end
end

function MUI:Initialize()
	E.private.MUI.general.profileSettings.media.font = nil
	E.global.MUI = nil

	Private.SetupInstallerFrame()

	if E.private.MUI.install_version == nil then
		Private.QueueInstaller(Private.InstallerData)
	end

	EP:RegisterPlugin(addonName, Private.OptionsTable)
	self:RegisterChatCommand('merfin', 'Toggles')
	self:RegisterChatCommand('merfinui', 'Toggles')
	self:RegisterChatCommand('mui', 'Toggles')
	SetupGameMenuButton()

	hooksecurefunc(StaticPopupDialogs.DELETE_GOOD_ITEM, 'OnShow', function(frame)
		if E.private.MUI.automatation.deleteFill then
			frame.editBox:SetText(DELETE_ITEM_CONFIRM_STRING)
		end
	end)

	local combatText = E.private.MUI.pendingCombatText
	E.private.MUI.pendingCombatText = nil
	if combatText and IsAddOnLoaded('xCT+') and Private.Import_xCT(combatText) then
		E:StaticPopup_Show('MUI_RELOAD')
	end
end

E:RegisterModule(addonName)