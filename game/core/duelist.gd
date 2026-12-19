extends "res://game/core/selector.gd"

const ID := "duelist"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["twin","lance","cleave","ring"],["twin","lance","fall","ring","cleave"]]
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
		"cleave": make_move("cleave","Tuyệt ảnh song kiếm","line",37,26,65,23,1.25,1.60,3.45,6),
		"lance":  make_move("lance","Thiên vũ đột kích","line",39,30,69,26,1.08,18.0,2.55,8),
		"fall":   make_move("fall","Ngân hà kiếm ấn","seal",44,28,74,24,2.65,0.0,0.0,1),
		"ring":   make_move("ring","Vòng tinh vũ","circle",47,32,77,22,14.5,0.0,0.0,1),
		"twin":       make_move("twin","Song kiếm lưu tinh","line",34,13,58,20,1.22,1.50,3.35,5,"return"),
		"return":     make_move("return","Hồi vũ tuyệt trảm","line",28,14,56,25,1.28,1.55,3.45,5,"flurry_fin"),
		"flurry_fin": make_move("flurry_fin","Ngân hà đoạn ảnh","line",26,34,54,28,1.36,1.65,3.65,5)
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Duelist AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>5.8 and move not in ["lance","fall"]:
		move = "lance" if previous!="lance" else "fall"
	previous = move
	return move
