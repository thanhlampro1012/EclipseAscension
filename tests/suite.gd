extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const Profile = preload("res://game/core/profile.gd")
var checks := 0
var fails := 0

func check(ok:bool,label:String):
	checks += 1
	if not ok:
		fails += 1
		printerr("FAIL ",label)
	else: print("PASS ",label)

func setup(id:String,remaining:int):
	var d := Duel.new()
	d.boss = Vector3.ZERO
	d.hero = Vector3(0,0,2)
	d.telegraph(id)
	d.left = remaining
	return d

func run_ticks(d,frames:int,cmd:="",hold:=false):
	for i in frames: d.step(Vector3.ZERO,cmd if i==0 else "",hold)

func windows():
	for t in [1,9,10,13,14]:
		for guide in [true,false]:
			var d = setup("cleave",t)
			d.assist = guide
			run_ticks(d,t,"parry")
			check((d.parries==1)==(t<=(13 if guide else 9)),"parry %d guide %s" % [t,guide])
	for t in [1,6,7,14,15]:
		var d = setup("fall",t)
		d.width = 8
		run_ticks(d,t,"dash")
		check((d.dodges==1)==(t<=6) and (d.hp==100)==(t<=14),"dash %d" % t)
	var d = setup("cleave",10)
	run_ticks(d,10,"parry",true)
	check(d.hp==95,"late guard chip")
	d = setup("ring",1)
	run_ticks(d,1,"parry",true)
	check(d.hp==77,"ring defeats guard")
	d = setup("ring",13)
	run_ticks(d,13,"jump")
	check(d.hp==100 and d.echoes==["ring"],"jump over wave steals seal")
	d = setup("fall",1)
	d.hero.x += 3.0
	run_ticks(d,1)
	check(d.hp==100,"ground seal locked")
	d = setup("lance",1)
	d.hero.x = d.width+d.HERO_RADIUS-0.001
	check(d.caught(),"capsule inside edge")
	d.hero.x += 0.002
	check(not d.caught(),"capsule outside edge")
	d = setup("cleave",1)
	run_ticks(d,1,"parry")
	run_ticks(d,7,"light")
	check(d.action=="counter","counter buffered during freeze")
	d = setup("twin",1)
	run_ticks(d,14)
	check(d.move=="return" and d.state=="wind","twin retargets with new warning")
	d = setup("twin",1)
	run_ticks(d,20,"parry")
	check(d.state=="recover","parry cancels follow-up")
	d = setup("twin",1)
	run_ticks(d,13,"dash")
	check(d.dodges==1 and d.move=="return" and d.state=="wind" and d.left==d.Knight.MOVES["return"].wind,"perfect dodge preserves full follow-up warning")

