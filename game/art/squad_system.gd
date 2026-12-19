extends RefCounted

# Wave-2 (Direction F) 3-Hero Quick-Swap Squad & Elemental Reactions System
# - Builds a balanced 3-VRM squad from 3 distinct elements around the player's chosen Hero
# - Instant mid-combo tag-in ([C]/[V], or [Z]/[X] when gear skills are unused, or Middle Mouse)
#   leaving a VRM ghost afterimage & executing an Intro Assist Slash
# - 4 Elemental Reactions on Boss: Melt (Fire+Ice), Overload (Fire+Lightning),
#   Superconduct (Ice+Lightning -> Armor Shred), Eclipse Burst (Void+Any -> Energy Burst)

const HeroSpec = preload("res://game/core/hero_spec.gd")

const HERO_ELEMENTS := [
	"ICE",       # 0: Tinh Vệ
	"FIRE",      # 1: Huyết Kiếm
	"LIGHTNING", # 2: Thiên Vũ
	"VOID",      # 3: Ảnh Sát
	"ICE",       # 4: Băng Nguyệt
	"FIRE",      # 5: Viêm Vương
	"LIGHTNING", # 6: Thiên Dực
	"VOID"       # 7: Ma Hoàng
]

const ELEM_META := {
	"FIRE":{"name":"HỎA","short":"Hỏa","color":Color("ff5e3a"),"icon":"🔥"},
	"ICE":{"name":"BĂNG","short":"Băng","color":Color("5ef4ff"),"icon":"❄️"},
	"LIGHTNING":{"name":"LÔI","short":"Lôi","color":Color("ffe259"),"icon":"⚡"},
	"VOID":{"name":"HƯ KHÔNG","short":"Hư","color":Color("c96bff"),"icon":"🌑"}
}

var squad_ids:Array[int] = [0,5,2]
var active_slot := 0
var swap_cd := 0.0
var swap_cd_max := 1.45
var total_swaps := 0

var boss_aura := ""
var boss_aura_t := 0.0
var boss_aura_max := 8.0
var reaction_cd := 0.0
var shred_t := 0.0
var total_reactions := 0

func set_custom_squad(ids:Array):
	var out:Array[int] = []
	for item in ids:
		var hid := clampi(int(item),0,HeroSpec.COUNT - 1)
		if hid not in out:
			out.append(hid)
		if out.size() >= 3:
			break
	for cand in [0,5,2,1,3,4,6,7]:
		if out.size() >= 3: break
		if cand not in out: out.append(cand)
	squad_ids = out
	active_slot = 0
	reset_combat()

func cycle_slot(slot_idx:int,step:=1) -> Array[int]:
	if slot_idx < 0 or slot_idx >= squad_ids.size():
		return squad_ids
	var cur := squad_ids[slot_idx]
	for _k in HeroSpec.COUNT:
		cur = posmod(cur + step,HeroSpec.COUNT)
		var clash := false
		for j in squad_ids.size():
			if j != slot_idx and squad_ids[j] == cur:
				clash = true
				break
		if not clash:
			squad_ids[slot_idx] = cur
			break
	return squad_ids

func setup_for_lead(lead_hero_id:int):
	var lead := clampi(lead_hero_id,0,HeroSpec.COUNT - 1)
	var lead_elem:String = HERO_ELEMENTS[lead]
	# Pick 2 partners with distinct elements & distinct VRoid models (0,1,2,3,5 have unique .vrm files)
	var preferred_pool := [0,5,2,1,3,4,6,7]
	var picked:Array[int] = [lead]
	var used_elems:Array[String] = [lead_elem]
	for cand in preferred_pool:
		if picked.size() >= 3: break
		if cand in picked: continue
		var ce:String = HERO_ELEMENTS[cand]
		if ce not in used_elems:
			picked.append(cand)
			used_elems.append(ce)
	while picked.size() < 3:
		for cand in preferred_pool:
			if cand not in picked:
				picked.append(cand)
				break
	squad_ids = picked
	active_slot = 0
	reset_combat()

func reset_combat():
	swap_cd = 0.0
	total_swaps = 0
	boss_aura = ""
	boss_aura_t = 0.0
	reaction_cd = 0.0
	shred_t = 0.0
	total_reactions = 0

func active_hero_id() -> int:
	return squad_ids[clampi(active_slot,0,squad_ids.size() - 1)]

func active_element() -> String:
	return HERO_ELEMENTS[clampi(active_hero_id(),0,HERO_ELEMENTS.size() - 1)]

