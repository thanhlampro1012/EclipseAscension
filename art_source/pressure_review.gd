extends SceneTree

# Compare deterministic input policies. These are probes, not player win rates.
const Duel = preload("res://game/core/duel.gd")
const Driver = preload("res://tests/dragon_replay.gd")
const MODES = ["immediate","hold","heavy","dash","break"]
const SEEDS = [2088,73,954]
var results:FileAccess
var replay:FileAccess

func command(d:Duel,policy:String) -> String:
	if policy in ["heavy","dash"]:
		return policy if d.ticks%4==0 else ""
	var press := Driver.command(d)
	if policy=="immediate" or press in ["parry","jump"]: return press
	if d.freeze or d.state=="shift" or d.action!="idle": return ""
	if d.state=="wind" and d.left<44: return ""
	if policy=="hold":
		if press!="echo" or d.state=="wind": return press
		if d.counter>1: return "light"
		return "heavy" if d.ground(d.hero).distance_to(d.boss)<3.1 else ""
	# Bank waves and Q through stagger. Try to break again as soon as it wears off.
	if d.state!="break":
		if not d.echoes.is_empty() and d.echo_spec(d.next_echo()).kind=="circle": return "echo"
		if d.energy==100: return "totality"
		if not d.echoes.is_empty(): return "echo"
	return "heavy" if d.ground(d.hero).distance_to(d.boss)<3.1 else ""

func fight(spec,weapon:int,assist:bool,pattern_seed:int,policy:String):
	var d := Duel.new(pattern_seed,spec)
	d.assist = assist
	d.equip([weapon,0,0,0,0])
	var breaks := 0
	var chain := 0
	var longest := 0
	var returns := 0
	var damage := 0
	var max_stun := 0
	var stunned := 0
	var frames := PackedStringArray()
	while d.outcome=="" and d.ticks<18000:
		var axis := d.toward() if d.ground(d.hero).distance_to(d.boss)>1.75 else Vector3.ZERO
		var press := command(d,policy)
		var hp := d.bhp
		d.step(axis,press)
		if press!="": frames.append(str(d.ticks)+"="+press)
		stunned = stunned+1 if d.state=="break" else 0
		max_stun = maxi(stunned,max_stun)
		for e in d.events:
			if e.id in ["strike","quake","shift"]: chain = 0
			if e.id=="break":
				breaks += 1
				chain += 1
				longest = maxi(longest,chain)
			if e.id=="echo":
				returns += 1
				damage += hp-d.bhp
	var id := "%s-%d-%d-%d-%s"%[spec.id,weapon,int(assist),pattern_seed,policy]
	results.store_csv_line(PackedStringArray([id,spec.id,weapon,int(assist),pattern_seed,policy,
		d.outcome if d.outcome!="" else "timeout",d.ticks,d.hp,d.bhp,d.hits,returns,damage,breaks,longest,max_stun]))
	replay.store_csv_line(PackedStringArray([id," ".join(frames)]))

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	results = FileAccess.open(args[0]+"/pressure.csv",FileAccess.WRITE)
	replay = FileAccess.open(args[0]+"/inputs.csv",FileAccess.WRITE)
	if not results or not replay:
		quit(2)
		return
	results.store_line("id,boss,weapon,assist,seed,policy,result,ticks,hp,bhp,hits,echoes,echo_damage,breaks,chain,max_stun")
	replay.store_line("id,presses")
	for spec in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
		for weapon in 2:
			for assist in [false,true]:
				for pattern_seed in SEEDS:
					for policy in MODES:
						fight(spec,weapon,assist,pattern_seed,policy)
	results.close()
	replay.close()
	print("PRESSURE fights=",12*SEEDS.size()*MODES.size())
	quit()
