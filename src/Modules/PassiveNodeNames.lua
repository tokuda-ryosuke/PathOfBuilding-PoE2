local Japanese = require("Modules.Japanese")
local PassiveNodeNames = { catalog = Japanese.LoadCatalog("PassiveNodesJa") }

local function matchTranslation(entries, id, englishName)
	local translation = entries and entries[tostring(id)]
	if translation and translation.english == englishName then
		return translation
	end
end

function PassiveNodeNames.LookupVariant(option, spec)
	local tree = PassiveNodeNames.catalog[spec.treeVersion]
	return tree and matchTranslation(tree.overrides, option.effectId, option.dn or option.name)
end

function PassiveNodeNames.Lookup(node, spec)
	local tree = PassiveNodeNames.catalog[spec.treeVersion]
	local override = spec.hashOverrides and spec.hashOverrides[node.id]
	local translation = tree and override and override.variantEffectId
		and matchTranslation(tree.overrides, override.variantEffectId, node.dn)
	if translation then
		return translation
	end
	return tree and matchTranslation(tree.nodes, node.id, node.dn)
end

function PassiveNodeNames.Display(node, spec)
	local translation = PassiveNodeNames.Lookup(node, spec)
	return translation and translation.name or node.dn or node.name
end

return PassiveNodeNames
