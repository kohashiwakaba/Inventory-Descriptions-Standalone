---@diagnostic disable: duplicate-doc-field, duplicate-doc-alias, assign-type-mismatch, return-type-mismatch, missing-fields

local currentStrVersion = "v3.0 2026-12-25"
local currentVersion = 30000

if InventoryDescriptions then
	if currentVersion <= InventoryDescriptions.intversion then
		return
	end
end

local game = Game()
local _debug = false

local idesc = RegisterMod("Inventory Descriptions", 1) ---@class InventoryDescriptions|ModReference
InventoryDescriptions = idesc
RicherInventoryDescriptions = idesc

idesc.version = currentStrVersion
idesc.intversion = currentVersion

local saveManager = include("idesc_richer-chan.save_manager")
saveManager.Init(idesc, true, true)

---@type Sprite
idesc.BackgroundSprite = Sprite()
idesc.BackgroundSprite:Load("gfx/ui/wakaba_idesc_menu.anm2", true)
idesc.BackgroundSprite:SetFrame("Idle",0)

---@type Sprite
idesc.IconBgSprite = Sprite()
idesc.IconBgSprite:Load("gfx/ui/wakaba_idesc_menu.anm2", true)
idesc.IconBgSprite:SetFrame("ItemIcon",0)

---@type Sprite
idesc.IconBg2Sprite = Sprite()
idesc.IconBg2Sprite:Load("gfx/ui/wakaba_idesc3_frames.anm2", true)
idesc.IconBg2Sprite:SetFrame("Base",0)
idesc.IconBg2Sprite:SetOverlayFrame("Top",0)

---@type Font
idesc.cf = Font() -- init font object
idesc.cf:Load("font/luaminioutlined.fnt") -- load a font into the font object

idesc.SOUND_LIST_ON = Isaac.GetSoundIdByName("invdesc_list_on")
idesc.SOUND_LIST_OFF = Isaac.GetSoundIdByName("invdesc_list_off")
idesc.SOUND_LIST_LOOP = Isaac.GetSoundIdByName("invdesc_list_loop")

---@class InventoryDescEntries
---@field Entries InventoryDescEntry[]

---@class InventoryDescEntry
---@field RenderType? InventoryDescType
---@field Type integer|EntityType
---@field Variant integer
---@field SubType integer
---@field AllowModifiers? boolean|function @Default true
---@field Lemegeton? boolean
---@field InitCursorPos? boolean
---@field IsHidden? boolean|function
---@field Frame? string|integer|function -- legacy frame
---@field Frame2? string|InventoryDescColorEntry|function -- frame used by invdesc 3.0+
---@field Icon? string|function
---@field Color? string|function
---@field LeftIcon? string|function
---@field ExtraIcon? string|function
---@field InnerText? string|integer|function
---@field IconRenderOffset? Vector
---@field ListPrimaryTitle? string|function
---@field ListSecondaryTitle? string|function
---@field OverrideDesc? EID_DescObj
---@field Entity? Entity
---@field EntityConfig? EntityConfigEntity|EntityConfigPlayer
---@field CachedSprite? Sprite
---@field ModName? string
---@field MouseDetectionStart? Vector
---@field MouseDetectionEnd? Vector
---@field Action? function(player:EntityPlayer|nil):UseActiveItemResultFlag, integer?

---@enum InventoryDescType
local idescEntryType = {
	PLAYER = "players",
	CURSE = "curses",
	COLLECTIBLE = "collectibles",
	TRINKET = "trinkets",
	CARD = "cards",
	PILL = "pills",
	BESITARY = "besitary",
	ENTITY = "entity",
}
InventoryDescType = idescEntryType

local idescFrame = {
	IDLE = 0,
	NORMAL = 0,
	ISAAC = 3,
	SATAN = 4,
	BLUEBABY = 5,
	LAMB = 6,
	BOSSRUSH = 7,
	HUSH = 8,
	CHALLENGE = 9,
	MEGASATAN = 10,
	GREED = 11,
	DELIRIUM = 12,
	MOTHER = 13,
	BEAST = 14,
	SELECT = 17,
	LEMEGETON = 18,
	QUALITY0 = 20,
	QUALITY1 = 21,
	QUALITY2 = 22,
	QUALITY3 = 23,
	QUALITY4 = 24,
	QUALITY5 = 25,
	QUALITY6 = 26,
}
InventoryDescFrame = idescFrame

local idescColor = {
	DEFAULT = 0,
	FIRE = 1,
	ORANGE = 1,
	PURPLE = 2,
	CYAN = 3,
	LIME = 4,
	STONE = 5,
	GRAY = 6,
	BROWN = 7,
	RED = 8,
	DARK_BLUE = 10,
	YELLOW = 12,
	VIOLET = 13,
	BLUE = 14,
	CRIMSON = 15,
	GREEN = 16,
}
InventoryDescColor = idescColor

local idescBackground = {
	DIM_SCREEN = 0,
}
InventoryDescBackground = idescBackground

---@enum InvDescEIDType
local idescEIDType = {
	PLAYER = -997,
	CURSE = -998,
	COLLECTIBLE = EntityType.ENTITY_PICKUP,
	TRINKET = EntityType.ENTITY_PICKUP,
	CARD = EntityType.ENTITY_PICKUP,
	PILL = EntityType.ENTITY_PICKUP,
	RICHER = -996,
	CATALOG = -995,
	TRANSFORMATION = -994,
	STATUS = -1020,
	SYSTEM = -990,
}
InvDescEIDType = idescEIDType

---@enum InvDescEIDVariant
local idescEIDVariant = {
	DEFAULT = -1,
	MOD_SYSTEM = 1,
	RICHER_UNIFORM = 4,
}
InvDescEIDVariant = idescEIDVariant

local idescVar = -1

idesc.options = {
	listoffset = 200,
	listkey = Keyboard.KEY_F5,
	switchkey = Keyboard.KEY_F6,
	idleicon = 0, -- unused
	selicon = 17, -- unused
	lemegetonicon = 18, -- unused
	q0icon = 20, -- unused
	q1icon = 21, -- unused
	q2icon = 22, -- unused
	q3icon = 23, -- unused
	q4icon = 24, -- unused
	q5icon = 25, -- unused
	q6icon = 26, -- unused
	invplayerinfos = true,
	invcurses = true,
	invcollectibles = true,
	invactives = true,
	invtrinkets = true,
	invpocketitems = true,
	invlistmode = "list",
	invgridcolumn = 6,
	invinitcursor = "character",
	listdimmeralpha = 0.5,
	listoffsety = 36,
	invdescgutterx = 0,
	invdescguttery = 0,
	invtogglesound = true,
	invtogglevolume = 2,
	invloopsound = false,
	invloopvolume = 2,
	-- 3.0 additions
	frametype = 0,
	invonbattle = "slowdown",
	invpassivehistorymode = "id",
	mouseaction = true,
	detailedinfo = true,
	allowinnertext = true,
}
include("idesc_richer-chan.mcm")
include("idesc_richer-chan.imgui")

if _wakaba then

	wakaba.INVDESC_TYPE_PLAYER = -997
	wakaba.INVDESC_TYPE_CURSE = -998
	wakaba.INVDESC_RICHER_UNIFORM = -996
	wakaba.INVDESC_VARIANT = -1

	_debug = wakaba.Flags.debugInvDescList
end

--#region state data and functions
local istate = {
	showList = false,
	maxCollectibleID = Isaac.GetItemConfig():GetCollectibles().Size - 1,
	maxTrinketID = Isaac.GetItemConfig():GetTrinkets().Size - 1,
	allowmodifiers = true,
	lists = {
		playernotes = {},
		items = {},
		curses = {},
		collectibles = {},
		lemegetonwisps = {},
		trinkets = {},
		cards = {},
		pills = {},
	},
	listprops = {
		name = nil,
		displayName1 = nil,
		displayName2 = nil,
		screenx = EID:getScreenSize().X,
		screeny = EID:getScreenSize().Y,
		max = 1,
		current = 1,
		offset = 0,
		allowmodifiers = true,
		listonly = false,
		listmode = "grid",
		gridcolumn = 6,
	},
	savedtimer = nil,
	lastMousePos = Vector(0,0),
	lastMouseMove = 0,
	demoTiles = false,
	descScrollOffset = 0,
}
idesc.state = istate
--#endregion

--#region defaults and blacklists
idesc.defaults = {}
idesc.defaults.collectibles = {
	[PlayerType.PLAYER_CAIN] = {CollectibleType.COLLECTIBLE_LUCKY_FOOT},
	[PlayerType.PLAYER_EVE] = {CollectibleType.COLLECTIBLE_WHORE_OF_BABYLON, CollectibleType.COLLECTIBLE_DEAD_BIRD},
	[PlayerType.PLAYER_SAMSON] = {CollectibleType.COLLECTIBLE_BLOODY_LUST},
	[PlayerType.PLAYER_LAZARUS] = {CollectibleType.COLLECTIBLE_LAZARUS_RAGS},
	[PlayerType.PLAYER_LAZARUS2] = {CollectibleType.COLLECTIBLE_ANEMIC},
	--[PlayerType.PLAYER_THELOST] = {CollectibleType.COLLECTIBLE_HOLY_MANTLE},
	[PlayerType.PLAYER_LILITH] = {CollectibleType.COLLECTIBLE_INCUBUS, CollectibleType.COLLECTIBLE_CAMBION_CONCEPTION},
	[PlayerType.PLAYER_BETHANY] = {CollectibleType.COLLECTIBLE_BOOK_OF_VIRTUES},
	[PlayerType.PLAYER_SAMSON_B] = {CollectibleType.COLLECTIBLE_BERSERK},
	[PlayerType.PLAYER_AZAZEL_B] = {CollectibleType.COLLECTIBLE_HEMOPTYSIS},
	[PlayerType.PLAYER_LILITH_B] = {CollectibleType.COLLECTIBLE_GELLO},
}
idesc.defaults.trinkets = {
	[PlayerType.PLAYER_BLUEBABY] = {TrinketType.TRINKET_LIL_LARVA},
}

idesc.blacklists = {}
idesc.blacklists.collectibles = {}
idesc.blacklists.trinkets = {}

idesc.entryset = {
	collectibles = {Type = 5, Variant = 100},
	trinkets = {Type = 5, Variant = 350},
	cards = {Type = 5, Variant = 300},
}

--#endregion

--#region local functions and variables

EID.InlineIcons["InvDescMainIcon"] = function(_)
	EID._NextIconModifier = function(sprite)
		sprite.Color = Color(1, 1, 1, 1, 0, 0, 0)
	end
	return {"Blank", 0, 0, 0}
end

local kts = {}

for key,num in pairs(Keyboard) do

	local keyString = key

	local keyStart, keyEnd = string.find(keyString, "KEY_")
	keyString = string.sub(keyString, keyEnd+1, string.len(keyString))

	keyString = string.gsub(keyString, "_", " ")

	kts[num] = keyString

end

local inputready = true

local function getOffset()
	return Options.HUDOffset or 1
end

local function initList()
end

local function isDiff(x, y, x2, y2)
	if math.ceil(x / 1) ~= math.ceil(x2 / 1) then
		return true
	end
	if math.ceil(y / 1) ~= math.ceil(y2 / 1) then
		return true
	end
	return false
end

local function getListCount()
	local x = EID:getScreenSize().X
	local y = EID:getScreenSize().Y
	local validcount = math.ceil((y - getOffset() * 27) / ((EID.lineHeight + 1) * 2) ) - 3
	return validcount
end

local function merge(t1, t2)
	for k,v in ipairs(t2) do
		 table.insert(t1, v)
	end
	return t1
end

local function has (tab, val)
	for index, value in ipairs(tab) do
		if value == val then
			return true
		end
	end
	return false
end

local function getMaxCurseId(curse)
	local maxloop = 0
	while curse > 0 do
		maxloop = maxloop + 1
		curse = math.floor(curse / 2)
	end
	return maxloop
end

local function split(str, delimiter)
	local result = {}
	-- The pattern '([^' .. delimiter .. ']+)' matches one or more characters
	-- that are NOT the delimiter.
	for part in string.gmatch(str, "([^" .. delimiter .. "]+)") do
		table.insert(result, part)
	end
	return result
end

