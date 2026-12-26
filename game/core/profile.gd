extends RefCounted

const SkillSpec = preload("res://game/core/skill_spec.gd")
const TechniqueSpec = preload("res://game/core/technique_spec.gd")
const VERSION := 2
const PATH := "user://eclipse-v2.cfg"
const LEGACY := "user://eclipse-v1.cfg"
const DEFAULTS = {"assist":false,"reduced":false,"calm":false,"sound":true,"low":false,"normal":0,"guide":0}
const BOSSES = ["knight","dragon","empress"]
const EXTRA_BOSSES = ["shogun","archon","storm","construct","behemoth","kirin","fox","duelist","titan","sky_wyvern","arachnid","eldritch"]
const EMPTY_EXTRA = {
	"shogun":[0,0],"archon":[0,0],"storm":[0,0],
	"construct":[0,0],"behemoth":[0,0],"kirin":[0,0],
	"fox":[0,0],"duelist":[0,0],"titan":[0,0],
	"sky_wyvern":[0,0],"arachnid":[0,0],"eldritch":[0,0]
}
const REWARDS = [
	"Rồng Lửa  •  Neo trời, Xé màn, Ngân tuyến",
	"Nữ Hoàng Băng  •  Song Nhận, Tro ngược, Nhật tâm, Tro lạnh",
	"Phá kính, Chứng nhật"
]
const REQUIRED = [0,0,0,1,1,2,3,0,0,1,2,2,3]
const EMPTY = [0,0,0,0,0]
var path := PATH
var fields := DEFAULTS.duplicate()
# The classic Knight records stay in fields. The three other pairs are
# custom Knight, Dragon and Empress, each ordered standard then assist.
var times := [0,0,0,0,0,0]
var extra_times := EMPTY_EXTRA.duplicate(true)
var kits := [EMPTY.duplicate(),EMPTY.duplicate()]
var oldest := [false,false]
var deck := TechniqueSpec.DEFAULT_DECK.duplicate()
var hero_id := 0
var weapon_choice := -1
var arena_scale_idx := -1
var fierce_mode := false
var selected := 0
var read_only := false
var notice := ""

func controls_path() -> String:
	return LEGACY if path==PATH else path

func legacy_path() -> String:
	return LEGACY if path==PATH else path+".v1"

static func level(normal:int,guide:int,records:Array) -> int:
	var count := 0
	for i in BOSSES.size():
		var won:bool = records[2*i]>0 or records[2*i+1]>0 or (i==0 and (normal>0 or guide>0))
		if not won: continue
		if count!=i: return -1
		count += 1
	return count

func cleared() -> int:
	return level(fields.normal,fields.guide,times)

# Đã thắng đối thủ này ít nhất một lần, ở chế độ thường hoặc trợ lực.
func beaten(boss:String) -> bool:
	if boss in EXTRA_BOSSES: return extra_times[boss][0]>0 or extra_times[boss][1]>0
	var i := BOSSES.find(boss)
	return i>=0 and i<cleared()

# Số giờ đã lấy lại, từ 0 tới 15.
func hours() -> int:
	var count := cleared()
	for boss in EXTRA_BOSSES: count += int(beaten(boss))
	return count

func unlocked(boss:String) -> bool:
	if boss in EXTRA_BOSSES:
		if beaten(boss): return true
		var idx := EXTRA_BOSSES.find(boss)
		if idx == 0: return cleared() >= BOSSES.size()
		return idx > 0 and beaten(EXTRA_BOSSES[idx - 1])
	var i := BOSSES.find(boss)
	return i>=0 and i<=cleared()

static func allowed(slots:Array,progress:int) -> bool:
	if not SkillSpec.valid(slots) or (slots[0]==1 and progress<2): return false
	for i in range(1,5):
		if REQUIRED[slots[i]]>progress: return false
	return true

func classic() -> bool:
	return kits[selected]==EMPTY and not oldest[selected]

func best(boss:String,assist:bool) -> int:
	if boss in EXTRA_BOSSES: return extra_times[boss][int(assist)]
	if boss not in BOSSES: return 0
	if boss=="knight" and classic(): return fields.guide if assist else fields.normal
	return times[BOSSES.find(boss)*2+int(assist)]

