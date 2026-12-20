extends RefCounted

# Wave-4C (Direction L) — Separate Persistent Meta Progression for Eclipse Tower & Custom 3-VRM Squad!
# Stored independently in user://tower_meta.cfg so game/core/profile.gd (v1/v2 schema & tests)
# stays 100% untouched!

const HeroSpec = preload("res://game/core/hero_spec.gd")
const DEFAULT_PATH := "user://tower_meta.cfg"

const AURAS := [
	{
		"id":0,
		"name":"Nguyên Bản",
		"short":"Gốc",
		"unlock_floor":0,
		"unlock_sss":false,
		"desc":"Ánh sáng nguyên tố mặc định theo Hero & Vũ khí",
		"color":Color("42eaff")
	},
	{
		"id":1,
		"name":"Hỏa Ngục Nhật Thực",
		"short":"Hỏa Ngục",
		"unlock_floor":3,
		"unlock_sss":false,
		"desc":"Mở khi vượt Tầng 3 Tháp Nhật Thực",
		"color":Color("ff5218")
	},
	{
		"id":2,
		"name":"Băng Nguyệt Tinh Vân",
		"short":"Băng Nguyệt",
		"unlock_floor":5,
		"unlock_sss":false,
		"desc":"Mở khi chinh phục 5/5 Tầng Tháp",
		"color":Color("5ef4ff")
	},
	{
		"id":3,
		"name":"Lôi Đình Cửu Thiên",
		"short":"Lôi Đình",
		"unlock_floor":7,
		"unlock_sss":false,
		"desc":"Mở khi vượt Tầng 7 Tháp Vô Tận",
		"color":Color("ffe048")
	},
	{
		"id":4,
		"name":"Chí Tôn Nhật Thực",
		"short":"Chí Tôn ✦",
		"unlock_floor":10,
		"unlock_sss":true,
		"desc":"Mở khi vượt Tầng 10 Vô Tận hoặc đạt Hạng SSS",
		"color":Color("e27aff")
	}
]

const RELICS := [
	{"id":0,"name":"Trống","short":"Trống","group":"NONE","unlock_floor":0,"unlock_sss":false,"desc":"Không trang bị Nhật Ấn","color":Color("7888a4")},
	{"id":1,"name":"Ấn Đoạt Quang","short":"Đoạt Quang","group":"PARRY","unlock_floor":0,"unlock_sss":false,"desc":"Parry +12 Q & +10 Stagger","color":Color("ffd66b")},
	{"id":2,"name":"Ấn Thời Không","short":"Thời Không","group":"PARRY","unlock_floor":0,"unlock_sss":false,"desc":"Matrix +0.7s & +20% ST","color":Color("b47aff")},
	{"id":3,"name":"Ấn Kiếm Phản","short":"Kiếm Phản","group":"PARRY","unlock_floor":2,"unlock_sss":false,"desc":"Phản kích & Trả ấn +32% ST","color":Color("ffe27a")},
	{"id":4,"name":"Ấn Thiên Dực","short":"Thiên Dực","group":"AIR","unlock_floor":0,"unlock_sss":false,"desc":"Air Combo & Plunge +26% ST","color":Color("5ef4ff")},
	{"id":5,"name":"Ấn Lăng Ba","short":"Lăng Ba","group":"AIR","unlock_floor":3,"unlock_sss":false,"desc":"Plunge hồi +6 HP & +12% Hợp Kích","color":Color("70f5c8")},
	{"id":6,"name":"Ấn Trụy Thiên","short":"Trụy Thiên","group":"AIR","unlock_floor":5,"unlock_sss":false,"desc":"Plunge +45% ST & +15 Stagger","color":Color("42c8ff")},
	{"id":7,"name":"Ấn Hỗn Nguyên","short":"Hỗn Nguyên","group":"ELEM","unlock_floor":0,"unlock_sss":false,"desc":"Phản Ứng Nguyên Tố +25% ST","color":Color("ff7a42")},
	{"id":8,"name":"Ấn Siêu Dẫn","short":"Siêu Dẫn","group":"ELEM","unlock_floor":4,"unlock_sss":false,"desc":"Phản Ứng +12 Q & +8 Stagger","color":Color("62eaff")},
	{"id":9,"name":"Ấn Vạn Tượng","short":"Vạn Tượng","group":"ELEM","unlock_floor":6,"unlock_sss":false,"desc":"Phản Ứng +40% ST & +16% Hợp Kích","color":Color("ff5a92")},
	{"id":10,"name":"Ấn Đồng Tâm","short":"Đồng Tâm","group":"TEAM","unlock_floor":2,"unlock_sss":false,"desc":"-25% hồi Đổi & +30% ST Nhập Trận","color":Color("ff9e52")},
	{"id":11,"name":"Ấn Liên Hoàn","short":"Liên Hoàn","group":"TEAM","unlock_floor":5,"unlock_sss":false,"desc":"Hợp Kích 3 VRM nạp nhanh +35%","color":Color("d67cff")},
	{"id":12,"name":"Ấn Tam Tuyệt","short":"Tam Tuyệt ✦","group":"TEAM","unlock_floor":8,"unlock_sss":true,"desc":"Hợp Kích +55% ST & hồi +18 HP","color":Color("ffce52")}
]

