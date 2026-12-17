extends "res://game/core/selector.gd"

const ID := "dragon"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const MOVES = {
	"breath":preload("res://game/core/attacks/breath.tres"),
	"swoop":preload("res://game/core/attacks/swoop.tres"),
	"landing":preload("res://game/core/attacks/landing.tres")
}
static var catalog_error := ""
var last_phase := 0
var previous := ""
var since_breath := 0

static func _static_init():
	for id in MOVES:
		var data:AttackSpec = MOVES[id]
		if data.id!=id or data.animation!=id or data.validation_error()!="" or data.follow_up!="":
			catalog_error = "invalid dragon move "+id
			push_error(catalog_error)

func choose(phase:int,gap:float) -> String:
	# Breathe first, then vary the gap between pours. Never land twice in a row.
	if phase!=last_phase or since_breath>=(2 if phase==1 else 1):
		previous = "breath"
		since_breath = 0
	elif previous=="landing" or (previous!="swoop" and (gap>4.5 or rng.randi_range(0,1)==0)):
		previous = "swoop"
		since_breath += 1
	else:
		previous = "landing"
		since_breath += 1
	last_phase = phase
	return previous
