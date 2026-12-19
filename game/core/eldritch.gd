extends "res://game/core/selector.gd"

const ID := "eldritch"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["prism","frost","snow","prism"],["void_converge","snow","prism","frost","prism"]]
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
		"prism": make_move("prism","Ánh nhìn hư vô","line",48,34,82,28,1.15,0.0,48.0,1),
		"frost": make_move("frost","Xúc tu thôn phệ","seal",44,30,74,26,3.25,0.0,0.0,1),
		"snow":  make_move("snow","Sóng điên loạn đa nhãn","circle",48,34,80,25,16.5,0.0,0.0,1),
		"void_converge": make_move("void_converge","Hư không hội tụ","seal",44,16,74,27,3.50,0.0,0.0,1,"prism")
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Eldritch AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>7.5 and move=="snow":
		move = "prism"
	previous = move
	return move
