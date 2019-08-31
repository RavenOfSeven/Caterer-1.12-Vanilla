if not Caterer then return end

local _G = _G
local type = _G.type
local pairs = _G.pairs
local print = _G.print
local tonumber = _G.tonumber
local fmod = _G.math.fmod
local find = _G.string.find
local match = _G.string.match
local upper = _G.string.upper
local lower = _G.string.lower
local format = _G.string.format
local getn = _G.table.getn
local tsort = _G.table.sort
local tinsert = _G.table.insert

local PlaySound = _G.PlaySound
local CreateFrame = _G.CreateFrame
local GetAddOnMetadata = _G.GetAddOnMetadata

local addon_name = 'Caterer'
local addon = Caterer
local L		= LibStub("AceLocale-3.0"):GetLocale(addon_name)
local BC	= LibStub("LibBabble-Class-3.0"):GetLookupTable()

local classes = {"Warrior", "Paladin", "Priest", "Shaman", "Druid", "Rogue", "Mage", "Warlock", "Hunter"}

StaticPopupDialogs["CATERER_CONFIRM_RESET_SETTINGS"] = { 
	text = L["Do you really want to reset the settings to their default values?"],
	button1 = OKAY,
	button2 = CANCEL,
	OnAccept = function()
		addon.config.default()
	end,
	OnCancel = function() end,
	timeout = 0,
	exclusive = 1,
	hideOnEscape = 1,
	whileDead = 1,
}

addon.config = CreateFrame('Frame', addon_name..'Config', UIParent)
local config = addon.config
config:Hide()
config:SetFrameStrata("HIGH")
config:EnableMouse(true)
config:SetPoint("CENTER", 0, 0)
config:SetWidth(433)
config:SetHeight(458)
config:SetBackdrop({
	bgFile = [[Interface\DialogFrame\UI-DialogBox-Background]], tile = true, tileSize = 32,
	edgeFile = [[Interface\DialogFrame\UI-DialogBox-Border]], edgeSize = 32,
	insets = {left = 11, right = 11, top = 12, bottom = 10},
})

config.header = config:CreateTexture(config:GetName().."Header", "ARTWORK")
config.header.text = config:CreateFontString(config:GetName().."HeaderText", "ARTWORK", "GameFontNormal")
config.header.text:SetPoint("TOP", 0, -2)
config.header.text:SetText(addon_name..' '..GetAddOnMetadata(addon_name, "version"))
config.header:SetTexture([[Interface\DialogFrame\UI-DialogBox-Header]])
config.header:SetPoint("TOP", 0, 12)
config.header:SetWidth(config.header.text:GetStringWidth()*2.8)
config.header:SetHeight(64)

config.cancel_btn = CreateFrame('Button', config:GetName()..'Cancel', config, 'UIPanelButtonTemplate')
config.cancel_btn:SetText(CANCEL)
config.cancel_btn:SetWidth(96)
config.cancel_btn:SetHeight(22)
config.cancel_btn:SetPoint('BOTTOMRIGHT', -16, 16)
config.cancel_btn:SetScript('OnClick', function()
	config.cancel()
	config:Hide()
end)

config.okay_btn = CreateFrame('Button', config:GetName()..'Okay', config, 'UIPanelButtonTemplate')
config.okay_btn:SetText(OKAY)
config.okay_btn:SetWidth(96)
config.okay_btn:SetHeight(22)
config.okay_btn:SetPoint('BOTTOMRIGHT', config.cancel_btn, 'BOTTOMLEFT', 0, 0)
config.okay_btn:SetScript('OnClick', function()
	config.okay()
	config:Hide()
end)

config.defaults_btn = CreateFrame('Button', config:GetName()..'Defaults', config, 'UIPanelButtonGrayTemplate')
config.defaults_btn:SetText(DEFAULTS)
config.defaults_btn:SetWidth(96)
config.defaults_btn:SetHeight(22)
config.defaults_btn:SetPoint('BOTTOMLEFT', 16, 16)
config.defaults_btn:SetScript('OnClick', function()
	StaticPopup_Show("CATERER_CONFIRM_RESET_SETTINGS")
end)

config.desc = config:CreateFontString(nil, 'ARTWORK', 'GameFontWhite')
config.desc:SetPoint('TOPLEFT', 16, -40)
config.desc:SetWidth(config:GetWidth() - 16*2)
config.desc:SetJustifyH("LEFT")
config.desc:SetText(GetAddOnMetadata(addon_name, 'Notes'))

config.container = CreateFrame('Frame', config:GetName()..'Container', config)
local container = config.container
container:SetPoint('TOPLEFT', config, 'TOPLEFT', 20, -100)
container:SetPoint('BOTTOMRIGHT', config, 'BOTTOMRIGHT', -20, 40)

container.TopLeft = container:CreateTexture(nil, 'BACKGROUND')
container.TopLeft:SetTexture([[Interface\Tooltips\UI-Tooltip-Border]])
container.TopLeft:SetWidth(16)
container.TopLeft:SetHeight(16)
container.TopLeft:SetPoint('TOPLEFT', 0, 0)
container.TopLeft:SetTexCoord(.5, .625, 0, 1)
container.BottomLeft = container:CreateTexture(nil, 'BACKGROUND')
container.BottomLeft:SetTexture([[Interface\Tooltips\UI-Tooltip-Border]])
container.BottomLeft:SetWidth(16)
container.BottomLeft:SetHeight(16)
container.BottomLeft:SetPoint('BOTTOMLEFT', 0, 0)
container.BottomLeft:SetTexCoord(.75, .875, 0, 1)
container.BottomRight = container:CreateTexture(nil, 'BACKGROUND')
container.BottomRight:SetTexture([[Interface\Tooltips\UI-Tooltip-Border]])
container.BottomRight:SetWidth(16)
container.BottomRight:SetHeight(16)
container.BottomRight:SetPoint('BOTTOMRIGHT', 0, 0)
container.BottomRight:SetTexCoord(.875, 1, 0, 1)
container.TopRight = container:CreateTexture(nil, 'BACKGROUND')
container.TopRight:SetTexture([[Interface\Tooltips\UI-Tooltip-Border]])
container.TopRight:SetWidth(16)
container.TopRight:SetHeight(16)
container.TopRight:SetPoint('TOPRIGHT', 0, 0)
container.TopRight:SetTexCoord(.625, .75, 0, 1)
container.Left = container:CreateTexture(nil, 'BACKGROUND')
container.Left:SetTexture([[Interface\Tooltips\UI-Tooltip-Border]])
container.Left:SetPoint('TOPLEFT', container.TopLeft, 'BOTTOMLEFT')
container.Left:SetPoint('BOTTOMRIGHT', container.BottomLeft, 'TOPRIGHT')
container.Left:SetTexCoord(0, .125, 0, 1)
container.Right = container:CreateTexture(nil, 'BACKGROUND')
container.Right:SetTexture([[Interface\Tooltips\UI-Tooltip-Border]])
container.Right:SetPoint('TOPLEFT', container.TopRight, 'BOTTOMLEFT')
container.Right:SetPoint('BOTTOMRIGHT', container.BottomRight, 'TOPRIGHT')
container.Right:SetTexCoord(.125, .25, 0, 1)
container.Bottom = container:CreateTexture(nil, 'BACKGROUND')
container.Bottom:SetTexture([[Interface\Tooltips\UI-Tooltip-Border]])
container.Bottom:SetPoint('BOTTOMLEFT', container.BottomLeft, 'BOTTOMRIGHT')
container.Bottom:SetPoint('BOTTOMRIGHT', container.BottomRight, 'BOTTOMLEFT')
container.Bottom:SetTexCoord(.8, .95, 0, 1)

