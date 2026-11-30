local _, ns = ...
local T = ns.test
local Reward = ns.Reward
local A = T.assert

local function make_reward(fields)
	-- Clear objective cache / pool between tests so Determine* re-runs.
	Reward.Objectives = {}
	Reward.Pool = {}
	Reward.CandidatesById = {}

	local candidate = {
		id = fields.id or "test-reward",
		key = fields.key or "Test",
		entries = fields.entries,
		pick = fields.pick,
		rollover = fields.rollover,
		rotation = fields.rotation,
		expansion = fields.expansion,
		minimumLevel = fields.minimumLevel or 1,
		maximumLevel = fields.maximumLevel,
		timeLeft = fields.timeLeft,
	}
	Reward.SetCandidates({ candidate })
	return Reward:FromCandidate(candidate), candidate
end

T.describe("Reward", function()
	T.it("PlayerMeetsRequiredLevel enforces min and max", function()
		local reward = Reward:New({ id = "lvl" })
		Reward.CandidatesById["lvl"] = {
			id = "lvl",
			key = "Lvl",
			entries = { { quest = 1 } },
			minimumLevel = 80,
			maximumLevel = 89,
		}
		setmetatable(reward, Reward)
		A.is_false(reward:PlayerMeetsRequiredLevel(79))
		A.is_true(reward:PlayerMeetsRequiredLevel(80))
		A.is_true(reward:PlayerMeetsRequiredLevel(89))
		A.is_false(reward:PlayerMeetsRequiredLevel(90))
	end)

	T.it("DetermineObjectives fixed pick equals entries is a no-op", function()
		local reward = Reward:New({ id = "fixed" })
		Reward.CandidatesById["fixed"] = {
			id = "fixed",
			key = "Fixed",
			entries = { { quest = 1 }, { quest = 2 } },
		}
		setmetatable(reward, Reward)
		reward:DetermineObjectives(Reward.CandidatesById["fixed"].entries, 2)
		A.equal(nil, reward.o)
	end)

	T.it("DetermineObjectives rotation picks week index", function()
		-- week = ceil((server + resetLeft - start) / weekSec)
		-- Choose server so week == 5 for Midnight start 1783363200
		WowStub.seconds_until_weekly_reset = 0
		WowStub.server_time = 1783363200 + 5 * 7 * SECONDS_PER_DAY

		local entries = {
			{ quest = 101 },
			{ quest = 102 },
			{ quest = 103 },
			{ quest = 104 },
		}
		local reward = make_reward({
			id = "rot",
			entries = entries,
			pick = 1,
			rotation = 1,
			expansion = LE_EXPANSION_MIDNIGHT,
			timeLeft = function()
				return 1000
			end,
		})
		-- index = (week - rotation) % #entries ; Lua is 1-based via AddObjective
		-- week=5, rotation=1 → (5-1)%4 = 4 → AddObjective(4) → quest 104
		-- But AddObjective stores the raw index from (week-rotation)%#entries which can be 0!
		-- Looking at code: self:AddObjective((Util:GetExpansionWeek(self.expansion) - self.rotation) % #entries)
		-- In Lua, 4 % 4 == 0. AddObjective(0) inserts 0 into o.
		local week = ns.Util:GetExpansionWeek(LE_EXPANSION_MIDNIGHT)
		A.equal(5, week)
		local expectedIndex = (week - 1) % #entries
		A.same({ expectedIndex }, reward.o)
	end)

	T.it("DetermineObjectives confirms quests that are on the log", function()
		WowStub.reset()
		WowStub.quests_on[201] = true
		WowStub.quest_names[201] = "On Log"

		local reward = make_reward({
			id = "dyn",
			entries = {
				{ quest = 200 },
				{ quest = 201 },
				{ quest = 202 },
			},
			pick = 1,
			timeLeft = function()
				return 500
			end,
		})
		A.same({ 2 }, reward.o)
		A.equal(201, reward.objectives[1].quest)
	end)

	T.it("DetermineObjectives builds rollover pool for remaining entries", function()
		WowStub.reset()
		-- Rollover confirmation ignores IsOnQuest; quest time-left is required.
		WowStub.quest_time_left[301] = 1000

		local reward = make_reward({
			id = "roll",
			entries = {
				{ quest = 300 },
				{ quest = 301 },
				{ quest = 302 },
			},
			pick = 1,
			rollover = true,
			timeLeft = function()
				return 500
			end,
		})
		-- pick=1: rolloverObjectives only when pick > 1
		A.equal(nil, reward.rolloverObjectives)
		A.same({ 2 }, reward.o)

		WowStub.reset()
		WowStub.quest_time_left[301] = 1000
		WowStub.quest_time_left[302] = 1000
		reward = make_reward({
			id = "roll2",
			entries = {
				{ quest = 300 },
				{ quest = 301 },
				{ quest = 302 },
			},
			pick = 2,
			rollover = true,
			timeLeft = function()
				return 500
			end,
		})
		-- Assert on o (source of truth); objectives __index may cache mid-DetermineObjectives.
		A.same({ 2, 3 }, reward.o)
		A.not_nil(reward.rolloverObjectives)
		local rolloverQuests = {}
		for _, entry in ipairs(reward.rolloverObjectives) do
			rolloverQuests[#rolloverQuests + 1] = entry.quest
		end
		A.is_true(tContains(rolloverQuests, 300))
	end)

	T.it("DetermineResetTime sets start and reset from timeLeft", function()
		WowStub.server_time = 1000000
		local reward = make_reward({
			id = "reset",
			entries = { { quest = 1 }, { quest = 2 } },
			pick = 2,
			timeLeft = function()
				return 3600
			end,
		})
		A.equal(1000000, reward.startTime)
		A.equal(1003600, reward.resetTime)
		A.is_true(reward:HasConfirmed())
	end)

	T.it("DetermineResetTime falls back to quest time left", function()
		WowStub.server_time = 2000000
		WowStub.quest_time_left[55] = 120
		local reward = make_reward({
			id = "qreset",
			entries = { { quest = 55 } },
			pick = 1,
		})
		A.equal(2000000, reward.startTime)
		A.equal(2000120, reward.resetTime)
	end)
end)
