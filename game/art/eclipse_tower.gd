extends RefCounted

# Wave-3 (Direction I) Eclipse Tower — 5-Floor Boss Rush Gauntlet + Roguelite Buff Cards!
# - Escalating 5-Boss gauntlet showcasing our finest 3D Anime / Dark Fantasy / Monster bosses
# - After each floor victory, pick 1 of 3 randomized Eclipse Blessing Cards ([1][2][3] or Mouse Click)
# - Tracks cumulative clear time, total reactions, peak Style Rank & active buffs

const FLOORS := [
	{"id":"knight","floor":1,"subtitle":"TẦNG I · HỘ VỆ NHẬT THỰC"},
	{"id":"duelist","floor":2,"subtitle":"TẦNG II · SONG KIẾM NGUYỆT CƠ"},
	{"id":"shogun","floor":3,"subtitle":"TẦNG III · HUYẾT TƯỚNG QUÂN"},
	{"id":"sky_wyvern","floor":4,"subtitle":"TẦNG IV · THIÊN LONG BÃO TỐ"},
	{"id":"eldritch","floor":5,"subtitle":"TẦNG V · ĐA NHÃN HƯ KHÔNG ĐẾ"}
]

const ENDLESS_BOSSES := [
	{"id":"shogun","name":"HUYẾT TƯỚNG QUÂN"},
	{"id":"sky_wyvern","name":"THIÊN LONG BÃO TỐ"},
	{"id":"arachnid","name":"HẮC NHỆN VỰC THẲM"},
	{"id":"titan","name":"THÁI CỔ THẦN VƯƠNG"},
	{"id":"duelist","name":"SONG KIẾM NGUYỆT CƠ"},
	{"id":"eldritch","name":"ĐA NHÃN HƯ KHÔNG ĐẾ"}
]

const CARDS := [
	{
		"id":"blade_fury",
		"title":"KIẾM KHÍ BÙNG NỔ",
		"tag":"TẤN CÔNG",
		"desc":"+22% sát thương đòn kiếm & kỹ năng",
		"color":Color("ff6b4a")
	},
	{
		"id":"blood_eclipse",
		"title":"HUYẾT MẠCH NHẬT THỰC",
		"tag":"SINH TỒN",
		"desc":"Hồi ngay +45 HP · +20% năng lượng Q",
		"color":Color("5ef2a8")
	},
	{
		"id":"thunder_shatter",
		"title":"PHÁ GIÁP THIÊN LÔI",
		"tag":"NGUYÊN TỐ",
		"desc":"+35% sát thương Phản ứng & +30% Phá giáp",
		"color":Color("ffe259")
	},
	{
		"id":"aegis_flow",
		"title":"HỘ THÂN BẤT HOẠI",
		"tag":"PHÒNG THỦ",
		"desc":"Giảm 22% ST nhận · -40% hồi Đổi nhân vật",
		"color":Color("5ef4ff")
	},
	{
		"id":"sky_tempest",
		"title":"BÃO KIẾM KHÔNG CHIẾN",
		"tag":"KHÔNG CHIẾN",
		"desc":"+40% sát thương Air Combo & Bổ xuống",
		"color":Color("88c8ff")
	},
	{
		"id":"tag_thunder",
		"title":"LÔI ĐÌNH NHẬP TRẬN",
		"tag":"TỔ ĐỘI",
		"desc":"Đòn Nhập Trận [C/V] gây ×2 ST & +14 Stagger",
		"color":Color("d67cff")
	},
	{
		"id":"frost_phantom",
		"title":"BĂNG ẢNH NÉ ĐÒN",
		"tag":"NÉ CHUẨN",
		"desc":"Né chuẩn tạo vụ nổ băng +42 ST & +14 Stagger",
		"color":Color("6cf5ff")
	},
	{
		"id":"sky_bolt",
		"title":"THIÊN LÔI KẾT LIỄU",
		"tag":"LIÊN KÍCH",
		"desc":"Đòn cuối combo / Bổ xuống gọi sét +38 ST",
		"color":Color("ffe95c")
	},
	{
		"id":"crimson_siphon",
		"title":"HUYẾT NGUYỆT HẤP TINH",
		"tag":"KỸ NĂNG",
		"desc":"Chiêu thức hồi +4 HP & +18% ST Kỹ Năng",
		"color":Color("ff4e86")
	},
	{
		"id":"eclipse_sovereign",
		"title":"NHẬT THỰC TỐI THƯỢNG",
		"tag":"TUYỆT KỸ Q",
		"desc":"Tung [Q] hoàn 28% năng lượng & +30% ST [Q]",
		"color":Color("ff9e38")
	}
]

