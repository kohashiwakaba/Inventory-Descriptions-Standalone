---@diagnostic disable: param-type-mismatch
if not ModConfigMenu then return end

local function AnIndexOf(t, val)
	for k, v in ipairs(t) do
		if v == val then
			return k
		end
	end
	return 1
end

local function isKorean()
	return Options.Language == "kr"
end

local idesc = InventoryDescriptions
local MCM = ModConfigMenu

MCM.RemoveCategory("Inventory Desc")
MCM.AddTitle("Inventory Desc", "Inventory Descriptions")

if isKorean() then
MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return ""..idesc.version end)
MCM.AddText("Inventory Desc", function() return "by 리셰 / 코하시와카바" end)
MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return "이외의 모든 설정은" end)
MCM.AddText("Inventory Desc", function() return "EID의 설정을 따릅니다." end)
MCM.AddSpace("Inventory Desc")
else
MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return ""..idesc.version end)
MCM.AddText("Inventory Desc", function() return "by Richer-chan" end)
MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return "All other options follow" end)
MCM.AddText("Inventory Desc", function() return "options from External Item Descriptions" end)
MCM.AddSpace("Inventory Desc")
end

MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return isKorean() and "- 키 설정 -" or "- Keybinds -" end)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.KEYBIND_KEYBOARD,
		CurrentSetting = function()
			return idesc:getOptions("listkey")
		end,
		Display = function()
			local currentValue = idesc:getOptions("listkey")
			local displayString = isKorean() and "목록 토글키 : " or "List toggle key : "
			local key = isKorean() and "없음" or "None"
			if currentValue > -1 then
				key = isKorean() and "확인 불가" or "Unknown Key"
				if InputHelper.KeyboardToString[currentValue] then
					key = InputHelper.KeyboardToString[currentValue]
				end
			end
			displayString = displayString .. key
			return displayString
		end,
		Popup = function()

			local currentValue = idesc:getOptions("listkey")

			local goBackString = "back"
			if ModConfigMenu.Config.LastBackPressed then

				if InputHelper.KeyboardToString[ModConfigMenu.Config.LastBackPressed] then
					goBackString = InputHelper.KeyboardToString[ModConfigMenu.Config.LastBackPressed]
				end

			end

			local keepSettingString = ""
			if currentValue > -1 then

				local currentSettingString = nil
				if InputHelper.KeyboardToString[currentValue] then
					currentSettingString = InputHelper.KeyboardToString[currentValue]
				end

				keepSettingString = "This setting is currently set to \"" .. currentSettingString .. "\".$newlinePress this button to keep it unchanged.$newline$newline"

			end

			local deviceString = ""
			deviceString = "keyboard"

			return "Press a button on your " .. deviceString .. " to change this setting.$newline$newline" .. keepSettingString .. "Press \"" .. goBackString .. "\" to go back and clear this setting."

		end,
		PopupGfx = ModConfigMenu.PopupGfx.WIDE_SMALL,
		PopupWidth = 280,
		OnChange = function(current)
			if current then
				idesc:setOptions("listkey", current)
			end
		end,
		Info = function ()
			return isKorean() and
			{
				"현재 소지 중인 아이템을 출력시키는 InvDesc 목록을 표시하거나 숨기는 키를 설정합니다. (기본값 : F5)",
			}
			or
			{
				"Press to display list and descriptions for current held items(Default = F5 key)",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.KEYBIND_KEYBOARD,
		CurrentSetting = function()
			return idesc:getOptions("switchkey")
		end,
		Display = function()
			local currentValue = idesc:getOptions("switchkey")
			local displayString = isKorean() and "표시 모드 전환키 : " or "Mode switch key : "
			local key = isKorean() and "없음" or "None"
			if currentValue > -1 then
				key = isKorean() and "확인 불가" or "Unknown Key"
				if InputHelper.KeyboardToString[currentValue] then
					key = InputHelper.KeyboardToString[currentValue]
				end
			end
			displayString = displayString .. key
			return displayString
		end,
		Popup = function()

			local currentValue = idesc:getOptions("switchkey")

			local goBackString = "back"
			if ModConfigMenu.Config.LastBackPressed then

				if InputHelper.KeyboardToString[ModConfigMenu.Config.LastBackPressed] then
					goBackString = InputHelper.KeyboardToString[ModConfigMenu.Config.LastBackPressed]
				end

			end

			local keepSettingString = ""
			if currentValue > -1 then

				local currentSettingString = nil
				if InputHelper.KeyboardToString[currentValue] then
					currentSettingString = InputHelper.KeyboardToString[currentValue]
				end

				keepSettingString = "This setting is currently set to \"" .. currentSettingString .. "\".$newlinePress this button to keep it unchanged.$newline$newline"

			end

			local deviceString = ""
			deviceString = "keyboard"

			return "Press a button on your " .. deviceString .. " to change this setting.$newline$newline" .. keepSettingString .. "Press \"" .. goBackString .. "\" to go back and clear this setting."

		end,
		PopupGfx = ModConfigMenu.PopupGfx.WIDE_SMALL,
		PopupWidth = 280,
		OnChange = function(current)
			if current then
				idesc:setOptions("switchkey", current)
			end
		end,
		Info = function ()
			return isKorean() and {
				"InvDesc 목록의 표시 방식 전환키를 설정합니다. (기본값 : F6)",
				"해당 키로 목록의 표시 방식을 목록/격자 형식으로 전환합니다."
			} or {
				"Press to switch list mode of descriptions for current held items(Default = F6 key)",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.BOOLEAN,
		CurrentSetting = function()
			return idesc:getOptions("mouseaction")
		end,
		Display = function()
			local onOff = "False"
			if idesc:getOptions("mouseaction") then
				onOff = "True"
			end
			return (isKorean() and "마우스 컨트롤 : " or 'Mouse control: ') .. onOff
		end,
		OnChange = function(currentBool)
			idesc:setOptions("mouseaction", currentBool)
		end,
		Info = function ()
			return isKorean() and {
				"마우스 액션을 허용합니다.",
				"마우스 휠로 스크롤이 가능합니다.",
			} or {
				"Allows mouse action for list",
				"Wheels scroll list",
			}
		end
	}
)

MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return isKorean() and "- 표시 -" or "- Display -" end)
local historyModes = {"id", "history", "history_noicon"}
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return AnIndexOf(historyModes, idesc:getOptions("invpassivehistorymode"))
		end,
		Minimum = 1,
		Maximum = 3,
		ModifyBy = 1,
		Display = function()
			return (isKorean() and "아이템 표시 방식 : " or "Collectible Display: ") .. (idesc:getOptions("invpassivehistorymode") or "id")
		end,
		OnChange = function(current)
			idesc:setOptions("invpassivehistorymode", historyModes[current])
		end,
		Info = function ()
			return isKorean() and {
				"아이템 표시 순서를 변경합니다. (기본값 : id)",
				"noicon : 목록에서 획득 배열을 표시하지 않습니다.",
			} or {
				"Choose collectible order (Default = id)",
				"noicon : Don't show item pool icon for history",
			}
		end
	}
)

MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return idesc:getOptions("listoffset")
		end,
		Minimum = 100,
		Maximum = 600,
		ModifyBy = 10,
		Display = function()
			return (isKorean() and "가로 여백 : " or "List offset X: ") .. idesc:getOptions("listoffset")
		end,
		OnChange = function(current)
			idesc:setOptions("listoffset", current)
		end,
		Info = function ()
			return isKorean() and {
				"목록의 가로 여백을 설정합니다. (기본 : 200)",
			} or {
				"Right offset for list of items(Default = 200)",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return idesc:getOptions("listoffsety")
		end,
		Minimum = -100,
		Maximum = 200,
		ModifyBy = 2,
		Display = function()
			return (isKorean() and "세로 여백 : " or "List offset Y: ") .. idesc:getOptions("listoffsety")
		end,
		OnChange = function(current)
			idesc:setOptions("listoffsety", current)
		end,
		Info = function ()
			return isKorean() and {
				"목록의 세로 여백을 설정합니다. (기본 : 36)",
			} or {
				"Top offset for list of items(Default = 36)",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return idesc:getOptions("invdescgutterx")
		end,
		Minimum = -5,
		Maximum = 10,
		ModifyBy = 1,
		Display = function()
			return (isKorean() and "가로 간격 : " or "Item margin x: ") .. idesc:getOptions("invdescgutterx")
		end,
		OnChange = function(current)
			idesc:setOptions("invdescgutterx", current)
		end,
		Info = function ()
			return isKorean() and {
				"목록의 각 항목 당 가로 간격을 설정합니다. (기본 : 0)",
			} or {
				"Right offset for list of items(Default = 200)",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return idesc:getOptions("invdescguttery")
		end,
		Minimum = -5,
		Maximum = 10,
		ModifyBy = 1,
		Display = function()
			return (isKorean() and "세로 간격 : " or "Item margin y: ") .. idesc:getOptions("invdescguttery")
		end,
		OnChange = function(current)
			idesc:setOptions("invdescguttery", current)
		end,
		Info = function ()
			return isKorean() and {
				"목록의 각 항목 당 세로 간격을 설정합니다. (기본 : 0)",
			} or {
				"Y Margin list of items(Default = 0)",
			}
		end
	}
)

MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.BOOLEAN,
		CurrentSetting = function()
			return idesc:getOptions("invlistmode") == "grid"
		end,
		Display = function()
			return (isKorean() and "목록 표시 모드 : " or 'Display Mode: ') .. idesc:getOptions("invlistmode")
		end,
		OnChange = function(currentBool)
			idesc:setOptions("invlistmode", currentBool and "grid" or "list")
		end,
		Info = function ()
			return isKorean() and {
				"InvDesc 목록의 표시 방식을 설정합니다.",
				"list : 목록, grid : 격자",
			} or {
				"Set display mode in Inventory Descriptions.",
			}
		end
	}
)

MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return idesc:getOptions("invgridcolumn")
		end,
		Minimum = 3,
		Maximum = 10,
		ModifyBy = 1,
		Display = function()
			return (isKorean() and "격자 열 수 : " or "Grid columns: ") .. idesc:getOptions("invgridcolumn")
		end,
		OnChange = function(current)
			idesc:setOptions("invgridcolumn", current)
		end,
		Info = function ()
			return isKorean() and {
				"격자 모드일 때 한 줄에 표시되는 항목 수를 설정합니다. (기본 : 6)",
			} or {
				"Number of Columns for grid of items(Default = 6)",
			}
		end
	}
)
local initPositions = {"character", "collectible", "collectible_modded", "trinket"}
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return AnIndexOf(initPositions, idesc:getOptions("invinitcursor"))
		end,
		Minimum = 1,
		Maximum = 4,
		ModifyBy = 1,
		Display = function()
			return (isKorean() and "목록 표시 커서 : " or "Initial cursor: ") .. idesc:getOptions("invinitcursor")
		end,
		OnChange = function(current)
			idesc:setOptions("invinitcursor", initPositions[current])
		end,
		Info = function ()
			return isKorean() and {
				"InvDesc 목록을 표시할 때 초기 커서를 설정합니다. (기본값 : character)",
				"character : 캐릭터, collectible : 아이템",
				"collectible_modded : 모드 아이템, trinket : 장신구",
			} or {
				"Initial cursor position on list show (Default = character)",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.BOOLEAN,
		CurrentSetting = function()
			return idesc:getOptions("detailedinfo")
		end,
		Display = function()
			local onOff = "False"
			if idesc:getOptions("detailedinfo") then
				onOff = "True"
			end
			return (isKorean() and "추가 정보 : " or 'Detailed info: ') .. onOff
		end,
		OnChange = function(currentBool)
			idesc:setOptions("detailedinfo", currentBool)
		end,
		Info = function ()
			return isKorean() and {
				"알약/에덴/D8, 모드 시스템 등을 표시합니다.",
			} or {
				"Shows extra informations, such as Pill/Eden/D8 stats, or mod systems",
			}
		end
	}
)

