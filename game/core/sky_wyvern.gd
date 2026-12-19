extends "res://game/core/selector.gd"

const ID := "sky_wyvern"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const PATTERNS = [["swoop","breath","landing","swoop"],["sky_dive","breath","swoop","landing","sky_dive"]]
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
		"breath":  make_move("breath","Thiên long bão hỏa","cone",50,36,84,29,6.4,0.0,15.5,1),
		"swoop":   make_move("swoop","Không kích long trảo","line",42,32,74,28,1.95,21.0,4.2,9),
		"landing": make_move("landing","Cuồng phong giáng thế","circle",48,36,82,27,16.5,0.0,0.0,1),
		"sky_dive": make_move("sky_dive","Thiên long không kích","line",44,16,74,30,2.10,22.0,4.4,9,"landing")
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("SkyWyvern AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>7.5 and move=="landing":
		move = "swoop"
	previous = move
	return move
