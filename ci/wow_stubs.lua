-- Minimal WoW API stubs for WeeklyRewards Core/DB/Util CI tests.
-- Mutable state lives on _G.WowStub; reset between tests via WowStub.reset().

local Stub = {}
_G.WowStub = Stub

function Stub.reset()
	Stub.printed = {}
	Stub.locale = "enUS"
	Stub.server_time = 1784000000 -- ~2026-03-15
	Stub.seconds_until_weekly_reset = 3 * 24 * 3600
	Stub.seconds_until_daily_reset = 12 * 3600
	Stub.weekly_reset_start = Stub.server_time - (4 * 24 * 3600)
	Stub.player = {
		name = "Tester",
		guid = "Player-1-00000001",
		class = "WARRIOR",
		class_id = 1,
		level = 90,
		faction = "Alliance",
		race = "Human",
		race_id = 1,
		realm = "TestRealm",
		zone = "Orgrimmar",
	}
	Stub.quests_completed = {}
	Stub.quests_on = {}
	Stub.quest_time_left = {}
	Stub.quest_objectives = {}
	Stub.quest_names = {}
	Stub.quest_faction = {}
	Stub.world_quests = {}
	Stub.item_counts = {}
	Stub.auras = {}
	Stub.area_poi_seconds = {}
	Stub.calendar_time = { year = 2026, month = 3, monthDay = 15, hour = 12, minute = 0, weekday = 1 }
	Stub.calendar_events = {}
	Stub.pvp_season = 1
	Stub.display_season_expansion = 11
end

Stub.reset()

-- --- bit (optional; not required by WeeklyRewards Core) --------------------
if not bit then
	local ok, b = pcall(require, "bit")
	if ok then
		bit = b
	end
end

-- --- Client / locale -------------------------------------------------------
function GetLocale()
	return Stub.locale
end

function GetServerTime()
	return Stub.server_time
end

function InCombatLockdown()
	return false
end

function UnitName(unit)
	if unit == "player" then
		return Stub.player.name
	end
end

function UnitGUID(unit)
	if unit == "player" then
		return Stub.player.guid
	end
end

function UnitLevel(unit)
	if unit == "player" then
		return Stub.player.level
	end
end

function UnitClass(unit)
	if unit == "player" then
		return Stub.player.class, Stub.player.class, Stub.player.class_id
	end
end

function UnitFactionGroup(unit)
	if unit == "player" then
		return Stub.player.faction, Stub.player.faction
	end
end

function UnitRace(unit)
	if unit == "player" then
		return Stub.player.race, Stub.player.race, Stub.player.race_id
	end
end

function GetRealmName()
	return Stub.player.realm
end

function GetZoneText()
	return Stub.player.zone
end

function GetAverageItemLevel()
	return 600, 600, 600
end

function GetQuestFactionGroup(questID)
	return Stub.quest_faction[questID]
end

function QuestUtils_GetQuestName(questID)
	return Stub.quest_names[questID] or ("Quest " .. tostring(questID))
end

function GetQuestProgressBarPercent()
	return 0
end

function GetNumQuestLogChoices()
	return 0
end

function GetNumQuestLogRewards()
	return 0
end

function GetQuestLogChoiceInfo() end
function GetQuestLogRewardInfo() end

-- --- C_* namespaces --------------------------------------------------------
C_QuestLog = {
	IsQuestFlaggedCompleted = function(questID)
		return Stub.quests_completed[questID] == true
	end,
	IsOnQuest = function(questID)
		return Stub.quests_on[questID] == true
	end,
	IsWorldQuest = function(questID)
		return Stub.world_quests[questID] == true
	end,
	GetQuestObjectives = function(questID)
		return Stub.quest_objectives[questID]
	end,
	GetQuestRewardCurrencies = function()
		return {}
	end,
}

C_TaskQuest = {
	GetQuestTimeLeftSeconds = function(questID)
		return Stub.quest_time_left[questID]
	end,
}

C_Item = {
	GetItemCount = function(itemID)
		return Stub.item_counts[itemID] or 0
	end,
	GetItemInfoInstant = function()
		return nil
	end,
	GetDetailedItemLevelInfo = function()
		return nil
	end,
	GetItemGUID = function()
		return nil
	end,
}