var path := DEFAULT_PATH
var custom_squad:Array[int] = [0,5,2]
var best_floor := 0
var best_5f_ticks := 0
var best_style_idx := 0
var total_clears := 0
var equipped_aura := 0
var equipped_relics:Array[int] = [1,4,7]
var mod_hyper := false
var mod_phase2 := false
var mod_no_heal := false
# Wave-10E: Campaign shards & 1-time quick onboarding persistence
var onboarding_seen := false
var eclipse_shards := 0
var last_reward_note := ""
# Phase 6D-1: Persistent Per-Boss Trophy Records & Medals (Best Time, Peak Style Rank, No-Hit, Parry Master)
var boss_records := {} # boss_id -> {clears, best_ticks, best_rank, no_hit, parry_master}
# Wave-16D: Persistent Per-Hero Weapon Presets (hero_id string -> weapon_id)
var hero_weapons := {}

static func sanitize_squad(raw:Array,fallback_lead:=0) -> Array[int]:
	var out:Array[int] = []
	for item in raw:
		var hid := clampi(int(item),0,HeroSpec.COUNT - 1)
		if hid not in out:
			out.append(hid)
		if out.size() >= 3:
			break
	if out.is_empty():
		out.append(clampi(fallback_lead,0,HeroSpec.COUNT - 1))
	for cand in [0,5,2,1,3,4,6,7]:
		if out.size() >= 3:
			break
		if cand not in out:
			out.append(cand)
	return out

func load_meta(custom_path:="") -> bool:
	if custom_path != "":
		path = custom_path
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		custom_squad = sanitize_squad([0,5,2])
		best_floor = 0
		best_5f_ticks = 0
		best_style_idx = 0
		total_clears = 0
		equipped_aura = 0
		equipped_relics = [1,4,7]
		mod_hyper = false
		mod_phase2 = false
		mod_no_heal = false
		onboarding_seen = false
		eclipse_shards = 0
		last_reward_note = ""
		boss_records.clear()
		hero_weapons.clear()
		return false
	var s0 := int(cfg.get_value("squad","slot0",0))
	var s1 := int(cfg.get_value("squad","slot1",5))
	var s2 := int(cfg.get_value("squad","slot2",2))
	custom_squad = sanitize_squad([s0,s1,s2])
	best_floor = maxi(0,int(cfg.get_value("tower","best_floor",0)))
	best_5f_ticks = maxi(0,int(cfg.get_value("tower","best_5f_ticks",0)))
	best_style_idx = clampi(int(cfg.get_value("tower","best_style_idx",0)),0,6)
	total_clears = maxi(0,int(cfg.get_value("tower","total_clears",0)))
	var want_aura := clampi(int(cfg.get_value("cosmetic","equipped_aura",0)),0,AURAS.size() - 1)
	equipped_aura = want_aura if is_aura_unlocked(want_aura) else 0
	var raw_rel := [
		int(cfg.get_value("relics","slot0",1)),
		int(cfg.get_value("relics","slot1",4)),
		int(cfg.get_value("relics","slot2",7))
	]
	equipped_relics = _sanitize_relics(raw_rel)
	mod_hyper = bool(cfg.get_value("modifiers","hyper",false))
	mod_phase2 = bool(cfg.get_value("modifiers","phase2",false))
	mod_no_heal = bool(cfg.get_value("modifiers","no_heal",false))
	onboarding_seen = bool(cfg.get_value("campaign","onboarding_seen",false))
	eclipse_shards = maxi(0,int(cfg.get_value("campaign","eclipse_shards",0)))
	last_reward_note = String(cfg.get_value("campaign","last_reward_note",""))
	boss_records.clear()
	for sec in cfg.get_sections():
		if sec.begins_with("boss_"):
			var bid := sec.substr(5)
			boss_records[bid] = {
				"clears":maxi(0,int(cfg.get_value(sec,"clears",0))),
				"best_ticks":maxi(0,int(cfg.get_value(sec,"best_ticks",0))),
				"best_rank":clampi(int(cfg.get_value(sec,"best_rank",0)),0,6),
				"no_hit":bool(cfg.get_value(sec,"no_hit",false)),
				"parry_master":bool(cfg.get_value(sec,"parry_master",false))
			}
	hero_weapons.clear()
	if cfg.has_section("hero_weapons"):
		for hk in cfg.get_section_keys("hero_weapons"):
			hero_weapons[String(hk)] = int(cfg.get_value("hero_weapons",hk,-1))
	return true

