extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const Driver = preload("res://tests/dragon_replay.gd")
const SEED := 2088

static func ticks(d,frames:int,press:="",axis:=Vector3.ZERO):
	for i in frames: d.step(axis,press if i==0 else "")

static func sample(weapon:int,id:int,spec:Duel.EncounterSpec) -> Duel:
	var d := Duel.new(SEED,spec)
	d.equip([weapon,id if id<=6 else 0,0,id if id>6 else 0,0])
	return d

# Each pair needs an observable benefit and a limiting case. Isolated fixtures
# pin the timing of the contact. Full matches below never edit the duel state.
static func probe(weapon:int,id:int) -> Array:
	var d = sample(weapon,id,Duel.KNIGHT)
	var useful := false
	var limited := false
	match id:
		1:
			var origin:Vector3 = d.hero
			ticks(d,14,"jump",Vector3.RIGHT)
			d.step(Vector3.ZERO,"skill1")
			useful = d.hero.is_equal_approx(origin)
			var late = sample(weapon,id,Duel.KNIGHT)
			late.left = 240
			ticks(late,121,"jump",Vector3.RIGHT)
			var before:Vector3 = late.hero
			late.step(Vector3.ZERO,"skill1")
			limited = before==late.hero and before.distance_to(origin)>1
		2:
			d.echoes.append("cleave")
			d.step(Vector3.ZERO,"skill1")
			limited = d.echoes==["cleave"] and d.action=="idle"
			d.echoes.append("fall")
			d.step(Vector3.ZERO,"skill1")
			useful = d.echoes==["fall","cleave"] and d.action!="idle"
		3:
			d.step(Vector3.ZERO,"skill1")
			limited = d.hero.y==0 and d.action=="idle"
			ticks(d,15,"jump")
			var height:float = d.hero.y
			ticks(d,21,"skill1")
			useful = height>0.72 and is_equal_approx(d.hero.y,height)
			d.step(Vector3.ZERO,"skill1")
			limited = limited and not is_equal_approx(d.hero.y,height)
		4:
			var origin:Vector3 = d.hero
			d.step(Vector3.RIGHT,"skill1")
			limited = d.hero.distance_to(origin)<=d.RUN_STEP+0.001
			d.echoes.append("fall")
			ticks(d,8,"skill1",Vector3.RIGHT)
			useful = d.echoes.is_empty() and d.hero.x>1.5 and d.invul==0 and d.dash_cd==0
		5:
			d = sample(weapon,id,Duel.DRAGON)
			d.furnace.axis = Vector3.BACK
			d.furnace.sectors = 1
			d.furnace.burning = 31
			var hot:bool = d.furnace.hot(d.hero,d.HERO_RADIUS)
			d.step(Vector3.ZERO,"skill1")
			useful = hot and not d.furnace.hot(d.hero,d.HERO_RADIUS) and d.furnace.burning>0
			var cold = sample(weapon,id,Duel.EMPRESS)
			cold.telegraph("prism")
			cold.step(Vector3.ZERO,"skill1")
			limited = cold.mirrors.reflected and not cold.mirrors.broken.has(true)
		6:
			d = sample(weapon,id,Duel.EMPRESS)
			d.step(Vector3.ZERO,"skill1")
			limited = not d.mirrors.broken.has(true) and d.action=="idle"
			d.hero = d.mirrors.sites[2]*0.71
			ticks(d,18,"skill1")
			useful = d.mirrors.broken[2] and d.stagger==0 and d.bhp==d.MAX_BOSS
		7:
			for move in ["cleave","lance","ring"]:
				d.move = move
				d.collect()
			useful = d.counter>41
			limited = d.echoes==["lance","ring"]
		8:
			d.echoes.assign(["cleave","lance","ring"])
			d.move = "fall"
			d.collect()
			var first:int = d.energy
			d.collect()
			useful = first>6
			limited = d.energy==first+6
		9:
			d.hero = d.boss+Vector3.BACK*2.65
			d.left = 180
			d.step(Vector3.ZERO,"jump")
			for cut in ["air1","air2"]:
				ticks(d,d.attack_data(cut)[1]+2,"light")
			ticks(d,18,"dash",d.toward())
			ticks(d,8,"heavy")
			useful = d.landed==3 and d.dash_cd==12 and d.action=="plunge"
			var miss = sample(weapon,id,Duel.KNIGHT)
			miss.hero.y = 2
			miss.air_count = 2
			miss.dash_cd = 25
			ticks(miss,8,"heavy")
			limited = miss.landed==0 and miss.dash_cd==17
		10:
			d.hero = d.boss+Vector3.BACK*2
			d.energy = 100
			ticks(d,18,"totality")
			useful = d.stagger>64
			var far = sample(weapon,id,Duel.KNIGHT)
			far.energy = 100
			ticks(far,18,"totality")
			limited = far.stagger==64
		11:
			d = sample(weapon,id,Duel.EMPRESS)
			d.telegraph("frost")
			d.parry_cd = 28
			ticks(d,6,"echo")
			useful = d.echoes.is_empty() and d.left>60 and d.parry_cd==22
			var dry = sample(weapon,id,Duel.EMPRESS)
			dry.telegraph("prism")
			ticks(dry,6,"echo")
			limited = dry.left==78 and dry.mirrors.reflected
		12:
			d.phase = 2
			d.hp = 63
			for attempt in 2:
				d.action = "idle"
				d.freeze = 0
				d.hero = Vector3(0,0,7)
				d.boss = Vector3(0,0,-4)
				d.telegraph("twin")
				d.left = 1
				d.step()
				ticks(d,d.left)
				d.left = 1
				d.step()
				d.echoes.append("cleave")
				var hp:int = d.hp
				ticks(d,6,"echo")
				if attempt==0: useful = d.hp>hp and d.hits==0
				else: limited = d.hp==hp
	return [useful,limited]

