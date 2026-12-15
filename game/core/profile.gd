extends RefCounted

var path := "user://eclipse-v1.cfg"
var fields := {"assist":false,"reduced":false,"calm":false,"sound":true,"low":false,"normal":0,"guide":0}

func valid(cfg:ConfigFile) -> bool:
	var version = cfg.get_value("profile","version",0)
	if typeof(version)!=TYPE_INT or version!=1: return false
	for k in fields:
		if not cfg.has_section_key("profile",k): return false
		var v = cfg.get_value("profile",k)
		if typeof(v)!=typeof(fields[k]) or (typeof(v)==TYPE_INT and v<0): return false
	return true

func load_profile() -> bool:
	for suffix in ["",".bak"]:
		var cfg := ConfigFile.new()
		if cfg.load(path+suffix)!=OK or not valid(cfg): continue
		for k in fields: fields[k] = cfg.get_value("profile",k)
		return true
	return false

func store() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("profile","version",1)
	for k in fields: cfg.set_value("profile",k,fields[k])
	if cfg.save(path+".tmp")!=OK: return false
	var fs := DirAccess.open(path.get_base_dir())
	if not fs: return false
	var name := path.get_file()
	if fs.file_exists(name):
		var prior := ConfigFile.new()
		if prior.load(path)==OK and valid(prior):
			if fs.copy(path,path+".bak")!=OK: return false
	return fs.rename(name+".tmp",name)==OK
