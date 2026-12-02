local Private = select(2, ...)
local L = Private.L
local E = unpack(ElvUI)
local PI = E:GetModule('PluginInstaller')
local Version = Private.Version

local ReloadUI = ReloadUI
local format = string.format

local reopenOptions, pendingRaidFrames

function Private:PluginInstallStepComplete(plugin)
	PluginInstallStepComplete:Hide()
	PluginInstallStepComplete.message = format(L['%s installed.'], plugin)
	PluginInstallStepComplete:Show()
end

function Private:InstallComplete()
	E.private.MUI.install_version = Version

	ReloadUI()
end

local function SelectRaidFrames(frames, layout)
	pendingRaidFrames = Private.ImportRaidFrames(frames, layout, true) and frames or nil
end

local function CommitRaidFrames()
	if pendingRaidFrames then
		Private.ApplyRaidFrameAddOnSelection(pendingRaidFrames)
		pendingRaidFrames = nil
	end
end

function Private.SetupInstallerFrame()
	local frame = PluginInstallFrame

	frame:EnableMouse(true)
	frame:RegisterForDrag('LeftButton')
	frame:SetClampedToScreen(true)
	frame:SetScript('OnDragStart', frame.StartMoving)
	frame:SetScript('OnDragStop', frame.StopMovingOrSizing)

	PluginInstallCloseButton:HookScript('OnClick', function()
		CommitRaidFrames()

		if reopenOptions then
			reopenOptions = nil
			Private.OpenOptions()
		end
	end)

	hooksecurefunc(PI, 'SetPage', CommitRaidFrames)

	PluginInstallStepComplete:SetScript('OnShow', function(self)
		if not self.message then
			self:Hide()
			return
		end

		self.text:SetText(self.message)
		E:UIFrameFadeOut(self, 3.5, 1, 0)
		E:Delay(4, self.Hide, self)
		self.message = nil
	end)
end

function Private.QueueInstaller(installerData, reopen)
	reopenOptions = reopen

	if reopen then
		E.Libs.AceConfigDialog:Close('ElvUI')
	end

	PI:Queue(installerData)
end

local function SetOption(index, text, func, arg1, arg2)
	local button = PluginInstallFrame['Option' .. index]

	button:Show()
	button:SetScript('OnClick', function()
		if not E:AlertCombat() then
			func(arg1, arg2)
		end
	end)
	button:SetText(text)
end

