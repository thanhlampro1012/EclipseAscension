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
	"Nguyệt Trảm",
	"Ảnh Kích",
	"Thiên Ấn",
	"Nhật Giáp",
	"Liên Vũ",
	"Phá Không",
	"Huyết Nhật",
	"Tinh Lưu",
	"Vạn Kiếm",
	"Thiên Thạch",
	"Thời Không",
	"Long Hồn",
	"Băng Hà",
	"Lôi Ngục",
	"Viêm Quyển",
	"Tinh Đồ",
	"Ngự Không",
	"Hư Không",
	"Hố Đen",
	"Thiên Phạt",
	"Thủy Long Toàn",
	"Nhật Thực Bạo Phá",
	"Cửu Thiên Thần Lôi",
	"Ảnh Nguyệt Liên Trảm",
	"Địa Chấn Nham Thạch",
	"Cuồng Phong Liệt Nhận",
	"Huyền Mộc Hoa Vũ",
	"Băng Hỏa Lưỡng Nghi",
	"Liên Hoàn Bộc Phá",
	"Bá Vương Chấn Thiên",
	"Thiên Tuyến Đoạn Không",
	"Đại Địa Phá Toái"
]
# Wave-8B: Tactical Role tags (33 entries, index 0 = empty) for LoL-style Deck Picker readability!
const ROLES := [
	"",
	"TẦM XA",      # 1 MOON
	"ÁP SÁT",      # 2 BLINK
	"PHÁ THẾ",     # 3 STAR
	"HỒI/KHIÊN",   # 4 AEGIS
	"LIÊN HOÀN",   # 5 FLURRY
	"KHÔNG CHIẾN", # 6 UPPER
	"KẾT LIỄU",    # 7 PIERCE
	"NẠP Q",       # 8 SLIP
	"TẦM XA",      # 9 RAIN
	"PHÁ THẾ",     # 10 METEOR
	"KHỐNG CHẾ",   # 11 CHRONO
	"TẦM XA",      # 12 DRAGON
	"KHỐNG CHẾ",   # 13 FROST_NOVA
	"KHỐNG CHẾ",   # 14 THUNDER_CAGE
	"BÙNG NỔ",     # 15 FIRE_TORNADO
	"HỒI/NẠP Q",   # 16 CONSTELLATION
	"KHÔNG CHIẾN", # 17 SKY_SOAR
	"KẾT LIỄU",    # 18 DIM_SLASH (blink behind + shatter!)
	"KHỐNG CHẾ",   # 19 SINGULARITY
	"TẦM XA",      # 20 GATE_LANCES
	"HỒI/GOM",     # 21 WATER_VORTEX (pull boss inward + heal!)
	"BÙNG NỔ",     # 22 SOLAR_NOVA
	"PHÁ THẾ",     # 23 HEAVEN_SMITE
	"LIÊN HOÀN",   # 24 PHANTOM_BLOSSOM
	"PHÁ THẾ",     # 25 EARTH_QUAKE
	"LIÊN HOÀN",   # 26 WIND_TEMPEST
	"HỒI/KHIÊN",   # 27 NATURE_BLOOM
	"BÙNG NỔ",     # 28 DUAL_ECLIPSE
	"ÁP SÁT",      # 29 GATLING_RUSH
	"PHÁ ĐÒN",     # 30 HAKI_CONQUEROR (knockback + delay wind!)
	"TẠO KHOẢNG",  # 31 STRING_TEMPEST (backstep evade + mid-range web!)
	"KẾT LIỄU"     # 32 KING_SLAM
]
const TAGS := [
	"",
	"Sóng kiếm tầm xa",
	"Biến ảnh cắt chéo",
	"Trụ sao giáng trần",
	"Khiên nhật · Hồi HP",
	"Xoáy kiếm 3 nhát",
	"Thăng thiên nối không",
	"Đâm xuyên phá thế",
	"Lùi sao · Nạp Q",
	"Mưa 9 kiếm 3D",
	"Thiên thạch nứt sàn",
	"Vòm ngưng đọng Boss",
	"Song long xuyên sân",
	"Bạo băng 16 gai 3D",
	"Lồng sét 3 nhịp giật",
	"Bão lửa xoắn ốc 3D",
	"Cánh sao triệu hồi",
	"✦ Bay lượn 3,5s · Vũ tiễn",
	"Toái kính 7 vết cắt 3D",
	"Kỳ điểm hút & làm chậm",
	"Cổng vàng 6 thần thương",
	"Vòm thủy xoáy · Hồi HP",
	"Siêu tân tinh bạo hỏa",
	"Thiên trụ thánh lôi 14m",
	"5 nhát ảo ảnh liên hoàn",
	"Thổ · 10 trụ đá nứt sàn",
	"Phong · Lốc ngọc 6 lưỡi gió",
	"Mộc · Thần thụ hồi +14 HP",
	"Song hệ Băng + Hỏa cực đại",
	"7 nhát siêu tốc · 5 phân thân",
	"Bá Vương Sắc Đỏ-Đen · Vỡ sàn",
	"12 sợi tơ cắt xé không gian",
	"Nhảy 7m bổ thiên thạch phá sân"
]
const DESC := [
	["Chưa gắn chiêu thức.",""],
	["Chém vầng trăng khuyết bay xuyên sân (14 m),","gây 14 sát thương, 16 phá thế và nạp 8% Q."],
	["Biến ảnh vô hình ra sườn/sau lưng mục tiêu,","cắt chữ X gây 16 sát thương và 18 phá thế."],
	["Triệu hồi cột sáng thiên văn giáng xuống Boss,","gây 19 sát thương diện rộng và 26 phá thế."],
	["Tạo 3 khiên sao xoay 4 giây (giảm 50% đòn kế),","hồi ngay 10 HP và chấn xung quanh (20 phá thế)."],
	["Xoáy thân 360° chém 3 nhịp liên hoàn,","tổng 21 sát thương và 22 phá thế cận chiến."],
	["Chém rồng vút lên không trung (15 sát thương),","nối thẳng vào chuỗi chém trên không + bổ xuống."],
	["Lướt đâm mũi kiếm nhật thực 3,6 m (22 sát thương,","tăng lên 28 sát thương khi Boss Pha II / Vỡ giáp)."],
	["Lướt lùi bất tử 0,23 giây, xóa hồi Né & Phản,","đồng thời nạp tức thì +28% năng lượng Tận nhật."],
	["Dựng vòm 9 thanh kiếm ánh sáng 3D sau lưng,","phóng vút xuống mục tiêu gây 23 sát thương, 24 phá thế."],
	["Bật lên không trung giáng cầu thiên thạch 3D nổ tung","mặt đá vỡ 3D, gây 26 sát thương và 32 phá thế cực mạnh."],
	["Bung vòm cầu không-thời gian 3D quanh Boss, làm chậm","đòn Boss đang báo +0,5 giây và gây 14 sát thương, 20 thế."],
	["Chém phóng cặp rồng ánh sáng xoắn kép 3D bay xa 16 m,","nổ tung gây 25 sát thương, 24 phá thế và nạp +10% Q."],
	["Phát nổ 16 gai băng tinh thể 3D quanh mục tiêu,","gây 22 sát thương, 28 phá thế và đóng băng đà Boss +0,3s."],
	["Giăng lồng điện plasma 3D giật 3 nhịp liên hoàn (3×9),","tổng 27 sát thương, 24 phá thế và nạp +9% Q."],
	["Cuốn cột bão lửa xoắn ốc cao 6 m thiêu đốt mục tiêu,","gây 29 sát thương cực đại, 26 phá thế và nứt sàn lửa."],
	["Mở đôi cánh chòm sao 3D trên lưng, hồi ngay +8 HP,","nạp +14% Q và bắn chùm phán quyết 24 sát thương, 26 thế."],
	["Tung cánh ánh sao BAY LƯỢN TỰ DO 3,5 giây trên không,","phóng 6 lông vũ sao tự tìm mục tiêu (21 ST, 22 thế, +10% Q)."],
	["Ngưng đọng không gian, khắc 7 vết nứt hư không 3D rồi","bóp vỡ như gương (31 ST, tăng lên 38 ST khi Boss Pha II)."],
	["Triệu hồi Hố Đen Kỳ Điểm 3D xoắn đĩa bồi tụ hút mục tiêu,","nổ siêu tân tinh 28 sát thương, 34 phá thế & trễ Boss +0,37s."],
	["Khai mở 6 cổng hào quang vàng trên trời phóng 6 thần thương","liên hoàn (3×10 = 30 sát thương, 27 phá thế, nạp +12% Q)."],
	["Bung vòm cầu thủy long xoáy nước 3D hồi ngay +8 HP, làm chậm","đà Boss +0,35s và cuốn phăng 25 sát thương, 26 phá thế."],
	["Kích nổ siêu tân tinh 8 cánh hỏa diễm bạo phát khắp sân đấu,","gây 34 sát thương cực đại, 36 phá thế và nứt sàn dung nham."],
	["Triệu hồi cột thánh quang cửu thiên cao 14 m kèm 6 tia thiên lôi","đánh thẳng xuống mục tiêu (32 sát thương, 32 phá thế, +12% Q)."],
	["Biến hóa 4 tàn ảnh vây quanh Boss tung 5 nhát chém liên hoàn 360°","xé nát không gian (5×7 = 35 sát thương, 30 phá thế, +11% Q)."],
	["Nguyên tố Thổ: Đập nứt sàn đấu trồi lên 10 trụ đá nham thạch 3D","để lại hố vỡ vĩnh viễn, gây 30 sát thương, 38 phá thế cực nặng."],
	["Nguyên tố Phong: Cuốn lốc xoáy lục bảo 6,5 m kèm 6 lưỡi gió cắt","liên hoàn 3 nhịp (3×10 = 30 sát thương, 27 phá thế, +11% Q)."],
	["Nguyên tố Mộc: Nở rộ Thần Thụ Anh Đào tỏa mưa cánh hoa hồi ngay","+14 HP, nạp +12% Q và phóng tinh hoa 26 sát thương, 24 phá thế."],
	["Song hệ Băng–Hỏa: Triệu hồi Song Trụ Băng Tuyết & Liệt Hỏa va chạm","đóng băng đà Boss +0,4s, nứt sàn 3D và nổ 38 sát thương, 36 thế."],
	["Siêu tốc Gatling Shonen: Biến ảnh 5 phân thân đánh túi bụi 7 nhịp","liên hoàn quanh Boss (7×6 = 42 ST, 35 phá thế, nạp +15% Q)."],
	["Bá Vương Sắc: Bùng nổ vòm sét Đỏ-Đen bán kính 12 m chấn nát mặt sàn,","làm chậm đà Boss +0,5s, gây 36 sát thương và 46 phá thế cực mạnh."],
	["Thiên Tuyến: Giăng 12 sợi tơ năng lượng đỏ-vàng cắt chéo khắp bầu trời","4 nhịp liên hoàn (4×9 = 36 sát thương, 32 phá thế, nạp +12% Q)."],
	["Đại Địa Phá Toái: Vọt cao 7 m bật hào quang Bá Vương rồi lao bổ thiên","thạch phá tan mặt sân 3D (44 sát thương cực đại, 48 phá thế)."]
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
	d.effect("parry",d.hero,"Nhật giáp hộ thể")
	return maxi(1,int(floor(float(damage)*0.5)))

func try_cast(d,slot_idx:int,_axis:Vector3) -> bool:
	if slot_idx<0 or slot_idx>=4: return false
	var id:int = slots[slot_idx]
	if d.state=="shift":
		d.effect("hint",d.hero,"Chờ chuyển pha")
		return false
	if cd[slot_idx]>0:
		d.effect("hint",d.hero,"%s hồi %.1f s"%[NAMES[id],float(cd[slot_idx])/60.0])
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
				d.effect("tech_slip",d.hero,"Tinh lưu  +28% Q",-d.facing)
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
				d.effect("tech_chrono",d.boss,"Thời không ngưng trệ",d.facing)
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
				d.effect("tech_soar",d.boss,"Ngự Không Vũ",d.facing)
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
				d.effect("haki_clash",haki_pos,"BÁ VƯƠNG CHẤN THIÊN!",d.facing)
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
				d.effect("haki_clash",d.boss,"ĐẠI ĐỊA PHÁ TOÁI!",d.facing)
				d.damage_boss(spec[3],spec[4])
	if d.age>=end_tick:
		active_slot = -1
		active_id = 0
		d.start("idle")
