extends "res://game/core/selector.gd"

const ID := "construct"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["twin","lance","ring","fall","cleave"],["twin","lance","fall","twin","ring","cleave"]]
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
		"cleave": make_move("cleave","Hoàng kim cơ trảm","line",42,34,72,27,1.50,1.45,3.85,8),
		"lance":  make_move("lance","Thần cơ xung kích","line",40,38,74,29,1.25,19.5,2.75,9),
		"fall":   make_move("fall","Thiên cơ pháo","seal",48,36,80,27,2.95,0.0,0.0,1),
		"ring":   make_move("ring","Chấn động kim luân","circle",50,40,84,25,15.5,0.0,0.0,1),
		"twin":   make_move("twin","Kim cơ liên trảo","line",38,18,66,23,1.42,1.35,3.65,7,"return"),
		"return": make_move("return","Phản kích thần trảo","line",29,38,62,27,1.48,1.40,3.75,7)
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Construct AttackSpec: "+catalog_error)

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