container.tabs = {}
container.frames = {}

-- General tab
---------------------------------------------------
container.tabs[1] = CreateFrame('Button', container:GetName()..'Tab1', container, 'OptionsFrameTabButtonTemplate')
container.tabs[1]:SetPoint('BOTTOMLEFT', container, 'TOPLEFT', 6, -2)
container.tabs[1]:SetText(L["General"])
container.tabs[1]:SetID(1)
container.tabs[1]:SetScript('OnClick', function() container:Tab_OnClick() end)
container.tabs[1].spacer = {}
container.tabs[1].spacer[1] = container.tabs[1]:CreateTexture(nil, 'BACKGROUND')
container.tabs[1].spacer[1]:Hide()
container.tabs[1].spacer[1]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[1].spacer[1]:SetPoint('LEFT', container.TopLeft, 'RIGHT')
container.tabs[1].spacer[1]:SetPoint('BOTTOMRIGHT', container.tabs[1], 'BOTTOMLEFT', 11, -7)
container.tabs[1].spacer[2] = container.tabs[1]:CreateTexture(nil, 'BACKGROUND')
container.tabs[1].spacer[2]:Hide()
container.tabs[1].spacer[2]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[1].spacer[2]:SetPoint('BOTTOMLEFT', container.tabs[1], 'BOTTOMRIGHT', -10, -7)
container.tabs[1].spacer[2]:SetPoint('RIGHT', container.TopRight, 'LEFT')

container.frames[1] = CreateFrame('Frame', container:GetName()..'Frame1', container)
container.frames[1]:SetAllPoints()
local general_frame = container.frames[1]

general_frame.enabled = CreateFrame('CheckButton', general_frame:GetName()..'EnableCheckbox', general_frame, 'OptionsCheckButtonTemplate')
_G[general_frame.enabled:GetName()..'Text']:SetText(L["Enable addon"])
general_frame.enabled:SetWidth(26)
general_frame.enabled:SetHeight(26)
general_frame.enabled:SetPoint('TOPLEFT', 20, -20)
general_frame.enabled:SetScript('OnClick', function()
	general_frame.enabled.setFunc(this:GetChecked())
end)

general_frame.food_label = general_frame:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
general_frame.food_label:SetPoint('TOPLEFT', general_frame.enabled, 'BOTTOMLEFT', 0, -30)
general_frame.food_label:SetWidth(40)
general_frame.food_label:SetJustifyH("LEFT")
general_frame.food_label:SetText(L["Food"]..':')
general_frame.food = CreateFrame('Frame', general_frame:GetName()..'FoodDropdown', general_frame, 'UIDropDownMenuTemplate')
general_frame.food:SetPoint('LEFT', general_frame.food_label, 'RIGHT', -10, -2)
UIDropDownMenu_SetWidth(260, general_frame.food)
local function FoodDropdown_OnClick()
	UIDropDownMenu_SetSelectedValue(general_frame.food, this.value)
end
UIDropDownMenu_Initialize(general_frame.food, function()
	for k, v in pairs(addon.order.food) do
		local info = {}
		info.text = addon.dataTable.food[v]
		info.value = v
		info.func = FoodDropdown_OnClick
		UIDropDownMenu_AddButton(info)
	end
end)

general_frame.water_label = general_frame:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
general_frame.water_label:SetPoint('TOPLEFT', general_frame.food_label, 'BOTTOMLEFT', 0, -20)
general_frame.water_label:SetWidth(40)
general_frame.water_label:SetJustifyH("LEFT")
general_frame.water_label:SetText(L["Water"]..':')
general_frame.water = CreateFrame('Frame', general_frame:GetName()..'WaterDropdown', general_frame, 'UIDropDownMenuTemplate')
general_frame.water:SetPoint('LEFT', general_frame.water_label, 'RIGHT', -10, -2)
UIDropDownMenu_SetWidth(260, general_frame.water)
local function WaterDropdown_OnClick()
	UIDropDownMenu_SetSelectedValue(general_frame.water, this.value)
end
UIDropDownMenu_Initialize(general_frame.water, function()
	for k, v in pairs(addon.order.water) do
		local info = {}
		info.text = addon.dataTable.water[v]
		info.value = v
		info.func = WaterDropdown_OnClick
		UIDropDownMenu_AddButton(info)
	end
end)

general_frame.trades = {}
for i, trade in pairs(addon.order.trades) do
	general_frame.trades[trade] = CreateFrame('CheckButton', general_frame:GetName()..'Trades'..trade..'Checkbox', general_frame, 'OptionsCheckButtonTemplate')
	local text = format("Trade with %s", trade)
	_G[general_frame.trades[trade]:GetName()..'Text']:SetText(L[text])
	general_frame.trades[trade]:SetWidth(26)
	general_frame.trades[trade]:SetHeight(26)
	
	if i == 1 then
		general_frame.trades[trade]:SetPoint('TOPLEFT', general_frame.water_label, 'BOTTOMLEFT', 0, -20)
		else
		general_frame.trades[trade]:SetPoint('TOPLEFT', general_frame.trades[addon.order.trades[(i-1)]], 'BOTTOMLEFT', 0, -2)
	end
end

general_frame.requests = CreateFrame('CheckButton', general_frame:GetName()..'RequestsCheckbox', general_frame, 'OptionsCheckButtonTemplate')
_G[general_frame.requests:GetName()..'Text']:SetText(L["Whisper requests"])
general_frame.requests:SetWidth(26)
general_frame.requests:SetHeight(26)
general_frame.requests:SetPoint('TOPLEFT', general_frame.trades.other, 'BOTTOMLEFT', 0, -16)

