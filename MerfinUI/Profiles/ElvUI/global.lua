local _, Private = ...
local E = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

function Private.GlobalDB()
	local fullHD = Private.GetProfileResolution() == 'FULL_HD'
	local panelWidths = {
		CustomPanel_Left = fullHD and 396 or 471,
		CustomPanel_Right = fullHD and 230 or 250,
	}
	local panelPoints = {
		CustomPanel_Left = 3,
		CustomPanel_Right = 2,
	}

	E.global.general.UIScale = fullHD and 0.71111111111111 or 0.53333333333333

	E.global.unitframe.raidDebuffIndicator.otherFilter = 'Debuff Indicators'
	E.global.unitframe.raidDebuffIndicator.instanceFilter = 'Debuff Indicators'

	for name, width in pairs(panelWidths) do
		DT:BuildPanelFrame(name)

		local panel = E.global.datatexts.customPanels[name]
		panel.backdrop = true
		panel.border = true
		panel.fonts.enable = true
		panel.fonts.font = Private.GetProfileFont()
		panel.fonts.fontOutline = 'OUTLINE'
		panel.fonts.fontSize = fullHD and 13 or 14
		panel.frameLevel = 1
		panel.frameStrata = 'LOW'
		panel.growth = 'HORIZONTAL'
		panel.height = fullHD and 21 or 23
		panel.mouseover = false
		panel.name = name
		panel.numPoints = panelPoints[name] or 2
		panel.panelTransparency = true
		panel.textJustify = 'CENTER'
		panel.tooltipAnchor = 'ANCHOR_TOPLEFT'
		panel.tooltipXOffset = -17
		panel.tooltipYOffset = 4
		panel.visibility = ''
		panel.width = width
	end
	
	E.global.datatexts.settings.Gold.goldFormat = 'CONDENSED'
	E.global.general.fadeMapWhenMoving = false
end