func record(boss:String,assist:bool,ticks:int) -> bool:
	if ticks<=0 or not unlocked(boss): return false
	var prior := best(boss,assist)
	if prior!=0 and ticks>=prior: return false
	if boss in EXTRA_BOSSES:
		extra_times[boss][int(assist)] = ticks
		return true
	if boss=="knight" and classic():
		fields["guide" if assist else "normal"] = ticks
	else:
		times[BOSSES.find(boss)*2+int(assist)] = ticks
	return true

func valid(cfg:ConfigFile) -> bool:
	var version = cfg.get_value("profile","version",0)
	if typeof(version)!=TYPE_INT or version not in [1,VERSION]: return false
	for k in DEFAULTS:
		var value = cfg.get_value("profile",k,"")
		if typeof(value)!=typeof(DEFAULTS[k]) or (typeof(value)==TYPE_INT and value<0): return false
	if version==1: return true
	var records = cfg.get_value("progress","times",[])
	var slot = cfg.get_value("gear","selected",-1)
	var builds = cfg.get_value("gear","kits",[])
	var orders = cfg.get_value("gear","oldest",[])
	if typeof(records)!=TYPE_ARRAY or records.size()!=6: return false
	for t in records:
		if typeof(t)!=TYPE_INT or t<0: return false
	var progress := level(cfg.get_value("profile","normal"),cfg.get_value("profile","guide"),records)
	if progress<0 or typeof(slot)!=TYPE_INT or slot not in [0,1]: return false
	if typeof(builds)!=TYPE_ARRAY or builds.size()!=2 or typeof(orders)!=TYPE_ARRAY or orders.size()!=2: return false
	for i in 2:
		if typeof(builds[i])!=TYPE_ARRAY or not allowed(builds[i],progress): return false
		if typeof(orders[i])!=TYPE_BOOL or (orders[i] and progress==0): return false
	if cfg.has_section_key("gear","deck") and not TechniqueSpec.valid_deck(cfg.get_value("gear","deck")): return false
	if cfg.has_section_key("gear","hero_id"):
		var hid = cfg.get_value("gear","hero_id")
		if typeof(hid)!=TYPE_INT or hid<0 or hid>7: return false
	if cfg.has_section_key("gear","weapon_choice"):
		var wid = cfg.get_value("gear","weapon_choice")
		if typeof(wid)!=TYPE_INT or wid<-1 or wid>6: return false
	if cfg.has_section_key("gear","arena_scale_idx"):
		var sid = cfg.get_value("gear","arena_scale_idx")
		if typeof(sid)!=TYPE_INT or sid<-1 or sid>2: return false
	if cfg.has_section_key("progress","extra_times") and typeof(cfg.get_value("progress","extra_times"))!=TYPE_DICTIONARY:
		return false
	return true

func protect(cfg:ConfigFile):
	var version = cfg.get_value("profile","version",0)
	if typeof(version)==TYPE_INT and version>VERSION:
		read_only = true
		notice = "Hồ sơ mới hơn bản game này. Chỉ đọc, thay đổi giữ trong phiên."

