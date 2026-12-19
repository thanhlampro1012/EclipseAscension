extends RefCounted

# Wave-5C (Direction P) — Live Combo Training Lab (DPS Meter & Input History Strip)
# Tracks sliding-window 5s DPS, Peak DPS, Total Damage, Max Single Hit, and the latest 10
# combat inputs (DMC5 / Street Fighter style!) with zero heap leaks.

var total_damage := 0
var max_hit := 0
var peak_dps := 0.0
var last_hit_label := ""
var hit_samples:Array[Dictionary] = [] # {t:float, dmg:int}
var input_history:Array[Dictionary] = [] # {key:String, col:Color, t:float}
var clock := 0.0

func reset():
	total_damage = 0
	max_hit = 0
	peak_dps = 0.0
	last_hit_label = ""
	hit_samples.clear()
	input_history.clear()
	clock = 0.0

func advance(dt:float):
	clock += dt
	var cutoff := clock - 5.0
	while not hit_samples.is_empty() and float(hit_samples[0].t) < cutoff:
		hit_samples.pop_front()
	var cur := rolling_dps()
	if cur > peak_dps:
		peak_dps = cur

func record_hit(dmg:int,src_label:="ĐÒN ĐÁNH"):
	if dmg <= 0: return
	total_damage += dmg
	if dmg > max_hit:
		max_hit = dmg
	last_hit_label = "%s (-%d)" % [src_label,dmg]
	hit_samples.append({"t":clock,"dmg":dmg})
	var cur := rolling_dps()
	if cur > peak_dps:
		peak_dps = cur

func record_input(tag:String,col:Color):
	if tag == "": return
	input_history.append({"key":tag,"col":col,"t":clock})
	while input_history.size() > 10:
		input_history.pop_front()

func rolling_dps() -> float:
	if hit_samples.is_empty():
		return 0.0
	var sum := 0
	for s in hit_samples:
		sum += int(s.dmg)
	var span := clampf(clock - float(hit_samples[0].t),1.0,5.0)
	return float(sum) / span
