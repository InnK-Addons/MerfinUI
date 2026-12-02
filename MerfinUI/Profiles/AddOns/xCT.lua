local _, Private = ...
local L = Private.L

local blizzardCVars = {
	CombatDamage = 1,
	CombatLogPeriodicSpells = 1,
	PetMeleeDamage = 1,
	CombatHealing = 1,
	enableCombatText = 1,
	fctCombatState = 1,
	fctDodgeParryMiss = 1,
	fctDamageReduction = 1,
	fctFriendlyHealers = 1,
	fctLowManaHealth = 1,
	fctEnergyGains = 0,
	fctPeriodicEnergyGains = 0,
	fctReactives = 0,
	fctComboPoints = 0,
	fctAuras = 0,
	fctRepChanges = 0,
}

function Private.Import_xCT(layout)
	if layout == 'Blizzard' then
		for name, value in pairs(blizzardCVars) do
			SetCVar(name, value)
		end

		Private:PluginInstallStepComplete(L['Blizzard Combat Text'])

		return true
	end

	if not IsAddOnLoaded('xCT+') or type(xCTSavedDB) ~= 'table' then
		Private:Print(string.format(L['You need to enable %s.'], 'xCT+'))
		return
	end

	local mainFont = Private.GetProfileFont()
	local fullHD = Private.GetProfileResolution() == 'FULL_HD'
	local healer = layout == 'Healer'

	xCTSavedDB['profiles'] = xCTSavedDB['profiles'] or {}
	xCTSavedDB['profileKeys'] = xCTSavedDB['profileKeys'] or {}

	local profileName = 'MerfinUI (' .. layout .. ') (' .. Private.ScreenHeight .. ') v' .. Private.Version

	-- Only MerfinUI overrides: AceDB fills every missing key from xCT+ defaults on profile load.
	xCTSavedDB['profiles'][profileName] = {
		['frames'] = {
			['general'] = {
				['font'] = mainFont,
				['fontSize'] = fullHD and 14 or 16,
				['showInterrupts'] = false,
				['showDispells'] = false,
				['showPartyKills'] = false,
				['showBuffs'] = false,
				['showDebuffs'] = false,
				['showLowManaHealth'] = false,
				['showRepChanges'] = false,
				['showHonorGains'] = false,
				['Y'] = fullHD and 300 or 400,
			},
			['outgoing'] = {
				['insertText'] = 'top',
				['font'] = mainFont,
				['fontSize'] = fullHD and 14 or 16,
				['iconsSize'] = fullHD and 20 or 24,
				['enableOutHeal'] = healer,
				['enableHots'] = false,
				['Width'] = fullHD and 167 or 169,
				['Height'] = fullHD and 128 or 120,
				['X'] = fullHD and (healer and 587 or 299) or (healer and 868 or 340),
				['Y'] = fullHD and (healer and -448 or -361) or (healer and -473 or -427),
			},
			['critical'] = {
				['enabledFrame'] = false,
				['secondaryFrame'] = 2,
				['iconsSize'] = fullHD and 20 or 24,
			},
			['damage'] = {
				['enabledFrame'] = false,
				['font'] = mainFont,
				['fontSize'] = 15,
				['X'] = -412,
				['Y'] = -417,
			},
			['healing'] = {
				['enabledFrame'] = false,
				['font'] = mainFont,
				['fontSize'] = 13,
				['enableRealmNames'] = false,
				['X'] = -403,
				['Y'] = 213,
			},
			['class'] = {
				['enabledFrame'] = false,
			},
			['power'] = {
				['enabledFrame'] = false,
			},
			['procs'] = {
				['enabledFrame'] = false,
				['font'] = mainFont,
				['X'] = 8,
				['Y'] = 71,
			},
			['loot'] = {
				['enabledFrame'] = false,
				['font'] = mainFont,
				['X'] = 5,
				['Y'] = 226,
			},
		},
		['spells'] = {
			['mergeHealing'] = false,
			['mergeDontMergeCriticals'] = false,
			['mergeCriticalsByThemselves'] = true,
			['merge'] = {
				[980] = {
					['enabled'] = false,
					['class'] = 'WARLOCK',
				},
				[20153] = {
					['enabled'] = false,
					['class'] = 'WARLOCK',
				},
				[172] = {
					['enabled'] = false,
					['class'] = 'WARLOCK',
				},
				[348] = {
					['enabled'] = false,
					['class'] = 'WARLOCK',
				},
			},
		},
	}

	xCTSavedDB['profileKeys'][Private.AceProfileName] = profileName

	Private:PluginInstallStepComplete('xCT+')
	return true
end
