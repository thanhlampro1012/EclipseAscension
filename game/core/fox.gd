extends "res://game/core/selector.gd"

const ID := "fox"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["twin","lance","cleave","ring"],["lance","twin","fall","cleave","ring"]]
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
		"cleave": make_move("cleave","Hồ ảnh tốc trảm","line",36,26,64,22,1.18,1.65,3.20,6),
		"lance":  make_move("lance","Cửu vĩ xung ảnh","line",38,30,68,25,1.02,18.5,2.40,8),
		"fall":   make_move("fall","Huyễn hồ diệt ấn","seal",44,30,74,24,2.45,0.0,0.0,1),
		"ring":   make_move("ring","Sóng yêu hỏa","circle",46,32,76,21,13.5,0.0,0.0,1),
		"twin":   make_move("twin","Song trảo linh hồ","line",34,14,60,19,1.16,1.55,3.15,5,"return"),
		"return": make_move("return","Đoạt hồn cước","line",28,32,58,24,1.22,1.60,3.25,5)
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Fox AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>5.4 and move not in ["lance","fall"]:
		move = "lance" if previous!="lance" else "fall"
	previous = move
	return move
