-- CI-only addon loader. Parses WeeklyRewards.toc, recurses XML Script/Include
-- entries, and loads each Lua file with WoW's (addonName, namespace) varargs.
-- Skips GUI, Modules, embeds/Libs (not in repo), and NewItem (bag frames).

local ADDON_NAME = "WeeklyRewards"
local namespace = {}

local SKIP = {
	["Embeds.xml"] = true,
	["GUI/UI.xml"] = true,
	["Modules/Modules.xml"] = true,
	["Core/NewItem.lua"] = true,
}

local function normalize(p)
	return (p:gsub("\\", "/"))
end

local function is_test_file(p)
	return p:match("^tests/") ~= nil or p:match("^ci/") ~= nil
end

local function read_lines(path)
	local f, err = io.open(path, "r")
	if not f then
		error("cannot open " .. path .. ": " .. tostring(err), 0)
	end
	local lines = {}
	for line in f:lines() do
		lines[#lines + 1] = line
	end
	f:close()
	return lines
end

local REPO_ROOT
local load_one

local function load_xml(addon_xml)
	local xml_dir = addon_xml:match("(.+)/[^/]+$") or ""
	for _, line in ipairs(read_lines(REPO_ROOT .. "/" .. addon_xml)) do
		local f = line:match("<Script%s+file=['\"]([^'\"]+)['\"]") or line:match("<Include%s+file=['\"]([^'\"]+)['\"]")
		if f then
			local rel = (xml_dir == "" and "" or xml_dir .. "/") .. normalize(f)
			load_one(rel)
		end
	end
end

function load_one(addon_path)
	addon_path = normalize(addon_path)
	if SKIP[addon_path] or is_test_file(addon_path) then
		return
	end
	if addon_path:match("%.xml$") then
		return load_xml(addon_path)
	end

	local full = REPO_ROOT .. "/" .. addon_path
	local chunk, err = loadfile(full)
	if not chunk then
		io.stderr:write("loadfile failed: " .. full .. ": " .. tostring(err) .. "\n")
		os.exit(2)
	end
	local ok, runerr = pcall(chunk, ADDON_NAME, namespace)
	if not ok then
		io.stderr:write("execute failed: " .. full .. ": " .. tostring(runerr) .. "\n")
		os.exit(2)
	end
end

local function load_toc(toc_path)
	local in_debug = false
	for _, raw in ipairs(read_lines(REPO_ROOT .. "/" .. toc_path)) do
		local line = raw:gsub("\r$", ""):match("^%s*(.-)%s*$")
		if line == "" then
			-- blank
		elseif line:match("^#@debug@") then
			in_debug = true
		elseif line:match("^#@end%-debug@") then
			in_debug = false
		elseif line:sub(1, 1) == "#" then
			-- directive / comment
		elseif not in_debug then
			load_one(line)
		end
	end
end

local here = arg and arg[0] and arg[0]:match("(.-)[/\\][^/\\]+$") or "."
REPO_ROOT = here .. "/.."

load_toc("WeeklyRewards.toc")
return namespace
