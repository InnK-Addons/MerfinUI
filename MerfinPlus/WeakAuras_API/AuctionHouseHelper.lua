local AH = _G.MerfinAuctionHelperTBC or {}
_G.MerfinAuctionHelperTBC = AH

AH.version = 1

local ITEM_STATE = "MerfinAuctionHouseHelper"
local SECTION_STATE = "MerfinAuctionHouseHelperSectionToggle"

local DEFAULT_BUTTON_OPTIONS = {
  borderColor = { 0.15, 0.65, 1, 1 },
  pressedBorderColor = { 0.05, 0.45, 1, 1 },
  borderSize = 2,
}

local function AddMessage(message)
  UIErrorsFrame:AddMessage(message, 1, 0.1, 0.1, 1)
end

local function CopyColor(color, fallback)
  if type(color) ~= "table" then
    color = fallback
  end

  return {
    color[1] or fallback[1] or 1,
    color[2] or fallback[2] or 1,
    color[3] or fallback[3] or 1,
    color[4] or fallback[4] or 1,
  }
end

local function CreateBorderTexture(parent)
  local texture = parent:CreateTexture(nil, "OVERLAY")
  texture:SetTexture("Interface\\Buttons\\WHITE8x8")
  return texture
end

local function UpdateBorder(env, state)
  local region = env and env.region
  if not region then
    return nil
  end

  if not state.border then
    local border = CreateFrame("Frame", nil, region)
    state.border = border
    border:EnableMouse(false)
    border.top = CreateBorderTexture(border)
    border.bottom = CreateBorderTexture(border)
    border.left = CreateBorderTexture(border)
    border.right = CreateBorderTexture(border)
    border:Hide()
  end

  local border = state.border
  local size = state.borderSize or DEFAULT_BUTTON_OPTIONS.borderSize

  border:SetParent(region)
  border:ClearAllPoints()
  border:SetAllPoints(region)
  border:SetFrameStrata(region:GetFrameStrata())
  border:SetFrameLevel(region:GetFrameLevel() + 11)

  border.top:ClearAllPoints()
  border.top:SetPoint("TOPLEFT", border, "TOPLEFT", 0, 0)
  border.top:SetPoint("TOPRIGHT", border, "TOPRIGHT", 0, 0)
  border.top:SetHeight(size)

  border.bottom:ClearAllPoints()
  border.bottom:SetPoint("BOTTOMLEFT", border, "BOTTOMLEFT", 0, 0)
  border.bottom:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", 0, 0)
  border.bottom:SetHeight(size)

  border.left:ClearAllPoints()
  border.left:SetPoint("TOPLEFT", border, "TOPLEFT", 0, -size)
  border.left:SetPoint("BOTTOMLEFT", border, "BOTTOMLEFT", 0, size)
  border.left:SetWidth(size)

  border.right:ClearAllPoints()
  border.right:SetPoint("TOPRIGHT", border, "TOPRIGHT", 0, -size)
  border.right:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", 0, size)
  border.right:SetWidth(size)

  return border
end

local function ApplyButtonVisual(env, state)
  if not state then
    return
  end

  local border = UpdateBorder(env, state)
  if not border then
    return
  end

  if state.hover or state.pressed then
    local color = state.pressed and state.pressedBorderColor or state.borderColor
    border.top:SetVertexColor(color[1], color[2], color[3], color[4])
    border.bottom:SetVertexColor(color[1], color[2], color[3], color[4])
    border.left:SetVertexColor(color[1], color[2], color[3], color[4])
    border.right:SetVertexColor(color[1], color[2], color[3], color[4])
    border:Show()
  else
    border:Hide()
  end
end

local function ApplyVisual(env, key)
  ApplyButtonVisual(env, env and env[key])
end

function Merfin.SetItemTooltip(tooltip, item)
  if not tooltip or not item then
    return false
  end

  if tooltip.SetItemByID and tooltip.SetItemByID ~= Merfin.GameTooltipSetItemByID then
    tooltip:SetItemByID(item)
    return true
  end

  local itemID = tonumber(item)

  if itemID then
    tooltip:SetHyperlink("item:" .. itemID)
  elseif type(item) == "string" then
    tooltip:SetHyperlink(item)
  else
    return false
  end

  return true
end

Merfin.GameTooltipSetItemByID = function(self, item)
  return Merfin.SetItemTooltip(self, item)
end

if not GameTooltip.SetItemByID then
  GameTooltip.SetItemByID = Merfin.GameTooltipSetItemByID
end

local function GetAuctionatorSearch()
  local api = Auctionator and Auctionator.API and Auctionator.API.v1
  return api and api.MultiSearchExact
end

local function HasSupportedAddon()
  return GetAuctionatorSearch() and true or false
end

local function IsAuctionOpen()
  return AuctionHouseFrame and AuctionHouseFrame:IsShown()
end

local function GetItemName(item, fallbackName)
  if not item then
    return fallbackName
  end

  local itemID = tonumber(item)

  if itemID then
    return GetItemInfo(itemID) or fallbackName
  end

  if type(item) == "string" then
    return GetItemInfo(item) or fallbackName or item
  end

  return fallbackName
end

local function SearchAuctionItem(item, fallbackName)
  if not IsAuctionOpen() then
    return false
  end

  local itemName = GetItemName(item, fallbackName)

  if not itemName then
    AddMessage("Item info is not loaded yet.")
    return false
  end

  local search = GetAuctionatorSearch()

  if not search then
    AddMessage("Auctionator is not loaded.")
    return false
  end

  return (pcall(search, "MerfinPlus", { itemName }))
end

