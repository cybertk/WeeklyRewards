local _, ns = ...
local T = ns.test
local CharacterStore = ns.CharacterStore
local Character = ns.Character
local A = T.assert

local function make_store(chars)
	CharacterStore:SetCharacterTemplate(Character)
	CharacterStore:SetFlatField("progress")
	return CharacterStore:New(chars or {})
end

local function char(id, name, lastUpdate, progress)
	return {
		GUID = id,
		name = name,
		enabled = true,
		lastUpdate = lastUpdate or 0,
		progress = progress or {},
		level = 90,
	}
end

-- NegateIf(cmp, ascending=true) reverses natural order, so ascending=false is A→Z / low→high.
local function ensure_natural_order(store, field)
	store:SetSortOrder(field)
	local _, ascending = store:GetSortOrder()
	if ascending then
		store:SetSortOrder(field)
	end
end

T.describe("CharacterStore", function()
	T.it("SetSortOrder toggles ascending on same field", function()
		local store = make_store({})
		store:SetSortOrder("name")
		local field, ascending = store:GetSortOrder()
		A.equal("name", field)
		local first = ascending
		store:SetSortOrder("name")
		field, ascending = store:GetSortOrder()
		A.equal("name", field)
		A.equal(not first, ascending)
	end)

	T.it("ForEach sorts by lastUpdate with name as secondary", function()
		WowStub.player.guid = "a"
		local store = make_store({
			a = char("a", "Alpha", 100),
			b = char("b", "Beta", 100),
			c = char("c", "Charlie", 50),
		})
		store:SetSortOrder("name")
		ensure_natural_order(store, "name")
		store:SetSortOrder("lastUpdate")
		ensure_natural_order(store, "lastUpdate")

		local names = {}
		store:ForEach(function(ch)
			names[#names + 1] = ch.name
		end)
		-- natural lastUpdate: Charlie(50), then Alpha/Beta by secondary name
		A.same({ "Charlie", "Alpha", "Beta" }, names)
	end)

	T.it("ForEach filters disabled and sorts by name", function()
		WowStub.player.guid = "a"
		local store = make_store({
			a = char("a", "Zed", 1),
			b = char("b", "Amy", 2),
			c = char("c", "Hidden", 3),
		})
		store["c"].enabled = false
		ensure_natural_order(store, "name")

		local names = {}
		store:ForEach(function(ch)
			names[#names + 1] = ch.name
		end)
		A.same({ "Amy", "Zed" }, names)
	end)

	T.it("toggling ascending reverses ForEach order", function()
		-- Sorting reads CurrentPlayer(); pin GUID so no extra character is created.
		WowStub.player.guid = "a"
		local store = make_store({
			a = char("a", "Alpha", 1),
			b = char("b", "Beta", 2),
		})
		ensure_natural_order(store, "name")
		local forward = {}
		store:ForEach(function(ch)
			forward[#forward + 1] = ch.name
		end)

		store:SetSortOrder("name") -- toggle ascending
		local reverse = {}
		store:ForEach(function(ch)
			reverse[#reverse + 1] = ch.name
		end)
		A.same({ "Alpha", "Beta" }, forward)
		A.same({ "Beta", "Alpha" }, reverse)
	end)

	T.it("GetNumEnabledCharacters counts enabled plus current player", function()
		WowStub.player.guid = "Player-1-CURRENT"
		local store = make_store({
			["Player-1-CURRENT"] = char("Player-1-CURRENT", "Me", 1),
			["Player-1-OTHER"] = char("Player-1-OTHER", "Alt", 2),
			["Player-1-OFF"] = char("Player-1-OFF", "Off", 3),
		})
		store["Player-1-CURRENT"].enabled = false
		store["Player-1-OFF"].enabled = false
		A.equal(2, store:GetNumEnabledCharacters())
	end)

	T.it("RemoveCharacter deletes entry", function()
		local store = make_store({
			a = char("a", "Alpha", 1),
		})
		A.is_true(store:RemoveCharacter("a"))
		A.equal(nil, store.a)
		A.is_false(store:RemoveCharacter("a"))
	end)
end)
