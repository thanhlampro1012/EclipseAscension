extends RefCounted

const HeroSpec = preload("res://game/core/hero_spec.gd")

# Twelve selectable 3D Anime Martial Techniques for the 4-slot League-of-Legends square action bar.
enum {
	NONE,
	MOON,    # 1: Nguyệt Trảm — Traveling 3D Crescent Blade Wave
	BLINK,   # 2: Ảnh Kích — Phantom Flash-Step & Twin Scissor Rift
	STAR,    # 3: Thiên Ấn — Celestial Starfall Pillar
	AEGIS,   # 4: Nhật Giáp — Orbiting 3D Solar Aegis Shield & Heal Pulse
	FLURRY,  # 5: Liên Vũ — 360° 3-Hit Whirlwind Blade Cyclone
	UPPER,   # 6: Phá Không — Sky-Rend Rising Dragon Slash into Aerial Combo
	PIERCE,  # 7: Huyết Nhật — Crimson Eclipse Dash-Piercer (Execute Bonus)
	SLIP,    # 8: Tinh Lưu — Astral Back-Glide, Cooldown Reset & +28% Q Energy
	RAIN,          # 9: Vạn Kiếm — 9-Blade Floating 3D Astral Sword Rain Barrage
	METEOR,        # 10: Thiên Thạch — Sky-Leap 3D Burning Eclipse Meteor & 3D Crater Fracture
	CHRONO,        # 11: Thời Không — 3D Chrono-Stasis Astrolabe Dome (Slows Boss Windup +0.5s)
	DRAGON,        # 12: Long Hồn — Twin Helical 3D Astral Dragon Surge across Arena
	FROST_NOVA,    # 13: Băng Hà — 16-Spike 3D Glacial Ice Nova & Freeze Delay (Ảnh 3b)
	THUNDER_CAGE,  # 14: Lôi Ngục — 3D Electric Thunder-Cage Dome Multi-Shock (Ảnh 3)
	FIRE_TORNADO,  # 15: Viêm Quyển — Towering 3D Helical Fire Tornado & Magma Burst (Ảnh 3c)
	CONSTELLATION, # 16: Tinh Đồ — 3D Star-Constellation Winged Summon & Heal/Charge (Ảnh 3)
	SKY_SOAR,      # 17: Ngự Không — True 3D Winged Aerial Flight (3.5s) & Homing Star-Feather Volley
	DIM_SLASH,       # 18: Hư Không — Acheron 7-Rift Reality Glass-Shatter Domain Slash
	SINGULARITY,     # 19: Hố Đen — 3D Event-Horizon Black Hole Accretion Sphere & Time Dilation
	GATE_LANCES,     # 20: Thiên Phạt — 6-Portal Golden Sky-Lance Bombardment Array
	WATER_VORTEX,    # 21: Thủy Long Toàn — Glassy Aqua-Vortex Dome, Heal +8 & Slow (Thủy)
	SOLAR_NOVA,      # 22: Nhật Thực Bạo Phá — 8-Point Nuclear Solar Flare Nova & Crater (Hỏa)
	HEAVEN_SMITE,    # 23: Cửu Thiên Thần Lôi — Sky-Piercing Divine Light Beam & Orbital Bolts (Quang-Lôi)
	PHANTOM_BLOSSOM, # 24: Ảnh Nguyệt Liên Trảm — 5-Slash Omnidirectional Phantom Barrage (Ảo Ảnh)
	EARTH_QUAKE,     # 25: Địa Chấn Nham Thạch — 10-Spire Tectonic Obsidian Monoliths & Crater (Thổ)
	WIND_TEMPEST,    # 26: Cuồng Phong Liệt Nhận — Emerald Razor Cyclone & 6 Wind Blades (Phong)
	NATURE_BLOOM,    # 27: Huyền Mộc Hoa Vũ — Giant Spirit-Sakura Tree Canopy & +14 HP Heal (Mộc)
	DUAL_ECLIPSE,    # 28: Băng Hỏa Lưỡng Nghi — Twin Colliding Frost-Fire Elemental Cataclysm (Băng+Hỏa)
	GATLING_RUSH,    # 29: Liên Hoàn Bộc Phá — 7-Hit Supersonic Anime Gatling/Omnislash Blitz (Shonen)
	HAKI_CONQUEROR,  # 30: Bá Vương Chấn Thiên — Colossal Crimson-Black Conqueror's Haki Clash Dome (Bá Vương)
	STRING_TEMPEST,  # 31: Thiên Tuyến Đoạn Không — 12 Crimson-Gold Razor Energy Strings 4-Cut Web (Tơ Kiếm)
	KING_SLAM        # 32: Đại Địa Phá Toái — Sky-Vault Haki Meteor Slam Obliterating Arena Floor (Hủy Diệt)
}