local behaviors = {"slowdown", "normal", "nolist", "legacy"}
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return AnIndexOf(behaviors, idesc:getOptions("invonbattle"))
		end,
		Minimum = 1,
		Maximum = 4,
		ModifyBy = 1,
		Display = function()
			return (isKorean() and "백그라운드 행동 : " or "Background behavior: ") .. (idesc:getOptions("invonbattle") or "slowdown")
		end,
		OnChange = function(current)
			idesc:setOptions("invonbattle", behaviors[current])
		end,
		Info = function ()
			return isKorean() and {
				"목록 표시 행동을 설정합니다. (기본값 : slowdown)",
				"slowdown: 불릿타임, nolist: 적이 없을 때만, normal: 항상 표시, legacy: 구버전",
			} or {
				"List behavior (Default = slowdown)",
				"slowdown: Blue Archive-ish bullet time",
				"nolist : Disallow list on battle, normal : Always show list, legacy: time stop",
			}
		end
	}
)

MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return isKorean() and "- 스타일 -" or "- Styles -" end)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		Attribute = "frametype",
		CurrentSetting = function()
			return idesc:getOptions("frametype")
		end,
		Minimum = 0,
		Maximum = 79,
		ModifyBy = 1,
		Display = function()
			local focus = ModConfigMenu.GetCurrentFocus()
			--print((focus.category and focus.category.Name), (focus.subcategory and focus.subcategory.Name), (focus.option and focus.option.Attribute))
			if (focus.category and focus.category.Name == "Inventory Desc")
			--and (focus.subcategory and focus.subcategory.Name == "InvDesc")
			and (focus.option and focus.option.Attribute == "frametype")
			then
				
				idesc.state.demoTiles = true
			end
			return (isKorean() and "목록 아이콘 스타일 : " or "Frame Style: ") .. (idesc:getOptions("frametype") or 0)
		end,
		OnChange = function(current)
			idesc:setOptions("frametype", current)
		end,
		Info = {
			"",
		}
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.BOOLEAN,
		CurrentSetting = function()
			return idesc:getOptions("allowinnertext")
		end,
		Display = function()
			local onOff = "False"
			if idesc:getOptions("allowinnertext") then
				onOff = "True"
			end
			return (isKorean() and "프레임 내부 텍스트 : " or 'Frame text: ') .. onOff
		end,
		OnChange = function(currentBool)
			idesc:setOptions("allowinnertext", currentBool)
		end,
		Info = function ()
			return isKorean() and {
				"내부 텍스트를 표시합니다.",
				"각 항목 우상단에 아이템 번호 등이 표시됩니다.",
			} or {
				"Allows inner text for frame",
				"Shows various text such as collectible/trinket ids",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return idesc:getOptions("listdimmeralpha")
		end,
		Minimum = 0,
		Maximum = 1,
		ModifyBy = 0.05,
		Display = function()
			return (isKorean() and "플레이 화면 조절 : " or "Screen dim opacity: ") .. idesc:getOptions("listdimmeralpha")
		end,
		OnChange = function(current)
			idesc:setOptions("listdimmeralpha", current)
		end,
		Info = function ()
			return isKorean() and {
				"InvDesc 목록 표시 중일 때 플레이 화면이 어두워지는 강도를 설정합니다. (기본 : 0.5)",
			} or {
				"Opacity to dim game screen while showing the list (Default = 0.5)",
			}
		end
	}
)

