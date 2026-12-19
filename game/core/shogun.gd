extends "res://game/core/selector.gd"

const ID := "shogun"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["cleave","lance","fall","ring"],["twin","lance","ring","fall","cleave"]]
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
		"cleave": make_move("cleave","Nhất đao trảm","line",48,38,76,24,1.35,1.25,3.45,8),
		"lance":  make_move("lance","Huyết ảnh xung","line",46,44,80,26,1.05,16.5,2.45,10),
		"fall":   make_move("fall","Huyết nguyệt giáng","seal",54,42,84,23,2.55,0.0,0.0,1),
		"ring":   make_move("ring","Vành huyết thực","circle",56,46,88,22,13.5,0.0,0.0,1),
		"twin":       make_move("twin","Song huyết trảm","line",44,20,72,20,1.30,1.15,3.35,7,"return"),
		"return":     make_move("return","Đoạn nguyệt","line",34,18,68,24,1.35,1.20,3.45,7,"flurry_fin"),
		"flurry_fin": make_move("flurry_fin","Huyết nguyệt tuyệt trảm","line",32,48,66,28,1.42,1.35,3.65,6)
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Shogun AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>6.2 and move not in ["lance","fall"]:
		move = "lance" if previous!="lance" else "fall"
	previous = move
	return move