const COUNT := 32
const DEFAULT_DECK := [1,2,3,4]
const SHONEN_DECK := [29,30,31,32]
const NAMES := [
	"Trống",
	"Trăng Khuyết",
	"Sau Lưng",
	"Cột Sao",
	"Khiên Nắng",
	"Ba Vòng Kiếm",
	"Chém Lên Trời",
	"Đâm Thủng",
	"Lùi Bước",
	"Mưa Kiếm",
	"Sao Rơi",
	"Đứng Lại",
	"Đôi Rồng",
	"Gai Băng",
	"Lồng Sét",
	"Lốc Lửa",
	"Cánh Sao",
	"Bay",
	"Vết Nứt",
	"Hố Đen",
	"Sáu Ngọn Thương",
	"Xoáy Nước",
	"Mặt Trời Nổ",
	"Cột Sét",
	"Năm Cái Bóng",
	"Đá Trồi",
	"Lốc Xoáy",
	"Cây Đào",
	"Băng và Lửa",
	"Bảy Nhát",
	"Tiếng Gầm",
	"Lưới Tơ",
	"Giáng Xuống"
]
# Wave-8B: Tactical Role tags (33 entries, index 0 = empty) for LoL-style Deck Picker readability!
const ROLES := [
	"",
	"đánh xa",      # 1 MOON
	"áp sát",      # 2 BLINK
	"làm lung lay",     # 3 STAR
	"hồi máu",   # 4 AEGIS
	"nhiều nhát",   # 5 FLURRY
	"trên không", # 6 UPPER
	"dứt điểm",    # 7 PIERCE
	"nạp năng lượng",       # 8 SLIP
	"đánh xa",      # 9 RAIN
	"làm lung lay",     # 10 METEOR
	"làm chậm",   # 11 CHRONO
	"đánh xa",      # 12 DRAGON
	"làm chậm",   # 13 FROST_NOVA
	"làm chậm",   # 14 THUNDER_CAGE
	"nổ lớn",     # 15 FIRE_TORNADO
	"hồi máu và năng lượng",   # 16 CONSTELLATION
	"trên không", # 17 SKY_SOAR
	"dứt điểm",    # 18 DIM_SLASH (blink behind + shatter!)
	"làm chậm",   # 19 SINGULARITY
	"đánh xa",      # 20 GATE_LANCES
	"kéo lại gần",     # 21 WATER_VORTEX (pull boss inward + heal!)
	"nổ lớn",     # 22 SOLAR_NOVA
	"làm lung lay",     # 23 HEAVEN_SMITE
	"nhiều nhát",   # 24 PHANTOM_BLOSSOM
	"làm lung lay",     # 25 EARTH_QUAKE
	"nhiều nhát",   # 26 WIND_TEMPEST
	"hồi máu",   # 27 NATURE_BLOOM
	"nổ lớn",     # 28 DUAL_ECLIPSE
	"áp sát",      # 29 GATLING_RUSH
	"chặn đòn",     # 30 HAKI_CONQUEROR (knockback + delay wind!)
	"giữ khoảng cách",  # 31 STRING_TEMPEST (backstep evade + mid-range web!)
	"dứt điểm"     # 32 KING_SLAM
]
const DESC := [
	["Chưa gắn chiêu.",""],
	["Ném một vầng trăng khuyết bay hết sân.","14 sát thương."],
	["Biến ra sau lưng đối thủ rồi chém chéo.","16 sát thương."],
	["Kéo một cột sáng rơi xuống đầu đối thủ.","19 sát thương, làm nó lung lay nhiều."],
	["Ba tấm khiên xoay quanh người bốn giây, đỡ một nửa đòn kế.","Hồi ngay 10 máu."],
	["Xoay người chém ba vòng ở cự ly gần.","21 sát thương."],
	["Chém hất lên trời, nối luôn được chuỗi đánh trên không.","15 sát thương."],
	["Lao tới đâm một nhát.","22 sát thương, 28 nếu đối thủ đang giận hoặc đã vỡ giáp."],
	["Lùi lại một bước, không trúng đòn trong lúc lùi.","Nạp 28 năng lượng, né và phản dùng lại được ngay."],
	["Chín thanh kiếm sáng dựng sau lưng rồi phóng xuống.","23 sát thương."],
	["Nhảy lên, ném một ngôi sao xuống.","26 sát thương, vỡ cả mặt sân."],
	["Đối thủ đang ra đòn sẽ chậm lại nửa giây.","14 sát thương."],
	["Hai con rồng sáng xoắn nhau bay hết sân.","25 sát thương, nạp 10 năng lượng."],
	["Mười sáu gai băng mọc quanh đối thủ, làm nó chậm lại.","22 sát thương."],
	["Nhốt đối thủ trong lồng sét, giật ba lần.","27 sát thương, nạp 9 năng lượng."],
	["Cuốn một cơn lốc lửa cao sáu mét.","29 sát thương."],
	["Mở đôi cánh sao, bắn một chùm sáng.","24 sát thương, hồi 8 máu, nạp 14 năng lượng."],
	["Bay ba giây rưỡi, bắn sáu chiếc lông tự tìm đối thủ.","21 sát thương."],
	["Rạch bảy vết vào không khí rồi bóp vỡ như gương.","31 sát thương, 38 khi đối thủ giận."],
	["Một hố đen hút đối thủ lại rồi nổ.","28 sát thương, làm nó chậm đi một nhịp."],
	["Sáu ngọn thương vàng rơi thành ba đợt.","30 sát thương, nạp 12 năng lượng."],
	["Dựng vòm nước cuốn đối thủ lại gần.","25 sát thương, hồi 8 máu."],
	["Một mặt trời nhỏ nổ giữa sân.","34 sát thương, làm nó lung lay nhiều."],
	["Cột sét cao mười bốn mét đánh thẳng xuống.","32 sát thương, nạp 12 năng lượng."],
	["Bốn cái bóng của bạn cùng vây lại chém.","35 sát thương, nạp 11 năng lượng."],
	["Mười trụ đá trồi lên từ sàn.","30 sát thương, làm nó lung lay rất nhiều."],
	["Lốc xoáy xanh mang theo sáu lưỡi gió.","30 sát thương, nạp 11 năng lượng."],
	["Một cây đào mọc lên giữa sân, hoa rơi khắp nơi.","26 sát thương, hồi 14 máu, nạp 12 năng lượng."],
	["Một trụ băng và một trụ lửa đâm vào nhau.","38 sát thương, đối thủ chậm lại."],
	["Lao vào đánh bảy nhát liền, nhanh tới mức thấy bóng.","42 sát thương, nạp 15 năng lượng."],
	["Gầm một tiếng, đối thủ đang ra đòn cũng khựng lại.","36 sát thương."],
	["Lùi một bước, giăng mười hai sợi tơ cắt chéo sân.","36 sát thương, nạp 12 năng lượng."],
	["Nhảy cao bảy mét rồi bổ thẳng xuống.","44 sát thương, vỡ sân."]
]
# [contact_tick, total_ticks, cooldown_ticks, damage, poise]
const SPECS := {
	MOON:          [7, 22, 360, 14, 16],
	BLINK:         [8, 22, 450, 16, 18],
	STAR:          [11, 25, 540, 19, 26],
	AEGIS:         [5, 18, 600, 10, 20],
	FLURRY:        [6, 24, 420, 7, 7],
	UPPER:         [6, 19, 390, 15, 18],
	PIERCE:        [9, 24, 510, 22, 20],
	SLIP:          [4, 16, 660, 0, 0],
	RAIN:          [10, 25, 570, 23, 24],
	METEOR:        [12, 27, 660, 26, 32],
	CHRONO:        [7, 21, 720, 14, 20],
	DRAGON:        [8, 24, 630, 25, 24],
	FROST_NOVA:    [8, 23, 540, 22, 28],
	THUNDER_CAGE:  [7, 23, 600, 9, 8],
	FIRE_TORNADO:  [9, 25, 630, 29, 26],
	CONSTELLATION: [10, 26, 690, 24, 26],
	SKY_SOAR:      [6, 19, 480, 21, 22],
	DIM_SLASH:     [11, 26, 660, 31, 26],
	SINGULARITY:     [13, 27, 690, 28, 34],
	GATE_LANCES:     [9, 25, 630, 10, 9],
	WATER_VORTEX:    [8, 24, 570, 25, 26],
	SOLAR_NOVA:      [11, 27, 720, 34, 36],
	HEAVEN_SMITE:    [10, 26, 690, 32, 32],
	PHANTOM_BLOSSOM: [6, 26, 660, 7, 6],
	EARTH_QUAKE:     [10, 26, 630, 30, 38],
	WIND_TEMPEST:    [7, 25, 600, 10, 9],
	NATURE_BLOOM:    [9, 25, 660, 26, 24],
	DUAL_ECLIPSE:    [12, 28, 750, 38, 36],
	GATLING_RUSH:    [4, 26, 480, 6, 5],
	HAKI_CONQUEROR:  [11, 27, 570, 36, 46],
	STRING_TEMPEST:  [6, 24, 510, 9, 8],
	KING_SLAM:       [15, 29, 630, 44, 48]
}
const ACTIONS := {
	MOON:            "tech_moon",
	BLINK:           "tech_blink",
	STAR:            "tech_star",
	AEGIS:           "tech_aegis",
	FLURRY:          "tech_flurry",
	UPPER:           "tech_upper",
	PIERCE:          "tech_pierce",
	SLIP:            "tech_slip",
	RAIN:            "tech_rain",
	METEOR:          "tech_meteor",
	CHRONO:          "tech_chrono",
	DRAGON:          "tech_dragon",
	FROST_NOVA:      "tech_frost",
	THUNDER_CAGE:    "tech_thunder",
	FIRE_TORNADO:    "tech_inferno",
	CONSTELLATION:   "tech_constellation",
	SKY_SOAR:        "tech_soar",
	DIM_SLASH:       "tech_dimslash",
	SINGULARITY:     "tech_blackhole",
	GATE_LANCES:     "tech_gatelances",
	WATER_VORTEX:    "tech_water",
	SOLAR_NOVA:      "tech_nova",
	HEAVEN_SMITE:    "tech_smite",
	PHANTOM_BLOSSOM: "tech_blossom",
	EARTH_QUAKE:     "tech_earth",
	WIND_TEMPEST:    "tech_wind",
	NATURE_BLOOM:    "tech_nature",
	DUAL_ECLIPSE:    "tech_dual",
	GATLING_RUSH:    "tech_gatling",
	HAKI_CONQUEROR:  "tech_haki",
	STRING_TEMPEST:  "tech_strings",
	KING_SLAM:       "tech_kingslam"
}

