local idesc = RicherInventoryDescriptions ---@class InventoryDescriptions|ModReference

if not ImGui.ElementExists("_richer_core") then
	ImGui.CreateMenu("_richer_core", Options.Language == "kr" and "\u{f7ec} 리셰쨩" or "\u{f7ec} Richer-chan") -- ImGui menu init
	ImGui.AddElement("_richer_core", "richer_d", ImGuiElement.MenuItem, Options.Language == "kr" and "\u{f005} 말랑말랑" or "\u{f005} Fuwafuwa")

	ImGui.CreateWindow("richer_dw", Options.Language == "kr" and "\u{f005} 말랑말랑" or "\u{f005} Fuwafuwa")
	ImGui.LinkWindowToElement("richer_dw", "richer_d")
	ImGui.AddTabBar("richer_dw", "richer_dwt")
end

ImGui.AddTab("richer_dwt", "richer_d_idesc", "\u{f2a1} InvDesc")
ImGui.AddElement("richer_d_idesc", "richer_d_idesc_all", ImGuiElement.CollapsingHeader, Options.Language == "kr" and "전체 요소" or "All elems")
ImGui.AddElement("richer_d_idesc", "richer_d_idesc_vanilla", ImGuiElement.CollapsingHeader, Options.Language == "kr" and "순정 요소" or "Vanilla elems")
ImGui.AddElement("richer_d_idesc", "richer_d_idesc_modded", ImGuiElement.CollapsingHeader, Options.Language == "kr" and "모드 요소" or "Modded elems")

local nodesToCheck = {
	XMLNode.ITEM,
	XMLNode.TRINKET,
	XMLNode.CARD,
	XMLNode.PILL,
}

