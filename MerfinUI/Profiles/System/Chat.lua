local _, Private = ...
local E = unpack(ElvUI)
local CH = E:GetModule('Chat')

local _G = _G
local ipairs = ipairs

local FCF_SetWindowName = FCF_SetWindowName
local FCF_OpenNewWindow = FCF_OpenNewWindow
local FCF_ResetChatWindows = FCF_ResetChatWindows
local FCFDock_SelectWindow = FCFDock_SelectWindow
local FCF_SetChatWindowFontSize = FCF_SetChatWindowFontSize

local ChatFrame_AddMessageGroup = ChatFrame_AddMessageGroup
local ChatFrame_RemoveAllMessageGroups = ChatFrame_RemoveAllMessageGroups

local tabs = {
	{ name = 'GNL', 'SYSTEM', 'CHANNEL', 'SAY', 'EMOTE', 'YELL', 'MONSTER_SAY', 'MONSTER_YELL', 'MONSTER_EMOTE', 'MONSTER_WHISPER', 'MONSTER_BOSS_EMOTE', 'MONSTER_BOSS_WHISPER', 'ERRORS', 'AFK', 'DND', 'IGNORED', 'BG_HORDE', 'BG_ALLIANCE', 'BG_NEUTRAL', 'ACHIEVEMENT' },
	{ name = 'CL' },
	{ name = 'LT', 'COMBAT_XP_GAIN', 'COMBAT_HONOR_GAIN', 'COMBAT_FACTION_CHANGE', 'SKILL', 'LOOT', 'MONEY' },
	{ name = 'GLD', 'GUILD', 'GUILD_ACHIEVEMENT', 'OFFICER' },
	{ name = 'GRP', 'PARTY', 'PARTY_LEADER', 'RAID', 'RAID_LEADER', 'RAID_WARNING', 'BATTLEGROUND', 'BATTLEGROUND_LEADER' },
	{ name = 'PM', 'WHISPER', 'BN_WHISPER', 'BN_CONVERSATION', 'BN_INLINE_TOAST_ALERT' },
}

function Private.SetupChat()
	-- Reset to default
	FCF_ResetChatWindows()

	-- Create new windows
	FCF_OpenNewWindow() -- id 3
	FCF_OpenNewWindow() -- id 4
	FCF_OpenNewWindow() -- id 5
	FCF_OpenNewWindow() -- id 6

	if E.private.chat.enable then
		CH:UpdateChatTabs()
	end

	for _, name in ipairs(_G.CHAT_FRAMES) do
		FCF_SetChatWindowFontSize(nil, _G[name], 15)
	end

	for id, tab in ipairs(tabs) do
		local frame = _G['ChatFrame' .. id]

		FCF_SetWindowName(frame, tab.name)
		ChatFrame_RemoveAllMessageGroups(frame)
		for _, group in ipairs(tab) do
			ChatFrame_AddMessageGroup(frame, group)
		end
	end

	local chatGroup = {"SAY", "EMOTE", "YELL", "WHISPER", "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING", "BATTLEGROUND", "BATTLEGROUND_LEADER", "GUILD", "OFFICER", "ACHIEVEMENT", "GUILD_ACHIEVEMENT"}
	for i = 1, MAX_WOW_CHAT_CHANNELS do
		tinsert(chatGroup, "CHANNEL"..i)
	end
	for _, v in ipairs(chatGroup) do
		ToggleChatColorNamesByClassGroup(true, v)
	end

	-- Jump back to General tab
	FCFDock_SelectWindow(_G.GENERAL_CHAT_DOCK, _G.ChatFrame1)

	Private:PluginInstallStepComplete('Chat Settings')
end