func boundaries():
	for guide in [false,true]:
		for t in [1,6,7,9,10,14,15]:
			var d = setup("ring",t)
			d.assist = guide
			run_ticks(d,t,"dash")
			check((d.dodges==1)==(t<=(9 if guide else 6)) and d.hp==(100 if t<=14 else (85 if guide else 77)),"wave dash %d guide %s" % [t,guide])
	for remaining in [7,8]:
		var d = setup("fall",120)
		d.start("heavy")
		d.age = d.ATTACKS.heavy[1]-remaining
		d.freeze = 2
		d.step(Vector3.ZERO,"jump")
		d.step(Vector3.ZERO,"light")
		check(d.expiry==8 and d.queued=="light","latest command survives hit stop %d" % remaining)
		run_ticks(d,remaining+1)
		check(d.action==("light1" if remaining==7 else "idle") and d.queued=="","buffer expires after 8 active ticks %d" % remaining)
	var edges := true
	for i in 8:
		var dir := Vector3.BACK.rotated(Vector3.UP,i*PI/4)
		for id in Duel.Knight.MOVES:
			var d = Duel.new()
			d.boss = Vector3.ZERO
			d.hero = dir*4
			d.telegraph(id)
			for delta in [-0.001,0.001]:
				var r:float = d.width+d.HERO_RADIUS+delta
				for point in [d.origin-dir*r,d.end+dir*r,(d.origin+d.end)*0.5+dir.cross(Vector3.UP)*r]:
					d.hero = point
					edges = edges and d.caught()==(delta<0)
	check(edges,"288 capsule and disc boundary samples at +/-1 mm")
	for gap in [0.0,0.001]:
		var d = setup("fall",120)
		d.hero = Vector3(0,gap,11.999)
		d.boss = Vector3(0,0,10)
		d.vy = -4.0
		run_ticks(d,45,"heavy")
		check(d.hero.y==0 and d.vy==0 and d.air_count==0 and d.landed==1 and d.bhp==d.MAX_BOSS-(7 if gap==0 else 8),"landing K hits once at %.3f m" % gap)
	var d = setup("fall",120)
	run_ticks(d,1,"jump")
	var flight:float = d.vy
	run_ticks(d,1,"jump")
	check(d.vy<flight and d.hero.y>0,"second jump cannot reset velocity")
	for hp in [2,577,578]:
		d = setup("twin",5)
		d.hp = 1
		d.bhp = hp
		d.stagger = 98
		run_ticks(d,5,"light")
		var expected:String = {2:"won",577:"shift",578:"break"}[hp]
		check(d.hits==0 and d.hp==1 and d.bhp==hp-2 and (d.outcome=="won" if hp==2 else d.state==expected),"same-tick priority "+expected)
		if hp==577:
			d.energy=100
			d.echoes.append("ring")
			run_ticks(d,18)
			run_ticks(d,10,"totality")
			run_ticks(d,10,"echo")
			check(d.phase==2 and d.state=="shift" and d.energy==100 and d.echoes==["ring"] and d.hits==0,"shift cancels old hit and preserves E and Q")
	d = setup("twin",18)
	d.energy=100
	d.bhp=639
	run_ticks(d,18,"totality")
	check(d.bhp==575 and d.phase==2 and d.state=="shift" and d.energy==0 and d.hits==0,"Q contact at phase threshold cancels twin")
	d = setup("fall",120)
	d.energy=99
	run_ticks(d,8,"totality")
	check(d.energy==99 and d.action=="idle" and d.queued=="","Q denied below 100")
	for id in ["cleave","fall","ring","lance"]:
		d.move=id
		d.collect()
	check(d.echoes==["fall","ring","lance"] and d.energy==100,"fourth seal evicts oldest")
	d.hp=99
	for id in ["lance","ring","fall"]:
		run_ticks(d,34,"echo")
		check(d.held_echo==id and d.hp==(100 if id=="fall" else 99),"return newest seal and cap health "+id)

func combat_feedback():
	for air in [false,true]:
		var frames := 4 if air else 5
		var duel = setup("lance" if air else "cleave",frames)
		if air: duel.hero.y=1.5
		run_ticks(duel,frames,"light")
		var source := ""
		for e in duel.events:
			if e.id=="hit": source=e.get("action","")
		check(duel.action=="hurt" and source==("air1" if air else "light1") and duel.landed==1 and duel.hits==1,"trade keeps both hit counts and attack identity, air="+str(air))
	var d = setup("ring",1)
	d.hp=22
	d.training=true
	d.ticks=898
	run_ticks(d,1)
	check(d.hp==1 and d.rescue_tick==899 and d.rescue_move=="ring" and d.events.back().text.contains("−21"),"first training rescue records the wave and actual HP lost")
	run_ticks(d,40)
	d.telegraph("cleave")
	d.left=1
	run_ticks(d,1)
	check(d.hp==1 and d.hits==2 and d.rescue_tick==899 and d.rescue_move=="ring" and d.last_hit=="cleave" and not d.events.back().text.contains("−"),"later training hits preserve first rescue without fake damage")
	d = setup("ring",1)
	d.hp=24
	d.training=true
	run_ticks(d,1)
	check(d.hp==1 and d.rescue_move=="","landing exactly on 1 HP needs no rescue")
	d = setup("cleave",1)
	d.training=true
	d.hp=6
	run_ticks(d,1,"",true)
	check(d.hp==1 and d.rescue_move=="" and d.events.back().text.contains("Đỡ"),"guard reduces damage before the rescue check")
	d = setup("ring",1)
	d.hp=23
	run_ticks(d,1)
	check(d.outcome=="lost" and d.rescue_move=="","lethal wave ends a regular match")
	d = setup("twin",17)
	d.phase=2
	d.bhp=2
	run_ticks(d,17,"heavy")
	check(d.landed==1 and d.hits==0 and d.events[1].id=="hit" and d.events[1].text=="2" and d.freeze==5,"finisher reports remaining HP but keeps heavy hit stop")
	for hp in [80,99,100]:
		d = setup("fall",120)
		d.hp=hp
		d.echoes.append("fall")
		run_ticks(d,6,"echo")
		var healed := ""
		for e in d.events:
			if e.id in ["heal","perfect"]: healed+=e.id+e.text
		check(healed=={80:"heal+14",99:"heal+1",100:""}[hp] and d.hp==mini(100,hp+14) and d.dodges==0 and d.landed==1,"meteor reports only restored HP at "+str(hp))

