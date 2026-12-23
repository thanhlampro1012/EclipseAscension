extends "res://game/core/selector.gd"

const ID := "titan"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["cleave","lance","ring","fall"],["cataclysm","twin","lance","ring","fall","cleave"]]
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
		"cleave": make_move("cleave","Bổ núi","line",48,34,80,32,2.10,1.85,5.10,8),
		"lance":  make_move("lance","Húc tới","line",46,36,82,34,1.65,22.5,3.80,10),
		"fall":   make_move("fall","Cột đổ","seal",50,36,84,33,3.85,0.0,0.0,1),
		"ring":   make_move("ring","Giậm đất","circle",52,38,86,30,19.5,0.0,0.0,1),
		"twin":   make_move("twin","Hai tay","line",44,16,74,28,1.95,1.65,4.90,7,"return"),
		"return": make_move("return","Quật ngược","line",34,36,68,35,2.15,1.80,5.20,7),
		"cataclysm": make_move("cataclysm","Sập trời","seal",48,16,78,33,4.10,0.0,0.0,1,"ring")
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Titan AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>7.2 and move not in ["lance","fall"]:
		move = "lance" if previous!="lance" else "fall"
	previous = move
	return move
