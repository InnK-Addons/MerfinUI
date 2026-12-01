local addonName, Private = ...
local L = Private.L
local E = unpack(ElvUI)

-- WindTools keeps a separate font table for almost every module (combat alerts,
-- game bar, objective tracker, extra items bar, inspect frame, skins, ...).
-- MerfinUI only needs to unify the font face, so every font-like table is
-- switched to the MerfinUI font. A font-like table is a table that has both a
-- string "name" and a string "style" field. Sizes, outlines, offsets and colors
-- are intentionally left untouched so the user can tune the rest by themselves.
local function ApplyProfileFont(db, font)
	if type(db) ~= 'table' then
		return
	end

	if type(db.name) == 'string' and type(db.style) == 'string' then
		db.name = font
		return
	end

	for _, value in pairs(db) do
		if type(value) == 'table' then
			ApplyProfileFont(value, font)
		end
	end
end

-- Safely assign a value to a nested key, but only if the key already exists.
-- This avoids creating half-initialized branches when a module is disabled.
local function SetNested(root, path, value)
	local node = root
	for i = 1, #path - 1 do
		node = node and node[path[i]]
		if type(node) ~= 'table' then
			return
		end
	end

	local key = path[#path]
	if node and node[key] ~= nil then
		node[key] = value
	end
end

function Private.ImportWindTools()
	if not IsAddOnLoaded('ElvUI_WindTools') then
		Private:Print(string.format(L['You need to enable %s.'], 'ElvUI_WindTools'))
		return
	end

	local font = Private.GetProfileFont()
	local texture = Private.GetProfileTexture()

	E.db.WT = E.db.WT or {}
	E.private.WT = E.private.WT or {}

	-- Fonts: every font-like table is switched to the MerfinUI font.
	ApplyProfileFont(E.db.WT, font)
	ApplyProfileFont(E.private.WT, font)

	-- Textures: only the bar / line textures are switched to the MerfinUI
	-- texture. The "WindTools Glow" widget skins are left untouched because a
	-- statusbar texture would render as a hard rectangle instead of a glow.
	SetNested(E.db.WT, { 'social', 'chatBar' }, 'tex', texture)
	SetNested(E.db.WT, { 'unitFrames', 'absorb', 'damageAbsorb' }, 'custom', texture)
	SetNested(E.db.WT, { 'unitFrames', 'absorb', 'healAbsorb' }, 'custom', texture)
	SetNested(E.db.WT, { 'unitFrames', 'absorb', 'healPrediction' }, 'custom', texture)
	SetNested(E.private.WT, { 'misc', 'lfgList', 'line' }, 'tex', texture)
	SetNested(E.private.WT, { 'quest', 'objectiveTracker', 'cosmeticBar' }, 'texture', texture)

	E:UpdateAll(true)

	Private:PluginInstallStepComplete('WindTools')
end