Private.InstallerData = {

	Title = format('|cff4beb2c%s %s|r', Private.Name, L['Installation']),
	Name = Private.Name,
	tutorialImage = 'Interface\\AddOns\\MerfinUI\\Media\\Textures\\logo_wotlk1.blp',

	Pages = {
		[1] = function()
			PluginInstallFrame.SubTitle:SetFormattedText(
				L['Welcome to the installation for %s.'],
				Private.Name .. ' ' .. Version
			)
			PluginInstallFrame.Desc1:SetText(L['This installer contains profiles for various addons in MerfinUI.'])
			PluginInstallFrame.Desc2:SetText(
				L['Before starting the installation process, I highly recommend backing up your current WTF folder to preserve your existing settings, just in case.']
			)
			PluginInstallFrame.Desc3:SetText(
				L["Don't forget to click Finished in the final step. This will reload your UI and apply all the settings."]
			)
			SetOption(1, L['Skip Process'], Private.InstallComplete)
		end,

		[2] = function()
			PluginInstallFrame.SubTitle:SetText(L['Account Settings'])
			PluginInstallFrame.Desc1:SetText(
				L['The World of Warcraft game client stores all its configurations in console variables (CVars). These variables control various aspects of the game, including graphics, sound, and the user interface.']
			)
			PluginInstallFrame.Desc3:SetText(L['Importance: |cff4beb2cOptional|r'])
			SetOption(1, L['Load CVars'], Private.Set_CVars)
		end,

		[3] = function()
			PluginInstallFrame.SubTitle:SetText(L['Chat Settings'])
			PluginInstallFrame.Desc1:SetText(
				L['This will set up the chat windows to look like this:\n\nGNL - CL - LT - GLD - GRP - PM.']
			)
			PluginInstallFrame.Desc2:SetText(L['Importance: |cff4beb2cOptional|r'])
			SetOption(1, L['Setup Chat'], Private.SetupChat)
		end,

		[4] = function()
			PluginInstallFrame.SubTitle:SetText(L['Profiles (ElvUI)'])
			PluginInstallFrame.Desc1:SetText(
				L["Click the button below to apply the layout of your choice, depending on your role: DPS/Tank or Healer. Use Healer-H if you prefer horizontal party frames (similar to your raid frames). Choose Healer-V if you'd like your party frames to grow vertically. I personally prefer the vertical layout, but it's up to you!"]
			)
			PluginInstallFrame.Desc2:SetText(L['Importance: |cff4beb2cHigh|r'])
			SetOption(1, 'DPS/Tank', Private.ImportElvUI, 'DPS/Tank')
			SetOption(2, 'Healer-H', Private.ImportElvUI, 'Healer-H')
			SetOption(3, 'Healer-V', Private.ImportElvUI, 'Healer-V')
		end,

		[5] = function()
			PluginInstallFrame.SubTitle:SetText(L['Raid Frames'])
			PluginInstallFrame.Desc1:SetText(
				L['Cell is a standalone addon included in my AddOns pack. It is a powerful raid frame addon inspired by CompactRaid, Grid2, Aptechka, and VuhDo. With its user-friendly interface, Cell offers a smooth and intuitive experience.']
			)
			PluginInstallFrame.Desc2:SetText(L['Importance: |cff4beb2cHigh|r'])
			SetOption(1, 'Cell (DPS/Tank)', SelectRaidFrames, 'Cell', 'DPS/Tank')
			SetOption(2, 'Cell (Healer-H)', SelectRaidFrames, 'Cell', 'Healer-H')
			SetOption(3, 'Cell (Healer-V)', SelectRaidFrames, 'Cell', 'Healer-V')
			SetOption(4, L['ElvUI Frames'], SelectRaidFrames, 'ElvUI')
		end,

		[6] = function()
			PluginInstallFrame.SubTitle:SetText(L['Damage Meter'])
			PluginInstallFrame.Desc1:SetText(L['Click on the button to adjust settings.'])
			PluginInstallFrame.Desc3:SetText(L['Importance: |cff4beb2cHigh|r'])
			SetOption(1, L['Details'], Private.ImportDetails, 'DARK')
		end,

		[7] = function()
			PluginInstallFrame.SubTitle:SetText(L['Action Bar Settings'])
			PluginInstallFrame.Desc1:SetText(L['Click on the button to set action bars visibility.'])
			PluginInstallFrame.Desc3:SetText(L['Importance: |cff4beb2cOptional|r'])
			SetOption(1, L['Show Always'], Private.ActionBarsVisibility, true)
			SetOption(2, L['Show Mouseover'], Private.ActionBarsVisibility, false)
		end,

		[8] = function()
			PluginInstallFrame.SubTitle:SetText(L['Combat Text'])
			PluginInstallFrame.Desc1:SetText(
				L['Here you can choose how to display Combat Text (damage, healing numbers, etc.). If you prefer the normal numbers above the mobs, click on Blizzard. If you prefer damage numbers to be stacked in one place, use xCT — either xCT DPS/Tank or xCT Healer, depending on your spec.']
			)
			PluginInstallFrame.Desc2:SetText(L['Importance: |cff4beb2cHigh|r'])
			SetOption(1, 'Blizzard CText', Private.SetCombatText, 'Blizzard')
			SetOption(2, 'xCT+ DPS/Tank', Private.SetCombatText, 'DPS/Tank')
			SetOption(3, 'xCT+ Healer', Private.SetCombatText, 'Healer')
		end,

		[9] = function()
			PluginInstallFrame.SubTitle:SetText(L['Deadly Boss Mods'])
			PluginInstallFrame.Desc1:SetText(L['Click on the button to adjust settings.'])
			PluginInstallFrame.Desc2:SetText(L['Importance: |cff4beb2cHigh|r'])
			SetOption(1, 'DPS/Tank', Private.ImportDBM, 'DPS/Tank')
			SetOption(2, 'Healer', Private.ImportDBM, 'Healer')
		end,

		[10] = function()
			PluginInstallFrame.SubTitle:SetText(L['Color Theme'])
			PluginInstallFrame.Desc1:SetText(L['Click on the button to set color theme.'])
			PluginInstallFrame.Desc3:SetText(L['Importance: |cff4beb2cOptional|r'])
			SetOption(1, L['Dark Theme'], Private.ChangeTheme, 'Dark')
			SetOption(2, L['Class Theme'], Private.ChangeTheme, 'Normal')
		end,

		[11] = function()
			PluginInstallFrame.SubTitle:SetText('ElvUI WindTools')
			PluginInstallFrame.Desc1:SetText(
				L['Click on the button to apply the MerfinUI font and texture to all WindTools modules. Sizes, outlines and colors are left untouched.']
			)
			PluginInstallFrame.Desc3:SetText(L['Importance: |cff4beb2cOptional|r'])
			SetOption(1, L['WindTools'], Private.ImportWindTools)
		end,

		[12] = function()
			PluginInstallFrame.SubTitle:SetText(L['Installation Complete'])
			PluginInstallFrame.Desc1:SetText(L['You have completed the installation process.'])
			PluginInstallFrame.Desc2:SetText(
				L['You must click the button below to finalize the process and automatically reload your UI.']
			)
			SetOption(1, L['Finished'], Private.InstallComplete)
		end,
	},

	StepTitles = {
		[1] = L['Welcome'],
		[2] = L['Account Settings'],
		[3] = L['Chat Settings'],
		[4] = L['Profiles (ElvUI)'],
		[5] = L['Raid Frames'],
		[6] = L['Damage Meter'],
		[7] = L['Action Bar Settings'],
		[8] = L['Combat Text'],
		[9] = L['Deadly Boss Mods'],
		[10] = L['Color Theme'],
		[11] = 'WindTools',
		[12] = L['Installation Complete'],
	},

	StepTitlesColor = { 1, 1, 1 },
	StepTitlesColorSelected = { 0, 179 / 255, 1 },
	StepTitleWidth = 230,
	StepTitleButtonWidth = 210,
	StepTitleTextJustification = 'RIGHT',
}

