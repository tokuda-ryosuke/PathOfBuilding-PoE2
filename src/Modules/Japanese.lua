local Japanese = { }

local portableMarker = io.open("Data/JapanesePortable", "r")
local enabled = portableMarker ~= nil or os.getenv("POB2_JA_RUNTIME") == "1"
if portableMarker then
	portableMarker:close()
end

function Japanese.LoadCatalog(fileName)
	if enabled then
		local file = io.open("Data/" .. fileName .. ".json", "r")
		if file then
			local catalog = require("dkjson").decode(file:read("*a"))
			file:close()
			if type(catalog) == "table" then
				return catalog
			end
		end
	end
	return { }
end

return Japanese