func save_meta() -> bool:
	var cfg := ConfigFile.new()
	var sq := sanitize_squad(custom_squad)
	cfg.set_value("squad","slot0",sq[0])
	cfg.set_value("squad","slot1",sq[1])
	cfg.set_value("squad","slot2",sq[2])
	cfg.set_value("tower","best_floor",best_floor)
	cfg.set_value("tower","best_5f_ticks",best_5f_ticks)
	cfg.set_value("tower","best_style_idx",best_style_idx)
	cfg.set_value("tower","total_clears",total_clears)
	cfg.set_value("cosmetic","equipped_aura",equipped_aura)
	var rl := _sanitize_relics(equipped_relics)
	cfg.set_value("relics","slot0",rl[0])
	cfg.set_value("relics","slot1",rl[1])
	cfg.set_value("relics","slot2",rl[2])
	cfg.set_value("modifiers","hyper",mod_hyper)
	cfg.set_value("modifiers","phase2",mod_phase2)
	cfg.set_value("modifiers","no_heal",mod_no_heal)
	cfg.set_value("campaign","onboarding_seen",onboarding_seen)
	cfg.set_value("campaign","eclipse_shards",eclipse_shards)
	cfg.set_value("campaign","last_reward_note",last_reward_note)
	for bid in boss_records:
		var rec:Dictionary = boss_records[bid]
		var sec := "boss_" + String(bid)
		cfg.set_value(sec,"clears",int(rec.get("clears",0)))
		cfg.set_value(sec,"best_ticks",int(rec.get("best_ticks",0)))
		cfg.set_value(sec,"best_rank",int(rec.get("best_rank",0)))
		cfg.set_value(sec,"no_hit",bool(rec.get("no_hit",false)))
		cfg.set_value(sec,"parry_master",bool(rec.get("parry_master",false)))
	for hk in hero_weapons:
		cfg.set_value("hero_weapons",String(hk),int(hero_weapons[hk]))
	return cfg.save(path) == OK

func get_hero_weapon(hid:int) -> int:
	var k := str(clampi(hid,0,HeroSpec.COUNT - 1))
	if hero_weapons.has(k):
		return int(hero_weapons[k])
	return -1

func set_hero_weapon(hid:int,wid:int):
	var k := str(clampi(hid,0,HeroSpec.COUNT - 1))
	hero_weapons[k] = wid
	save_meta()

func is_relic_unlocked(rid:int) -> bool:
	if rid <= 0: return true
	if rid >= RELICS.size(): return false
	var r:Dictionary = RELICS[rid]
	if best_floor >= int(r.unlock_floor): return true
	if bool(r.unlock_sss) and best_style_idx >= 6: return true
	return false

func unlocked_relic_ids() -> Array[int]:
	var out:Array[int] = []
	for i in RELICS.size():
		if is_relic_unlocked(i):
			out.append(i)
	return out