var slots := [1,2,3,4]
var cd := [0,0,0,0]
var cd_max := [360,450,540,600]
var active_slot := -1
var active_id := 0

# Live 3D VFX / simulation state read by Omens & Vessel:
var proj_ticks := 0
var proj_max := 25
var proj_pos := Vector3.ZERO
var proj_dir := Vector3.FORWARD
var proj_hit := false
var proj_dragon := false

var star_ticks := 0
var star_max := 26
var star_pos := Vector3.ZERO

var aegis_ticks := 0
var aegis_max := 240

var ghost_ticks := 0
var ghost_from := Vector3.ZERO
var ghost_to := Vector3.ZERO

var rain_ticks := 0
var rain_max := 26
var rain_from := Vector3.ZERO
var rain_pos := Vector3.ZERO

var meteor_ticks := 0
var meteor_max := 26
var meteor_pos := Vector3.ZERO

var chrono_ticks := 0
var chrono_max := 95
var chrono_pos := Vector3.ZERO

var frost_ticks := 0
var frost_max := 34
var frost_pos := Vector3.ZERO

var thunder_ticks := 0
var thunder_max := 42
var thunder_pos := Vector3.ZERO

var inferno_ticks := 0
var inferno_max := 36
var inferno_pos := Vector3.ZERO

var constel_ticks := 0
var constel_max := 48

var dim_ticks := 0
var dim_max := 36
var dim_pos := Vector3.ZERO

var blackhole_ticks := 0
var blackhole_max := 44
var blackhole_pos := Vector3.ZERO

var lances_ticks := 0
var lances_max := 36
var lances_from := Vector3.ZERO
var lances_pos := Vector3.ZERO