-- Class filter tab
---------------------------------------------------
container.tabs[2] = CreateFrame('Button', container:GetName()..'Tab2', container, 'OptionsFrameTabButtonTemplate')
container.tabs[2]:SetPoint('LEFT', container.tabs[1], 'RIGHT', -10, 0)
container.tabs[2]:SetText(L["Class filter"])
container.tabs[2]:SetID(2)
container.tabs[2]:SetScript('OnClick', function() container:Tab_OnClick() end)
container.tabs[2].spacer = {}
container.tabs[2].spacer[1] = container.tabs[2]:CreateTexture(nil, 'BACKGROUND')
container.tabs[2].spacer[1]:Hide()
container.tabs[2].spacer[1]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[2].spacer[1]:SetPoint('LEFT', container.TopLeft, 'RIGHT')
container.tabs[2].spacer[1]:SetPoint('BOTTOMRIGHT', container.tabs[2], 'BOTTOMLEFT', 11, -7)
container.tabs[2].spacer[2] = container.tabs[2]:CreateTexture(nil, 'BACKGROUND')
container.tabs[2].spacer[2]:Hide()
container.tabs[2].spacer[2]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[2].spacer[2]:SetPoint('BOTTOMLEFT', container.tabs[2], 'BOTTOMRIGHT', -9, -7)
container.tabs[2].spacer[2]:SetPoint('RIGHT', container.TopRight, 'LEFT')

container.frames[2] = CreateFrame('Frame', container:GetName()..'Frame2', container)
container.frames[2]:Hide()
container.frames[2]:SetAllPoints()
local class_filter = container.frames[2]

class_filter.classes = {}
class_filter.classes[0] = {}
class_filter.classes[0].label = class_filter:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
class_filter.classes[0].label:SetText(L["Class"])
class_filter.classes[0].label:SetJustifyH("LEFT")
class_filter.classes[0].label:SetWidth(140)
class_filter.classes[0].label:SetPoint('TOPLEFT', 30, -20)

class_filter.classes[0].food = class_filter:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
class_filter.classes[0].food:SetText(L["Food"])
local width = class_filter.classes[0].food:GetStringWidth()
class_filter.classes[0].food:SetWidth(width >= 50 and width or 50)
class_filter.classes[0].food:SetPoint('LEFT', class_filter.classes[0].label, 'RIGHT', 0, 0)

class_filter.classes[0].water = class_filter:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
class_filter.classes[0].water:SetText(L["Water"])
local width = class_filter.classes[0].water:GetStringWidth()
class_filter.classes[0].water:SetWidth(width >= 50 and width or 50)
class_filter.classes[0].water:SetPoint('LEFT', class_filter.classes[0].food, 'RIGHT', 20, 0)

for i, v in pairs(classes) do
	local class_text = upper(v)
	class_filter.classes[i] = {}
	local class = class_filter.classes[i]
	class.label = class_filter:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
	class.label:SetWidth(140)
	class.label:SetJustifyH("LEFT")
	class.label:SetText(BC[v])
	local color = RAID_CLASS_COLORS[class_text]
	class.label:SetTextColor(color.r, color.g, color.b)
	if i == 1 then
		class.label:SetPoint('TOPLEFT', class_filter.classes[(i-1)].label, 'BOTTOMLEFT', 0, -14)
		else
		class.label:SetPoint('TOPLEFT', class_filter.classes[(i-1)].label, 'BOTTOMLEFT', 0, -18)
	end
	
	local offsetX, offsetY
	if i == 1 then offsetX, offsetY = 5, -2 else offsetX, offsetY = 0, 1.6 end
	
	class.food = CreateFrame('EditBox', class_filter:GetName()..class_text..'Food', class_filter, 'InputBoxTemplate')
	class.food:SetWidth(32)
	class.food:SetHeight(32)
	class.food:SetMaxLetters(3)
	class.food:SetNumeric(true)
	class.food:SetAutoFocus(false)
	class.food:SetPoint('TOP', class_filter.classes[(i-1)].food, 'BOTTOM', offsetX, offsetY)
	class.food:SetScript('OnEditFocusGained', function()
		this.prev = this:GetText()
		this:HighlightText()
	end)
	class.food:SetScript('OnEscapePressed', function()
		this:SetText(this.prev)
		this:ClearFocus()
	end)
	class.food:SetScript('OnEnterPressed', function()
		class_filter:CheckAndUpdateValues(class, 'food')
		this:ClearFocus()
	end)
	
	class.water = CreateFrame('EditBox', class_filter:GetName()..class_text..'Water', class_filter, 'InputBoxTemplate')
	class.water:SetWidth(32)
	class.water:SetHeight(32)
	class.water:SetMaxLetters(3)
	class.water:SetNumeric(true)
	class.water:SetAutoFocus(false)
	class.water:SetPoint('TOP', class_filter.classes[(i-1)].water, 'BOTTOM', offsetX, offsetY)
	class.water:SetScript('OnEditFocusGained', function()
		this.prev = this:GetText()
		this:HighlightText()
	end)
	class.water:SetScript('OnEscapePressed', function()
		this:SetText(this.prev)
		this:ClearFocus()
	end)
	class.water:SetScript('OnEnterPressed', function()
		class_filter:CheckAndUpdateValues(class, 'water')
		this:ClearFocus()
	end)
	if class_text == 'ROGUE' or class_text == 'WARRIOR' then class.water:Hide() end
end

-- ExceptionList tab
---------------------------------------------------
local EXCEPTIONLIST_TO_DISPLAY = 16
local EXCEPTIONLIST_BTN_HEIGHT = 16
local EXCEPTIONLIST_BTN_WIDTH = container:GetWidth() - 10 - 10

container.tabs[3] = CreateFrame('Button', container:GetName()..'Tab3', container, 'OptionsFrameTabButtonTemplate')
container.tabs[3]:SetPoint('LEFT', container.tabs[2], 'RIGHT', -10, 0)
container.tabs[3]:SetText(L["Exception list"])
container.tabs[3]:SetID(3)
container.tabs[3]:SetScript('OnClick', function() container:Tab_OnClick() end)
container.tabs[3].spacer = {}
container.tabs[3].spacer[1] = container.tabs[3]:CreateTexture(nil, 'BACKGROUND')
container.tabs[3].spacer[1]:Hide()
container.tabs[3].spacer[1]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[3].spacer[1]:SetPoint('LEFT', container.TopLeft, 'RIGHT')
container.tabs[3].spacer[1]:SetPoint('BOTTOMRIGHT', container.tabs[3], 'BOTTOMLEFT', 11, -7)
container.tabs[3].spacer[2] = container.tabs[3]:CreateTexture(nil, 'BACKGROUND')
container.tabs[3].spacer[2]:Hide()
container.tabs[3].spacer[2]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[3].spacer[2]:SetPoint('BOTTOMLEFT', container.tabs[3], 'BOTTOMRIGHT', -9, -7)
container.tabs[3].spacer[2]:SetPoint('RIGHT', container.TopRight, 'LEFT')

