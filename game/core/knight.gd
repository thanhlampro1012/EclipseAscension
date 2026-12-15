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
const SEQUENCE = [["cleave","lance","fall","cleave","ring"],["twin","fall","ring","lance","twin","cleave"]]

static func choose(phase:int, cycle:int, gap:float) -> String:
	var list:Array = SEQUENCE[phase-1]
	var move:String = list[cycle % list.size()]
	if gap > 5.0 and move in ["cleave","twin","ring"]:
		return "lance" if cycle % 2 == 0 else "fall"
	return move
