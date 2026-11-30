local _, ns = ...
local T = ns.test
local A = T.assert

-- MigrateDB lives on the WeeklyRewards object created in WeeklyRewards.lua.
local WeeklyRewards = _G.WeeklyRewards

local function reset_db_cache()
	-- GetAllCandidates memoizes into DB.all; clear so candidates reload cleanly.
	ns.DB.all = {}
end

T.describe("MigrateDB", function()
	T.it("strips denormalized fields from activeRewards", function()
		reset_db_cache()
		WeeklyRewards.db = {
			global = {
				activeRewards = {
					{
						id = "mn-hope",
						name = "Hope",
						description = "desc",
						group = "g",
						expansion = 11,
						minimumLevel = 80,
						maximumLevel = 89,
						rollover = true,
						items = { 1 },
						objectives = { { quest = 95468 } },
						resetTime = 123,
					},
				},
				characters = {},
			},
		}
		_G.WeeklyRewardsSettings = {}

		WeeklyRewards:MigrateDB()

		local reward = WeeklyRewards.db.global.activeRewards[1]
		A.equal("mn-hope", reward.id)
		A.equal(123, reward.resetTime)
		A.equal(nil, reward.name)
		A.equal(nil, reward.description)
		A.equal(nil, reward.group)
		A.equal(nil, reward.expansion)
		A.equal(nil, reward.minimumLevel)
		A.equal(nil, reward.objectives)
	end)

	T.it("builds objective index list when entry count diverges", function()
		local candidate = {
			id = "test-roll",
			key = "Roll",
			rollover = true,
			pick = 1,
			entries = {
				{ quest = 10 },
				{ quest = 20 },
				{ quest = 30 },
			},
		}
		-- Bypass GetAllCandidates cache with a dedicated list.
		ns.DB.all = { candidate }

		WeeklyRewards.db = {
			global = {
				activeRewards = {
					{
						id = "test-roll:10",
						objectives = {
							{ quest = 10 },
							{ quest = 30 },
						},
					},
				},
				characters = {},
			},
		}
		_G.WeeklyRewardsSettings = {}

		WeeklyRewards:MigrateDB()

		local reward = WeeklyRewards.db.global.activeRewards[1]
		A.same({ 1, 3 }, reward.o)
		A.equal(nil, reward.objectives)
	end)

	T.it("migrates vault records into v vector", function()
		reset_db_cache()
		local records = {}
		for i = 1, 9 do
			records[i] = { fulfilled = i, s = nil }
		end
		-- s:sub(#s-4, #s-2) extracts 3 chars before the last 2.
		records[2] = { fulfilled = 2, s = "xx612yy" } -- #=7, sub(3,5) = "612"

		WeeklyRewards.db = {
			global = {
				activeRewards = {},
				characters = {
					["Player-1"] = {
						progress = {
							vault = {
								state = 2,
								position = 3,
								records = records,
							},
						},
					},
				},
			},
		}
		_G.WeeklyRewardsSettings = {}

		WeeklyRewards:MigrateDB()

		local vault = WeeklyRewards.db.global.characters["Player-1"].progress.vault
		A.not_nil(vault.v)
		A.equal(10, #vault.v) -- 9 activity slots + position
		A.equal(nil, vault.records)
		A.equal(3, vault.v[10], "position appended")
		-- records[2] with s → tonumber of middle digits
		-- Loop order: shifts {0,3,-3}, i starts at 0 when #records ~= 10
		-- i=1 → records[1+0]; i=2 → records[2]; i=3 → records[3]; then shift 3: i=4..6; shift -3: i=7..9
		A.equal(612, vault.v[2])
		A.equal(-1, vault.v[1], "fulfilled-only record becomes -fulfilled")
	end)

	T.it("clears incomplete multi-objective progress", function()
		reset_db_cache()
		WeeklyRewards.db = {
			global = {
				activeRewards = {},
				characters = {
					["Player-1"] = {
						progress = {
							["mn-veteran"] = {
								state = 1,
								numObjectives = 2,
								position = 0,
							},
							["keep-me"] = {
								state = 2,
								numObjectives = 1,
								position = 1,
							},
						},
					},
				},
			},
		}
		_G.WeeklyRewardsSettings = {}

		WeeklyRewards:MigrateDB()

		local progress = WeeklyRewards.db.global.characters["Player-1"].progress
		A.same({}, progress["mn-veteran"])
		A.equal(2, progress["keep-me"].state)
	end)

	T.it("moves legacy main settings into WeeklyRewardsSettings", function()
		reset_db_cache()
		WeeklyRewards.db = {
			global = {
				activeRewards = {},
				characters = {},
				main = {
					windowScale = 120,
					windowMaxRelativeWidth = 80,
				},
				utils = {
					untrackQuests = true,
					broadcastRewards = false,
				},
			},
		}
		_G.WeeklyRewardsSettings = {
			sortColumn = "name",
			sortAscending = false,
		}

		WeeklyRewards:MigrateDB()

		A.equal(nil, WeeklyRewards.db.global.main)
		A.equal(nil, WeeklyRewards.db.global.utils)
		A.equal(1.2, WeeklyRewardsSettings.windowScale)
		A.equal(0.8, WeeklyRewardsSettings.windowMaxRelativeWidth)
		A.is_true(WeeklyRewardsSettings.utilsUntrackQuests)
		A.is_false(WeeklyRewardsSettings.utilsBroadcastRewards)
		A.equal("name", WeeklyRewardsSettings.windowSortColumn)
		A.equal(nil, WeeklyRewardsSettings.sortColumn)
		A.is_false(WeeklyRewardsSettings.windowSortAscending)
	end)
end)