local function GetButton(env, key)
  local state = env and env[key]
  local region = env and env.region
  if not state or not region then
    return nil
  end

  if state.button then
    return state.button
  end

  local isItem = key == ITEM_STATE
  local button = CreateFrame("Button", nil, region)
  state.button = button

  button:RegisterForClicks("LeftButtonUp")
  button:EnableMouse(true)

  button:SetScript("OnClick", function()
    if isItem then
      SearchAuctionItem(state.itemID, state.itemName)
    else
      Merfin.AuctionHouseHelperToggleSection(state.sectionType)
    end
  end)

  button:SetScript("OnEnter", function(self)
    state.hover = true
    ApplyVisual(env, key)

    if isItem then
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")

      Merfin.SetItemTooltip(GameTooltip, state.itemID)
      GameTooltip:Show()
    end
  end)

  button:SetScript("OnLeave", function()
    state.hover = false
    state.pressed = false
    ApplyVisual(env, key)

    if isItem then
      GameTooltip:Hide()
    end
  end)

  button:SetScript("OnMouseDown", function()
    state.pressed = true
    ApplyVisual(env, key)
  end)

  button:SetScript("OnMouseUp", function()
    state.pressed = false
    ApplyVisual(env, key)
  end)

  return button
end

local function InitState(env, key, options)
  local state = env[key] or {}
  env[key] = state

  state.hover = false
  state.pressed = false
  state.borderColor = CopyColor(options.borderColor, DEFAULT_BUTTON_OPTIONS.borderColor)
  state.pressedBorderColor = CopyColor(options.pressedBorderColor, DEFAULT_BUTTON_OPTIONS.pressedBorderColor)
  state.borderSize = options.borderSize or DEFAULT_BUTTON_OPTIONS.borderSize

  return state
end

local function ShowButton(env, key)
  local button = GetButton(env, key)
  if not button then
    return
  end

  local region = env.region

  button:SetParent(region)
  button:ClearAllPoints()
  button:SetAllPoints(region)
  button:SetFrameStrata(region:GetFrameStrata())
  button:SetFrameLevel(region:GetFrameLevel() + 10)
  button:Show()
  ApplyVisual(env, key)
end

local function HideButton(env, key)
  local state = env and env[key]
  if not state then
    return
  end

  if state.button then
    state.button:Hide()
    state.button:ClearAllPoints()
  end

  state.hover = false
  state.pressed = false
  ApplyVisual(env, key)

  if key == ITEM_STATE then
    GameTooltip:Hide()
  end
end

function Merfin.AuctionHouseHelperInit(env, options)
  if type(env) ~= "table" then
    return
  end

  if type(options) == "number" then
    options = { itemID = options }
  elseif type(options) ~= "table" then
    options = {}
  end

  local state = InitState(env, ITEM_STATE, options)

  state.itemID = options.itemID or options.itemId or env.itemID or env.itemId
  state.itemName = options.itemName or env.itemName

  if not state.itemID then
    AddMessage("Merfin AuctionHouseHelper: itemID is missing.")
  end

  ApplyVisual(env, ITEM_STATE)
end

function Merfin.AuctionHouseHelperShow(env)
  ShowButton(env, ITEM_STATE)
end

function Merfin.AuctionHouseHelperHide(env)
  HideButton(env, ITEM_STATE)
end

AH.IsAuctionOpen = IsAuctionOpen
AH.HasSupportedAddon = HasSupportedAddon
AH.SearchItem = SearchAuctionItem
AH.SetItemTooltip = Merfin.SetItemTooltip

Merfin.SearchAuctionItem = SearchAuctionItem

function AH.Attach(env, options)
  if type(env) ~= "table" or env.MerfinAuctionHelperAttached then
    return
  end

  env.MerfinAuctionHelperAttached = true

  if type(options) ~= "table" then
    options = {}
  end

  local itemID = options.itemID or options.itemId or env.itemID or env.itemId
  local itemName = options.itemName or env.itemName
  local oldHasSupportedAddon = env.HasSupportedAddon
  local oldSearchItem = env.SearchItem

  env.IsAuctionOpen = IsAuctionOpen

  env.HasSupportedAddon = function()
    if HasSupportedAddon() then
      return true
    end

    if oldHasSupportedAddon then
      return oldHasSupportedAddon()
    end

    return false
  end

  env.SearchItem = function()
    if SearchAuctionItem(itemID, itemName) then
      return true
    end

    if oldSearchItem then
      return oldSearchItem()
    end

    return false
  end

  if not itemID then
    return
  end

  Merfin.AuctionHouseHelperInit(env, {
    itemID = itemID,
    itemName = itemName,
    borderColor = options.borderColor,
    pressedBorderColor = options.pressedBorderColor,
    borderSize = options.borderSize,
  })

  env.ShowButton = function()
    Merfin.AuctionHouseHelperShow(env)
  end

  env.HideButton = function()
    Merfin.AuctionHouseHelperHide(env)
  end

  env.ShowButton()
end

function Merfin.AuctionHouseHelperToggleSection(sectionType)
  WeakAuras.ScanEvents("AUC_SECTION_TOGGLE", sectionType)
end

function Merfin.AuctionHouseHelperInitSectionToggle(env, options)
  if type(env) ~= "table" then
    return
  end

  if type(options) == "string" then
    options = { sectionType = options }
  elseif type(options) ~= "table" then
    options = {}
  end

  local state = InitState(env, SECTION_STATE, options)

  state.sectionType = options.sectionType or env.sectionType

  ApplyVisual(env, SECTION_STATE)
end

function Merfin.AuctionHouseHelperShowSectionToggle(env)
  ShowButton(env, SECTION_STATE)
end

function Merfin.AuctionHouseHelperHideSectionToggle(env)
  HideButton(env, SECTION_STATE)
end
