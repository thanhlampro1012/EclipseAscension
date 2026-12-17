extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const SEED := 2088

# Optional output path after --. Replay consumes recorded world-space inputs,
# without touching a profile or overriding life, phase, cooldowns or time.
func _initialize():
	var args := OS.get_cmdline_user_args()
	var logbook:FileAccess
	if not args.is_empty():
		logbook = FileAccess.open(args[0],FileAccess.WRITE)
		if not logbook:
			quit(1)
			return
		logbook.store_line("seed,assist,tick,x,z,press,phase,move,left,hp,bhp,heat,state")
	var ok := sweep(2000)
	for guide in [false,true]:
		for seed_value in [SEED,73,954]:
			ok = fight(seed_value,guide,logbook) and ok
	if logbook: logbook.close()
	quit(0 if ok else 1)

static func run_to_exit(d) -> bool:
	var path = d.furnace
	var planned:int = d.left
	var target:Vector3 = path.escape
	for tick in planned:
		var axis := Vector3.ZERO
		if tick>=10:
			if path.lead!=Vector3.ZERO and tick<10+path.LEAD_TICKS:
				axis = path.lead
			else:
				axis = (target-d.hero).normalized() if d.hero.distance_to(target)>d.RUN_STEP*0.5 else Vector3.ZERO
		d.step(axis)
	var margin:float = path.CLEARANCE+d.HERO_RADIUS
	return (d.hp==d.MAX_HP and d.hero.distance_to(target)<0.07 and d.state=="recover"
		and not d.covered(d.hero,margin) and not path.hot(d.hero,margin)
		and d.hero.length()<=d.RADIUS-margin and d.boss.distance_to(d.hero)>=d.BOSS_RADIUS+margin)

static func sweep(positions:int) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var turns := 0
	var n := 0
	var failures := 0
	for i in positions:
		var r := 12.0 if i%4<2 else rng.randf_range(0,12)
		var foot := Vector3.BACK.rotated(Vector3.UP,rng.randf_range(-PI,PI))*r
		var boss := (foot+Vector3.BACK.rotated(Vector3.UP,rng.randf_range(-PI,PI))*rng.randf_range(1.08,22)).limit_length(12)
		if foot.distance_to(boss)<1.08: boss = foot-foot.normalized()*1.1
		for id in Duel.DRAGON.selector.MOVES:
			var d := Duel.new(i,Duel.DRAGON)
			d.phase = 1+i%2
			d.hero = foot
			d.boss = boss
			d.telegraph(id)
			n += 1
			if d.furnace.lead!=Vector3.ZERO: turns += 1
			if d.furnace.sectors!=(d.phase if id=="breath" else 0) or not run_to_exit(d):
				if failures<3: print("blocked ",id," ",i," ",foot," ",boss)
				failures += 1
	print("M01 routes=",n," rim_turns=",turns," blocked=",failures)
	return failures==0

static func command(d:Duel) -> String:
	if d.freeze>0 or d.state=="shift": return ""
	if d.state=="wind":
		var wave:bool = d.moves[d.move].kind=="circle"
		if wave and d.left==23: return "jump"
		if not wave and d.left==4: return "parry"
		if d.left<44: return ""
	if d.action!="idle": return ""
	if not d.echoes.is_empty(): return "echo"
	if d.energy>=100: return "totality"
	if d.counter>0: return "light"
	return "heavy" if d.ground(d.hero).distance_to(d.boss)<3.1 else ""

static func state(d:Duel) -> Array:
	return [d.hero,d.boss,d.phase,d.move,d.left,d.hp,d.bhp,d.furnace.burning,d.furnace.axis,d.furnace.cool,d.action,d.state,d.outcome,d.events.duplicate()]

static func fight(seed_value:int,guide:bool,logbook:FileAccess=null) -> bool:
	var d := Duel.new(seed_value,Duel.DRAGON)
	d.assist = guide
	var frames := []
	var expected := []
	while d.outcome=="" and d.ticks<18000:
		var axis := d.toward() if d.ground(d.hero).distance_to(d.boss)>1.75 else Vector3.ZERO
		var press := command(d)
		frames.append([axis,press])
		d.step(axis,press)
		expected.append(state(d))
		if logbook:
			logbook.store_line("%d,%d,%d,%.9f,%.9f,%s,%d,%s,%d,%d,%d,%d,%s"%[seed_value,int(guide),d.ticks,axis.x,axis.z,press,d.phase,d.move,d.left,d.hp,d.bhp,d.furnace.burning,d.state])
	var replay := Duel.new(seed_value,Duel.DRAGON)
	replay.assist = guide
	for i in frames.size():
		replay.step(frames[i][0],frames[i][1])
		if state(replay)!=expected[i]:
			print("M01 mismatch at ",i+1)
			return false
	print("M01 seed=",seed_value," assist=",guide," result=",d.outcome," replay=",d.ticks," hp=",d.hp," bhp=",d.bhp," phase=",d.phase)
	return d.outcome=="won" and d.phase==2
