local _, Private = ...
local E = unpack(ElvUI)

local plates = { 'FRIENDLY_PLAYER', 'FRIENDLY_NPC', 'ENEMY_PLAYER', 'ENEMY_NPC' }
local enemies = { ENEMY_PLAYER = true, ENEMY_NPC = true }

-- Base settings shared by every nameplate style.
local function ApplyNameplateBase()
	E.private.nameplates.enable = true
	E.db.nameplates.threat.useThreatColor = true
	E.db.nameplates.threat.badScale = 1
	E.db.nameplates.threat.goodScale = 1
	E.db.nameplates.nonTargetTransparency = 1
	E.db.nameplates.cooldown.fonts.enable = false
	E.db.nameplates.cooldown.fonts.font = Private.GetProfileFont()

	E.db.nameplates.statusbar = Private.GetProfileTexture()
	E.db.nameplates.useTargetScale = false
	E.db.nameplates.targetScale = 1
	E.db.nameplates.fadeIn = false
	E.db.nameplates.alwaysShowTargetHealth = false
	E.db.nameplates.clickThrough.friendly = true
	E.db.nameplates.loadDistance = 61

	E.db.nameplates.units.TARGET.glowStyle = 'style1'
	E.db.nameplates.units.TARGET.arrow = 'Arrow11'
	E.db.nameplates.units.TARGET.comboPoints.enable = false

	E.db.nameplates.plateSize.friendlyHeight = 18
	E.db.nameplates.plateSize.friendlyWidth = 155
	E.db.nameplates.plateSize.enemyWidth = 155
	E.db.nameplates.plateSize.enemyHeight = 18
end

local function SetAuras(auras, font, priority, layout)
	auras.enable = true
	auras.size = 18
	auras.perrow = 5
	auras.numrows = 1
	auras.attachTo = 'FRAME'
	auras.growthY = 'UP'
	auras.useSirusPosition = false
	auras.useSirusSize = false
	auras.cooldownOrientation = 'VERTICAL'
	auras.reverseCooldown = false
	auras.countFont = font
	auras.countFontOutline = 'OUTLINE'
	auras.countFontSize = 10
	auras.countXOffset = 0
	auras.durationFont = font
	auras.durationFontOutline = 'OUTLINE'
	auras.durationFontSize = 10
	auras.durationPosition = 'CENTER'
	auras.durationXOffset = 0
	auras.durationYOffset = 0
	auras.filters = {
		minDuration = 0,
		maxDuration = 0,
		priority = priority,
	}

	for key, value in pairs(layout) do
		auras[key] = value
	end
end

local function ApplyNameplateUnits(modern)
	local font = Private.GetProfileFont()

	for _, nameplateType in ipairs(plates) do
		local unit = E.db.nameplates.units[nameplateType]

		local health = unit.health
		health.text.font = font
		health.text.enable = true
		health.height = 18
		health.width = 155
		health.text.position = modern and 'CENTER' or 'BOTTOMRIGHT'
		health.text.xOffset = modern and 0 or -2
		health.text.yOffset = modern and 0 or 14
		health.text.fontSize = 9

		local castbar = unit.castbar
		castbar.iconSize = 15
		castbar.iconPosition = 'LEFT'
		castbar.height = 15
		castbar.width = 140
		castbar.fontSize = 9
		castbar.iconOffsetX = 1
		castbar.yOffset = -1
		castbar.xOffset = 7
		castbar.font = font
		castbar.textPosition = 'ONBAR'

		SetAuras(unit.buffs, font, 'Blacklist,Personal', {
			spacing = 1,
			anchorPoint = 'LEFT',
			growthX = 'LEFT',
			xOffset = -3,
			yOffset = 0,
			countPosition = 'BOTTOM',
			countYOffset = -5,
		})
		SetAuras(unit.debuffs, font, 'Blacklist,Personal,CCDebuffs', {
			spacing = 0,
			anchorPoint = 'TOP',
			growthX = 'RIGHT',
			xOffset = 0,
			yOffset = modern and 10 or 3,
			countPosition = 'TOP',
			countYOffset = 5,
		})
		SetAuras(unit.crowdcontrol, font, 'Blacklist,CCDebuffs', {
			spacing = 1,
			anchorPoint = 'RIGHT',
			growthX = 'RIGHT',
			xOffset = 3,
			yOffset = 0,
			countPosition = 'BOTTOM',
			countYOffset = -5,
		})

		local level = unit.level
		level.enable = false
		level.font = font

		if modern then
			level.position = 'BOTTOMLEFT'
			level.xOffset = 2
			level.yOffset = 14
			level.fontSize = 9
		end

		local name = unit.name
		name.position = modern and 'CENTER' or 'BOTTOMLEFT'
		name.xOffset = modern and 0 or 2
		name.yOffset = modern and 9 or 14
		name.fontSize = 9
		name.abbrev = true
		name.font = font

		local raidTargetIndicator = unit.raidTargetIndicator
		raidTargetIndicator.position = modern and 'RIGHT' or 'CENTER'
		raidTargetIndicator.size = modern and 18 or 30
		raidTargetIndicator.xOffset = modern and -10 or 0
		raidTargetIndicator.yOffset = modern and 10 or 0

		if enemies[nameplateType] then
			health.text.format = 'CURRENT_PERCENT'
			health.text.parent = 'Health'

			unit.customTexts.NPTarget = {
				enable = true,
				text_format = '[classcolor:target][target:abbrev]',
				font = font,
				size = 9,
				fontOutline = 'OUTLINE',
				attachTextTo = 'Health',
				position = modern and 'CENTER' or 'RIGHT',
				justifyH = modern and 'CENTER' or 'RIGHT',
				xOffset = 0,
				yOffset = -9,
				layer = 'OVERLAY',
			}
		else
			health.enable = false
		end
	end

	if modern then
		local eliteIcon = E.db.nameplates.units.ENEMY_NPC.eliteIcon
		eliteIcon.enable = false
		eliteIcon.position = 'RIGHT'
		eliteIcon.size = 15
		eliteIcon.xOffset = -2
		eliteIcon.yOffset = 0
	end
end

-- Applies the base settings and the currently selected nameplate style.
function Private.NameplatesDB()
	ApplyNameplateBase()
	ApplyNameplateUnits(Private.GetNameplateStyle() == 'Modern')

	E.db.nameplates.units['FRIENDLY_PLAYER'].name.useClassColor = true
	E.db.nameplates.units['ENEMY_PLAYER'].name.useClassColor = false
end

-- Applies the currently selected style without re-running the whole installer.
function Private.ApplyNameplateStyle()
	Private.NameplatesDB()

	E:UpdateAll(true)
end
