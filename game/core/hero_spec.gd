extends RefCounted

# Eight playable 3D Anime character archetypes (including 5 Winged Flying Heroes & 8 Unique Signature Ultimates).
enum {
	WARDEN,    # 0: Tinh Vệ — Star Warden (Silver Hair / Astral Cyan)
	RONIN,     # 1: Huyết Kiếm — Crimson Ronin (Obsidian-Crimson Hair / Blood-Gold Armor)
	VALKYRIE,  # 2: Thiên Vũ — Astral Valkyrie (✦ Hệ Bay Cánh Vàng / Golden Seraph)
	PHANTOM,   # 3: Ảnh Sát — Void Phantom (✦ Hệ Bay Hư Không / Violet Shadow)
	FROSTMOON, # 4: Băng Nguyệt — Frost-Moon Swordstress (✦ Hệ Bay Tuyết Nguyệt / Glacial Sapphire)
	SOVEREIGN, # 5: Viêm Vương — Blazing Sun Sovereign (Flame-Gold / Volcanic Obsidian-Gold)
	SERAPH,    # 6: Thiên Dực — Six-Winged Celestial Seraph (✦ Hệ Bay 6 Cánh Thiên Thần / Platinum-Azure)
	MONARCH    # 7: Ma Hoàng — Abyssal Demon Monarch (✦ Hệ Bay Hắc Dực / White-Crimson Eclipse)
}

const COUNT := 8
const NAMES := [
	"Tinh Vệ",
	"Huyết Kiếm",
	"Thiên Vũ",
	"Ảnh Sát",
	"Băng Nguyệt",
	"Viêm Vương",
	"Thiên Dực",
	"Ma Hoàng"
]
const TITLES := [
	"Tinh Vệ · Kẻ Đoạt Ấn",
	"Huyết Kiếm · Kiếm Khách Đỏ",
	"Thiên Vũ · Thánh Nữ Không Chiến ✦",
	"Ảnh Sát · Bóng Đêm Hư Không ✦",
	"Băng Nguyệt · Kiếm Tiên Tuyết Nguyệt ✦",
	"Viêm Vương · Chiến Thần Hỏa Lưu",
	"Thiên Dực · Đại Thiên Sứ 6 Cánh ✦",
	"Ma Hoàng · Hắc Dực Ma Đế ✦"
]
const PASSIVES := [
	"Phản đòn +6% Q · Dư Ảnh +15% sát thương",
	"+18% sát thương kiếm & kỹ năng · Hồi 2 HP cuối chuỗi",
	"✦ BAY LƯỢN [Space×2] · +14% tốc chạy · Không chiến +22%",
	"✦ BAY HƯ KHÔNG [Space×2] · Giảm 22% hồi 4 ô chiêu LMHT",
	"✦ BAY BĂNG HÀ [Space×2] · +22% ST Phản kích & Tuyệt kỹ",
	"+20% ST Đòn mạnh & Bổ xuống · Giảm 15% ST nhận vào",
	"✦ NGỰ KHÔNG 6 CÁNH [Space×2 · 3,7s] · Không kích bắn lông vũ sao",
	"✦ HẮC DỰC PHI HÀNH [Space×2 · 3,2s] · +24% ST trên không & Pha II"
]
const ULT_TITLES := [
	"TẬN NHẬT · ĐOẠT THIÊN",
	"HUYẾT NGUYỆT · NHẤT ĐAO ĐOẠN THẦN",
	"THIÊN VŨ · THÁNH THƯƠNG PHÁN QUYẾT",
	"VÔ TƯỞNG · HƯ KHÔNG TOÁI KÍNH",
	"TUYẾT NGUYỆT · VĨNH ĐÔNG LIÊN HOA",
	"VIÊM VƯƠNG · THÁI DƯƠNG PHƯỢNG HOÀNG",
	"THIÊN DỰC · CỬU THIÊN THÁNH QUANG",
	"MA HOÀNG · VẠN KIẾP HẮC NHẬT"
]

# [hair_tint, silk_tint, steel_tint, iris_color, trail_hex, portrait_hair_hex, portrait_coat_hex]
const STYLES := [
	[Vector3(1.0,1.0,1.0), Vector3(1.0,1.0,1.0), Vector3(1.0,1.0,1.0), Vector3(0.04,0.84,0.98), "3decff", "e2edff", "153b5c"],
	[Vector3(0.36,0.16,0.22), Vector3(1.75,0.28,0.36), Vector3(0.72,0.58,0.62), Vector3(0.98,0.22,0.28), "ff2456", "4a1b28", "5e1224"],
	[Vector3(1.22,0.98,0.56), Vector3(1.15,1.25,1.38), Vector3(1.26,1.18,0.98), Vector3(0.18,0.95,0.68), "ffd463", "ffe082", "2b4d6e"],
	[Vector3(0.86,0.72,1.18), Vector3(0.72,0.42,1.45), Vector3(0.78,0.72,1.08), Vector3(0.78,0.32,1.0), "c96bff", "cbb5ff", "2a164d"],
	[Vector3(0.88,1.08,1.36), Vector3(0.38,0.88,1.62), Vector3(0.56,1.34,1.68), Vector3(0.96,0.24,0.42), "52f6ff", "d8f2ff", "0e2f59"],
	[Vector3(1.52,0.72,0.24), Vector3(1.58,0.56,0.20), Vector3(1.32,0.95,0.48), Vector3(1.0,0.68,0.12), "ff7621", "ffb347", "4d1c0e"],
	[Vector3(1.25,1.22,1.02), Vector3(0.85,1.35,1.68), Vector3(1.35,1.26,0.92), Vector3(0.28,0.92,1.0), "7cf7ff", "fff4cc", "1a4c78"],
	[Vector3(1.28,1.18,1.26), Vector3(1.48,0.18,0.32), Vector3(0.45,0.38,0.52), Vector3(1.0,0.14,0.36), "ff1e56", "f2e6ee", "2e0a18"]
]

static func can_fly(id:int) -> bool:
	return id in [VALKYRIE,PHANTOM,FROSTMOON,SERAPH,MONARCH]

static func flight_ticks_for(id:int) -> int:
	if id==SERAPH: return 220
	if id==MONARCH: return 192
	return 156

static func speed_mult(id:int) -> float:
	if id==SERAPH: return 1.16
	if id==VALKYRIE: return 1.14
	if id in [PHANTOM,FROSTMOON,MONARCH]: return 1.08
	return 1.0

static func damage_mult(id:int,airborne:bool,act:="",phase:=1) -> float:
	if id==RONIN: return 1.18
	if id==VALKYRIE and airborne: return 1.22
	if id==FROSTMOON and act in ["counter","echo","comet","tide","totality"]: return 1.22
	if id==SOVEREIGN and act in ["heavy","plunge","tide"]: return 1.20
	if id==SERAPH and airborne: return 1.20
	if id==MONARCH and (airborne or phase==2): return 1.24
	return 1.0

static func poise_mult(id:int) -> float:
	return 1.25 if id in [VALKYRIE,SERAPH] else (1.15 if id in [SOVEREIGN,MONARCH] else 1.0)

static func cd_mult(id:int) -> float:
	return 0.78 if id==PHANTOM else (0.88 if id==SERAPH else 1.0)

static func defense_mult(id:int) -> float:
	return 0.85 if id==SOVEREIGN else 1.0
