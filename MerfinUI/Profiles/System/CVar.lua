local _, Private = ...
local SetCVar = SetCVar

local function SetupBASpammer()
	if not IsAddOnLoaded('BASpammer') then
		return
	end

	BASpammer:SetPoint('TOPLEFT', 'UIParent', 'TOPLEFT', 0, -15)
end

local function SetupBugSack()
	if not IsAddOnLoaded('BugSack') then
		return
	end
	BugSackDB = BugSackDB or {}
	BugSackDB['soundMedia'] = 'None'
end

local function SetupPallyPower()
	if not IsAddOnLoaded('PallyPower') then
		return
	end

	PallyPowerDB['profiles'] = PallyPowerDB['profiles'] or {}
	PallyPowerDB['profiles'][Private.MerfinProfileName] = {
		['auras'] = false,
		['cBuffNeedAll'] = {
			['b'] = 0.5,
			['t'] = 0.8,
			['g'] = 0.5,
			['r'] = 0.5,
		},
		['cBuffNeedSome'] = {
			['t'] = 0.8,
			['g'] = 0.5,
			['r'] = 0.5,
		},
		['rfbuff'] = false,
		['cBuffGood'] = {
			['b'] = 0.06,
			['t'] = 0.8,
			['g'] = 0.06,
			['r'] = 0.06,
		},
		['cBuffNeedSpecial'] = {
			['b'] = 0.5,
			['t'] = 0.8,
			['g'] = 0.5,
			['r'] = 0.5,
		},
		['disable'] = false,
	}

	PallyPowerDB['currentProfile'] = PallyPowerDB['currentProfile'] or {}
	PallyPowerDB['currentProfile'][Private.AceProfileName] = Private.MerfinProfileName

	--obj:SetPoint(point, relativeFrame, relativePoint, ofsx, ofsy)
	if Private.GetProfileResolution() == 'QUAD_HD' then
		PallyPowerFrame:SetPoint('RIGHT', 'UIParent', 'RIGHT', -211, 263)
	elseif Private.GetProfileResolution() == 'FULL_HD' then
		PallyPowerFrame:SetPoint('RIGHT', 'UIParent', 'RIGHT', -204, 209)
	end
end

local function SetupMerfinPlus()
	if not IsAddOnLoaded('MerfinPlus') then
		return
	end

	MerfinPlusSaved = MerfinPlusSaved or {}

	MerfinPlusSaved['profiles'] = MerfinPlusSaved['profiles'] or {}
	MerfinPlusSaved['profileKeys'] = MerfinPlusSaved['profileKeys'] or {}

	local profileName = 'MerfinUI (' .. Private.Version .. ')'

	MerfinPlusSaved['profiles'][profileName] = {
		['font1'] = Merfin.GetDefaultFont(),
		['font2'] = Merfin.GetDefaultFont(),
	}

	MerfinPlusSaved['profileKeys'][Private.AceProfileName] = profileName
end

function Private.Set_CVars()
	local CVars = {
		['autoLootDefault'] = 1,
		['cameraPivot'] = 1,
		['cameraSmoothStyle'] = 0,
		['cameraDistanceMax'] = 50,
		['cameraPitchMoveSpeed'] = 70,
		['cameraYawMoveSpeed'] = 160,
		['chatStyle'] = 'classic',
		['scriptErrors'] = 1,
		['showTutorials'] = 0,
		['showItemLevel'] = 1,
		['ShowAllSpellRanks'] = 0,
		['showNewbieTips'] = 0,
		['UnitNameNonCombatCreatureName'] = 0,
		['UnitNameFriendlyTotemName'] = 0,
		['UnitNameFriendlyGuardianName'] = 0,
		['UnitNameEnemyTotemName'] = 0,
		['UnitNameEnemyGuardianName'] = 0,
		['nameplateStyle'] = 6,
		['nameplateInfoDisplay'] = 0,
		['nameplateShowEnemies'] = 1,
		['nameplateShowFriends'] = 1,
		['nameplateShowFriendlyPets'] = 0,
		['nameplateShowFriendlyTotems'] = 0,
		['nameplateShowFriendlyGuardians'] = 0,
		['UnitNameNPC'] = 1,
		['UnitNameOwn'] = 0,
		['alwaysShowActionBars'] = 1,
		['ShowVKeyCastbar'] = 1,
	}

	for CVar, variable in pairs(CVars) do
		SetCVar(CVar, variable)
	end

	SetupBugSack()
	SetupPallyPower()
	SetupBASpammer()
	SetupMerfinPlus()

	Private:PluginInstallStepComplete('Account Settings')
end