---@param keyString string
---@return number?
---@return number?
---@return number?
---@return string
local function spliceKey(keyString)
	local r = split(keyString, ".")
	local s = {}
	for i, k in ipairs(r) do
		s[i] = tonumber(k)
	end
	return s[1], s[2], s[3], keyString
end

--#endregion

--#region basic api functions

function idesc:isListActive()
	return istate.showList
end

function idesc:getListPropName()
	return istate.listprops.name or "basic"
end

function idesc:setListPropName(name)
	istate.listprops.name = name
end

function idesc:getDisplayNames()
	return {
		DisplayName1 = istate.listprops.displayName1,
		DisplayName2 = istate.listprops.displayName2,
	}
end

function idesc:setDisplayNames(n1, n2)
	istate.listprops.displayName1 = n1
	istate.listprops.displayName2 = n2
end

function idesc:addDefault(category, target, entry)
	if not idesc.defaults[category] then
		idesc.defaults[category] = {}
	end
	if not idesc.defaults[category][target] then
		idesc.defaults[category][target] = {}
	end
	table.insert(idesc.defaults[category][target], entry)
end

function idesc:removeDefault(category, target, entry)
	if not idesc.defaults[category] or not idesc.defaults[category][target] then
		return
	end
	for i, e in ipairs(idesc.defaults[category][target]) do
		if e == entry then
			table.remove(idesc.defaults[category][target], i)
			break
		end
	end
end

function idesc:addBlacklist(category, target, entry)
	if not idesc.blacklists[category] then
		idesc.blacklists[category] = {}
	end
	if not idesc.blacklists[category][target] then
		idesc.blacklists[category][target] = {}
	end
	table.insert(idesc.blacklists[category][target], entry)
end

function idesc:hasBlacklist(category, target, entry)
	if not idesc.blacklists[category] or not idesc.blacklists[category][target] then
		return false
	end
	for i, e in ipairs(idesc.blacklists[category][target]) do
		if e == entry then
			return true
		end
	end
	return false
end

function idesc:removeBlacklist(category, target, entry)
	if not idesc.blacklists[category] or not idesc.blacklists[category][target] then
		return
	end
	for i, e in ipairs(idesc.blacklists[category][target]) do
		if e == entry then
			table.remove(idesc.blacklists[category][target], i)
			break
		end
	end
end

---@param e Entity|EntityRef
---@return EntityConfigEntity?
function idesc:getEntityConfig(e)
	local eConf = EntityConfig.GetEntity(e.Type, e.Variant, e.SubType)
	return eConf
end

--#endregion

--#region frame stuff

---@class InventoryDescColorEntry
---@field Base? integer
---@field Top? integer
---@field Back? integer

---@type table<string, InventoryDescColorEntry|fun(entry:InventoryDescEntry):InventoryDescColorEntry>
local frameProperties = {
	HIGHLIGHT = { Base = 0, Top = 0, Back = 0, },
	CORE = { Base = 10, Top = 10, Back = 0, },
	PLAYER = { Base = 10, Top = 10, Back = 0, },
	DEFAULT = { Base = 10, Top = 10, Back = 0, },
	CURSE = { Base = 10, Top = 13, Back = 0, },
	VOID = { Base = 6, Top = 10, Back = 0, },
	MOD_SYSTEM = { Base = 10, Top = 10, Back = 0, },
	QUALITY0 = { Base = 5, Top = 5, Back = 0, },
	QUALITY1 = { Base = 16, Top = 4, Back = 0, },
	QUALITY2 = { Base = 14, Top = 3, Back = 0, },
	QUALITY3 = { Base = 13, Top = 2, Back = 0, },
	QUALITY4 = { Base = 11, Top = 1, Back = 0, },
	QUALITY5 = { Base = 6, Top = 6, Back = 0, },
	QUALITY6 = { Base = 10, Top = 6, Back = 0, },
	QUALITY_MINUS = { Base = 9, Top = 9, Back = 0, },
	QUALITY_OVER = { Base = 12, Top = 12, Back = 0, },
	TRINKET_NORMAL = { Base = 6, Top = 6, Back = 0, },
	TRINKET_GOLDEN = { Base = 12, Top = 12, Back = 0, },
	LEMEGETON = { Base = 13, Top = 10, Back = 0, },
	VIRTUES = { Base = 14, Top = 10, Back = 0, },
	TRANSFORMATION = { Base = 5, Top = 3, Back = 0, },
	-- wakaba props below
	MAIJIMA = { Base = 14, Top = 0, Back = 0, },
	WATER_FLAME = { Base = 13, Top = 0, Back = 0, },
	CLEAR_FILE = { Base = 6, Top = 0, Back = 0, },
	BIG_SISTER = { Base = 14, Top = 0, Back = 0, },
	DOUBLE_DREAMS = { Base = 6, Top = 0, Back = 0, },
}
frameProperties.COLLECTIBLE = function(entry)
	local item = entry.SubType
	local quality = tonumber(EID.itemConfig:GetCollectible(tonumber(item)).Quality)
	if quality == 0 then
		return frameProperties.QUALITY0
	elseif quality == 1 then
		return frameProperties.QUALITY1
	elseif quality == 2 then
		return frameProperties.QUALITY2
	elseif quality == 3 then
		return frameProperties.QUALITY3
	elseif quality == 4 then
		return frameProperties.QUALITY4
	elseif quality == 5 then
		return frameProperties.QUALITY5
	elseif quality == 6 then
		return frameProperties.QUALITY6
	elseif quality < 0 then
		return frameProperties.QUALITY_MINUS
	else
		return frameProperties.QUALITY_OVER
	end
end
frameProperties.TRINKET = function(entry)
	if entry.IsGolden then
		return frameProperties.TRINKET_GOLDEN
	else
		return frameProperties.TRINKET_NORMAL
	end
end
InvDescFrameProps = frameProperties

---@type InventoryDescColorEntry[]
local demoFrames = {
	frameProperties.HIGHLIGHT,
	frameProperties.QUALITY0,
	frameProperties.QUALITY1,
	frameProperties.QUALITY2,
	frameProperties.QUALITY3,
	frameProperties.QUALITY4,
	frameProperties.QUALITY5,
	frameProperties.QUALITY6,
	frameProperties.LEMEGETON,
	frameProperties.VIRTUES,
}

local legacyToFrame2 = {
	idleicon = frameProperties.DEFAULT,
	selicon = frameProperties.HIGHLIGHT,
	lemegetonicon = frameProperties.LEMEGETON,
	q0icon = frameProperties.QUALITY0,
	q1icon = frameProperties.QUALITY1,
	q2icon = frameProperties.QUALITY2,
	q3icon = frameProperties.QUALITY3,
	q4icon = frameProperties.QUALITY4,
	q5icon = frameProperties.QUALITY5,
	q6icon = frameProperties.QUALITY6,
}

---@param entry InventoryDescEntry
---@param isHighlighted? boolean
---@return InventoryDescColorEntry
function idesc:getFrame2(entry, isHighlighted)
	if isHighlighted then
		return frameProperties.HIGHLIGHT
	end
	if entry and entry.Frame2 then
		local res = { Base = 10, Top = 10, Back = 0, }
		local frame2 = entry.Frame2
		if type(frame2) == "string" then
			local framedata = frameProperties[frame2]
			if framedata then
				if type(framedata) == "function" then
					return framedata(entry)
				else
					return framedata
				end
			end
		elseif type(frame2) == "table" then
			res = frame2
		elseif type(frame2) == "function" then
			res = frame2(entry)
		end
		res.Base = res.Base or 10
		res.Top = res.Top or 10
		res.Back = res.Back or 0
		return res
	elseif entry and entry.Frame then
		for name, frameProps in pairs(legacyToFrame2) do
			if idesc.options[name] == entry.Frame then
				return frameProps
			end
		end
	end
	return frameProperties.DEFAULT
end

---@param entry InventoryDescEntry
---@param isHighlighted boolean
---@param renderPos Vector
function idesc:renderFrame2(entry, isHighlighted, renderPos)
	local res = idesc:getFrame2(entry, isHighlighted)
	idesc.IconBg2Sprite:ReplaceSpritesheet(2, "gfx/ui/wakaba/invdesc/panel_"..res.Back..".png", true)
	idesc.IconBg2Sprite:ReplaceSpritesheet(0, "gfx/ui/wakaba/invdesc/border_"..res.Base..".png", true)
	idesc.IconBg2Sprite:ReplaceSpritesheet(1, "gfx/ui/wakaba/invdesc/deco_"..res.Top..".png", true)

	local design = idesc:getOptions("frametype") ---@cast design integer
	idesc.IconBg2Sprite:SetFrame("Base", design)
	idesc.IconBg2Sprite:SetOverlayFrame("Top", design)

	idesc.IconBg2Sprite.Scale = Vector(EID.Scale / 3, EID.Scale / 3)
	idesc.IconBg2Sprite.Color = Color(1, 1, 1, EID.Config["Transparency"], 0, 0, 0)
	idesc.IconBg2Sprite:Render(renderPos, Vector(0,0), Vector(0,0))

	entry.MouseDetectionStart = (renderPos)
	entry.MouseDetectionEnd = (renderPos + (Vector(64, 64) * Vector(EID.Scale / 3, EID.Scale / 3)))
end

--#endregion

--#region background stuff



--#endregion

--#region insert descriptions here

local idsynced = false
idesc.descriptions = {
	en_us = {},
}
idesc.richer_descriptions = {}
--example. check idesc_richer-chan/descriptions.lua
include("idesc_richer-chan.descriptions.en_us")
include("idesc_richer-chan.descriptions.ko_kr")

function idesc:initWakabaDescriptions()
	if not idsynced then
		for key, itemDesc in pairs(idesc.richer_descriptions["en_us"]) do
			local d = itemDesc._descType
			local n = itemDesc.Name
			local t, v, s, fallback = spliceKey(key)
			--print(t, v, s, d, n)

			if not (t and v and s) then
			elseif d == "transformation_vanilla" then
			elseif d == "transformation" then
			elseif d == "collectible" then
			elseif d == "trinket" then
			elseif d == "curse" or d == "curse_vanilla" then
				EID:AddIconToObject(idescEIDType.CURSE, idescEIDVariant.DEFAULT, s, itemDesc.Icon)
			end
		end
		idsynced = true
	end

	local conf = Isaac.GetItemConfig()
	for lang, wakabaDescTables in pairs(idesc.richer_descriptions) do
		for key, itemDesc in pairs(wakabaDescTables) do
			for k, v in pairs(itemDesc) do
				if type(itemDesc[k]) == "string" then
					itemDesc[k] = string.gsub(itemDesc[k], "#$", "")
				end
			end
			local d = itemDesc._descType
			local n = itemDesc.Name
			local t, v, s, fallback = spliceKey(key)
			if not (t and v and s) then
			elseif d == "transformation" then
				local formDesc = itemDesc.Description
				EID:addEntity(t, v, s, n, formDesc, lang)
				EID:createTransformation(itemDesc.TransKey, n, lang)
				EID:AddIconToObject(t, v, s, itemDesc.Icon or itemDesc.TransKey)
				EID.descriptions[lang].custom[t .. "." .. v .. "." .. s][4] = d.ModName
			elseif d == "player_vanilla" then
				-- Inventory Desc
				local idDesc = itemDesc.Description
				EID:addEntity(InvDescEIDType.PLAYER, idescEIDVariant.DEFAULT, s, n, idDesc, lang)
				--print("EID:addEntity(",wakaba.INVDESC_TYPE_PLAYER,", ",wakaba.INVDESC_VARIANT,", ",s,", ",n,", ",idDesc,", ",lang,")")
			elseif d == "player" then
				-- Reminder Desc
				local shortDesc = itemDesc.Short
				EID:addCharacterInfo(s, shortDesc, n, lang)
				-- Birthright
				local brDesc = itemDesc.Birthright
				EID:addBirthright(s, brDesc, n, lang)
				-- Inventory Desc
				local idDesc = itemDesc.Description
				EID:addEntity(InvDescEIDType.PLAYER, idescEIDVariant.DEFAULT, s, n, idDesc, lang)
				EID.descriptions[lang].custom[InvDescEIDType.PLAYER .. "." .. idescEIDVariant.DEFAULT .. "." .. s][4] = d.ModName
			elseif d == "collectible_vanilla" then
			elseif d == "collectible" then
			elseif d == "trinket_vanilla" then
			elseif d == "trinket" then
			elseif d == "card" then
			elseif d == "pill" then
			elseif d == "curse" or d == "curse_vanilla" then
				local desc = itemDesc.Description
				EID:addEntity(InvDescEIDType.CURSE, idescEIDVariant.DEFAULT, s, n, desc, lang)
			elseif d == "familiar" then
			elseif d == "itempool" then
			else
			end
		end
	end
