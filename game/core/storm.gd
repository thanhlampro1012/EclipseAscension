extends "res://game/core/selector.gd"

const ID := "storm"
const AttackSpec = preload("res://game/core/attack_spec.gd")
static var catalog_error := ""
var last_phase := 0
var previous := ""
var since_breath := 0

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
		"breath":  make_move("breath","Cửu thiên lôi tức","cone",88,46,124,26,6.8,0.0,15.5,1),
		"swoop":   make_move("swoop","Lôi long kích","line",50,42,86,25,1.45,19.5,2.8,11),
		"landing": make_move("landing","Thiên lôi chấn địa","circle",56,44,92,23,14.5,0.0,0.0,1),
		"thunder_chain": make_move("thunder_chain","Liên hoàn lôi kích","line",44,16,74,26,1.65,20.0,3.2,10,"landing")
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Storm AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	if phase==2 and phase!=last_phase:
		previous = "thunder_chain"
		since_breath += 1
	elif phase!=last_phase or since_breath>=(2 if phase==1 else 2):
		previous = "breath"
		since_breath = 0
	elif phase==2 and previous=="breath" and gap>3.8:
		previous = "thunder_chain"
		since_breath += 1
	elif previous=="landing" or (previous!="swoop" and (gap>5.8 or rng.randi_range(0,1)==0)):
		previous = "swoop"
		since_breath += 1
	else:
		previous = "landing"
		since_breath += 1
	last_phase = phase
	return previous
