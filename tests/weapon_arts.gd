extends SceneTree
const Duel = preload("res://game/core/duel.gd")
const Orbit = preload("res://game/art/orbit.gd")
var cases := 0
var faults := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,reason:String):
	if not ok:
		faults += 1
		printerr("FAIL ",reason)

func guarded(spec=Duel.KNIGHT,weapon:=0,assist:=false) -> Duel:
	var d := Duel.new(2088,spec)
	check(d.equip([weapon,0,0,0,0]),"equip")
	d.assist = assist
	d.hero.z = -1.4
	d.energy = 100
	d.step(Vector3.ZERO,"parry",true)
	for i in 14: d.step(Vector3.ZERO,"",true)
	check(d.guard,"guard established")
	return d

func strike(spec,weapon:int,assist:bool,art:String):
	var d := guarded(spec,weapon,assist)
	var info := d.attack_data(art)
	var label := "%s %d %s %s"%[spec.id,weapon,assist,art]
	var price := 20 if art=="comet" else 45
	var press := "light" if art=="comet" else "heavy"
	var hits := 0
	d.step(Vector3.LEFT,press,true)
	check(d.action==art and not d.guard and d.invul==0,label+" startup")
	for i in info[1]+6:
		for e in d.events:
			if e.id=="hit":
				hits += 1
				check(d.age==info[0] and e.action==art,label+" contact")
		check(d.energy==100-price,label+" single payment")
		d.step()
	check(hits==1 and d.bhp==d.MAX_BOSS-info[3] and d.stagger==info[4],label+" damage")
	if weapon==1 and art=="comet": check(d.hero.x< -0.7,label+" steer left")
	check(d.action=="idle",label+" recovery")
	cases += 1

func inputs():
	var d := guarded()
	d.energy = 44
	d.step(Vector3.ZERO,"heavy",true)
	check(d.guard and d.energy==44 and d.queued=="","insufficient energy")
	d.energy = 45
	d.step(Vector3.ZERO,"heavy",true)
	check(d.action=="tide" and d.energy==0,"exact cost")
	d = guarded()
	d.counter = 20
	d.step(Vector3.ZERO,"light",true)
	check(d.action=="counter" and d.energy==100,"counter takes priority")
	d = guarded()
	d.begin("shift",30)
	d.step(Vector3.ZERO,"light",true)
	check(d.guard and d.energy==100 and d.queued=="","phase shift")
	d = guarded()
	d.hero.z = 9.0
	d.step(Vector3.ZERO,"light",true)
	for i in 25: d.step()
	check(d.energy==80 and d.landed==0,"miss")
	d = guarded()
	d.step(Vector3.ZERO,"light",false)
	for i in 6: d.step()
	check(d.action=="light1" and d.energy==100,"guard released")
	d = guarded()
	d.freeze = 2
	d.step(Vector3.ZERO,"heavy",true)
	d.step()
	d.step()
	check(d.action=="tide" and d.energy==55,"buffered during hit stop")
	d.hurt(3,false)
	for i in 22: d.step()
	check(d.energy==55 and d.landed==0,"interrupted before hit")
	d = Duel.new(2088)
	d.energy = 100
	d.step(Vector3.ZERO,"parry",true)
	for i in 7: d.step(Vector3.ZERO,"",true)
	d.step(Vector3.ZERO,"light",true)
	for i in 12: d.step(Vector3.ZERO,"",true)
	check(d.energy==100 and d.action!="comet","early swing stays ordinary")

func camera():
	var cam := Orbit.new()
	root.add_child(cam)
	for mode in ["normal","calm","reduced","free","far","wind"]:
		var d := guarded()
		d.locked = mode!="free"
		if mode=="far": d.hero.z = 9.0
		if mode=="wind": d.telegraph("lance")
		cam.calm = mode=="calm"
		cam.reduced = mode=="reduced"
		cam.follow(d,1.0/60,false,true)
		var heading := cam.yaw
		d.step(Vector3.ZERO,"heavy",true)
		for i in 10:
			cam.follow(d,1.0/60,false)
			d.step()
		check((cam.framing.length()>0.01)==(mode=="normal"),"framing "+mode)
		check(is_equal_approx(heading,cam.yaw),"control yaw "+mode)
		d.start("hurt")
		for i in 24: cam.follow(d,1.0/60,false)
		check(cam.framing.length()<0.001,"release "+mode)
	cam.free()

func run():
	for spec in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
		for weapon in 2:
			for assist in [false,true]:
				for art in ["comet","tide"]: strike(spec,weapon,assist,art)
	inputs()
	camera()
	print("WEAPON_ARTS cases=",cases," faults=",faults)
	quit(1 if faults else 0)