func element_for_hero(hero_id:int) -> String:
	return HERO_ELEMENTS[clampi(hero_id,0,HERO_ELEMENTS.size() - 1)]

func element_for_tech(tech_id:int) -> String:
	match tech_id:
		7,10,15,22: return "FIRE"
		1,6,9,13,21,28: return "ICE"
		8,12,14,17,26,31: return "LIGHTNING"
		2,11,18,19,24,25,30,32: return "VOID"
		_: return active_element()

func element_color(elem:String) -> Color:
	if ELEM_META.has(elem):
		return Color(ELEM_META[elem].color)
	return Color("79f4f5")

func advance(dt:float):
	if swap_cd > 0.0: swap_cd = maxf(0.0,swap_cd - dt)
	if reaction_cd > 0.0: reaction_cd = maxf(0.0,reaction_cd - dt)
	if shred_t > 0.0: shred_t = maxf(0.0,shred_t - dt)
	if boss_aura_t > 0.0:
		boss_aura_t = maxf(0.0,boss_aura_t - dt)
		if boss_aura_t <= 0.0:
			boss_aura = ""

func can_swap_to(target_slot:int) -> bool:
	return target_slot >= 0 and target_slot < squad_ids.size() and target_slot != active_slot and swap_cd <= 0.0

func swap_to(target_slot:int,cd_mult:=1.0) -> Dictionary:
	if not can_swap_to(target_slot):
		return {"ok":false}
	var prev_hero := active_hero_id()
	var prev_elem := active_element()
	active_slot = target_slot
	var next_hero := active_hero_id()
	var next_elem := active_element()
	swap_cd = maxf(0.55,swap_cd_max * cd_mult)
	total_swaps += 1
	return {
		"ok":true,
		"prev_hero":prev_hero,
		"prev_elem":prev_elem,
		"hero_id":next_hero,
		"elem":next_elem,
		"color":element_color(next_elem),
		"name":HeroSpec.NAMES[next_hero]
	}

func next_partner_slot(offset:=1) -> int:
	return posmod(active_slot + offset,squad_ids.size())

func apply_element(elem:String,bonus_mult:=1.0) -> Dictionary:
	if not ELEM_META.has(elem):
		return {"triggered":false}
	if boss_aura == "" or boss_aura == elem:
		boss_aura = elem
		boss_aura_t = boss_aura_max
		return {"triggered":false,"aura":boss_aura}
	if reaction_cd > 0.0:
		return {"triggered":false,"aura":boss_aura}

	# Two distinct elements collide -> Trigger Elemental Reaction!
	var pair := [boss_aura,elem]
	pair.sort()
	var key := String(pair[0]) + "+" + String(pair[1])
	boss_aura = ""
	boss_aura_t = 0.0
	reaction_cd = 2.15
	total_reactions += 1

	var res := {
		"triggered":true,
		"id":"eclipse_burst",
		"label":"NHẬT THỰC BỘC PHÁ!",
		"dmg":int(round(42.0 * bonus_mult)),
		"stagger":20,
		"energy":18,
		"knockback":0.65,
		"shred":0.0,
		"impact":true,
		"color":Color("d67cff"),
		"vfx":"tech_blackhole",
		"sfx":"elem_void"
	}
	if key == "FIRE+ICE":
		res.id = "melt"
		res.label = "TAN CHẢY ×1.8!"
		res.dmg = int(round(48.0 * bonus_mult))
		res.stagger = 16
		res.energy = 10
		res.knockback = 0.55
		res.impact = true
		res.color = Color("ff9b42")
		res.vfx = "tech_nova"
		res.sfx = "elem_fire"
	elif key == "FIRE+LIGHTNING":
		res.id = "overload"
		res.label = "QUÁ TẢI BÙNG NỔ!"
		res.dmg = int(round(38.0 * bonus_mult))
		res.stagger = 28
		res.energy = 10
		res.knockback = 1.25
		res.impact = true
		res.color = Color("ff66a8")
		res.vfx = "tech_thunder"
		res.sfx = "elem_lightning"
	elif key == "ICE+LIGHTNING":
		res.id = "superconduct"
		res.label = "SIÊU DẪN · PHÁ GIÁP!"
		res.dmg = int(round(32.0 * bonus_mult))
		res.stagger = 22
		res.energy = 10
		res.knockback = 0.45
		res.shred = 6.5
		res.impact = false
		res.color = Color("6ef7ff")
		res.vfx = "tech_frost"
		res.sfx = "elem_ice"
		shred_t = 6.5
	return res

func is_shredded() -> bool:
	return shred_t > 0.0
