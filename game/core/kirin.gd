extends "res://game/core/selector.gd"

const ID := "kirin"
const AttackSpec = preload("res://game/core/attack_spec.gd")
static var catalog_error := ""
var last_phase := 0
var previous := ""
var since_breath := 0

static func make_move(m_id:String,m_title:String,m_kind:String,ct:int,rec:int,clip:int,pwr:int,w:float,st:float,rch:float,trv:int) -> AttackSpec:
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
	a.animation = m_id
	a.warning_cue = "warn"
	return a

static func build_moves() -> Dictionary:
	return {
		"breath":  make_move("breath","Bão tuyết cửu lôi","cone",78,40,114,30,7.8,0.0,18.2,1),
		"swoop":   make_move("swoop","Lôi giác húc sơn","line",44,36,78,29,1.65,22.0,3.15,10),
		"landing": make_move("landing","Tuyết sơn băng liệt","circle",48,38,84,27,17.5,0.0,0.0,1)
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Kirin AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	if phase!=last_phase or since_breath>=(2 if phase==1 else 1):
		previous = "breath"
		since_breath = 0
	elif previous=="landing" or (previous!="swoop" and (gap>6.0 or rng.randi_range(0,1)==0)):
		previous = "swoop"
		since_breath += 1
	else:
		previous = "landing"
		since_breath += 1
	last_phase = phase
	return previous
