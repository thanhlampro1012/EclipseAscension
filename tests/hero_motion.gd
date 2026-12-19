extends SceneTree

# Isolate the animation from root movement and compare both sockets, including
# the trailing hand. The action clock is sampled from rest through the idle exit.
const Duel = preload("res://game/core/duel.gd")
const Vessel = preload("res://game/art/vessel.gd")
var faults := 0
var cases := 0
var trace:FileAccess

func _initialize():
	call_deferred("run")

func run():
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		if FileAccess.file_exists(args[0]):
			quit(2)
			return
		trace = FileAccess.open(args[0],FileAccess.WRITE)
		if not trace:
			quit(2)
			return
		trace.store_line("weapon,action,age,contact,hand,tip,wrist,turn,tip_x,tip_y,tip_z,foot")
	var hero := Vessel.new()
	root.add_child(hero)
	for dual in [false,true]:
		hero.equip_twins(dual)
		for action in Duel.ATTACKS.keys()+["shatter"]: probe(hero,action)
		for action in ["hurt","dash","slip","parry"]: recovery(hero,action)
	hero.free()
	if trace: trace.close()
	print("HERO_MOTION cases=",cases," faults=",faults)
	quit(1 if faults else 0)

func check(ok:bool,label:String):
	if ok: return
	faults += 1
	if faults<10: printerr("FAIL ",label)

func recovery(hero:Vessel,action:String):
	var d := Duel.new(2088)
	var duration:int = {"hurt":14,"dash":18,"slip":8,"parry":19}[action]
	var last := Vector3.ZERO
	var first := Vector3.ZERO
	for age in range(duration-3,duration+1):
		d.action = action if age<duration else "idle"
		d.age = age if age<duration else 0
		hero.pose(d,0)
		var tip := hero.sword.to_global(Vector3(0.13,1.13,0) if hero.dual else Vector3.UP*1.56)
		if age==duration-3: first = tip
		if age==duration:
			check(last.distance_to(tip)<0.28 and first.distance_to(tip)>last.distance_to(tip),action+" eases to idle")
		last = tip

func probe(hero:Vessel,action:String):
	cases += 1
	var d := Duel.new(2088)
	d.weapon = Duel.WeaponSpec.DUAL if hero.dual else Duel.WeaponSpec.SINGLE
	var data:Array = [8,18] if action=="shatter" else d.attack_data(action)
	var grips := [hero.twins[0],hero.twins[1]] if hero.dual else [hero.procedural_grip]
	var end := Vector3(0.13,1.13,0) if hero.dual else Vector3.UP*1.56
	var last := []
	var foot := []
	var label := str(d.weapon)+" "+action
	for frame in range(data[1]+1):
		d.ticks = frame
		d.action = "idle" if frame==0 or frame==data[1] else action
		d.age = 0 if d.action=="idle" else frame
		hero.pose(d,frame/60.0)
		var drift := 0.0
		for i in 2:
			var ankle:Vector3 = hero.ankles[i].global_position
			if frame==0: foot.append(ankle)
			drift = maxf(drift,ankle.distance_to(foot[i]))
		check(drift<0.005,label+" feet planted")
		for i in grips.size():
			var grip:Node3D = grips[i]
			var pose := grip.global_transform
			var tip := pose*end
			if frame==0:
				last.append(pose)
			var prev:Transform3D = last[i]
			var step := tip.distance_to(prev*end)
			var hand := pose.origin.distance_to(prev.origin)
			var turn := rad_to_deg(prev.basis.y.angle_to(pose.basis.y))
			check(tip.is_finite() and tip.y>=0,label+" floor "+str(frame))
			check(step<1.2 and hand<0.4 and turn<38.0,label+" abrupt swing "+str(frame))
			if frame==data[0] and grip==hero.sword:
				check(pose.basis.y.dot(d.facing)>0.7,label+" faces target at impact")
			if frame==data[1]: check(step<0.18,label+" smooth recovery")
			if trace:
				trace.store_csv_line(PackedStringArray([d.weapon,action,frame,data[0],i,step,hand,turn,tip.x,tip.y,tip.z,drift]))
			last[i] = pose
		if frame==data[0]:
			# A repeated evaluation of the held frame must not integrate a second pose.
			hero.pose(d,frame/60.0)
			for i in grips.size(): check(grips[i].global_transform.is_equal_approx(last[i]),label+" hold")