end

idesc:AddCallback(ModCallbacks.MC_POST_SAVESLOT_LOAD, idesc.initWakabaDescriptions)

---Recommended to manage descriptions into external files / 별도의 설명 파일에서 관리하는 것을 추천
--[[
	- Adding player descriptions / 플레이어 설명 추가
	local playerType = player:GetPlayerType()
	EID:addEntity(InvDescEIDType.PLAYER, InvdescEIDVariant.DEFAULT, playerType, "PlayerName", "Player Descriptions", "en_us")
]]
--[[
	- Adding curse descriptions / 저주 설명 추가
	local curse = 1 << (Isaac.GetCurseIdByName("Curse of Flames!") - 1)
	EID:addEntity(InvDescEIDType.CURSE, InvdescEIDVariant.DEFAULT, curse, "CurseName", "Curse Descriptions", "en_us")

	- Adding curse icons, if available / 저주 아이콘 추가
	- "CurseCustom" is used as "{{CurseCustom}}" on EID descriptions
	local curse = 1 << (Isaac.GetCurseIdByName("Curse of Flames!") - 1)
	EID:AddIconToObject(InvDescEIDType.CURSE, InvdescEIDVariant.DEFAULT, curse, "CurseCustom")
]]

--#endregion

--#region link description here

-- Default item links for characters
-- Innate items through Hidden Item Manager are not needed to link.
-- Only items that not detectable for player:HasCollectible() are needed to link.
-- idesc:addDefault(idescEntryType.COLLECTIBLE, PlayerType.PLAYER_ISAAC, CollectibleType.COLLECTIBLE_SAD_ONION)
-- idesc:addDefault(idescEntryType.TRINKET, PlayerType.PLAYER_ISAAC, TrinketType.TRINKET_SWALLOWED_PENNY)

-- 캐릭터별 기본 아이템 링크
-- Hidden Item Manager로 추가된 내장 패시브는 불필요,
-- 'lua 상으로 해당 패시브를 소지하지 않는 판정'일 때만 추가
-- 예시 :	와카바 모드의 축복은 별개로 구현되어 있는 능력이라 링크가 필요하지만,
--				player:HasCollectible로 감지되는 히든 능력의 경우 자동으로 추가되므로 링크 불필요
-- 모드 서순 고려하여 REPENTOGON 사용 시 ModCallbacks.MC_POST_MODS_LOADED에, 미사용 시 ModCallbacks.MC_POST_GAME_STARTED에 추가

--#endregion

--#region

--#endregion

--#region

---@return InventoryDescEntry[]
function idesc:getPlayers()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	for i = 0, game:GetNumPlayers() - 1 do
		local player = Isaac.GetPlayer(i)
		local entryIndex = player:GetPlayerType()
		if not has(ei, entryIndex) then
			---@type InventoryDescEntry
			local entry = {
				Type = idescEIDType.PLAYER,
				Variant = idescVar,
				SubType = entryIndex,
				Frame2 = "PLAYER",
				Icon = "{{Player"..entryIndex.."}}",
				IconRenderOffset = Vector(-16.5, 1),
				InitCursorPos = (idesc:getOptions("invinitcursor") == "character"),
			}
			if (player:GetPlayerType() == PlayerType.PLAYER_EDEN or player:GetPlayerType() == PlayerType.PLAYER_EDEN_B) then
				local desc = EID:getDescriptionObj(idescEIDType.PLAYER, idescVar, entryIndex, nil, false)
				local edenDesc = desc.Description
				local function color(s)
					local stat = math.floor(s * 100) / 100
					return (s < 0) and ("{{ColorRed}}" .. stat) or ("{{ColorLime}}" .. stat)
				end
				edenDesc = edenDesc .. "#{{IND}} {{SpeedSmall}} " .. color(player:GetEdenSpeed())
				edenDesc = edenDesc .. "#{{IND}} {{TearsSmall}} " .. color(player:GetEdenFireDelay())
				edenDesc = edenDesc .. "#{{IND}} {{DamageSmall}} " .. color(player:GetEdenDamage())
				edenDesc = edenDesc .. "#{{IND}} {{RangeSmall}} " .. color(player:GetEdenRange())
				edenDesc = edenDesc .. "#{{IND}} {{ShotspeedSmall}} " .. color(player:GetEdenShotSpeed())
				edenDesc = edenDesc .. "#{{IND}} {{LuckSmall}} " .. color(player:GetEdenLuck())
				desc.Description = edenDesc
				desc.Icon = nil

				---@type InventoryDescEntry
				entry = {
					Type = idescEIDType.PLAYER,
					Variant = idescVar,
					SubType = entryIndex,
					Frame2 = "PLAYER",
					Icon = "{{Player"..entryIndex.."}}",
					IconRenderOffset = Vector(-16.5, 1),
					InitCursorPos = (idesc:getOptions("invinitcursor") == "character"),
					OverrideDesc = desc,
				}
			end
			table.insert(entries, entry)
			table.insert(ei, entryIndex)
		end
	end
	return entries
end

function idesc:getDefaults()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	for i = 0, game:GetNumPlayers() - 1 do
		local player = Isaac.GetPlayer(i)
		local entryIndex = player:GetPlayerType()
		if not has(ei, entryIndex) then
			table.insert(ei, entryIndex)
		end
	end
	for category, datas in pairs(idesc.defaults) do
		local entrySet = idesc.entryset[category]
		local ci = {}
		for _, eix in ipairs(ei) do
			if datas[eix] then
				for _, v in ipairs(datas[eix]) do
					if not has(ci, v) then
						---@type InventoryDescEntry
						local entry = {
							Type = entrySet.Type,
							Variant = entrySet.Variant,
							SubType = v,
							Frame2 = "DEFAULT",
							InnerText = "ST",
						}
						table.insert(entries, entry)
						table.insert(ci, v)
					end
				end
			end
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getHeldActives()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	for i = 0, game:GetNumPlayers() - 1 do
		local player = Isaac.GetPlayer(i)
		local playerType = player:GetPlayerType()
		for s = 0, 3 do
			local entryIndex = player:GetActiveItem(s)
			if entryIndex > 0 and not has(ei, entryIndex) then
				local quality = tonumber(EID.itemConfig:GetCollectible(tonumber(entryIndex)).Quality)
				---@type InventoryDescEntry
				local entry = {
					Type = idescEIDType.COLLECTIBLE,
					Variant = PickupVariant.PICKUP_COLLECTIBLE,
					SubType = entryIndex,
					Frame2 = "COLLECTIBLE",
					LeftIcon = "{{Quality"..quality.."}}",
					InnerText = entryIndex,
				}
				table.insert(entries, entry)
				table.insert(ei, entryIndex)
			end
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getVoidedActives()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	for i = 0, game:GetNumPlayers() - 1 do
		ei = {}
		local player = Isaac.GetPlayer(i)
		local playerType = player:GetPlayerType()
		local voided = player:GetVoidedCollectiblesList()
		for _, entryIndex in ipairs(voided) do
			if entryIndex > 0 and not has(ei, entryIndex) then
				local quality = tonumber(EID.itemConfig:GetCollectible(tonumber(entryIndex)).Quality)
				---@type InventoryDescEntry
				local entry = {
					Type = idescEIDType.COLLECTIBLE,
					Variant = PickupVariant.PICKUP_COLLECTIBLE,
					SubType = entryIndex,
					Frame2 = "VOID",
					LeftIcon = "{{Player"..player:GetPlayerType().."}}",
					ExtraIcon = "{{Collectible"..CollectibleType.COLLECTIBLE_VOID.."}}",
					InnerText = "void",
				}
				table.insert(entries, entry)
				table.insert(ei, entryIndex)
			end
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getHeldCards()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	for i = 0, game:GetNumPlayers() - 1 do
		local player = Isaac.GetPlayer(i)
		local playerType = player:GetPlayerType()
		for s = 0, 3 do
			local entryIndex = player:GetCard(s)
			if entryIndex > 0 and not has(ei, entryIndex) and not idesc:hasBlacklist("cards", playerType, entryIndex) then
				---@type InventoryDescEntry
				local entry = {
					Type = idescEIDType.CARD,
					Variant = PickupVariant.PICKUP_TAROTCARD,
					SubType = entryIndex,
					Frame2 = "DEFAULT",
					InnerText = "k"..entryIndex,
				}
				table.insert(entries, entry)
				table.insert(ei, entryIndex)
			end
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getHeldPills()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	for i = 0, game:GetNumPlayers() - 1 do
		local player = Isaac.GetPlayer(i)
		local playerType = player:GetPlayerType()
		for s = 0, 3 do
			local entryIndex = player:GetPill(s)
			if entryIndex > 0 and not has(ei, entryIndex) then
				---@type InventoryDescEntry
				local entry = {
					Type = idescEIDType.PILL,
					Variant = PickupVariant.PICKUP_PILL,
					SubType = entryIndex,
					Frame2 = "DEFAULT",
					IsHidden = not game:GetItemPool():IsPillIdentified(entryIndex),
					InnerText = "p"..game:GetItemPool():GetPillEffect(entryIndex, player),
				}
				table.insert(entries, entry)
				table.insert(ei, entryIndex)
			end
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getPassives()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	if idesc:getOptions("invpassivehistorymode") ~= "id" then
		for i = 0, game:GetNumPlayers() - 1 do
			local player = Isaac.GetPlayer(i)
			local playerType = player:GetPlayerType()
			local historyList = player:GetHistory():GetCollectiblesHistory()
			for j, history in ipairs(historyList) do
				local entryIndex = history:GetItemID()
				if not history:IsTrinket() and entryIndex > 0 and player:HasCollectible(entryIndex) and not idesc:hasBlacklist("collectibles", playerType, entryIndex) then
					local quality = tonumber(EID.itemConfig:GetCollectible(tonumber(entryIndex)).Quality)
					local modifiers = entryIndex == CollectibleType.COLLECTIBLE_BIRTHRIGHT
					---@type InventoryDescEntry
					local entry = {
						Type = idescEIDType.COLLECTIBLE,
						Variant = PickupVariant.PICKUP_COLLECTIBLE,
						SubType = entryIndex,
						AllowModifiers = modifiers,
						Frame2 = "COLLECTIBLE",
						LeftIcon = "{{Quality"..quality.."}}",
						InnerText = entryIndex,
						ExtraIcon = (idesc:getOptions("invpassivehistorymode") ~= "history_noicon" and EID.ItemPoolTypeToMarkup[history:GetItemPoolType()]),
						ItemPoolType = history:GetItemPoolType(),
						InitCursorPos = (idesc:getOptions("invinitcursor") == "collectible" or idesc:getOptions("invinitcursor") == "collectible_modded"),
					}
					table.insert(entries, entry)
					table.insert(ei, entryIndex)
				end
			end
		end
	else
		local passives = EID:GetAllPassiveItems()
		for i = 0, game:GetNumPlayers() - 1 do
			local player = Isaac.GetPlayer(i)
			local playerType = player:GetPlayerType()
			for j, entryIndex in ipairs(passives) do
				if entryIndex > 0 and player:HasCollectible(entryIndex) and not has(ei, entryIndex) and not idesc:hasBlacklist("collectibles", playerType, entryIndex) then
					local onlyTrue = player:HasCollectible(entryIndex, true)
					local hasWisp = false
					if not onlyTrue then
						local wisps = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, FamiliarVariant.ITEM_WISP, entryIndex, false, false)
						for _, e in ipairs(wisps) do
							local f = e:ToFamiliar()
							if f and GetPtrHash(f.Player) == GetPtrHash(player) then
								hasWisp = true
							end
						end
					end
					if onlyTrue or not hasWisp then
						local quality = tonumber(EID.itemConfig:GetCollectible(tonumber(entryIndex)).Quality)
						local modifiers = entryIndex == CollectibleType.COLLECTIBLE_BIRTHRIGHT
						---@type InventoryDescEntry
						local entry = {
							Type = idescEIDType.COLLECTIBLE,
							Variant = PickupVariant.PICKUP_COLLECTIBLE,
							SubType = entryIndex,
							AllowModifiers = modifiers,
							Frame2 = "COLLECTIBLE",
							LeftIcon = "{{Quality"..quality.."}}",
							InnerText = entryIndex,
							InitCursorPos = (onlyTrue and ((idesc:getOptions("invinitcursor") == "collectible") or (entryIndex >= 732 and idesc:getOptions("invinitcursor") == "collectible_modded"))),
						}
						table.insert(entries, entry)
						table.insert(ei, entryIndex)
					end
				end
			end
		end
	end
	return entries