C_DateAndTime = {
	GetSecondsUntilWeeklyReset = function()
		return Stub.seconds_until_weekly_reset
	end,
	GetSecondsUntilDailyReset = function()
		return Stub.seconds_until_daily_reset
	end,
	GetWeeklyResetStartTime = function()
		return Stub.weekly_reset_start
	end,
	GetCurrentCalendarTime = function()
		return Stub.calendar_time
	end,
	CompareCalendarTime = function(a, b)
		local ta = time({
			year = a.year,
			month = a.month,
			day = a.monthDay,
			hour = a.hour or 0,
			min = a.minute or 0,
			sec = 0,
		})
		local tb = time({
			year = b.year,
			month = b.month,
			day = b.monthDay,
			hour = b.hour or 0,
			min = b.minute or 0,
			sec = 0,
		})
		if ta == tb then
			return 0
		end
		return ta < tb and -1 or 1
	end,
}

C_UnitAuras = {
	GetPlayerAuraBySpellID = function(spellID)
		return Stub.auras[spellID]
	end,
}

C_AreaPoiInfo = {
	GetAreaPOISecondsLeft = function(poiID)
		return Stub.area_poi_seconds[poiID]
	end,
}

C_Calendar = {
	SetAbsMonth = function() end,
	GetNumDayEvents = function()
		return #(Stub.calendar_events or {})
	end,
	GetDayEvent = function(_, _, index)
		return Stub.calendar_events[index]
	end,
}

C_Timer = {
	After = function(_, cb)
		cb()
	end,
}

C_PvP = {
	GetUIDisplaySeason = function()
		return Stub.pvp_season
	end,
}

C_SeasonInfo = {
	GetCurrentDisplaySeasonExpansion = function()
		return Stub.display_season_expansion
	end,
}

C_WeeklyRewards = {
	GetExampleRewardItemHyperlinks = function()
		return nil
	end,
	GetActivities = function()
		return {}
	end,
	HasAvailableRewards = function()
		return false
	end,
}

C_CurrencyInfo = {
	GetCurrencyInfo = function()
		return { quantityEarnedThisWeek = 0, maxWeeklyQuantity = 0, quantity = 0 }
	end,
	IsAccountTransferableCurrency = function()
		return false
	end,
}

C_Spell = {
	GetSpellTexture = function()
		return 0
	end,
}

C_ClassColor = {
	GetClassColor = function()
		return nil
	end,
}

C_Garrison = {
	GetTalentTreeInfo = function()
		return { talents = {}, title = "" }
	end,
}

C_UIWidgetManager = {
	GetSpellDisplayVisualizationInfo = function()
		return nil
	end,
}

C_Container = {
	GetContainerNumSlots = function()
		return 0
	end,
}

C_NewItems = {
	IsNewItem = function()
		return false
	end,
}

C_AddOns = {
	IsAddOnLoaded = function()
		return true
	end,
}

Enum = Enum or {}
Enum.ItemClass = { Consumable = 0, Armor = 4 }
Enum.ItemConsumableSubclass = { Other = 8 }
Enum.ItemArmorSubclass = { Generic = 0 }
Enum.ItemQuality = {
	Poor = 0,
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Artifact = 6,
	Heirloom = 7,
}
Enum.GarrisonTalentAvailability = { Unavailable = 0, UnavailableAlreadyHave = 1 }
Enum.QuestClassification = { Normal = 0, WorldQuest = 1, BonusObjective = 2 }
Enum.WeeklyRewardChestThresholdType = { Raid = 1, Activities = 2, World = 3 }
WEEKLY_REWARDS_THRESHOLD_DUNGEONS = "Dungeons: %d"
WEEKLY_REWARDS_THRESHOLD_WORLD = "World: %d"

-- --- Table / utility helpers (Blizzard FrameXML stand-ins) ----------------
function wipe(t)
	for k in pairs(t) do
		t[k] = nil
	end
	return t
end

