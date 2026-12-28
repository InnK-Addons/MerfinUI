local _, Private = ...
local E = unpack(ElvUI)
local LSM = E.Libs.LSM
local UF = E:GetModule('UnitFrames')
local themeUnits = { 'player', 'target', 'targettarget', 'focus', 'boss', 'arena', 'party', 'raid', 'raid40' }

-- @returns mouseover, showGrid bool
function Private.GetActionBarsSettings()
	local mouseover = E.private.MUI.general.profileSettings.actionbars.showMouseover
	local showGrid = E.private.MUI.general.profileSettings.actionbars.showGrid
	return mouseover, showGrid
end

-- @returns preferable resolution (default otherwise)
function Private.GetProfileResolution()
	local profileResolution = E.private.MUI.general.profileSettings.media.resolution
	return profileResolution or Private.Resolution
end

-- @returns main db font (default otherwise)
function Private.GetProfileFont()
	return Private.Font
end

-- @returns main db texture (default otherwise)
function Private.GetProfileTexture()
	local profileTexture = E.private.MUI.general.profileSettings.media.texture
	return profileTexture or Private.Texture
end

-- @returns currently selected nameplate style (default otherwise)
function Private.GetNameplateStyle()
	local profileStyle = E.private.MUI.general.profileSettings.nameplates.style
	return profileStyle or 'Classic'
end

-- @returns dark main color, dark backdrop color
function Private.GetDarkThemeColors()
	local color = E.private.MUI.general.layout.dark.color
	local backdropColor = E.private.MUI.general.layout.dark.backdrop
	local dead = E.private.MUI.general.layout.dark.dead
	return color, backdropColor, dead
end

-- @returns player cast bar isEnabled
function Private.GetPlayerCastBar()
	return E.private.MUI.general.profileSettings.CastBar.playerCastBar
end

-- @returns pet cast bar isEnabled
function Private.GetPetCastBar()
	return E.private.MUI.general.profileSettings.CastBar.petCastBar
end

-- @returns target cast bar isEnabled
function Private.GetTargetCastBar()
	return E.private.MUI.general.profileSettings.CastBar.targetCastBar
end

-- @returns focus cast bar isEnabled
function Private.GetFocusCastBar()
	return E.private.MUI.general.profileSettings.CastBar.focusCastBar
end

-- @returns player portrait isEnabled
function Private.GetPlayerPortrait()
	return E.private.MUI.general.profileSettings.Portrait.playerPortrait
end

-- @returns target portrait isEnabled
function Private.GetTargetPortrait()
	return E.private.MUI.general.profileSettings.Portrait.targetPortrait
end

-- @returns party pets isEnabled
function Private.GetPartyPets()
	return E.private.MUI.general.profileSettings.Pets.partyPets
end

-- @returns raid pets isEnabled
function Private.GetRaidPets()
	return E.private.MUI.general.profileSettings.Pets.raidPets
end

-- Apply unit frames settings from profileSettings to ElvUI DB and update frames.
function Private.UnitFramesSettings()
	local units = E.db.unitframe.units

	units.player.castbar.enable = Private.GetPlayerCastBar()
	units.pet.castbar.enable = Private.GetPetCastBar()
	units.target.castbar.enable = Private.GetTargetCastBar()
	units.focus.castbar.enable = Private.GetFocusCastBar()

	units.player.portrait.enable = Private.GetPlayerPortrait()
	units.player.portrait.overlay = true
	units.target.portrait.enable = Private.GetTargetPortrait()
	units.target.portrait.overlay = true

	units.party.petsGroup.enable = Private.GetPartyPets()
	units.raidpet.enable = Private.GetRaidPets()

	E:UpdateAll(true)
end

function Private.GetBlacklist(info)
	return E.private.MUI.general.profileSettings.blacklist[info]
end

-- @return path for media file
function Private.GetMediaPath(mediaType, key)
	local hashTable = LSM:HashTable(mediaType)
	if not hashTable then
		return ''
	end
	return hashTable[key]
end

local function SetActionBarsMouseover(mouseover)
	for i = 1, 10 do
		E.db.actionbar['bar' .. i].mouseover = mouseover
	end

	E.db.actionbar.barPet.mouseover = mouseover
	E.db.actionbar.microbar.mouseover = mouseover
	E.db.actionbar.stanceBar.mouseover = mouseover
	E.db.actionbar.totemBar.mouseover = mouseover
