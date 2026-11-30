local _, ns = ...
local T = ns.test
local Flags = ns.Flags
local A = T.assert

local function fresh_flags(changes)
	_G.WeeklyRewardsFlagsTest = nil
	-- Re-init on a dedicated saved-variable name so suites don't share state.
	local f = { callbacks = {}, atlas = Flags.atlas, data = nil }
	setmetatable(f, { __index = Flags })
	f:Init("WeeklyRewardsFlagsTest", changes or {})
	return f
end

T.describe("Flags", function()
	T.it("Init merges changes with higher revision", function()
		local f = fresh_flags({
			{ r = 1, rewards = { "a" } },
			{ r = 2, rewards = { "b" }, dragTip = true },
		})
		A.equal(2, f.data.r)
		A.same({ "a", "b" }, f.data.rewards)
		A.is_true(f.data.dragTip)
	end)

	T.it("Init skips changes at or below saved revision", function()
		_G.WeeklyRewardsFlagsTest = { r = 2, rewards = { "kept" } }
		local f = { callbacks = {}, atlas = Flags.atlas }
		setmetatable(f, { __index = Flags })
		f:Init("WeeklyRewardsFlagsTest", {
			{ r = 1, rewards = { "old" } },
			{ r = 2, rewards = { "same" } },
			{ r = 3, rewards = { "new" } },
		})
		A.equal(3, f.data.r)
		A.same({ "kept", "new" }, f.data.rewards)
	end)

	T.it("Set / IsSet / Clear for boolean flags", function()
		local f = fresh_flags({})
		A.is_false(f:IsSet("dragTip"))
		f:Set("dragTip")
		A.is_true(f:IsSet("dragTip"))
		f:Clear("dragTip")
		A.is_false(f:IsSet("dragTip"))
	end)

	T.it("IsSet / Clear work for list membership", function()
		local f = fresh_flags({ { r = 1, rewards = { "x", "y" } } })
		A.is_true(f:IsSet("rewards", "x"))
		A.is_false(f:IsSet("rewards", "z"))
		f:Clear("rewards", "x")
		A.is_false(f:IsSet("rewards", "x"))
		A.is_true(f:IsSet("rewards", "y"))
		f:Clear("rewards", "y")
		A.is_false(f:IsSet("rewards"))
	end)

	T.it("IsAnySet checks field values against flag list", function()
		local f = fresh_flags({ { r = 1, rewards = { "alpha", "beta" } } })
		A.is_true(f:IsAnySet("rewards", { { id = "alpha" }, { id = "gamma" } }, "id"))
		A.is_false(f:IsAnySet("rewards", { { id = "gamma" } }, "id") == true)
	end)

	T.it("Clear invokes registered callback", function()
		local f = fresh_flags({})
		local called = 0
		f:Set("dragTip")
		f:InvokeAndRegisterCallback("dragTip", function()
			called = called + 1
		end)
		A.equal(1, called, "callback fires on register with current value")
		f:Clear("dragTip")
		A.equal(2, called)
	end)
end)
