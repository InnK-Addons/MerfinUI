-- MerfinPlus Options & Media Registration
-- Comments in English as requested.

local _, MerfinPlus = ...

local AceDBOptions = LibStub("AceDBOptions-3.0")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")
local AceConfigRegistry = LibStub("AceConfigRegistry-3.0")
local AceConsole = LibStub("AceConsole-3.0")
local LSM = LibStub("LibSharedMedia-3.0")
local L = MerfinPlus.L

local ALIASES = {
  font = { "Merfin Font 1", "Merfin Font 2", "Merfin Raid Font", "Merfin Raid Font (Bold)" },
  statusbar = { "Merfin Status Bar 1", "Merfin Status Bar 2", "Merfin Raid Status Bar" },
}
local DB_PREFIX = { font = "font", statusbar = "bar" }
local ALIAS_LOCALES = LSM.LOCALE_BIT_western
  + LSM.LOCALE_BIT_ruRU
  + LSM.LOCALE_BIT_koKR
  + LSM.LOCALE_BIT_zhCN
  + LSM.LOCALE_BIT_zhTW

MerfinPlus.GetDefaultFont = function(type)
  return type == "bold" and "SFUIDisplayCondensed-Bold" or "SFUIDisplayCondensed-Semibold"
end

MerfinPlus.GetDefaultRaidFont = function(type)
  return type == "bold" and "PT Sans Narrow Bold" or "PT Sans Narrow"
end

Merfin.GetDefaultFont = MerfinPlus.GetDefaultFont
Merfin.GetDefaultRaidFont = MerfinPlus.GetDefaultRaidFont

MerfinPlus.defaults = {
  profile = {
    pullStartTime = 0,
    pullExpTime = 0,
    pullTotalTime = 0,
    pullSenderName = "Unknown",
    breakStartTime = 0,
    breakExpTime = 0,
    breakTotalTime = 0,
    breakSenderName = "Unknown",
    lfgStartTimer = 0,
    lfgExpTimer = 0,

    font1 = MerfinPlus.GetDefaultFont(),
    font2 = MerfinPlus.GetDefaultFont("bold"),
    font3 = MerfinPlus.GetDefaultRaidFont(),
    font4 = MerfinPlus.GetDefaultRaidFont("bold"),
    bar1 = "MerfinMainDark",
    bar2 = "MerfinMain",
    bar3 = "MerfinMainDark",
  },
}

-- Helper to access the active profile table safely
function MerfinPlus:GetDB()
  return (self.db and self.db.profile) or MerfinPlus.defaults.profile
end

