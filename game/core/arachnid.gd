extends "res://game/core/selector.gd"

const ID := "arachnid"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["twin","lance","fall","ring"],["venom_lunge","lance","twin","cleave","fall","ring"]]
static var catalog_error := ""
var remaining := []
var last_phase := 0
var previous := ""

static func make_move(m_id:String,m_title:String,m_kind:String,ct:int,rec:int,clip:int,pwr:int,w:float,st:float,rch:float,trv:int,fup:="") -> AttackSpec:
	var a := AttackSpec.new()
	a.id = m_id
	a.title = m_title
	a.kind = m_kind
	a.contact_tick = ct
	a.recover = rec
	a.clip_ticks = clip
	a.power = pwr
	a.width = w
	a.step = st
	a.reach = rch
	a.travel_ticks = trv
	a.follow_up = fup
	a.animation = m_id
	a.warning_cue = "warn"
	return a

static func build_moves() -> Dictionary:
	return {
		"cleave": make_move("cleave","Bát trảo xé thịt","line",40,28,68,25,1.85,1.8,4.1,6),
		"lance":  make_move("lance","Hắc nhện phốc kích","line",40,32,72,27,1.45,20.0,3.2,8),
		"fall":   make_move("fall","Độc kén vực thẳm","seal",46,30,76,26,3.1,0.0,0.0,1),
		"ring":   make_move("ring","Mạng tơ tử thần","circle",48,34,80,24,15.5,0.0,0.0,1),
		"twin":   make_move("twin","Song liêm độc nha","line",36,14,62,21,1.65,1.6,3.8,5,"return"),
		"return": make_move("return","Cắn xé liên hoàn","line",30,30,60,26,1.75,1.7,4.0,5),
		"venom_lunge": make_move("venom_lunge","Tử võng đột kích","line",38,15,66,26,1.60,19.5,3.4,8,"twin")
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Arachnid AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>6.5 and move not in ["lance","fall"]:
		move = "lance" if previous!="lance" else "fall"
	previous = move
	return move
