local var_0_0 = {}

-- ==== Rust-backed i18n shim ====
-- love_api.rs installs __sb_i18n_get / __sb_i18n_lookup / __sb_i18n_lua_chunk
-- before this module is required. All strings come from the shipped JSON via
-- src/i18n.rs; only the current language (ko) is parsed eagerly.
local function __sb_lazy_lang(lang)
  local t = {}
  setmetatable(t, { __index = function(_, key)
    local v = __sb_i18n_lookup(key, lang)
    if v ~= nil then rawset(t, key, v) end
    return v
  end})
  return t
end

local ko_chunk = __sb_i18n_lua_chunk('ko')
var_0_0.ko = ko_chunk and load(ko_chunk)() or {}
-- en is materialised on first touch; the original module writes three
-- quest_status keys into it during load, which become raw keys here.
var_0_0.en = __sb_lazy_lang('en')

setmetatable(var_0_0, { __index = function(t, key)
  if type(key) ~= 'string' then return nil end
  local chunk = __sb_i18n_lua_chunk(key)
  if not chunk then return nil end -- unknown language stays absent, as in the original
  local lang_table = load(chunk)()
  rawset(t, key, lang_table)
  return lang_table
end})

local var_0_6

local function var_0_7(arg_8_0, arg_8_1, arg_8_2)
  if arg_8_0 == nil then return arg_8_2 end
  return __sb_i18n_get(arg_8_0, arg_8_1 or "ko", arg_8_2)
end

