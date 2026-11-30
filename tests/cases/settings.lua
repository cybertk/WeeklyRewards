local _, ns = ...
local T = ns.test
local Settings = ns.Settings
local A = T.assert

local function fresh_settings(defaults)
	_G.WeeklyRewardsSettingsTest = nil
	local s = { callbacks = {}, keysMonitored = {}, settings = nil }
	setmetatable(s, { __index = Settings })
	s:RegisterSettings("WeeklyRewardsSettingsTest", defaults or {})
	return s
end

T.describe("Settings", function()
	T.it("RegisterSettings fills missing defaults", function()
		local s = fresh_settings({
			windowScale = 1,
			minimap = { hide = false, lock = false },
		})
		A.equal(1, s:Get("windowScale"))
		A.same({ hide = false, lock = false }, s:Get("minimap"))
	end)

	T.it("RegisterSettings preserves existing values", function()
		_G.WeeklyRewardsSettingsTest = { windowScale = 1.5, minimap = { hide = true } }
		local s = { callbacks = {}, keysMonitored = {} }
		setmetatable(s, { __index = Settings })
		s:RegisterSettings("WeeklyRewardsSettingsTest", {
			windowScale = 1,
			minimap = { hide = false, lock = false },
		})
		A.equal(1.5, s:Get("windowScale"))
		A.equal(true, s:Get("minimap").hide)
		A.equal(false, s:Get("minimap").lock)
	end)

	T.it("Set notifies matching callbacks", function()
		local s = fresh_settings({ utilsFastLoot = false })
		local seen = {}
		s:RegisterCallback("^utils", function(owner, value, key)
			seen[#seen + 1] = { value = value, key = key }
		end, {})
		s:Set("utilsFastLoot", true)
		A.equal(1, #seen)
		A.equal(true, seen[1].value)
		A.equal("utilsFastLoot", seen[1].key)
	end)

	T.it("Set skips notify when value unchanged", function()
		local s = fresh_settings({ windowScale = 1 })
		local calls = 0
		s:RegisterCallback("windowScale", function()
			calls = calls + 1
		end, {})
		s:Set("windowScale", 1)
		A.equal(0, calls)
		s:Set("windowScale", 1.2)
		A.equal(1, calls)
	end)

	T.it("Toggle flips boolean", function()
		local s = fresh_settings({ windowBorder = true })
		s:Toggle("windowBorder")
		A.is_false(s:Get("windowBorder"))
		s:Toggle("windowBorder")
		A.is_true(s:Get("windowBorder"))
	end)

	T.it("MatchOption respects enabled and option predicate", function()
		local s = fresh_settings({
			feature = { enabled = true, option = "a" },
		})
		A.is_true(s:MatchOption("feature", {
			a = function()
				return true
			end,
		}))
		A.is_false(s:MatchOption("feature", {
			a = function()
				return false
			end,
		}))
		s:Get("feature").enabled = false
		A.is_false(s:MatchOption("feature", {
			a = function()
				return true
			end,
		}))
	end)
end)