func abilities():
	var d = setup("fall",120)
	run_ticks(d,1,"jump")
	run_ticks(d,16,"light")
	check(d.air_count==1 and d.bhp==d.MAX_BOSS-3 and d.hero.y>0,"air 1")
	run_ticks(d,17,"light")
	check(d.air_count==2 and d.bhp==d.MAX_BOSS-7,"air 2")
	run_ticks(d,12,"heavy")
	check(d.hero.y==0 and d.bhp==d.MAX_BOSS-15,"plunge contact and landing")
	d = setup("fall",120)
	d.echoes.assign(["ring","fall","lance"])
	d.hp = 50
	run_ticks(d,34,"echo")
	check(d.bhp==d.MAX_BOSS-17,"return line during windup")
	run_ticks(d,34,"echo")
	check(d.hp==64,"meteor healing")
	run_ticks(d,8,"echo")
	check(d.state=="break" and d.echoes.is_empty(),"ring breaks posture")
	d = setup("fall",120)
	d.energy=100
	run_ticks(d,19,"totality")
	check(d.energy==0 and d.bhp==d.MAX_BOSS-64,"ultimate spends once")
	d.bhp=576
	d.damage_boss(10,10)
	var hp = d.bhp
	d.damage_boss(50,5)
	check(d.phase==2 and d.state=="shift" and d.bhp==hp,"phase boundary immunity")
	d = setup("fall",120)
	d.locked = false
	d.facing = Vector3.BACK
	run_ticks(d,7,"light")
	check(d.bhp==d.MAX_BOSS,"free aim back miss")
	d = setup("fall",120)
	run_ticks(d,5,"heavy")
	run_ticks(d,1,"dash")
	check(d.action=="heavy","early cancel denied")
	run_ticks(d,21)
	run_ticks(d,1,"dash")
	check(d.action=="dash","recovery cancel allowed")
	d = setup("cleave",1)
	d.training=true
	d.hp=2
	run_ticks(d,1)
	check(d.hp==1 and d.outcome=="","training survives")
	d = Duel.new()
	run_ticks(d,3500)
	check(d.outcome=="lost","idle defeat")
	d = Duel.new(0)
	var returned := 0
	for i in 8000:
		var cmd := ""
		if d.state=="wind" and d.left==5: cmd = "dash" if d.move=="ring" else "parry"
		elif d.action=="idle" and d.state!="shift" and (d.state!="wind" or d.left>30):
			if d.energy==100: cmd="totality"
			elif d.echoes.size(): cmd="echo"
			elif d.hero.distance_to(d.boss)<2.65: cmd="light"
		d.step(d.toward(),cmd)
		for e in d.events:
			if e.id=="echo": returned+=1
		if d.outcome!="": break
	print("scripted duel ticks=",d.ticks," hp=",d.hp," parries=",d.parries," echoes=",returned)
	check(d.outcome=="won" and d.phase==2 and d.parries>0 and returned>0,"input-only victory using parry and echo")

func repeated_attacks():
	for assist in [false,true]:
		for tactic in ["heavy","light","light+dash"]:
			var early := 0
			var active := true
			for pattern in 20:
				var d := Duel.new(pattern)
				d.assist = assist
				while d.ticks<90*60 and d.outcome=="":
					var cmd := ""
					if tactic=="light+dash" and d.state=="wind" and d.left==6 and d.caught():
						cmd = "dash"
					elif d.action=="idle" and d.hero.distance_to(d.boss)<2.65:
						cmd = "heavy" if tactic=="heavy" else "light"
					d.step(d.toward(),cmd)
				active = active and d.landed>0 and (tactic!="light+dash" or d.dodges>0)
				if d.outcome=="won" and d.ticks<90*60: early+=1
			check(active and early==0,"%s assist=%s wins before 90 s: %d/20" % [tactic,assist,early])

