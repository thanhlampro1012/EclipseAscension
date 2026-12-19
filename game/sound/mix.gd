extends RefCounted

# Local preferences, independent of progression and the master F3 switch.
enum { MUSIC, COMBAT, AMBIENT, UI }
const KEYS := ["music","combat","ambient","ui"]
const STEP := 10
var levels := [100,100,100,100]
var path := ""
var save_error := false

func gain(group:int) -> float:
	return linear_to_db(levels[group]*0.01) if levels[group]>0 else -120.0

func valid(cfg:ConfigFile) -> bool:
	for key in KEYS:
		var value = cfg.get_value("mix",key,-1)
		if typeof(value)!=TYPE_INT or value<0 or value>100 or value%STEP!=0: return false
	return true

func load_for(profile_path:String):
	path = profile_path+".mix.cfg"
	levels.fill(100)
	save_error = false
	for suffix in ["",".bak"]:
		var cfg := ConfigFile.new()
		if cfg.load(path+suffix)!=OK or not valid(cfg): continue
		for i in KEYS.size(): levels[i] = cfg.get_value("mix",KEYS[i])
		return

func set_level(group:int,value:int):
	levels[group] = clampi(roundi(float(value)/STEP)*STEP,0,100)
	save_error = not store()

func store() -> bool:
	if path=="": return false
	var cfg := ConfigFile.new()
	for i in KEYS.size(): cfg.set_value("mix",KEYS[i],levels[i])
	if cfg.save(path+".tmp")!=OK: return false
	var fs := DirAccess.open(path.get_base_dir())
	if not fs: return false
	var prior := ConfigFile.new()
	if prior.load(path)==OK and valid(prior) and fs.copy(path,path+".bak")!=OK: return false
	var file := path.get_file()
	return fs.rename(file+".tmp",file)==OK
