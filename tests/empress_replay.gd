extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const Driver = preload("res://tests/dragon_replay.gd")
const SEED := 2088

func _initialize():
	var args := OS.get_cmdline_user_args()
	var logbook:FileAccess
	if not args.is_empty():
		logbook = FileAccess.open(args[0],FileAccess.WRITE)
		if not logbook:
			quit(1)
			return
		logbook.store_line("seed,assist,tick,x,z,press,phase,move,left,hp,bhp,mirror,state,reflected,closed")
	var ok := sweep(4096)
	for guide in [false,true]:
		for seed_value in [SEED,73,954]:
			ok = fight(seed_value,guide,logbook) and ok
	if logbook: logbook.close()
	quit(0 if ok else 1)

# Independent projection matching the glass floor, including its two round ends.
static func distance(p:Vector3,a:Vector3,b:Vector3) -> float:
	var v := b-a
	var t := clampf((p-a).dot(v)/maxf(0.00001,v.length_squared()),0.0,1.0)
	return (p-a-v*t).length()

static func sweep(count:int) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var failures := 0
	for i in count:
		var d := Duel.new(i,Duel.EMPRESS)
		var m := d.mirrors
		d.phase = 1+i%2
		d.boss = Vector3.BACK.rotated(Vector3.UP,rng.randf_range(-PI,PI))*rng.randf_range(0,11.9)
		d.hero = Vector3.BACK.rotated(Vector3.UP,rng.randf_range(-PI,PI))*(12.0 if i%3==0 else rng.randf_range(0,12))
		for j in m.COUNT: m.broken[j] = (i & (2<<j))!=0
		if i%5==0: m.seal(false)
		var chosen := m.next_mirror()
		d.telegraph("prism")
		var valid := m.index==chosen and m.reflected==(chosen>=0 and m.closed<0)
		if chosen>=0:
			var reflected := d.face-2.0*d.face.dot(m.normal)*m.normal
			var aim := (d.hero-d.end).normalized()
			var cast := (m.tip-d.end).normalized()
			valid = valid and d.end==m.sites[chosen] and absf(m.tip.length()-d.RADIUS)<0.001
			valid = valid and cast.distance_to(reflected)<0.001 and cast.distance_to(aim.rotated(Vector3.UP,m.turn))<0.001
			valid = valid and is_equal_approx(absf(m.turn),m.TURN if d.phase==2 else 0.0)
		else:
			valid = valid and absf(d.end.length()-d.RADIUS)<0.001 and d.caught()
		for segment in [[d.origin,d.end],[d.end,m.tip]]:
			var mid:Vector3 = segment[0].lerp(segment[1],0.5)
			var side:Vector3 = (segment[1]-segment[0]).normalized().cross(Vector3.UP)
			for offset in [-1.01,-0.99,0.0,0.99,1.01]:
				var p:Vector3 = mid+side*offset
				var gap := distance(p,d.origin,d.end)
				if m.reflected: gap = minf(gap,distance(p,d.end,m.tip))
				if d.covered(p,d.HERO_RADIUS)!=(gap<=d.width+d.HERO_RADIUS): valid = false
		if not valid:
			if failures<3: print("M02 invalid route ",i," hero=",d.hero," pivot=",d.end," tip=",m.tip)
			failures += 1
	print("M02 routes=",count," probes=",count*10," failures=",failures)
	return failures==0

static func state(d:Duel) -> Array:
	var m := d.mirrors
	return [d.hero,d.boss,d.phase,d.move,d.left,d.hp,d.bhp,d.action,d.state,d.outcome,d.events.duplicate(),
		d.origin,d.end,m.index,m.tip,m.normal,m.reflected,m.closed,m.broken.duplicate()]

static func fight(seed_value:int,guide:bool,logbook:FileAccess=null) -> bool:
	var d := Duel.new(seed_value,Duel.EMPRESS)
	d.assist = guide
	var frames := []
	var expected := []
	while d.outcome=="" and d.ticks<18000:
		var axis := d.toward() if d.ground(d.hero).distance_to(d.boss)>1.75 else Vector3.ZERO
		var press := Driver.command(d)
		frames.append([axis,press])
		d.step(axis,press)
		expected.append(state(d))
		if logbook:
			logbook.store_line("%d,%d,%d,%.9f,%.9f,%s,%d,%s,%d,%d,%d,%d,%s,%d,%d"%[seed_value,int(guide),d.ticks,axis.x,axis.z,press,d.phase,d.move,d.left,d.hp,d.bhp,d.mirrors.index,d.state,int(d.mirrors.reflected),d.mirrors.closed])
	var replay := Duel.new(seed_value,Duel.EMPRESS)
	replay.assist = guide
	for i in frames.size():
		replay.step(frames[i][0],frames[i][1])
		if state(replay)!=expected[i]:
			print("M02 mismatch at ",i+1)
			return false
	print("M02 seed=",seed_value," assist=",guide," result=",d.outcome," replay=",d.ticks," hp=",d.hp," bhp=",d.bhp," phase=",d.phase)
	return d.outcome=="won" and d.phase==2