end

function Private.ActionBarsSettings()
	local mouseover, showGrid = Private.GetActionBarsSettings()

	SetActionBarsMouseover(mouseover)

	for i = 1, 10 do
		E.db.actionbar['bar' .. i].showGrid = showGrid
	end

	E:UpdateAll(true)
end

function Private.ActionBarsVisibility(isAlways)
	E.private.MUI.general.profileSettings.actionbars.showMouseover = not isAlways

	SetActionBarsMouseover(not isAlways)

	E:UpdateAll(true)
end

local function SetColor(target, color)
	target.r, target.g, target.b = color.r, color.g, color.b
end

function Private.ChangeTheme(theme)
	local dark = string.upper(theme or 'NORMAL') == 'DARK'
	local units, colors = E.db.unitframe.units, E.db.unitframe.colors

	for _, unit in pairs(units) do
		unit.colorOverride = dark and 'FORCE_OFF' or 'FORCE_ON'
	end

	colors.useDeadBackdrop = dark
	colors.transparentHealth = dark

	if dark then
		local color, backdropColor, dead = Private.GetDarkThemeColors()

		SetColor(colors.health, color)
		SetColor(colors.health_backdrop, backdropColor)
		SetColor(colors.health_backdrop_dead, dead)
	else
		SetColor(colors.health, { r = 0.1921568627451, g = 0.17254901960784, b = 0.17254901960784 })
		SetColor(colors.health_backdrop, { r = 0.27058823529412, g = 0.23137254901961, b = 0.23137254901961 })
		SetColor(colors.health_backdrop_dead, { r = 0.51764705882353, g = 0.46274509803922, b = 0.46274509803922 })
	end

	for _, unit in ipairs(themeUnits) do
		local name = units[unit].customTexts and units[unit].customTexts.UnitName
		if name then
			local abbrev = (unit == 'player' or unit == 'target') and 'long' or 'short'
			name.text_format = dark and ('[namecolor][name:abbrev:' .. abbrev .. ']') or ('[name:abbrev:' .. abbrev .. ']')
		end
	end

	if E:IsAddOnEnabled('Details') then
		Private.ImportDetails(dark and 'DARK' or 'NORMAL')
	end
	if E:IsAddOnEnabled('Cell') then
		Private.ApplyCellColorTheme(dark and 'DARK' or 'NORMAL')
	end

	UF:Update_AllFrames()
	Private:PluginInstallStepComplete((dark and 'Dark' or 'Normal') .. ' Theme')
end

function Private.SetDefaults()
	E.private.MUI.general.profileSettings.media.resolution = Private.Resolution
	E.private.MUI.general.profileSettings.media.texture = Private.Texture
	E.private.MUI.general.profileSettings.gameMenu.show = true
	E.private.MUI.general.profileSettings.actionbars.showMouseover = false
	E.private.MUI.general.profileSettings.actionbars.showGrid = false
	E.private.MUI.general.profileSettings.blacklist.movers = false
	E.private.MUI.general.profileSettings.blacklist.actionBars = false
	E.private.MUI.general.profileSettings.nameplates.style = 'Classic'
	Private.ActionBarsSettings()
end

function Private.SetCombatText(layout)
	local installed = select(6, GetAddOnInfo('xCT+')) ~= 'MISSING'

	E.private.MUI.pendingCombatText = nil

	if layout == 'Blizzard' then
		if installed then
			DisableAddOn('xCT+')
		end

		return Private.Import_xCT(layout)
	end

	if not installed then
		Private:Print(format(Private.L['%s is not installed.'], 'xCT+'))
		return
	end

	EnableAddOn('xCT+')

	if IsAddOnLoaded('xCT+') then
		return Private.Import_xCT(layout)
	end

	E.private.MUI.pendingCombatText = layout
	Private:Print(format(Private.L['%s will be set up after a reload.'], 'xCT+'))
	return true
end

function Private.SetActualVersion()
	E.private.MUI.install_version = Private.Version
	DEFAULT_CHAT_FRAME:AddMessage(format(Private.L['|cffffff00MerfinUI:|r profile version was changed to recent v%s'], Private.Version))
end

function Private.SetFontSize(default)
	return default
end