var flight_bolt_ticks := 0
var flight_bolt_from := Vector3.ZERO
var flight_bolt_to := Vector3.ZERO

var water_ticks := 0
var water_max := 42
var water_pos := Vector3.ZERO

var nova_ticks := 0
var nova_max := 40
var nova_pos := Vector3.ZERO

var smite_ticks := 0
var smite_max := 38
var smite_pos := Vector3.ZERO

var blossom_ticks := 0
var blossom_max := 38
var blossom_pos := Vector3.ZERO

var earth_ticks := 0
var earth_max := 44
var earth_pos := Vector3.ZERO

var wind_ticks := 0
var wind_max := 42
var wind_pos := Vector3.ZERO

var nature_ticks := 0
var nature_max := 48
var nature_pos := Vector3.ZERO

var dual_ticks := 0
var dual_max := 46
var dual_pos := Vector3.ZERO

var gatling_ticks := 0
var gatling_max := 36
var gatling_pos := Vector3.ZERO

var haki_ticks := 0
var haki_max := 48
var haki_pos := Vector3.ZERO

var strings_ticks := 0
var strings_max := 40
var strings_pos := Vector3.ZERO

var kingslam_ticks := 0
var kingslam_max := 46
var kingslam_pos := Vector3.ZERO

static func valid_deck(arr) -> bool:
	if typeof(arr)!=TYPE_ARRAY or arr.size()!=4: return false
	var seen := {}
	for v in arr:
		if typeof(v)!=TYPE_INT or v<1 or v>COUNT or seen.has(v): return false
		seen[v] = true
	return true

static func is_tech_action(act:String) -> bool:
	return act.begins_with("tech_")

static func timing_for(act:String) -> Array:
	for id in ACTIONS:
		if ACTIONS[id]==act:
			var s:Array = SPECS[id]
			return [s[0],s[1]]
	return [6,20]

func equip(deck:Array):
	if valid_deck(deck):
		slots = deck.duplicate()
	else:
		slots = DEFAULT_DECK.duplicate()
	cd = [0,0,0,0]
	for i in 4: cd_max[i] = SPECS[slots[i]][2]
	clear_runtime()

func swap_slot(slot_idx:int,skill_id:int):
	if slot_idx<0 or slot_idx>=4 or skill_id<1 or skill_id>COUNT: return
	var existing := slots.find(skill_id)
	if existing>=0 and existing!=slot_idx:
		slots[existing] = slots[slot_idx]
		var tmp_cd:int = cd[existing]
		cd[existing] = cd[slot_idx]
		cd[slot_idx] = tmp_cd
	slots[slot_idx] = skill_id
	for i in 4: cd_max[i] = maxi(1,SPECS[slots[i]][2])

func clear_runtime():
	active_slot = -1
	active_id = 0
	proj_ticks = 0
	proj_hit = false
	proj_dragon = false
	star_ticks = 0
	aegis_ticks = 0
	ghost_ticks = 0
	rain_ticks = 0
	meteor_ticks = 0
	chrono_ticks = 0
	frost_ticks = 0
	thunder_ticks = 0
	inferno_ticks = 0
	constel_ticks = 0
	dim_ticks = 0
	blackhole_ticks = 0
	lances_ticks = 0
	flight_bolt_ticks = 0
	water_ticks = 0
	nova_ticks = 0
	smite_ticks = 0
	blossom_ticks = 0
	earth_ticks = 0
	wind_ticks = 0
	nature_ticks = 0
	dual_ticks = 0

func cooldown_ratio(slot_idx:int) -> float:
	var m:int = maxi(1,cd_max[slot_idx])
	return clampf(float(cd[slot_idx])/float(m),0.0,1.0)

func tick(d):
	for i in 4:
		if cd[i]>0: cd[i] -= 1
	if aegis_ticks>0: aegis_ticks -= 1
	if ghost_ticks>0: ghost_ticks -= 1
	if star_ticks>0: star_ticks -= 1
	if rain_ticks>0: rain_ticks -= 1
	if meteor_ticks>0: meteor_ticks -= 1
	if frost_ticks>0: frost_ticks -= 1
	if thunder_ticks>0:
		thunder_ticks -= 1
		thunder_pos = d.boss
	if inferno_ticks>0: inferno_ticks -= 1
	if constel_ticks>0: constel_ticks -= 1
	if dim_ticks>0: dim_ticks -= 1
	if blackhole_ticks>0:
		blackhole_ticks -= 1
		blackhole_pos = d.boss
	if lances_ticks>0: lances_ticks -= 1
	if water_ticks>0:
		water_ticks -= 1
		water_pos = d.boss
	if nova_ticks>0: nova_ticks -= 1
	if smite_ticks>0: smite_ticks -= 1
	if blossom_ticks>0:
		blossom_ticks -= 1
		blossom_pos = d.boss
	if earth_ticks>0: earth_ticks -= 1
	if wind_ticks>0:
		wind_ticks -= 1
		wind_pos = d.boss
	if nature_ticks>0: nature_ticks -= 1
	if dual_ticks>0:
		dual_ticks -= 1
		dual_pos = d.boss
	if gatling_ticks>0:
		gatling_ticks -= 1
		gatling_pos = d.boss
	if haki_ticks>0: haki_ticks -= 1
	if strings_ticks>0:
		strings_ticks -= 1
		strings_pos = d.boss
	if kingslam_ticks>0: kingslam_ticks -= 1
	if flight_bolt_ticks>0:
		flight_bolt_ticks -= 1
		flight_bolt_to = d.boss+Vector3.UP*1.05
		if flight_bolt_ticks==4 and d.state!="shift" and d.outcome=="":
			if d.ground(d.hero).distance_to(d.boss)<=11.5:
				d.damage_boss(4,4)
	if chrono_ticks>0:
		chrono_ticks -= 1
		chrono_pos = d.boss
	if proj_ticks>0:
		proj_ticks -= 1
		var spd := 0.64 if proj_dragon else 0.58
		proj_pos += proj_dir*spd
		if not proj_hit and d.state!="shift" and d.outcome=="":
			var hit_r := 1.48 if proj_dragon else 1.22
			var gap:float = Vector2(proj_pos.x-d.boss.x,proj_pos.z-d.boss.z).length()
			if gap<=hit_r+d.BOSS_RADIUS:
				proj_hit = true
				var p_id := DRAGON if proj_dragon else MOON
				d.energy = mini(100,d.energy+(10 if proj_dragon else 8))
				d.effect("tech_dragon_hit" if proj_dragon else "tech_burst",d.boss,NAMES[p_id],proj_dir)
				d.damage_boss(SPECS[p_id][3],SPECS[p_id][4])

