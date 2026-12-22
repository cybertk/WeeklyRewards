local _, namespace = ...

local L = namespace.L
local Util = namespace.Util
local Dialogs = namespace.Dialogs
local CharacterStore = namespace.CharacterStore
local RewardSummary = namespace.RewardSummary

local DataCellMixin = WeeklyRewardsTableDataCellMixin

local NameDisplayOptions = {
	{ id = "name", text = NAME },
	{ id = "nameRealm", text = format("%s-%s", NAME, L["column_realm"]) },
}

local ItemLevelDisplayOptions = {
	{ id = "average", text = STAT_AVERAGE_ITEM_LEVEL },
	{ id = "equipped", text = EQUIPPED },
	{ id = "pvp", text = LFG_LIST_ITEM_LEVEL_INSTR_PVP_SHORT },
}

local FactionDisplayOptions = {
	{ id = "icon", text = EMBLEM_SYMBOL },
	{ id = "text", text = LOCALE_TEXT_LABEL },
}

local LastUpdateDisplayOptions = {
	{ id = "relative", text = L["column_display_relative"] },
	{ id = "date", text = L["column_display_date"] },
}

local IndexCellMixin = CreateFromMixins(DataCellMixin)

function IndexCellMixin:Update()
	self:SetCellText(GRAY_FONT_COLOR:WrapTextInColorCode(self.rowIndex))
end

local NameCellMixin = CreateFromMixins(DataCellMixin)

function NameCellMixin:GetDisplayOptions()
	return NameDisplayOptions
end

function NameCellMixin:Update()
	local character = self.character
	local _, tag = character:GetNote()
	local mode = namespace.GetColumnDisplayMode(self.column.key, self:GetDisplayOptions())
	local text

	if mode == "nameRealm" then
		text = Util.WrapTextInClassColor(character.class, format("%s-%s", character.name, character.realmName))
	else
		tag = #tag > 0 and format(" |cnGOLD_FONT_COLOR:(%s)|r", #tag > 4 and "*" or tag) or tag
		text = Util.WrapTextInClassColor(character.class, character.name) .. tag
	end

	self:SetCellText(character:IsCurrent() and format("|T%s.tga:13:13|t%s", FRIENDS_TEXTURE_ONLINE, text) or text)
end

function NameCellMixin:OnEnter(cellFrame)
	local character = self.character
	local note = character:GetNote()

	GameTooltip:SetOwner(self:GetInteractionFrame(cellFrame), "ANCHOR_RIGHT")
	GameTooltip:SetText(Util.WrapTextInClassColor(character.class, format("%s-%s", character.name, character.realmName)))
	GameTooltip:AddLine(" ")
	if #note > 0 then
		GameTooltip:AddLine("|T131129:12|t" .. note, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, true)
		GameTooltip:AddLine(" ")
	end
	GameTooltip:AddLine(CLICK_TO_ENTER_COMMENT, GREEN_FONT_COLOR:GetRGB())
	GameTooltip:Show()
end

function NameCellMixin:OnClick()
	Dialogs.ShowCharacterNote(self.character)
end

local RealmCellMixin = CreateFromMixins(DataCellMixin)

function RealmCellMixin:Update()
	self:SetCellText(self.character.realmName)
end

local LevelCellMixin = CreateFromMixins(DataCellMixin)

function LevelCellMixin:Update()
	local _, timeToCharge = self.character:GetRestedXP()
	self:SetCellText(timeToCharge == 0 and GREEN_FONT_COLOR:WrapTextInColorCode(self.character.level) or self.character.level)
end

function LevelCellMixin:OnEnter(cellFrame)
	GameTooltip:SetOwner(self:GetInteractionFrame(cellFrame), "ANCHOR_RIGHT")
	self.character:AddXPToTooltip(GameTooltip)
	GameTooltip:Show()
end

local ItemLevelCellMixin = CreateFromMixins(DataCellMixin)

function ItemLevelCellMixin:GetDisplayOptions()
	return ItemLevelDisplayOptions
end

function ItemLevelCellMixin:Update()
	local mode = namespace.GetColumnDisplayMode(self.column.key, self:GetDisplayOptions())
	local average, equipped, pvp = self.character:GetAverageItemLevel()
	local value = average
	if mode == "equipped" then
		value = equipped
	elseif mode == "pvp" then
		value = pvp
	end

	self:SetCellText(value and floor(value) or "-")
end