function Mixin(object, ...)
	for i = 1, select("#", ...) do
		local source = select(i, ...)
		if source then
			for k, v in pairs(source) do
				object[k] = v
			end
		end
	end
	return object
end

function CreateFromMixins(...)
	return Mixin({}, ...)
end

function CopyTable(t)
	local r = {}
	for k, v in pairs(t) do
		r[k] = type(v) == "table" and CopyTable(v) or v
	end
	return r
end

function tAppendAll(table, added)
	for _, v in ipairs(added) do
		table[#table + 1] = v
	end
end

function tContains(tbl, item)
	for _, v in pairs(tbl) do
		if v == item then
			return true
		end
	end
	return false
end

function tDeleteItem(tbl, item)
	for i = #tbl, 1, -1 do
		if tbl[i] == item then
			table.remove(tbl, i)
			return
		end
	end
end

function GetKeysArray(tbl)
	local keys = {}
	for k in pairs(tbl) do
		keys[#keys + 1] = k
	end
	return keys
end

function table.isempty(t)
	return next(t) == nil
end

function ipairs_reverse(t)
	local i = #t + 1
	return function()
		i = i - 1
		if i > 0 then
			return i, t[i]
		end
	end
end

function nop() end

function NegateIf(value, condition)
	if condition then
		return -value
	end
	return value
end

function GenerateClosure(f, ...)
	local n = select("#", ...)
	local args = { ... }
	return function(...)
		local total = n + select("#", ...)
		local combined = {}
		for i = 1, n do
			combined[i] = args[i]
		end
		for i = 1, select("#", ...) do
			combined[n + i] = select(i, ...)
		end
		return f(unpack(combined, 1, total))
	end
end

function CreateAtlasMarkup(name)
	return "|A:" .. tostring(name) .. "|a"
end

function issecretvalue()
	return false
end

-- --- String / time helpers (WoW exposes these as globals) ------------------
format = format or string.format
strtrim = strtrim or function(s)
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
strsub = strsub or string.sub
strupper = strupper or string.upper
gsub = gsub or string.gsub
time = time or os.time
date = date or os.date
difftime = difftime or os.difftime

-- WoW: (":"):split("a:b") == strsplit(":", "a:b") → multiple returns
function strsplit(delimiter, str, pieces)
	local result = {}
	local from = 1
	local count = 0
	while true do
		local delim_from, delim_to = string.find(str, delimiter, from, true)
		if not delim_from or (pieces and count + 1 >= pieces) then
			result[#result + 1] = string.sub(str, from)
			break
		end
		result[#result + 1] = string.sub(str, from, delim_from - 1)
		from = delim_to + 1
		count = count + 1
	end
	return unpack(result)
end
string.split = strsplit

-- --- Color / font stubs ----------------------------------------------------
local function MakeColor(r, g, b, a)
	return {
		r = r,
		g = g,
		b = b,
		a = a or 1,
		WrapTextInColorCode = function(_, text)
			return text
		end,
		GetRGB = function(self)
			return self.r, self.g, self.b
		end,
	}
end

RED_FONT_COLOR = MakeColor(1, 0, 0)
WHITE_FONT_COLOR = MakeColor(1, 1, 1)
NORMAL_FONT_COLOR = MakeColor(1, 0.82, 0)
GREEN_FONT_COLOR = MakeColor(0, 1, 0)

-- --- Expansion / time constants --------------------------------------------
LE_EXPANSION_CLASSIC = 0
LE_EXPANSION_BURNING_CRUSADE = 1
LE_EXPANSION_WRATH_OF_THE_LICH_KING = 2
LE_EXPANSION_CATACLYSM = 3
LE_EXPANSION_MISTS_OF_PANDARIA = 4
LE_EXPANSION_WARLORDS_OF_DRAENOR = 5
LE_EXPANSION_LEGION = 6
LE_EXPANSION_BATTLE_FOR_AZEROTH = 7
LE_EXPANSION_SHADOWLANDS = 8
LE_EXPANSION_DRAGONFLIGHT = 9
LE_EXPANSION_WAR_WITHIN = 10
LE_EXPANSION_MIDNIGHT = 11
LE_EXPANSION_LEVEL_CURRENT = LE_EXPANSION_MIDNIGHT

SECONDS_PER_DAY = 86400
SECONDS_PER_HOUR = 3600

-- --- UI / localization string stand-ins ------------------------------------
UNKNOWN = "Unknown"
PVP = "PvP"
TRADE_SKILLS = "Professions"
DELVES_LABEL = "Delves"
RATED_PVP_WEEKLY_CHEST = "Weekly Chest"
CLUB_FINDER_FOCUS_SOCIAL_LEVELING = "Leveling"
PLAYER_DIFFICULTY_TIMEWALKER = "Timewalking"
SOCIAL_QUEUE_AND_MORE = "and more"
OPTIONAL_QUEST_OBJECTIVE_DESCRIPTION = "Optional: %s"
PAGE_NUMBER_WITH_MAX = "Page %d/%d"
COVENANT_PREVIEW_SANCTUM_FEATURE = "Sanctum"
EXPANSION_SEASON_NAME = "%s Season %d"
LASTONLINE_SECS = "< 1 minute"
LASTONLINE_MINUTES = "%d minutes"
LASTONLINE_HOURS = "%d hours"
LASTONLINE_DAYS = "%d days"
TUTORIAL_TITLE26 = "Experience"
UNLOCKS_AT_LABEL = "Unlocks at"
LFG_TYPE_RAID = "Raid"
LFG_TYPE_DUNGEON = "Dungeon"
LFG_TYPE_DAILY_DUNGEON = "Daily Dungeon"
PVP_WEEKLY_BONUS = "Weekly Bonus: %s"
PROFESSIONS_TRACKER_HEADER_PROFESSION = "Profession"
DAILY_QUEST_TAG_TEMPLATE = "Daily: %s"
MAP_LEGEND_CATEGORY_QUESTS = "Quests"
BACKPACK_CONTAINER = 0
NUM_TOTAL_EQUIPPED_BAG_SLOTS = 4

function GetExpansionName(id)
	return "Expansion " .. tostring(id)
end

function GetDifficultyInfo(id)
	return "Difficulty " .. tostring(id)
end

function GetMoneyString(n)
	return tostring(n) .. "c"
end

function GetProfessions() end
function GetProfessionInfo() end
function GetNumSavedInstances()
	return 0
end
function GetSavedInstanceInfo() end
function GetSavedInstanceEncounterInfo() end
function GetInstanceInfo() end
function GetLFGDungeonRewards()
	return 0
end
function GetLFGDungeonRewardInfo() end
function GetInventoryItemID() end

WorldQuestsSecondsFormatter = {
	Format = function(_, seconds)
		return tostring(seconds) .. "s"
	end,
}
SecondsFormatter = { Abbreviation = { OneLetter = 1 } }

-- --- Frames / events -------------------------------------------------------
function CreateFrame()
	local f = {}
	function f:SetScript() end
	function f:RegisterEvent() end
	function f:UnregisterEvent() end
	return f
end

FrameUtil = {
	RegisterFrameForEvents = function() end,
	UnregisterFrameForEvents = function() end,
}

EventRegistry = {
	RegisterCallback = function() end,
}

SlashCmdList = SlashCmdList or {}

DEFAULT_CHAT_FRAME = {
	AddMessage = function(_, msg)
		Stub.printed[#Stub.printed + 1] = msg
	end,
}

-- --- LibStub (enough for WeeklyRewards.lua top-level) ----------------------
local _libs = {}
function LibStub(name, silent)
	if not _libs[name] then
		if silent then
			return nil
		end
		_libs[name] = {}
		if name == "LibDataBroker-1.1" then
			_libs[name].NewDataObject = function()
				return {}
			end
		elseif name == "LibDBIcon-1.0" then
			_libs[name].Register = function() end
			_libs[name].AddButtonToCompartment = function() end
			_libs[name].Refresh = function() end
		end
	end
	return _libs[name]
end

ItemLocation = {
	CreateFromBagAndSlot = function()
		return {}
	end,
}

Item = {
	CreateFromEquipmentSlot = function()
		return {}
	end,
}

return Stub