func spawn_flight_bolt(d):
	flight_bolt_from = d.hero+Vector3.UP*1.05
	flight_bolt_to = d.boss+Vector3.UP*1.05
	flight_bolt_ticks = 11

func absorb_damage(d,damage:int) -> int:
	if aegis_ticks<=0 or damage<=0: return damage
	aegis_ticks = 0
	d.energy = mini(100,d.energy+12)
	d.effect("parry",d.hero,"Khiên nắng")
	return maxi(1,int(floor(float(damage)*0.5)))

func try_cast(d,slot_idx:int,_axis:Vector3) -> bool:
	if slot_idx<0 or slot_idx>=4: return false
	var id:int = slots[slot_idx]
	if d.state=="shift":
		d.effect("hint",d.hero,"Chờ chuyển pha")
		return false
	if cd[slot_idx]>0:
		d.effect("hint",d.hero,"%s còn %.1f giây"%[NAMES[id],float(cd[slot_idx])/60.0])
		return false
	if d.hero.y>0.05 and id in [UPPER,AEGIS,PIERCE]:
		d.effect("hint",d.hero,"Cần đứng trên mặt đất")
		return false
	var scaled_cd := maxi(60,roundi(float(SPECS[id][2])*HeroSpec.cd_mult(d.hero_id)))
	cd_max[slot_idx] = scaled_cd
	cd[slot_idx] = scaled_cd
	active_slot = slot_idx
	active_id = id
	var act:String = ACTIONS[id]
	d.start(act)
	d.facing = d.toward()
	match id:
		BLINK:
			d.invul = maxi(d.invul,11)
			ghost_from = d.hero
			var dir:Vector3 = d.toward()
			var side := Vector3(-dir.z,0,dir.x)
			var dest:Vector3 = d.boss+dir*1.65+side*0.55
			if dest.length()>d.radius-0.65:
				dest = d.boss-dir*1.75
			if d.furnace and d.furnace.burning>0 and d.furnace.hot(dest,d.HERO_RADIUS):
				dest = d.boss-dir*1.75
			d.hero = Vector3(dest.x,0.0,dest.z)
			d.vy = 0.0
			d.facing = d.toward()
			ghost_to = d.hero
			ghost_ticks = 18
		STAR:
			star_pos = d.boss
			star_max = 26
			star_ticks = 26
		UPPER:
			d.skills.jump(d.ground(d.hero))
			d.vy = 9.6
			d.effect("jump",d.hero)
		SLIP:
			d.invul = maxi(d.invul,14)
			ghost_from = d.hero
			d.dash_cd = 0
			d.parry_cd = 0
			d.energy = mini(100,d.energy+28)
		RAIN:
			rain_from = d.hero
			rain_pos = d.boss
			rain_max = 26
			rain_ticks = 26
		METEOR:
			d.invul = maxi(d.invul,13)
			if d.hero.y<=0.05: d.vy = 6.2
			meteor_pos = d.boss
			meteor_max = 26
			meteor_ticks = 26
		CHRONO:
			chrono_pos = d.boss
			chrono_max = 95
			chrono_ticks = 95
		FROST_NOVA:
			frost_pos = d.boss
			frost_max = 34
			frost_ticks = 34
		THUNDER_CAGE:
			thunder_pos = d.boss
			thunder_max = 42
			thunder_ticks = 42
		FIRE_TORNADO:
			inferno_pos = d.boss
			inferno_max = 36
			inferno_ticks = 36
		CONSTELLATION:
			constel_max = 48
			constel_ticks = 48
		SKY_SOAR:
			d.invul = maxi(d.invul,14)
			d.flight_used = true
			d.flight_max = 210
			d.flight_ticks = 210
			d.vy = 0.0
			d.air_count = 0
			d.hero.y = maxf(d.hero.y,1.86)
			rain_from = d.hero
			rain_pos = d.boss
			rain_max = 24
			rain_ticks = 24
		DIM_SLASH:
			# Wave-8B: Blink cleanly behind Boss (Vergil / Acheron sheath-cut setup!)
			d.invul = maxi(d.invul,16)
			ghost_from = d.hero
			var d_dir:Vector3 = d.toward()
			var d_dst:Vector3 = d.boss + d_dir * 2.10
			if d_dst.length() > d.radius - 0.85 or (d.furnace and d.furnace.burning > 0 and d.furnace.hot(d_dst,d.HERO_RADIUS)):
				d_dst = d.boss - d_dir * 1.95
			d.hero = Vector3(d_dst.x,0.0,d_dst.z)
			d.vy = 0.0
			d.facing = d.toward()
			ghost_to = d.hero
			ghost_ticks = 18
			dim_pos = d.boss
			dim_max = 36
			dim_ticks = 36
		SINGULARITY:
			blackhole_pos = d.boss
			blackhole_max = 44
			blackhole_ticks = 44
		GATE_LANCES:
			lances_from = d.hero
			lances_pos = d.boss
			lances_max = 36
			lances_ticks = 36
		WATER_VORTEX:
			water_pos = d.boss
			water_max = 42
			water_ticks = 42
		SOLAR_NOVA:
			d.invul = maxi(d.invul,12)
			nova_pos = d.boss
			nova_max = 40
			nova_ticks = 40
		HEAVEN_SMITE:
			smite_pos = d.boss
			smite_max = 38
			smite_ticks = 38
		PHANTOM_BLOSSOM:
			d.invul = maxi(d.invul,16)
			ghost_from = d.hero
			ghost_ticks = 18
			blossom_pos = d.boss
			blossom_max = 38
			blossom_ticks = 38
		EARTH_QUAKE:
			earth_pos = d.boss
			earth_max = 44
			earth_ticks = 44
		WIND_TEMPEST:
			wind_pos = d.boss
			wind_max = 42
			wind_ticks = 42
		NATURE_BLOOM:
			nature_pos = d.boss
			nature_max = 48
			nature_ticks = 48
		DUAL_ECLIPSE:
			d.invul = maxi(d.invul,14)
			dual_pos = d.boss
			dual_max = 46
			dual_ticks = 46
		GATLING_RUSH:
			d.invul = maxi(d.invul,20)
			ghost_from = d.hero
			ghost_ticks = 24
			# Supersonic Soru blink straight into melee barrage range!
			var g_dir:Vector3 = d.toward()
			var g_dst:Vector3 = d.boss-g_dir*1.75
			if g_dst.length()>d.radius-0.8: g_dst = g_dst.normalized()*(d.radius-0.8)
			d.hero = Vector3(g_dst.x,0.0,g_dst.z)
			d.vy = 0.0
			d.facing = d.toward()
			gatling_pos = d.boss
			gatling_max = 36
			gatling_ticks = 36
		HAKI_CONQUEROR:
			d.invul = maxi(d.invul,16)
			haki_pos = d.hero.lerp(d.boss,0.45)
			haki_max = 48
			haki_ticks = 48
		STRING_TEMPEST:
			# Wave-8B: Tactical backstep creating mid-range tether web spacing (distinct from close-range Gatling!)
			d.invul = maxi(d.invul,14)
			ghost_from = d.hero
			var s_back:Vector3 = d.ground(d.hero) - d.toward() * 2.4
			if s_back.length() > d.radius - 0.9:
				s_back = s_back.normalized() * (d.radius - 0.9)
			if not (d.furnace and d.furnace.burning > 0 and d.furnace.hot(s_back,d.HERO_RADIUS)):
				d.hero = Vector3(s_back.x,0.0,s_back.z)
			d.facing = d.toward()
			ghost_to = d.hero
			ghost_ticks = 16
			strings_pos = d.boss
			strings_max = 40
			strings_ticks = 40
		KING_SLAM:
			d.invul = maxi(d.invul,22)
			ghost_from = d.hero
			ghost_ticks = 22
			d.vy = 14.2
			kingslam_pos = d.boss
			kingslam_max = 46
			kingslam_ticks = 46
	d.effect("tech_cast",d.hero,NAMES[id],d.facing)
	return true

