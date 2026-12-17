extends "res://game/core/selector.gd"

const ID := "empress"
const MOVES = {
	"prism":preload("res://game/core/attacks/prism.tres"),
	"frost":preload("res://game/core/attacks/frost.tres"),
	"snow":preload("res://game/core/attacks/snow.tres")
}
static var catalog_error := ""
var last_phase := 0
var next := ""

static func _static_init():
	for id in MOVES:
		var data = MOVES[id]
		if data.id!=id or data.animation!=id or data.validation_error()!="" or data.follow_up!="":
			catalog_error = "invalid empress move "+id
			push_error(catalog_error)

func choose(phase:int,gap:float) -> String:
	# Teach the reflection at the start of both phases. In phase II, each
	# ordinary cast is followed by another mirror instead of a pair of casts.
	if phase!=last_phase: next = "prism"
	last_phase = phase
	if next=="prism":
		next = ""
		return "prism"
	if next=="":
		var frost := gap>5.4 or rng.randi_range(0,1)==0
		next = "prism" if phase==2 else ("snow" if frost else "frost")
		return "frost" if frost else "snow"
	var move := next
	next = "prism"
	return move