container.frames[3] = CreateFrame('Frame', container:GetName()..'Frame3', container)
container.frames[3]:Hide()
container.frames[3]:SetAllPoints()
local exception_frame = container.frames[3]

exception_frame.edit = CreateFrame('EditBox', exception_frame:GetName()..'Input', exception_frame, 'InputBoxTemplate')
exception_frame.edit:SetPoint('TOPLEFT', 16, -10)
exception_frame.edit:SetPoint('TOPRIGHT', -16, -10)
exception_frame.edit:SetHeight(21)
exception_frame.edit:SetText(L["<player name>"]..' '..L["<amount of food>"]..' '..L["<amount of water>"])
exception_frame.edit:SetFontObject('GameFontDisable')
exception_frame.edit:SetAutoFocus(false)
exception_frame.edit:SetScript('OnEnter', function()
	GameTooltip:SetOwner(this, 'ANCHOR_TOPLEFT')
	GameTooltip:SetText(L["To add the current target, instead of the name, you can write '%t'."], nil, nil, nil, nil, true)
end)
exception_frame.edit:SetScript('OnLeave', function()
	GameTooltip:Hide()
end)
exception_frame.edit:SetScript('OnEditFocusGained', function()
	if this:GetText() == L["<player name>"]..' '..L["<amount of food>"]..' '..L["<amount of water>"] then
		this:SetFontObject('GameFontWhite')
		this:SetText('')
	end
	this:HighlightText()
	this.focus = true
end)
exception_frame.edit:SetScript('OnEditFocusLost', function()
	if this:GetText() == '' then
		this:SetFontObject('GameFontDisable')
		this:SetText(L["<player name>"]..' '..L["<amount of food>"]..' '..L["<amount of water>"])
	end
	this.focus = false
end)
exception_frame.edit:SetScript('OnEnterPressed', function()
	local text = this:GetText()
	if text == '' then
		this:ClearFocus()
	else
		config:AddPlayer(text, 'exceptionList', exception_frame)
	end
end)

exception_frame.header_name = CreateFrame("Button", exception_frame:GetName()..'Header_name', exception_frame, "WhoFrameColumnHeaderTemplate")
exception_frame.header_name:SetText(L["Player name"])
exception_frame.header_name:SetPoint('TOPLEFT', exception_frame, 'TOPLEFT', 10, -32)
WhoFrameColumn_SetWidth(EXCEPTIONLIST_BTN_WIDTH*2/3-18-10, exception_frame.header_name)

exception_frame.header_food = CreateFrame("Button", exception_frame:GetName()..'Header_food', exception_frame, "WhoFrameColumnHeaderTemplate")
exception_frame.header_food:SetText(L['Food'])
exception_frame.header_food:SetPoint('LEFT', exception_frame.header_name, 'RIGHT', 0, 0)
WhoFrameColumn_SetWidth(EXCEPTIONLIST_BTN_WIDTH*1/6, exception_frame.header_food)

exception_frame.header_water = CreateFrame("Button", exception_frame:GetName()..'Header_water', exception_frame, "WhoFrameColumnHeaderTemplate")
exception_frame.header_water:SetText(L['Water'])
exception_frame.header_water:SetPoint('LEFT', exception_frame.header_food, 'RIGHT', 0, 0)
WhoFrameColumn_SetWidth(EXCEPTIONLIST_BTN_WIDTH*1/6, exception_frame.header_water)

exception_frame.btns = {}
local btns = exception_frame.btns
for i = 1, EXCEPTIONLIST_TO_DISPLAY do
	btns[i] = CreateFrame('Button', exception_frame:GetName()..'Button'..i, exception_frame)
	btns[i]:Hide()
	btns[i]:SetID(i)
	btns[i]:SetWidth(EXCEPTIONLIST_BTN_WIDTH)
	btns[i]:SetHeight(EXCEPTIONLIST_BTN_HEIGHT)
	btns[i]:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]])
	btns[i]:GetHighlightTexture():SetBlendMode('ADD')
	btns[i].name = btns[i]:CreateFontString(btns[i]:GetName()..'Text', 'BORDER', 'GameFontNormal')
	btns[i].name:SetWidth(exception_frame.header_name:GetWidth() - 10)
	btns[i].name:SetPoint('LEFT', 10, 0)
	btns[i].name:SetJustifyH('LEFT')
	btns[i].name:SetJustifyV('MIDDLE')
	btns[i].food = btns[i]:CreateFontString(btns[i]:GetName()..'Text', 'BORDER', 'GameFontNormal')
	btns[i].food:SetWidth(exception_frame.header_food:GetWidth())
	btns[i].food:SetPoint('LEFT', btns[i].name, 'RIGHT', 0, 0)
	btns[i].food:SetJustifyH('CENTER')
	btns[i].food:SetJustifyV('MIDDLE')
	btns[i].water = btns[i]:CreateFontString(btns[i]:GetName()..'Text', 'BORDER', 'GameFontNormal')
	btns[i].water:SetWidth(exception_frame.header_water:GetWidth())
	btns[i].water:SetPoint('LEFT', btns[i].food, 'RIGHT', 0, 0)
	btns[i].water:SetJustifyH('CENTER')
	btns[i].water:SetJustifyV('MIDDLE')
	
	if i == 1 then
		btns[i]:SetPoint('TOPLEFT', exception_frame.header_name, 'BOTTOMLEFT', 0, 0)
		else
		btns[i]:SetPoint('TOPLEFT', btns[(i-1)], 'BOTTOMLEFT', 0, 0)
	end
	btns[i]:SetScript('OnClick', function()
		PlaySound('igMainMenuOptionCheckBoxOn')
		exception_frame.edit:ClearFocus()
		if not exception_frame.selected or exception_frame.selected ~= this.name:GetText() then
			exception_frame.selected = this.name:GetText()
			else
			exception_frame.selected = nil
		end
		config:UpdateSelectedButton('exceptionList')
	end)
	
	btns[i].delete = CreateFrame('Button', btns[i]:GetName()..'DeleteButton', btns[i])
	btns[i].delete:SetID(i)
	btns[i].delete:SetWidth(18)
	btns[i].delete:SetHeight(18)
	btns[i].delete:SetPoint('RIGHT', -5, 0)
	btns[i].delete:SetNormalTexture([[Interface\AddOns\Caterer\textures\ReadyCheck-NotReady.blp]])
	btns[i].delete:SetHighlightTexture([[Interface\AddOns\Caterer\textures\ReadyCheck-NotReady.blp]])
	btns[i].delete:GetHighlightTexture():SetBlendMode('ADD')
	btns[i].delete.normalTexture = btns[i].delete:GetNormalTexture()
	btns[i].delete:SetAlpha(.5)
	btns[i].delete.normalTexture:SetDesaturated(1)
	btns[i].delete:SetScript('OnEnter', function()
		GameTooltip:SetOwner(this, 'ANCHOR_TOPLEFT')
		GameTooltip:SetText(DELETE)
		
		this:SetAlpha(1)
		this.normalTexture:SetDesaturated(0)
		
		local btn = this:GetParent()
		if exception_frame.selected ~= btn.name:GetText() then btn:LockHighlight() end
	end)
	btns[i].delete:SetScript('OnLeave', function()
		GameTooltip:Hide()
		
		this:SetAlpha(.5)
		this.normalTexture:SetDesaturated(1)
		
		local btn = this:GetParent()
		if exception_frame.selected ~= btn.name:GetText() then btn:UnlockHighlight() end
	end)
	btns[i].delete:SetScript('OnClick', function()
		local btn = this:GetParent()
		config:RemovePlayer(btn.data.name, 'exceptionList', exception_frame)
		
		if exception_frame.selected ~= btn.name:GetText() then btn:LockHighlight() end -- update highlight
	end)