func boss_patterns():
	var sequences := {}
	var valid := true
	for pattern in 20:
		var d := Duel.new(pattern)
		var replay := Duel.new(pattern)
		var sequence := ""
		var previous := ""
		for phase in [1,2]:
			var size := 4 if phase==1 else 5
			for round_id in 3:
				var seen := {}
				for i in size:
					var move := d.patterns.choose(phase,2.0)
					valid = valid and move==replay.patterns.choose(phase,2.0) and move!=previous
					if round_id==0 and i==0: valid = valid and move==("cleave" if phase==1 else "twin")
					seen[move] = true
					previous = move
					sequence += move+"/"
				valid = valid and seen.size()==size and seen.has("ring") and (seen.has("twin") == (phase==2))
		sequences[sequence] = true
		for i in 10:
			var move := d.patterns.choose(2,5.01)
			valid = valid and move in ["lance","fall"] and previous!=move
			previous = move
	check(valid and sequences.size()>1,"seeded boss rounds replay, vary, avoid repeats and adapt at range")
	for early in [true,false]:
		var d = setup("cleave",1)
		run_ticks(d,1,"parry")
		run_ticks(d,25 if early else 73)
		run_ticks(d,6,"echo")
		check(d.bhp==d.MAX_BOSS-(25 if early else 9) and d.energy==26,"parry bonus only during recovery: "+str(early))