var active := false
var endless := false
var floor_idx := 0
var picking_card := false
var completed := false
var new_aura_unlocks:Array[String] = []
var current_choices:Array[Dictionary] = []
var owned_cards:Array[String] = []
var total_ticks := 0
var total_reactions := 0
var best_style_idx := 0
var rng := RandomNumberGenerator.new()

func start_run(seed_val:=0):
	active = true
	endless = false
	floor_idx = 0
	picking_card = false
	completed = false
	new_aura_unlocks.clear()
	current_choices.clear()
	owned_cards.clear()
	total_ticks = 0
	total_reactions = 0
	best_style_idx = 0
	rng.seed = seed_val if seed_val != 0 else int(Time.get_ticks_msec() % 1000000)

func stop_run():
	active = false
	endless = false
	picking_card = false
	completed = false
	new_aura_unlocks.clear()
	current_choices.clear()

func current_floor_num() -> int:
	return floor_idx + 1

func boss_hp_scale() -> float:
	if not active or floor_idx < FLOORS.size():
		return 1.0
	var extra := float(floor_idx - FLOORS.size() + 1)
	return minf(2.40,1.0 + 0.14 * extra)

func current_floor_info() -> Dictionary:
	if floor_idx < FLOORS.size():
		return FLOORS[maxi(0,floor_idx)]
	var e_idx := posmod(floor_idx - FLOORS.size(),ENDLESS_BOSSES.size())
	var eb:Dictionary = ENDLESS_BOSSES[e_idx]
	var fnum := floor_idx + 1
	return {
		"id":String(eb.id),
		"floor":fnum,
		"subtitle":"THÁP VÔ TẬN · TẦNG %d · %s" % [fnum,String(eb.name)]
	}

func current_boss_id() -> String:
	return String(current_floor_info().id)

func on_floor_cleared(ticks_taken:int,reactions_count:int,peak_style:int) -> bool:
	total_ticks += ticks_taken
	total_reactions += reactions_count
	best_style_idx = maxi(best_style_idx,peak_style)
	if not endless and floor_idx == FLOORS.size() - 1:
		completed = true
		picking_card = false
		return true # Entire 5-Floor Tower Conquered (can now enter Endless Mode!)
	picking_card = true
	roll_choices()
	return false

func enter_endless_mode() -> bool:
	if not active or not completed:
		return false
	endless = true
	completed = false
	picking_card = true
	roll_choices()
	return true

func roll_choices():
	current_choices.clear()
	var pool:Array = CARDS.duplicate()
	# Shuffle deterministically with rng
	for i in range(pool.size() - 1,0,-1):
		var j := rng.randi_range(0,i)
		var tmp = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	for k in mini(3,pool.size()):
		current_choices.append(pool[k])

func pick_card(choice_idx:int) -> Dictionary:
	if not picking_card or choice_idx < 0 or choice_idx >= current_choices.size():
		return {}
	var chosen:Dictionary = current_choices[choice_idx]
	owned_cards.append(String(chosen.id))
	picking_card = false
	current_choices.clear()
	floor_idx += 1
	return chosen

func count_card(card_id:String) -> int:
	var c := 0
	for cid in owned_cards:
		if cid == card_id: c += 1
	return c

func damage_bonus_mult() -> float:
	return 1.0 + 0.22 * float(count_card("blade_fury")) if active else 1.0

func air_bonus_mult() -> float:
	return 1.0 + 0.40 * float(count_card("sky_tempest")) if active else 1.0

func reaction_bonus_mult() -> float:
	return 1.0 + 0.35 * float(count_card("thunder_shatter")) if active else 1.0

func stagger_bonus() -> int:
	return 6 * count_card("thunder_shatter") if active else 0

func swap_cd_mult() -> float:
	return pow(0.62,float(count_card("aegis_flow"))) if active else 1.0

func swap_dmg_mult() -> float:
	return 1.0 + 1.0 * float(count_card("tag_thunder")) if active else 1.0

func energy_bonus_mult() -> float:
	return 1.0 + 0.20 * float(count_card("blood_eclipse")) if active else 1.0

func heal_bonus_on_start() -> int:
	return 45 * count_card("blood_eclipse") if active else 0

func frost_phantom_damage() -> int:
	return 42 * count_card("frost_phantom") if active else 0

func sky_bolt_damage() -> int:
	return 38 * count_card("sky_bolt") if active else 0

func crimson_siphon_heal() -> int:
	return 4 * count_card("crimson_siphon") if active else 0

func skill_bonus_mult() -> float:
	return 1.0 + 0.18 * float(count_card("crimson_siphon")) if active else 1.0

func ult_refund_energy() -> int:
	return mini(65,28 * count_card("eclipse_sovereign")) if active else 0

func ult_bonus_mult() -> float:
	return 1.0 + 0.30 * float(count_card("eclipse_sovereign")) if active else 1.0
