local _, ns = ...
local T = ns.test
local Util = ns.Util
local A = T.assert

T.describe("Util", function()
	T.it("Filter keeps matching list items (copy)", function()
		local src = { 1, 2, 3, 4, 5 }
		local out = Util:Filter(src, function(v)
			return v % 2 == 1
		end)
		A.same({ 1, 3, 5 }, out)
		A.equal(5, #src, "source list unchanged")
	end)

	T.it("Filter inplace removes non-matching list items", function()
		local src = { 1, 2, 3, 4 }
		local out = Util:Filter(src, function(v)
			return v > 2
		end, true)
		A.equal(src, out)
		A.same({ 3, 4 }, src)
	end)

	T.it("GetCachedLookupTable builds membership map", function()
		Util.LookupTableCache = {}
		local arr = { 10, 20, 30 }
		local lookup = Util:GetCachedLookupTable(arr)
		A.is_true(lookup[10])
		A.is_true(lookup[20])
		A.is_false(lookup[99] == true)
		A.equal(lookup, Util:GetCachedLookupTable(arr), "cached")
	end)

	T.it("GetClassID maps class keys", function()
		A.equal(1, Util:GetClassID("WARRIOR"))
		A.equal(11, Util:GetClassID("DRUID"))
		A.equal(nil, Util:GetClassID("NOTACLASS"))
	end)

	T.it("IsPandaren recognizes race ids", function()
		Util.LookupTableCache = {}
		A.is_true(Util:IsPandaren(24))
		A.is_true(Util:IsPandaren(26))
		A.is_false(Util:IsPandaren(1))
	end)

	T.it("DungeonToQuest offsets dungeon id", function()
		A.equal(9000123, Util:DungeonToQuest(123))
	end)

	T.it("GetTimestampFromCalendarTime converts calendar fields", function()
		local ts = Util:GetTimestampFromCalendarTime({
			year = 2026,
			month = 3,
			monthDay = 8,
			hour = 0,
			minute = 0,
		})
		A.equal(time({ year = 2026, month = 3, day = 8, hour = 0, min = 0, sec = 0 }), ts)
	end)

	T.it("GetExpansionWeek uses server time and weekly reset", function()
		WowStub.server_time = 1783363200 -- expansion start
		WowStub.seconds_until_weekly_reset = 0
		A.equal(0, Util:GetExpansionWeek(LE_EXPANSION_MIDNIGHT))

		-- One full week after start with zero remaining reset → week 1
		WowStub.server_time = 1783363200 + 7 * SECONDS_PER_DAY
		WowStub.seconds_until_weekly_reset = 0
		A.equal(1, Util:GetExpansionWeek(LE_EXPANSION_MIDNIGHT))

		-- Mid-week: ceil((elapsed + remaining_to_reset) / week)
		WowStub.server_time = 1783363200 + 3 * SECONDS_PER_DAY
		WowStub.seconds_until_weekly_reset = 4 * SECONDS_PER_DAY
		A.equal(1, Util:GetExpansionWeek(LE_EXPANSION_MIDNIGHT))
	end)
end)