func _sanitize_relics(raw:Array) -> Array[int]:
	var out:Array[int] = [0,0,0]
	var used:Array[int] = []
	for i in mini(3,raw.size()):
		var rid := clampi(int(raw[i]),0,RELICS.size() - 1)
		if rid > 0 and is_relic_unlocked(rid) and rid not in used:
			out[i] = rid
			used.append(rid)
		else:
			out[i] = 0
	return out

func relic_info(rid:int) -> Dictionary:
	return RELICS[clampi(rid,0,RELICS.size() - 1)]

func has_relic(rid:int) -> bool:
	return rid > 0 and rid in equipped_relics

func cycle_relic_slot(slot_i:int,step:=1) -> int:
	if slot_i < 0 or slot_i >= 3: return 0
	var pool := unlocked_relic_ids()
	if pool.is_empty(): return 0
	var cur := equipped_relics[slot_i]
	var idx := pool.find(cur)
	if idx < 0: idx = 0
	for _k in pool.size():
		idx = posmod(idx + step,pool.size())
		var cand:int = pool[idx]
		if cand == 0 or cand not in equipped_relics:
			equipped_relics[slot_i] = cand
			save_meta()
			return cand
	return equipped_relics[slot_i]

func toggle_modifier(key:String) -> bool:
	match key:
		"hyper": mod_hyper = not mod_hyper
		"phase2": mod_phase2 = not mod_phase2
		"no_heal": mod_no_heal = not mod_no_heal
		_: return false
	save_meta()
	return true

func modifier_style_mult() -> float:
	var m := 1.0
	if mod_hyper: m += 0.35
	if mod_phase2: m += 0.40
	if mod_no_heal: m += 0.50
	return m

func relic_parry_energy() -> int: return 12 if has_relic(1) else 0
func relic_parry_stagger() -> int: return 10 if has_relic(1) else 0
func relic_matrix_bonus_s() -> float: return 0.70 if has_relic(2) else 0.0
func relic_matrix_dmg_mult() -> float: return 1.20 if has_relic(2) else 1.0
func relic_counter_mult() -> float: return 1.32 if has_relic(3) else 1.0
func relic_air_mult() -> float: return 1.26 if has_relic(4) else 1.0
func relic_plunge_mult() -> float: return (1.45 if has_relic(6) else 1.0) * (1.26 if has_relic(4) else 1.0)
func relic_plunge_heal() -> int: return 6 if (has_relic(5) and not mod_no_heal) else 0
func relic_plunge_synergy() -> float: return 12.0 if has_relic(5) else 0.0
func relic_reaction_mult() -> float: return (1.25 if has_relic(7) else 1.0) * (1.40 if has_relic(9) else 1.0)
func relic_reaction_energy() -> int: return 12 if has_relic(8) else 0
func relic_reaction_stagger() -> int: return 8 if has_relic(8) else 0
func relic_reaction_synergy() -> float: return 16.0 if has_relic(9) else 0.0
func relic_swap_cd_mult() -> float: return 0.75 if has_relic(10) else 1.0
func relic_swap_dmg_mult() -> float: return 1.30 if has_relic(10) else 1.0
func relic_synergy_gain_mult() -> float: return 1.35 if has_relic(11) else 1.0
func relic_burst_dmg_mult() -> float: return 1.55 if has_relic(12) else 1.0
func relic_burst_heal() -> int: return 18 if (has_relic(12) and not mod_no_heal) else 0

func is_aura_unlocked(aura_id:int) -> bool:
	if aura_id <= 0:
		return true
	if aura_id >= AURAS.size():
		return false
	var a:Dictionary = AURAS[aura_id]
	if best_floor >= int(a.unlock_floor):
		return true
	if bool(a.unlock_sss) and best_style_idx >= 6:
		return true
	return false

func unlocked_aura_ids() -> Array[int]:
	var res:Array[int] = []
	for i in AURAS.size():
		if is_aura_unlocked(i):
			res.append(i)
	return res

func aura_info(aura_id:=-1) -> Dictionary:
	var idx := equipped_aura if aura_id < 0 else aura_id
	return AURAS[clampi(idx,0,AURAS.size() - 1)]

