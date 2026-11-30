-- Tiny shared test framework (adapted from myslot).
-- Loaded with (addonName, namespace) so cases share the addon namespace.

local _, namespace = ...

local T = {}
T._suites = {}
T._current = nil

function T.describe(name, fn)
	local suite = { name = name, tests = {} }
	table.insert(T._suites, suite)
	T._current = suite
	fn()
	T._current = nil
end

function T.it(name, fn)
	assert(T._current, "it() must be called inside describe()")
	table.insert(T._current.tests, { name = name, fn = fn })
end

local SKIP_MARKER = {}
function T.skip(reason)
	error({ _skip = SKIP_MARKER, reason = reason or "skipped" })
end

local function fmt(v)
	local tv = type(v)
	if tv == "string" then
		return string.format("%q", v)
	end
	if tv == "table" then
		local parts = {}
		for k, x in pairs(v) do
			parts[#parts + 1] = tostring(k) .. "=" .. fmt(x)
		end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return tostring(v)
end
T._fmt = fmt

local function deep_eq(a, b)
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for k, v in pairs(a) do
		if not deep_eq(v, b[k]) then
			return false
		end
	end
	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end
	return true
end
T.deep_eq = deep_eq

T.assert = {}
function T.assert.is_true(v, msg)
	if not v then
		error((msg or "expected true") .. " (got " .. fmt(v) .. ")", 2)
	end
end
function T.assert.is_false(v, msg)
	if v then
		error((msg or "expected false") .. " (got " .. fmt(v) .. ")", 2)
	end
end
function T.assert.equal(expected, actual, msg)
	if expected ~= actual then
		error((msg or "values differ") .. ": expected " .. fmt(expected) .. ", got " .. fmt(actual), 2)
	end
end
function T.assert.same(expected, actual, msg)
	if not deep_eq(expected, actual) then
		error((msg or "tables differ") .. ": expected " .. fmt(expected) .. ", got " .. fmt(actual), 2)
	end
end
function T.assert.not_nil(v, msg)
	if v == nil then
		error(msg or "expected non-nil", 2)
	end
end

local function default_printer(line)
	if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
		DEFAULT_CHAT_FRAME:AddMessage(line)
	else
		print(line)
	end
end

T._printer = default_printer
function T.log(...)
	local n = select("#", ...)
	local parts = {}
	for i = 1, n do
		parts[i] = tostring((select(i, ...)))
	end
	T._printer("         debug: " .. table.concat(parts, " "))
end

local function err_handler(e)
	if type(e) == "table" and e._skip == SKIP_MARKER then
		return e
	end
	return tostring(e) .. "\n" .. (debug and debug.traceback("", 2) or "")
end

local function record(state, suite, test, ok, err)
	if ok then
		state.passed = state.passed + 1
		state.printer("  ok   - " .. test.name)
	elseif type(err) == "table" and err._skip == SKIP_MARKER then
		state.skipped = state.skipped + 1
		state.printer("  skip - " .. test.name .. " (" .. tostring(err.reason) .. ")")
	else
		state.failed = state.failed + 1
		table.insert(state.failures, { suite = suite.name, name = test.name, err = err })
		state.printer("  FAIL - " .. test.name)
		for line in tostring(err):gmatch("[^\n]+") do
			state.printer("         " .. line)
		end
	end
end

function T.run(printer, on_done, filter)
	printer = printer or default_printer
	T._printer = printer
	filter = filter and filter:lower() or ""

	local state = {
		printer = printer,
		passed = 0,
		failed = 0,
		skipped = 0,
		selected = 0,
		failures = {},
	}

	local function matches(suite, test)
		if filter == "" then
			return true
		end
		local name = suite.name .. " " .. test.name
		return name:lower():find(filter, 1, true) ~= nil
	end

	local function suite_matches(suite)
		for _, test in ipairs(suite.tests) do
			if matches(suite, test) then
				return true
			end
		end
		return false
	end

	-- Sync path only (CI). No in-game async runner in this harness wave.
	assert(on_done == nil, "async T.run is not used in WeeklyRewards CI harness")

	for _, suite in ipairs(T._suites) do
		if suite_matches(suite) then
			printer("# " .. suite.name)
			for _, test in ipairs(suite.tests) do
				if matches(suite, test) then
					state.selected = state.selected + 1
					local ok, err = xpcall(test.fn, err_handler)
					record(state, suite, test, ok, err)
				end
			end
		end
	end
	printer(string.format("# %d passed, %d failed, %d skipped", state.passed, state.failed, state.skipped))
	return state.passed, state.failed, state.failures, state.selected
end

function T.reset()
	T._suites = {}
	T._current = nil
end

namespace.test = T
