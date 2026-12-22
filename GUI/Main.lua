local addonName, namespace = ...

local Main = {}
namespace.GUIMain = Main

-- Imported by Embeds/WeeklyKnowledge
local Constants = namespace.Constants
local UI = namespace.UI
local Utils = namespace.Utils

local Flags = namespace.Flags
local Settings = namespace.Settings
local Util = namespace.Util
local CharacterStore = namespace.CharacterStore
local ActiveRewards = namespace.ActiveRewards
local Tips = namespace.Tips

function Main:ToggleWindow()
	if not self.window then
		self:CreateWindow()
	end

	if self.window:IsVisible() then
		self.window:Hide()
	else
		CharacterStore.Get():CurrentPlayer():UpdateProgress()
		self.window:Show()
		self:Redraw()
	end
end

function Main:SetTooltipOwner(tooltip, owner)
	if GetScreenHeight() / self.window:GetScale() - self.window:GetTop() < 50 then
		tooltip:SetOwner(owner, "ANCHOR_BOTTOM")
	else
		tooltip:SetOwner(owner, "ANCHOR_TOP")
	end
end

function Main:AddVersionButton()
	WeeklyRewardsVersionButton:SetParent(self.window.titlebar)
	WeeklyRewardsVersionButton:SetPoint("LEFT", self.window.titlebar.title, "RIGHT", 5, -1)
	WeeklyRewardsVersionButton:Show()
end