func cycle_aura(step:=1) -> int:
	var pool := unlocked_aura_ids()
	if pool.size() <= 1:
		equipped_aura = 0
		return 0
	var cur := pool.find(equipped_aura)
	if cur < 0: cur = 0
	equipped_aura = pool[posmod(cur + step,pool.size())]
	save_meta()
	return equipped_aura

func set_squad_slots(ids:Array):
	custom_squad = sanitize_squad(ids)
	save_meta()

func mark_onboarding_seen():
	onboarding_seen = true
	save_meta()

func record_floor(cleared_floor:int,run_ticks:int,peak_style_idx:int,conquered_5f:bool) -> Array[String]:
	var prev_unlocked:Array[int] = unlocked_aura_ids()
	best_floor = maxi(best_floor,cleared_floor)
	best_style_idx = maxi(best_style_idx,clampi(peak_style_idx,0,6))
	var shards_add := maxi(1,cleared_floor) * 80 + (200 if conquered_5f else 0)
	eclipse_shards += shards_add
	last_reward_note = "+%d ✦ Mảnh Nhật Thực (Tầng %d%s)" % [shards_add,cleared_floor," · Chinh phục 5T!" if conquered_5f else ""]
	if conquered_5f:
		total_clears += 1
		if run_ticks > 0 and (best_5f_ticks == 0 or run_ticks < best_5f_ticks):
			best_5f_ticks = run_ticks
	save_meta()
	var newly:Array[String] = []
	for i in AURAS.size():
		if is_aura_unlocked(i) and i not in prev_unlocked:
			newly.append(String(AURAS[i].name))
	return newly

func boss_record(boss_id:String) -> Dictionary:
	if boss_records.has(boss_id):
		return boss_records[boss_id]
	return {"clears":0,"best_ticks":0,"best_rank":0,"no_hit":false,"parry_master":false}

func record_boss_victory(boss_id:String,ticks:int,rank_idx:int,hits_taken:int,parries:int) -> Dictionary:
	var prev := boss_record(boss_id)
	var cur := prev.duplicate()
	cur["clears"] = int(prev.get("clears",0)) + 1
	var prev_t := int(prev.get("best_ticks",0))
	var new_best:bool = ticks > 0 and (prev_t == 0 or ticks < prev_t)
	if new_best:
		cur["best_ticks"] = ticks
	var r_clamped := clampi(rank_idx,0,6)
	cur["best_rank"] = maxi(int(prev.get("best_rank",0)),r_clamped)
	best_style_idx = maxi(best_style_idx,r_clamped)
	var got_no_hit := hits_taken == 0
	var got_parry := parries >= 3
	var new_no_hit := got_no_hit and not bool(prev.get("no_hit",false))
	var new_parry := got_parry and not bool(prev.get("parry_master",false))
	if got_no_hit: cur["no_hit"] = true
	if got_parry: cur["parry_master"] = true
	var prev_clears := int(prev.get("clears",0))
	var shards_earned := 120 + (150 if prev_clears == 0 else 0) + (100 if new_no_hit else 0) + (100 if new_parry else 0)
	eclipse_shards += shards_earned
	last_reward_note = "+%d ✦ Mảnh Nhật Thực%s" % [shards_earned," · Lần đầu hạ Boss!" if prev_clears == 0 else ""]
	boss_records[boss_id] = cur
	save_meta()
	return {"new_best":new_best,"new_no_hit":new_no_hit,"new_parry":new_parry,"no_hit":got_no_hit,"parry_master":got_parry,"shards_earned":shards_earned}

func total_boss_medals() -> Dictionary:
	var cleared_b := 0
	var no_hit_b := 0
	var parry_b := 0
	var total_v := 0
	for bid in boss_records:
		var r:Dictionary = boss_records[bid]
		var cl := int(r.get("clears",0))
		if cl > 0:
			cleared_b += 1
			total_v += cl
		if bool(r.get("no_hit",false)): no_hit_b += 1
		if bool(r.get("parry_master",false)): parry_b += 1
	return {"cleared_bosses":cleared_b,"no_hit_count":no_hit_b,"parry_master_count":parry_b,"total_victories":total_v}