end

local trinketsAll = nil
local function getAllTrinkets()
	if trinketsAll then
		return trinketsAll
	end
	trinketsAll = {}

	for i = 1, Isaac.GetItemConfig():GetTrinkets().Size - 1 do
		local config = EID.itemConfig:GetTrinket(i)
		if config ~= nil then
			table.insert(trinketsAll, i)
		end
	end
	return trinketsAll
end

---@return InventoryDescEntry[]
function idesc:getTrinkets()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	local trinkets = getAllTrinkets()
	for i = 0, game:GetNumPlayers() - 1 do
		local player = Isaac.GetPlayer(i)
		local playerType = player:GetPlayerType()
		for j, entryIndex in ipairs(trinkets) do
			if entryIndex > 0 and player:HasTrinket(entryIndex) and not has(ei, entryIndex) and not idesc:hasBlacklist("trinkets", playerType, entryIndex) then
				---@type InventoryDescEntry
				local entry = {
					Type = idescEIDType.TRINKET,
					Variant = PickupVariant.PICKUP_TRINKET,
					SubType = entryIndex,
					InnerText = entryIndex,
					Frame2 = "TRINKET",
					IsGolden = player:HasGoldenTrinket(entryIndex) or false,
					InitCursorPos = (idesc:getOptions("invinitcursor") == "trinket"),
				}
				table.insert(entries, entry)
				table.insert(ei, entryIndex)
			end
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getItemWisps()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	local wisps = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, FamiliarVariant.ITEM_WISP, -1, false, false)
	for _, e in ipairs(wisps) do
		local entryIndex = e.SubType
		if entryIndex > 0 and not has(ei, entryIndex) then
			---@type InventoryDescEntry
			local entry = {
				Type = idescEIDType.COLLECTIBLE,
				Variant = PickupVariant.PICKUP_COLLECTIBLE,
				SubType = entryIndex,
				Frame2 = "LEMEGETON",
				ExtraIcon = "{{Collectible"..CollectibleType.COLLECTIBLE_LEMEGETON.."}}",
			}
			table.insert(entries, entry)
			table.insert(ei, entryIndex)
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getVirtuesWisps()
	local ei = {}
	local entries = {} ---@type InventoryDescEntry[]
	local wisps = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, FamiliarVariant.WISP, -1, false, false)
	for _, e in ipairs(wisps) do
		local entryIndex = e.SubType
		if entryIndex > 0 and not has(ei, entryIndex) then
			---@type InventoryDescEntry
			local entry = {
				Type = idescEIDType.COLLECTIBLE,
				Variant = PickupVariant.PICKUP_COLLECTIBLE,
				SubType = entryIndex,
				Frame2 = "VIRTUES",
				ExtraIcon = "{{Collectible"..CollectibleType.COLLECTIBLE_BOOK_OF_VIRTUES.."}}",
			}
			table.insert(entries, entry)
			table.insert(ei, entryIndex)
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getCurses()
	local currCurse = game:GetLevel():GetCurses()
	local entries = {} ---@type InventoryDescEntry[]
	for curseId = 0, getMaxCurseId(currCurse) do
		if 1 << curseId & currCurse > 0 then
			---@type InventoryDescEntry
			local entry = {
				Type = idescEIDType.CURSE,
				Variant = idescVar,
				SubType = 1 << curseId,
				Frame2 = "CURSE",
				InnerText = "Cu",
			}
			table.insert(entries, entry)
		end
	end
	return entries
end

---@return InventoryDescEntry[]
function idesc:getPillStatus()
	if not idesc:getOptions("detailedinfo") then return end
	local entries = {} ---@type InventoryDescEntry[]
	---@type InventoryDescEntry
	local entry = {
		Type = idescEIDType.STATUS,
		Variant = idescVar,
		SubType = 1,
		Frame2 = "SYSTEM",
		Icon = "{{Pill}}",
		ListSecondaryTitle = EID:getDescriptionEntry("InvDescSecondaryGameStatusName"),
		InnerText = "p",
		--OverrideDesc = "",
	}
	local str = ""
	local pool = Game():GetItemPool()
	for i = PillColor.PILL_BLUE_BLUE, PillColor.NUM_STANDARD_PILLS - 1 do
		local adjustedSubtype = EID:getAdjustedSubtype(5, 70, i)
		str = str .. "#{{Pill"..i.."}} : "
		local pillConf = pool:GetPillEffect(i)
		if pool:IsPillIdentified(i) then
			str = str .. EID:getPillName(adjustedSubtype)
		else
			--str = str .. "ColorGray" ..EID:getDescriptionEntry("unidentifiedPill") .. "{{CR}}"
			str = str .. "{{QuestionMark}}"
		end
	end

	entry.OverrideDesc = {
		ObjType = idescEIDType.STATUS,
		ObjVariant = idescVar,
		ObjSubType = 1,
		Name = EID:getDescriptionEntry("InvDescPillTitle"),
		Description = str,
		Icon = EID:getIcon("{{Pill}}")
	}
	table.insert(entries, entry)
	return entries
end

---@return InventoryDescEntry[]
function idesc:getD8Status()
	if not idesc:getOptions("detailedinfo") then return end
	local entries = {} ---@type InventoryDescEntry[]
	for _, player in ipairs(PlayerManager.GetPlayers()) do
		local speed = player:GetD8SpeedModifier()
		local tears = player:GetD8FireDelayModifier()
		local damage = player:GetD8DamageModifier()
		local range = player:GetD8RangeModifier()

		if speed == tears and tears == damage and damage == range then goto cont end

		---@type InventoryDescEntry
		local entry = {
			Type = idescEIDType.STATUS,
			Variant = idescVar,
			SubType = 2,
			Frame2 = "SYSTEM",
			InnerText = "D8",
			Icon = "{{Player"..player:GetPlayerType().."}}",
			IconRenderOffset = Vector(-16.5, 1),
			LeftIcon = "{{Collectible406}}",
			ListSecondaryTitle = EID:getDescriptionEntry("InvDescSecondaryGameStatusName"),
			--OverrideDesc = "",
		}
		local str = ""
		--speed
		str = str .. EID:getDescriptionEntry("InvDescD8Speed")
			.. (speed < 1 and "{{ColorRed}}" or (speed > 1 and "{{ColorLime}}" or ""))
			.. "x" .. string.format("%.2f", speed)
		--tears
		str = str .. EID:getDescriptionEntry("InvDescD8Tears")
			.. (tears < 1 and "{{ColorRed}}" or (tears > 1 and "{{ColorLime}}" or ""))
			.. "x" .. string.format("%.2f", tears)
		--damage
		str = str .. EID:getDescriptionEntry("InvDescD8Damage")
			.. (damage < 1 and "{{ColorRed}}" or (damage > 1 and "{{ColorLime}}" or ""))
			.. "x" .. string.format("%.2f", damage)
		--range
		str = str .. EID:getDescriptionEntry("InvDescD8Range")
			.. (range < 1 and "{{ColorRed}}" or (range > 1 and "{{ColorLime}}" or ""))
			.. "x" .. string.format("%.2f", range)

		entry.OverrideDesc = {
			ObjType = idescEIDType.STATUS,
			ObjVariant = idescVar,
			ObjSubType = 2,
			Name = EID:getDescriptionEntry("InvDescD8Title"),
			Description = str
		}
		table.insert(entries, entry)

		::cont::
	end
	return entries
end

--#endregion

--#region
function idesc:getOptions(optionKey, fallback)
	if richerchan and wakaba then
		return wakaba:getOptionValue(optionKey) or fallback
	end
	local game_save = saveManager.GetPersistentSave()
	if not game_save.richerOptions then
		local legacy_save = saveManager.GetSettingsSave()
		game_save.richerOptions = legacy_save or {}
	end
	if game_save.richerOptions[optionKey] ~= nil then
		return game_save.richerOptions[optionKey]
	elseif idesc.options[optionKey] ~= nil then
		return idesc.options[optionKey]
	end
	return fallback
end

function idesc:setOptions(optionKey, value)
	if richerchan and wakaba then
		wakaba:setOptionValue(optionKey, value)
		return
	end
	local game_save = saveManager.GetPersistentSave()
	if not game_save.richerOptions then
		local legacy_save = saveManager.GetSettingsSave()
		game_save.richerOptions = legacy_save or {}
	end
	game_save.richerOptions[optionKey] = value
	saveManager.Save()
end

function idesc:getBasicEntries(init)
	local entries = {}
	for _, callbackData in pairs(Isaac.GetCallbacks("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES")) do
		local newEntries = callbackData.Function(callbackData.Mod)
		if newEntries and type(newEntries) == "table" then
			entries = merge(entries, newEntries)
		end
	end
	return entries
end

function idesc:getDeathCertificateEntries()
	local entries = {} ---@type InventoryDescEntry[]
	local rooms = Game():GetLevel():GetRooms()
	for i = 0, rooms.Size - 1 do
		local r = rooms:Get(i)
		if r:GetDimension() == Dimension.DEATH_CERTIFICATE then
			local es = r:GetEntitiesSaveState()
			for j = 0, #es - 1 do
				local s = es:Get(j)
				if s:GetType() == EntityType.ENTITY_PICKUP and s:GetVariant() == PickupVariant.PICKUP_COLLECTIBLE then
					local entryIndex = s:GetSubType()
					local quality = tonumber(EID.itemConfig:GetCollectible(tonumber(entryIndex)).Quality)
					local modifiers = entryIndex == CollectibleType.COLLECTIBLE_BIRTHRIGHT
					---@type InventoryDescEntry
					local entry = {
						Type = idescEIDType.COLLECTIBLE,
						Variant = PickupVariant.PICKUP_COLLECTIBLE,
						SubType = entryIndex,
						AllowModifiers = modifiers,
						Frame2 = frameProperties.COLLECTIBLE,
						LeftIcon = "{{Quality"..quality.."}}",
						InnerText = entryIndex,
						ExtraParams = r.SafeGridIndex,
					}
					table.insert(entries, entry)
				end
			end
		end
	end
	return entries
end

idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -400, function (_) return idesc:getPlayers() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -397, function (_) return idesc:getD8Status() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -380, function (_) return idesc:getDefaults() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -360, function (_) return idesc:getCurses() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -355, function (_) return idesc:getPillStatus() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -340, function (_) return idesc:getHeldActives() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -330, function (_) return idesc:getVoidedActives() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -320, function (_) return idesc:getHeldCards() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -300, function (_) return idesc:getHeldPills() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -280, function (_) return idesc:getPassives() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -260, function (_) return idesc:getTrinkets() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -240, function (_) return idesc:getItemWisps() end)

---@type table<string, WakabaDescriptionEntry>
idesc.CachedTransformationEntries = {

}
---@type table<string, WakabaDescriptionEntry>
idesc.CachedModSystemEntries = {

}

idesc:AddPriorityCallback(ModCallbacks.MC_POST_MODS_LOADED, CallbackPriority.LATE + 2000, function ()

	local descData = (richerchan and wakaba.descriptions.eid["en_us"]) or idesc.richer_descriptions["en_us"]
	for key, itemDesc in pairs(descData) do
		local d = itemDesc._descType
		local t, v, s, fallback = spliceKey(key)
		if not (t and v and s) then
		elseif d == "transformation" or d == "transformation_vanilla" then
			idesc.CachedTransformationEntries[key] = itemDesc
			idesc.CachedTransformationEntries[key].TransNullID = v >= 0 and v
			idesc.CachedTransformationEntries[key].TransFormID = s >= 0 and s
		elseif d == "system" or d == "extra" then
			idesc.CachedModSystemEntries[key] = itemDesc
		end
	end

end)

