extends RefCounted

enum { SINGLE, DUAL, GREATSWORD, SPEAR, SCYTHE, STAFF, CHAKRAM }
const COUNT := 7
const NAMES = ["Kiếm Đơn","Song Nhận","Đại Kiếm","Trường Thương","Liềm Trăng","Thiết Bổng","Nguyệt Luân"]
const ARTS = ["comet","tide"]
const ART_NAMES = [
	["Lưu Tinh","Triều Nguyệt"],
	["Ảnh Bộ","Song Thực"],
	["Thiên Đoạn","Nhật Băng"],
	["Xuyên Tinh","Long Toàn"],
	["Nguyệt Liêm","Tử Thực"],
	["Hỏa Luân","Định Hải"],
	["Luân Vũ","Nhật Luân"]
]
const COST = {"comet":20,"tide":45}
# Contact, total ticks, reach, health damage, posture damage.
const SWORD = {
	"light1":[5,17,2.12,2,2], "light2":[6,19,2.23,3,2],
	"light3":[9,28,2.7,5,4], "heavy":[17,39,2.8,7,6],
	"air1":[4,14,2.42,3,2], "air2":[5,15,2.52,4,3],
	"plunge":[8,28,3.05,8,6], "counter":[3,20,3.65,7,6],
	"echo":[6,28,0,0,0], "totality":[18,52,30.0,64,64],
	"comet":[9,28,3.15,15,14], "tide":[17,42,3.65,27,47]
}
# Plunge, counter, echoes and totality keep their shared timings.
const BLADES = {
	"light1":[4,13,1.87,2,1], "light2":[4,14,1.96,2,2],
	"light3":[7,22,2.26,4,3], "heavy":[14,33,2.41,6,5],
	"air1":[3,11,2.12,3,2], "air2":[5,12,2.26,4,3],
	"comet":[8,25,2.5,13,18], "tide":[12,36,2.95,32,28]
}
const CLAYMORE = {
	"light1":[7,22,2.88,4,4], "light2":[8,24,3.05,5,5],
	"light3":[11,33,3.45,9,8], "heavy":[20,45,3.78,13,12],
	"air1":[6,16,2.85,5,4], "air2":[7,18,2.96,6,5],
	"plunge":[10,31,3.65,12,11], "counter":[4,22,4.05,10,10],
	"comet":[11,31,3.65,21,22], "tide":[19,45,4.25,36,56]
}
const HALBERD = {
	"light1":[5,16,3.22,3,2], "light2":[5,17,3.35,3,3],
	"light3":[8,25,3.76,6,5], "heavy":[15,35,3.88,9,7],
	"air1":[4,13,2.95,4,3], "air2":[5,14,3.12,5,4],
	"plunge":[7,26,4.15,13,10], "counter":[3,19,4.25,8,7],
	"comet":[8,26,4.15,18,16], "tide":[15,38,3.85,29,44]
}
const REAPER = {
	"light1":[5,16,2.76,3,3], "light2":[6,18,2.92,4,3],
	"light3":[9,26,3.32,7,5], "heavy":[16,37,3.48,10,8],
	"air1":[4,14,2.80,4,3], "air2":[5,15,2.96,5,4],
	"plunge":[8,27,3.45,10,8], "counter":[3,20,3.85,8,8],
	"comet":[9,27,3.45,17,18], "tide":[15,40,3.95,33,48]
}
const RUYI_STAFF = {
	"light1":[4,14,2.85,3,3], "light2":[5,15,3.02,4,3],
	"light3":[7,23,3.42,6,6], "heavy":[14,34,3.68,11,10],
	"air1":[4,13,2.92,4,3], "air2":[5,14,3.08,5,4],
	"plunge":[7,26,3.88,12,11], "counter":[3,19,4.05,8,9],
	"comet":[8,25,3.65,18,20], "tide":[16,40,4.15,34,52]
}
const ASTRAL_RING = {
	"light1":[5,15,3.25,3,2], "light2":[5,16,3.45,4,3],
	"light3":[8,24,3.85,6,5], "heavy":[15,35,3.98,9,8],
	"air1":[4,13,3.15,4,3], "air2":[5,14,3.30,5,4],
	"plunge":[8,26,3.75,10,9], "counter":[3,19,4.15,8,7],
	"comet":[8,25,3.95,17,18], "tide":[14,38,4.20,31,45]
}
const CROSS_STEP := 0.25

static func moves_for(w:int,id:String) -> Array:
	match w:
		DUAL: if BLADES.has(id): return BLADES[id]
		GREATSWORD: if CLAYMORE.has(id): return CLAYMORE[id]
		SPEAR: if HALBERD.has(id): return HALBERD[id]
		SCYTHE: if REAPER.has(id): return REAPER[id]
		STAFF: if RUYI_STAFF.has(id): return RUYI_STAFF[id]
		CHAKRAM: if ASTRAL_RING.has(id): return ASTRAL_RING[id]
	return SWORD[id]

static func flank(forward:Vector3,axis:Vector3,default_right:=false) -> Vector3:
	var side := Vector3(-forward.z,0,forward.x)
	var steer := side.dot(axis)
	if absf(steer)<=0.2: return side if default_right else Vector3.ZERO
	return side if steer>0 else -side