end

exception_frame.scroll = CreateFrame('ScrollFrame', exception_frame:GetName()..'ScrollFrame', exception_frame, 'FauxScrollFrameTemplate')
exception_frame.scroll:SetPoint('TOPLEFT', btns[1], 0, 0)
exception_frame.scroll:SetPoint('BOTTOMRIGHT', btns[getn(btns)], -2, 0)
exception_frame.scroll:SetScript('OnShow', function()
	WhoFrameColumn_SetWidth(EXCEPTIONLIST_BTN_WIDTH*2/3-18-10-16, exception_frame.header_name)
	for i = 1, EXCEPTIONLIST_TO_DISPLAY do
		btns[i]:SetWidth(EXCEPTIONLIST_BTN_WIDTH - 16)
		btns[i].name:SetWidth(exception_frame.header_name:GetWidth() - 10)
	end
end)
exception_frame.scroll:SetScript('OnHide', function()
	WhoFrameColumn_SetWidth(EXCEPTIONLIST_BTN_WIDTH*2/3-18-10, exception_frame.header_name)
	for i = 1, EXCEPTIONLIST_TO_DISPLAY do
		btns[i]:SetWidth(EXCEPTIONLIST_BTN_WIDTH)
		btns[i].name:SetWidth(exception_frame.header_name:GetWidth() - 10)
	end
end)
exception_frame.scroll:SetScript('OnVerticalScroll', function()
	FauxScrollFrame_OnVerticalScroll(EXCEPTIONLIST_BTN_HEIGHT, exception_frame.ExceptionList_Update)
end)

-- Blacklist tab
---------------------------------------------------
local BLACKLIST_TO_DISPLAY = 17
local BLACKLIST_BTN_HEIGHT = 16
local BLACKLIST_BTN_WIDTH = container:GetWidth() - 10 - 10

container.tabs[4] = CreateFrame('Button', container:GetName()..'Tab4', container, 'OptionsFrameTabButtonTemplate')
container.tabs[4]:SetPoint('LEFT', container.tabs[3], 'RIGHT', -10, 0)
container.tabs[4]:SetText(L["Black list"])
container.tabs[4]:SetID(4)
container.tabs[4]:SetScript('OnClick', function() container:Tab_OnClick() end)
container.tabs[4].spacer = {}
container.tabs[4].spacer[1] = container.tabs[4]:CreateTexture(nil, 'BACKGROUND')
container.tabs[4].spacer[1]:Hide()
container.tabs[4].spacer[1]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[4].spacer[1]:SetPoint('LEFT', container.TopLeft, 'RIGHT')
container.tabs[4].spacer[1]:SetPoint('BOTTOMRIGHT', container.tabs[4], 'BOTTOMLEFT', 11, -7)
container.tabs[4].spacer[2] = container.tabs[4]:CreateTexture(nil, 'BACKGROUND')
container.tabs[4].spacer[2]:Hide()
container.tabs[4].spacer[2]:SetTexture([[Interface\AddOns\Caterer\textures\UI-OptionsFrame-Spacer]])
container.tabs[4].spacer[2]:SetPoint('BOTTOMLEFT', container.tabs[4], 'BOTTOMRIGHT', -9, -7)
container.tabs[4].spacer[2]:SetPoint('RIGHT', container.TopRight, 'LEFT')

container.frames[4] = CreateFrame('Frame', container:GetName()..'Frame4', container)
container.frames[4]:Hide()
container.frames[4]:SetAllPoints()
local blacklist_frame = container.frames[4]

blacklist_frame.edit = CreateFrame('EditBox', blacklist_frame:GetName()..'Input', blacklist_frame, 'InputBoxTemplate')
blacklist_frame.edit:SetPoint('TOPLEFT', 16, -10)
blacklist_frame.edit:SetPoint('TOPRIGHT', -16, -10)
blacklist_frame.edit:SetMaxLetters(12)
blacklist_frame.edit:SetHeight(21)
blacklist_frame.edit:SetText(L["<player name>"])
blacklist_frame.edit:SetFontObject('GameFontDisable')
blacklist_frame.edit:SetAutoFocus(false)
blacklist_frame.edit:SetScript('OnEnter', function()
	GameTooltip:SetOwner(this, 'ANCHOR_TOPLEFT')
	GameTooltip:SetText(L["To add the current target, instead of the name, you can write '%t'."], nil, nil, nil, nil, true)
end)
blacklist_frame.edit:SetScript('OnLeave', function()
	GameTooltip:Hide()
end)
blacklist_frame.edit:SetScript('OnEditFocusGained', function()
	if this:GetText() == L["<player name>"] then
		this:SetFontObject('GameFontWhite')
		this:SetText('')
	end
	this:HighlightText()
	this.focus = true
end)
blacklist_frame.edit:SetScript('OnEditFocusLost', function()
	if this:GetText() == '' then
		this:SetFontObject('GameFontDisable')
		this:SetText(L["<player name>"])
	end
	this.focus = false
end)
blacklist_frame.edit:SetScript('OnEnterPressed', function()
	local text = this:GetText()
	if text == '' then
		this:ClearFocus()
	else
		config:AddPlayer(text, 'blackList', blacklist_frame)
	end
end)