function idesc:getTransformations()
	local ei = {}
	local ep = {}
	local entries = {} ---@type InventoryDescEntry[]
	for _, player in ipairs(PlayerManager.GetPlayers()) do
		for key, v in pairs(idesc.CachedTransformationEntries) do
			local nullItemID = v.TransNullID
			local playerFormID = v.TransFormID
			if (nullItemID and not ei[nullItemID] and player:GetEffects():HasNullEffect(nullItemID)) 
			or (playerFormID and not ep[playerFormID] and player:HasPlayerForm(playerFormID))
			then
				local entry = {
					Type = -994,
					Variant = nullItemID or -2,
					SubType = playerFormID or -2,
					Frame2 = "TRANSFORMATION",
					LeftIcon = "{{Player"..player:GetPlayerType().."}}",
					Icon = "{{".. (v.Icon or v.TransKey) .."}}",
					InnerText = "TS",
					TempSort = #entries,
				}
				table.insert(entries, entry)
				if nullItemID then
					ei[nullItemID] = true
				end
				if playerFormID then
					ep[playerFormID] = true
				end
			end
		end
	end
	table.sort(entries, function (a, b)
		local as = a.SubType == -2 and (99999) or a.SubType
		local bs = b.SubType == -2 and (99999) or b.SubType
		local av = a.Variant
		local bv = b.Variant
		local at = a.TempSort
		local bt = b.TempSort
		if as ~= bs then
			return as < bs
		elseif av ~= bv then
			return av < bv
		else
			return at < bt
		end
	end)
	return entries
end

function idesc:getModSystems()
	if not idesc:getOptions("detailedinfo") then return end
	local entries = {} ---@type InventoryDescEntry[]
	for key, desc in pairs(idesc.CachedModSystemEntries) do
		if not desc.DisplayIf or desc.DisplayIf() then
			local t, v, s, fallback = spliceKey(key)
			if t and v and s then
				local descObj = EID:getDescriptionObj(t, v, s)
				local mod = EID.ModIndicator[descObj.ModName]
				local modName = mod and mod.Name or descObj.ModName
				local modIcon = mod and mod.Icon or "CustomTransformation"
				---@type InventoryDescEntry
				local entry = {
					Type = t,
					Variant = v,
					SubType = s,
					Frame2 = desc.Frame2 or "SYSTEM",
					InnerText = "sys",
					Icon = "{{"..desc.Icon.."}}",
					IconRenderOffset = Vector(-16.5, 1),
					LeftIcon = "{{"..(desc.LeftIcon or modIcon).."}}",
					--ListSecondaryTitle = modName,
					--OverrideDesc = "",
					ExtraIcon = desc.ExtraIcon and ( "{{"..desc.ExtraIcon.."}}"),
					TempSort = #entries,
				}
				table.insert(entries, entry)
			end
		end
	end
	table.sort(entries, function (a, b)
		local as = a.SubType
		local bs = b.SubType
		local av = a.Variant
		local bv = b.Variant
		local at = a.TempSort
		local bt = b.TempSort
		if av ~= bv then
			return av < bv
		elseif as ~= bs then
			return as < bs
		else
			return at < bt
		end
	end)
	return entries
end
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -339, function (_) return idesc:getTransformations() end)
idesc:AddPriorityCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_BASIC_ENTRIES", -395, function (_) return idesc:getModSystems() end)

---@param entries InventoryDescEntry[]
---@param stopTimer boolean
function idesc:showEntries(entries, listType, stopTimer, listOnly, propName)
	if #entries <= 0 then
		return false
	end
	if not istate.showList then
		local preventOpen = Isaac.RunCallbackWithParam("WakabaCallbacks.INVENTORY_DESCRIPTIONS_PRE_LIST_OPEN", propName)
		if preventOpen then return end
	end
	istate.lists.items = entries
	istate.listprops.max = #entries
	istate.showList = not istate.showList
	local x,y = EID:getScreenSize().X, EID:getScreenSize().Y
	istate.listprops.screenx = x
	istate.listprops.screeny = y
	istate.listprops.listonly = listOnly
	istate.listprops.listmode = listType or idesc:getOptions("invlistmode", "list")
	istate.listprops.name = propName or "basic"
	idesc.InvDescCheckFrame = Isaac.GetFrameCount() + 1
	if istate.showList then
		Isaac.RunCallbackWithParam("WakabaCallbacks.INVENTORY_DESCRIPTIONS_POST_LIST_OPEN", propName)
	end
	return istate.showList
end

---@return InventoryDescEntry[]
function idesc:currentEntries()
	return istate.lists.items
end

---@param newEntries InventoryDescEntry[]
---@return InventoryDescEntry[]
function idesc:appendCurrentEntries(newEntries)
	if not istate.showList then
		--wakaba.Log("Invdesc is not showing! skipping appendCurrentEntries...")
		return
	end
	if not newEntries or type(newEntries) ~= "table" then
		--wakaba.Log("newEntries value invalid!")
		return
	end
	if #newEntries == 0 then
		newEntries = {newEntries}
	end
	istate.lists.items = merge(istate.lists.items, newEntries)
	istate.listprops.max = istate.listprops.max + #newEntries
	return istate.lists.items
end

function idesc:resetEntries()
	Isaac.RunCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_PRE_LIST_CLOSE")
	postClose = true
	local x,y = EID:getScreenSize().X, EID:getScreenSize().Y
	istate.showList = false
	istate.listprops.name = nil
	istate.listprops.displayName1 = nil
	istate.listprops.displayName1 = nil
	istate.listprops.screenx = x
	istate.listprops.screeny = y
	istate.listprops.offset = 0
	istate.listprops.current = 1
	istate.listprops.max = 1
	istate.listprops.listonly = false
	EID:hidePermanentText()
	for i=0, game:GetNumPlayers()-1 do
		local player = Isaac.GetPlayer(i)
		local data = player:GetData()
		--enable player controls
		data.InvDescPlayerPosition = nil
		if data.InvDescPlayerControlsDisabled then
			player.ControlsEnabled = true
			data.InvDescPlayerControlsDisabled = false
		end
		istate.savedtimer = nil
	end
	Isaac.RunCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_POST_LIST_CLOSE")
end
function idesc:recalculateOffset()

	local validcount = getListCount()
	local listprops = istate.listprops
	if istate.listprops.listmode == "grid" then
		local columns = math.max(idesc:getOptions("invgridcolumn", 6), 1)

		local listOffset = listprops.offset
		local entries = idesc:currentEntries()
		local min = listOffset + 1
		local max = math.min(listOffset + (validcount * columns), #entries)
		local numEntries = #entries

		if listprops.current > max then
			local overRows = math.ceil((listprops.current - max) / columns)
			istate.listprops.offset = listprops.offset + (overRows * columns)
		elseif listprops.offset + (validcount * columns) > listprops.max then
			istate.listprops.offset = math.max((math.ceil(listprops.max / columns) * columns) - (validcount * columns), 0)
		end
	else
		local listOffset = listprops.offset
		local entries = idesc:currentEntries()
		local min = listOffset + 1
		local max = math.min(listOffset + validcount, #entries)
		local numEntries = #entries

		if listprops.current > max then
			istate.listprops.offset = listprops.offset + (listprops.current - listprops.offset - validcount + 2)
		elseif listprops.offset + validcount > listprops.max then
			istate.listprops.offset = math.max(listprops.max - validcount, 0)
		end
	end

	local x,y = EID:getScreenSize().X, EID:getScreenSize().Y
	istate.listprops.screenx = x
	istate.listprops.screeny = y
end

--#endregion

function idesc:isInCombat()
	return Isaac.CountBosses() > 0 or Isaac.CountEnemies() > 0
end

function idesc:Update(player)

	if REPENTOGON and game:IsPauseMenuOpen() then
		return
	end

	local inputKey = idesc:getOptions("listkey", -1)
	local switchKey = idesc:getOptions("switchkey", -1)
	if inputKey == -1 then return end
	if not inputready then
		inputready = true
		return
	end

	if Input.IsButtonTriggered(inputKey, 0) then
		inputready = false
		if Isaac.CountBosses() > 0 or Isaac.CountEnemies() > 0 then
			-- return
		end
		local entries = idesc:getBasicEntries()
		local listMode = idesc:getOptions("invlistmode", "list")
		if idesc:showEntries(entries, listMode, true) then
			istate.savedtimer = game.TimeCounter
			local initOffset = 0
			for i, e in ipairs(entries) do
				if e.InitCursorPos then
					initOffset = i
					break
				end
			end
			if initOffset > 0 then
				istate.listprops.current = initOffset
				idesc:recalculateOffset()
			end
		else
			idesc:resetEntries()
		end
	end

	if istate.showList then
		if Input.IsButtonTriggered(Keyboard.KEY_ESCAPE, 0) or Input.IsActionTriggered(ButtonAction.ACTION_PAUSE, 0) then
			idesc:resetEntries()
			return
		end

		if switchKey ~= -1 and Input.IsButtonTriggered(switchKey, 0) then
			inputready = false

			local option = idesc:getOptions("invlistmode")
			if option == "grid" then
				idesc:setOptions("invlistmode", "list")
				istate.listprops.listmode = "list"
			else
				idesc:setOptions("invlistmode", "grid")
				istate.listprops.listmode = "grid"
			end

			idesc:recalculateOffset()
		end

		local listcount = getListCount()
		local listprops = istate.listprops

		if istate.listprops.listmode == "grid" then -- Render Grid
			local columns = idesc:getOptions("invgridcolumn", 6)

			if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTLEFT, player.ControllerIndex or 0) then
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				inputready = false
				istate.listprops.current = listprops.current - 1
				if listprops.current - listprops.offset <= 0 and listprops.offset > 0 then
					istate.listprops.offset = math.max(listprops.offset - columns, 0)
				end
				if listprops.current <= 0 then
					istate.listprops.current = listprops.max
					istate.listprops.offset = math.max((math.ceil(listprops.max / columns) * columns) - (listcount * columns), 0)
				end
			elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTRIGHT, player.ControllerIndex or 0) then
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				inputready = false
				istate.listprops.current = listprops.current + 1
				if listprops.current > (listprops.offset + (listcount * columns)) then
					istate.listprops.offset = istate.listprops.offset + columns
				end
				if listprops.current > listprops.max then
					istate.listprops.current = 1
					istate.listprops.offset = 0
				end
			elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTUP, player.ControllerIndex or 0)
			or Input.IsButtonTriggered(Keyboard.KEY_PAGE_UP, 0)
			or (idesc:getOptions("mouseaction") and Input.GetMouseWheel().Y > 0) then
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				inputready = false
				istate.listprops.current = listprops.current - columns
				if listprops.current - listprops.offset <= 0 and listprops.offset > 0 then
					istate.listprops.offset = math.max(listprops.offset - columns, 0)
				end
				if listprops.current <= 0 then
					istate.listprops.current = listprops.max
					istate.listprops.offset = math.max((math.ceil(listprops.max / columns) * columns) - (listcount * columns), 0)
				end
			elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTDOWN, player.ControllerIndex or 0)
			or Input.IsButtonTriggered(Keyboard.KEY_PAGE_DOWN, 0)
			or (idesc:getOptions("mouseaction") and Input.GetMouseWheel().Y < 0) then
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				inputready = false
				local cr = istate.listprops.current
				local mx = istate.listprops.max
				if 0 < mx - cr and mx - cr < columns then
					istate.listprops.current = listprops.max
				elseif mx == cr then
					istate.listprops.current = 1
					istate.listprops.offset = 0
				else
					istate.listprops.current = listprops.current + columns
					if listprops.current > (listprops.offset + (listcount * columns)) then
						istate.listprops.offset = istate.listprops.offset + columns
					end
				end
			end
		else
			if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTUP, player.ControllerIndex or 0)
			or (idesc:getOptions("mouseaction") and Input.GetMouseWheel().Y > 0) then
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				inputready = false
				istate.listprops.current = listprops.current - 1
				if listprops.current - listprops.offset < 2 and listprops.offset > 0 then
					istate.listprops.offset = listprops.offset - 1
				end
				if listprops.current <= 0 then
					istate.listprops.current = listprops.max
					istate.listprops.offset = (listprops.max - listcount) > 0 and listprops.max - listcount or 0
				end
			elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTLEFT, player.ControllerIndex or 0) then
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				inputready = false
				istate.listprops.current = listprops.current - listcount
				istate.listprops.offset = listprops.offset - listcount
				if listprops.offset < 0 then
					istate.listprops.offset = 0
				end
				if listprops.current <= 0 then
					istate.listprops.current = 1
					istate.listprops.offset = 0
				end
			elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTDOWN, player.ControllerIndex or 0)
			or (idesc:getOptions("mouseaction") and Input.GetMouseWheel().Y < 0) then
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				inputready = false
				istate.listprops.current = listprops.current + 1
				if listprops.current - listprops.offset > (listcount - 2) and listprops.max - listprops.offset > listcount then
					istate.listprops.offset = listprops.offset + 1
				end
				if listprops.current > listprops.max then
					istate.listprops.current = 1
					istate.listprops.offset = 0
				end
			elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTRIGHT, player.ControllerIndex or 0) and (listprops.current + listcount) < listprops.max then
				inputready = false
				istate.lastMouseMove = 0
				istate.descScrollOffset = 0
				istate.listprops.current = listprops.current + listcount
				istate.listprops.offset = listprops.offset + listcount
				if listprops.max - listprops.offset < listcount then
					istate.listprops.current = listprops.current - (listcount - (listprops.max - listprops.offset))
					istate.listprops.offset = listprops.max - listcount
				end
				if listprops.current > listprops.max then
					istate.listprops.current = listprops.max
					istate.listprops.offset = listprops.max - listcount
				end
			end
		end
	end