function idesc:ModsLoaded_DebugArea()
	local mods = {
		--[[
		[sourceid] = {
			[XMLNode.ITEM] = true,
			[XMLNode.TRINKET] = true,
			[XMLNode.CARD] = true,
			[XMLNode.PILL] = true,
		}
		]]
	}
	for _, node in ipairs(nodesToCheck) do
		for i = 1, XMLData.GetNumEntries(node) do
			local xmlData = XMLData.GetEntryByOrder(node, i)
			if xmlData then
				local mod = xmlData.sourceid
				if mod ~= "BaseGame" then
					mods[mod] = mods[mod] or {}
					mods[mod][node] = true
				end
			end
		end
	end

	local items = Isaac.GetItemConfig():GetCollectibles().Size
	
	-- 전체 요소
	ImGui.AddElement("richer_d_idesc_all", "richer_d_idesc_all_dx", ImGuiElement.Text, Options.Language == "kr" and "표시: " or "Show: ")
	ImGui.AddElement("richer_d_idesc_all", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_all", "richer_d_idesc_all_items", Options.Language == "kr" and "\u{f005} 아이템" or "\u{f005} Collectibles", function (_)
		ImGui.Hide()
		idesc:tti(1, Isaac.GetItemConfig():GetCollectibles().Size + 1, nil, function (collectibleType)
			return true
		end)
	end)
	ImGui.AddElement("richer_d_idesc_all", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_all","richer_d_idesc_all_trinkets", Options.Language == "kr" and "\u{f005} 장신구" or "\u{f005} Trinkets", function (_)
		ImGui.Hide()
		idesc:ttt(1, Isaac.GetItemConfig():GetTrinkets().Size + 1, nil, nil, function (trinketType)
			return true
		end)
	end)
	ImGui.AddElement("richer_d_idesc_all", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_all","richer_d_idesc_all_cards", Options.Language == "kr" and "\u{f43c} 카드" or "\u{f43c} Cards", function (_)
		ImGui.Hide()
		idesc:ttc(1, Isaac.GetItemConfig():GetCards().Size + 1, nil, function (card)
			return true
		end)
	end)
	ImGui.AddElement("richer_d_idesc_all", '', ImGuiElement.SameLine, '')
	ImGui.AddElement("richer_d_idesc_all", '', ImGuiElement.Text, '')
	
	-- 순정 요소
	ImGui.AddElement("richer_d_idesc_vanilla", "richer_d_idesc_vanilla_dx", ImGuiElement.Text, Options.Language == "kr" and "표시: " or "Show: ")
	ImGui.AddElement("richer_d_idesc_vanilla", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_vanilla", "richer_d_idesc_vanilla_items", Options.Language == "kr" and "\u{f005} 아이템" or "\u{f005} Collectibles", function (_)
		ImGui.Hide()
		idesc:tti(1, Isaac.GetItemConfig():GetCollectibles().Size + 1, nil, function (collectibleType)
			local xmlItemData = XMLData.GetEntryById(XMLNode.ITEM, collectibleType)
			if xmlItemData then
				return xmlItemData.sourceid == "BaseGame"
			end
		end)
	end)
	ImGui.AddElement("richer_d_idesc_vanilla", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_vanilla","richer_d_idesc_vanilla_trinkets", Options.Language == "kr" and "\u{f005} 장신구" or "\u{f005} Trinkets", function (_)
		ImGui.Hide()
		idesc:ttt(1, Isaac.GetItemConfig():GetTrinkets().Size + 1, nil, nil, function (trinketType)
			local xmlItemData = XMLData.GetEntryById(XMLNode.TRINKET, trinketType)
			if xmlItemData then
				return xmlItemData.sourceid == "BaseGame"
			end
		end)
	end)
	ImGui.AddElement("richer_d_idesc_vanilla", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_vanilla","richer_d_idesc_vanilla_cards", Options.Language == "kr" and "\u{f43c} 카드" or "\u{f43c} Cards", function (_)
		ImGui.Hide()
		idesc:ttc(1, Isaac.GetItemConfig():GetCards().Size + 1, nil, function (card)
			local xmlItemData = XMLData.GetEntryById(XMLNode.CARD, card)
			if xmlItemData then
				return xmlItemData.sourceid == "BaseGame"
			end
		end)
	end)
	ImGui.AddElement("richer_d_idesc_vanilla", '', ImGuiElement.SameLine, '')
	ImGui.AddElement("richer_d_idesc_vanilla", '', ImGuiElement.Text, '')

	-- 모드 요소
	ImGui.AddElement("richer_d_idesc_modded", "richer_d_idesc_modded_dx", ImGuiElement.Text, Options.Language == "kr" and "표시: " or "Show: ")
	ImGui.AddElement("richer_d_idesc_modded", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_modded", "richer_d_idesc_modded_items", Options.Language == "kr" and "\u{f005} 아이템" or "\u{f005} Collectibles", function (_)
		ImGui.Hide()
		idesc:tti(1, Isaac.GetItemConfig():GetCollectibles().Size + 1, nil, function (collectibleType)
			local xmlItemData = XMLData.GetEntryById(XMLNode.ITEM, collectibleType)
			if xmlItemData then
				return xmlItemData.sourceid ~= "BaseGame"
			end
		end)
	end)
	ImGui.AddElement("richer_d_idesc_modded", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_modded","richer_d_idesc_modded_trinkets", Options.Language == "kr" and "\u{f005} 장신구" or "\u{f005} Trinkets", function (_)
		ImGui.Hide()
		idesc:ttt(1, Isaac.GetItemConfig():GetTrinkets().Size + 1, nil, nil, function (trinketType)
			local xmlItemData = XMLData.GetEntryById(XMLNode.TRINKET, trinketType)
			if xmlItemData then
				return xmlItemData.sourceid ~= "BaseGame"
			end
		end)
	end)
	ImGui.AddElement("richer_d_idesc_modded", '', ImGuiElement.SameLine, '')
	ImGui.AddButton("richer_d_idesc_modded","richer_d_idesc_modded_cards", Options.Language == "kr" and "\u{f43c} 카드" or "\u{f43c} Cards", function (_)
		ImGui.Hide()
		idesc:ttc(1, Isaac.GetItemConfig():GetCards().Size + 1, nil, function (card)
			local xmlItemData = XMLData.GetEntryById(XMLNode.CARD, card)
			if xmlItemData then
				return xmlItemData.sourceid ~= "BaseGame"
			end
		end)
	end)
	ImGui.AddElement("richer_d_idesc_modded", '', ImGuiElement.SameLine, '')
	ImGui.AddElement("richer_d_idesc_modded", '', ImGuiElement.Text, '')

	for sourceid, v in pairs(mods) do
		local xmlData = XMLData.GetModById(sourceid)
		--print(sourceid, xmlData.name, xmlData.realdirectory)
		ImGui.AddElement("richer_d_idesc", "richer_d_idesc_mod_"..sourceid, ImGuiElement.CollapsingHeader, xmlData.name)
		--ImGui.AddElement("richer_d_idesc_mod_"..sourceid, "richer_d_idesc_mod_dx_"..sourceid, ImGuiElement.Text, "dir: "..xmlData.realdirectory)
		ImGui.AddElement("richer_d_idesc_mod_"..sourceid, "richer_d_idesc_mod_dx_"..sourceid, ImGuiElement.Text, Options.Language == "kr" and "표시: " or "Show: ")
		--ImGui.SetSize("richer_d_idesc_mod_dx_"..sourceid, 200, 0)
		ImGui.AddElement("richer_d_idesc_mod_"..sourceid, '', ImGuiElement.SameLine, '')
		if v[XMLNode.ITEM] then
			ImGui.AddButton("richer_d_idesc_mod_"..sourceid, "richer_d_idesc_items_"..sourceid, Options.Language == "kr" and "\u{f005} 아이템" or "\u{f005} Collectibles", function (_)
				ImGui.Hide()
				idesc:tti(1, Isaac.GetItemConfig():GetCollectibles().Size + 1, nil, function (collectibleType)
					local xmlItemData = XMLData.GetEntryById(XMLNode.ITEM, collectibleType)
					if xmlItemData then
						return xmlItemData.sourceid == sourceid
					end
				end)
			end)
			ImGui.AddElement("richer_d_idesc_mod_"..sourceid, '', ImGuiElement.SameLine, '')
		end
		if v[XMLNode.TRINKET] then
			ImGui.AddButton("richer_d_idesc_mod_"..sourceid,"richer_d_idesc_trinkets_"..sourceid, Options.Language == "kr" and "\u{f005} 장신구" or "\u{f005} Trinkets", function (_)
				ImGui.Hide()
				idesc:ttt(1, Isaac.GetItemConfig():GetTrinkets().Size + 1, nil, nil, function (trinketType)
					local xmlItemData = XMLData.GetEntryById(XMLNode.TRINKET, trinketType)
					if xmlItemData then
						return xmlItemData.sourceid == sourceid
					end
				end)
			end)
			ImGui.AddElement("richer_d_idesc_mod_"..sourceid, '', ImGuiElement.SameLine, '')
		end
		if v[XMLNode.CARD] then
			ImGui.AddButton("richer_d_idesc_mod_"..sourceid,"richer_d_idesc_cards_"..sourceid, Options.Language == "kr" and "\u{f43c} 카드" or "\u{f43c} Cards", function (_)
				ImGui.Hide()
				idesc:ttc(1, Isaac.GetItemConfig():GetCards().Size + 1, nil, function (card)
					local xmlItemData = XMLData.GetEntryById(XMLNode.CARD, card)
					if xmlItemData then
						return xmlItemData.sourceid == sourceid
					end
				end)
			end)
			ImGui.AddElement("richer_d_idesc_mod_"..sourceid, '', ImGuiElement.SameLine, '')
		end
		if v[XMLNode.PILL] then
			
		end
		ImGui.AddElement("richer_d_idesc_mod_"..sourceid, '', ImGuiElement.SameLine, '')
		ImGui.AddElement("richer_d_idesc_mod_"..sourceid, '', ImGuiElement.Text, '')
	end