-- Build and register all options (Blizzard panels + standalone window + slash commands)
function MerfinPlus:SetupOptions()
  local version = GetAddOnMetadata("MerfinPlus", "Version") or "?"

  -- ==== Media lists (LSM) ====
  local function GetMediaList(mediatype)
    local list = {}
    for name in pairs(LSM:HashTable(mediatype)) do
      list[name] = name
    end
    for _, alias in ipairs(ALIASES[mediatype]) do
      list[alias] = nil
    end
    return list
  end

  -- ==== UI reload popup ====
  StaticPopupDialogs["MERFINPLUS_RELOAD_UI"] = {
    text = L["A reload of the interface is required for this change to take effect.\n\nReload now?"],
    button1 = YES,
    button2 = NO,
    OnAccept = function()
      ReloadUI()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
  }

  -- ==== Root (Blizzard top-level) ====
  local mainOptions = {
    type = "group",
    name = "MerfinPlus v" .. version,
    args = {
      version = {
        type = "description",
        name = "|cff00ccff" .. L["Version:"] .. "|r" .. version,
        fontSize = "medium",
        order = 1,
      },
      author = {
        type = "description",
        name = L["Author: "] .. "Merfin",
        fontSize = "medium",
        order = 2,
      },
      spacer = { type = "description", name = " ", order = 3 },
      description = {
        type = "description",
        name = L["MerfinPlus provides custom fonts, textures, and utilities that enhance or support WeakAuras and other Merfin UI components."],
        fontSize = "large",
        order = 4,
      },
      spacer2 = { type = "description", name = " ", order = 5 },
    },
  }

  -- ==== Media ====
  local mediaOptions = {
    type = "group",
    name = L["Media"],
    args = {
      description = {
        type = "description",
        name = L["Change primary fonts and status bar textures used by Merfin features. A UI reload is required."],
        fontSize = "medium",
        order = 0,
      },
    },
  }

  local function AddMediaSelects(mediatype, desc, dialogControl, orderOffset)
    for i, alias in ipairs(ALIASES[mediatype]) do
      local key = DB_PREFIX[mediatype] .. i
      mediaOptions.args[key] = {
        type = "select",
        name = alias,
        desc = desc .. i,
        values = function()
          return GetMediaList(mediatype)
        end,
        get = function()
          return self.db.profile[key]
        end,
        set = function(_, v)
          self.db.profile[key] = v
          StaticPopup_Show("MERFINPLUS_RELOAD_UI")
        end,
        dialogControl = dialogControl,
        order = i + orderOffset,
      }
    end
  end

  AddMediaSelects("font", L["Select font for element "], "LSM30_Font", 1)
  AddMediaSelects("statusbar", L["Select status bar texture for element "], "LSM30_Statusbar", 10)

  -- ==== Profiles (AceDB) ====
  local profilesOptions = AceDBOptions:GetOptionsTable(self.db)
  profilesOptions.name = L["Profiles"] -- ensure the node has a name

  -- ==== Register Blizzard panels (left AddOns pane) ====
  AceConfigRegistry:RegisterOptionsTable("MerfinPlus", mainOptions)
  self.optionsFrame = AceConfigDialog:AddToBlizOptions("MerfinPlus", "MerfinPlus v" .. version)

  AceConfigRegistry:RegisterOptionsTable("MerfinPlus_Media", mediaOptions)
  AceConfigDialog:AddToBlizOptions("MerfinPlus_Media", L["Media"], "MerfinPlus v" .. version)

  AceConfigRegistry:RegisterOptionsTable("MerfinPlus_Profiles", profilesOptions)
  AceConfigDialog:AddToBlizOptions("MerfinPlus_Profiles", L["Profiles"], "MerfinPlus v" .. version)

  -- ==== Standalone window (own AceConfigDialog frame) ====
  mediaOptions.order = 10
  profilesOptions.order = 100

  -- IMPORTANT: include whole profilesOptions object, not just .args, to keep its handler intact.
  local standaloneOptions = {
    type = "group",
    name = "MerfinPlus v" .. version,
    childGroups = "tree",
    args = {
      media = mediaOptions,
      profiles = profilesOptions,
    },
  }

  AceConfigRegistry:RegisterOptionsTable("MerfinPlus_Standalone", standaloneOptions)
  AceConfigDialog:SetDefaultSize("MerfinPlus_Standalone", 700, 500)

  -- ==== Slash commands ====
  -- /merfinplus [media|profiles]
  local function HandleSlash(msg)
    MerfinPlus:ToggleStandalone(strlower(strmatch(msg, "%S+") or ""))
  end

  AceConsole:RegisterChatCommand("merfinplus", HandleSlash)
  AceConsole:RegisterChatCommand("mp", HandleSlash)
end

-- Toggle standalone and optionally preselect section/subtab
function MerfinPlus:ToggleStandalone(which)
  if AceConfigDialog.OpenFrames["MerfinPlus_Standalone"] then
    AceConfigDialog:Close("MerfinPlus_Standalone")
  else
    AceConfigDialog:Open("MerfinPlus_Standalone")
  end

  if which == "media" or which == "profiles" then
    AceConfigDialog:SelectGroup("MerfinPlus_Standalone", which)
  end
end

-- ==== Media registration ====
local function RegisterAliases(db, mediatype, registeredKey)
  for i, alias in ipairs(ALIASES[mediatype]) do
    local key = db[DB_PREFIX[mediatype] .. i]
    if not registeredKey or key == registeredKey then
      local path = LSM:Fetch(mediatype, key, true)
      if path then
        LSM:Register(mediatype, alias, path, ALIAS_LOCALES)
      end
    end
  end
end

-- Mirror current selection under alias names for other addons/WA to consume
function MerfinPlus:RegisterMediaAliases()
  local db = self.db.profile

  RegisterAliases(db, "font")
  RegisterAliases(db, "statusbar")

  LSM.RegisterCallback(self, "LibSharedMedia_Registered", function(_, mediatype, key)
    if ALIASES[mediatype] then
      RegisterAliases(db, mediatype, key)
    end
  end)
end