end
idesc:AddCallback(ModCallbacks.MC_POST_PLAYER_RENDER, idesc.Update)

function idesc:RenderEarly()
	if istate.showList and not EID.CachingDescription then
		if not istate.listprops.listonly then
			local alpha = idesc:getOptions("listdimmeralpha")
			local ntColor = idesc.BackgroundSprite.Color
			ntColor.A = alpha
			idesc.BackgroundSprite.Color = ntColor
			local x = EID:getScreenSize().X
			local y = EID:getScreenSize().Y
			idesc.BackgroundSprite:Render(Vector(x/2, y/2), Vector(0,0), Vector(0,0))
		end
	end
end
idesc:AddPriorityCallback(ModCallbacks.MC_POST_RENDER, -20000000, idesc.RenderEarly)

function idesc:Render()
	if istate.showList and ModConfigMenu and ModConfigMenu.IsVisible then
		idesc:resetEntries()
		return
	end

	if istate.showList and Encyclopedia and DeadSeaScrollsMenu.IsOpen() then
		idesc:resetEntries()
		return
	end

	if istate.showList and not EID.CachingDescription then
		if not istate.listprops.listonly then

			for i=0, game:GetNumPlayers()-1 do
				local player = Isaac.GetPlayer(i)
				local data = player:GetData()

				--freeze players and disable their controls
				player.Velocity = Vector(0,0)

				if not data.InvDescPlayerPosition then
					data.InvDescPlayerPosition = player.Position
				end
				player.Position = data.InvDescPlayerPosition
				if not data.InvDescPlayerControlsDisabled then
					player.ControlsEnabled = false
					data.InvDescPlayerControlsDisabled = true
				end

				--disable toggling revelations menu
				if data.input and data.input.menu and data.input.menu.toggle then
					data.input.menu.toggle = false
				end
			end
		end

		local validcount = getListCount()
		local offset = getOffset()
		local listprops = istate.listprops
		local x, y = EID:getScreenSize().X, EID:getScreenSize().Y
		local x2, y2 = listprops.screenx, listprops.screeny

		--창 크기 변경 시 발동
		if isDiff(x, y, x2, y2) then
			idesc:recalculateOffset()
		end

		local currentcursor = 1

		local optionsOffset = idesc:getOptions("listoffset")
		local optionsOffsetY = idesc:getOptions("listoffsety")
		local inputKey = idesc:getOptions("listkey", -1)

		local oldTransparency = EID.Config["Transparency"] + 0
		EID.Config["Transparency"] = 1

		local dn = idesc:getDisplayNames()
		local pstr = dn.DisplayName1 or (EID:getDescriptionEntry("InvDescGenericHeader"))
		local sstr = dn.DisplayName2 or (EID:getDescriptionEntry("InvDescGenericFooter"))
		pstr = pstr:gsub("{current}", listprops.current)
		pstr = pstr:gsub("{max}", listprops.max)
		pstr = pstr:gsub("{listkey}", kts[inputKey])
		sstr = sstr:gsub("{current}", listprops.current)
		sstr = sstr:gsub("{max}", listprops.max)
		sstr = sstr:gsub("{listkey}", kts[inputKey])

		-- Render headers
		EID:renderString(pstr, Vector(x - optionsOffset, optionsOffsetY - (EID.lineHeight*2)) - Vector(offset * 10, offset * -10), Vector(1,1), EID:getNameColor())
		EID:renderString(sstr, Vector(x - optionsOffset, optionsOffsetY - EID.lineHeight) - Vector(offset * 10, offset * -10), Vector(1,1), EID:getNameColor())

		local listOffset = listprops.offset
		local entries = idesc:currentEntries()
		local numEntries = #entries
		local selObj = nil
		local selEntry = nil

		if istate.listprops.listmode == "grid" then -- Render Grid
			local columns = idesc:getOptions("invgridcolumn", 6)
			local min = listOffset + 1
			local max = math.min(listOffset + (validcount * columns), #entries)

			local gutterX = idesc:getOptions("invdescgutterx", 0)
			local gutterY = idesc:getOptions("invdescguttery", 0)

			for ix = min, max do
				local lIndex = ix - listOffset
				local entry = entries[ix]
				if not entry then break end
				local isHighlighted = ix == listprops.current
				local isHidden = type(entry.IsHidden) == "function" and entry.IsHidden() or entry.IsHidden;
				local allowModifiers = type(entry.AllowModifiers) == "function" and entry.AllowModifiers() or entry.AllowModifiers;
				local obj = EID:getDescriptionObj(entry.Type, entry.Variant, entry.SubType, nil, istate.allowmodifiers or allowModifiers) ---@cast obj EID_DescObj
				if entry.OverrideDesc then
					obj = entry.OverrideDesc
				end

				if isHighlighted then selObj = obj; selEntry = entry end

				local i = ix - min + 1
				local iv = math.floor((i - 1) / columns) + 1
				local currCol = ((i - 1) % columns)

				local height = EID.lineHeight
				local renderpos = Vector(x - optionsOffset, optionsOffsetY + ((iv-1) * (height + 1) * 2)) - Vector(offset * 10, offset * -10)
				renderpos = renderpos + Vector(currCol * 24, 0)
				renderpos = renderpos + Vector(currCol * gutterX, (iv-1) * gutterY)
				--[[ 
				if wakaba.Flags.thumbnailInvDescList then
					renderpos = renderpos + Vector(0, currCol * 4)
				end
					]]
				local iconrenderpos = renderpos + Vector(-23, ((height + 0) / 2) - 4)
				local qtextrenderpos = renderpos + Vector(-26, -2)
				local etextrenderpos = renderpos + Vector(-9, 16)
				local intextrenderpos = renderpos + Vector(-3, -6)
				local textrenderpos = renderpos + Vector(0, 1)
				--idesc:renderFrame2(entry, isHighlighted, iconrenderpos)
				
				local color = isHighlighted and EID:getColor("{{ColorGold}}", EID:getNameColor()) or EID:getNameColor()
				--local frameno = (type(entry.Frame) == "function" and entry.Frame() or entry.Frame) or idesc:getOptions("idleicon")
				--frameno = isHighlighted and idesc:getOptions("selicon") or frameno
				--idesc.IconBgSprite.Scale = Vector(EID.Scale / 3, EID.Scale / 3)
				--idesc.IconBgSprite.Color = Color(1, 1, 1, EID.Config["Transparency"], 0, 0, 0)

				local extIcon = type(entry.Icon) == "function" and entry.Icon() or entry.Icon;
				local leftIcon = type(entry.LeftIcon) == "function" and entry.LeftIcon() or entry.LeftIcon;
				local extraIcon = type(entry.ExtraIcon) == "function" and entry.ExtraIcon() or entry.ExtraIcon;
				local innerText = type(entry.InnerText) == "function" and entry.InnerText() or entry.InnerText;
				local iconOffset = entry.IconRenderOffset or Vector(-18, 1)

				--idesc.IconBgSprite:SetFrame("ItemIcon",frameno)
				--idesc.IconBgSprite:Render(iconrenderpos, Vector(0,0), Vector(0,0))
				idesc:renderFrame2(entry, isHighlighted, iconrenderpos)
				local iconOffsetPos = Vector(iconOffset.X, (height / 2) + iconOffset.Y)
				if extIcon then
					EID:renderString(extIcon, renderpos + iconOffsetPos, Vector(1,1), color)
				elseif obj.Icon then
					EID:renderInlineIcons({{obj.Icon,0}}, renderpos.X + iconOffsetPos.X, renderpos.Y + iconOffsetPos.Y)
				elseif (entry.RenderType and entry.RenderType == "besitary") and (entry.Entity and idesc:getEntityConfig(entry.Entity)) then
					local sprite = entry.CachedSprite
					local entityConf = idesc:getEntityConfig(entry.Entity) ---@cast entityConf EntityConfigEntity
					if not sprite then
						local anm2 = entityConf:GetBestiaryAnm2Path()
						if anm2 == nil or anm2 == "" then
							anm2 = entityConf:GetAnm2Path()
						end
						sprite = Sprite(anm2, true)
						local anim = entityConf:GetBestiaryAnimation()
						if anim == nil or anim == "" then
							anim = sprite:GetDefaultAnimation()
						end
						local overlay = entityConf:GetBestiaryOverlay()
						local scale = entityConf:GetBestiaryScale() * 0.5
						sprite.Scale = Vector(scale, scale)
						if sprite:GetAnimation() ~= anim then
							sprite:Play(anim, true)
						end
						if overlay and overlay ~= "" and sprite:GetOverlayAnimation() ~= overlay then
							sprite:PlayOverlay(overlay, true)
						end
						entry.CachedSprite = sprite
					end
					local spriteOffset = entityConf:GetBestiaryOffset()
					sprite:Render(renderpos + iconOffsetPos + Vector(6, 12) + spriteOffset)
				else
					EID:renderString("{{CustomTransformation}}", renderpos + iconOffsetPos, Vector(1,1), color)
				end
				if leftIcon then
					EID:renderString(leftIcon, qtextrenderpos, Vector(1,1), color)
				end
				if extraIcon then
					EID:renderString(extraIcon, etextrenderpos, Vector(1,1), color)
				end
				if idesc:getOptions("allowinnertext") and innerText then
					idesc.cf:DrawStringScaledUTF8(innerText, intextrenderpos.X, intextrenderpos.Y, 1.0, 1.0, KColor(1,1,1,1.0,0,0,0), 1 ,false)
				end
				if isHighlighted then
					EID:renderString("{{ArrowGrayLeft}}", renderpos + Vector(-18, 1) + Vector(-10, 5), Vector(0.5,0.5), color)
					EID:renderString("{{ArrowGrayRight}}", renderpos + Vector(-18, 1) + Vector(10, 5), Vector(0.5,0.5), color)
					EID:renderString("{{ArrowGrayUp}}", renderpos + Vector(-18, 1) + Vector(1, -5), Vector(0.5,0.5), color)
					EID:renderString("{{ArrowGrayDown}}", renderpos + Vector(-18, 1) + Vector(0, 16), Vector(0.5,0.5), color)
				end


			end
		else -- Render List
			local min = listOffset + 1
			local max = math.min(listOffset + validcount, #entries)

			for ix = min, max do
				local entry = entries[ix]
				if not entry then break end
				local isHighlighted = ix == listprops.current
				local isHidden = type(entry.IsHidden) == "function" and entry.IsHidden() or entry.IsHidden;
				local allowModifiers = type(entry.AllowModifiers) == "function" and entry.AllowModifiers() or entry.AllowModifiers;
				local obj = EID:getDescriptionObj(entry.Type, entry.Variant, entry.SubType, nil, istate.allowmodifiers or allowModifiers) ---@cast obj EID_DescObj
				if entry.OverrideDesc then
					obj = entry.OverrideDesc
				end

				if isHighlighted then selObj = obj; selEntry = entry end

				local i = ix - min + 1

				local height = EID.lineHeight
				local renderpos = Vector(x - optionsOffset, 36 + ((i-1) * (height + 1) * 2)) - Vector(offset * 10, offset * -10)
				local iconrenderpos = renderpos + Vector(-23, ((height + 0) / 2) - 4)
				local qtextrenderpos = renderpos + Vector(-33, (height / 2) + 1)
				local intextrenderpos = renderpos + Vector(-3, -6)
				local textrenderpos = renderpos + Vector(0, 1)
				local color = isHighlighted and EID:getColor("{{ColorGold}}", EID:getNameColor()) or EID:getNameColor()
				--local frameno = (type(entry.Frame) == "function" and entry.Frame() or entry.Frame) or idesc:getOptions("idleicon");
				--frameno = isHighlighted and idesc:getOptions("selicon") or frameno
				--idesc.IconBgSprite.Scale = Vector(EID.Scale / 3, EID.Scale / 3)
				--idesc.IconBgSprite.Color = Color(1, 1, 1, EID.Config["Transparency"], 0, 0, 0)

				local extIcon = type(entry.Icon) == "function" and entry.Icon() or entry.Icon;
				local leftIcon = type(entry.LeftIcon) == "function" and entry.LeftIcon() or entry.LeftIcon;
				local extraIcon = type(entry.ExtraIcon) == "function" and entry.ExtraIcon() or entry.ExtraIcon;
				local innerText = type(entry.InnerText) == "function" and entry.InnerText() or entry.InnerText;
				local iconOffset = entry.IconRenderOffset or Vector(-18, 1)

				-- 리스트 윗라인 (이름)
				local primaryListName = type(entry.ListPrimaryTitle) == "function" and entry.ListPrimaryTitle() or entry.ListPrimaryTitle;
				if not primaryListName then
					local curName = obj.Name
					--[[ if EID.Config["TranslateItemName"] ~= 2 then
						local curLanguage = EID.Config["Language"]
						if EID:getLanguage() ~= "en_us" then
							EID.Config["Language"] = "en_us"
							local englishName = EID:getObjectName(obj.ObjType, obj.ObjVariant, obj.ObjSubType)
							EID.Config["Language"] = curLanguage
							if EID.Config["TranslateItemName"] == 1 then
								curName = englishName
							elseif EID.Config["TranslateItemName"] == 3 and curName ~= englishName then
								curName = curName.." ("..englishName..")"
							end
						end
					end ]]
					primaryListName = curName
				end
				if isHidden then
					primaryListName = "???"
				end
				-- 윗라인 추가 아이콘
				if extraIcon then
					primaryListName = extraIcon .. " " .. primaryListName
				end
				-- 리스트 아랫라인 (모드명)
				local secondaryListName = type(entry.ListSecondaryTitle) == "function" and entry.ListSecondaryTitle() or entry.ListSecondaryTitle;
				if not secondaryListName then
					local isModded = obj.ModName
					local modIcon = isModded and EID.ModIndicator[obj.ModName] and EID.ModIndicator[obj.ModName].Icon
					if isModded and obj.ModName and EID.ModIndicator[obj.ModName] and EID.ModIndicator[obj.ModName].Name then
						local rst = ""
						rst = rst .. "{{"..EID.Config["ModIndicatorTextColor"].."}}" .. EID.ModIndicator[obj.ModName].Name
						if modIcon then
							rst = rst .. "{{".. EID.ModIndicator[obj.ModName].Icon .."}}"
						end
						secondaryListName = rst
					end
				end
				if isHidden then
					secondaryListName = nil
				end
				--idesc.IconBgSprite:SetFrame("ItemIcon",frameno)
				--idesc.IconBgSprite:Render(iconrenderpos, Vector(0,0), Vector(0,0))
				idesc:renderFrame2(entry, isHighlighted, iconrenderpos)
				local iconOffsetPos = Vector(iconOffset.X, (height / 2) + iconOffset.Y)
				if extIcon then
					EID:renderString(extIcon, renderpos + iconOffsetPos, Vector(1,1), color)
				elseif obj.Icon then
					EID:renderInlineIcons({{obj.Icon,0}}, renderpos.X + iconOffsetPos.X, renderpos.Y + iconOffsetPos.Y)
				elseif (entry.RenderType and entry.RenderType == "besitary") and (entry.Entity and idesc:getEntityConfig(entry.Entity)) then
					local sprite = entry.CachedSprite
					local entityConf = idesc:getEntityConfig(entry.Entity) ---@cast entityConf EntityConfigEntity
					if not sprite then
						local anm2 = entityConf:GetBestiaryAnm2Path()
						if anm2 == nil or anm2 == "" then
							anm2 = entityConf:GetAnm2Path()
						end
						sprite = Sprite(anm2, true)
						local anim = entityConf:GetBestiaryAnimation()
						if anim == nil or anim == "" then
							anim = sprite:GetDefaultAnimation()
						end
						local overlay = entityConf:GetBestiaryOverlay()
						local scale = entityConf:GetBestiaryScale() * 0.5
						sprite.Scale = Vector(scale, scale)
						if sprite:GetAnimation() ~= anim then
							sprite:Play(anim, true)
						end
						if overlay and overlay ~= "" and sprite:GetOverlayAnimation() ~= overlay then
							sprite:PlayOverlay(overlay, true)
						end
						entry.CachedSprite = sprite
					end
					local spriteOffset = entityConf:GetBestiaryOffset()
					sprite:Render(renderpos + iconOffsetPos + Vector(6, 12) + spriteOffset)
				else
					EID:renderString("{{CustomTransformation}}", renderpos + iconOffsetPos, Vector(1,1), color)
				end
				if leftIcon then
					EID:renderString(leftIcon, qtextrenderpos, Vector(1,1), color)
				end
				if innerText then
					idesc.cf:DrawStringScaledUTF8(innerText, intextrenderpos.X, intextrenderpos.Y, 1.0, 1.0, KColor(1,1,1,1.0,0,0,0), 1 ,false)
				end
				if primaryListName then
					EID:renderString(primaryListName, textrenderpos + Vector(0, secondaryListName ~= nil and 0 or (EID.lineHeight / 2)), Vector(1,1), color)
				end
				if secondaryListName then
					EID:renderString(secondaryListName, textrenderpos + Vector(0, EID.lineHeight + 1), Vector(1,1), EID:getTextColor())
				end
			end
		end
		EID.Config["Transparency"] = oldTransparency + 0

		if _wakaba and wakaba.Flags.debugInvDescList then
			local demoDescObj = EID:getDescriptionObj(-999, -1, 1)
			demoDescObj.Name = "{{Player"..wakaba.Enums.Players.RICHER_B.."}} " .. "Inventory Description list debug"

			local mousePos = Isaac.WorldToScreen(Input.GetMousePosition(true))

			local entry = entries[istate.listprops.current]

			local desc = ""
				.. "# props.screenx : " .. istate.listprops.screenx
				.. "# props.screeny : " .. istate.listprops.screeny
				.. "# props.max : " .. istate.listprops.max
				.. "# props.current : " .. istate.listprops.current
				.. "# props.offset : " .. istate.listprops.offset
				.. "# validcount : " .. getListCount()
				.. "# numEntries : " .. numEntries
				.. "# calcMin : " .. (listOffset + 1)
				.. "# calcMax : " .. (math.min(listOffset + validcount, #entries))
				
				.. "# mousePos.X : " .. mousePos.X
				.. "# mousePos.Y : " .. mousePos.Y
				.. "# selectedStart.X : " .. entry.MouseDetectionStart.X
				.. "# selectedStart.Y : " .. entry.MouseDetectionStart.Y
				.. "# selectedEnd.X : " .. entry.MouseDetectionEnd.X
				.. "# selectedEnd.Y : " .. entry.MouseDetectionEnd.Y
			

			demoDescObj.Description = desc or ""
			EID:displayPermanentText(demoDescObj)
		elseif selObj and not istate.listprops.listonly then
			local isHidden = type(selEntry.IsHidden) == "function" and selEntry.IsHidden() or selEntry.IsHidden;
			if isHidden then
				if EID.isDisplayingPermanent then
					EID:hidePermanentText()
				end
				--EID:renderQuestionMark(nil)
			else
				local desc = selObj
				if selEntry.Type == idescEIDType.PLAYER then
					local extIcon = type(selEntry.Icon) == "function" and selEntry.Icon() or selEntry.Icon;
					if extIcon then
						desc.Icon = EID:getIcon(extIcon)
					end
				end
				if selEntry.ItemPoolType then
					desc.ItemPoolType = selEntry.ItemPoolType
				end
				EID:displayPermanentText(desc)
			end
		end
		if selEntry and selEntry.Entity then
			-- TODO 카메라 설정
			EID:renderIndicator(selEntry.Entity, 1) -- TODO 사용 중인 캐릭터 커서로 변경
		end

		if idesc:getOptions("mouseaction") then
			idesc:handleMouse()
		end

	end

	if istate.demoTiles then
		local centerPos = ScreenHelper.GetScreenCenter()
		for i, res in ipairs(demoFrames) do
			local renderPos = centerPos + Vector(-158, 91) + Vector(27 * i, 0)
			
			idesc.IconBg2Sprite:ReplaceSpritesheet(2, "gfx/ui/wakaba/invdesc/panel_"..res.Back..".png", true)
			idesc.IconBg2Sprite:ReplaceSpritesheet(0, "gfx/ui/wakaba/invdesc/border_"..res.Base..".png", true)
			idesc.IconBg2Sprite:ReplaceSpritesheet(1, "gfx/ui/wakaba/invdesc/deco_"..res.Top..".png", true)

			local design = idesc:getOptions("frametype", 0)
			idesc.IconBg2Sprite:SetFrame("Base", design)
			idesc.IconBg2Sprite:SetOverlayFrame("Top", design)

			idesc.IconBg2Sprite.Scale = Vector(EID.Scale / 3, EID.Scale / 3)
			idesc.IconBg2Sprite.Color = Color(1, 1, 1, EID.Config["Transparency"], 0, 0, 0)
			idesc.IconBg2Sprite:Render(renderPos, Vector(0,0), Vector(0,0))
		end
	end
	istate.demoTiles = false

end
idesc:AddCallback(ModCallbacks.MC_POST_RENDER, idesc.Render)

function idesc:handleMouse()

	local mousePos = Isaac.WorldToScreen(Input.GetMousePosition(true))

	if mousePos:Distance(istate.lastMousePos) > 2 then
		istate.lastMousePos = mousePos
		istate.lastMouseMove = game:GetFrameCount()
	end
	if game:GetFrameCount() - istate.lastMouseMove > 60 * 3 then
		return nil
	end

	local entries = idesc:currentEntries()
	local validcount = getListCount()
	local offset = getOffset()
	local listprops = istate.listprops
	local listOffset = listprops.offset

	local min, max

	if istate.listprops.listmode == "grid" then -- Render Grid
		local columns = idesc:getOptions("invgridcolumn", 6)
		min = listOffset + 1
		max = math.min(listOffset + (validcount * columns), #entries)
	else
		min = listOffset + 1
		max = math.min(listOffset + validcount, #entries)
	end
		
	for ix = min, max do
		local lIndex = ix - listOffset
		local entry = entries[ix]
		if entry then
			local startVec = entry.MouseDetectionStart
			local endVec = entry.MouseDetectionEnd

			if (startVec.X <= mousePos.X and endVec.X >= mousePos.X)
			and (startVec.Y <= mousePos.Y and endVec.Y >= mousePos.Y)
			then
				istate.listprops.current = ix
				return
			end
		end
	end

end

function idesc:InputAction(entity, inputHook, buttonAction)
	--if (entity and entity:ToPlayer()) then return end
	if idesc:getOptions("listkey", -1) == -1 or not istate.showList then return end

	if istate.showList and istate.savedtimer then
		game.TimeCounter = istate.savedtimer
	elseif istate.savedtimer then
		istate.savedtimer = nil
	end
	local shouldBypassBlock = Isaac.RunCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_PRE_LOCK_INPUT", idesc, entity, inputHook, buttonAction)

	if istate.showList
	and buttonAction ~= ButtonAction.ACTION_FULLSCREEN
	and buttonAction ~= ButtonAction.ACTION_CONSOLE
	and buttonAction ~= idesc:getOptions("listkey")
	and not shouldBypassBlock then

		if inputHook == InputHook.IS_ACTION_PRESSED or inputHook == InputHook.IS_ACTION_TRIGGERED then
			return false
		else
			return 0
		end
	end
end
idesc:AddCallback(ModCallbacks.MC_INPUT_ACTION, idesc.InputAction)


idesc:AddCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_PRE_LIST_CLOSE", function()
	local istate = idesc.state
	local iListPropName = idesc:getListPropName()
	if istate.showList and iListPropName == "wakaba_dc_shortcut" then
		local entries = idesc:currentEntries()
		local current = istate.listprops.current
		local sel = entries[current]
		local roomIdx = sel.ExtraParams
		Game():StartRoomTransition(roomIdx, Direction.NO_DIRECTION, RoomTransitionAnim.TELEPORT, nil, Dimension.DEATH_CERTIFICATE)
	end
end)

idesc:AddPriorityCallback(ModCallbacks.MC_POST_PLAYER_RENDER, CallbackPriority.IMPORTANT, function(_, player)
	local istate = idesc.state
	local iListPropName = idesc:getListPropName()
	if istate.showList and iListPropName == "wakaba_dc_shortcut" then
		local entries = idesc:currentEntries()
		local target = 0
		if Input.IsButtonTriggered(Keyboard.KEY_1, 0) then
			target = 100
		elseif Input.IsButtonTriggered(Keyboard.KEY_2, 0) then
			target = 200
		elseif Input.IsButtonTriggered(Keyboard.KEY_3, 0) then
			target = 300
		elseif Input.IsButtonTriggered(Keyboard.KEY_4, 0) then
			target = 400
		elseif Input.IsButtonTriggered(Keyboard.KEY_5, 0) then
			target = 500
		elseif Input.IsButtonTriggered(Keyboard.KEY_6, 0) then
			target = 600
		elseif Input.IsButtonTriggered(Keyboard.KEY_7, 0) then
			target = 700
		elseif Input.IsButtonTriggered(Keyboard.KEY_8, 0) then
			target = 800
		elseif Input.IsButtonTriggered(Keyboard.KEY_9, 0) then
			target = 900
		elseif Input.IsButtonTriggered(Keyboard.KEY_0, 0) then
			target = 1000
		end
		for i, entry in ipairs(entries) do
			if entry.SubType == target then
				istate.listprops.current = 1
				idesc:recalculateOffset()
				istate.listprops.current = i
				idesc:recalculateOffset()
				return
			end
		end
	end
end)

local buttonsToCheck = {
	ButtonAction.ACTION_BOMB,
	ButtonAction.ACTION_ITEM,
	ButtonAction.ACTION_PILLCARD,
	ButtonAction.ACTION_DROP,
}
InvDescButtonCheck = buttonsToCheck

idesc.InvDescCheckFrame = 0

-- 블루 아카이브 불릿타임, 와카바 모드 한정으로만 적용
idesc:AddCallback(ModCallbacks.MC_PRE_PLAYER_RENDER, function (_, player) ---@param player EntityPlayer
	local istate = idesc.state
	if idesc:getOptions("invonbattle") ~= "slowdown" or not istate.showList then return end
	local currentFrame = Isaac.GetFrameCount()
	if currentFrame <= idesc.InvDescCheckFrame or currentFrame % 45 == 0 then return end
	for _, action in ipairs(buttonsToCheck) do
		if Input.IsActionTriggered(action, player.ControllerIndex or 0) then
			player:Update()
			return
		end
	end
end)

idesc:AddCallback(ModCallbacks.MC_PRE_UPDATE, function(_)
	local istate = idesc.state
	if idesc:getOptions("invonbattle") == "legacy" and istate.showList then return true end
	if idesc:getOptions("invonbattle") ~= "slowdown" then return end
	if istate.showList then
		if Isaac.GetFrameCount() % 45 ~= 0 then
			return true
		end
	end
end)

--#region 와카바 모드 테스트용 간단 설명 리스트

function idesc:tti(min, max, allow_mod, filter)
	local entries = {}
	local config = Isaac.GetItemConfig()
	min = min or 1
	max = max or config:GetCollectibles().Size - 1
	for i = min, max do
		if config:GetCollectible(i) and (not (filter and type(filter) == "function") or (filter(i))) then
			local quality = tonumber(config:GetCollectible(tonumber(i)).Quality)
			---@type InventoryDescEntry
			local entry = {
				Type = idescEIDType.COLLECTIBLE,
				Variant = PickupVariant.PICKUP_COLLECTIBLE,
				SubType = i,
				AllowModifiers = allow_mod,
				Frame2 = frameProperties.COLLECTIBLE,
				InnerText = i,
				LeftIcon = "{{Quality"..quality.."}}",
			}
			table.insert(entries, entry)
		end
	end

	idesc:showEntries(entries)
end
function idesc:ttt(min, max, allow_mod, isGolden, filter)
	local entries = {}
	local config = Isaac.GetItemConfig()
	min = min or 1
	max = max or config:GetTrinkets().Size - 1
	for i = min, max do
		if config:GetTrinket(i) and (not (filter and type(filter) == "function") or (filter(i))) then
			---@type InventoryDescEntry
			local entry = {
				Type = idescEIDType.TRINKET,
				Variant = PickupVariant.PICKUP_TRINKET,
				SubType = isGolden and i + 32678 or i,
				InnerText = i,
				AllowModifiers = allow_mod or isGolden,
			}
			table.insert(entries, entry)
		end
	end
	idesc:showEntries(entries)
end
function idesc:ttc(min, max, allow_mod, filter)
	local entries = {}
	local config = Isaac.GetItemConfig()
	min = min or 1
	max = max or config:GetCards().Size - 1
	for i = min, max do
		if config:GetCard(i) and (not (filter and type(filter) == "function") or (filter(i))) then
			---@type InventoryDescEntry
			local entry = {
				Type = idescEIDType.CARD,
				Variant = PickupVariant.PICKUP_TAROTCARD,
				SubType = i,
				InnerText = i,
				AllowModifiers = allow_mod,
			}
			table.insert(entries, entry)
		end
	end
	idesc:showEntries(entries)
end

function idesc:tce()
	local entries = {}
	local config = Isaac.GetItemConfig()
	table.insert(entries, {
		Type = idescEIDType.COLLECTIBLE,
		Variant = PickupVariant.PICKUP_COLLECTIBLE,
		SubType = CollectibleType.COLLECTIBLE_1UP,
		AllowModifiers = true,
		ListSecondaryTitle = "{{WakabaModRgon}}리셰",
	})
	table.insert(entries, {
		Type = idescEIDType.COLLECTIBLE,
		Variant = PickupVariant.PICKUP_COLLECTIBLE,
		SubType = wakaba.Enums.Collectibles.SYRUP,
		AllowModifiers = true,
		ListSecondaryTitle = "{{MomBoss}}메이플",
	})
	table.insert(entries, {
		Type = idescEIDType.COLLECTIBLE,
		Variant = PickupVariant.PICKUP_COLLECTIBLE,
		SubType = CollectibleType.COLLECTIBLE_1UP,
		AllowModifiers = true,
		ListSecondaryTitle = "{{WakabaModRgon}}와카바",
	})
	table.insert(entries, {
		Type = idescEIDType.COLLECTIBLE,
		Variant = PickupVariant.PICKUP_COLLECTIBLE,
		SubType = CollectibleType.COLLECTIBLE_STAR_OF_BETHLEHEM,
		AllowModifiers = true,
		ListSecondaryTitle = "{{MomBoss}}카논",
	})
	table.insert(entries, {
		Type = idescEIDType.COLLECTIBLE,
		Variant = PickupVariant.PICKUP_COLLECTIBLE,
		SubType = CollectibleType.COLLECTIBLE_TMTRAINER,
		AllowModifiers = true,
		ListSecondaryTitle = "{{Delirium}}Mana_4403",
	})
	table.insert(entries, {
		Type = idescEIDType.COLLECTIBLE,
		Variant = PickupVariant.PICKUP_COLLECTIBLE,
		SubType = CollectibleType.COLLECTIBLE_SACRED_HEART,
		AllowModifiers = true,
		LeftIcon = "{{Crown}}",
		ListSecondaryTitle = "{{ColorRainbow}}{{Delirium}}흔한 닉네임의 3305",
	})
	table.insert(entries, {
		Type = idescEIDType.COLLECTIBLE,
		Variant = PickupVariant.PICKUP_COLLECTIBLE,
		SubType = CollectibleType.COLLECTIBLE_SACRED_HEART,
		AllowModifiers = true,
		ListSecondaryTitle = "{{Delirium}}asdf",
	})
	idesc:showEntries(entries, nil, nil, true)
	istate.listprops.current = 6
	idesc:recalculateOffset()
end

-- example function for show random entries
function idesc:tme()
	local entries = {}
	local config = Isaac.GetItemConfig()
	local minModdedItemsID = CollectibleType.COLLECTIBLE_MOMS_RING + 1
	local maxModdedItemsID = config:GetCollectibles().Size - 1
	local size = maxModdedItemsID - minModdedItemsID
	local capacity = idesc:getOptions("invgridcolumn", 6) * getListCount()
	if size <= capacity then
		for i = minModdedItemsID, maxModdedItemsID do
			if config:GetCollectible(i) and config:GetCollectible(i):IsAvailable() then
				local quality = tonumber(config:GetCollectible(tonumber(i)).Quality)
				---@type InventoryDescEntry
				local entry = {
					Type = idescEIDType.COLLECTIBLE,
					Variant = PickupVariant.PICKUP_COLLECTIBLE,
					SubType = i,
					AllowModifiers = true,
					InnerText = i,
					Frame2 = frameProperties.COLLECTIBLE,
					LeftIcon = "{{Quality"..quality.."}}",
				}
				table.insert(entries, entry)
			end
		end
	else
		local ei = {}
		local rng = RNG()
		local failedCnt = 0
		rng:SetSeed(game:GetLevel():GetDungeonPlacementSeed(), 35)
		while #entries < capacity and failedCnt < 20 do
			local entryIndex = rng:RandomInt(size) + minModdedItemsID
			if not has(ei, entryIndex) and config:GetCollectible(entryIndex) and config:GetCollectible(entryIndex):IsAvailable() then
				failedCnt = 0
				local quality = tonumber(config:GetCollectible(tonumber(entryIndex)).Quality)
				---@type InventoryDescEntry
				local entry = {
					Type = idescEIDType.COLLECTIBLE,
					Variant = PickupVariant.PICKUP_COLLECTIBLE,
					SubType = entryIndex,
					AllowModifiers = true,
					InnerText = entryIndex,
					Frame2 = frameProperties.COLLECTIBLE,
					LeftIcon = "{{Quality"..quality.."}}",
				}
				table.insert(entries, entry)
				table.insert(ei, entryIndex)
			else
				failedCnt = failedCnt + 1
			end
		end
	end
	idesc:showEntries(entries, "grid", nil, true, "test_random")
end

--#endregion

--#region 사운드

function idesc:cancelLoopSound()
	if SFXManager():IsPlaying(idesc.SOUND_LIST_LOOP) then
		SFXManager():Stop(idesc.SOUND_LIST_LOOP)
	end
end

idesc:AddCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_POST_LIST_OPEN", function()
	if idesc:getOptions("invtogglesound") then
		SFXManager():Play(idesc.SOUND_LIST_ON, idesc:getOptions("invtogglevolume") or 2)
	end
	if idesc:getOptions("invloopsound") then
		SFXManager():Play(idesc.SOUND_LIST_LOOP, idesc:getOptions("invloopvolume") or 2, 2, true)
	end
end)

idesc:AddCallback("WakabaCallbacks.INVENTORY_DESCRIPTIONS_POST_LIST_CLOSE", function()
	if idesc:getOptions("invtogglesound") then
		SFXManager():Play(idesc.SOUND_LIST_OFF, idesc:getOptions("invtogglevolume") or 2)
	end
	idesc:cancelLoopSound()
end)

--#endregion

--#region REPENTOGON area

if REPENTOGON and not _wakaba then

end

--#endregion

print("InvDesc Richer-chan "..currentStrVersion.." Loaded")