function var_0_6(arg_9_0)
	if type(arg_9_0) ~= "string" then
		return false
	end

	for iter_9_0 = 1, math.max(0, #arg_9_0 - 2) do
		local var_9_0, var_9_1, var_9_2 = arg_9_0:byte(iter_9_0, iter_9_0 + 2)

		if var_9_0 and var_9_1 and var_9_2 and var_9_0 >= 234 and var_9_0 <= 237 and var_9_1 >= 128 and var_9_1 <= 191 and var_9_2 >= 128 and var_9_2 <= 191 then
			return true
		end
	end

	return false
end

local function var_0_8(arg_10_0)
	if type(arg_10_0) ~= "string" then
		return nil
	end

	local var_10_0 = arg_10_0:match("%(([^()]*)%)%s*$")

	if not var_10_0 or not var_10_0:match("[A-Za-z]") then
		return nil
	end

	local var_10_1 = var_10_0:gsub("%.png$", ""):gsub("^%s+", ""):gsub("%s+$", "")

	if var_10_1 == "" then
		return nil
	end

	return var_10_1
end

local function var_0_9(arg_11_0, arg_11_1)
	if arg_11_0 ~= nil and not var_0_6(arg_11_0) then
		return arg_11_0
	end

	if arg_11_1 ~= nil and not var_0_6(arg_11_1) then
		return arg_11_1
	end

	return nil
end

var_0_0.unitNameMap = {
	["수호 골렘"] = "Guardian Golem",
	폭파대장 = "Demolitionist",
	GuardianGolem = "Guardian Golem",
	MiniColossus = "Colossus",
	MiniPanther = "Black Panther",
	["해골 투사_aspd02"] = "Skull Fighter",
	MiniHorseMan03_hp03 = "Elf Cavalry",
	MiniHorseMan03_hp02 = "Holy Cavalier",
	MiniHorseMan = "Cavalry",
	MiniMage = "Mage",
	["사신 기사"] = "Reaper Knight",
	MiniArcherMan = "Archer",
	["화염 기사"] = "Fire Knight",
	스파르타 = "Spartan",
	["공허 기사"] = "Void Knight",
	["곰 (Bear)"] = "Bear",
	암기사 = "Shadow Knight",
	곰 = "Bear",
	["야수 기사"] = "Beast Knight",
	["해골 기사"] = "Skull Fighter",
	멧돼지 = "Boar",
	["거신 (Colossus)"] = "Colossus",
	흑위병 = "Black Guard",
	거신 = "Colossus",
	["흑표범 (Black Panther)"] = "Black Panther",
	슬레이어 = "Slayer",
	흑표범 = "Black Panther",
	["해골 투사"] = "Skull Fighter",
	["우드 워든"] = "Wood Warden",
	마검사 = "Magic Swordsman",
	["암흑 장군"] = "Dark General",
	암흑사수 = "Dark Archer",
	글룸 = "Gloom",
	["언데드 거한"] = "Undead Brute",
	글로리 = "Glory",
	["루나 현자"] = "Luna Sage",
	철퇴병 = "Mace Soldier",
	["현자 엘프"] = "Sage Elf",
	전사 = "Warrior",
	["암흑 술사"] = "Dark Mage",
	망령 = "Wraith",
	젠 = "Zen",
	검성제 = "Sword Emperor",
	천사 = "Angel",
	성황 = "Holy Emperor",
	타락천사 = "Fallen Angel",
	["파멸의 천사"] = "Angel of Ruin",
	경기병 = "Light Cavalry",
	결투사 = "Duelist",
	환수기병 = "Beast Cavalry",
	우르간 = "Urgan",
	아포칼립스 = "Apocalypse",
	["데스 로드"] = "Death Lord",
	["하이 엘프 기병"] = "High Elf Cavalry",
	["데스 나이트"] = "Death Knight",
	["야만 기병"] = "Barbarian Cavalry",
	그리즐 = "Grizzle",
	월광사제 = "Moon Priestess",
	워베어 = "Warbear",
	크로노워커 = "Chrono Walker",
	성기병 = "Holy Cavalier",
	대천사 = "Archangel",
	["해골 중기병"] = "Skull Lancer",
	유닛 = "Unit",
	["페럿 (Ferret)"] = "Ferret",
	["서커스 단장 (Ringmaster)"] = "Ringmaster",
	["엘프 중기병"] = "Elf Lancer",
	["서커스 단장"] = "Ringmaster",
	["페럿 조련사 (Ferret Tamer)"] = "Ferret Tamer",
	["환술사 (Illusionist)"] = "Illusionist",
	암검사 = "Dark Swordsman",
	환술사 = "Illusionist",
	["트릭스터 (Trickster)"] = "Trickster",
	["엘프 병사"] = "Elf Soldier",
	철기병 = "Iron Cavalry",
	["엘프 궁수"] = "Elf Archer",
	["사수 병사"] = "Marksman Soldier",
	비술사 = "Arcanist",
	["멧돼지 (Boar.png)"] = "Boar",
	팔라딘 = "Paladin",
	RarePaladin = "Paladin",
	템플러 = "Templar",
	성기사 = "Holy Knight",
	사령기병 = "Dread Cavalry",
	치유술사 = "Healer",
	리치로드 = "Lich Lord",
	리치 = "Lich",
	팬텀 = "Phantom",
	듀라한 = "Dullahan",
	레버넌트 = "Revenant",
	레이븐 = "Raven",
	스펙터 = "Specter",
	랜서 = "Lancer",
	셰이드 = "Shade",
	나이트메어 = "Nightmare",
	워록 = "Warlock",
	흑마법사 = "Dark Mage",
	늑대 = "Wolf",
	망령병 = "Wraith Spearman",
	미라지 = "Mirage",
	환영사수 = "Illusion Archer",
	수호자 = "Guardian",
	페이즈 = "Phase",
	예언자 = "Oracle",
	예지술사 = "Diviner",
	빙결여제 = "Frost Empress",
	서리칼날 = "Frostblade",
	샐러맨더 = "Salamander",
	화령술사 = "Flamecaller",
	플레어 = "Flare",
	염투사 = "Flame Fighter",
	도미니온 = "Dominion",
	안틀러 = "Antler",
	발키리 = "Valkyrie",
	천공병 = "Sky Spearman",
	세라프 = "Seraph",
	큐피드 = "Cupid",
	["초승달 여왕"] = "Crescent Queen",
	망자 = "Undead",
	이클립스 = "Eclipse",
	은빛사수 = "Silver Sniper",
	소울리퍼 = "Soul Reaper",
	리퍼 = "Reaper",
	프랑켄슈타인 = "Frankenstein",
	빅터 = "Victor",
	성배기사 = "Grail Knight",
	백기사 = "White Knight",
	심판관 = "Arbiter",
	["망자 검병"] = "Undead Swordman",
	마그누스 = "Magnus",
	["해골 마도사"] = "Skull Mage",
	게이즈 = "Gaze",
	["원시 법사"] = "Primitive Mage",
	켄타우로스 = "Centaur",
	켄타로우스 = "Centaur",
	["초원 기병"] = "Steppe Cavalry",
	["광폭 기병"] = "Rampage Cavalry",
	마도사 = "Sorcerer",
	MiniSwordMan = "Warrior",
	["야생 법사"] = "Wild Mage",
	["엘프 근위병"] = "Elf Guard",
	MiniSpearMan = "Spearman",
	["엘프 주술사"] = "Elf Shaman",
	대마법사 = "Archmage",
	대주술사 = "Arch-Shaman",
	주술사 = "Shaman",
	글래디에이터 = "Gladiator",
	순찰자 = "Patroller",
	["숲의 심장"] = "Wildheart",
	실반 = "Sylvan",
	운디네 = "Undine",
	수정술사 = "Crystal Mage",
	["불 정령"] = "Fire Spirit",
	엔트 = "Ent",
	["화염 정령"] = "Flame Spirit",
	["엘프 기병"] = "Elf Cavalry",
	["엘프 현자"] = "Elf Sage",
	["엘프 법사"] = "Elf Mage",
	["투기 창병"] = "Arena Spearman",
	MiniHorseMan03 = "Heavy Cavalry",
	해골술사 = "Bone Mage",
	처형자 = "Executioner",
	마법사 = "Mage",
	심연술사 = "Abyss Mage",
	["엘프 기사"] = "Elf Knight",
	침묵병 = "Silencer",
	금단술사 = "Forbidden Mage",
	허스칼 = "Huscarl",
	엘드가드 = "Eldguard",
	["해골 근위병"] = "Skull Guard",
	캐노니어 = "Cannoneer",
	화포수 = "Artillerist",
	["소울 리퍼"] = "Soul Reaper",
	아크메이지 = "Archmage",
	크러셔 = "Crusher",
	["그린 섀도우"] = "Green Shadow",
	["엘프 창병"] = "Elf Spearman",
	석궁수 = "Crossbowman",
	기사 = "Knight",
	약탈자 = "Raider",
	해적왕 = "Pirate King",
	보병 = "Infantry",
	해적 = "Pirate",
	랜스마스터 = "Lance Master",
	창술사 = "Spear Adept",
	["윙드 후사르"] = "Winged Hussar",
	후사르 = "Hussar",
	창투사 = "Spear Fighter",
	["고대 창병"] = "Ancient Spearman",
	검황 = "Sword Emperor",
	황제 = "Emperor",
	중기병 = "Heavy Cavalry",
	["백골 창병"] = "Bone Spearman",
	돌격병 = "Charger",
	근위병 = "Guard",
	MiniSpearMan03 = "Guard",
	창위병 = "Spearguard",
	MiniSpearMan02 = "Spearguard",
	장궁병 = "Longbowman",
	MiniArcherMan03 = "Longbowman",
	창병 = "Spearman",
	MiniArcherMan02 = "Crossbowman",
	["바이올렛 둠"] = "Violet Doom",
	MiniSwordMan03 = "Knight",
	병사 = "Soldier",
	MiniSwordMan02 = "Soldier",
	바이올 = "Viol",
	["망자 도살자"] = "Undead Butcher",
	["로빈 후드"] = "Robin Hood",
	암사수 = "Dark Archer",
	RingmasterFerret = "Ferret",
	["해골 사수"] = "Skull Marksman",
	광대 = "Jester",
	["엘프 사수"] = "Elf Marksman",
	["광대 (Jester)"] = "Jester",
	바그 = "Bagg",
	척탄병 = "Grenadier",
	["언데드 흉물"] = "Undead Abomination",
	명궁 = "Sharpshooter",
	부패자 = "Rotter",
	카오스 = "Chaos",
	루시엘 = "Luciel",
	["본 메이지"] = "Bone Mage",
	기병 = "Cavalry",
	기본 = "Basic",
	["최고 유닛"] = "Best Unit",
	해골궁수 = "Skeleton Archer",
	궁수 = "Archer",
	페럿 = "Ferret",
	투사 = "Fighter",
	["페럿 조련사"] = "Ferret Tamer",
	트릭스터 = "Trickster",
	총포수 = "Gunslinger",
	정찰병 = "Scout",
	MiniPrinceMan = "Duelist",
	["엔트 로드"] = "Ent Lord",
	FerretTamer = "Ferret Tamer",
	["미끼 인형"] = "Decoy Dummy",
	드루이드 = "Druid",
	DecoyDummy = "Decoy Dummy"
}
var_0_0.unitNameDisplayMap = {
	["Undead Abomination"] = "언데드 흉물",
	["Undead Butcher"] = "망자 도살자",
	["예언자 (Oracle)"] = "예언자",
	Seraph = "세라프",
	["리치로드 (Lich Lord)"] = "리치로드",
	["해골 투사_aspd02"] = "해골 투사",
	["Soul Reaper"] = "소울리퍼",
	Reaper = "리퍼",
	Specter = "스펙터",
	["Undead Brute"] = "언데드 거한",
	Undead = "망자",
	Lich = "리치",
	["Lich Lord"] = "리치로드",
	["Fallen Angel"] = "타락천사",
	Shade = "셰이드",
	Nightmare = "나이트메어",
	["나이트메어 (Nightmare)"] = "나이트메어",
	Wildheart = "숲의 심장",
	["숲의 심장 (Wildheart)"] = "숲의 심장",
	["크로노워커 (Chrono Walker)"] = "크로노워커",
	["Grail Knight"] = "성배기사",
	Phantom = "팬텀",
	["White Knight"] = "백기사",
	Dullahan = "듀라한",
	Slayer = "슬레이어",
	["페이즈 (Phase)"] = "페이즈",
	["Skull Fighter"] = "해골 투사",
	["Dark Mage"] = "흑마법사",
	Warlock = "워록",
	Archmage = "아크메이지",
	["Abyss Mage"] = "심연술사",
	["아크메이지 (Archmage)"] = "아크메이지",
	["환수기병 (Beast Cavalry)"] = "환수기병",
	["워록 (Warlock)"] = "워록",
	["실반 (Sylvan)"] = "실반",
	Oracle = "예언자",
	Diviner = "예지술사",
	["Forbidden Mage"] = "금단술사",
	["흑마법사 (Dark Mage)"] = "흑마법사",
	["사령기병 (Dread Cavalry)"] = "사령기병",
	["심연술사 (Abyss Mage)"] = "심연술사",
	켄타로우스 = "켄타우로스",
	["켄타로우스 (Centaur)"] = "켄타우로스",
	엘프병사 = "엘프 병사",
	엘프기사 = "엘프 기사",
	해골기사 = "해골 기사",
	공허기사 = "공허 기사",
	화염기사 = "화염 기사",
	사신기사 = "사신 기사",
	엔트로드 = "엔트 로드",
	["큐피드 (Cupid)"] = "큐피드",
	["은빛사수 (Silver Sniper)"] = "은빛사수",
	["세라프 (Seraph)"] = "세라프",
	["이클립스 (Eclipse)"] = "이클립스",
	["랜서 (Lancer)"] = "랜서",
	["천공병 (Sky Spearman)"] = "천공병",
	["창술사 (Spear Adept)"] = "창술사",
	["랜스마스터 (Lance Master)"] = "랜스마스터",
	우드워든 = "우드 워든",
	["Lance Master"] = "랜스마스터",
	Valkyrie = "발키리",
	["Spear Adept"] = "창술사",
	["Sky Spearman"] = "천공병",
	Lancer = "랜서",
	암흑장군 = "암흑 장군",
	엘프기병 = "엘프 기병",
	본메이지 = "본 메이지",
	암흑술사 = "암흑 술사",
	원시법사 = "원시 법사",
	야생법사 = "야생 법사",
	엘프법사 = "엘프 법사",
	엘프창병 = "엘프 창병",
	엘프궁수 = "엘프 궁수",
	Apocalypse = "아포칼립스",
	["Crescent Queen"] = "초승달 여왕",
	["Moon Priestess"] = "월광사제",
	["Dread Cavalry"] = "사령기병",
	야수기사 = "야수 기사",
	["Beast Cavalry"] = "환수기병",
	["망자 검병 (Undead Swordman)"] = "망자 검병",
	["Chrono Walker"] = "크로노워커",
	Phase = "페이즈",
	Sylvan = "실반",
	Sharpshooter = "명궁",
	CrownRevenant = "레버넌트",
	Cupid = "큐피드",
	["Silver Sniper"] = "은빛사수",
	Eclipse = "이클립스",
	["Angel of Ruin"] = "파멸의 천사",
	["발키리 (Valkyrie)"] = "발키리",
	Dominion = "도미니온",
	Archangel = "대천사",
	Angel = "천사",
	["월광사제 (Moon Priestess)"] = "월광사제",
	["초승달 여왕 (Crescent Queen)"] = "초승달 여왕",
	["아포칼립스 (Apocalypse)"] = "아포칼립스",
	["셰이드 (Shade)"] = "셰이드",
	["천사 (Angel)"] = "천사",
	["대천사 (Archangel)"] = "대천사",
	["도미니온 (Dominion)"] = "도미니온",
	["타락천사 (Fallen Angel)"] = "타락천사",
	["파멸의 천사 (Angel of Ruin)"] = "파멸의 천사",
	["스펙터 (Specter)"] = "스펙터",
	LegendarySpecter = "스펙터",
	["리퍼 (Reaper)"] = "리퍼",
	["소울리퍼 (Soul Reaper)"] = "소울리퍼",
	["성배기사 (Grail Knight)"] = "성배기사",
	["팬텀 (Phantom)"] = "팬텀",
	["백기사 (White Knight)"] = "백기사",
	["듀라한 (Dullahan)"] = "듀라한",
	["슬레이어 (Slayer)"] = "슬레이어",
	["명궁 (Sharpshooter)"] = "명궁",
	["금단술사 (Forbidden Mage)"] = "금단술사",
	Rotter = "부패자",
	["리치 (Lich)"] = "리치",
	["망자 (Undead)"] = "망자",
	["부패자 (Rotter)"] = "부패자",
	["언데드 거한 (Undead Brute)"] = "언데드 거한",
	["언데드 흉물 (Undead Abomination)"] = "언데드 흉물",
	["망자 도살자 (Undead Butcher)"] = "망자 도살자",
	["예지술사 (Diviner)"] = "예지술사",
	["Undead Swordman"] = "망자 검병"
}

function var_0_0.normalizeUnitName(arg_12_0)
	if arg_12_0 == "SpearRevenant" then
		arg_12_0 = "레버넌트"
	end

	return var_0_7("unit.display." .. tostring(arg_12_0 or ""), "ko", var_0_0.unitNameDisplayMap[arg_12_0] or arg_12_0)
end

var_0_0.classTypeMap = {
	파쇄형 = "Breaker",
	철벽형 = "Tank",
	암살형 = "Assassin",
	범위형 = "Area",
	소환형 = "Summoner",
	공격형 = "Striker",
	전면형 = "Frontline",
	증폭형 = "Amplifier",
	공속형 = "Swift",
	치명형 = "Critical",
	회복형 = "Healer",
	균형형 = "Balanced",
	확산형 = "Diffusion",
	방어형 = "Defender",
	일반형 = "Normal"
}

function var_0_0.translateClassType(arg_13_0, arg_13_1)
	arg_13_1 = arg_13_1 or "ko"

	if not arg_13_0 then
		return arg_13_0
	end

	local var_13_0 = arg_13_1 == "en" and (var_0_0.classTypeMap[arg_13_0] or arg_13_0) or arg_13_0

	if arg_13_1 == "en" then
		var_13_0 = var_0_9(var_13_0, "")
	end

	return var_0_7("class_type." .. tostring(arg_13_0), arg_13_1, var_13_0)
end

function var_0_0.findUnitName(arg_14_0, arg_14_1)
	local var_14_0 = var_0_0[arg_14_1]

	if type(arg_14_0) ~= "string" or not var_14_0 then
		return nil
	end

	local var_14_1 = var_0_0.normalizeUnitName(arg_14_0)
	local var_14_2 = var_14_0["unit.name." .. arg_14_0] or var_14_0["unit.name." .. tostring(var_14_1)]

	if var_14_2 then
		return var_14_2
	end

	local var_14_3 = var_0_8(arg_14_0)

	if var_14_3 then
		local var_14_4 = arg_14_0:match("^(.-)%s*%([^()]+%)%s*$")
		local var_14_5 = var_14_4 and var_0_0.normalizeUnitName(var_14_4)
		local var_14_6 = var_14_5 and var_14_0["unit.name." .. var_14_5]

		if var_14_6 then
			return var_14_6
		end
	end

	var_14_3 = var_14_3 or var_0_0.unitNameMap[var_14_1] or var_0_0.unitNameMap[arg_14_0] or arg_14_0

	local var_14_7 = var_0_0.normalizeUnitName(var_14_3)
	local var_14_8 = var_14_0["unit.name." .. tostring(var_14_7)] or var_14_0["unit.name." .. var_14_3]

	if var_14_8 then
		return var_14_8
	end

	for iter_14_0, iter_14_1 in ipairs((var_0_0.unitNameAliasKeys or {})[var_14_3] or {}) do
		local var_14_9 = var_14_0["unit.name." .. iter_14_1]

		if var_14_9 then
			return var_14_9
		end
	end

	return nil
end

function var_0_0.translateUnitName(arg_15_0, arg_15_1)
	arg_15_1 = arg_15_1 or "ko"

	if type(arg_15_0) ~= "string" then
		return arg_15_0
	end

	local var_15_0 = arg_15_0
	local var_15_1 = arg_15_0:match("^그림자 (.+)$") or arg_15_0:match("^ENEMY_(.+)$")

	if var_15_1 then
		local var_15_2

		if var_0_0.enemyNameMap[var_15_1] or var_0_0.enemyNameKoMap[var_15_1] or var_0_0.en and var_0_0.en["enemy.name." .. var_15_1] or var_0_0.ko and var_0_0.ko["enemy.name." .. var_15_1] then
			var_15_2 = var_0_0.getEnemyName(var_15_1, nil, arg_15_1)
		else
			var_15_2 = var_0_0.translateUnitName(var_15_1, arg_15_1)
		end

		return string.format(var_0_0.getText("unit_shadow_name_fmt", arg_15_1), var_15_2)
	end

	if arg_15_1 == "en" then
		local var_15_3 = var_0_7("unit.name." .. tostring(var_15_0 or ""), arg_15_1, nil)

		if var_15_3 then
			return var_15_3
		end

		local var_15_4 = var_0_8(var_15_0)

		if var_15_4 then
			return var_0_0.findUnitName(var_15_0, arg_15_1) or var_15_4
		end
	end

	local var_15_5 = var_0_0.findUnitName(arg_15_0, arg_15_1)

	if var_15_5 then
		return var_15_5
	end

	arg_15_0 = var_0_0.normalizeUnitName(arg_15_0)

	if arg_15_0 then
		local var_15_6 = arg_15_1 == "en" and (var_0_0.unitNameMap[arg_15_0] or var_0_0.unitNameMap[var_15_0] or arg_15_0) or arg_15_0

		if arg_15_1 ~= "ko" and arg_15_1 ~= "en" then
			var_15_6 = var_0_0.findUnitName(var_15_0, "en") or var_0_0.unitNameMap[arg_15_0] or var_0_0.unitNameMap[var_15_0] or var_0_8(var_15_0) or arg_15_0
		end

		if arg_15_1 == "en" then
			var_15_6 = var_0_9(var_15_6, var_0_8(var_15_0) or tostring(var_15_0 or arg_15_0 or "")) or "Unknown"
		end

		return var_0_7("unit.name." .. tostring(arg_15_0), arg_15_1, var_15_6)
	end

	return arg_15_0
end

var_0_0.imprintNameMap = {
	chill = "Chill",
	chain = "Chain",
	shrink = "Shrink",
	fear = "Fear",
	enlarge = "Enlarge",
	self_destruct = "Self-Destruct",
	earthquake = "Earthquake",
	lifesteal = "Lifesteal",
	colossus_descent = "Colossus",
	block = "Block",
	ruin = "Ruin",
	poison = "Poison",
	majesty = "Majesty",
	knockback = "Knockback",
	revival = "Revival",
	bash = "Bash",
	skyward_strike = "Skyward Strike",
	relentless = "Relentless",
	soul_split = "Soul Split",
	overdrive = "Overdrive",
	shadow_clone = "Shadow Clone",
	transfer = "Transfer",
	meteor = "Meteor",
	blind = "Blind",
	execute = "Execute",
	volley = "Volley",
	overlord = "Overlord",
	brace = "Buildup",
	undying_soul = "Undying Soul",
	pierce = "Pierce",
	timeless = "Timeless",
	fortify = "Fortify"
}
var_0_0.imprintShortDescMap = {
	chill = "Slow",
	chain = "Chain Hit",
	shrink = "Weaken",
	fear = "Panic",
	enlarge = "Giant Form",
	self_destruct = "Explosion",
	earthquake = "AoE Stun",
	lifesteal = "Lifesteal",
	colossus_descent = "Colossus",
	block = "Block",
	ruin = "DoT Aura",
	poison = "Poison",
	majesty = "Debuff Foes",
	knockback = "Knockback",
	revival = "Revive",
	bash = "Stun",
	skyward_strike = "Launch",
	relentless = "Combo Speed",
	soul_split = "Soul Split",
	overdrive = "Kill Boost",
	shadow_clone = "Clone",
	transfer = "Spread",
	meteor = "Cataclysm",
	blind = "Blind",
	execute = "Execute",
	volley = "Extra Strike",
	overlord = "Shadow Lord",
	brace = "Strike Boost",
	undying_soul = "Soul",
	pierce = "Piercing Hit",
	timeless = "Time Stop",
	fortify = "DMG Reduce"
}
var_0_0.imprintDescMap = {
	lifesteal_3 = "Recover 8% of dmg dealt as HP",
	enlarge_5 = "When hit: 15% chance to become Giant for 5s.",
	lifesteal_2 = "Recover 6% of dmg dealt as HP",
	enlarge_4 = "When hit: 15% chance to become Giant for 4.5s.",
	lifesteal_1 = "Recover 4% of dmg dealt as HP",
	enlarge_3 = "When hit: 15% chance to become Giant for 4s.",
	volley_4 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 100% damage.",
	enlarge_2 = "When hit: 15% chance to become Giant for 3.5s.",
	volley_5 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 130% damage.",
	enlarge_1 = "When hit: 15% chance to become Giant for 3s.",
	blind_1 = "16% chance on attack: blind target for 0.4s (attacks miss)",
	shrink_5 = "On basic attack, has a 20% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -40%, and their {aspd.png} becomes slower than this unit.",
	blind_2 = "16% chance on attack: blind target for 0.6s (attacks miss)",
	shrink_4 = "On basic attack, has a 16% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -35%, and their {aspd.png} becomes slower than this unit.",
	blind_3 = "16% chance on attack: blind target for 0.8s (attacks miss)",
	shrink_3 = "On basic attack, has a 14% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -30%, and their {aspd.png} becomes slower than this unit.",
	blind_4 = "16% chance on attack: blind target for 1s (attacks miss)",
	shrink_2 = "On basic attack, has a 12% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -25%, and their {aspd.png} becomes slower than this unit.",
	blind_5 = "16% chance on attack: blind target for 1.3s (attacks miss)",
	shrink_1 = "On basic attack, has a 10% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -20%, and their {aspd.png} becomes slower than this unit.",
	transfer_1 = "On attack, 30% of the damage dealt spreads to 1 other nearby enemy.",
	chill_5 = "On attack: reduces the target's {aspd.png} and {spd.png} by 45%.",
	transfer_2 = "On attack, 40% of the damage dealt spreads to 1 other nearby enemy.",
	chill_4 = "On attack: reduces the target's {aspd.png} and {spd.png} by 40%.",
	transfer_3 = "On attack, 35% of the damage dealt spreads to 2 other nearby enemies.",
	chill_3 = "On attack: reduces the target's {aspd.png} and {spd.png} by 35%.",
	transfer_4 = "On attack, 40% of the damage dealt spreads to 2 other nearby enemies.",
	chill_2 = "On attack: reduces the target's {aspd.png} and {spd.png} by 30%.",
	transfer_5 = "On attack, 30% of the damage dealt spreads to 3 other nearby enemies.",
	chill_1 = "On attack: reduces the target's {aspd.png} and {spd.png} by 25%.",
	overdrive_1 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +100%.",
	overdrive_2 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +150%.",
	overdrive_3 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +200%.",
	overdrive_4 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +250%.",
	overdrive_5 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +300%.",
	relentless_1 = "Gain {aspd.png} +4% per consecutive attack (max 4 stacks)",
	relentless_2 = "Gain {aspd.png} +5% per consecutive attack (max 4 stacks)",
	relentless_3 = "Gain {aspd.png} +5% per consecutive attack (max 5 stacks)",
	relentless_4 = "Gain {aspd.png} +6% per consecutive attack (max 5 stacks)",
	relentless_5 = "Gain {aspd.png} +6% per consecutive attack (max 6 stacks)",
	bash_1 = "18% chance on attack: stun target for 0.5s",
	bash_2 = "18% chance on attack: stun target for 0.7s",
	bash_3 = "18% chance on attack: stun target for 0.9s",
	bash_5 = "18% chance on attack: stun target for 1.3s",
	bash_4 = "18% chance on attack: stun target for 1.1s",
	knockback_1 = "18% chance on attack: slightly knock back target",
	volley_3 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 80% damage.",
	knockback_2 = "18% chance on attack: firmly knock back target",
	volley_2 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 60% damage.",
	knockback_3 = "18% chance on attack: push target back far",
	volley_1 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 40% damage.",
	revival_4 = "Revive once at 70% {hp.png} with +35% {atk.png} for 14s",
	revival_5 = "Revive once at 80% {hp.png} with +40% {atk.png} for 16s",
	majesty_1 = "Presence: all enemies -12% {atk.png}, -15% Max {hp.png}",
	majesty_2 = "Presence: all enemies -20% {atk.png}, -23% Max {hp.png}",
	majesty_3 = "Presence: all enemies -27% {atk.png}, -30% Max {hp.png}",
	majesty_4 = "Presence: all enemies -35% {atk.png}, -38% Max {hp.png}",
	majesty_5 = "Presence: all enemies -42% {atk.png}, -45% Max {hp.png}",
	ruin_1 = "Presence: all enemies take 6% {atk.png} as DoT/sec",
	ruin_2 = "Presence: all enemies take 9% {atk.png} as DoT/sec",
	ruin_3 = "Presence: all enemies take 12% {atk.png} as DoT/sec",
	ruin_4 = "Presence: all enemies take 16% {atk.png} as DoT/sec",
	timeless_5 = "18% chance on attack: stop time for 6s",
	ruin_5 = "Presence: all enemies take 20% {atk.png} as DoT/sec",
	timeless_4 = "15% chance on attack: stop time for 5s",
	timeless_3 = "12% chance on attack: stop time for 4s",
	timeless_2 = "10% chance on attack: stop time for 3.5s",
	timeless_1 = "8% chance on attack: stop time for 3s",
	undying_soul_5 = "On death: remain in battle as a Soul (80% {atk.png})",
	undying_soul_4 = "On death: remain in battle as a Soul (70% {atk.png})",
	undying_soul_3 = "On death: remain in battle as a Soul (60% {atk.png})",
	undying_soul_2 = "On death: remain in battle as a Soul (50% {atk.png})",
	undying_soul_1 = "On death: remain in battle as a Soul (40% {atk.png})",
	overlord_5 = "Turn up to 4 slain enemies into powerful followers. Boss followers stay only until the next boss fight.",
	overlord_4 = "Turn up to 4 slain enemies into stronger followers. Boss followers stay only until the next boss fight.",
	overlord_3 = "Turn up to 4 slain enemies into followers. Boss followers stay only until the next boss fight.",
	overlord_2 = "Turn up to 3 slain enemies into followers. Boss followers stay only until the next boss fight.",
	overlord_1 = "Turn up to 2 slain enemies into followers. Boss followers stay only until the next boss fight.",
	colossus_descent_5 = "Summon a Colossus ({hp.png} 400%, {atk.png} 90%). Knockback stuns 0.8s",
	colossus_descent_4 = "Summon a Colossus ({hp.png} 340%, {atk.png} 75%). Knockback stuns 0.6s",
	colossus_descent_3 = "Summon a Colossus ({hp.png} 300%, {atk.png} 60%). Knockback stuns 0.4s",
	colossus_descent_2 = "Summon a Colossus ({hp.png} 240%, {atk.png} 50%)",
	colossus_descent_1 = "Summon a Colossus ({hp.png} 200%, {atk.png} 40%)",
	block_5 = "30% chance to block incoming attacks",
	block_4 = "26% chance to block incoming attacks",
	block_3 = "22% chance to block incoming attacks",
	block_2 = "18% chance to block incoming attacks",
	block_1 = "15% chance to block incoming attacks",
	poison_5 = "25% chance on attack: poison the target for 5s, dealing 2% of its max {hp.png} every 0.5s",
	poison_4 = "25% chance on attack: poison the target for 4s, dealing 1.8% of its max {hp.png} every 0.5s",
	poison_3 = "25% chance on attack: poison the target for 3s, dealing 1.6% of its max {hp.png} every 0.5s",
	poison_2 = "25% chance on attack: poison the target for 2.5s, dealing 1.4% of its max {hp.png} every 0.5s",
	poison_1 = "25% chance on attack: poison the target for 2s, dealing 1.2% of its max {hp.png} every 0.5s",
	knockback_5 = "18% chance on attack: launch target far away",
	knockback_4 = "18% chance on attack: powerfully knock back target",
	revival_3 = "Revive once at 60% {hp.png} with +30% {atk.png} for 12s",
	revival_2 = "Revive once at 50% {hp.png} with +25% {atk.png} for 10s",
	revival_1 = "Revive once at 40% {hp.png} with +20% {atk.png} for 8s",
	skyward_strike_5 = "Hits have a 12% chance to launch the enemy into the air for 1.2s. When it lands, nearby enemies take 200% {atk.png} damage.",
	skyward_strike_4 = "Hits have a 12% chance to launch the enemy into the air for 1.1s. When it lands, nearby enemies take 175% {atk.png} damage.",
	skyward_strike_3 = "Hits have a 12% chance to launch the enemy into the air for 1s. When it lands, nearby enemies take 150% {atk.png} damage.",
	skyward_strike_2 = "Hits have a 12% chance to launch the enemy into the air for 0.9s. When it lands, nearby enemies take 130% {atk.png} damage.",
	skyward_strike_1 = "Hits have a 12% chance to launch the enemy into the air for 0.8s. When it lands, nearby enemies take 110% {atk.png} damage.",
	soul_split_5 = "Basic attack hits pull the enemy's soul out of its body for 5s. Damage dealt to the soul is also dealt to the body.",
	soul_split_4 = "Basic attack hits pull the enemy's soul out of its body for 4.5s. Damage dealt to the soul is also dealt to the body.",
	soul_split_3 = "Basic attack hits pull the enemy's soul out of its body for 4s. Damage dealt to the soul is also dealt to the body.",
	soul_split_2 = "Basic attack hits pull the enemy's soul out of its body for 3.5s. Damage dealt to the soul is also dealt to the body.",
	soul_split_1 = "Basic attack hits pull the enemy's soul out of its body for 3s. Damage dealt to the soul is also dealt to the body.",
	shadow_clone_5 = "Summon a near-equal clone. Respawns after 2s",
	shadow_clone_4 = "Summon an even more powerful clone. Respawns after 2s",
	shadow_clone_3 = "Summon a powerful clone. Respawns after 2s",
	shadow_clone_2 = "Summon a stronger clone. Respawns after 2s",
	shadow_clone_1 = "Summon a clone to fight alongside you. Respawns after 2s",
	meteor_5 = "Basic attacks have a 10% chance to call down a meteor, dealing 300% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	meteor_4 = "Basic attacks have a 10% chance to call down a meteor, dealing 270% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	meteor_3 = "Basic attacks have a 10% chance to call down a meteor, dealing 240% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	meteor_2 = "Basic attacks have a 10% chance to call down a meteor, dealing 210% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	meteor_1 = "Basic attacks have a 10% chance to call down a meteor, dealing 180% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	earthquake_5 = "Attacks have a 12% chance to deal 180% {atk.png} damage to all enemies on the battlefield and stun them.",
	earthquake_4 = "Attacks have a 12% chance to deal 160% {atk.png} damage to all enemies on the battlefield and stun them.",
	earthquake_3 = "Attacks have a 12% chance to deal 140% {atk.png} damage to all enemies on the battlefield and stun them.",
	earthquake_2 = "Attacks have a 12% chance to deal 120% {atk.png} damage to all enemies on the battlefield and stun them.",
	earthquake_1 = "Attacks have a 12% chance to deal 100% {atk.png} damage to all enemies on the battlefield and stun them.",
	execute_5 = "On hit, instantly kills enemies at 18% {hp.png} or less.",
	execute_4 = "On hit, instantly kills enemies at 16% {hp.png} or less.",
	execute_3 = "On hit, instantly kills enemies at 14% {hp.png} or less.",
	execute_2 = "On hit, instantly kills enemies at 12% {hp.png} or less.",
	execute_1 = "On hit, instantly kills enemies at 10% {hp.png} or less.",
	brace_5 = "After a basic attack, the next basic attack is empowered by {atk.png} +80%.",
	brace_4 = "After a basic attack, the next basic attack is empowered by {atk.png} +65%.",
	brace_3 = "After a basic attack, the next basic attack is empowered by {atk.png} +50%.",
	brace_2 = "After a basic attack, the next basic attack is empowered by {atk.png} +35%.",
	brace_1 = "After a basic attack, the next basic attack is empowered by {atk.png} +25%.",
	pierce_5 = "Basic attacks pierce up to 3 additional targets, dealing {atk.png} 35% damage.",
	pierce_4 = "Basic attacks pierce up to 2 additional targets, dealing {atk.png} 45% damage.",
	pierce_3 = "Basic attacks pierce up to 2 additional targets, dealing {atk.png} 35% damage.",
	pierce_2 = "Basic attacks pierce up to 1 additional target, dealing {atk.png} 35% damage.",
	pierce_1 = "Basic attacks pierce up to 1 additional target, dealing {atk.png} 25% damage.",
	fortify_5 = "DMG taken -34%",
	fortify_4 = "DMG taken -31%",
	fortify_3 = "DMG taken -27%",
	fortify_2 = "DMG taken -22%",
	fortify_1 = "DMG taken -15%",
	chain_5 = "On hit: chain to 5 nearest enemies",
	chain_4 = "On hit: chain to 4 nearest enemies",
	chain_3 = "On hit: chain to 3 nearest enemies",
	chain_2 = "On hit: chain to 2 nearest enemies",
	chain_1 = "On hit: chain to 1 nearest enemy",
	fear_5 = "Hits have a 25% chance to make the target flee in fear for 1.2s.",
	fear_4 = "Hits have a 22% chance to make the target flee in fear for 1.1s.",
	fear_3 = "Hits have a 19% chance to make the target flee in fear for 1s.",
	fear_2 = "Hits have a 17% chance to make the target flee in fear for 0.9s.",
	fear_1 = "Hits have a 15% chance to make the target flee in fear for 0.8s.",
	self_destruct_5 = "On death, explodes, dealing 100% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_4 = "On death, explodes, dealing 90% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_3 = "On death, explodes, dealing 80% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_2 = "On death, explodes, dealing 70% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_1 = "On death, explodes, dealing 60% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	lifesteal_5 = "Recover 12% of dmg dealt as HP",
	lifesteal_4 = "Recover 10% of dmg dealt as HP"
}
var_0_0.randomOptionNameMap = {
	["24"] = "Combat Experience",
	["14"] = "Leadership",
	["23"] = "Calculated Luck",
	["13"] = "Golden Egg",
	["22"] = "Skill Acceleration",
	["12"] = "Packed Lunch",
	["20"] = "Reckoning Day",
	["11"] = "Blood Pact",
	["21"] = "Boss Slayer",
	["10"] = "Battle Fervor",
	["19"] = "Base Guardian",
	["09"] = "Blood Rage",
	["18"] = "Emergency Fund",
	["08"] = "Berserk",
	["17"] = "Lone Wolf",
	["07"] = "Undying",
	["32"] = "Heavyweight",
	["06"] = "Kill Haste",
	["31"] = "Bounty",
	["05"] = "Finishing Blow",
	["30"] = "Chain Casting",
	["04"] = "Opening Strike",
	["29"] = "Anchored Stance",
	["03"] = "Reflex",
	["28"] = "Rapid Strikes",
	["02"] = "Survival Instinct",
	["27"] = "Opportunity Strikes",
	["01"] = "Battle Instinct",
	["26"] = "Versatile",
	["16"] = "Kill Recovery",
	["25"] = "Predatory Instinct",
	["15"] = "Combat Shift"
}
var_0_0.randomOptionEffectMap = {
	["24"] = "Every 10 enemies killed: basic attack damage +1%.",
	["14"] = "This unit doesn't count toward max units",
	["23"] = "Every 2 nudges or blasts that create a new winning line grant {atk.png} +1%.",
	["13"] = "On absorb: {essence.png} +1~5",
	["22"] = "Active skill cooldown -8~16%",
	["12"] = "On absorb: Absorb LV +1~5",
	["20"] = "{atk.png} +30~50% in Judgment Wave",
	["11"] = "{atk.png} +4~8% per fallen ally",
	["21"] = "{atk.png} +30~50% in Boss Wave",
	["10"] = "Every 2s after combat begins: {atk.png} +3~7% per stack (max 5 stacks)",
	["19"] = "Prioritize enemies near the base and deal {atk.png} +15~35% damage to that enemy",
	["09"] = "Missing HP grants up to {atk.png} +25~45%",
	["18"] = "On absorb: {gold.png} +50~250",
	["08"] = "{atk.png} +18~32% / Damage Taken +10~18%",
	["17"] = "If there are no other allies of the same family: {atk.png} +8~16%, damage taken -3~7%",
	["07"] = "On death: survive once for 1s at 1 {hp.png}",
	["32"] = "Occupies 2 unit slots. {hp.png} +50%, {atk.png} +35%.",
	["06"] = "On kill: {aspd.png} +15~35% for 5s",
	["31"] = "Gain {gold.png} +5~9 for each enemy killed.",
	["05"] = "Last enemy {atk.png} +15~35%",
	["30"] = "Kills with an attack skill reduce its remaining cooldown by 15~35%. Once per cast.",
	["04"] = "First attack {atk.png} +25~45%",
	["29"] = "Cannot move voluntarily. {dist.png} +40, {atk.png} +15%.",
	["03"] = "{aspd.png} +4~8%",
	["28"] = "{aspd.png} +40%. {atk.png} -30%.",
	["02"] = "{hp.png} +8~12%",
	["27"] = "Basic attack damage +15~35% against debuffed enemies.",
	["01"] = "{atk.png} +6~10%",
	["26"] = "Receives the effects of every family's basic training manuals you own, regardless of its own family.",
	["16"] = "On kill, restore 4~8% of max {hp.png}. Up to 3 times per battle",
	["25"] = "Basic attacks prioritize the attackable enemy with the lowest current {hp.png}.",
	["15"] = "Above 50% HP: {atk.png} +20%. At 50% HP or below: Damage Taken -20%"
}

function var_0_0.getRandomOptionEffect(arg_16_0, arg_16_1, arg_16_2, arg_16_3)
	arg_16_2 = arg_16_2 or "ko"

	if not arg_16_0 then
		return arg_16_2 == "en" and var_0_9(arg_16_1, "") or arg_16_1
	end

	local var_16_0 = tostring(arg_16_0)
	local var_16_1 = arg_16_2 == "en" and (var_0_0.randomOptionEffectMap[var_16_0] or arg_16_1) or arg_16_1

	if arg_16_2 == "en" then
		var_16_1 = var_0_9(var_16_1, "")
	end

	local var_16_2 = var_0_7("random_option.effect." .. var_16_0, arg_16_2, var_16_1)

	if var_16_0 == "23" and arg_16_3 then
		local var_16_3 = var_0_7("random_option.calculated_luck_total", arg_16_2, arg_16_2 == "en" and "Accumulated: {atk.png} +%d%%" or "누적: {atk.png} +%d%%")
		local var_16_4, var_16_5 = require("src.data.randomoption").getCalculatedLuckProgress(arg_16_3)
		local var_16_6 = var_0_7("random_option.calculated_luck_progress", arg_16_2, arg_16_2 == "en" and "Progress to next increase: %d / 2" or "다음 성장까지 %d / 2")

		var_16_2 = var_16_2 .. "\n" .. var_16_3:format(var_16_4) .. "\n" .. var_16_6:format(var_16_5)
	elseif var_16_0 == "24" and arg_16_3 then
		local var_16_7, var_16_8 = require("src.data.randomoption").getCombatExperienceProgress(arg_16_3)
		local var_16_9 = var_0_7("random_option.combat_experience_total", arg_16_2, arg_16_2 == "en" and "Basic attack damage +%d%%" or "기본 공격 피해 +%d%%")
		local var_16_10 = var_0_7("random_option.combat_experience_progress", arg_16_2, arg_16_2 == "en" and "Progress to next increase: %d / 10" or "다음 성장까지 %d / 10")

		var_16_2 = var_16_2 .. "\n" .. var_16_9:format(var_16_7) .. "\n" .. var_16_10:format(var_16_8)
	end

	return var_16_2
end

local var_0_10 = {
	"~",
	"～",
	"–",
	"—"
}

local function var_0_11(arg_17_0)
	local var_17_0
	local var_17_1

	for iter_17_0, iter_17_1 in ipairs(var_0_10) do
		local var_17_2, var_17_3 = arg_17_0:find("[%+%-]?%d*%.?%d+%s*" .. iter_17_1 .. "%s*[%+%-]?%d*%.?%d+%%?")

		if var_17_2 and (not var_17_0 or var_17_2 < var_17_0) then
			var_17_0, var_17_1 = var_17_2, var_17_3
		end
	end

	return var_17_0, var_17_1
end

local function var_0_12(arg_18_0, arg_18_1)
	if arg_18_1 == nil then
		return arg_18_0
	end

	arg_18_1 = tostring(arg_18_1)

	if arg_18_0 == "" then
		return arg_18_1
	end

	local var_18_0, var_18_1 = var_0_11(arg_18_0)

	if not var_18_0 then
		return arg_18_0
	end

	local var_18_2 = arg_18_0:sub(var_18_0, var_18_1)

	if var_18_2:sub(-1) == "%" and not arg_18_1:find("%", 1, true) then
		arg_18_1 = arg_18_1 .. "%"
	end

	if not var_18_2:find("^[%+%-]") then
		arg_18_1 = arg_18_1:gsub("^[%+%-]", "")
	end

	return arg_18_0:sub(1, var_18_0 - 1) .. arg_18_1 .. arg_18_0:sub(var_18_1 + 1)
end

function var_0_0.applyRandomOptionVariant(arg_19_0, arg_19_1)
	arg_19_0 = tostring(arg_19_0 or "")

	if type(arg_19_1) ~= "table" then
		return arg_19_0
	end

	arg_19_0 = var_0_12(arg_19_0, arg_19_1.value)

	return var_0_12(arg_19_0, arg_19_1.damageReduction or arg_19_1.dmgTaken)
end

var_0_0.gradeLabelMap = {
	prism = "Prism",
	special = "Special",
	normal = "Normal",
	legendary = "Legendary",
	rare = "Rare",
	advanced = "Advanced"
}

function var_0_0.getGradeLabel(arg_20_0, arg_20_1, arg_20_2)
	arg_20_2 = arg_20_2 or "ko"

	if not arg_20_0 then
		return arg_20_1
	end

	local var_20_0 = arg_20_2 == "en" and (var_0_0.gradeLabelMap[arg_20_0] or arg_20_1) or arg_20_1

	if arg_20_2 == "en" then
		var_20_0 = var_0_9(var_20_0, tostring(arg_20_0))
	end

	return var_0_7("grade.label." .. tostring(arg_20_0), arg_20_2, var_20_0)
end

function var_0_0.spawnChanceText(arg_21_0, arg_21_1)
	arg_21_0 = type(arg_21_0) == "table" and arg_21_0 or {}

	local var_21_0 = tonumber(arg_21_0.gradeChance)
	local var_21_1 = var_21_0 and var_21_0 > 0

	if arg_21_0.grade == "prism" and arg_21_0.sandboxForcedGrade ~= true and not var_21_1 and arg_21_0.goldenLeverUpgrade ~= true then
		return var_0_0.getText("spawn_jackpot_only", arg_21_1)
	end

	if not var_21_0 or not (var_21_0 >= 0) then
		return ""
	end

	local var_21_2 = var_21_0 * 100

	if math.abs(var_21_2 - math.floor(var_21_2 + 0.5)) < 1e-09 then
		return string.format("%d%%", math.floor(var_21_2 + 0.5))
	end

	if var_21_2 < 1 then
		return string.format("%.2f", var_21_2):gsub("0+$", ""):gsub("%.$", "") .. "%"
	end

	return string.format("%.1f%%", var_21_2)
end

function var_0_0.getImprintName(arg_22_0, arg_22_1, arg_22_2)
	arg_22_2 = arg_22_2 or "ko"

	if not arg_22_0 then
		return arg_22_2 == "en" and var_0_9(arg_22_1, "") or arg_22_1
	end

	local var_22_0 = tostring(arg_22_0)
	local var_22_1 = arg_22_2 == "en" and (var_0_0.imprintNameMap[arg_22_0] or var_0_0.randomOptionNameMap[var_22_0] or arg_22_1) or arg_22_1

	if arg_22_2 == "en" then
		var_22_1 = var_0_9(var_22_1, var_22_0)
	end

	return var_0_7("imprint.name." .. var_22_0, arg_22_2, var_0_7("random_option.name." .. var_22_0, arg_22_2, var_22_1))
end

function var_0_0.getImprintShortDesc(arg_23_0, arg_23_1, arg_23_2)
	arg_23_2 = arg_23_2 or "ko"

	if not arg_23_0 then
		return arg_23_2 == "en" and var_0_9(arg_23_1, "") or arg_23_1
	end

	local var_23_0 = tostring(arg_23_0)
	local var_23_1 = arg_23_2 == "en" and (var_0_0.imprintShortDescMap[arg_23_0] or arg_23_1) or arg_23_1

	if arg_23_2 == "en" then
		var_23_1 = var_0_9(var_23_1, "")
	end

	return var_0_7("imprint.short." .. var_23_0, arg_23_2, var_23_1)
end

function var_0_0.getImprintDesc(arg_24_0, arg_24_1, arg_24_2, arg_24_3)
	arg_24_3 = arg_24_3 or "ko"

	if not arg_24_0 then
		return arg_24_3 == "en" and var_0_9(arg_24_2, "") or arg_24_2
	end

	local var_24_0 = tostring(arg_24_0) .. "_" .. tostring(tonumber(arg_24_1) or 1)
	local var_24_1 = arg_24_3 == "en" and (var_0_0.imprintDescMap[var_24_0] or arg_24_2) or arg_24_2

	if arg_24_3 == "en" then
		var_24_1 = var_0_9(var_24_1, "")
	end

	return var_0_7("imprint.desc." .. var_24_0, arg_24_3, var_24_1)
end

function var_0_0.getText(arg_25_0, arg_25_1)
	return var_0_7(arg_25_0, arg_25_1 or "ko", arg_25_0)
end

function var_0_0.pluralCategory(arg_26_0, arg_26_1)
	arg_26_0 = math.floor(math.abs(tonumber(arg_26_0) or 0))

	local var_26_0 = arg_26_1 or "ko"

	if var_26_0 == "ru" or var_26_0 == "pl" then
		local var_26_1 = arg_26_0 % 10
		local var_26_2 = arg_26_0 % 100

		if var_26_0 == "ru" and var_26_1 == 1 and var_26_2 ~= 11 or var_26_0 == "pl" and arg_26_0 == 1 then
			return "one"
		end

		if var_26_1 >= 2 and var_26_1 <= 4 and (var_26_2 < 12 or var_26_2 > 14) then
			return "few"
		end

		return "many"
	elseif var_26_0 == "fr" or var_26_0 == "pt" then
		return arg_26_0 <= 1 and "one" or "other"
	elseif var_26_0 == "en" or var_26_0 == "de" or var_26_0 == "it" or var_26_0 == "es" or var_26_0 == "tr" then
		return arg_26_0 == 1 and "one" or "other"
	end

	return "other"
end

function var_0_0.getPlural(arg_27_0, arg_27_1, arg_27_2)
	arg_27_2 = arg_27_2 or "ko"

	local var_27_0 = arg_27_0 .. "_" .. var_0_0.pluralCategory(arg_27_1, arg_27_2)
	local var_27_1 = var_0_0[arg_27_2]
	local var_27_2 = var_27_1 and var_27_1[var_27_0]

	var_27_2 = var_27_2 or var_0_7(arg_27_0 .. "_other", arg_27_2, arg_27_0 .. "_other")

	local var_27_3 = tostring(var_27_2)

	return var_27_3:gsub("{n}", tostring(arg_27_1)), var_27_3
end

function var_0_0.getAwakeningText(arg_28_0, arg_28_1, arg_28_2, arg_28_3, arg_28_4)
	arg_28_4 = arg_28_4 or "ko"

	local var_28_0 = arg_28_3 and arg_28_1.stages[arg_28_3] or arg_28_1
	local var_28_1 = var_28_0 and var_28_0[arg_28_2] or ""

	var_28_1 = arg_28_2 == "name" and arg_28_4 ~= "ko" and arg_28_1.english or var_28_1

	local var_28_2 = "awakening." .. arg_28_0.version .. "." .. arg_28_1.id .. "." .. (arg_28_3 and arg_28_3 .. "." or "") .. arg_28_2

	return var_0_7(var_28_2, arg_28_4, var_28_1)
end

function var_0_0.getSkillName(arg_29_0, arg_29_1, arg_29_2)
	arg_29_2 = arg_29_2 or "ko"

	if not arg_29_0 then
		return arg_29_2 == "en" and var_0_9(arg_29_1, "") or arg_29_1
	end

	local var_29_0 = arg_29_2 == "en" and var_0_9(arg_29_1, tostring(arg_29_0)) or arg_29_1

	return var_0_7("skill.name." .. tostring(arg_29_0), arg_29_2, var_29_0)
end

function var_0_0.getSkillDesc(arg_30_0, arg_30_1, arg_30_2)
	arg_30_2 = arg_30_2 or "ko"

	if not arg_30_0 then
		return arg_30_2 == "en" and var_0_9(arg_30_1, "") or arg_30_1
	end

	local var_30_0 = arg_30_2 == "en" and var_0_9(arg_30_1, "") or arg_30_1

	return var_0_7("skill.desc." .. tostring(arg_30_0), arg_30_2, var_30_0)
end

var_0_0.questNameMap = {
	win_with_3_or_fewer_units = "Win with 3 or Fewer Units",
	rank_up_to_2 = "Promote a Unit to 2-Star",
	win_with_one_4_star = "Win a Wave with a Single 4-Star+ Unit",
	unit_with_3_imprints = "Own a Unit with 3+ Imprints",
	normal_units_only_judgement = "Clear a Judgment Wave with Only Normal Units",
	["3_units_absorbed_once"] = "Absorb at Least Once into 3 Different Units",
	win_with_1_hp = "Win a Wave with 1 HP",
	absorb_5 = "Absorb 5 Times",
	spin_60_total = "Spin the Slot Machine 60 Times",
	unique_unit_4 = "Own 4 Different Unit Types",
	reach_wave_10_no_3_star = "Reach Wave 10 Without Any 3-Star Units",
	same_unit_4 = "Own 4 of the Same Unit",
	clutch_win = "Win a Spin in the Last 2 Seconds Before Battle",
	essence_15_total = "Reach 15 Essence",
	win_with_5_or_fewer_units = "Win with 5 or Fewer Units",
	spin_20_total = "Spin the Slot Machine 20 Times",
	ranged_units_only = "Keep Only Ranged Units",
	spin_6_in_one_round = "Spin 6 Times in One Round",
	no_item_5_waves = "Don't Use Items for 5 Waves",
	no_nudge_5_waves = "Don't Use Nudge for 5 Waves",
	no_shop_5_waves = "Don't Use the Shop for 5 Waves",
	no_absorb_5_waves = "Survive 5 Waves Without Absorbing",
	advanced_promotion = "Promote a Unit Using Only Advanced+ Units",
	normal_units_only_5_waves = "Use Only Normal Units for 5 Waves",
	spin_35_total = "Spin the Slot Machine 35 Times",
	absorb_3_unique_symbols = "Absorb 3 Different Unit Types into One Unit",
	win_with_last_unit = "Win with Only 1 Unit Remaining",
	wave_death_limit_1 = "Lose 1 or Fewer Units in a Wave"
}
var_0_0.ko.quest_status_complete = "수령"
var_0_0.ko.quest_status_incomplete = "미완료"
var_0_0.ko.quest_status_locked = "닫힘"
var_0_0.en.quest_status_complete = "Claim"
var_0_0.en.quest_status_incomplete = "Incomplete"
var_0_0.en.quest_status_locked = "Locked"

function var_0_0.getQuestName(arg_31_0, arg_31_1, arg_31_2)
	arg_31_2 = arg_31_2 or "ko"

	if not arg_31_0 then
		return arg_31_2 == "en" and var_0_9(arg_31_1, "") or arg_31_1
	end

	local var_31_0 = arg_31_2 == "en" and (var_0_0.questNameMap[arg_31_0] or arg_31_1) or arg_31_1

	if arg_31_2 == "en" then
		var_31_0 = var_0_9(var_31_0, tostring(arg_31_0))
	end

	return var_0_7("quest.name." .. tostring(arg_31_0), arg_31_2, var_31_0)
end

var_0_0.stoneNameMap = {
	OmenStone = "Omen Stone",
	EclipseStone = "Eclipse Stone",
	RiftStone = "Rift Stone",
	MileStone = "MileStone",
	ZenithStone = "Zenith Stone",
	SpecialStone = "Special Stone",
	SanctumStone = "Sanctum Stone",
	TwinStone = "Twin Stone",
	ConstellationStone = "Constellation Stone",
	BreezeStone = "Breeze Stone",
	GambitStone = "Gambit Stone",
	OriginStone = "Origin Stone",
	BlessingStone = "Blessing Stone",
	GalaxyStone = "Galaxy Stone",
	MasteryStone = "Mastery Stone"
}
var_0_0.stoneDescMap = {
	OmenStone = "Choose 1 of 3 units.",
	EclipseStone = "",
	RiftStone = "",
	MileStone = "",
	ZenithStone = "",
	SpecialStone = "",
	SanctumStone = "",
	TwinStone = "Summon 2 units.",
	ConstellationStone = "Summon 3 units.",
	BreezeStone = "",
	GambitStone = "",
	OriginStone = "",
	BlessingStone = "",
	GalaxyStone = "{pwr.png}3: Summon 1 unit.\nChoose between 2 classes.",
	MasteryStone = "{pwr.png}2: Summon 1 unit.\nChoose between 2 classes."
}

function var_0_0.getStoneName(arg_32_0, arg_32_1, arg_32_2)
	arg_32_2 = arg_32_2 or "ko"

	if not arg_32_0 then
		return arg_32_2 == "en" and var_0_9(arg_32_1, "") or arg_32_1
	end

	local var_32_0 = arg_32_2 == "en" and (var_0_0.stoneNameMap[arg_32_0] or arg_32_1) or arg_32_1

	if arg_32_2 == "en" then
		var_32_0 = var_0_9(var_32_0, tostring(arg_32_0))
	end

	return var_0_7("stone.name." .. tostring(arg_32_0), arg_32_2, var_32_0)
end

function var_0_0.getStoneDesc(arg_33_0, arg_33_1, arg_33_2)
	arg_33_2 = arg_33_2 or "ko"

	if not arg_33_0 then
		return arg_33_2 == "en" and var_0_9(arg_33_1, "") or arg_33_1
	end

	local var_33_0 = arg_33_2 == "en" and (var_0_0.stoneDescMap[arg_33_0] or arg_33_1) or arg_33_1

	if arg_33_2 == "en" then
		var_33_0 = var_0_9(var_33_0, "")
	end

	return var_0_7("stone.desc." .. tostring(arg_33_0), arg_33_2, var_33_0)
end

var_0_0.coreNameMap = {
	PurusaVerdict = "Purusa's Verdict",
	MirageGoblet = "Mirage Goblet",
	Prosperfang = "Prosperfang",
	Resonoscope = "Resonoscope",
	EchoMirror = "Echo Mirror",
	Wishlamp = "Wishlamp",
	Fatecore = "Fatecore",
	Triggerchest = "Triggerchest",
	Revoltail = "Revoltail",
	Rushtrail = "Rushtrail",
	Aetherforge = "Aetherforge",
	Firstflag = "Firstflag",
	Harmoncore = "Harmoncore",
	Calmcore = "Calmcore",
	Chainshroom = "Chainshroom",
	LuckyCharm = "Lucky Charm",
	StellarBlessing = "Stellar Blessing",
	OracleSigil = "Oracle's Sigil",
	EntropySpoon = "Entropy Spoon",
	ReverseShell = "Reverse Shell"
}
var_0_0.coreDescMap = {
	PurusaVerdict = "First spin of each round: win chance +15%, jackpot chance +0.4%.",
	MirageGoblet = "For 3 spins after a jackpot, the chance of the same symbol appearing consecutively +5%.",
	Prosperfang = "After 3 consecutive wins, units spawned on the next spin gain +10% stats.",
	Resonoscope = "When 3+ rows match the same symbol, next spin's jackpot chance +3%. (Once per wave.)",
	EchoMirror = "On each spin, every unit has a 10% chance to be summoned once more.",
	Wishlamp = "On jackpot, next spin has a 10% chance to trigger a chain jackpot.",
	Fatecore = "After 3 consecutive fails, next spin's win chance +60%.",
	Triggerchest = "At the end of every wave, gain 1 free spin.",
	Revoltail = "Each spin fail increases next spin's win chance by +5%. (Max +25%; resets on win.)",
	Rushtrail = "Each consecutive win increases next spin's win chance by +6%. (Max +30%; resets on fail.)",
	Aetherforge = "All spins' base win chance +5%.",
	Firstflag = "When the first spin of each round fails, next spin's win chance +25%.",
	Harmoncore = "After 3 consecutive spin failures, next spin's win chance +30%.",
	Calmcore = "After 3 consecutive spin failures, the next spin's reward is doubled.",
	Chainshroom = "On 2 consecutive wins, 1 unit from that spin is summoned once more.",
	LuckyCharm = "On spin fail, next spin's win chance +8%. Max 3 stacks; resets on win.",
	StellarBlessing = "On 2 consecutive wins, each unit on the next spin has a 2% chance to appear as a Prism unit.",
	OracleSigil = "Every 6th spin has a jackpot chance of 1%.",
	EntropySpoon = "On spin fail, 10% chance to automatically re-roll.",
	ReverseShell = "After 3 consecutive spin failures, the next spin is guaranteed to win."
}

function var_0_0.getCoreName(arg_34_0, arg_34_1, arg_34_2)
	arg_34_2 = arg_34_2 or "ko"

	if not arg_34_0 then
		return arg_34_2 == "en" and var_0_9(var_0_8(arg_34_1) or arg_34_1, "Core") or arg_34_1
	end

	local var_34_0 = arg_34_2 == "en" and (var_0_0.coreNameMap[arg_34_0] or var_0_8(arg_34_1) or arg_34_1) or arg_34_1

	if arg_34_2 == "en" then
		var_34_0 = var_0_9(var_34_0, tostring(arg_34_0))
	end

	return var_0_7("core.name." .. tostring(arg_34_0), arg_34_2, var_34_0)
end

function var_0_0.formatCoreDesc(arg_35_0, arg_35_1)
	if type(arg_35_1) ~= "string" or not arg_35_1:find("{%w+}") then
		return arg_35_1
	end

	local var_35_0, var_35_1 = pcall(require, "src.game.cores")
	local var_35_2 = var_35_0 and type(var_35_1) == "table" and var_35_1.descValues and var_35_1.descValues(arg_35_0) or nil

	if not var_35_2 then
		return arg_35_1
	end

	return (arg_35_1:gsub("{(%w+)}", function(arg_36_0)
		local var_36_0 = var_35_2[arg_36_0]

		if var_36_0 ~= nil then
			return tostring(var_36_0)
		end
	end))
end

function var_0_0.getCoreDesc(arg_37_0, arg_37_1, arg_37_2)
	arg_37_2 = arg_37_2 or "ko"

	if not arg_37_0 then
		return arg_37_2 == "en" and var_0_9(arg_37_1, "") or arg_37_1
	end

	local var_37_0 = arg_37_2 == "en" and (var_0_0.coreDescMap[arg_37_0] or arg_37_1) or arg_37_1

	if arg_37_2 == "en" then
		var_37_0 = var_0_9(var_37_0, "")
	end

	return var_0_0.formatCoreDesc(arg_37_0, var_0_7("core.desc." .. tostring(arg_37_0), arg_37_2, var_37_0))
end

function var_0_0.getCoreTrigger(arg_38_0, arg_38_1, arg_38_2)
	arg_38_2 = arg_38_2 or "ko"

	if not arg_38_0 then
		return arg_38_2 == "en" and var_0_9(arg_38_1, "") or arg_38_1
	end

	local var_38_0 = arg_38_2 == "en" and var_0_9(arg_38_1, "") or arg_38_1

	return var_0_7("core.trigger." .. tostring(arg_38_0), arg_38_2, var_38_0)
end

var_0_0.itemNameMap = {
	["24"] = "Guardian Totem",
	["34"] = "Mage Manual",
	["23"] = "Overflowing Chalice",
	["78"] = "Blast Shield",
	["40"] = "Magic Circle",
	["76"] = "Demon Pact",
	["45"] = "Peddler’s Pack",
	["75"] = "Brimstone Gust",
	["20"] = "Command Banner",
	["72"] = "Drowned Scepter",
	["79"] = "Magnet Boots",
	["70"] = "Ancient Boomerang",
	["82"] = "Gale Sword",
	["68"] = "Mud Armor",
	["83"] = "Dark Hood",
	["67"] = "Hardening Powder",
	["84"] = "Rift Star",
	["66"] = "Wasteland Camel",
	["57"] = "Crossfire Flare",
	["65"] = "Broken Piper Mask",
	["33"] = "Spearman Manual",
	["64"] = "Spiked Buckler",
	["48"] = "Burning Heart",
	["61"] = "Rusty Blade",
	["37"] = "Shield Manual",
	["18"] = "Tense String",
	["38"] = "Volley Manual",
	["17"] = "Ricochet Stone",
	["16"] = "Solitary Oath",
	["15"] = "Scatter Scope",
	["14"] = "Oath Helm",
	["11"] = "Healing Spring",
	["10"] = "Ankle Trap",
	["09"] = "Vanguard Drum",
	["08"] = "Cursed Mushroom",
	["07"] = "Dust Cloak",
	["32"] = "Archer Manual",
	["06"] = "Frontline Armor",
	["31"] = "Warrior Manual",
	["05"] = "Hunter’s Lens",
	["04"] = "Broken Shield",
	["29"] = "Wooden Watchtower",
	["03"] = "First Aid",
	["28"] = "Reaper’s Hourglass",
	["02"] = "Sturdy Shield",
	["27"] = "Tunnel",
	["01"] = "Sturdy Fist",
	["36"] = "Duelist Manual",
	["25"] = "Guardian Blades",
	["35"] = "Cavalry Manual"
}
var_0_0.itemEffectFnMap = {
	["01"] = function(arg_39_0)
		arg_39_0 = math.max(1, math.min(tonumber(arg_39_0 or 1) or 1, 3))

		local var_39_0 = ({
			6,
			9,
			12
		})[arg_39_0] or 12

		return string.format("All allies basic attack damage +%d%%. (Lv.%d)", var_39_0, arg_39_0)
	end,
	["02"] = function(arg_40_0)
		arg_40_0 = math.max(1, math.min(tonumber(arg_40_0 or 1) or 1, 3))

		local var_40_0 = ({
			8,
			12,
			16
		})[arg_40_0] or 16

		return string.format("At battle start, all allies gain a shield equal to %d%% of max {hp.png}. Lasts 5 seconds after the first hit. (Lv.%d)", var_40_0, arg_40_0)
	end,
	["03"] = function(arg_41_0)
		arg_41_0 = math.max(1, math.min(tonumber(arg_41_0 or 1) or 1, 3))

		local var_41_0 = ({
			20,
			28,
			36
		})[arg_41_0] or 36

		return string.format("Once per battle, instantly heals the first ally to fall to 30%% {hp.png} or less for %d%% of max {hp.png}. (Lv.%d)", var_41_0, arg_41_0)
	end,
	["04"] = function(arg_42_0)
		arg_42_0 = math.max(1, math.min(tonumber(arg_42_0 or 1) or 1, 3))

		local var_42_0 = ({
			6,
			9,
			12
		})[arg_42_0] or 12

		return string.format("When an ally's shield breaks, one other ally with the lowest {hp.png} percentage gains a shield of %d%% of max {hp.png}. (Lv.%d)", var_42_0, arg_42_0)
	end,
	["05"] = function(arg_43_0)
		arg_43_0 = math.max(1, math.min(tonumber(arg_43_0 or 1) or 1, 3))

		local var_43_0 = ({
			20,
			35,
			50
		})[arg_43_0] or 50

		return string.format("If a ranged basic attack's target dies while the projectile is in flight, it tracks another enemy and deals %d%% bonus damage. (Lv.%d)", var_43_0, arg_43_0)
	end,
	["06"] = function(arg_44_0)
		arg_44_0 = math.max(1, math.min(tonumber(arg_44_0 or 1) or 1, 3))

		local var_44_0 = ({
			10,
			15,
			20
		})[arg_44_0] or 20

		return string.format("The ally placed furthest forward takes %d%% less damage. (Lv.%d)", var_44_0, arg_44_0)
	end,
	["07"] = function(arg_45_0)
		arg_45_0 = math.max(1, math.min(tonumber(arg_45_0 or 1) or 1, 4))

		local var_45_0 = ({
			1,
			2,
			3,
			4
		})[arg_45_0] or 3

		if var_45_0 == 1 then
			return string.format("Each battle, ranged allies completely block the first enemy ranged basic attack that hits them. (Lv.%d)", arg_45_0)
		end

		return string.format("Each battle, ranged allies completely block the first %d enemy ranged basic attacks that hit them. (Lv.%d)", var_45_0, arg_45_0)
	end,
	["08"] = function(arg_46_0)
		arg_46_0 = math.max(1, math.min(tonumber(arg_46_0 or 1) or 1, 3))

		local var_46_0 = ({
			5,
			7,
			9
		})[arg_46_0] or 9

		return string.format("Once per battle, when there are 6+ enemies, all enemies take %d%% of current {hp.png}. (Lv.%d)", var_46_0, arg_46_0)
	end,
	["09"] = function(arg_47_0)
		arg_47_0 = math.max(1, math.min(tonumber(arg_47_0 or 1) or 1, 3))

		return string.format("The drum sounds on the first enemy kill. All allies' next basic attack deals %d%% more damage. (Lv.%d)", ({
			25,
			40,
			55
		})[arg_47_0], arg_47_0)
	end,
	["10"] = function(arg_48_0)
		arg_48_0 = math.max(1, math.min(tonumber(arg_48_0 or 1) or 1, 3))

		return string.format("The first basic attack to hit each moving enemy roots them for %.1fs. (Lv.%d)", ({
			0.8,
			1.2,
			1.6
		})[arg_48_0], arg_48_0)
	end,
	["11"] = function(arg_49_0)
		arg_49_0 = math.max(1, math.min(tonumber(arg_49_0 or 1) or 1, 3))

		return string.format("A spring rises in your camp. Allies standing in it recover %.1f%% of max {hp.png} every second. (Lv.%d)", ({
			1.5,
			2.5,
			3.5
		})[arg_49_0], arg_49_0)
	end,
	["14"] = function(arg_50_0)
		arg_50_0 = math.max(1, math.min(tonumber(arg_50_0 or 1) or 1, 2))

		return string.format("The first ally to fall survives as a statue for %gs, then recovers %d%% of max {hp.png}. (Lv.%d)", ({
			1.5,
			2
		})[arg_50_0], ({
			15,
			22
		})[arg_50_0], arg_50_0)
	end,
	["15"] = function(arg_51_0)
		arg_51_0 = math.max(1, math.min(tonumber(arg_51_0 or 1) or 1, 2))

		return string.format("Ranged allies cycle through enemies. Basic attacks deal %d%% more damage when switching targets. (Lv.%d)", ({
			15,
			25
		})[arg_51_0], arg_51_0)
	end,
	["16"] = function(arg_52_0)
		arg_52_0 = math.max(1, math.min(tonumber(arg_52_0 or 1) or 1, 2))

		return string.format("If you deploy 3 or fewer allies, each gains a shield equal to %d%% of max {hp.png}. (Lv.%d)", ({
			20,
			30
		})[arg_52_0], arg_52_0)
	end,
	["17"] = function(arg_53_0)
		arg_53_0 = math.max(1, math.min(tonumber(arg_53_0 or 1) or 1, 3))

		return string.format("On a kill, a ricochet stone flies at another enemy, dealing %d%% of the excess damage. (Lv.%d)", ({
			50,
			80,
			100
		})[arg_53_0], arg_53_0)
	end,
	["18"] = function(arg_54_0)
		arg_54_0 = math.max(1, math.min(tonumber(arg_54_0 or 1) or 1, 2))

		return string.format("Ranged allies deal %d%% more basic attack damage, but {aspd.png} -25%%. (Lv.%d)", ({
			45,
			65
		})[arg_54_0], arg_54_0)
	end,
	["20"] = function(arg_55_0)
		arg_55_0 = math.max(1, math.min(tonumber(arg_55_0 or 1) or 1, 2))

		return string.format("Every 6 seconds, all allies focus their attacks on the foremost enemy for %d seconds. (Lv.%d)", ({
			2,
			3
		})[arg_55_0], arg_55_0)
	end,
	["23"] = function(arg_56_0)
		arg_56_0 = math.max(1, math.min(tonumber(arg_56_0 or 1) or 1, 2))

		return string.format("%d%% of an ally's overflowing healing stays as a shield. It lasts 5 seconds and stacks up to 20%% of max {hp.png}.%s", arg_56_0 > 1 and 100 or 75, arg_56_0 > 1 and " (Lv." .. arg_56_0 .. ")" or "")
	end,
	["24"] = function(arg_57_0)
		arg_57_0 = math.max(1, math.min(tonumber(arg_57_0 or 1) or 1, 2))

		return string.format("A Guardian Totem stands before the base. Enemies touching its line take %d%% of the highest ally {atk.png} as damage every 2 seconds.%s", arg_57_0 > 1 and 120 or 80, arg_57_0 > 1 and " (Lv." .. arg_57_0 .. ")" or "")
	end,
	["27"] = function(arg_58_0)
		arg_58_0 = math.max(1, math.min(tonumber(arg_58_0 or 1) or 1, 2))

		return string.format("At battle start, the rearmost melee ally burrows and pops out behind the rearmost enemy 2 s later. Its first attack after that deals +%d%% damage.%s", arg_58_0 > 1 and 120 or 80, arg_58_0 > 1 and " (Lv." .. arg_58_0 .. ")" or "")
	end,
	["28"] = function(arg_59_0)
		arg_59_0 = math.max(1, math.min(tonumber(arg_59_0 or 1) or 1, 2))

		return string.format("Killing an enemy with a skill refunds %d%% of that skill’s cooldown. Triggers once every 8 seconds per unit.%s", arg_59_0 > 1 and 45 or 30, arg_59_0 > 1 and " (Lv." .. arg_59_0 .. ")" or "")
	end,
	["40"] = function(arg_60_0)
		arg_60_0 = math.max(1, math.min(tonumber(arg_60_0 or 1) or 1, 3))

		return string.format("A magic circle is drawn on your side of the field. Mages standing on it get -%d%% skill cooldown but take +10%% damage. (Lv.%d)", ({
			20,
			30,
			40
		})[arg_60_0], arg_60_0)
	end,
	["48"] = function(arg_61_0)
		arg_61_0 = math.max(1, math.min(tonumber(arg_61_0 or 1) or 1, 2))

		return string.format("Allies' basic attacks deal %d%% more damage, but their max {hp.png} is -20%%.%s", arg_61_0 > 1 and 70 or 50, arg_61_0 > 1 and " (Lv." .. arg_61_0 .. ")" or "")
	end,
	["83"] = function(arg_62_0)
		arg_62_0 = math.max(1, math.min(tonumber(arg_62_0 or 1) or 1, 2))

		return string.format("When one lane is cleared of enemies, up to %d melee allies there cross to the opposite lane 1 s later. Once per battle.%s", arg_62_0 > 1 and 3 or 2, arg_62_0 > 1 and " (Lv.2)" or "")
	end,
	["84"] = function(arg_63_0)
		arg_63_0 = math.max(1, math.min(tonumber(arg_63_0 or 1) or 1, 2))

		return string.format("Enemy attacks from the opposite lane deal %d%% less damage to allies, and allies deal %d%% more damage to enemies in the opposite lane.%s", arg_63_0 > 1 and 35 or 25, arg_63_0 > 1 and 35 or 25, arg_63_0 > 1 and " (Lv.2)" or "")
	end,
	["82"] = function(arg_64_0)
		arg_64_0 = math.max(1, math.min(tonumber(arg_64_0 or 1) or 1, 3))

		return string.format("A melee ally with no enemy close enough to strike sends a spatial slash at a distant enemy every 4 s for %d%% of its {atk.png}. It can also hit the opposite lane. (Lv.%d)", ({
			90,
			140,
			190
		})[arg_64_0], arg_64_0)
	end,
	["79"] = function(arg_65_0)
		arg_65_0 = math.max(1, math.min(tonumber(arg_65_0 or 1) or 1, 4))

		return string.format("Allies knocked back or thrown by enemies travel %d%% less distance. (Lv.%d)", ({
			40,
			60,
			80,
			90
		})[arg_65_0], arg_65_0)
	end,
	["78"] = function(arg_66_0)
		arg_66_0 = math.max(1, math.min(tonumber(arg_66_0 or 1) or 1, 2))

		local var_66_0 = arg_66_0 > 1 and 35 or 25

		return string.format("Enemy self-destructs deal %d%% less damage to allies and %d%% more to other enemies.%s", var_66_0, var_66_0, arg_66_0 > 1 and " (Lv.2)" or "")
	end,
	["76"] = function(arg_67_0)
		arg_67_0 = math.max(1, math.min(tonumber(arg_67_0 or 1) or 1, 3))

		return string.format("The 2 allies with an active skill and the highest {atk.png} start with their first skill ready. In return, each pays %d%% of their current {hp.png} when first using it. (Lv.%d)", ({
			15,
			10,
			5
		})[arg_67_0], arg_67_0)
	end,
	["75"] = function(arg_68_0)
		arg_68_0 = math.max(1, math.min(tonumber(arg_68_0 or 1) or 1, 3))

		return string.format("When an enemy first drops to %d%% {hp.png} or less, a brimstone gust pushes it back 40. Bosses are never pushed. (Lv.%d)", ({
			30,
			40,
			50
		})[arg_68_0], arg_68_0)
	end,
	["72"] = function(arg_69_0)
		arg_69_0 = math.max(1, math.min(tonumber(arg_69_0 or 1) or 1, 2))

		local var_69_0 = "When an ally in a marsh uses a skill, 2 enemies in that marsh sink into the mud and stop for " .. (arg_69_0 > 1 and "1.5" or "1") .. " s. Once every 8 s for the whole squad. Bosses never sink."

		return arg_69_0 > 1 and var_69_0 .. " (Lv.2)" or var_69_0
	end,
	["70"] = function(arg_70_0)
		arg_70_0 = math.max(1, math.min(tonumber(arg_70_0 or 1) or 1, 3))

		return string.format("Every 5th basic attack of a ranged ally also throws a boomerang that deals %d%% of the ally's {atk.png} to every enemy on its way to the target and back. (Lv.%d)", ({
			50,
			80,
			110
		})[arg_70_0], arg_70_0)
	end,
	["68"] = function(arg_71_0)
		arg_71_0 = math.max(1, math.min(tonumber(arg_71_0 or 1) or 1, 4))

		return string.format("Allies standing in a marsh take %d%% less damage. (Lv.%d)", ({
			15,
			20,
			25,
			30
		})[arg_71_0], arg_71_0)
	end,
	["67"] = function(arg_72_0)
		arg_72_0 = math.max(1, math.min(tonumber(arg_72_0 or 1) or 1, 4))

		return string.format("A marsh an ally steps in hardens for %d s and no longer reduces {spd.png} or {aspd.png}. Once per marsh per battle. (Lv.%d)", ({
			4,
			6,
			8,
			10
		})[arg_72_0], arg_72_0)
	end,
	["65"] = function(arg_73_0)
		arg_73_0 = math.max(1, math.min(tonumber(arg_73_0 or 1) or 1, 2))

		return string.format("The ally with the highest {atk.png} gains %d%% max {hp.png}. Its first charm, fear or petrification breaks the mask and is removed.%s", arg_73_0 > 1 and 30 or 20, arg_73_0 > 1 and " (Lv." .. arg_73_0 .. ")" or "")
	end,
	["66"] = function(arg_74_0)
		arg_74_0 = math.max(1, math.min(tonumber(arg_74_0 or 1) or 1, 2))

		return string.format("A camel appears on the battlefield. The ally riding it gets {spd.png} +60%% and {atk.png} +%d%%. The camel takes hits first; when it falls, the rider dismounts and fights on.%s", arg_74_0 > 1 and 35 or 25, arg_74_0 > 1 and " (Lv.2)" or "")
	end,
	["64"] = function(arg_75_0)
		arg_75_0 = math.max(1, math.min(tonumber(arg_75_0 or 1) or 1, 3))

		return string.format("Melee allies' basic attacks deal %d%% more damage, and the enemy hit receives %d%% less healing for 3 s. (Lv.%d)", ({
			8,
			12,
			16
		})[arg_75_0], ({
			30,
			50,
			70
		})[arg_75_0], arg_75_0)
	end,
	["61"] = function(arg_76_0)
		arg_76_0 = math.max(1, math.min(tonumber(arg_76_0 or 1) or 1, 4))

		return string.format("A melee ally's first cut on an enemy opens a wound: it bleeds for %d%% of that ally's {atk.png} every second for 3 s. Once per enemy. (Lv.%d)", ({
			20,
			30,
			40,
			50
		})[arg_76_0], arg_76_0)
	end,
	["45"] = function(arg_77_0)
		arg_77_0 = math.max(1, math.min(tonumber(arg_77_0 or 1) or 1, 2))

		return string.format("At the start of each battle, %d random items you don't own come out of the pack. They work at Lv.1 for that battle only.%s", arg_77_0 > 1 and 3 or 2, arg_77_0 > 1 and " (Lv." .. arg_77_0 .. ")" or "")
	end,
	["25"] = function(arg_78_0)
		return "Two guardian blades float behind the ally with the highest LV and slash nearby enemies."
	end,
	["57"] = function(arg_79_0)
		arg_79_0 = math.max(1, math.min(tonumber(arg_79_0 or 1) or 1, 3))

		return string.format("When a melee ally kills an enemy, the strongest ranged ally immediately attacks. Ranged kills trigger the reverse. Triggers once every %ds. (Lv.%d)", ({
			4,
			3,
			2
		})[arg_79_0], arg_79_0)
	end,
	["31"] = function(arg_80_0)
		arg_80_0 = math.max(1, math.min(tonumber(arg_80_0 or 1) or 1, 3))

		local var_80_0 = arg_80_0 >= 3 and " After first engagement, damage taken -5% for 3s." or ""

		return string.format("Warriors max {hp.png} +%d%%.%s (Lv.%d)", ({
			6,
			12,
			18
		})[arg_80_0], var_80_0, arg_80_0)
	end,
	["32"] = function(arg_81_0)
		arg_81_0 = math.max(1, math.min(tonumber(arg_81_0 or 1) or 1, 3))

		local var_81_0 = arg_81_0 >= 3 and " First 3 basic attacks gain an additional 10% {aspd.png}." or ""

		return string.format("Archers {aspd.png} +%d%%.%s (Lv.%d)", ({
			5,
			10,
			15
		})[arg_81_0], var_81_0, arg_81_0)
	end,
	["33"] = function(arg_82_0)
		arg_82_0 = math.max(1, math.min(tonumber(arg_82_0 or 1) or 1, 3))

		local var_82_0 = arg_82_0 >= 3 and " First attack slows movement by 20% for 1.5s." or ""

		return string.format("Spearmen {atk.png} +%d%%.%s (Lv.%d)", ({
			6,
			12,
			18
		})[arg_82_0], var_82_0, arg_82_0)
	end,
	["34"] = function(arg_83_0)
		arg_83_0 = math.max(1, math.min(tonumber(arg_83_0 or 1) or 1, 3))

		return string.format("Mages {atk.png} +%d%% and {aspd.png} +%d%%. (Lv.%d)", ({
			5,
			10,
			15
		})[arg_83_0], ({
			4,
			8,
			12
		})[arg_83_0], arg_83_0)
	end,
	["35"] = function(arg_84_0)
		arg_84_0 = math.max(1, math.min(tonumber(arg_84_0 or 1) or 1, 3))

		local var_84_0 = arg_84_0 >= 3 and " First attack damage +10%." or ""

		return string.format("Cavalry max {hp.png} and {atk.png} +%d%%.%s (Lv.%d)", ({
			4,
			8,
			12
		})[arg_84_0], var_84_0, arg_84_0)
	end,
	["36"] = function(arg_85_0)
		arg_85_0 = math.max(1, math.min(tonumber(arg_85_0 or 1) or 1, 3))

		local var_85_0 = arg_85_0 >= 3 and " Every 3rd consecutive basic attack against the same target deals an additional 40% {atk.png} damage." or ""

		return string.format("Duelists {atk.png} +%d%%.%s (Lv.%d)", ({
			6,
			12,
			18
		})[arg_85_0], var_85_0, arg_85_0)
	end,
	["37"] = function(arg_86_0)
		arg_86_0 = math.max(1, math.min(tonumber(arg_86_0 or 1) or 1, 2))

		return string.format("After their first engagement, warriors take %d%% less damage for 6s. (Lv.%d)", ({
			10,
			18
		})[arg_86_0], arg_86_0)
	end,
	["38"] = function(arg_87_0)
		arg_87_0 = math.max(1, math.min(tonumber(arg_87_0 or 1) or 1, 2))

		return string.format("Every 5th basic attack by each archer deals an additional %d%% {atk.png} damage. (Lv.%d)", ({
			45,
			75
		})[arg_87_0], arg_87_0)
	end
}

function var_0_0.getItemName(arg_88_0, arg_88_1, arg_88_2)
	arg_88_2 = arg_88_2 or "ko"

	if not arg_88_0 then
		return arg_88_2 == "en" and var_0_9(var_0_8(arg_88_1) or arg_88_1, "") or arg_88_1
	end

	local var_88_0 = tostring(arg_88_0)
	local var_88_1 = arg_88_2 == "en" and (var_0_0.itemNameMap[var_88_0] or var_0_8(arg_88_1) or arg_88_1) or arg_88_1

	if arg_88_2 == "en" then
		var_88_1 = var_0_9(var_88_1, var_88_0)
	end

	return var_0_7("item.name." .. var_88_0, arg_88_2, var_88_1)
end

function var_0_0.getItemEffect(arg_89_0, arg_89_1, arg_89_2, arg_89_3)
	arg_89_3 = arg_89_3 or "ko"

	if arg_89_0 then
		local var_89_0 = tostring(arg_89_0)
		local var_89_1 = var_89_0:match("^stone_(.+)$")

		if var_89_1 then
			return var_0_0.getStoneDesc(var_89_1, arg_89_2, arg_89_3)
		end

		local var_89_2 = math.max(1, tonumber(arg_89_1 or 1) or 1)
		local var_89_3 = var_0_7("item.effect." .. var_89_0 .. "." .. tostring(var_89_2), arg_89_3, nil)

		if var_89_3 then
			return var_89_3
		end

		local var_89_4 = arg_89_3 == "en" and var_0_0.itemEffectFnMap[var_89_0] or nil

		if var_89_4 then
			return var_89_4(arg_89_1 or 1)
		end
	end

	if arg_89_3 == "en" then
		return var_0_9(arg_89_2, "")
	end

	return arg_89_2
end

var_0_0.enemyNameMap = {
	["Star Judge"] = "Star Judge",
	["Twin Star Lords"] = "Twin Star Lords",
	["Star Priestess"] = "Star Priestess",
	["Starlight Paladin"] = "Starlight Paladin",
	["Crystal Guard"] = "Crystal Guard",
	["Crescent Raider"] = "Crescent Raider",
	["Space Wizard"] = "Space Wizard",
	["Space Cavalry"] = "Space Cavalry",
	["Space Knight"] = "Space Knight",
	["Space Hunter"] = "Space Hunter",
	["Space Guardian"] = "Space Guardian",
	["Space Assassin"] = "Space Assassin",
	["해골 드래곤 (Skeleton Dragon)"] = "Skeleton Dragon",
	Wolf = "Wolf",
	["Skeleton Dragon"] = "Skeleton Dragon",
	["Dark Lord"] = "Dark Lord",
	["Demon Lord"] = "Demon Lord",
	["Hell Enforcer"] = "Hell Enforcer",
	["Hell Witch"] = "Hell Witch",
	["High Demon"] = "High Demon",
	["Clawed Demon"] = "Clawed Demon",
	["Razorscale Elder"] = "Razorscale Elder",
	["Spine Tyrant"] = "Spine Tyrant",
	["Dragonkin Shaman"] = "Dragonkin Shaman",
	["Lizard Warlord"] = "Lizard Warlord",
	["Lizard Shaman"] = "Lizard Shaman",
	["Lizard Brute"] = "Lizard Brute",
	["Lizard Guard"] = "Lizard Guard",
	["Cave Basilisk"] = "Cave Basilisk",
	["Orc Berserker"] = "Orc Berserker",
	["Howl Orc"] = "Howl Orc",
	["Grimwolf Orc"] = "Grimwolf Orc",
	["Warg Orc"] = "Warg Orc",
	["Charge Orc"] = "Charge Orc",
	["Orc Veteran"] = "Orc Veteran",
	["Orc Axe Raider"] = "Orc Axe Raider",
	["해골 드래곤"] = "Skeleton Dragon",
	GoblinTheif = "Goblin Thief",
	["Goblin Rider"] = "Goblin Rider",
	MiniWolfRider = "Goblin Rider",
	["Orc War Chief"] = "Orc War Chief",
	Orc_War_Chief = "Orc War Chief",
	Orc = "Orc",
	MiniOrc = "Orc",
	GoblinThief = "Goblin Thief",
	MiniGoblinThief = "GoblinThief",
	Goblin = "Goblin",
	MiniGoblin = "Goblin",
	["쌍성 군주 (Twin Star Lords)"] = "Twin Star Lords",
	["쌍성 군주"] = "Twin Star Lords",
	["별의 심판관 (Star Judge)"] = "Star Judge",
	["별의 심판관"] = "Star Judge",
	["우주 제왕 (Cosmic Sovereign)"] = "Cosmic Sovereign",
	["우주 제왕"] = "Cosmic Sovereign",
	["Cosmic Sovereign"] = "Cosmic Sovereign"
}
var_0_0.enemyNameKoMap = {
	Wolf = "늑대",
	["별의 여사제 (Star Priestess)"] = "별의 여사제",
	["별의 여사제"] = "별의 여사제",
	["별빛 성기사 (Starlight Paladin)"] = "별빛 성기사",
	["별빛 성기사"] = "별빛 성기사",
	["수정 근위병 (Crystal Guard)"] = "수정 근위병",
	["수정 근위병"] = "수정 근위병",
	["초승달 약탈자 (Crescent Raider)"] = "초승달 약탈자",
	["초승달 약탈자"] = "초승달 약탈자",
	["우주 마법사 (Space Wizard)"] = "우주 마법사",
	["우주 마법사"] = "우주 마법사",
	["우주 기병 (Space Cavalry)"] = "우주 기병",
	["우주 기병"] = "우주 기병",
	["우주 기사 (Space Knight)"] = "우주 기사",
	["우주 기사"] = "우주 기사",
	["우주 사냥꾼 (Space Hunter)"] = "우주 사냥꾼",
	["우주 사냥꾼"] = "우주 사냥꾼",
	["우주 수호자 (Space Guardian)"] = "우주 수호자",
	["우주 수호자"] = "우주 수호자",
	["우주 암살자 (Space Assassin)"] = "우주 암살자",
	["우주 암살자"] = "우주 암살자",
	["암흑 군주 (Dark Lord)"] = "암흑 군주",
	["암흑 군주"] = "암흑 군주",
	["마왕 (Demon Lord)"] = "마왕",
	마왕 = "마왕",
	["지옥 집행관 (Hell Enforcer)"] = "지옥 집행관",
	["지옥 집행관"] = "지옥 집행관",
	["지옥 마녀 (Hell Witch)"] = "지옥 마녀",
	["지옥 마녀"] = "지옥 마녀",
	["상급 악마 (High Demon)"] = "상급 악마",
	["상급 악마"] = "상급 악마",
	["발톱 악마 (Clawed Demon)"] = "발톱 악마",
	["발톱 악마"] = "발톱 악마",
	["칼비늘 장로 (Razorscale Elder)"] = "칼비늘 장로",
	["칼비늘 장로"] = "칼비늘 장로",
	["역가시 폭군 (Spine Tyrant)"] = "역가시 폭군",
	["역가시 폭군"] = "역가시 폭군",
	["용혈 주술사 (Dragonkin Shaman)"] = "용혈 주술사",
	["용혈 주술사"] = "용혈 주술사",
	["Venom Maw"] = "맹독아귀",
	["쌍성 군주 (Twin Star Lords)"] = "쌍성 군주",
	["쌍성 군주"] = "쌍성 군주",
	["별의 심판관 (Star Judge)"] = "별의 심판관",
	["별의 심판관"] = "별의 심판관",
	["우주 제왕 (Cosmic Sovereign)"] = "우주 제왕",
	["우주 제왕"] = "우주 제왕",
	["Cosmic Sovereign"] = "우주 제왕",
	["Star Judge"] = "별의 심판관",
	["Twin Star Lords"] = "쌍성 군주",
	["Star Priestess"] = "별의 여사제",
	["Starlight Paladin"] = "별빛 성기사",
	["Crystal Guard"] = "수정 근위병",
	["Crescent Raider"] = "초승달 약탈자",
	["Space Wizard"] = "우주 마법사",
	["Space Cavalry"] = "우주 기병",
	["Space Knight"] = "우주 기사",
	["Space Hunter"] = "우주 사냥꾼",
	["Space Guardian"] = "우주 수호자",
	["Space Assassin"] = "우주 암살자",
	["해골 드래곤 (Skeleton Dragon)"] = "해골 드래곤",
	["해골 드래곤"] = "해골 드래곤",
	["Skeleton Dragon"] = "해골 드래곤",
	["Dark Lord"] = "암흑 군주",
	["Demon Lord"] = "마왕",
	["Hell Enforcer"] = "지옥 집행관",
	["Hell Witch"] = "지옥 마녀",
	["High Demon"] = "상급 악마",
	["Clawed Demon"] = "발톱 악마",
	["Razorscale Elder"] = "칼비늘 장로",
	["Spine Tyrant"] = "역가시 폭군",
	["Dragonkin Shaman"] = "용혈 주술사",
	["Lizard Warlord"] = "리자드 군벌",
	["Lizard Shaman"] = "리자드 주술사",
	["Lizard Brute"] = "거대 리자드",
	["Lizard Guard"] = "리자드 수호병",
	["Cave Basilisk"] = "암굴 바실리스크",
	["Orc Berserker"] = "오크 광전사",
	["Howl Orc"] = "하울 오크",
	["Grimwolf Orc"] = "그림울프 오크",
	["Warg Orc"] = "워그 오크",
	["Charge Orc"] = "돌격 오크",
	["Orc Veteran"] = "정예 오크",
	["Orc Axe Raider"] = "오크 습격자",
	GoblinTheif = "고블린 도적",
	["Goblin Rider"] = "고블린 라이더",
	["Orc War Chief"] = "오크 족장",
	Orc = "오크",
	GoblinThief = "고블린 도적",
	Goblin = "고블린"
}

function var_0_0.findEnemyName(arg_90_0, arg_90_1, arg_90_2)
	local var_90_0 = var_0_0[arg_90_2]

	if not var_90_0 then
		return nil
	end

	for iter_90_0, iter_90_1 in ipairs({
		arg_90_0 or "",
		arg_90_1 or ""
	}) do
		if type(iter_90_1) == "string" and iter_90_1 ~= "" then
			local var_90_1 = var_90_0["enemy.name." .. iter_90_1]

			if var_90_1 then
				return var_90_1
			end

			local var_90_2 = var_0_0.enemyNameMap[iter_90_1] or var_0_8(iter_90_1)
			local var_90_3 = var_90_2 and var_90_0["enemy.name." .. var_90_2]

			if var_90_3 then
				return var_90_3
			end

			for iter_90_2, iter_90_3 in ipairs((var_0_0.enemyNameAliasKeys or {})[iter_90_1] or {}) do
				local var_90_4 = var_90_0["enemy.name." .. iter_90_3]

				if var_90_4 then
					return var_90_4
				end
			end
		end
	end

	return nil
end

function var_0_0.getEnemyName(arg_91_0, arg_91_1, arg_91_2)
	arg_91_2 = arg_91_2 or "ko"

	local var_91_0 = var_0_0.findEnemyName(arg_91_0, arg_91_1, arg_91_2)

	if var_91_0 then
		return var_91_0
	end

	if arg_91_2 == "en" then
		if arg_91_0 then
			local var_91_1 = var_0_7("enemy.name." .. tostring(arg_91_0), arg_91_2, nil)

			if var_91_1 then
				return var_91_1
			end

			if var_0_0.enemyNameMap[arg_91_0] then
				return var_0_0.enemyNameMap[arg_91_0]
			end

			local var_91_2 = var_0_9(arg_91_0, nil)

			if var_91_2 then
				return var_91_2
			end
		end

		if arg_91_1 then
			local var_91_3 = var_0_7("enemy.name." .. tostring(arg_91_1), arg_91_2, nil)

			if var_91_3 then
				return var_91_3
			end

			local var_91_4 = var_0_0.translateUnitName(arg_91_1, arg_91_2)
			local var_91_5 = var_0_9(var_91_4, nil)

			if var_91_5 then
				return var_91_5
			end
		end

		return "Enemy"
	end

	if arg_91_0 then
		local var_91_6 = var_0_7("enemy.name." .. tostring(arg_91_0), arg_91_2, var_0_0.enemyNameKoMap[arg_91_0] or arg_91_1 or arg_91_0)

		if arg_91_2 == "ko" and type(var_91_6) == "string" and var_0_6(var_91_6) then
			local var_91_7 = var_91_6:gsub("%s*%([^()]*[A-Za-z][^()]*%)%s*$", "")

			if var_91_7 ~= "" then
				return var_91_7
			end
		end

		return var_91_6
	end

	return arg_91_1 or "Enemy"
end


var_0_0.unitNameAliasKeys = {}

for iter_0_0, iter_0_1 in pairs(var_0_0.unitNameMap) do
	local var_0_13 = var_0_0.unitNameAliasKeys[iter_0_1] or {}

	var_0_13[#var_0_13 + 1] = var_0_0.normalizeUnitName(iter_0_0)
	var_0_0.unitNameAliasKeys[iter_0_1] = var_0_13
end

for iter_0_2, iter_0_3 in pairs(var_0_0.unitNameAliasKeys) do
	table.sort(iter_0_3)
end

var_0_0.enemyNameAliasKeys = {}

for iter_0_4, iter_0_5 in pairs(var_0_0.ko or {}) do
	local var_0_14 = iter_0_4:match("^enemy%.name%.(.+)$")

	if var_0_14 and type(iter_0_5) == "string" then
		local var_0_15 = var_0_0.enemyNameAliasKeys[iter_0_5] or {}

		var_0_15[#var_0_15 + 1] = var_0_14
		var_0_0.enemyNameAliasKeys[iter_0_5] = var_0_15
	end
end

for iter_0_6, iter_0_7 in pairs(var_0_0.enemyNameAliasKeys) do
	table.sort(iter_0_7)
end

return var_0_0