static func state(d:Duel) -> Array:
	var snapshot := [d.ticks,d.hero,d.boss,d.phase,d.move,d.left,d.hp,d.bhp,d.stagger,d.action,d.age,d.state,
		d.outcome,d.energy,d.echoes.duplicate(),d.events.duplicate(),d.dash_cd,d.parry_cd,d.invul,d.freeze]
	if d.furnace: snapshot.append_array([d.furnace.axis,d.furnace.cool,d.furnace.burning])
	if d.mirrors: snapshot.append_array([d.mirrors.index,d.mirrors.tip,d.mirrors.closed,d.mirrors.reflected,d.mirrors.broken.duplicate()])
	return snapshot

static func fight(spec,guide:bool,weapon:int,logbook:FileAccess=null) -> bool:
	var d := Duel.new(SEED,spec)
	d.assist = guide
	d.equip([weapon,0,0,0,0])
	var frames := []
	var expected := []
	while d.outcome=="" and d.ticks<18000:
		var axis := d.toward() if d.ground(d.hero).distance_to(d.boss)>1.75 else Vector3.ZERO
		var press := Driver.command(d)
		frames.append([axis,press])
		d.step(axis,press)
		expected.append(state(d))
		if logbook:
			logbook.store_line("%s,%d,%d,%.9f,%.9f,%s,%d,%s,%d,%d,%d,%d,%s,%s,%d,%d,%d"%[spec.id,int(guide),d.ticks,axis.x,axis.z,press,d.phase,d.move,d.left,d.hp,d.bhp,d.stagger,d.state,d.action,d.age,d.energy,d.echoes.size()])
	var replay := Duel.new(SEED,spec)
	replay.assist = guide
	replay.equip([weapon,0,0,0,0])
	for i in frames.size():
		replay.step(frames[i][0],frames[i][1])
		if state(replay)!=expected[i]:
			print("M03 mismatch at ",i+1)
			return false
	print("M03 weapon=",weapon," boss=",spec.id," assist=",guide," result=",d.outcome," ticks=",d.ticks," hp=",d.hp," phase=",d.phase)
	return d.outcome=="won" and d.phase==2

func _initialize():
	var args := OS.get_cmdline_user_args()
	var matrix:FileAccess
	if not args.is_empty():
		matrix = FileAccess.open(args[0]+"/matrix.csv",FileAccess.WRITE)
		if not matrix:
			quit(1)
			return
		matrix.store_line("weapon,skill,benefit,limit")
	var failures := 0
	for weapon in 2:
		var logbook:FileAccess
		if matrix:
			var name := "dual" if weapon==1 else "single"
			logbook = FileAccess.open(args[0]+"/"+name+".csv",FileAccess.WRITE)
			if not logbook:
				quit(1)
				return
			logbook.store_line("boss,assist,tick,x,z,press,phase,move,left,hp,bhp,stagger,state,action,age,energy,seals")
		for id in range(1,13):
			var result := probe(weapon,id)
			if matrix: matrix.store_line("%d,%02d,%s,%s"%[weapon,id,result[0],result[1]])
			if result!=[true,true]:
				failures += 1
				print("M03 mismatch skill=",id," weapon=",weapon," benefit/limit=",result)
		for spec in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
			for guide in [false,true]:
				if not fight(spec,guide,weapon,logbook): failures += 1
		if logbook: logbook.close()
	if matrix: matrix.close()
	print("M03 pairs=24 fights=12 failures=",failures)
	quit(0 if failures==0 else 1)