function ItemLevelCellMixin:OnEnter(cellFrame)
	local average, equipped, pvp = self.character:GetAverageItemLevel()

	GameTooltip:SetOwner(self:GetInteractionFrame(cellFrame), "ANCHOR_RIGHT")

	if not average then
		GameTooltip:SetText(L["table_alts_collect_hint"], GREEN_FONT_COLOR:GetRGB())
	else
		local title = format("%s %d", STAT_AVERAGE_ITEM_LEVEL, average)
		if equipped ~= average then
			title = title .. "  " .. STAT_AVERAGE_ITEM_LEVEL_EQUIPPED:format(equipped)
		end
		GameTooltip:SetText(title, HIGHLIGHT_FONT_COLOR:GetRGB())

		GameTooltip:AddLine(STAT_AVERAGE_ITEM_LEVEL_TOOLTIP)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(PVP_RATING_LINK_ITEM_LEVEL:format(pvp))
	end

	GameTooltip:Show()
end

local FactionCellMixin = CreateFromMixins(DataCellMixin)

function FactionCellMixin:GetDisplayOptions()
	return FactionDisplayOptions
end

function FactionCellMixin:Update()
	local faction = self.character:GetFaction()
	local mode = namespace.GetColumnDisplayMode(self.column.key, self:GetDisplayOptions())

	local text
	if mode == "text" then
		if faction == "Alliance" then
			text = FACTION_ALLIANCE
		elseif faction == "Horde" then
			text = FACTION_HORDE
		else
			text = faction
		end
	else
		text = CreateAtlasMarkup(format("questlog-questtypeicon-%s", faction:lower()), 20, 20)
	end

	self:SetCellText(text)
end

local CovenantCellMixin = CreateFromMixins(DataCellMixin)

function CovenantCellMixin:Update()
	self:SetCellText(self.character:GetCovenantName())
end

function CovenantCellMixin:OnEnter(cellFrame)
	local character = self.character

	GameTooltip:SetOwner(self:GetInteractionFrame(cellFrame), "ANCHOR_RIGHT")
	GameTooltip:SetText(L["column_covenant"], YELLOW_FONT_COLOR:GetRGB())
	GameTooltip:AddLine(" ")

	if CharacterStore.IsCurrentPlayer(character) then
		character:UpdateCovenant(true)
	end
	if character.covenantSanctum then
		Util:AddCovenantSanctumUpgradeToTooltip(GameTooltip, character.covenant, character.covenantSanctum)
	elseif character.covenant ~= 0 then
		GameTooltip:AddLine(L["covenant_sanctum_unknown"], RED_FONT_COLOR:GetRGB())
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["table_alts_collect_hint"], GREEN_FONT_COLOR:GetRGB())
	else
		GameTooltip:AddLine(L["covenant_not_joined"])
	end

	GameTooltip:Show()
end

local LocationCellMixin = CreateFromMixins(DataCellMixin)

function LocationCellMixin:Update()
	local character = self.character
	self:SetCellText(character:IsCurrent() and GREEN_FONT_COLOR:WrapTextInColorCode(character.location) or character.location)
end

function LocationCellMixin:OnEnter(cellFrame)
	local character = self.character

	GameTooltip:SetOwner(self:GetInteractionFrame(cellFrame), "ANCHOR_RIGHT")
	GameTooltip:SetText(character.location, HIGHLIGHT_FONT_COLOR:GetRGB())

	local instruction = "|A:NPE_LeftClick:16:16|a|cnGREEN_FONT_COLOR:(" .. INVITE .. ")|r"
	character:AddPartyToTooltip(GameTooltip, CharacterStore.IsCurrentPlayer(character) and instruction or "")

	GameTooltip:Show()
end

function LocationCellMixin:OnClick()
	if CharacterStore.IsCurrentPlayer(self.character) then
		self.character:InviteLastParty()
	end
end

local LastUpdateCellMixin = CreateFromMixins(DataCellMixin)

function LastUpdateCellMixin:GetDisplayOptions()
	return LastUpdateDisplayOptions
end

function LastUpdateCellMixin:Update()
	local character = self.character

	if character:IsCurrent() then
		self:SetCellText(GREEN_FONT_COLOR:WrapTextInColorCode(FRIENDS_LIST_ONLINE))
		return
	end

	local mode = namespace.GetColumnDisplayMode(self.column.key, self:GetDisplayOptions())
	if mode == "date" then
		self:SetCellText(date("%Y-%m-%d %H:%M", character.lastUpdate))
	else
		self:SetCellText(Util.FormatLastUpdateTime(character.lastUpdate))
	end
