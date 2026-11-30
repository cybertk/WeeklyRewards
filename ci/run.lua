-- CI entry point.
--   1. Load WoW API stubs
--   2. Load WeeklyRewards via TOC loader (Core/DB/Util; skip GUI/Modules/embeds)
--   3. Load test framework + cases
--   4. Run suite; exit nonzero on failure
--
-- Run from repo root:  lua5.1 ci/run.lua
--                   or luajit ci/run.lua

local here = (arg[0]:match("(.-)[/\\][^/\\]+$") or ".")

dofile(here .. "/wow_stubs.lua")
local namespace = dofile(here .. "/loader.lua")

local function load_test(rel)
	local path = "tests/" .. rel
	local chunk, err = loadfile(path)
	if not chunk then
		io.stderr:write("loadfile failed: " .. path .. ": " .. tostring(err) .. "\n")
		os.exit(2)
	end
	local ok, runerr = pcall(chunk, "WeeklyRewards", namespace)
	if not ok then
		io.stderr:write("execute failed: " .. path .. ": " .. tostring(runerr) .. "\n")
		os.exit(2)
	end
end

load_test("framework.lua")
load_test("cases/util.lua")
load_test("cases/flags.lua")
load_test("cases/settings.lua")
load_test("cases/character_store.lua")
load_test("cases/reward.lua")
load_test("cases/progress.lua")
load_test("cases/migrate_db.lua")

local _, failed = namespace.test.run(print, nil, arg[1])
os.exit(failed == 0 and 0 or 1)