func persistence():
	var p := Profile.new()
	p.path = "user://test-"+str(Time.get_ticks_usec())+".cfg"
	p.fields.normal = 44
	check(p.store(),"first write")
	p.fields.normal = 33
	check(p.store() and p.load_profile() and p.fields.normal==33,"overwrite and reload")
	var f := FileAccess.open(p.path,FileAccess.WRITE)
	f.store_string("[profile]\nversion=2")
	f.close()
	check(p.load_profile() and p.fields.normal==44,"invalid version fallback")
	for bad in ["version=1",'version="1"',"version=1\nassist=17"]:
		f = FileAccess.open(p.path,FileAccess.WRITE)
		f.store_string("[profile]\n"+bad)
		f.close()
		p.fields.normal = 0
		check(p.load_profile() and p.fields.normal==44,"malformed profile uses backup: "+bad.split("\n")[-1])
	p.fields.guide = 31
	check(p.store() and p.load_profile() and p.fields.guide==31 and p.fields.normal==44,"save after recovery keeps independent records")
	var backup := ConfigFile.new()
	check(backup.load(p.path+".bak")==OK and p.valid(backup) and backup.get_value("profile","guide")==0,"invalid primary never replaces valid backup")
	for suffix in ["",".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(p.path+suffix))

func stress():
	var rng := RandomNumberGenerator.new()
	rng.seed = 9971
	var valid := true
	var d := Duel.new(9971)
	var cmds = ["dash","parry","echo","light","heavy","jump","totality"]
	var seen := {}
	for i in 60000:
		d.training = true
		d.step(Vector3(rng.randf_range(-1,1),0,rng.randf_range(-1,1)),cmds[rng.randi()%7] if i%9==0 else "")
		if d.state=="wind": seen[d.move]=true
		if not d.hero.is_finite() or d.ground(d.hero).length()>12.001 or d.hero.y<0 or d.boss.length()>12.001 or d.energy>100 or d.echoes.size()>3:
			valid=false
			break
		if d.outcome!="": d = Duel.new(i)
	check(valid,"60000 deterministic stress ticks")
	check(seen.size()==6,"all six patterns reached")

func in_view(cam:Camera3D, point:Vector3) -> bool:
	var uv := cam.unproject_position(point)/cam.get_viewport().get_visible_rect().size
	return not cam.is_position_behind(point) and uv.x>=0.05 and uv.x<=0.95 and uv.y>=0.1 and uv.y<=0.81

func camera_motion(a):
	for shot in ["dash","edge","lock"]:
		var worst_loss := 0
		var peak := 0.0
		var error := 0.0
		var visible := true
		var crossed := true
		for i in 8:
			var radial := Vector3.BACK.rotated(Vector3.UP,i*PI/4)
			for pitch in [0.085,0.26,0.98]:
				a.launch(true)
				var d = a.duel
				d.hero = radial*(1.92 if shot=="dash" else 11.99)
				d.boss = radial*{"dash":0.0,"edge":9.6,"lock":-11.5}[shot]
				d.telegraph("cleave" if shot=="dash" else "lance")
				a.cam.pitch = pitch
				a.refresh(0,true)
				if shot=="lock":
					a.handle(KEY_TAB)
					a.cam.rotate_view(Vector2(PI,0))
					a.refresh(0,true)
				var loss := 0
				var initial:float = a.cam.yaw
				for tick in 70:
					if tick==0: a.handle(KEY_SHIFT if shot=="dash" else KEY_SPACE)
					if tick==8 and shot=="lock": a.handle(KEY_TAB)
					var prior:float = a.cam.yaw
					a._physics_process(1.0/60)
					if not d.locked: continue
					peak = maxf(peak,absf(rad_to_deg(angle_difference(prior,a.cam.yaw))))
					visible = visible and in_view(a.cam,d.hero+Vector3.UP)
					loss = 0 if in_view(a.cam,d.boss+Vector3.UP*2) else loss+1
					worst_loss = maxi(loss,worst_loss)
					if shot=="dash" and tick==6:
						crossed = crossed and d.hero.dot(radial)<0 and absf(angle_difference(initial,a.cam.yaw))<0.001
					if tick==44:
						var dir:Vector3 = d.toward()
						error = maxf(error,absf(rad_to_deg(angle_difference(a.cam.yaw,atan2(-dir.x,-dir.z)))))
					if shot=="edge" and a.stage.relics[i].visible: visible = false
		print("camera ",shot," peak_deg=%.3f loss_ticks=%d error_deg=%.3f" % [peak,worst_loss,error])
		check(visible and crossed and peak<=8.01 and worst_loss<=21 and error<1.0,"24 dynamic camera cases: "+shot)

func jump_framing(a):
	var separation := 1.0
	var air_gap := 1.0
	var clean_arc := false
	var steady := true
	var settles := true
	for gap in [1.6,2.39,6.0]:
		for shot in ["jump","plunge","unlock","reduced","combo","combo_reduced"]:
			a.launch(true)
			var d = a.duel
			d.hero = Vector3.BACK*11.99
			d.boss = Vector3.BACK*(11.99-gap)
			d.telegraph("fall" if gap==6.0 else "lance")
			a.cam.reduced = shot.ends_with("reduced")
			a.cam.calm = true
			a.refresh(0,true)
			var start_x:float = a.cam.position.x
			for tick in 90:
				if tick==0: a.handle(KEY_SPACE)
				if shot.begins_with("combo") and tick in [17,32]: a.handle(KEY_J)
				if tick==21 and shot=="plunge": a.handle(KEY_K)
				if tick==21 and shot=="unlock": a.handle(KEY_TAB)
				var previous:float = a.cam.position.x
				a._physics_process(1.0/60)
				var shift:float = absf(a.cam.position.x-start_x)
				if tick==21 and shot=="plunge": steady = steady and d.action=="plunge"
				if tick==21 and shot=="unlock": steady = steady and not d.locked
				steady = steady and absf(a.cam.position.x-previous)<=0.126
				if gap==6.0 or a.cam.reduced: steady = steady and shift<0.001
				if shot.begins_with("combo"):
					if gap==1.6 and shot=="combo" and d.action=="air2" and d.age==1:
						clean_arc = a.hero.trail.history.is_empty()
					if gap==1.6 and tick in [20,26,32,38]:
						var chest:Vector2 = a.cam.unproject_position(d.boss+Vector3.UP*2)
						var foot:Vector2 = a.cam.unproject_position(d.hero)
						air_gap = minf(air_gap,(chest.x-foot.x)/a.get_viewport().get_visible_rect().size.x)
					if tick==89: settles = settles and shift<0.001
					continue
				if tick==65: settles = settles and shift<0.001
				if shot not in ["jump","reduced"] or gap==6.0 or tick<16 or tick>31: continue
				var player:Vector2 = a.cam.unproject_position(d.hero+Vector3.UP)
				var boss:Vector2 = a.cam.unproject_position(d.boss+Vector3.UP*2)
				separation = minf(separation,(boss.x-player.x)/a.get_viewport().get_visible_rect().size.x)
	a.settings()
	print("jump min horizontal gap at 720p=%.2f px" % (separation*1280))
	print("combo min horizontal gap at 720p=%.2f px" % (air_gap*1280))
	check(air_gap>=0.052,"close air combo separates feet from boss chest in both FX modes")
	check(clean_arc,"second air swing starts without a ribbon across the previous swing")
	check(separation>=0.039,"locked jump separates player and boss at close range")
	check(steady and settles,"close jump camera settles smoothly after plunge and unlock and respects reduced motion")

func movement_key(down:bool):
	var key := InputEventKey.new()
	key.keycode=KEY_W
	key.pressed=down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func stick_motion(axis:JoyAxis,value:float):
	var motion := InputEventJoypadMotion.new()
	motion.device = 4
	motion.axis = axis
	motion.axis_value = value
	Input.parse_input_event(motion)
	Input.flush_buffered_events()

func interruptions(a):
	var pad := InputEventJoypadButton.new()
	pad.device = 2
	pad.pressed = true
	pad.button_index = JOY_BUTTON_Y
	a.launch(true)
	Input.joy_connection_changed.emit(0,false)
	check(a.mode=="play","keyboard player ignores unused pad disconnect")
	a.handle(KEY_J)
	a._input(pad)
	a.drive()
	check(a.duel.action=="heavy","last input wins across devices")
	var clean := true
	for i in 30:
		a.handle(KEY_R)
		a.duel.freeze=1
		a.handle(KEY_J)
		a._physics_process(1.0/60)
		a.handle(KEY_K)
		if i%2==0: a.handle(KEY_ESCAPE)
		else: a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		a._physics_process(1.0/60)
		a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		clean = clean and a.mode=="pause" and a.duel.ticks==1
		a.handle(KEY_ESCAPE)
		a._physics_process(1.0/60)
		clean = clean and a.duel.action=="idle" and a.duel.ticks==2 and a.duel.training
	check(clean,"30 rematches with Esc or focus loss discard pending attacks")
	a.launch(true)
	movement_key(true)
	a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	a.handle(KEY_ESCAPE)
	a._physics_process(1.0/60)
	check(not a.duel.walking,"held movement must be released after focus loss")
	movement_key(false)
	a._physics_process(1.0/60)
	movement_key(true)
	a._physics_process(1.0/60)
	check(a.duel.walking,"fresh movement works after focus loss")
	movement_key(false)
	a.launch(true)
	a._input(pad)
	Input.joy_connection_changed.emit(3,false)
	check(a.mode=="play" and a.press=="heavy","unrelated disconnect preserves active pad")
	Input.joy_connection_changed.emit(2,false)
	a._physics_process(1.0/60)
	check(a.mode=="pause" and a.press=="" and a.duel.ticks==0,"active pad disconnect pauses before next tick")
	pad.device=3
	pad.button_index=JOY_BUTTON_START
	a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	a._input(pad)
	a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(a.mode=="pause","background Start cannot resume play")
	if a.mode=="pause": a._input(pad)
	pad.button_index=JOY_BUTTON_X
	a._input(pad)
	a._physics_process(1.0/60)
	check(a.mode=="play" and a.duel.action=="light1" and a.pad_id==3,"replacement pad resumes with fresh input")
	a.launch(true)
	a.handle(KEY_J)
	for tick in 14: a.drive()
	a._input(pad)
	for tick in 4: a.drive()
	check(a.duel.action=="light2" and a.duel.combo==2,"pad continues keyboard combo through buffer")
	a.launch(true)
	pad.button_index=JOY_BUTTON_LEFT_SHOULDER
	a._input(pad)
	for tick in 10: a.drive()
	check(a.duel.guard,"pad shoulder guards after parry window")
	a.handle(KEY_ESCAPE)
	a.handle(KEY_ESCAPE)
	a.drive()
	check(not a.duel.guard,"pause clears held guard")
	a.launch(true)
	a._input(pad)
	for tick in 10: a.drive()
	stick_motion(JOY_AXIS_TRIGGER_LEFT,0.9)
	a.drive()
	check(a.duel.guard and a.pad_id==3,"unused trigger on another pad preserves guard")
	stick_motion(JOY_AXIS_TRIGGER_LEFT,0)
	a.launch(true)
	a._input(pad)
	for tick in 10: a.drive()
	var unused := InputEventJoypadButton.new()
	unused.device=4
	unused.pressed=true
	unused.button_index=JOY_BUTTON_LEFT_STICK
	a._input(unused)
	a.drive()
	check(a.duel.guard and a.pad_id==3,"unmapped button on another pad preserves guard")
	a._input(pad)
	a.launch(true)
	stick_motion(JOY_AXIS_LEFT_X,0.16)
	a.drive()
	check(not a.duel.walking and a.pad_id==3,"small stick drift does not take control")
	stick_motion(JOY_AXIS_LEFT_Y,-0.16)
	a.drive()
	check(a.duel.walking and a.pad_id==4,"diagonal movement outside radial deadzone takes control")
	stick_motion(JOY_AXIS_LEFT_X,0)
	stick_motion(JOY_AXIS_LEFT_Y,0)
	a._input(pad)
	a.launch(true)
	stick_motion(JOY_AXIS_RIGHT_X,0.16)
	stick_motion(JOY_AXIS_RIGHT_Y,0.16)
	a.drive()
	check(a.cam.pitch>0.26 and a.pad_id==4,"diagonal camera input takes control independently")
	stick_motion(JOY_AXIS_RIGHT_X,0)
	stick_motion(JOY_AXIS_RIGHT_Y,0)
	a.launch(true)
	stick_motion(JOY_AXIS_LEFT_Y,-0.8)
	stick_motion(JOY_AXIS_RIGHT_Y,0.8)
	a.drive()
	var pitch:float = a.cam.pitch
	check(a.duel.walking and pitch>0.26,"both sticks work before pause")
	a.handle(KEY_ESCAPE)
	a.handle(KEY_ESCAPE)
	a.drive()
	check(not a.duel.walking and a.cam.pitch==pitch,"held sticks stay inactive on resume")
	stick_motion(JOY_AXIS_LEFT_Y,0)
	a.drive()
	stick_motion(JOY_AXIS_LEFT_Y,-0.8)
	a.drive()
	check(a.duel.walking and a.cam.pitch==pitch,"left stick returns independently of right stick")
	stick_motion(JOY_AXIS_RIGHT_Y,0)
	a.drive()
	stick_motion(JOY_AXIS_RIGHT_Y,0.8)
	a.drive()
	check(a.cam.pitch>pitch,"right stick recovers after neutral")
	a.handle(KEY_ESCAPE)
	a.handle(KEY_ESCAPE)
	stick_motion(JOY_AXIS_LEFT_Y,0)
	stick_motion(JOY_AXIS_LEFT_Y,-0.8)
	a.drive()
	check(a.duel.walking,"neutral between physics ticks releases stick lock")
	stick_motion(JOY_AXIS_LEFT_Y,0)
	stick_motion(JOY_AXIS_RIGHT_Y,0)

func echo_hud(a):
	a.launch(true)
	movement_key(true)
	movement_key(false)
	var d = a.duel
	var hud = a.hud
	check(hud.echo_key(d)=="" and hud.echo_tip(d).contains("đoạt ấn"),"training starts with how to earn a seal")
	d.telegraph("ring")
	check(hud.echo_tip(d).contains("Nhảy"),"training explains the wave instead of a parry")
	d.state="recover"
	d.left=90
	d.echoes.append_array(["twin","fall","ring"])
	check(hud.echo_key(d)=="E" and hud.echo_tip(d).contains("phá giáp"),"keyboard hint describes the newest seal")
	var pad := InputEventJoypadButton.new()
	pad.device=2
	pad.pressed=true
	pad.button_index=JOY_BUTTON_RIGHT_SHOULDER
	a._input(pad)
	a.drive()
	check(hud.echo_key(d)=="" and hud.echo_tip(d).contains("Vỡ vành nhật"),"spent wave shows casting status without another use prompt")
	for i in 35: a.drive()
	check(hud.echo_key(d)=="RB" and hud.echo_tip(d).contains("hồi"),"pad hints follow the next seal after recovery")
	d.state="shift"
	check(hud.echo_key(d)=="" and not hud.echo_tip(d).contains("hồi"),"phase shift blocks the use hint")
	d.state="recover"
	d.left=80
	movement_key(true)
	movement_key(false)
	d.echoes.pop_back()
	check(hud.echo_key(d)=="E" and hud.echo_tip(d).contains("lấy đà"),"keyboard restores line seal hints after switching devices")
	d.counter=20
	d.action="parry"
	check(hud.echo_key(d)=="" and hud.echo_tip(d).contains("Phản kích") and hud.echo_tip(d).contains("không tốn ấn"),"counter explains that it costs no seal while parry locks echo")
	for pad_mode in [false,true]:
		a.launch(true)
		d = a.duel
		d.telegraph("fall")
		d.echoes.append("cleave")
		if pad_mode:
			a._input(pad)
		else:
			var key := InputEventKey.new()
			key.keycode=KEY_E
			key.pressed=true
			a._input(key)
		for i in 6: a.drive()
		check(hud.pad_hints==pad_mode and d.move=="fall" and d.state=="wind" and hud.note=="Dư Ảnh · Trảm nguyệt","echo label distinct from simultaneous boss warning, pad="+str(pad_mode))
	a.launch(true)
	d = a.duel
	d.hero=Vector3(0,1.1,2)
	d.boss=Vector3.ZERO
	d.telegraph("ring")
	d.left=1
	a.drive()
	a._input(pad)
	for i in 33: a.drive()
	check(d.action=="idle" and d.echoes.is_empty() and hud.echo_key(d)=="" and hud.echo_tip(d).contains("Phản kích") and not hud.echo_tip(d).contains("ấn"),"counter after spending the last seal promises no stored seal")
	for i in 12: a.drive()
	var last_tip:String = hud.echo_tip(d)
	pad.button_index=JOY_BUTTON_X
	a._input(pad)
	a.drive()
	check(not last_tip.contains("Phản kích") and d.action=="light1","counter prompt expires before the first regular light attack")
	a.launch(false)
	check(hud.echo_tip(a.duel)=="" and hud.echo_key(a.duel)=="","training hints clear on a normal rematch")

func integration():
	var a = load("res://game/arena.tscn").instantiate()
	a.profile.path = "user://suite-"+str(Time.get_ticks_usec())+"/missing/profile.cfg"
	root.add_child(a)
	a.set_physics_process(false)
	a.handle(KEY_T)
	a.handle(KEY_TAB)
	var forward = a.cam.relative(0,-1)
	for i in 8: a.cam.rotate_view(Vector2(PI/4,0))
	check(not a.duel.locked and a.cam.relative(0,-1).distance_to(forward)<0.001,"360 degree orbit")
	a.handle(KEY_TAB)
	var framed := true
	for distance in [1.1,3.0,6.0,12.0,23.5]:
		for pitch in [0.085,0.26,0.98]:
			for i in 8:
				var at := Vector3.FORWARD.rotated(Vector3.UP,i*PI/4)
				a.cam.pitch = pitch
				a.duel.hero = at*(distance*0.5)
				a.duel.boss = -a.duel.hero
				a.cam.follow(a.duel,0,false,true)
				for point in [a.duel.hero+Vector3.UP,a.duel.boss+Vector3.UP*2.0]:
					var ndc:Vector2 = a.cam.unproject_position(point)/a.get_viewport().get_visible_rect().size
					if ndc.y<0.1 or ndc.y>0.81 or ndc.x<0.05 or ndc.x>0.95 or a.cam.is_position_behind(point):
						framed = false
	check(framed,"lock framing at 120 static distance/pitch/yaw settings")
	a.launch(true)
	a.handle(KEY_SPACE)
	a._physics_process(1.0/60)
	check(a.duel.hero.y>0 and a.duel.locked,"scene input and jump")
	a.handle(KEY_ESCAPE)
	var before = a.duel.ticks
	a._physics_process(1.0/60)
	check(a.mode=="pause" and a.duel.ticks==before,"pause freezes simulation")
	a.handle(KEY_ESCAPE)
	a.handle(KEY_R)
	for i in 700:
		if i%43==0: a.handle(KEY_J)
		a._physics_process(1.0/60)
	check(a.duel.ticks==700 and a.fx.pool.size()==20,"training rematch, effects and camera")
	a.launch(false)
	for i in 3200: a._physics_process(1.0/60)
	check(a.mode=="result" and a.duel.outcome=="lost","scene to results")
	a.handle(KEY_M)
	check(a.mode=="title","return to title")
	echo_hud(a)
	interruptions(a)
	a.launch(true)
	a.duel.hp=99
	a.duel.stagger=90
	a.duel.echoes.append("fall")
	a.handle(KEY_E)
	for tick in 6: a._physics_process(1.0/60)
	check(a.duel.state=="break" and a.hud.note.contains("Dư Ảnh · Thiên thạch") and a.hud.note.contains("Vỡ giáp") and a.hud.note.contains("+1 HP"),"echo, armor break and healing stay visible on the same tick")
	a.duel.hp=1
	a.duel.telegraph("fall")
	a.duel.left=1
	for tick in 8: a._physics_process(1.0/60)
	check(a.duel.rescue_move=="fall" and a.duel.hits==1 and a.duel.landed==1,"training records both sides before retry")
	a.handle(KEY_R)
	check(a.duel.training and a.duel.landed==0 and a.duel.hits==0 and a.duel.rescue_move=="" and a.duel.rescue_tick==0 and a.hud.timer==0,"rematch starts with clear results")
	a.duel.bhp=1
	a.duel.energy=100
	a.handle(KEY_Q)
	for tick in 20: a._physics_process(1.0/60)
	check(a.duel.outcome=="won" and a.profile.fields.normal==0 and not a.save_error,"training victory never writes a record")
	a.launch(false)
	a.duel.bhp=1
	a.duel.energy=100
	a.handle(KEY_Q)
	for tick in 80: a._physics_process(1.0/60)
	check(a.mode=="result" and a.save_error and a.profile.fields.normal==18 and a.profile.fields.guide==0,"failed write keeps local result and warns")
	camera_motion(a)
	jump_framing(a)
	a.queue_free()

func _initialize():
	call_deferred("run")

func run():
	windows()
	boundaries()
	combat_feedback()
	abilities()
	repeated_attacks()
	boss_patterns()
	persistence()
	stress()
	integration()
	await process_frame
	await create_timer(0.35).timeout
	print("RESULT ",checks-fails,"/",checks," failed=",fails)
	quit(1 if fails else 0)
