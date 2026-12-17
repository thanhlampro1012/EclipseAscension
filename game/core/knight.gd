extends "res://game/core/selector.gd"

const ID := "knight"
const AttackSpec = preload("res://game/core/attack_spec.gd")
const MOVES = {
	"cleave":preload("res://game/core/attacks/cleave.tres"),
	"lance":preload("res://game/core/attacks/lance.tres"),
	"fall":preload("res://game/core/attacks/fall.tres"),
	"ring":preload("res://game/core/attacks/ring.tres"),
	"twin":preload("res://game/core/attacks/twin.tres"),
	"return":preload("res://game/core/attacks/return.tres")
}
const PATTERNS = [["cleave","lance","fall","ring"],["twin","fall","ring","lance","cleave"]]
static var catalog_error := ""
var remaining := []
var last_phase := 0
var previous := ""

static func validate_moves(moves:Dictionary) -> String:
	for id in moves:
		var data = moves[id]
		if not data is AttackSpec: return str(id)+": missing AttackSpec"
		if data.id!=id: return str(id)+": duplicate or mismatched ID "+data.id
		var error:String = data.validation_error()
		if error!="": return id+": "+error
		if data.animation!=id: return id+": unknown knight pose"
	for pattern in PATTERNS:
		for id in pattern:
			if not moves.has(id): return "missing move "+id
	for data in moves.values():
		if data.follow_up=="": continue
		if not moves.has(data.follow_up) or moves[data.follow_up].follow_up!="":
			return data.id+": invalid follow-up"
	return ""

static func _static_init():
	catalog_error = validate_moves(MOVES)
	if catalog_error!="": push_error("AttackSpec: "+catalog_error)

func choose(phase:int, gap:float) -> String:
	# Teach the phase opener, then deal each pattern once per round at close range.
	var opening := phase!=last_phase
	if opening or remaining.is_empty(): remaining = PATTERNS[phase-1].duplicate()
	last_phase = phase
	var index := 0 if opening else rng.randi_range(0,remaining.size()-1)
	if remaining[index]==previous and remaining.size()>1: index = (index+1)%remaining.size()
	var move:String = remaining.pop_at(index)
	if gap>5.0:
		if previous in ["lance","fall"]: move = "fall" if previous=="lance" else "lance"
		elif move not in ["lance","fall"]: move = "lance" if rng.randi()%2==0 else "fall"
	previous = move
	return move
