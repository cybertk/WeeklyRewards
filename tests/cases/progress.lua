local _, ns = ...
local T = ns.test
local RewardProgress = ns.RewardProgress
local A = T.assert

local PROGRESS_STATE = {
	CLAIMED = 0,
	NOT_STARTED = 1,
	IN_PROGRESS = 2,
	EXPIRED = 3,
}

local function objective(quest, extra)
	local o = { quest = quest }
	if extra then
		for k, v in pairs(extra) do
			o[k] = v
		end
	end
	return o
end

local function make_progress(fields)
	local p = RewardProgress:New({
		name = fields.name or "TestProgress",
		state = fields.state or PROGRESS_STATE.NOT_STARTED,
		position = fields.position or 0,
		total = fields.total,
		numObjectives = fields.numObjectives,
		pendingObjectives = fields.pendingObjectives or {},
		fulfilledObjectives = fields.fulfilledObjectives or {},
		records = fields.records,
	})
	return p
end

T.describe("RewardProgress", function()
	T.it("__eq and __lt compare state and position", function()
		local a = make_progress({ state = PROGRESS_STATE.IN_PROGRESS, position = 1 })
		local b = make_progress({ state = PROGRESS_STATE.IN_PROGRESS, position = 1 })
		local c = make_progress({ state = PROGRESS_STATE.IN_PROGRESS, position = 2 })
		local d = make_progress({ state = PROGRESS_STATE.CLAIMED, position = 0 })
		A.is_true(a == b)
		A.is_false(a == c)
		A.is_true(a < c)
		A.is_true(a < d) -- IN_PROGRESS sort order 3 < CLAIMED 4
	end)

	T.it("Update no-ops when claimed or expired", function()
		local p = make_progress({
			state = PROGRESS_STATE.CLAIMED,
			numObjectives = 1,
			pendingObjectives = { objective(1) },
		})
		A.is_false(p:Update(1))
		A.equal(PROGRESS_STATE.CLAIMED, p.state)
	end)

	T.it("Update marks objective claimed via completedQuest arg", function()
		WowStub.reset()
		local p = make_progress({
			state = PROGRESS_STATE.IN_PROGRESS,
			numObjectives = 1,
			pendingObjectives = { objective(42) },
			fulfilledObjectives = {},
			total = 1,
			position = 0,
		})
		-- Single pending: Update calls _UpdateRecords which needs objectives API
		WowStub.quest_objectives[42] = {
			{ text = "Kill 5", type = "item", numFulfilled = 0, numRequired = 5, finished = false },
		}
		local changed = p:Update(42)
		A.is_true(changed)
		A.equal(PROGRESS_STATE.CLAIMED, p.state)
		A.equal(0, #p.pendingObjectives)
		A.equal(1, #p.fulfilledObjectives)
	end)

	T.it("Update advances multi-objective to IN_PROGRESS then CLAIMED", function()
		WowStub.reset()
		WowStub.quests_completed[1] = true
		local p = make_progress({
			state = PROGRESS_STATE.NOT_STARTED,
			numObjectives = 2,
			pendingObjectives = { objective(1), objective(2) },
			fulfilledObjectives = {},
		})
		A.is_true(p:Update())
		A.equal(PROGRESS_STATE.IN_PROGRESS, p.state)
		A.equal(1, p.position)
		A.equal(1, #p.fulfilledObjectives)
		A.equal(1, #p.pendingObjectives)

		WowStub.quests_completed[2] = true
		A.is_true(p:Update())
		A.equal(PROGRESS_STATE.CLAIMED, p.state)
		A.equal(0, #p.pendingObjectives)
		A.equal(2, #p.fulfilledObjectives)
	end)

	T.it("Update fulfills itemsMaxCount objectives", function()
		WowStub.reset()
		WowStub.item_counts[1001] = 3
		WowStub.item_counts[1002] = 1
		local p = make_progress({
			state = PROGRESS_STATE.NOT_STARTED,
			numObjectives = 1,
			pendingObjectives = {
				objective(0, { items = { 1001, 1002 }, itemsMaxCount = { 3, 1 } }),
			},
			fulfilledObjectives = {},
			total = 1,
		})
		-- items fulfilled → claimed path for single objective
		WowStub.quest_objectives[0] = nil
		A.is_true(p:Update())
		A.equal(PROGRESS_STATE.CLAIMED, p.state)
	end)

	T.it("AddReward aggregates currency quantities", function()
		local p = make_progress({ numObjectives = 1, pendingObjectives = { objective(1) } })
		p:AddReward(2803, nil, 5)
		p:AddReward(2803, nil, 3)
		p:AddReward(2810, nil, 1)
		A.equal(2, #p.rewards)
		A.equal(8, p.rewards[1].quantity)
		A.equal(2803, p.rewards[1].currency)
		A.equal(1, p.rewards[2].quantity)
	end)

	T.it("Init selects questPool entry that is on the log", function()
		WowStub.reset()
		WowStub.quests_on[902] = true
		local p = RewardProgress:New({})
		local reward = {
			name = "Pool",
			objectives = {
				{
					questPool = { 901, 902, 903 },
					items = { 11, 22, 33 },
				},
			},
		}
		A.is_true(p:Init(reward))
		A.equal(1, #p.pendingObjectives)
		A.equal(902, p.pendingObjectives[1].quest)
		A.same({ 22 }, p.pendingObjectives[1].items)
	end)
end)