end

local RewardCellMixin = CreateFromMixins(DataCellMixin)

function RewardCellMixin:Update()
	local character, reward = self.character, self.reward
	local progress, isScanned = character:GetRewardProgress(reward.id)
	local text

	self.progress = progress
	self.isScanned = isScanned

	if not isScanned and reward:PlayerMeetsRequiredLevel(character.level) then
		text = " "
	elseif progress == nil then
		text = reward:PlayerMeetsRequiredLevel(character.level) and CreateAtlasMarkup("PlayerRaidBlip", 13, 13) or "-"
	else
		text = progress:GetStatusLabel()
	end

	self:SetCellText(text)
end

function RewardCellMixin:AddRewardObjectivesToGameTooltip(tooltip, reward)
	local redx = CreateAtlasMarkup("common-icon-redx", 12, 12)

	for _, objective in ipairs(reward.objectives) do
		local text, isMultiline = objective:GetDescription()
		GameTooltip_AddColoredDoubleLine(tooltip, text, isMultiline and "" or redx, WHITE_FONT_COLOR, WHITE_FONT_COLOR, false)
	end
end

function RewardCellMixin:AddProgressToGameTooltip(progress)
	local tooltip = GameTooltip
	local expired = progress:IsExpired()
	local status = expired and ("|cnGRAY_FONT_COLOR:(%s)|r"):format(RAID_INSTANCE_EXPIRES_EXPIRED) or ""
	local redx, checkmark = CreateAtlasMarkup("common-icon-redx", 12, 12), CreateAtlasMarkup("common-icon-checkmark", 12, 12)

	if progress.numObjectives > 1 then
		GameTooltip:AddDoubleLine(YELLOW_FONT_COLOR:WrapTextInColorCode(progress.name), status)
		progress:ForEachObjective(function(objective, completed)
			local color = (expired or completed) and GRAY_FONT_COLOR or WHITE_FONT_COLOR
			local text = progress:GetCachedObjectiveName(objective)

			GameTooltip_AddColoredDoubleLine(tooltip, text, completed and checkmark or redx, color, WHITE_FONT_COLOR, false)
		end)
	else
		local questName = QuestUtils_GetQuestName(progress:Quest()) or ""
		GameTooltip:AddDoubleLine(YELLOW_FONT_COLOR:WrapTextInColorCode(#questName > 0 and questName or progress.name), status)
		progress:ForEachRecord(function(record, completed)
			local color = (expired or completed) and GRAY_FONT_COLOR or WHITE_FONT_COLOR
			local text = Util:ResolveTags(record.text or UNKNOWN, true)

			GameTooltip_AddColoredDoubleLine(tooltip, text, record.s or completed and checkmark or redx, color, WHITE_FONT_COLOR, false)
		end)
	end

	if progress.claimedAt then
		local duration = progress.startedAt and format(" (%s used)", Util.FormatTimeDuration(progress.claimedAt - progress.startedAt, true)) or ""
		GameTooltip:AddLine(" ")
		GameTooltip:AddDoubleLine(L["progress_rewards_received_at"], WHITE_FONT_COLOR:WrapTextInColorCode(date("%Y-%m-%d %H:%M", progress.claimedAt) .. duration))
	elseif progress.startedAt then
		GameTooltip:AddLine(" ")
		GameTooltip:AddDoubleLine(L["progress_started_at"], WHITE_FONT_COLOR:WrapTextInColorCode(date("%Y-%m-%d %H:%M", progress.startedAt)))
	elseif progress:IsNotStarted() then
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["progress_not_started"])
	end

	if progress.rewards then
		if not progress.claimedAt then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(L["progress_rewards_received"])
		end
		RewardSummary.AddRewardsToTooltip(progress.rewards)
	end

	if progress.drops then
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["progress_drops"])
		RewardSummary.AddRewardsToTooltip(progress.drops)
	end
end