end

function idesc:ModsReloaded_DebugArea(mod)
end
idesc:AddCallback(ModCallbacks.MC_POST_MODS_LOADED, idesc.ModsLoaded_DebugArea)

--[[ 
-- Test item entries
ImGui.AddElement("richer_d_idesc", "", ImGuiElement.SeparatorText, "\u{f005} 아이템 목록")
ImGui.AddButton("richer_d_idesc","richer_d_idesc_items", "순정", function (_)
	ImGui.Hide()
	idesc:tti(1, CollectibleType.NUM_COLLECTIBLES - 1)
end)
ImGui.AddElement('richer_d_idesc', '', ImGuiElement.SameLine, '')
ImGui.AddButton("richer_d_idesc","richer_d_idesc_moditems", "모드", function (_)
	ImGui.Hide()
	idesc:tti(CollectibleType.NUM_COLLECTIBLES, Isaac.GetItemConfig():GetCollectibles().Size + 1)
end)
ImGui.SetHelpmarker("richer_d_idesc_moditems", "실행 시 콘솔 창이 닫힙니다.\n주의 : 일부 미공개 항목 스포일러가 등장할 수 있습니다.")

-- Test trinket entries
ImGui.AddElement("richer_d_idesc", "", ImGuiElement.SeparatorText, "\u{f005} 장신구 목록")
ImGui.AddButton("richer_d_idesc","richer_d_idesc_trinkets", "순정", function (_)
	ImGui.Hide()
	idesc:ttt(1, TrinketType.NUM_TRINKETS - 1)
end)
ImGui.AddElement('richer_d_idesc', '', ImGuiElement.SameLine, '')
ImGui.AddButton("richer_d_idesc","richer_d_idesc_modtrinkets", "모드", function (_)
	ImGui.Hide()
	idesc:ttt(TrinketType.NUM_TRINKETS, Isaac.GetItemConfig():GetTrinkets().Size + 1)
end)
ImGui.SetHelpmarker("richer_d_idesc_modtrinkets", "실행 시 콘솔 창이 닫힙니다.\n주의 : 일부 미공개 항목 스포일러가 등장할 수 있습니다.")

-- Test card entries
ImGui.AddElement("richer_d_idesc", "", ImGuiElement.SeparatorText, "\u{f43c} 카드 목록")
ImGui.AddButton("richer_d_idesc","richer_d_idesc_cards", "순정", function (_)
	ImGui.Hide()
	idesc:ttc(1, Card.NUM_CARDS - 1)
end)
ImGui.AddElement('richer_d_idesc', '', ImGuiElement.SameLine, '')
ImGui.AddButton("richer_d_idesc","richer_d_idesc_modcards", "모드", function (_)
	ImGui.Hide()
	idesc:ttc(Card.NUM_CARDS, Isaac.GetItemConfig():GetCards().Size + 1)
end)
ImGui.SetHelpmarker("richer_d_idesc_modcards", "실행 시 콘솔 창이 닫힙니다.\n주의 : 일부 미공개 항목 스포일러가 등장할 수 있습니다.")
 ]]