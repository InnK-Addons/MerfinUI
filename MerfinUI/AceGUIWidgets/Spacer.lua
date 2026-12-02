local _, Private = ...
local E = unpack(ElvUI)

local CreateFrame = CreateFrame
local tonumber = tonumber
local tostring = tostring

local widgetType = 'MerfinUISpacer'
local widgetVersion = 1

local methods = {
	OnAcquire = function(self)
		self:SetWidth(1)
		self:SetText('0')
	end,

	SetText = function(self, height)
		self:SetHeight(tonumber(height) or 0)
	end,

	SetFontObject = function() end,
}

local function Constructor()
	local frame = CreateFrame('Frame')
	local widget = {
		frame = frame,
		type = widgetType,
	}

	for method, func in pairs(methods) do
		widget[method] = func
	end

	return E.Libs.AceGUI:RegisterAsWidget(widget)
end

function Private.RegisterSpacerWidget()
	E.Libs.AceGUI:RegisterWidgetType(widgetType, Constructor, widgetVersion)
end

function Private.AceGUISpacer(order, height)
	return {
		type = 'description',
		name = tostring(height or 0),
		order = order,
		width = 'full',
		dialogControl = widgetType,
	}
end
