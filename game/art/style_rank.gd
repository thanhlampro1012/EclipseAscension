extends RefCounted

# Wave-3 (Direction I) DMC-Style Combat Variety & Style Rank Meter (D -> C -> B -> A -> S -> SS -> SSS)
# - Rewards action variety (mixing Light/Heavy/Air/Plunge/Parry/Dodge/Skills/Squad Swap/Reactions)
# - Repeating the exact same move yields diminishing points; taking unblocked hits drops rank
# - Holding S / SS / SSS grants bonus Q Energy regeneration!

const RANKS := [
	{"code":"D","title":"mới vào","min":0.0,"col":Color("b9b0ad")},
	{"code":"C","title":"quen tay","min":100.0,"col":Color("c3d4f2")},
	{"code":"B","title":"liền mạch","min":220.0,"col":Color("a9d8c4")},
	{"code":"A","title":"đẹp","min":360.0,"col":Color("d7e08c")},
	{"code":"S","title":"rất đẹp","min":520.0,"col":Color("ffb43a")},
	{"code":"SS","title":"không đỡ nổi","min":700.0,"col":Color("ff8a42")},
	{"code":"SSS","title":"hết chỗ chê","min":900.0,"col":Color("ff6a4d")}
]

var score := 0.0
var rank_idx := 0
var peak_rank_idx := 0
var pop_timer := 0.0
var idle_decay_delay := 0.0
var recent_tags:Array[String] = []
var last_bonus_note := ""
var note_timer := 0.0

func reset():
	score = 0.0
	rank_idx = 0
	peak_rank_idx = 0
	pop_timer = 0.0
	idle_decay_delay = 0.0
	recent_tags.clear()
	last_bonus_note = ""
	note_timer = 0.0

func _compute_rank_idx(sc:float) -> int:
	var out := 0
	for i in RANKS.size():
		if sc >= float(RANKS[i].min):
			out = i
	return out

func add_action(tag:String,base_pts:float,note:="") -> bool:
	# Diminishing returns if spamming the exact same action tag consecutively!
	var repeats := 0
	for t in recent_tags:
		if t == tag: repeats += 1
	var mult := 1.0 if repeats == 0 else (0.50 if repeats == 1 else 0.18)
	# Fresh variety bonus when chain has 3+ distinct tags
	if repeats == 0 and recent_tags.size() >= 2:
		mult = 1.18
	recent_tags.append(tag)
	if recent_tags.size() > 4:
		recent_tags.pop_front()
	var prev_r := rank_idx
	score = clampf(score + base_pts * mult,0.0,1000.0)
	rank_idx = _compute_rank_idx(score)
	if rank_idx > peak_rank_idx:
		peak_rank_idx = rank_idx
	idle_decay_delay = 2.6
	if note != "":
		last_bonus_note = note
		note_timer = 1.35
	if rank_idx > prev_r:
		pop_timer = 0.45
		return true
	return false

func on_hurt(blocked:bool):
	if blocked:
		score = maxf(0.0,score - 55.0)
	else:
		# Drop up to 2 style tiers on clean hit!
		score = maxf(0.0,score - 245.0)
		recent_tags.clear()
		last_bonus_note = "đứt mạch"
		note_timer = 1.0
	rank_idx = _compute_rank_idx(score)

func advance(dt:float):
	if pop_timer > 0.0: pop_timer = maxf(0.0,pop_timer - dt)
	if note_timer > 0.0: note_timer = maxf(0.0,note_timer - dt)
	if idle_decay_delay > 0.0:
		idle_decay_delay = maxf(0.0,idle_decay_delay - dt)
	elif score > 0.0:
		var decay_rate := 28.0 + float(rank_idx) * 14.0
		score = maxf(0.0,score - decay_rate * dt)
		rank_idx = _compute_rank_idx(score)

func current_rank() -> Dictionary:
	return RANKS[clampi(rank_idx,0,RANKS.size() - 1)]

func peak_rank_code() -> String:
	return String(RANKS[clampi(peak_rank_idx,0,RANKS.size() - 1)].code)

func progress_in_tier() -> float:
	if rank_idx >= RANKS.size() - 1:
		return clampf((score - 900.0) / 100.0,0.0,1.0)
	var lo := float(RANKS[rank_idx].min)
	var hi := float(RANKS[rank_idx + 1].min)
	return clampf((score - lo) / maxf(1.0,hi - lo),0.0,1.0)

func energy_bonus_on_hit() -> int:
	if rank_idx >= 6: return 3 # SSS
	if rank_idx >= 5: return 2 # SS
	if rank_idx >= 4: return 1 # S
	return 0