blacklist_frame.btns = {}
local btns = blacklist_frame.btns
for i = 1, BLACKLIST_TO_DISPLAY do
	btns[i] = CreateFrame('Button', blacklist_frame:GetName()..'Button'..i, blacklist_frame)
	btns[i]:Hide()
	btns[i]:SetID(i)
	btns[i]:SetWidth(BLACKLIST_BTN_WIDTH)
	btns[i]:SetHeight(BLACKLIST_BTN_HEIGHT)
	btns[i]:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]])
	btns[i]:GetHighlightTexture():SetBlendMode('ADD')
	btns[i].name = btns[i]:CreateFontString(btns[i]:GetName()..'Text', 'BORDER', 'GameFontNormal')
	btns[i].name:SetWidth(BLACKLIST_BTN_WIDTH - 18 - 5*2)
	btns[i].name:SetPoint('LEFT', 10, 0)
	btns[i].name:SetJustifyH('LEFT')
	btns[i].name:SetJustifyV('MIDDLE')
	
	if i == 1 then
		btns[i]:SetPoint('TOPLEFT', 10, -40)
		else
		btns[i]:SetPoint('TOPLEFT', btns[(i-1)], 'BOTTOMLEFT', 0, 0)
	end
	btns[i]:SetScript('OnClick', function()
		PlaySound('igMainMenuOptionCheckBoxOn')
		blacklist_frame.edit:ClearFocus()
		if not blacklist_frame.selected or blacklist_frame.selected ~= this.name:GetText() then
			blacklist_frame.selected = this.name:GetText()
			else
			blacklist_frame.selected = nil
		end
		config:UpdateSelectedButton('blackList')
	end)
	
	btns[i].delete = CreateFrame('Button', btns[i]:GetName()..'DeleteButton', btns[i])
	btns[i].delete:SetID(i)
	btns[i].delete:SetWidth(18)
	btns[i].delete:SetHeight(18)
	btns[i].delete:SetPoint('RIGHT', -5, 0)
	btns[i].delete:SetNormalTexture([[Interface\AddOns\Caterer\textures\ReadyCheck-NotReady.blp]])
	btns[i].delete:SetHighlightTexture([[Interface\AddOns\Caterer\textures\ReadyCheck-NotReady.blp]])
	btns[i].delete:GetHighlightTexture():SetBlendMode('ADD')
	btns[i].delete.normalTexture = btns[i].delete:GetNormalTexture()
	btns[i].delete:SetAlpha(.5)
	btns[i].delete.normalTexture:SetDesaturated(1)
	btns[i].delete:SetScript('OnEnter', function()
		GameTooltip:SetOwner(this, 'ANCHOR_TOPLEFT')
		GameTooltip:SetText(DELETE)
		
		this:SetAlpha(1)
		this.normalTexture:SetDesaturated(0)
		
		local btn = this:GetParent()
		if blacklist_frame.selected ~= btn.name:GetText() then btn:LockHighlight() end
	end)
	btns[i].delete:SetScript('OnLeave', function()
		GameTooltip:Hide()
		
		this:SetAlpha(.5)
		this.normalTexture:SetDesaturated(1)
		
		local btn = this:GetParent()
		if blacklist_frame.selected ~= btn.name:GetText() then btn:UnlockHighlight() end
	end)
	btns[i].delete:SetScript('OnClick', function()
		local btn = this:GetParent()
		config:RemovePlayer(btn.data.name, 'blackList', blacklist_frame)
		
		if blacklist_frame.selected ~= btn.name:GetText() then btn:LockHighlight() end -- update highlight
	end)
end

blacklist_frame.scroll = CreateFrame('ScrollFrame', blacklist_frame:GetName()..'ScrollFrame', blacklist_frame, 'FauxScrollFrameTemplate')
blacklist_frame.scroll:SetPoint('TOPLEFT', btns[1], 0, 0)
blacklist_frame.scroll:SetPoint('BOTTOMRIGHT', btns[getn(btns)], -2, 0)
blacklist_frame.scroll:SetScript('OnShow', function()
	for i = 1, BLACKLIST_TO_DISPLAY do
		btns[i]:SetWidth(BLACKLIST_BTN_WIDTH - 16)
		btns[i].name:SetWidth(BLACKLIST_BTN_WIDTH - 18 - 5*2 - 16)
	end
end)
blacklist_frame.scroll:SetScript('OnHide', function()
	for i = 1, BLACKLIST_TO_DISPLAY do
		btns[i]:SetWidth(BLACKLIST_BTN_WIDTH)
		btns[i].name:SetWidth(BLACKLIST_BTN_WIDTH - 18 - 5*2)
	end
end)
blacklist_frame.scroll:SetScript('OnVerticalScroll', function()
	FauxScrollFrame_OnVerticalScroll(BLACKLIST_BTN_HEIGHT, blacklist_frame.BlackList_Update)
end)

-- Functions
---------------------------------------------------
local function CopyTable(t)
	local r_t = {}
	for k, v in pairs(t) do
		if type(v) == 'table' then
			v = CopyTable(v)
		end
		r_t[k] = v
	end
	return r_t
end

local function GetIterateKeyTable(t)
	local r_t = {}
	for k, v in pairs(t) do tinsert(r_t, k) end
	return r_t
end

local function SortTable(t)
	tsort(t, function(a, b) return a < b end)
	return t
end

function container:Tab_OnClick()
	if self.selectedTab == this:GetID() then return end
	PlaySound('igCharacterInfoTab')
	local prev_tab = self.selectedTab
	PanelTemplates_Tab_OnClick(self) -- update selectedTab
	local cur_tab = self.selectedTab
	
	self.frames[prev_tab]:Hide()
	self.frames[cur_tab]:Show()
	
	self.tabs[prev_tab].spacer[1]:Hide()
	self.tabs[prev_tab].spacer[2]:Hide()
	self.tabs[cur_tab].spacer[1]:Show()
	self.tabs[cur_tab].spacer[2]:Show()
end

function config:Update_List(list, size_changed)
	if list == 'exceptionList' then
		exception_frame:ExceptionList_Update(size_changed)
		elseif list == 'blackList' then
		blacklist_frame:BlackList_Update(size_changed)
	end
end

function config:UpdateSelectedButton(list)
	local frame, max_btns
	if list == 'exceptionList' then
		frame = exception_frame
		max_btns = EXCEPTIONLIST_TO_DISPLAY
		elseif list == 'blackList' then
		frame = blacklist_frame
		max_btns = BLACKLIST_TO_DISPLAY
	end
	local btns = frame.btns
	
	for i=1, max_btns do
		if not btns[i].index then break end
		btns[i]:UnlockHighlight()
		if frame.selected and frame.selected == btns[i].name:GetText() then
			btns[i]:LockHighlight()
		end
	end
end

function class_filter:CheckAndUpdateValues(class, type)
	local food = tonumber(class.food:GetText())
	local water = tonumber(class.water:GetText())
	if not food or not water then
		this:SetText(this.prev)
		elseif fmod(food, 20) ~= 0 or fmod(water, 20) ~= 0 then
		this:SetText(this.prev)
		return print(L["The numbers must be a multiple of 20."])
		elseif food > 120 or water > 120 then
		-- if one of them is more than 120, then cannot be EQUALIZE!
		this:SetText(this.prev)
		return print(L["The total number of items should not exceed 120."])
		elseif food + water > 120 then
		-- EQUALIZE the values ​​so that the total is 120!
		if type == 'food' then
			class.water:SetText(120 - food)
			elseif type == 'water' then
			class.food:SetText(120 - water)
		end
	end
