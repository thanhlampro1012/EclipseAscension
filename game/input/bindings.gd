extends RefCounted

enum { KEYBOARD, MOUSE, PAD }
const ACTIONS = ["light","heavy","jump","dash","parry","echo","totality","lock","forward","left","back","right"]
const DEFAULTS = [
	{"light":KEY_J,"heavy":KEY_K,"jump":KEY_SPACE,"dash":KEY_SHIFT,"parry":KEY_F,"echo":KEY_E,
		"totality":KEY_Q,"lock":KEY_TAB,"forward":KEY_W,"left":KEY_A,"back":KEY_S,"right":KEY_D},
	{"light":MOUSE_BUTTON_LEFT,"heavy":MOUSE_BUTTON_RIGHT},
	{"light":JOY_BUTTON_X,"heavy":JOY_BUTTON_Y,"jump":JOY_BUTTON_A,"dash":JOY_BUTTON_B,
		"parry":JOY_BUTTON_LEFT_SHOULDER,"echo":JOY_BUTTON_RIGHT_SHOULDER,
		"totality":JOY_BUTTON_DPAD_UP,"lock":JOY_BUTTON_RIGHT_STICK}
]
const KEY_NAMES = {KEY_SHIFT:"Shift",KEY_CTRL:"Ctrl",KEY_SPACE:"Space",KEY_TAB:"Tab",
	KEY_UP:"↑",KEY_DOWN:"↓",KEY_LEFT:"←",KEY_RIGHT:"→"}
const MOUSE_NAMES = {MOUSE_BUTTON_LEFT:"Trái",MOUSE_BUTTON_RIGHT:"Phải",MOUSE_BUTTON_MIDDLE:"Giữa",
	MOUSE_BUTTON_XBUTTON1:"Hông 1",MOUSE_BUTTON_XBUTTON2:"Hông 2"}
const PAD_NAMES = {JOY_BUTTON_X:"X",JOY_BUTTON_Y:"Y",JOY_BUTTON_A:"A",JOY_BUTTON_B:"B",
	JOY_BUTTON_LEFT_SHOULDER:"LB",JOY_BUTTON_RIGHT_SHOULDER:"RB",JOY_BUTTON_RIGHT_STICK:"R3",
	JOY_BUTTON_DPAD_UP:"D↑",JOY_BUTTON_DPAD_DOWN:"D↓",JOY_BUTTON_DPAD_LEFT:"D←",JOY_BUTTON_DPAD_RIGHT:"D→"}
const SKILL_KEYS = [KEY_Z,KEY_X,KEY_V,KEY_H,KEY_L,KEY_U,KEY_I,KEY_O,KEY_P,KEY_N,KEY_Y,KEY_4,KEY_5,KEY_6]
const SKILL_PAD = [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_UP,
	JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_RIGHT_STICK]
const SECTIONS = ["keyboard","mouse","pad"]
const MIN_ZONE = 5
const MAX_ZONE = 50
const STEP = 5
var maps := DEFAULTS.duplicate(true)
var zones := [20,20]
var path := ""

func reset():
	maps = DEFAULTS.duplicate(true)
	zones = [20,20]

func name_for(action:String,device:int) -> String:
	var code:int = maps[device].get(action,-1)
	if device==PAD: return PAD_NAMES.get(code,"—")
	if device==MOUSE: return MOUSE_NAMES.get(code,"—")
	return KEY_NAMES[code] if KEY_NAMES.has(code) else String.chr(code)

func allowed(device:int,code:int) -> bool:
	if device==PAD: return PAD_NAMES.has(code)
	if device==MOUSE: return MOUSE_NAMES.has(code)
	return KEY_NAMES.has(code) or (code>=KEY_A and code<=KEY_Z and code!=KEY_R) or (code>=KEY_0 and code<=KEY_9)

func action_for(device:int,code:int) -> String:
	var action = maps[device].find_key(code)
	return action if action!=null else ""

# Leave existing remaps and the v1 controls file intact. Resolve both shortcuts
# from the same list for the input path and the on-screen prompts.
func skill_code(device:int,slot:int) -> int:
	var choices:Array = SKILL_PAD if device==PAD else SKILL_KEYS
	for code in choices:
		if maps[device].find_key(code)!=null: continue
		if slot==0: return code
		slot -= 1
	return -1

func skill_label(pad:bool,slot:int) -> String:
	var code := skill_code(PAD if pad else KEYBOARD,slot)
	return PAD_NAMES[code] if pad else String.chr(code)

func combat_action(device:int,code:int,active:Array) -> String:
	var action := action_for(device,code)
	if action!="" or device==MOUSE: return action
	for slot in active.size():
		if active[slot]!=0 and code==skill_code(device,slot): return "skill"+str(slot+1)
	return ""

# Every primary action stays reachable. Mouse bindings are optional shortcuts.
func bind(device:int,action:String,code:int) -> String:
	var previous := action_for(device,code)
	var bindings:Dictionary = maps[device]
	if previous==action: return ""
	if previous!="":
		if bindings.has(action): bindings[previous] = bindings[action]
		else: bindings.erase(previous)
	bindings[action] = code
	return previous

func valid(cfg:ConfigFile) -> bool:
	var version = cfg.get_value("controls","version",0)
	if typeof(version)!=TYPE_INT or version!=1: return false
	for device in SECTIONS.size():
		if not cfg.has_section_key("controls",SECTIONS[device]): return false
		var bindings = cfg.get_value("controls",SECTIONS[device])
		if typeof(bindings)!=TYPE_DICTIONARY: return false
		if device!=MOUSE and bindings.size()!=DEFAULTS[device].size(): return false
		var seen := {}
		for action in bindings:
			if typeof(action)!=TYPE_STRING or not DEFAULTS[KEYBOARD if device==KEYBOARD else PAD].has(action): return false
			var code = bindings[action]
			if typeof(code)!=TYPE_INT or not allowed(device,code) or seen.has(code): return false
			seen[code] = true
	if not cfg.has_section_key("controls","zones"): return false
	var values = cfg.get_value("controls","zones")
	if typeof(values)!=TYPE_ARRAY or values.size()!=2: return false
	for value in values:
		if typeof(value)!=TYPE_INT or value<MIN_ZONE or value>MAX_ZONE or value%STEP!=0: return false
	return true

func load_for(profile_path:String):
	path = profile_path+".controls.cfg"
	for suffix in ["",".bak"]:
		var cfg := ConfigFile.new()
		if cfg.load(path+suffix)!=OK or not valid(cfg): continue
		for device in SECTIONS.size(): maps[device] = cfg.get_value("controls",SECTIONS[device])
		zones = cfg.get_value("controls","zones")
		return
	reset()

func store() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("controls","version",1)
	for device in SECTIONS.size(): cfg.set_value("controls",SECTIONS[device],maps[device])
	cfg.set_value("controls","zones",zones)
	if cfg.save(path+".tmp")!=OK: return false
	var fs := DirAccess.open(path.get_base_dir())
	if not fs: return false
	var prior := ConfigFile.new()
	if prior.load(path)==OK and valid(prior) and fs.copy(path,path+".bak")!=OK: return false
	var file := path.get_file()
	return fs.rename(file+".tmp",file)==OK
