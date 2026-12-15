extends RefCounted

# Distances in metres. Line attacks use a capsule along the locked ray.
const MOVES = {
	"cleave":{"title":"Trảm nguyệt","wind":54,"reach":2.65,"width":1.6,"step":1.1,"power":17,"recover":52,"kind":"line"},
	"lance":{"title":"Xuyên nhật","wind":50,"reach":2.2,"width":0.94,"step":13.0,"power":20,"recover":48,"kind":"line"},
	"fall":{"title":"Thiên thạch","wind":68,"width":2.55,"step":0,"power":24,"recover":59,"kind":"seal"},
	"ring":{"title":"Vỡ vành nhật","wind":61,"width":6.4,"step":0,"power":23,"recover":54,"kind":"circle"},
	"twin":{"title":"Song trảm","wind":43,"reach":2.6,"width":1.45,"step":1.25,"power":13,"recover":40,"kind":"line"},
	"return":{"title":"Hồi kiếm","wind":34,"reach":2.7,"width":1.65,"step":1.1,"power":15,"recover":68,"kind":"line"}
}
const PATTERNS = [["cleave","lance","fall","ring"],["twin","fall","ring","lance","cleave"]]
var rng := RandomNumberGenerator.new()
var remaining := []
var last_phase := 0
var previous := ""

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