end

function exception_frame:ExceptionList_Update(size_changed)
	local list = config.exceptionList
	local iterate_list = GetIterateKeyTable(list)
	local sorted_list = SortTable(iterate_list)	
	local offset = FauxScrollFrame_GetOffset(exception_frame.scroll)
	local num_exceptions = getn(sorted_list)
	local btns = exception_frame.btns
	local index
	
	for i=1, EXCEPTIONLIST_TO_DISPLAY do
		index = i + offset
		if index > num_exceptions then
			btns[i]:Hide()
			else
			btns[i].index = index
			btns[i].data = {}
			btns[i].data.name = sorted_list[index]
			btns[i].data.food = list[btns[i].data.name].food
			btns[i].data.water = list[btns[i].data.name].water
			
			btns[i].name:SetText(addon:FirstToUpper(btns[i].data.name))
			btns[i].food:SetText(btns[i].data.food)
			btns[i].water:SetText(btns[i].data.water)
			
			btns[i]:Show()
		end
	end
	config:UpdateSelectedButton('exceptionList')
	
	if size_changed then
		FauxScrollFrame_Update(exception_frame.scroll, num_exceptions, EXCEPTIONLIST_TO_DISPLAY, EXCEPTIONLIST_BTN_HEIGHT)
	end
end

function blacklist_frame:BlackList_Update(size_changed)
	local list = config.blackList
	local iterate_list = GetIterateKeyTable(list)
	local sorted_list = SortTable(iterate_list)	
	local offset = FauxScrollFrame_GetOffset(blacklist_frame.scroll)
	local num_black = getn(sorted_list)
	local btns = blacklist_frame.btns
	local index
	
	for i=1, BLACKLIST_TO_DISPLAY do
		index = i + offset
		if index > num_black then
			btns[i]:Hide()
			else
			btns[i].index = index
			btns[i].data = {}
			btns[i].data.name = sorted_list[index]
			
			btns[i].name:SetText(addon:FirstToUpper(btns[i].data.name))
			
			btns[i]:Show()
		end
	end
	config:UpdateSelectedButton('blackList')
	
	if size_changed then
		FauxScrollFrame_Update(blacklist_frame.scroll, num_black, BLACKLIST_TO_DISPLAY, BLACKLIST_BTN_HEIGHT)
	end
end

function config:AddPlayer(str, list, frame)
	if list == 'exceptionList' then
		local name, food, water = match(str, '([^%s]+) (%d+) (%d+)$')
		if name == '%t' then name = UnitName('target') end
		food, water = tonumber(food), tonumber(water)
		
		if not (name and food and water) or fmod(food, 20) ~= 0 or fmod(water, 20) ~= 0 then
			return print(L["Expected string"]..': '..L["<player name>"]..' '..L["<amount of food>"]..' '..L["<amount of water>"]..'. '..L["Note"]..': '..L["The numbers must be a multiple of 20."])
			elseif food + water > 120 then
			return print(L["The total number of items should not exceed 120."])
			elseif food + water == 0 then
			return print(L["The quantity for both items can not be zero."]..' '..L["If you want to ignore this player, then add it to the blacklist."])
		end
		
		name = lower(name)
		local type
		if self[list][name] then
			type = '|cffDAA520'..L["edited"]..'|r'
			else
			type = '|cff00FF00'..L["added"]..'|r'
		end
		
		self[list][name] = {['food'] = food, ['water'] = water}
		print(format(L["Player <%s> was successfully %s."], '|cffbfffff'..addon:FirstToUpper(name)..'|r', type))
		elseif list == 'blackList' then
		local name = match(str, '([^%s]+)')
		if name == '%t' then name = UnitName('target') end
		
		if not name then
			return print(L["Expected string"]..': '..L["<player name>"])
		end
		
		name = lower(name)
		self[list][name] = true
		print(format(L["Player <%s> was successfully %s."], '|cffCD5C5C'..addon:FirstToUpper(name)..'|r', '|cff00FF00'..L["added"]..'|r'))
	end
	frame.edit:SetText('')
	frame.edit:ClearFocus()
	self:Update_List(list, true)
end

function config:RemovePlayer(name, list, frame)
	name = lower(name)
	
	self[list][name] = nil
	if frame.selected and lower(frame.selected) == name then
		frame.selected = nil
	end

	print(format(L["Player <%s> was successfully %s."], '|cffbfffff'..addon:FirstToUpper(name)..'|r', '|cffFF0000'..L["removed"]..'|r'))
	self:Update_List(list, true)
end

function general_frame.enabled.setFunc(state)
	if state == true or state == '1' or state == 1 then
		for i = 2, getn(container.tabs) do
			PanelTemplates_EnableTab(container, i)
		end
		_G[general_frame.food:GetName()..'Button']:Enable()
		general_frame.food_label:SetFontObject('GameFontNormal')
		_G[general_frame.water:GetName()..'Button']:Enable()
		general_frame.water_label:SetFontObject('GameFontNormal')
		for _, trade in pairs(addon.order.trades) do
			general_frame.trades[trade]:Enable()
			_G[general_frame.trades[trade]:GetName()..'Text']:SetFontObject('GameFontNormalSmall')
		end
		general_frame.requests:Enable()
		_G[general_frame.requests:GetName()..'Text']:SetFontObject('GameFontNormalSmall')
		
		else
		
		for i = 2, getn(container.tabs) do
			PanelTemplates_DisableTab(container, i)
		end
		_G[general_frame.food:GetName()..'Button']:Disable()
		general_frame.food_label:SetFontObject('GameFontDisable')
		_G[general_frame.water:GetName()..'Button']:Disable()
		general_frame.water_label:SetFontObject('GameFontDisable')
		for _, trade in pairs(addon.order.trades) do
			general_frame.trades[trade]:Disable()
			_G[general_frame.trades[trade]:GetName()..'Text']:SetFontObject('GameFontDisableSmall')
		end
		general_frame.requests:Disable()
		_G[general_frame.requests:GetName()..'Text']:SetFontObject('GameFontDisableSmall')
	end
end

