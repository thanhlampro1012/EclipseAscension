extends "res://game/core/selector.gd"

const ID := "behemoth"
const AttackSpec = preload("res://game/core/attack_spec.gd")
static var catalog_error := ""
var last_phase := 0
var next := ""

static func make_move(m_id:String,m_title:String,m_kind:String,ct:int,rec:int,clip:int,pwr:int,w:float,rch:float) -> AttackSpec:
	var a := AttackSpec.new()
	a.id = m_id
	a.title = m_title
	a.kind = m_kind
	a.contact_tick = ct
	a.recover = rec
	a.clip_ticks = clip
	a.power = pwr
	a.width = w
	a.step = 0.0
	a.reach = rch
	a.travel_ticks = 1
	a.animation = m_id
	a.warning_cue = "warn"
	return a

static func build_moves() -> Dictionary:
	return {
		"prism": make_move("prism","Thiên thể phân liệt","line",64,34,96,29,0.86,48.0),
		"frost": make_move("frost","Hố đen sụp đổ","seal",50,34,82,27,3.05,0.0),
		"snow":  make_move("snow","Vành đai thiên thạch","circle",52,38,86,25,17.5,0.0)
	}

static func _static_init():
	var catalog := build_moves()
	for id in catalog:
		var err:String = catalog[id].validation_error()
		if err!="":
			catalog_error = id+": "+err
			push_error("Behemoth AttackSpec: "+catalog_error)

func choose(phase:int,gap:float) -> String:
	if phase!=last_phase: next = "prism"
	last_phase = phase
	if next=="prism":
		next = ""
		return "prism"
	if next=="":
		var collapse := gap>7.0 or rng.randi_range(0,1)==0
		next = "prism" if phase==2 else ("snow" if collapse else "frost")
		return "frost" if collapse else "snow"
	var move := next
	next = "prism"
	return move