function Main:AddCloseButton()
	self.window.titlebar.closeButton = CreateFrame("Button", "$parentCloseButton", self.window.titlebar)
	self.window.titlebar.closeButton:SetSize(Constants.TITLEBAR_HEIGHT, Constants.TITLEBAR_HEIGHT)
	self.window.titlebar.closeButton:SetPoint("RIGHT", self.window.titlebar, "RIGHT", 0, 0)
	self.window.titlebar.closeButton:SetScript("OnClick", function()
		self:ToggleWindow()
	end)
	self.window.titlebar.closeButton:SetScript("OnEnter", function()
		self.window.titlebar.closeButton.Icon:SetVertexColor(1, 1, 1, 1)
		Utils:SetBackgroundColor(self.window.titlebar.closeButton, 1, 0, 0, 0.2)
		self:SetTooltipOwner(GameTooltip, self.window.titlebar.closeButton)
		GameTooltip:SetText(CLOSE_CHAT_WINDOW, 1, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	self.window.titlebar.closeButton:SetScript("OnLeave", function()
		self.window.titlebar.closeButton.Icon:SetVertexColor(0.7, 0.7, 0.7, 1)
		Utils:SetBackgroundColor(self.window.titlebar.closeButton, 1, 1, 1, 0)
		GameTooltip:Hide()
	end)

	self.window.titlebar.closeButton.Icon = self.window.titlebar:CreateTexture("$parentIcon", "ARTWORK")
	self.window.titlebar.closeButton.Icon:SetPoint("CENTER", self.window.titlebar.closeButton, "CENTER")
	self.window.titlebar.closeButton.Icon:SetSize(16, 16)
	self.window.titlebar.closeButton.Icon:SetAtlas("uitools-icon-close")
	self.window.titlebar.closeButton.Icon:SetVertexColor(0.7, 0.7, 0.7, 1)
end

function Main:AddSettingsButton()
	self.window.titlebar.SettingsButton = CreateFrame("DropdownButton", "$parentSettingsButton", self.window.titlebar, "WeeklyRewardsSettingsButtonTemplate")
	self.window.titlebar.SettingsButton:SetPoint("RIGHT", self.window.titlebar.closeButton, "LEFT", 0, 0)
end

function Main:AddCharactersButton()
	self.window.titlebar.CharactersButton = CreateFrame("DropdownButton", "$parentCharactersButton", self.window.titlebar, "WeeklyRewardsCharactersButtonTemplate")
	self.window.titlebar.CharactersButton:SetPoint("RIGHT", self.window.titlebar.SettingsButton, "LEFT", 0, 0)
end

function Main:AddRewardsFilterButton()
	self.window.titlebar.ColumnsButton = CreateFrame("DropdownButton", "$parentColumnsButton", self.window.titlebar, "WeeklyRewardsTrackingButtonTemplate")
	self.window.titlebar.ColumnsButton:SetPoint("RIGHT", self.window.titlebar.CharactersButton, "LEFT", 0, 0)
end

function Main:AddAutomationButton()
	self.window.titlebar.AutomationButton = CreateFrame("DropdownButton", "$parentAutomationButton", self.window.titlebar, "WeeklyRewardsAutomationButtonTemplate")
	self.window.titlebar.AutomationButton:SetPoint("RIGHT", self.window.titlebar.ColumnsButton, "LEFT", 0, 0)
end

function Main:CreateWindow()
	local frameName = addonName .. "MainWindow"
	self.window = CreateFrame("Frame", frameName, UIParent)
	self.window:SetSize(500, 500)
	self.window:SetFrameStrata("MEDIUM")
	self.window:SetFrameLevel(8000)
	self.window:SetToplevel(true)
	self.window:SetClampedToScreen(true)
	self.window:SetMovable(true)
	if Settings:GetOption("windowPosition") then
		local pos = Settings:Get("windowPosition")
		self.window:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
	else
		self.window:SetPoint("CENTER")
	end

	self.window:SetUserPlaced(true)
	self.window:EnableMouse(true)
	self.window:Hide()
	local backgroundColor = Settings:Get("windowBackgroundColor")
	Utils:SetBackgroundColor(self.window, backgroundColor.r, backgroundColor.g, backgroundColor.b, backgroundColor.a)

	self.window.border = CreateFrame("Frame", "$parentBorder", self.window, "BackdropTemplate")
	self.window.border:SetPoint("TOPLEFT", self.window, "TOPLEFT", -3, 3)
	self.window.border:SetPoint("BOTTOMRIGHT", self.window, "BOTTOMRIGHT", 3, -3)
	self.window.border:SetBackdrop({
		edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
		edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	self.window.border:SetBackdropBorderColor(0, 0, 0, 0.5)
	self.window.border:Show()

	self.window.titlebar = CreateFrame("Frame", "$parentTitle", self.window)
	self.window.titlebar:SetPoint("TOPLEFT", self.window, "TOPLEFT")
	self.window.titlebar:SetPoint("TOPRIGHT", self.window, "TOPRIGHT")
	self.window.titlebar:SetHeight(Constants.TITLEBAR_HEIGHT)
	self.window.titlebar:RegisterForDrag("LeftButton")
	self.window.titlebar:EnableMouse(true)
	self.window.titlebar:SetScript("OnDragStart", function()
		if Settings:GetOption("windowPosition") then
			PlaySound(SOUNDKIT.UI_GARRISON_ARCHITECT_TABLE_BUILDING_PLACEMENT_ERROR)
			return
		end
		self.window:StartMoving()
	end)
	self.window.titlebar:SetScript("OnDragStop", function()
		self.window:StopMovingOrSizing()
	end)
	Utils:SetBackgroundColor(self.window.titlebar, 0, 0, 0, 0.5)

	self.window.titlebar.icon = self.window.titlebar:CreateTexture("$parentIcon", "ARTWORK")
	self.window.titlebar.icon:SetPoint("LEFT", self.window.titlebar, "LEFT", 6, 0)
	self.window.titlebar.icon:SetSize(20, 20)
	self.window.titlebar.icon:SetTexture("Interface/AddOns/WeeklyRewards/Media/Icon.blp")

	self.window.titlebar.title = self.window.titlebar:CreateFontString("$parentText", "OVERLAY")
	self.window.titlebar.title:SetFontObject("SystemFont_Med2")
	self.window.titlebar.title:SetPoint("LEFT", self.window.titlebar.icon, "RIGHT", 4, 0)
	self.window.titlebar.title:SetJustifyH("LEFT")
	self.window.titlebar.title:SetJustifyV("MIDDLE")
	self.window.titlebar.title:SetText(C_AddOns.GetAddOnMetadata(addonName, "Title"))
	self:AddVersionButton()

	self.window.titlebar.season = self.window.titlebar:CreateFontString("$parentText", "OVERLAY")
	self.window.titlebar.season:SetFontObject("SystemFont_Med2")
	self.window.titlebar.season:SetPoint("CENTER", self.window.titlebar)
	self.window.titlebar.season:SetJustifyH("CENTER")
	self.window.titlebar.season:SetJustifyV("MIDDLE")
	self.window.titlebar.season:SetText(Util:GetCurrentSeasonName())

	self:AddCloseButton()
	self:AddSettingsButton()
	self:AddCharactersButton()
	self:AddRewardsFilterButton()
	self:AddAutomationButton()

	self.window.table = UI:CreateTableFrame({
		header = {
			enabled = true,
			height = Constants.TABLE_HEADER_HEIGHT,
			sticky = true,
		},
		rows = {
			height = Constants.TABLE_ROW_HEIGHT,
			highlight = true,
			striped = true,
		},
	})
	self.window.table:SetParent(self.window)
	self.window.table:SetPoint("TOPLEFT", self.window, "TOPLEFT", 0, -Constants.TITLEBAR_HEIGHT)
	self.window.table:SetPoint("BOTTOMRIGHT", self.window, "BOTTOMRIGHT", 0, 0)

	-- Sticky header is parented outside the scroll child, so follow horizontal scroll from both the wheel and the scrollbar.
	hooksecurefunc(self.window.table.scrollFrame, "SetHorizontalScroll", function()
		self:LayoutHeader()
	end)

	-- bugfix: horizontal scroll is always triggerd by mousewheel after adjusting window scale
	hooksecurefunc(self.window.table.scrollFrame, "RenderScrollFrame", function(frame)
		if not frame.scrollbarH:IsShown() then
			frame.scrollbarH:SetMinMaxValues(0, 0)
		end
	end)

	hooksecurefunc(self.window.table, "RenderTable", function()
		C_Timer.After(0, GenerateClosure(self.LayoutHeader, self, true))
	end)

	Tips:SetEnabled(Settings:Get("windowTutorials"))
	Tips:SetOwner(self.window)
	Tips:SetupVerticalScrollBarHelpTip(self.window.table.scrollFrame.scrollbarV)
	Tips:SetupHorizontalScrollBarHelpTip(self.window.table.scrollFrame.scrollbarH)

	Settings:RegisterCallback("^window", function(_, value, key)
		if key == "windowBackgroundColor" then
			Utils:SetBackgroundColor(self.window, value.r, value.g, value.b, value.a)
		elseif key == "windowPlayerRowColor" then
			for _, row in ipairs(self.window.table.rows) do
				if row.data.character and row.data.character:IsCurrent() then
					row:UpdateBackgroundColor(value)
					break
				end
			end
		elseif key == "windowTutorials" then
			Tips:SetEnabled(value)
			Flags:Set("dragTip")
			self.window:Hide()
			self.window:Show()
			self:Redraw()
		elseif key == "windowPosition" then
			local position = Settings:Get("windowPosition")
			if position.enabled then
				position.point, _, position.relativePoint, position.x, position.y = self.window:GetPoint(1)
			end
		elseif self.window and self.window:IsVisible() then
			self:Redraw()
		end
	end, self)

	table.insert(UISpecialFrames, frameName)

	self.tableBuilder = CreateTableBuilder()
	local headerContainer = Mixin(CreateFrame("BUTTON", nil, self.window), WeeklyRewardsTableHeaderRowMixin, { columns = {} })
	self.tableBuilder:SetHeaderContainer(headerContainer)
	self.tableBuilder:SetTableMargins(0, 0)
	self.tableBuilder:SetColumnHeaderOverlap(0)
end

function Main:ResetCell(character, reward)
	Util:Debug("Reseting cell:", character.name, reward.id)

	local text = CONFIRM_DESTROY_CHARACTER_COMMUNITY:gsub(CLUB_FINDER_COMMUNITY_TYPE:lower(), PVP_PROGRESS_REWARDS_HEADER:lower())

	StaticPopup_ShowGenericConfirmation(text:gsub("|n.*$", ""):format(reward.name), function()
		character:ResetProgress(reward, true)
		character:Scan({ reward }, true)
		character:UpdateProgress()
		self:Redraw()
	end)
end

function Main:AddCharacterColumns()
	self.columns = namespace.CharacterColumns
end

function Main:LayoutHeader(force)
	local header = self.window.table.rows[1]
	if not header then
		return
	end

	local anchor = header.columns[1] or nil
	local offset = anchor and -self.window.table.scrollFrame.scrollbarH:GetValue() - select(4, anchor:GetPointByName("TOPLEFT")) or 0

	if offset ~= 0 or force then
		for _, column in ipairs(header.columns) do
			AnchorUtil.AdjustPointByName(column, "TOPLEFT", offset, 0)
			AnchorUtil.AdjustPointByName(column, "BOTTOMLEFT", offset, 0)
			column:Layout()
		end
	end

	header:SetClipsChildren(true)
end

function Main:UpdateLayout()
	for i, row in ipairs(self.window.table.rows) do
		if i > 1 then
			Mixin(row, WeeklyRewardsTableDataRowMixin)
			row.index = i
		end

		row.window = self.window
		row:OnLoad()

		for _, cell in ipairs(row.columns) do
			cell.text:SetWordWrap(false)
		end
	end
end

local function ResizeTable(t, len)
	t = t or {}
	for i = #t + 1, len do
		table.insert(t, {})
	end

	for i = #t, len + 1, -1 do
		t[i] = nil
	end

	return t
end

local Columns = {}
function Main:RefreshAllData()
	self.data = self.data or { columns = Columns, rows = { { columns = Columns } } }

	if not self.columns then
		self:AddCharacterColumns()
	end

	local headerRow = self.tableBuilder:GetHeaderContainer()

	self.window.table.rows[1] = headerRow
	self.tableBuilder:Reset()
	wipe(headerRow.columns)
	wipe(self.data.columns)

	local function AddHeader(template, header)
		local column = self.tableBuilder:AddColumn()
		column:ConstructHeader("Button", template, header)

		table.insert(headerRow.columns, column.headerFrame)
		table.insert(self.data.columns, header)
	end

	-- Character Headers
	local hiddenColumns = Settings:Get("hiddenColumns")
	for j = Settings:Get("windowRowNumbers") and 1 or 2, #self.columns do
		local info = self.columns[j]

		if not hiddenColumns[info.name] then
			AddHeader("WeeklyRewardsTableHeaderCellCharacterTemplate", {
				key = info.key,
				text = info.name,
				align = info.align,
				cellMixin = info.cellMixin,
			})
		end
	end

	-- Reward Headers
	local rewardColumn = namespace.RewardColumn
	for index, reward in ActiveRewards.Get():EnumerateSelected() do
		AddHeader(rewardColumn.headerTemplate, {
			reward = reward,
			selectedIndex = index,
			text = reward.name,
			align = "CENTER",
			cellMixin = rewardColumn.cellMixin,
		})
	end

	-- Data Rows
	local numRows = CharacterStore.Get():GetNumEnabledCharacters() + 1
	ResizeTable(self.data.rows, numRows)

	for i, character in ipairs(CharacterStore.Get():ForEach(nop)) do
		local row = self.data.rows[i + 1]

		row.columns = ResizeTable(row.columns, #self.tableBuilder.columns)
		row.character = character

		for j, header in ipairs(self.data.columns) do
			local cell = row.columns[j]

			Mixin(cell, header.cellMixin)
			cell:Init(header)
			cell:Populate(character, i)
			headerRow.columns[j]:UpdateDesiredWidth(cell.text)
		end
	end
end

function Main:Redraw()
	if not self.window then
		self:CreateWindow()
	end
	if not self.window:IsVisible() then
		return
	end

	self:RefreshAllData()

	local layout = Settings:Get("windowColumnLayout")
	self.window.table.config.cells.padding = layout == "MINIMAL" and 2 or layout == "COMPACT" and 3 or 6

	local windowScale = Settings:Get("windowScale")
	self.window:SetScale(windowScale)

	local tableWidth = 5 -- for the sort arrow
	local tableHeight = 0
	local minWindowWidth = 300

	tableHeight = (#self.data.rows - 1) * self.window.table.config.rows.height + self.window.table.config.header.height
	for _, header in ipairs(self.data.columns) do
		header.width = header.width + self.window.table.config.cells.padding * 2
		tableWidth = tableWidth + header.width
	end

	local desiredTableHeight = Settings:Get("windowMaxRows") * Constants.TABLE_ROW_HEIGHT + Constants.TABLE_HEADER_HEIGHT

	self.window.border:SetShown(Settings:Get("windowBorder"))

	self.window:SetWidth(math.min(math.max(tableWidth, minWindowWidth), GetScreenWidth() * Settings:Get("windowMaxRelativeWidth") / windowScale))
	self.window:SetHeight(math.min(GetScreenHeight() / windowScale, math.min(tableHeight, desiredTableHeight) + Constants.TITLEBAR_HEIGHT + 2))

	self.window:SetClampRectInsets(self.window:GetWidth() / 2, self.window:GetWidth() / -2, 0, self.window:GetHeight() / 2)
	self.window.titlebar.title:SetShown(self.window:GetWidth() > (240 / windowScale))
	self.window.titlebar.season:SetShown(self.window:GetWidth() > (600 / windowScale))

	self.window.table.data = self.data
	self.window.table:RenderTable()
	self:LayoutHeader(true)
	self:UpdateLayout()
end