func load_profile() -> bool:
	fields = DEFAULTS.duplicate()
	times = [0,0,0,0,0,0]
	extra_times = EMPTY_EXTRA.duplicate(true)
	kits = [EMPTY.duplicate(),EMPTY.duplicate()]
	oldest = [false,false]
	deck = TechniqueSpec.DEFAULT_DECK.duplicate()
	hero_id = 0
	weapon_choice = -1
	arena_scale_idx = -1
	fierce_mode = false
	selected = 0
	read_only = false
	notice = ""
	var loaded := false
	var invalid := false
	for file in [path,path+".bak",legacy_path(),legacy_path()+".bak"]:
		var cfg := ConfigFile.new()
		var error := cfg.load(file)
		if error in [ERR_FILE_NOT_FOUND,ERR_FILE_CANT_OPEN] and not FileAccess.file_exists(file): continue
		protect(cfg)
		if loaded: continue
		if error!=OK or not valid(cfg):
			invalid = true
			continue
		for k in DEFAULTS: fields[k] = cfg.get_value("profile",k)
		if cfg.get_value("profile","version")==VERSION:
			times = cfg.get_value("progress","times")
			selected = cfg.get_value("gear","selected")
			kits = cfg.get_value("gear","kits")
			oldest = cfg.get_value("gear","oldest")
			if cfg.has_section_key("progress","extra_times"):
				var et:Dictionary = cfg.get_value("progress","extra_times")
				for b_id in EXTRA_BOSSES:
					if et.has(b_id) and typeof(et[b_id])==TYPE_ARRAY and et[b_id].size()==2:
						extra_times[b_id] = [max(0,int(et[b_id][0])),max(0,int(et[b_id][1]))]
			if cfg.has_section_key("gear","deck"): deck = cfg.get_value("gear","deck")
			if cfg.has_section_key("gear","hero_id"): hero_id = clampi(int(cfg.get_value("gear","hero_id",0)),0,7)
			if cfg.has_section_key("gear","weapon_choice"): weapon_choice = clampi(int(cfg.get_value("gear","weapon_choice",-1)),-1,6)
			if cfg.has_section_key("gear","arena_scale_idx"): arena_scale_idx = clampi(int(cfg.get_value("gear","arena_scale_idx",-1)),-1,2)
			if cfg.has_section_key("gear","fierce_mode"): fierce_mode = bool(cfg.get_value("gear","fierce_mode",false))
		elif not read_only:
			notice = "Đã nạp v1. Lần lưu tiếp theo sẽ tạo hồ sơ v2."
		if file.ends_with(".bak") and not read_only:
			notice = "Đã khôi phục hồ sơ từ bản dự phòng."
		loaded = true
	if invalid and not loaded and not read_only:
		notice = "Không đọc được hồ sơ. Đang dùng thiết lập mặc định."
	return loaded

func store() -> bool:
	if read_only: return false
	var prior := ConfigFile.new()
	var backup := ConfigFile.new()
	var current_error := prior.load(path)
	var backup_error := backup.load(path+".bak")
	# Recheck both destinations, even if another build saved since startup.
	protect(prior)
	protect(backup)
	if read_only: return false
	# A busy or inaccessible file may be good. Only replace missing or malformed data.
	if current_error not in [OK,ERR_PARSE_ERROR] and FileAccess.file_exists(path): return false
	if backup_error not in [OK,ERR_PARSE_ERROR] and FileAccess.file_exists(path+".bak"): return false
	var current_ok := current_error==OK and valid(prior)
	var backup_ok := backup_error==OK and valid(backup)
	var cfg := ConfigFile.new()
	cfg.set_value("profile","version",VERSION)
	for k in DEFAULTS: cfg.set_value("profile",k,fields[k])
	cfg.set_value("progress","times",times)
	cfg.set_value("gear","selected",selected)
	cfg.set_value("gear","kits",kits)
	cfg.set_value("gear","oldest",oldest)
	if extra_times!=EMPTY_EXTRA: cfg.set_value("progress","extra_times",extra_times)
	if deck!=TechniqueSpec.DEFAULT_DECK: cfg.set_value("gear","deck",deck)
	if hero_id!=0: cfg.set_value("gear","hero_id",hero_id)
	if weapon_choice!=-1: cfg.set_value("gear","weapon_choice",weapon_choice)
	if arena_scale_idx>=0: cfg.set_value("gear","arena_scale_idx",arena_scale_idx)
	if fierce_mode: cfg.set_value("gear","fierce_mode",true)
	if not valid(cfg) or cfg.save(path+".tmp")!=OK: return false
	var check := ConfigFile.new()
	if check.load(path+".tmp")!=OK or not valid(check): return false
	var fs := DirAccess.open(path.get_base_dir())
	if not fs: return false
	var name := path.get_file()
	if current_ok or not backup_ok:
		var source := path if current_ok else path+".tmp"
		if fs.copy(source,path+".bak.tmp")!=OK: return false
		var copy := ConfigFile.new()
		if copy.load(path+".bak.tmp")!=OK or not valid(copy): return false
		if fs.rename(name+".bak.tmp",name+".bak")!=OK: return false
	if fs.rename(name+".tmp",name)!=OK: return false
	notice = ""
	return true