func advance(d):
	var id := active_id
	if id<=0 or not SPECS.has(id):
		d.start("idle")
		return
	var spec:Array = SPECS[id]
	var hit_tick:int = spec[0]
	var end_tick:int = spec[1]
	match id:
		MOON, DRAGON:
			if d.age==hit_tick:
				var is_drg:bool = id==DRAGON
				proj_dragon = is_drg
				proj_dir = d.toward()
				proj_pos = d.ground(d.hero)+proj_dir*0.95
				proj_max = 26
				proj_ticks = 26
				proj_hit = false
				d.effect("slash",d.hero,"",proj_dir)
				var close_r := 2.55 if is_drg else 2.35
				if d.ground(d.hero).distance_to(d.boss)<=close_r+d.BOSS_RADIUS:
					proj_hit = true
					d.energy = mini(100,d.energy+(10 if is_drg else 8))
					d.effect("tech_dragon_hit" if is_drg else "tech_burst",d.boss,NAMES[id],proj_dir)
					d.damage_boss(spec[3],spec[4])
		BLINK:
			if d.age==hit_tick:
				d.facing = d.toward()
				d.effect("tech_scissors",d.boss,NAMES[BLINK],d.facing)
				if d.ground(d.hero).distance_to(d.boss)<=3.2+d.BOSS_RADIUS:
					d.energy = mini(100,d.energy+6)
					d.damage_boss(spec[3],spec[4])
		STAR:
			if d.age==hit_tick:
				d.effect("tech_star",star_pos,NAMES[STAR],d.facing)
				if star_pos.distance_to(d.boss)<=3.1+d.BOSS_RADIUS:
					d.energy = mini(100,d.energy+7)
					d.damage_boss(spec[3],spec[4])
		AEGIS:
			if d.age==hit_tick:
				aegis_ticks = aegis_max
				var healed:int = mini(d.MAX_HP-d.hp,10)
				if healed>0:
					d.hp += healed
					d.effect("heal",d.hero,"+"+str(healed))
				d.effect("tech_aegis",d.hero,NAMES[AEGIS],d.facing)
				if d.ground(d.hero).distance_to(d.boss)<=3.55+d.BOSS_RADIUS:
					d.damage_boss(spec[3],spec[4])
		FLURRY:
			d.hero += d.toward()*minf(0.06,maxf(0.0,d.ground(d.hero).distance_to(d.boss)-1.65))
			if d.age in [6,12,18]:
				var fin:bool = d.age==18
				d.effect("tech_flurry",d.hero,"",d.facing)
				if d.ground(d.hero).distance_to(d.boss)<=3.25+d.BOSS_RADIUS:
					if fin: d.energy = mini(100,d.energy+6)
					d.damage_boss(9 if fin else 6,8 if fin else 7)
		UPPER:
			if d.age<=hit_tick:
				d.hero += d.toward()*minf(0.11,maxf(0.0,d.ground(d.hero).distance_to(d.boss)-1.55))
			if d.age==hit_tick:
				d.effect("tech_upper",d.hero,NAMES[UPPER],d.facing)
				if d.ground(d.hero).distance_to(d.boss)<=3.05+d.BOSS_RADIUS:
					d.energy = mini(100,d.energy+6)
					d.damage_boss(spec[3],spec[4])
		PIERCE:
			if d.age<=hit_tick:
				var step_w:float = smoothstep(0.0,float(hit_tick),float(d.age))-smoothstep(0.0,float(hit_tick),float(d.age-1))
				d.hero += d.facing*minf(3.8*step_w,maxf(0.0,d.ground(d.hero).distance_to(d.boss)-1.52))
			if d.age==hit_tick:
				d.effect("tech_pierce",d.boss,NAMES[PIERCE],d.facing)
				if d.ground(d.hero).distance_to(d.boss)<=3.35+d.BOSS_RADIUS:
					var bonus:int = 28 if (d.phase==2 or d.state=="break") else spec[3]
					d.energy = mini(100,d.energy+7)
					d.damage_boss(bonus,spec[4])
		SLIP:
			if d.age<=10:
				d.hero -= d.facing*0.22
				ghost_to = d.hero
				ghost_ticks = 14
			if d.age==hit_tick:
				d.effect("tech_slip",d.hero,"+28 năng lượng",-d.facing)
		RAIN:
			rain_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+7)
				d.effect("tech_rain",rain_pos,NAMES[RAIN],d.facing)
				d.damage_boss(spec[3],spec[4])
		METEOR:
			meteor_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+8)
				d.effect("tech_meteor",meteor_pos,NAMES[METEOR],d.facing)
				if meteor_pos.distance_to(d.boss)<=3.8+d.BOSS_RADIUS:
					d.damage_boss(spec[3],spec[4])
		CHRONO:
			chrono_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+6)
				if d.state=="wind":
					d.left += 30
					d.duration += 30
				d.effect("tech_chrono",d.boss,"Đứng lại",d.facing)
				d.damage_boss(spec[3],spec[4])
		FROST_NOVA:
			frost_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+7)
				if d.state=="wind":
					d.left += 18
					d.duration += 18
				d.effect("tech_frost",frost_pos,NAMES[FROST_NOVA],d.facing)
				d.damage_boss(spec[3],spec[4])
		THUNDER_CAGE:
			thunder_pos = d.boss
			if d.age in [7,12,17]:
				if d.age==17: d.energy = mini(100,d.energy+9)
				d.effect("tech_thunder",thunder_pos,NAMES[THUNDER_CAGE] if d.age==7 else "",d.facing)
				d.damage_boss(spec[3],spec[4])
		FIRE_TORNADO:
			inferno_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+8)
				d.effect("tech_inferno",inferno_pos,NAMES[FIRE_TORNADO],d.facing)
				d.damage_boss(spec[3],spec[4])
		CONSTELLATION:
			if d.age==hit_tick:
				var heal_c:int = mini(d.MAX_HP-d.hp,8)
				if heal_c>0:
					d.hp += heal_c
					d.effect("heal",d.hero,"+"+str(heal_c))
				d.energy = mini(100,d.energy+14)
				d.effect("tech_constellation",d.boss,NAMES[CONSTELLATION],d.facing)
				d.damage_boss(spec[3],spec[4])
		SKY_SOAR:
			rain_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+10)
				d.effect("tech_soar",d.boss,"",d.facing)
				d.damage_boss(spec[3],spec[4])
		DIM_SLASH:
			dim_pos = d.boss
			if d.age==hit_tick:
				var exec_dmg:int = 38 if (d.phase==2 or d.state=="break") else spec[3]
				d.energy = mini(100,d.energy+9)
				d.effect("tech_dimslash",dim_pos,NAMES[DIM_SLASH],d.facing)
				d.damage_boss(exec_dmg,spec[4])
		SINGULARITY:
			blackhole_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+10)
				if d.state=="wind":
					d.left += 22
					d.duration += 22
				d.effect("tech_blackhole",blackhole_pos,NAMES[SINGULARITY],d.facing)
				d.damage_boss(spec[3],spec[4])
		GATE_LANCES:
			lances_pos = d.boss
			if d.age in [9,14,19]:
				if d.age==19: d.energy = mini(100,d.energy+12)
				d.effect("tech_gatelances",lances_pos,NAMES[GATE_LANCES] if d.age==9 else "",d.facing)
				d.damage_boss(spec[3],spec[4])
		WATER_VORTEX:
			water_pos = d.boss
			if d.age==hit_tick:
				var hw:int = mini(d.MAX_HP-d.hp,8)
				if hw>0:
					d.hp += hw
					d.effect("heal",d.hero,"+"+str(hw))
				if d.state=="wind":
					d.left += 21
					d.duration += 21
				# Wave-8B: Hydro-Vortex pulls distant Boss inward by 1.6m for tighter follow-up combos!
				var w_gap:float = d.ground(d.hero).distance_to(d.boss)
				if w_gap > 2.4:
					var pull_dir:Vector3 = (d.ground(d.hero) - d.boss).normalized()
					var pulled:Vector3 = d.boss + pull_dir * minf(1.6,w_gap - 2.0)
					d.boss = pulled.limit_length(maxf(4.0,d.radius - 1.15))
				d.energy = mini(100,d.energy+9)
				d.effect("tech_water",water_pos,NAMES[WATER_VORTEX],d.facing)
				d.damage_boss(spec[3],spec[4])
		SOLAR_NOVA:
			nova_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+11)
				d.effect("tech_nova",nova_pos,NAMES[SOLAR_NOVA],d.facing)
				d.damage_boss(spec[3],spec[4])
		HEAVEN_SMITE:
			smite_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+12)
				d.effect("tech_smite",smite_pos,NAMES[HEAVEN_SMITE],d.facing)
				d.damage_boss(spec[3],spec[4])
		PHANTOM_BLOSSOM:
			blossom_pos = d.boss
			if d.age in [6,10,14,18,22]:
				if d.age==22: d.energy = mini(100,d.energy+11)
				d.effect("tech_blossom",blossom_pos,NAMES[PHANTOM_BLOSSOM] if d.age==6 else "",d.facing)
				d.damage_boss(spec[3],spec[4])
		EARTH_QUAKE:
			earth_pos = d.boss
			if d.age==hit_tick:
				d.energy = mini(100,d.energy+10)
				d.effect("tech_earth",earth_pos,NAMES[EARTH_QUAKE],d.facing)
				d.damage_boss(spec[3],spec[4])
		WIND_TEMPEST:
			wind_pos = d.boss
			if d.age in [7,13,19]:
				if d.age==19: d.energy = mini(100,d.energy+11)
				d.effect("tech_wind",wind_pos,NAMES[WIND_TEMPEST] if d.age==7 else "",d.facing)
				d.damage_boss(spec[3],spec[4])
		NATURE_BLOOM:
			nature_pos = d.boss
			if d.age==hit_tick:
				var hn:int = mini(d.MAX_HP-d.hp,14)
				if hn>0:
					d.hp += hn
					d.effect("heal",d.hero,"+"+str(hn))
				d.energy = mini(100,d.energy+12)
				d.effect("tech_nature",nature_pos,NAMES[NATURE_BLOOM],d.facing)
				d.damage_boss(spec[3],spec[4])
		DUAL_ECLIPSE:
			dual_pos = d.boss
			if d.age==hit_tick:
				if d.state=="wind":
					d.left += 24
					d.duration += 24
				d.energy = mini(100,d.energy+14)
				d.effect("tech_dual",dual_pos,NAMES[DUAL_ECLIPSE],d.facing)
				d.damage_boss(spec[3],spec[4])
		GATLING_RUSH:
			gatling_pos = d.boss
			# Rapid 7-hit Luffy-Gatling / Omnislash supersonic warp around the Boss!
			if d.age in [4,7,10,13,16,19,22]:
				var idx_g := int((d.age-4)/3)
				var ang_g := float(idx_g)*1.95
				var orb := Vector3(cos(ang_g)*1.95,0.22*(idx_g%2),sin(ang_g)*1.95)
				var nxt:Vector3 = d.boss+orb
				if Vector2(nxt.x,nxt.z).length()>d.radius-0.7:
					nxt = d.boss-d.toward()*1.85
				ghost_from = d.hero
				ghost_ticks = 14
				d.hero = Vector3(nxt.x,orb.y,nxt.z)
				d.facing = d.toward()
				if d.age==22: d.energy = mini(100,d.energy+15)
				d.effect("tech_gatling",d.boss,NAMES[GATLING_RUSH] if d.age==4 else "",d.facing)
				d.damage_boss(spec[3],spec[4])
		HAKI_CONQUEROR:
			haki_pos = d.hero.lerp(d.boss,0.45)
			if d.age==hit_tick:
				if d.state=="wind":
					d.left += 34
					d.duration += 34
				# Wave-8B: Conqueror's Haki shockwave blasts Boss backward 3.0m!
				var kb_dir:Vector3 = (d.boss - d.ground(d.hero))
				kb_dir.y = 0.0
				if kb_dir.length_squared() < 0.01: kb_dir = d.facing
				else: kb_dir = kb_dir.normalized()
				var pushed:Vector3 = d.boss + kb_dir * 3.0
				d.boss = pushed.limit_length(maxf(4.0,d.radius - 1.2))
				d.energy = mini(100,d.energy+14)
				d.effect("tech_haki",haki_pos,NAMES[HAKI_CONQUEROR],d.facing)
				d.effect("haki_clash",haki_pos,"",d.facing)
				d.damage_boss(spec[3],spec[4])
		STRING_TEMPEST:
			strings_pos = d.boss
			if d.age in [6,10,14,18]:
				if d.age==18: d.energy = mini(100,d.energy+12)
				d.effect("tech_strings",strings_pos,NAMES[STRING_TEMPEST] if d.age==6 else "",d.facing)
				d.damage_boss(spec[3],spec[4])
		KING_SLAM:
			kingslam_pos = d.boss
			if d.age<hit_tick:
				# High-altitude vault then supersonic dive straight onto Boss!
				var u_k := float(d.age)/float(hit_tick)
				var p_h:Vector3 = d.ground(d.hero).lerp(d.boss-d.toward()*1.65,0.18 if u_k<0.55 else 0.42)
				d.hero = Vector3(p_h.x,sin(u_k*PI)*6.6,p_h.z)
				d.vy = 0.0
				d.facing = d.toward()
			elif d.age==hit_tick:
				d.hero.y = 0.0
				d.vy = 0.0
				d.energy = mini(100,d.energy+16)
				d.effect("tech_kingslam",d.boss,NAMES[KING_SLAM],d.facing)
				d.effect("haki_clash",d.boss,"",d.facing)
				d.damage_boss(spec[3],spec[4])
	if d.age>=end_tick:
		active_slot = -1
		active_id = 0
		d.start("idle")
