local addonName, Private = ...
local L = Private.L
local E = unpack(ElvUI)

-- Set the font face on a WindTools font table, if the table exists.
local function SetFontName(fontTable, name)
	if type(fontTable) == 'table' then
		fontTable.name = name
	end
end

-- Apply the MerfinUI font face to every WindTools font table and the MerfinUI
-- texture to the WindTools bar/line textures. All assignments are explicit:
-- no recursive table walking. Sizes, outlines, offsets and colors are left
-- untouched so the user can tune the rest by themselves.
function Private.ImportWindTools()
	if not IsAddOnLoaded('ElvUI_WindTools') then
		Private:Print(string.format(L['You need to enable %s.'], 'ElvUI_WindTools'))
		return
	end

	local font = Private.GetProfileFont()
	local texture = Private.GetProfileTexture()

	E.db.WT = E.db.WT or {}
	E.private.WT = E.private.WT or {}

	local WT = E.db.WT
	local PVT = E.private.WT

	-- ===== Profile DB: fonts =====

	-- Combat Alert
	SetFontName(WT.combat and WT.combat.combatAlert and WT.combat.combatAlert.font, font)

	-- Extra Items Bar
	if WT.item and WT.item.extraItemsBar then
		for i = 1, 5 do
			local bar = WT.item.extraItemsBar['bar' .. i]
			if bar then
				SetFontName(bar.countFont, font)
				SetFontName(bar.bindFont, font)
			end
		end
	end

	-- Inspect
	if WT.item and WT.item.inspect then
		local inspect = WT.item.inspect
		SetFontName(inspect.slotText, font)
		SetFontName(inspect.levelText, font)
		SetFontName(inspect.itemNameText, font)
		SetFontName(inspect.statistics and inspect.statistics.text, font)
	end

	-- Item Level flyout
	SetFontName(WT.item and WT.item.itemLevel and WT.item.itemLevel.flyout and WT.item.itemLevel.flyout.font, font)

	-- Chat Bar
	SetFontName(WT.social and WT.social.chatBar and WT.social.chatBar.font, font)

	-- Friend List
	if WT.social and WT.social.friendList then
		local friendList = WT.social.friendList
		SetFontName(friendList.nameFont, font)
		SetFontName(friendList.infoFont, font)
	end

	-- Quest Switch Buttons
	SetFontName(WT.quest and WT.quest.switchButtons and WT.quest.switchButtons.font, font)

	-- Game Bar
	if WT.misc and WT.misc.gameBar then
		local gameBar = WT.misc.gameBar
		SetFontName(gameBar.time and gameBar.time.font, font)
		SetFontName(gameBar.time and gameBar.time.systemInfoFont, font)
		SetFontName(gameBar.additionalText and gameBar.additionalText.font, font)
	end

	-- ===== Private DB: fonts =====

	-- Instance Difficulty
	SetFontName(PVT.maps and PVT.maps.instanceDifficulty and PVT.maps.instanceDifficulty.font, font)

	-- Objective Tracker
	if PVT.quest and PVT.quest.objectiveTracker then
		local tracker = PVT.quest.objectiveTracker
		SetFontName(tracker.header, font)
		SetFontName(tracker.title, font)
		SetFontName(tracker.info, font)
		SetFontName(tracker.menuTitle and tracker.menuTitle.font, font)
	end

	-- Skins
	if PVT.skins then
		local skins = PVT.skins
		SetFontName(skins.actionStatus, font)

		if skins.widgets then
			local widgets = skins.widgets
			SetFontName(widgets.button and widgets.button.text and widgets.button.text.font, font)
			SetFontName(widgets.tab and widgets.tab.text and widgets.tab.text.font, font)
			SetFontName(
				widgets.treeGroupButton and widgets.treeGroupButton.text and widgets.treeGroupButton.text.font,
				font
			)
		end

		if skins.lossOfControl then
			local loc = skins.lossOfControl
			SetFontName(loc.abilityName and loc.abilityName.font, font)
			SetFontName(loc.timeLeft and loc.timeLeft.font, font)
		end
	end

	-- ===== Textures =====

	-- Chat Bar
	if WT.social and WT.social.chatBar then
		WT.social.chatBar.tex = texture
	end

	-- Absorbs
	if WT.unitFrames and WT.unitFrames.absorb then
		local absorb = WT.unitFrames.absorb
		if absorb.damageAbsorb then
			absorb.damageAbsorb.custom = texture
		end
		if absorb.healAbsorb then
			absorb.healAbsorb.custom = texture
		end
		if absorb.healPrediction then
			absorb.healPrediction.custom = texture
		end
	end

	-- LFG List line
	if PVT.misc and PVT.misc.lfgList and PVT.misc.lfgList.line then
		PVT.misc.lfgList.line.tex = texture
	end

	-- Objective Tracker cosmetic bar
	if PVT.quest and PVT.quest.objectiveTracker and PVT.quest.objectiveTracker.cosmeticBar then
		PVT.quest.objectiveTracker.cosmeticBar.texture = texture
	end

	E:UpdateAll(true)

	Private:PluginInstallStepComplete('WindTools')
end