function config:UpdateConfig()
	general_frame.enabled:SetChecked(CatererDB.enabled)
	UIDropDownMenu_SetSelectedValue(general_frame.food, CatererDB.tradeWhat.food)
	UIDropDownMenu_SetText(addon.dataTable.food[CatererDB.tradeWhat.food], general_frame.food)
	UIDropDownMenu_SetSelectedValue(general_frame.water, CatererDB.tradeWhat.water)
	UIDropDownMenu_SetText(addon.dataTable.water[CatererDB.tradeWhat.water], general_frame.water)
	general_frame.trades.friends:SetChecked(CatererDB.tradeFilter.friends)
	general_frame.trades.group:SetChecked(CatererDB.tradeFilter.group)
	general_frame.trades.guild:SetChecked(CatererDB.tradeFilter.guild)
	general_frame.trades.other:SetChecked(CatererDB.tradeFilter.other)
	general_frame.requests:SetChecked(CatererDB.whisperRequest)
	
	for i, class in pairs(classes) do
		class_filter.classes[i].food:SetText(CatererDB.tradeCount[upper(class)].food or '')
		class_filter.classes[i].water:SetText(CatererDB.tradeCount[upper(class)].water or '')
	end
	self.exceptionList = CopyTable(CatererDB.exceptionList)
	self:Update_List('exceptionList', true)
	self.blackList = CopyTable(CatererDB.blackList)
	self:Update_List('blackList', true)
end

function config:SetDefaultSettings()
	CatererDB = addon.defaults
	print(L["All settings are reset to default values."])
	self:UpdateConfig()
end

function config:SaveChanges()
	if general_frame.enabled:GetChecked() then
		CatererDB.enabled = true
		Caterer:OnEnable()
		else
		CatererDB.enabled = false
		Caterer:OnDisable()
	end
	CatererDB.tradeWhat.food = UIDropDownMenu_GetSelectedValue(general_frame.food)
	CatererDB.tradeWhat.water = UIDropDownMenu_GetSelectedValue(general_frame.water)
	CatererDB.tradeFilter.friends = general_frame.trades.friends:GetChecked()
	CatererDB.tradeFilter.group = general_frame.trades.group:GetChecked()
	CatererDB.tradeFilter.guild = general_frame.trades.guild:GetChecked()
	CatererDB.tradeFilter.other = general_frame.trades.other:GetChecked()
	CatererDB.whisperRequest = general_frame.requests:GetChecked()
	
	for i, class in pairs(classes) do
		CatererDB.tradeCount[upper(class)].food = tonumber(class_filter.classes[i].food:GetText())
		CatererDB.tradeCount[upper(class)].water = tonumber(class_filter.classes[i].water:GetText())
	end
	
	CatererDB.exceptionList = CopyTable(self.exceptionList)
	CatererDB.blackList = CopyTable(self.blackList)
end

function config:CancelChanges()
	self:UpdateConfig()
end

-- Hooks
---------------------------------------------------
local orig_SendWho = SendWho
function SendWho(str)
	if exception_frame.edit.focus or blacklist_frame.edit.focus then return end
	orig_SendWho(str)
end

hooksecurefunc("SetItemRef", function(link)
	if not find(link, 'player') then return end
	local frame
	if exception_frame.edit.focus and exception_frame.edit:GetText() == "" then
		frame = exception_frame
	elseif blacklist_frame.edit.focus and blacklist_frame.edit:GetText() == "" then
		frame = exception_frame
	else
		return
	end
	local name = match(link, '^player:(.-)$')
	frame.edit:Insert(name)
end)

-- OnLoad
---------------------------------------------------
PanelTemplates_SetNumTabs(container, getn(container.tabs))
PanelTemplates_SetTab(container, 1)
container.tabs[1].spacer[1]:Show()
container.tabs[1].spacer[2]:Show()

config.name = addon_name
config.default = function() config:SetDefaultSettings() end
config.okay = function() config:SaveChanges() end
config.cancel = function() config:CancelChanges() end

SLASH_CATERER1, SLASH_CATERER2 = '/cat', '/caterer'
function SlashCmdList.CATERER()
	config:Show()
end





function addon:Test(list)
	if list == 'exc' then
		for i = 1, 20 do
			config:AddPlayer('test_'..i..' 0 20', 'exceptionList', exception_frame)
		end
		else
		for i = 1, 20 do
			config:AddPlayer('test_'..i, 'blackList', blacklist_frame)
		end
	end
end



-- HARD FIX
---------------------------------------------------

-- Function to handle the update of manually calculated scrollframes.  Used mostly for listings with an indeterminate number of items
function _G.FauxScrollFrame_Update(frame, numItems, numToDisplay, valueStep, button, smallWidth, bigWidth, highlightFrame, smallHighlightWidth, bigHighlightWidth )
	-- If more than one screen full of skills then show the scrollbar
	local frameName = frame:GetName();
	local scrollBar = _G[ frameName.."ScrollBar" ];
	local showScrollBar;
	if ( numItems > numToDisplay ) then
		frame:Show();
		showScrollBar = 1;
		else
		scrollBar:SetValue(0);
		frame:Hide();
	end
	if ( frame:IsShown() ) then  -- BUG FIX: for correct work must be IsShown, NOT IsVisible!
		local scrollChildFrame = _G[ frameName.."ScrollChildFrame" ];
		local scrollUpButton = _G[ frameName.."ScrollBarScrollUpButton" ];
		local scrollDownButton = _G[ frameName.."ScrollBarScrollDownButton" ];
		local scrollFrameHeight = 0;
		local scrollChildHeight = 0;
		
		if ( numItems > 0 ) then
			scrollFrameHeight = (numItems - numToDisplay) * valueStep;
			scrollChildHeight = numItems * valueStep;
			if ( scrollFrameHeight < 0 ) then
				scrollFrameHeight = 0;
			end
			scrollChildFrame:Show();
			else
			scrollChildFrame:Hide();
		end
		scrollBar:SetMinMaxValues(0, scrollFrameHeight); 
		scrollBar:SetValueStep(valueStep);
		scrollChildFrame:SetHeight(scrollChildHeight);
		
		-- Arrow button handling
		if ( scrollBar:GetValue() == 0 ) then
			scrollUpButton:Disable();
			else
			scrollUpButton:Enable();
		end
		if ((scrollBar:GetValue() - scrollFrameHeight) == 0) then
			scrollDownButton:Disable();
			else
			scrollDownButton:Enable();
		end
		
		-- Shrink because scrollbar is shown
		if ( highlightFrame ) then
			highlightFrame:SetWidth(smallHighlightWidth);
		end
		if ( button ) then
			for i=1, numToDisplay do
				_G[button..i]:SetWidth(smallWidth);
			end
		end
		else
		-- Widen because scrollbar is hidden
		if ( highlightFrame ) then
			highlightFrame:SetWidth(bigHighlightWidth);
		end
		if ( button ) then
			for i=1, numToDisplay do
				_G[button..i]:SetWidth(bigWidth);
			end
		end
	end
	return showScrollBar;
end