function RewardCellMixin:OnEnter(frame)
	local cellFrame = self:GetInteractionFrame(frame)
	local character, reward = self.character, self.reward
	local progress, isScanned = character:GetRewardProgress(reward.id)

	GameTooltip:SetOwner(cellFrame, "ANCHOR_RIGHT")
	if progress == nil or progress:ObjectivesCount() == 0 then
		if not reward:PlayerMeetsRequiredLevel(character.level) then
			GameTooltip:AddLine(ITEM_MIN_LEVEL:format(reward.maximumLevel or reward.minimumLevel))
		elseif isScanned then
			GameTooltip_AddNormalLine(GameTooltip, character:GetNameInClassColor(true))
			GameTooltip:AddLine(" ")
			self:AddRewardObjectivesToGameTooltip(GameTooltip, reward)

			GameTooltip:AddLine(" ")
			GameTooltip_AddNormalLine(GameTooltip, L["progress_not_started"])
		else
			GameTooltip_AddNormalLine(GameTooltip, L["table_alts_collect_hint"])
		end
	elseif progress.total == 0 then
		GameTooltip_AddNormalLine(GameTooltip, ERR_QUEST_NEED_PREREQS)
	else
		self:AddProgressToGameTooltip(progress)
		cellFrame.hasInstructions = nil
	end

	GameTooltip:Show()
end

function RewardCellMixin:OnClick(frame)
	local cellFrame = self:GetInteractionFrame(frame)
	local character, reward = self.character, self.reward

	if not CharacterStore.IsCurrentPlayer(character) then
		return
	end

	if not cellFrame.hasInstructions then
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(GREEN_FONT_COLOR:WrapTextInColorCode(L["table_reset_progress_hint"]))
		GameTooltip:Show()
		cellFrame.hasInstructions = true
	end

	if IsControlKeyDown() then
		namespace.GUIMain:ResetCell(character, reward)
	end
end

namespace.CharacterColumns = {
	{
		name = "#",
		align = "CENTER",
		cellMixin = IndexCellMixin,
		cellTemplate = "WeeklyRewardsIndexCellTemplate",
	},
	{
		name = NAME,
		key = "name",
		cellMixin = NameCellMixin,
		cellTemplate = "WeeklyRewardsNameCellTemplate",
	},
	{
		name = L["column_realm"],
		key = "realmName",
		cellMixin = RealmCellMixin,
		cellTemplate = "WeeklyRewardsRealmCellTemplate",
	},
	{
		name = LEVEL,
		key = "level",
		align = "CENTER",
		cellMixin = LevelCellMixin,
		cellTemplate = "WeeklyRewardsLevelCellTemplate",
	},
	{
		name = ITEM_LEVEL_ABBR,
		key = "itemLevels",
		align = "CENTER",
		cellMixin = ItemLevelCellMixin,
		cellTemplate = "WeeklyRewardsItemLevelCellTemplate",
	},
	{
		name = FACTION,
		key = "factionName",
		align = "CENTER",
		cellMixin = FactionCellMixin,
		cellTemplate = "WeeklyRewardsFactionCellTemplate",
	},
	{
		name = L["column_covenant"],
		key = "covenant",
		align = "CENTER",
		cellMixin = CovenantCellMixin,
		cellTemplate = "WeeklyRewardsCovenantCellTemplate",
	},
	{
		name = Util.Capitalize(SPELL_TARGET_TYPE6_DESC),
		key = "location",
		align = "CENTER",
		cellMixin = LocationCellMixin,
		cellTemplate = "WeeklyRewardsLocationCellTemplate",
	},
	{
		name = LASTONLINE,
		key = "lastUpdate",
		align = "CENTER",
		cellMixin = LastUpdateCellMixin,
		cellTemplate = "WeeklyRewardsLastUpdateCellTemplate",
	},
}

namespace.RewardColumn = {
	headerTemplate = "WeeklyRewardsTableHeaderCellRewardTemplate",
	cellMixin = RewardCellMixin,
	cellTemplate = "WeeklyRewardsRewardCellTemplate",
}

WeeklyRewardsIndexCellMixin = IndexCellMixin
WeeklyRewardsNameCellMixin = NameCellMixin
WeeklyRewardsRealmCellMixin = RealmCellMixin
WeeklyRewardsLevelCellMixin = LevelCellMixin
WeeklyRewardsItemLevelCellMixin = ItemLevelCellMixin
WeeklyRewardsFactionCellMixin = FactionCellMixin
WeeklyRewardsCovenantCellMixin = CovenantCellMixin
WeeklyRewardsLocationCellMixin = LocationCellMixin
WeeklyRewardsLastUpdateCellMixin = LastUpdateCellMixin
WeeklyRewardsRewardCellMixin = RewardCellMixin