MCM.AddSpace("Inventory Desc")
MCM.AddText("Inventory Desc", function() return isKorean() and "- 사운드 -" or "- Sounds -" end)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.BOOLEAN,
		CurrentSetting = function()
			return idesc:getOptions("invtogglesound")
		end,
		Display = function()
			local onOff = "False"
			if idesc:getOptions("invtogglesound") then
				onOff = "True"
			end
			return (isKorean() and "목록 토글 사운드 : " or "Toggle Sound: ") .. onOff
		end,
		OnChange = function(currentBool)
			idesc:setOptions("invtogglesound", currentBool)
		end,
		Info = function ()
			return isKorean() and {
				"InvDesc 목록 활성/비활성화 시 특수 사운드가 출력됩니다.",
			} or {
				"Allow list toggle sound from Inventory Descriptions",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.NUMBER,
		CurrentSetting = function()
			return idesc:getOptions("invtogglevolume")
		end,
		Minimum = 0,
		Maximum = 4,
		ModifyBy = 0.1,
		Display = function()
			return (isKorean() and "토글 사운드 음량 : " or "Toggle Sound volume: ") .. idesc:getOptions("invtogglevolume")
		end,
		OnChange = function(currentNum)
			idesc:setOptions("invtogglevolume", currentNum)
			SFXManager():Stop(SoundEffect.SOUND_PLOP)
			SFXManager():Play(idesc.SOUND_LIST_ON, idesc:getOptions("invtogglevolume") or 2)
		end,
		Info = function ()
			return isKorean() and {
				"목록 토글 사운드의 음량을 설정합니다. (기본 : 2)",
			} or {
				"Adjust volume for Inventory Descriptions toggle sounds",
			}
		end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
			Type = ModConfigMenu.OptionType.BOOLEAN,
			CurrentSetting = function()
				return idesc:getOptions("invloopsound")
			end,
			Display = function()
				local onOff = "False"
				if idesc:getOptions("invloopsound") then
					onOff = "True"
				end
				return (isKorean() and "목록 루프 사운드 : " or "Loop Sound: ") .. onOff
			end,
			OnChange = function(currentBool)
				idesc:setOptions("invloopsound", currentBool)
			end,
			Info = function ()
				return isKorean() and {
					"InvDesc 목록 활성 중일 때 특수 사운드가 출력됩니다.",
				} or {
					"Allow list loop sound from Inventory Descriptions",
					"Only active while list is on",
				}
			end
	}
)
MCM.AddSetting(
	"Inventory Desc",
	{
			Type = ModConfigMenu.OptionType.NUMBER,
			CurrentSetting = function()
				return idesc:getOptions("invloopvolume")
			end,
			Minimum = 0,
			Maximum = 4,
			ModifyBy = 0.1,
			Display = function()
				return (isKorean() and "루프 사운드 음량 : " or "Loop Sound volume: ") .. idesc:getOptions("invloopvolume")
			end,
			OnChange = function(currentNum)
				idesc:setOptions("invloopvolume", currentNum)
			end,
			Info = function ()
				return isKorean() and {
					"목록 루프 사운드의 음량을 설정합니다. (기본 : 2)",
				} or {
					"Adjust volume for Inventory Descriptions loop sounds",
					"Only active while list is on",
				}
			end
	}
)

MCM.AddSpace("Inventory Desc")
MCM.AddSetting(
	"Inventory Desc",
	{
		Type = ModConfigMenu.OptionType.BOOLEAN,
		CurrentSetting = function() return true end,
		Display = function()
			return (isKorean() and "--! INVDESC 단축키 제거 !--" or "--! DISABLE INVDESC HOTKEY !--")
		end,
		OnChange = function(current)
			idesc:setOptions("listkey", -1)
			idesc:setOptions("switchkey", -1)
		end,
		Info = function ()
			return isKorean() and {
				"이 모드의 모든 단축키를 제거합니다.",
			} or {
				"Press this to disable Inventory Descriptions hotkeys",
			}
		end
	}
)