local function QuickInstall(role, theme)
	local layout = role == 'Healer' and 'Healer-H' or role

	Private.Set_CVars()
	Private.SetupChat()
	Private.ImportElvUI(layout)
	Private.ImportWindTools()
	Private.SetCombatText(role)
	Private.ImportDBM(role)

	if E:IsAddOnEnabled('Cell') then
		Private.ImportRaidFrames('Cell', layout)
	else
		Private.ImportRaidFrames('ElvUI')
	end

	Private.ChangeTheme(theme)

	Private:InstallComplete()
end

Private.InstallerQuick = {

	Title = format('|cff4beb2c%s %s|r', Private.Name, L['Installation']),
	Name = Private.Name,
	tutorialImage = 'Interface\\AddOns\\MerfinUI\\Media\\Textures\\logo_wotlk1.blp',

	Pages = {
		[1] = function()
			PluginInstallFrame.SubTitle:SetFormattedText(
				L['Welcome to the Quick installation for %s.'],
				Private.Name .. ' ' .. Version
			)
			PluginInstallFrame.Desc1:SetText(
				L["This installer will quickly set up all addons and profiles (except for WeakAuras, as neither the full installer currently handles WeakAuras). With just one click, everything will be configured, followed by a reload at the end. If you're unsure, consider using the standard installer instead."]
			)
			SetOption(1, L['DPS/Tank'] .. ' ' .. L['Dark'], QuickInstall, 'DPS/Tank', 'Dark')
			SetOption(2, L['Healer'] .. ' ' .. L['Dark'], QuickInstall, 'Healer', 'Dark')
			SetOption(3, L['DPS/Tank'] .. ' ' .. L['Class'], QuickInstall, 'DPS/Tank', 'Normal')
			SetOption(4, L['Healer'] .. ' ' .. L['Class'], QuickInstall, 'Healer', 'Normal')
		end,
	},

	StepTitles = {
		[1] = L['Quick Install'],
	},

	StepTitlesColor = { 1, 1, 1 },
	StepTitlesColorSelected = { 0, 179 / 255, 1 },
	StepTitleWidth = 230,
	StepTitleButtonWidth = 210,
	StepTitleTextJustification = 'RIGHT',
}
