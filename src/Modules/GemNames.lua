-- Display names for the Japanese launcher. Gem data and saved builds use upstream names.
local GemNames = { japaneseNames = { } }

if os.getenv("POB2_JA_RUNTIME") == "1" then
	local file = io.open("Data/GemNamesJa.json", "r")
	if file then
		local names = require("dkjson").decode(file:read("*a"))
		file:close()
		if type(names) == "table" then
			GemNames.japaneseNames = names
		end
	end
end

function GemNames.Display(gem, name)
	if gem and (not name or name == gem.name) then
		return GemNames.japaneseNames[gem.id] or gem.name
	end
	return name
end

function GemNames.ExactMatch(gem, query)
	return gem.name:lower() == query or GemNames.JapaneseMatch(gem, query, 1)
end

function GemNames.JapaneseMatch(gem, query, rank)
	local name = GemNames.japaneseNames[gem.id]
	if not name then
		return false
	end
	name = name:lower()
	if rank == 1 then
		return name == query
	elseif rank == 3 then
		return name:sub(1, #query) == query
	elseif rank == 4 then
		return name:find(query, 1, true) ~= nil
	end
	return false
end

return GemNames
