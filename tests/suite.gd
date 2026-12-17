extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const Profile = preload("res://game/core/profile.gd")
const Bindings = preload("res://game/input/bindings.gd")
const DragonReplay = preload("res://tests/dragon_replay.gd")
const EmpressReplay = preload("res://tests/empress_replay.gd")
const SkillMatrix = preload("res://tests/skill_matrix.gd")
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
	check(d.dodges==1 and d.move=="return" and d.state=="wind" and d.left==d.Knight.MOVES["return"].contact_tick,"perfect dodge preserves full follow-up warning")

func long_lance(guide:=false) -> Duel:
	var d := Duel.new(2578540292)
	d.assist = guide
	d.hero = Vector3.BACK*7.5
	d.boss = -d.hero
	d.facing = d.toward()
	d.telegraph("lance")
	return d

func lance_rush():
	for guide in [false,true]:
		var contact := 62 if guide else 50
		var peak := 0.0
		var forward := true
		for response in ["idle","parry","dash"]:
			var d := long_lance(guide)
			var target := d.end
			var strikes := 0
			var locked := true
			var press_at := contact-3 if response=="dash" else contact
			for tick in range(1,contact+1):
				var previous := d.boss
				var cmd:String = response if tick==press_at and response!="idle" else ""
				d.step(Vector3.RIGHT if cmd=="dash" else Vector3.ZERO,cmd)
				for e in d.events:
					if e.id=="strike": strikes+=1
				locked = locked and d.origin==Vector3.FORWARD*7.5 and d.end==target and d.width==0.94
				peak = maxf(peak,d.boss.distance_to(previous))
				forward = forward and d.boss.x==0 and d.boss.z>=previous.z
				if tick<contact:
					locked = locked and d.state=="wind" and d.left==contact-tick and strikes+d.hits+d.parries+d.dodges==0
					forward = forward and d.boss.z<5.5
			var label := "15 m lance %s at tick %d" % [response,contact]
			var arrived := strikes==1 and d.state=="recover" and d.boss==Vector3.BACK*5.5 and d.destination==d.boss
			match response:
				"idle": check(d.hits==1 and d.hp==(87 if guide else 80),label+" deals damage once")
				"parry": check(d.parries==1 and d.parry_open and d.hp==100 and d.echoes==["lance"],label+" steals the seal")
				"dash": check(d.dodges==1 and d.hp==100 and d.echoes==["lance"] and is_equal_approx(d.hero.x,1.28),label+" rewards a side dash")
			for i in 24:
				d.step()
				for e in d.events:
					if e.id=="strike": strikes+=1
			check(locked and arrived and strikes==1,label+" keeps the locked capsule and strikes once")
		check(forward and peak<=2.0,"15 m lance advances along the line at most 2 m/tick, peak=%.3f guide=%s" % [peak,guide])

	# Even after the boss passes the midpoint, the entire warned line is tested at contact.
	for delta in [-0.001,0.001]:
		var edge := long_lance()
		run_ticks(edge,49)
		edge.hero = Vector3.RIGHT*(0.94+Duel.HERO_RADIUS+delta)
		edge.step()
		check(edge.hits==int(delta<0),"15 m lance midpoint at %.3f m from the capsule boundary" % delta)

	var crossing := long_lance()
	for i in 42: crossing.step(Vector3.FORWARD)
	var foot := crossing.hero
	var still := true
	for i in 7:
		crossing.step()
		still = still and crossing.hero==foot and crossing.hits==0
	crossing.step(Vector3.ZERO,"parry")
	check(still and crossing.parries==1 and crossing.hero==foot,"passing through the lance path does not push the player before parry")

	var paused := long_lance()
	run_ticks(paused,49)
	var held := paused.boss
	paused.freeze = 3
	run_ticks(paused,3,"parry")
	check(paused.boss==held and paused.left==1 and paused.queued=="parry","hit stop holds the rush and buffers F")
	paused.step()
	check(paused.boss==paused.destination and paused.parries==1,"buffered F meets the last active tick of the rush")

	var d := long_lance()
	d.energy = 100
	d.bhp = 639
	run_ticks(d,32)
	run_ticks(d,17,"totality")
	var stopped := d.boss
	var shifts := 0
	var cancelled := d.state=="wind" and d.left==1
	for i in 88:
		d.step()
		for e in d.events:
			if e.id=="shift": shifts+=1
			if e.id=="strike": cancelled = false
		cancelled = cancelled and d.state=="shift" and d.boss==stopped
	check(cancelled and shifts==1 and d.bhp==575 and d.phase==2 and d.hits==0,"Q at tick 50 cancels the lance and stops the rush on phase change")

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

func attack_markers():
	# Independent of the authored resources. A reload must not move contact or the follow-up.
	var expected := {"cleave":[54,52],"lance":[50,48],"fall":[68,59],"ring":[61,54],"twin":[43,9],"return":[34,68]}
	var resources := Duel.Knight.MOVES.size()==expected.size()
	for id in expected:
		var spec = Duel.Knight.MOVES[id]
		resources = resources and spec is Resource and spec.id==id
		var valid := true
		for guide in [false,true]:
			var d := Duel.new(2578540292)
			d.assist = guide
			d.boss = Vector3.ZERO
			d.hero = Vector3.BACK*4
			d.telegraph(id)
			var contact:int = expected[id][0]+(12 if guide else 0)
			valid = valid and d.left==contact and d.events.size()==1 and d.events[0].id=="warn" and d.events[0].text==spec.title
			for i in contact-1:
				d.step()
				valid = valid and d.state=="wind" and d.events.is_empty() and d.hits==0
			d.step()
			var cue := "quake" if id in ["fall","ring"] else "strike"
			valid = valid and d.ticks==contact and d.hits==1 and d.events[0].id==cue and d.events[0].pos==d.end
			valid = valid and d.state==("link" if id=="twin" else "recover") and d.left==expected[id][1]
		check(valid,"warning, contact and recovery markers in both modes: "+id)
	check(resources,"six boss attacks load as resources with stable IDs")

func attack_validation():
	var moves := Duel.Knight.MOVES.duplicate()
	check(Duel.Knight.validate_moves(moves)=="","AttackSpec accepts all six authored moves")
	# Mutate copies only. Preloaded resources are shared by duels and the presentation.
	for field in ["id","title","warning_cue","animation","contact_tick","clip_ticks","travel_ticks","width","kind","follow_up"]:
		var spec = Duel.Knight.MOVES.lance.duplicate()
		moves.lance = spec
		match field:
			"id": spec.id = "cleave"
			"title": spec.title = " "
			"warning_cue": spec.warning_cue = ""
			"animation": spec.animation = "missing"
			"contact_tick": spec.contact_tick = 0
			"clip_ticks": spec.clip_ticks = spec.contact_tick-1
			"travel_ticks": spec.travel_ticks = spec.contact_tick+1
			"width": spec.width = NAN
			"kind": spec.kind = "circle"
			"follow_up": spec.follow_up = "lance"
		check(Duel.Knight.validate_moves(moves)!="","AttackSpec rejects invalid "+field)
	moves = Duel.Knight.MOVES.duplicate()
	moves.erase("return")
	check(Duel.Knight.validate_moves(moves)!="","AttackSpec rejects a missing follow-up")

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

func send_button(code:int,device:=-1,point:=Vector2.ZERO,edges:=[true,false]):
	for down in edges:
		var event
		if device>=0:
			event = InputEventJoypadButton.new()
			event.device = device
			event.button_index = code
		elif device==-2:
			event = InputEventMouseButton.new()
			event.button_index = code
			# Synthetic pointer coordinates are in window pixels, even in the 64x64 headless window.
			event.position = root.get_final_transform()*point
		else:
			event = InputEventKey.new()
			event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func remapping(a):
	var b = a.controls.bindings
	var path := "user://input-"+str(Time.get_ticks_usec())+".cfg"
	a.change("title")
	send_button(KEY_C)
	send_button(KEY_ENTER)
	send_button(KEY_R)
	check(a.menu.capturing and a.mode=="title" and b.maps[0].light==KEY_J,"reserved rematch cannot be bound")
	send_button(KEY_U)
	check(a.menu.save_error and a.hud.button("light")=="U","failed controls write warns but keeps session binding")
	b.load_for(path)
	send_button(KEY_ENTER)
	send_button(KEY_U)
	for i in 4: send_button(KEY_DOWN)
	send_button(KEY_ENTER)
	send_button(KEY_SPACE)
	check(a.hud.button("jump")=="F" and a.hud.button("parry")=="Space" and not a.menu.save_error,"key collision swaps both HUD hints")
	send_button(KEY_ENTER)
	send_button(MOUSE_BUTTON_MIDDLE,-2)
	send_button(KEY_DOWN)
	send_button(KEY_ENTER)
	send_button(JOY_BUTTON_DPAD_LEFT,4)
	check(a.hud.button("echo")=="D←" and a.menu.visible,"D-pad capture binds instead of navigating")
	send_button(MOUSE_BUTTON_LEFT,-2,Vector2(932,534))
	send_button(MOUSE_BUTTON_LEFT,-2,Vector2(1006,567))
	var loaded := Bindings.new()
	loaded.load_for(path)
	check(loaded.maps==b.maps and loaded.zones==[15,25] and loaded.maps[1].parry==MOUSE_BUTTON_MIDDLE,"reload all devices and independent mouse-adjusted zones")
	send_button(KEY_ESCAPE)
	send_button(KEY_T)
	send_button(KEY_J)
	a.drive()
	check(a.duel.action=="idle" and a.duel.ticks==1,"old binding and menu presses never reach gameplay")
	send_button(KEY_U)
	for i in 14: a.drive()
	send_button(JOY_BUTTON_X,4)
	for i in 4: a.drive()
	check(a.duel.action=="light2" and a.hud.pad_hints,"remapped key continues into pad combo")
	send_button(KEY_R)
	send_button(MOUSE_BUTTON_MIDDLE,-2,Vector2.ZERO,[true])
	for i in 10: a.drive()
	check(a.duel.guard and a.hud.button("parry",true).contains("Chuột giữa"),"mouse shortcut holds guard and appears in pause hint")
	send_button(KEY_ESCAPE)
	send_button(JOY_BUTTON_X,4)
	send_button(JOY_BUTTON_A,4)
	a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	send_button(KEY_K)
	a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	a._physics_process(1.0/60)
	check(a.menu.visible and not a.menu.capturing and b.maps[0].light==KEY_U and a.duel.ticks==10,"focus loss cancels capture without resuming")
	send_button(JOY_BUTTON_A,4)
	Input.joy_connection_changed.emit(4,false)
	check(not a.menu.capturing and a.menu.visible and a.mode=="pause","controller loss cancels capture and stays paused")
	send_button(KEY_ESCAPE)
	send_button(KEY_ESCAPE)
	a.drive()
	check(not a.duel.guard and a.press=="","pause drops mouse guard even before release")
	send_button(MOUSE_BUTTON_MIDDLE,-2,Vector2.ZERO,[false])
	send_button(KEY_R)
	a.duel.echoes.append("ring")
	send_button(JOY_BUTTON_DPAD_LEFT,5)
	check(a.hud.echo_key(a.duel)=="D←","ready seal names the remapped pad button")
	a.drive()
	check(a.duel.action=="echo" and a.duel.echoes.is_empty(),"remapped pad spends one seal")
	var cfg := ConfigFile.new()
	cfg.load(b.path)
	var duplicate:Dictionary = cfg.get_value("controls","keyboard")
	duplicate.light = duplicate.heavy
	cfg.set_value("controls","keyboard",duplicate)
	cfg.save(b.path)
	loaded.load_for(path)
	check(loaded.maps==b.maps and loaded.zones==[15,20],"duplicate binding falls back to the last good save")
	var partial := ConfigFile.new()
	partial.set_value("controls","version",1)
	partial.save(b.path+".bak")
	loaded.load_for(path)
	check(loaded.maps==Bindings.DEFAULTS and loaded.zones==[20,20],"incomplete backup and bad main file restore defaults")
	send_button(KEY_ESCAPE)
	send_button(KEY_C)
	send_button(MOUSE_BUTTON_LEFT,-2,Vector2(320,597))
	check(a.menu.capturing and b.zones==[15,25],"reset waits for confirmation")
	send_button(MOUSE_BUTTON_LEFT,-2,Vector2(320,597))
	loaded.load_for(path)
	check(not a.menu.capturing and not a.menu.save_error and b.maps==Bindings.DEFAULTS and loaded.zones==[20,20],"second click confirms and persists defaults")
	send_button(KEY_ESCAPE)
	for suffix in ["",".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(b.path+suffix))
	b.load_for(a.profile.path)

func stick_limits(a):
	var b = a.controls.bindings
	var boundary := true
	var response := true
	for zone in range(5,51,5):
		b.zones = [zone,55-zone]
		a.launch(true,186)
		var pos:Vector3 = a.duel.hero
		var pitch:float = a.cam.pitch
		stick_motion(JOY_AXIS_LEFT_X,zone*0.01)
		stick_motion(JOY_AXIS_RIGHT_Y,(55-zone)*0.01)
		a.drive()
		boundary = boundary and pos==a.duel.hero and pitch==a.cam.pitch
		stick_motion(JOY_AXIS_LEFT_X,zone*0.01+0.001)
		stick_motion(JOY_AXIS_RIGHT_Y,(55-zone)*0.01+0.001)
		a.drive()
		response = response and a.duel.walking and a.cam.pitch>pitch
		send_button(KEY_SHIFT)
		a.drive()
		response = response and a.duel.dash_dir.dot(a.cam.relative(1,0))>0.999
		stick_motion(JOY_AXIS_LEFT_X,0)
		stick_motion(JOY_AXIS_RIGHT_Y,0)
	check(boundary and response,"all ten deadzones include the boundary and preserve walking, aim and dash just outside")
	b.reset()
	for unplug in [false,true]:
		a.launch(true,186)
		stick_motion(JOY_AXIS_LEFT_Y,-0.8)
		stick_motion(JOY_AXIS_RIGHT_Y,0.7)
		a.drive()
		var pitch:float = a.cam.pitch
		if unplug: Input.joy_connection_changed.emit(4,false)
		else:
			a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			a.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		send_button(JOY_BUTTON_START,5)
		if unplug: Input.joy_connection_changed.emit(4,true)
		send_button(JOY_BUTTON_RIGHT_STICK,4)
		a.drive()
		check(a.mode=="play" and not a.duel.walking and a.cam.pitch==pitch,"no stale sticks on pad return, unplug="+str(unplug))
		stick_motion(JOY_AXIS_LEFT_Y,0)
		stick_motion(JOY_AXIS_LEFT_Y,-0.8)
		a.drive()
		check(a.duel.walking and a.cam.pitch==pitch,"left recovers without reactivating right, unplug="+str(unplug))
		stick_motion(JOY_AXIS_LEFT_Y,0)
		stick_motion(JOY_AXIS_RIGHT_Y,0)

func frame_history(a):
	a.launch(true,186)
	send_button(KEY_F5)
	send_button(KEY_K)
	send_button(KEY_J)
	a.drive()
	var frames:Array = a.controls.history
	check(frames[0].pressed_edges==["heavy","light"] and a.duel.action=="light1","debug retains press order and consumes only last attack")
	for i in 300: a.drive()
	check(frames.size()==300 and frames.front().tick==2 and frames.back().tick==301 and frames.front().pressed_edges.is_empty(),"debug keeps the last 300 ticks only")
	send_button(KEY_F5)
	a.drive()
	check(frames.is_empty(),"turning debug off clears and stops recording")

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

func pair_skin(actor,clip:String,ticks:int,recovery:Duel=null):
	var rig:Skeleton3D = actor.pair.bones
	# The plates have one rigid influence per vertex. Reconstruct their positions
	# from the imported skin, including the soles and the phase-two wings.
	var points := {}
	var valid := true
	for mesh in rig.find_children("*","MeshInstance3D",true,false):
		var skin:Skin = mesh.skin
		for surface in mesh.mesh.get_surface_count():
			var arrays:Array = mesh.mesh.surface_get_arrays(surface)
			var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var weights:PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var joints:PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			valid = valid and weights.size()==4*vertices.size()
			for i in vertices.size():
				var bind:int = joints[i*4]
				var index := rig.find_bone(skin.get_bind_name(bind))
				valid = valid and index>=0 and is_equal_approx(weights[i*4],1.0)
				if not points.has(index): points[index] = PackedVector3Array()
				points[index].append(skin.get_bind_pose(bind)*vertices[i])
	var floor_y := INF
	var drift := 0.0
	var feet := {}
	for t in ticks+1:
		if recovery:
			recovery.left = ticks-t
			actor.pose(recovery,0)
		else:
			actor.pair.sample(clip,t)
		for index in points:
			var pose := rig.get_bone_global_pose(index)
			for vertex in points[index]:
				var position:Vector3 = pose*vertex
				floor_y = minf(floor_y,position.y)
		for id in ["foot_L","foot_R"]:
			var sole := rig.get_bone_global_pose(rig.find_bone(id)).origin
			if t==0: feet[id] = sole
			drift = maxf(drift,feet[id].distance_to(sole))
		valid = valid and rig.get_bone_global_pose(rig.find_bone("root")).is_equal_approx(Transform3D.IDENTITY)
	print(clip," frames=",ticks+1," floor_y=",floor_y," foot_drift=",drift)
	check(valid and floor_y>=0 and floor_y<0.01 and drift<0.05,"in-place skin and grounded feet: "+clip)

func pair_contact(a):
	var ready := true
	for actor in [a.knight,a.hero]:
		var bones = actor.find_children("*","Skeleton3D",true,false)
		var players = actor.find_children("*","AnimationPlayer",true,false)
		if bones.size()!=1 or players.size()!=1:
			ready = false
			continue
		for socket in ["root","pelvis","spine","grip_R","fx_tip","fx_base","chest_lock","foot_L","foot_R"]:
			ready = ready and bones[0].find_bone(socket)>=0
		var clip := "cleave" if actor==a.knight else "parry"
		var ticks:int = Duel.Knight.MOVES.cleave.clip_ticks if actor==a.knight else 19
		ready = ready and players[0].has_animation(clip) and is_equal_approx(players[0].get_animation(clip).length*60,ticks)
		if ready and actor==a.hero: pair_skin(actor,clip,ticks)
	check(ready,"two imported skeletons carry the standard sockets and full clip lengths")
	if not ready: return
	var aligned := true
	var released := true
	for guide in [false,true]:
		for sample in [[1,2.0],[5,2.8],[9,4.0],[10,4.0],[13,5.0],[14,5.0]]:
			var age:int = sample[0]
			var d := Duel.new()
			d.assist = guide
			d.boss = Vector3.ZERO
			d.hero = Vector3.BACK*sample[1]
			d.telegraph("cleave")
			var limit := 13 if guide else 9
			while d.state=="wind":
				d.step(Vector3.ZERO,"parry" if d.left==age else "")
				a.knight.pose(d,0)
				a.hero.pose(d,0,a.knight)
			var boss = a.knight.pair.bones
			var hero = a.hero.pair.bones
			aligned = aligned and boss.is_visible_in_tree() and hero.is_visible_in_tree()==(age<=limit)
			if age<=limit:
				var points := PackedVector3Array()
				for rig in [boss,hero]:
					for socket in ["fx_base","fx_tip"]:
						points.append(rig.to_global(rig.get_bone_global_pose(rig.find_bone(socket)).origin))
				var pair := Geometry3D.get_closest_points_between_segments(points[0],points[1],points[2],points[3])
				aligned = aligned and pair[0].distance_to(pair[1])<0.05
				aligned = aligned and points[1].is_equal_approx(a.knight.trail.history.front()[1])
			d.begin("shift",88)
			d.start("idle")
			a.knight.pose(d,0)
			a.hero.pose(d,0)
			released = released and not boss.is_visible_in_tree() and not hero.is_visible_in_tree()
	check(aligned,"cleave and successful parry meet in 3D at 2 to 5 m on early and late inputs in both modes")
	check(released,"interrupting the pair releases both rigs immediately")

func chest_clearance(a) -> float:
	var rig:Skeleton3D = a.hero.pair.bones
	var chest:Transform3D = a.hero.torso.global_transform
	if rig.is_visible_in_tree():
		chest = rig.global_transform*rig.get_bone_global_pose(rig.find_bone("spine"))
	var local := chest.affine_inverse()
	var base:Vector3 = local*a.knight.sword.to_global(Vector3.UP*0.33)
	var tip:Vector3 = local*a.knight.sword.to_global(Vector3.UP*1.92)
	# Match the tapered chest column in Vessel, including its local depth scale.
	var clearance := INF
	for i in 301:
		var p := base.lerp(tip,i/300.0)
		if p.y<0.03 or p.y>0.55: continue
		var radius := lerpf(0.195,0.315,(p.y-0.03)/0.52)
		clearance = minf(clearance,Vector2(p.x,p.z/0.69).length()-radius)
	return clearance

func parry_recovery(a):
	var recoil:Duel = setup("cleave",1)
	recoil.step(Vector3.ZERO,"parry")
	pair_skin(a.knight,"cleave recoil",recoil.duration,recoil)
	var clear := true
	var steady := true
	for gap in [2.0,2.8,4.0,5.0]:
		for age in [1,5,9,13]:
			var d := Duel.new()
			d.assist = age==13
			d.boss = Vector3.ZERO
			d.hero = Vector3.BACK*gap
			d.telegraph("cleave")
			d.left = age
			run_ticks(d,age,"parry")
			clear = clear and d.parries==1
			var last := Vector3.ZERO
			while d.state=="recover":
				a.knight.pose(d,0)
				a.hero.pose(d,0,a.knight)
				var tip:Vector3 = a.knight.sword.to_global(Vector3.UP*1.92)
				clear = clear and chest_clearance(a)>0 and tip.y>0.05
				if last!=Vector3.ZERO: steady = steady and tip.distance_to(last)<1.0
				last = tip
				d.step()
	check(clear,"parried cleave clears the chest through both poses and the entire recovery")
	check(steady,"parry recoil returns to rest without a one-metre jump")

func rig_transitions(a):
	var complete := true
	for actor in [a.hero,a.knight]:
		var trees = actor.find_children("*","AnimationTree",true,false)
		complete = complete and trees.size()==1 and trees[0].active
	for spec in Duel.Knight.MOVES.values():
		var player:AnimationPlayer = a.knight.pair.player
		complete = complete and player.has_animation(spec.animation) and is_equal_approx(player.get_animation(spec.animation).length*60,spec.clip_ticks)
		if player.has_animation(spec.animation): pair_skin(a.knight,spec.animation,spec.clip_ticks)
	check(complete,"manual AnimationTrees and six boss clips matching AttackSpec")
	for state in ["break","shift","held"]:
		var boss:bool = state!="held"
		var actor = a.knight if boss else a.hero
		var peak := 0.0
		var frozen := true
		var cleared := true
		for guide in [false,true]:
			var d := Duel.new()
			d.assist = guide
			d.hero = Vector3.BACK*2.8
			d.boss = Vector3.ZERO
			d.telegraph("cleave")
			var contact := d.duration
			var previous := Vector3.ZERO
			var started := false
			for i in range(1,contact+24):
				var press := "parry" if i==contact-(4 if boss else 16) else ""
				var stopped := d.freeze>0
				d.step(Vector3.ZERO,press,not boss)
				if boss and i==contact-2:
					if state=="shift": d.phase = 2
					d.begin(state,88 if state=="shift" else 86)
					d.freeze = 3
				a.knight.pose(d,0)
				a.hero.pose(d,0,a.knight)
				var tip:Vector3 = actor.sword.to_global(Vector3.UP*(1.92 if boss else 1.56))
				if started and not actor.pair.model.visible:
					peak = maxf(peak,tip.distance_to(previous))
					if stopped: frozen = frozen and tip.is_equal_approx(previous)
					cleared = cleared and actor.torso.visible and actor.trail.history.is_empty()
				if actor.pair.model.visible: started = true
				previous = tip
			cleared = cleared and started and not actor.pair.model.visible
		print("exit ",state," peak=",peak)
		check(cleared and frozen and peak<1.0,"clip exit keeps every step below 1 m and holds through hit stop: "+state)
	var above := true
	var steady := true
	var held := true
	for spec in Duel.Knight.MOVES.values():
		for left in [1,4,8,spec.contact_tick-13,spec.contact_tick]:
			for state in ["shift","break"]:
				var d = setup(spec.id,left)
				a.knight.pose(d,0)
				var last:Vector3 = a.knight.sword.to_global(Vector3.UP*1.92)
				d.begin(state,88 if state=="shift" else 86)
				d.freeze = 5
				for frame in 30:
					a.knight.pose(d,maxi(frame-5,0)/60.0)
					var tip:Vector3 = a.knight.sword.to_global(Vector3.UP*1.92)
					if frame>0 and frame<=5: held = held and last.distance_to(tip)<0.0001
					above = above and tip.y>0.05
					steady = steady and last.distance_to(tip)<1.0
					last = tip
					d.step()
	check(above,"the tip stays above the floor after interruption of each boss clip")
	check(steady,"early and late interruptions keep every step below 1 m for all six clips")
	check(held,"a frozen transition does not drift after sampling the same pose repeatedly")

func knight_signals(a):
	a.launch(true)
	var d = a.duel
	var knight = a.knight
	d.phase = 2
	d.begin("shift",88)
	var opened := 0.0
	var gradual := true
	for tick in 88:
		knight.pose(d,0)
		var span:float = knight.wings.scale.x if knight.wings.visible else 0.0
		gradual = gradual and span>=opened and span-opened<0.08
		opened = span
		d.advance_boss()
	check(gradual and opened>0.99,"phase two unfolds the wings without popping into view")
	var clear := true
	var distinct := true
	var continuous := true
	for reduced in [false,true]:
		knight.reduced = reduced
		var tips := []
		for id in d.Knight.MOVES:
			a.launch(true)
			d = a.duel
			d.phase = 2
			d.boss = Vector3.FORWARD*7.5
			d.hero = -d.boss
			d.telegraph(id)
			var previous := Vector3.ZERO
			for tick in d.duration+1:
				knight.pose(d,0)
				var tip:Vector3 = knight.sword.to_global(Vector3.UP*1.92)-d.boss
				clear = clear and tip.is_finite() and tip.y>0.05
				if tick>0: continuous = continuous and tip.distance_to(previous)<2.0
				previous = tip
				if d.state!="wind":
					if id=="lance":
						var reset:bool = knight.trail.history.is_empty() and knight.trail.strip.get_surface_count()==0
						check(d.freeze>0 and reset,"lunge clears the previous ribbon even during hit stop, reduced="+str(reduced))
					break
				if tick==roundi(d.duration*0.7):
					for other in tips:
						distinct = distinct and Vector2(tip.x,tip.y).distance_to(other)>0.6
					tips.append(Vector2(tip.x,tip.y))
				d.step()
		distinct = distinct and tips.size()==d.Knight.MOVES.size()
	check(distinct,"all six windups show different frontal blade positions even without trails")
	check(clear,"the blade tip stays above the floor throughout each windup")
	check(continuous,"windups flow into contact without sudden jumps in blade position")
	a.settings()
	a.launch(true)
	check(not knight.wings.visible and knight.trail.history.is_empty(),"rematch clears wings and the previous windup")

func knight_contact(a):
	var knight = a.knight
	var attached := true
	var held := true
	var linked := true
	for id in ["cleave","lance","fall","ring","twin"]:
		var aligned := true
		for angle in 8:
			var dir := Vector3.BACK.rotated(Vector3.UP,angle*PI/4)
			var d := Duel.new()
			d.phase = 2
			d.hero = dir*(7.5 if id=="lance" else 1.4)
			d.boss = -d.hero
			d.telegraph(id)
			knight.pose(d,0)
			for swing in (2 if id=="twin" else 1):
				for i in d.left-1:
					d.step()
					knight.pose(d,0)
				var dodge:bool = id=="twin" and swing==0
				var command := "parry" if id=="cleave" else ""
				d.step(dir.cross(Vector3.UP),"dash" if dodge else command)
				knight.pose(d,0)
				var tip:Vector3 = knight.sword.to_global(Vector3.UP*1.92)
				if d.origin!=d.end:
					# The line ends on the floor. Compare the projected edge, not the 3D tip.
					var base:Vector3 = knight.sword.to_global(Vector3.UP*0.19)
					var edge := Geometry3D.get_closest_point_to_segment(d.end,Duel.ground(base),Duel.ground(tip))
					var axis := Geometry3D.get_closest_point_to_segment(Duel.ground(tip),d.origin,d.end)
					aligned = aligned and edge.distance_to(d.end)<=Duel.HERO_RADIUS
					aligned = aligned and axis.distance_to(Duel.ground(tip))<=d.width+Duel.HERO_RADIUS
				var trail:Array = knight.trail.history
				if id!="lance":
					attached = attached and d.freeze>0 and trail.size()>1 and tip.is_equal_approx(trail.front()[1])
				var arc := trail.duplicate()
				for i in d.freeze-1:
					d.step()
					knight.pose(d,0)
					held = held and trail==arc and tip.is_equal_approx(knight.sword.to_global(Vector3.UP*1.92))
				if dodge:
					for i in d.freeze+d.left:
						d.step()
						knight.pose(d,0)
					linked = linked and d.move=="return" and d.left==d.duration and d.face.dot(dir)<0.99 and trail.is_empty()
		if id in ["cleave","lance","twin"]:
			check(aligned,"contact follows the locked line in eight directions: "+id+(" and return" if id=="twin" else ""))
	check(attached,"the last ribbon sample meets the blade at contact during damage, dodge and parry")
	check(held,"hit stop holds the contact pose without replacing the arc with repeated samples")
	check(linked,"a side dodge gives return its own locked direction and a clean ribbon")

func knight_interruption(knight):
	for hp in [2,577,578,1150]:
		knight.clear_trail()
		var d = setup("twin",7 if hp==1150 else 5)
		d.bhp = hp
		d.stagger = 0 if hp==1150 else 98
		for i in 4:
			d.step(Vector3.ZERO,"light" if i==0 else "")
			knight.pose(d,0)
		var active:bool = knight.trail.strip.get_surface_count()>0
		d.step()
		knight.pose(d,0)
		var trail:Array = knight.trail.history
		if hp==1150:
			var attached:bool = not trail.is_empty() and trail.front()[1].is_equal_approx(knight.sword.to_global(Vector3.UP*1.92))
			check(active and d.state=="wind" and d.freeze>0 and attached,"a light hit holds the current windup even before boss contact")
		else:
			var cleared:bool = trail.is_empty() and knight.trail.strip.get_surface_count()==0
			check(active and d.freeze>0 and d.hits==0 and cleared,"an interrupted swing has no ribbon on the cancellation tick, hp="+str(hp))

func warning_area(a):
	var single := true
	var aligned := true
	var clears := true
	for i in 8:
		var dir := Vector3.BACK.rotated(Vector3.UP,i*PI/4)
		for id in Duel.Knight.MOVES:
			var d := Duel.new()
			d.boss = -dir*2.5
			d.hero = dir*2.5
			d.telegraph(id)
			d.left = 1
			a.fx.warn(d)
			var count := 0
			for node in a.fx.get_children():
				if not node is MeshInstance3D or not node.visible: continue
				count += 1
				var r:float = d.width+d.HERO_RADIUS
				for p in [d.origin-dir*r,d.end+dir*r,(d.end+d.origin)*0.5+dir.cross(Vector3.UP)*r]:
					var local:Vector3 = node.to_local(p)
					if absf(local.x)>0.5 or absf(local.z)>0.5: aligned = false
			single = single and count==1
			d.step()
			a.fx.warn(d)
			for node in a.fx.get_children():
				if node is MeshInstance3D and node.visible: clears = false
	check(single and aligned,"one floor warning covers both caps and the side at the last windup tick in eight directions")
	check(clears,"floor warning clears on the contact tick for all six moves")

func boss_hud(hud):
	# Bounds of visible helmet pixels above y=170 in the 720p totality captures.
	var helmet := Rect2(627,11,276,159)
	check(not hud.BOSS_HEADER.intersects(helmet) and not hud.BOSS_CUE.intersects(helmet),"boss meters and warnings clear the helmet during totality")
	var fits := true
	var grounded := true
	var airborne := true
	var outside := true
	var clears := true
	for id in Duel.Knight.MOVES:
		var d = setup(id,1)
		var title:String = Duel.Knight.MOVES[id].title
		fits = fits and hud.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,hud.CUE_SIZE).x<=160
		grounded = grounded and hud.boss_hint(d)==("NHẢY HOẶC NÉ" if id=="ring" else "PHẢN HOẶC NÉ")
		d.hero.y = 1.35
		fits = fits and hud.font.get_string_size(hud.boss_hint(d),HORIZONTAL_ALIGNMENT_LEFT,-1,hud.CUE_SIZE).x<=hud.BOSS_TRACK.size.x
		airborne = airborne and hud.boss_hint(d)==("SÓNG SÁT ĐẤT" if id=="ring" else "CÓ THỂ TRÚNG TRÊN KHÔNG")
		d.hero.x += 8
		outside = outside and hud.boss_hint(d)=="NGOÀI TẦM"
		d.step()
		clears = clears and hud.boss_hint(d)==""
	check(fits,"move names and long airborne hints fit their columns at 720p")
	check(grounded and airborne and outside,"all six warnings follow height and range on the last windup tick")
	check(clears,"boss hint clears on contact including the gap between twin swings")

func impact_cues(a):
	var aligned := true
	var clean := true
	var distinct := true
	for low_fx in [false,true]:
		a.fx.reduced = low_fx
		for angle in 8:
			a.launch(true)
			var d = a.duel
			d.hero = Vector3.BACK.rotated(Vector3.UP,angle*PI/4)*7.5
			d.boss = -d.hero
			d.telegraph("lance")
			d.left = 1
			d.step()
			var strike = a.fx.pool[a.fx.cursor]
			a.fx.burst(d.events[0],d)
			a.fx.update_fx(0.05)
			for point in [d.origin,d.end]:
				var p:Vector3 = strike.ring.to_local(point+Vector3.UP*strike.root.position.y)
				aligned = aligned and absf(p.x)<0.01 and absf(absf(p.z)-0.5)<0.001
			var hurt = a.fx.pool[a.fx.cursor]
			a.fx.burst(d.events[1],d)
			d.telegraph("return")
			a.fx.warn(d)
			a.fx.update_fx(0.10)
			clean = clean and a.fx.warning.visible and not strike.root.visible
			var parry = a.fx.pool[a.fx.cursor]
			d.effect("parry",d.hero)
			a.fx.burst(d.events.back(),d)
			distinct = distinct and parry.ring.visible and not hurt.ring.visible and parry.root.position.y>hurt.root.position.y
			a.fx.update_fx(1.0)
			for effect in a.fx.pool: clean = clean and not effect.root.visible
			clean = clean and a.fx.warning.visible
	check(aligned,"lunge impact reaches both locked endpoints in eight directions")
	check(clean,"strike clears within the nine-tick link and never erases the next warning")
	check(distinct,"parry seal appears above the damage flash in both FX modes")
	var slopes := []
	for swing in ["light1","light2"]:
		a.launch(true)
		var arc = a.fx.pool[a.fx.cursor]
		a.duel.start(swing)
		a.duel.resolve_attack()
		a.fx.burst(a.duel.events.front(),a.duel)
		slopes.append(arc.ring.global_basis.x.normalized().y)
	check(slopes[0]*slopes[1]<-0.05,"consecutive cuts slope in opposite directions across the target")
	var f = a.profile.fields
	var original := [f.reduced,f.low]
	f.reduced = false
	f.low = false
	a.settings()
	var attached := true
	for action in ["air1","totality"]:
		a.launch(true)
		var d = a.duel
		d.boss = Vector3.ZERO
		d.hero = Vector3(0,1.5 if action=="air1" else 0,1.6)
		d.start(action)
		for age in range(1,d.ATTACKS[action][0]):
			d.age = age
			a.hero.pose(d,0)
		attached = attached and a.hero.trail.strip.get_surface_count()>0
		d.step()
		a.hero.pose(d,0)
		attached = attached and d.freeze>0 and a.hero.trail.strip.get_surface_count()==0
	check(attached,"air and totality windup ribbons do not hang in space during hit stop")
	a.launch(true)
	a.duel.telegraph("lance")
	a.duel.left = 13
	a.handle(KEY_K)
	for tick in 12: a._physics_process(1.0/60)
	var winding:bool = a.hero.trail.strip.get_surface_count()>0
	a._physics_process(1.0/60)
	check(winding and a.duel.action=="hurt" and a.duel.freeze>0 and a.hero.trail.strip.get_surface_count()==0,"an interrupted heavy loses its ribbon on the first frozen tick")
	a.launch(true)
	a.duel.hero = Vector3.BACK*2.05
	a.duel.boss = -a.duel.hero
	a.duel.telegraph("lance")
	a.duel.energy = 100
	a.refresh(0,true)
	var eclipse = a.fx.pool[a.fx.cursor]
	a.handle(KEY_Q)
	for tick in 22: a._physics_process(1.0/60)
	# The outer rim reaches 70% of the plane radius. Keep it above the far cap.
	var rim:Vector3 = eclipse.root.position-Vector3.UP*eclipse.ring.scale.x*0.35
	var cap:Vector3 = a.duel.origin-a.duel.face*(a.duel.width+a.duel.HERO_RADIUS)
	var clearance:float = a.cam.unproject_position(cap).y-a.cam.unproject_position(rim).y
	check(eclipse.id=="totality" and a.fx.warning.visible and clearance>0.008*a.get_viewport().get_visible_rect().size.y,"the full eclipse rim clears the far edge of the lunge warning during hit stop")
	a.launch(true)
	a.duel.telegraph("lance")
	a.duel.echoes.append("cleave")
	a.handle(KEY_E)
	var seal = a.fx.pool[a.fx.cursor]
	for tick in 6: a._physics_process(1.0/60)
	var sparks := 0
	for bit in seal.bits: sparks += int(bit.visible)
	check(a.duel.freeze>0 and seal.id=="echo" and sparks==8 and a.hero.trail.strip.get_surface_count()==0,"seal contact clears the casting arc on the first frozen tick")
	a.change("pause")
	var life:float = seal.life
	f.reduced = true
	a.settings()
	var kept := 0
	for bit in seal.bits: kept += int(bit.visible)
	check(kept==3 and seal.life==life and seal.root.visible and a.fx.warning.visible,"reducing FX while paused thins live sparks without advancing the seal or losing the warning")
	f.reduced = original[0]
	f.low = original[1]
	a.settings()
	a.launch(true)
	check(not seal.root.visible and not a.fx.warning.visible,"rematch clears frozen seal and floor cue")

func cinematic_cues(a):
	var f:Dictionary = a.profile.fields
	var saved := [f.reduced,f.low,f.sound,f.assist]
	f.sound = false
	f.assist = false
	var contact := true
	var charge := true
	var finish := true
	var clean := true
	for preset in ["normal","reduced","low"]:
		f.reduced = preset=="reduced"
		f.low = preset=="low"
		a.settings()
		for angle in 8:
			a.launch(true)
			var d:Duel = a.duel
			d.hero = Vector3.BACK.rotated(Vector3.UP,angle*PI/4)*2.0
			d.boss = -d.hero
			d.facing = d.toward()
			d.echoes.assign(["fall","ring","lance"])
			d.telegraph("cleave")
			d.left = 5
			a.handle(KEY_F)
			for tick in 5: a._physics_process(1.0/60)
			var pair := Geometry3D.get_closest_points_between_segments(
				a.hero.sword.to_global(Vector3.UP*0.33),a.hero.sword.to_global(Vector3.UP*1.56),
				a.knight.sword.to_global(Vector3.UP*0.33),a.knight.sword.to_global(Vector3.UP*1.92))
			contact = contact and d.echoes==["ring","lance","cleave"] and a.hud.seal_age(d)==0
			contact = contact and a.fx.seal_mark!=null and a.fx.seal_mark.global_position.distance_to(pair[0])<0.001
			for tick in 28: a._physics_process(1.0/60)
			clean = clean and a.hud.seal_age(d)==-1
		for lethal in [false,true]:
			a.launch(true)
			var d:Duel = a.duel
			clean = clean and a.fx.seal_mark==null and not a.fx.gathering.visible
			d.energy = 100
			d.bhp = 1 if lethal else 420
			d.phase = 2
			d.telegraph("lance")
			var slot = a.fx.pool[a.fx.cursor]
			a.handle(KEY_Q)
			for tick in 17:
				a._physics_process(1.0/60)
				charge = charge and a.fx.gathering.visible and a.fx.warning.visible and not slot.root.visible
				charge = charge and is_equal_approx(a.fx.gather_ink.get_shader_parameter("age"),(tick+1)/18.0)
			a.change("pause")
			f.reduced = not f.reduced
			a.settings()
			charge = charge and a.fx.gather_ink.get_shader_parameter("reduced")==a.fx.reduced and d.age==17
			f.reduced = not f.reduced
			a.settings()
			a.change("play")
			a._physics_process(1.0/60)
			charge = charge and d.age==18 and d.freeze==5 and not a.fx.gathering.visible
			if not lethal:
				charge = charge and slot.id=="totality" and slot.root.visible and a.fx.warning.visible
				continue
			var visible:int = a.fx.pool.filter(func(item): return item.root.visible).size()
			finish = finish and visible==1 and slot.id=="finish" and slot.ring.mesh==a.fx.plane
			finish = finish and not a.fx.warning.visible and a.mode=="ending"
			for tick in 53: a._physics_process(1.0/60)
			clean = clean and a.mode=="result" and not slot.root.visible
	check(contact,"a fourth seal at parry contact starts on the crossed blades in all eight directions")
	check(charge,"Q gathers for 17 ticks, follows paused presets and gives way to the hit on tick 18")
	check(finish,"lethal Q replaces overlapping bursts with one breaking halo on every preset")
	check(clean,"seal, windup and finisher clear on expiry, rematch and results")
	f.reduced = saved[0]
	f.low = saved[1]
	f.sound = saved[2]
	f.assist = saved[3]
	a.settings()
	a.launch(true)

func empty_echo(a):
	for pad_mode in [false,true]:
		a.launch(true)
		var d = a.duel
		d.begin("recover",120)
		if pad_mode: d.start("light2")
		var key := "RB" if pad_mode else "E"
		var pad := InputEventJoypadButton.new()
		pad.device = 2
		pad.button_index = JOY_BUTTON_RIGHT_SHOULDER
		pad.pressed = true
		if pad_mode: a._input(pad)
		else: a.handle(KEY_E)
		a.drive()
		var hud = a.hud
		var reason := "Chưa có ấn để dùng "+key
		var explained:bool = hud.empty_echo_label(d)==reason and hud.echo_key(d)==""
		a.handle(KEY_ESCAPE)
		for i in 90: a._physics_process(1.0/60)
		a.handle(KEY_ESCAPE)
		for i in 20: a.drive()
		check(explained and hud.empty_echo_label(d)==reason and d.queued=="" and d.echoes.is_empty(),"empty echo explains its cost through pause and past buffer expiry, pad="+str(pad_mode))
		movement_key(true)
		movement_key(false)
		check(hud.empty_echo_label(d).ends_with(" E"),"empty echo notice follows the current device, pad="+str(pad_mode))
		for i in 80: a.drive()
		check(hud.empty_echo_label(d)=="Chưa có ấn","empty echo feedback expires, pad="+str(pad_mode))
	a.launch(true)
	a.duel.telegraph("lance")
	a.handle(KEY_E)
	a.drive()
	check(a.hud.empty_echo_label(a.duel).ends_with(" E") and a.hud.echo_tip(a.duel).contains("gần đầy"),"empty echo notice and parry timing are visible together")
	a.handle(KEY_R)
	check(a.hud.empty_echo_label(a.duel)=="Chưa có ấn","new match clears empty echo feedback")

func echo_hud(a):
	a.launch(true)
	movement_key(true)
	movement_key(false)
	var d = a.duel
	var hud = a.hud
	check(hud.echo_key(d)=="" and hud.echo_tip(d).contains("đoạt ấn"),"training starts with how to earn a seal")
	d.hero = Vector3.BACK*2
	d.boss = Vector3.ZERO
	for pad_mode in [false,true]:
		hud.pad_hints = pad_mode
		var guard_key := "LB" if pad_mode else "F"
		var jump_key := "A" if pad_mode else "Space"
		d.telegraph("lance")
		var tip:String = hud.echo_tip(d)
		check(tip.begins_with(guard_key+" ") and tip.contains("gần đầy"),"training names the parry key and timing, pad="+str(pad_mode))
		d.telegraph("ring")
		tip = hud.echo_tip(d)
		check(tip.begins_with(jump_key+" ") and tip.contains("một nửa"),"training names the wave jump key and timing, pad="+str(pad_mode))
	hud.pad_hints = false
	d.telegraph("ring")
	check(hud.echo_tip(d).contains("Nhảy"),"training explains the wave instead of a parry")
	d.hero.y = 1.45
	check(not hud.echo_tip(d).contains("Nhảy") and hud.echo_tip(d).contains("sóng"),"training avoids asking for another jump in midair")
	d.hero.y = 0
	d.hero.z = 8
	check(not hud.echo_tip(d).contains("Nhảy") and hud.echo_tip(d).contains("ngoài"),"training avoids promising a wave seal outside its radius")
	d.telegraph("cleave")
	check(hud.echo_tip(d).contains("ngoài"),"training avoids promising a parry seal outside the locked attack")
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

func observatory(stage):
	var sectors := 0
	var valid := true
	var lights := 0
	for piece in stage.find_children("*","MeshInstance3D",true,false):
		if piece.material_override!=stage.porcelain: continue
		sectors += 1
		var arrays:Array = piece.mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var colors:PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var indices:PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		valid = valid and piece.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		valid = valid and vertices.size()==normals.size() and vertices.size()==colors.size()
		valid = valid and not indices.is_empty() and indices.size()%3==0
		for index in indices:
			valid = valid and index>=0 and index<vertices.size()
		for i in vertices.size():
			var p:Vector3 = piece.to_global(vertices[i])
			valid = valid and p.is_finite() and Vector2(p.x,p.z).length()>Duel.RADIUS
			valid = valid and absf(normals[i].length()-1.0)<0.001
		for sibling in piece.get_parent().get_children():
			if sibling is MeshInstance3D and sibling.material_override.emission_enabled:
				lights += 1
	check(sectors==18 and lights==10 and stage.relics.size()==8,"ten piers and eight island groups retain separate lights and moving relics")
	check(valid and stage.porcelain.vertex_color_use_as_albedo,"colored sector meshes keep valid indices and unit normals outside the arena")

func dragon_combat():
	var bad = Duel.DRAGON.duplicate()
	bad.selector = Duel.KNIGHT.selector
	check(Duel.DRAGON.validation_error()=="" and Duel.KNIGHT.validation_error()=="" and bad.validation_error()!="","EncounterSpec rejects a mismatched selector")
	var bad_cone = Duel.DRAGON.selector.MOVES.breath.duplicate()
	bad_cone.width = bad_cone.reach
	check(bad_cone.validation_error()!="","the outer half-chord must fit the fire cone")
	var d := Duel.new(98,Duel.DRAGON)
	d.boss = Vector3.ZERO
	d.hero = Vector3.BACK*6
	d.telegraph("breath")
	var left := d.left
	check(left==98 and d.furnace.sectors==1 and d.caught() and not d.covered(Vector3.RIGHT*3,0.35) and not d.covered(Vector3.BACK*8.36,0.35),"breath locks a bounded cone and one sector")
	run_ticks(d,left-1)
	check(d.hp==100 and d.furnace.burning==0,"fire is harmless through the last windup tick")
	d.step(Vector3.ZERO,"parry")
	check(d.parry_open and d.echoes==["breath"] and d.furnace.burning==66,"fire seal is collectible on the contact tick")
	run_ticks(d,6)
	check(d.furnace.burning==66,"hit stop freezes the lava timer")
	run_ticks(d,18)
	run_ticks(d,6,"echo")
	var f := d.furnace
	check(not f.hot(Vector3(1.04,0,6),0.35) and f.hot(Vector3(1.06,0,6),0.35),"returning the fire seal opens a 2.10 metre corridor after player radius")
	run_ticks(d,12)
	check(d.hp==100,"the cooled path prevents a burn")
	d.hero = Vector3(1.8,0,6)
	run_ticks(d,30)
	check(d.hp==91 and d.hits==1,"uncool ground burns on the second pulse")
	run_ticks(d,16)
	check(f.sectors==0 and f.cool==Vector3.ZERO,"expiry removes lava and the old cool lane")
	d.telegraph("breath")
	d.damage_boss(600,0)
	check(d.phase==2 and d.state=="shift" and f.sectors==0,"phase shift cancels an impending pour")
	d.telegraph("breath")
	check(f.sectors==2 and f.axis.x<0,"the second sector follows the reversed wind")
	d.damage_boss(5,100)
	check(d.state=="break" and f.sectors==0,"stagger cancels the paired pour")
	var wave := Duel.new(48,Duel.DRAGON)
	wave.telegraph("landing")
	wave.hero = wave.boss+Vector3.BACK*3
	run_ticks(wave,wave.left-20)
	run_ticks(wave,20,"jump")
	check(wave.hp==100 and wave.echoes==["landing"],"jump over the dragon landing to collect the low wave")
	var around := true
	for id in Duel.DRAGON.selector.MOVES:
		var pinned := Duel.new(42,Duel.DRAGON)
		pinned.hero = Vector3.FORWARD*12.0
		pinned.boss = Vector3.FORWARD*10.90
		pinned.phase = 2
		pinned.telegraph(id)
		around = around and pinned.furnace.lead!=Vector3.ZERO and DragonReplay.run_to_exit(pinned)
	check(around,"run along the rim first when the dragon stands 1.1 metres in front")
	check(DragonReplay.sweep(80),"240 reachable clearings including rim starts and both phases")
	for guide in [false,true]:
		check(DragonReplay.fight(2088,guide),"dragon full fight and input replay, assist="+str(guide))

func dragon_scene(a):
	var normal:int = a.profile.fields.normal
	a.handle(KEY_2)
	a.handle(KEY_ENTER)
	check(a.duel.encounter==Duel.DRAGON and a.dragon.visible and not a.knight.visible and a.stage.caldera.visible and not a.stage.ruins.visible,"select the dragon and its six-sector arena")
	a.duel.telegraph("breath")
	a.refresh(0,true)
	check(a.fx.warning.visible and is_equal_approx(a.fx.warning_ink.get_shader_parameter("cone_sine"),3.76/8.0),"the floor cone uses the same half-angle as contact")
	a.handle(KEY_ESCAPE)
	a.handle(KEY_R)
	check(a.duel.furnace!=null and a.duel.furnace.sectors==0 and not a.fx.warning.visible and a.duel.ticks==0,"retry from pause keeps the encounter and clears the furnace")
	a.duel.bhp=1
	a.duel.energy=100
	a.handle(KEY_Q)
	for i in 80: a._physics_process(1.0/60)
	check(a.mode=="result" and a.duel.outcome=="won" and a.profile.fields.normal==normal and not a.save_error,"dragon victory cannot write the knight's record")
	a.handle(KEY_M)
	a.handle(KEY_1)
	check(a.mode=="title" and a.duel.encounter==Duel.KNIGHT and a.knight.visible and not a.dragon.visible and a.stage.ruins.visible,"return to the observatory without stale furnace geometry")

func empress_combat():
	var d := Duel.new(9,Duel.EMPRESS)
	check(Duel.EMPRESS.validation_error()=="" and d.moves.size()==3 and d.furnace==null,"the empress uses the existing encounter and attack specs")
	d.telegraph("prism")
	var pivot := d.end
	var tip := d.mirrors.tip
	check(d.left==84 and d.caught() and EmpressReplay.distance(d.hero,d.origin,d.end)>1.0,"the first return crosses the player outside the incident ray")
	d.hero = pivot
	run_ticks(d,83)
	check(d.hp==100 and d.end==pivot and d.mirrors.tip==tip and d.left==1,"the two warning segments stay fixed until contact")
	d.step()
	check(d.hits==1 and d.hp==78 and d.state=="recover","only one hit at the mirror joint")
	var overlap := Duel.new(9,Duel.EMPRESS)
	overlap.assist = true
	overlap.mirrors.cursor = 0
	overlap.telegraph("prism")
	check(overlap.left==96 and overlap.mirrors.tip.is_equal_approx(Vector3.FORWARD*12),"assist adds twelve ticks even for collinear rays")
	run_ticks(overlap,92)
	run_ticks(overlap,4,"parry")
	check(overlap.parries==1 and overlap.echoes==["prism"],"one seal for a parry on overlapping segments")
	run_ticks(overlap,25)
	run_ticks(overlap,6,"echo")
	check(overlap.mirrors.closed==1,"return the stolen ray to close the next intact mirror")
	overlap.telegraph("prism")
	check(overlap.mirrors.index==1 and not overlap.mirrors.reflected,"a closed mirror retains the incident ray only")
	run_ticks(overlap,overlap.left+5)
	check(overlap.duration==85 and overlap.mirrors.closed==-1,"the seal grants thirty more recovery ticks and expires")
	var seal := Duel.new(9,Duel.EMPRESS)
	seal.telegraph("prism")
	seal.echoes.append("frost")
	seal.left = 6
	run_ticks(seal,6,"echo")
	check(not seal.mirrors.reflected and seal.end==pivot and seal.hp==100 and seal.duration==85,"an ice echo on contact cancels the return before the hit test")
	var smash := Duel.new(9,Duel.EMPRESS)
	smash.boss = Vector3(6,0,-10)
	smash.telegraph("prism")
	smash.hero = smash.end+Vector3(-0.45,0,1.85)
	smash.left = 17
	run_ticks(smash,17,"heavy")
	check(smash.mirrors.broken[2] and not smash.mirrors.reflected and smash.end==pivot and smash.duration==55,"heavy destroys the targeted pillar on the strike tick without redirecting")
	check(smash.hp==100 and EmpressReplay.distance(smash.hero,pivot,smash.mirrors.tip)<1.0 and not smash.caught(),"the removed return cannot hurt a player standing in its former path")
	smash.telegraph("prism")
	check(smash.mirrors.index==3 and smash.mirrors.reflected,"the next cast skips shattered glass")
	smash.mirrors.broken.fill(true)
	smash.telegraph("prism")
	check(smash.mirrors.index==-1 and not smash.mirrors.reflected and smash.caught() and is_equal_approx(smash.end.length(),12.0),"no pillars leaves a direct line to the rim")
	var second := Duel.new(9,Duel.EMPRESS)
	second.telegraph("prism")
	second.damage_boss(580,0)
	check(second.phase==2 and second.state=="shift" and not second.mirrors.reflected and second.patterns.choose(2,4)=="prism","phase change interrupts the old cast and opens on a mirror")
	second.mirrors.cursor=2
	second.telegraph("prism")
	check(is_equal_approx((tip-pivot).angle_to(second.mirrors.tip-pivot),PI/10.0),"phase II tilts the outgoing path by eighteen degrees")
	var rim := Duel.new(9,Duel.EMPRESS)
	rim.hero = pivot+Vector3(-0.005,0,-0.005)
	rim.telegraph("prism")
	check((rim.mirrors.tip-pivot).normalized().distance_to((rim.hero-pivot).normalized())<0.001,"aim within one centimetre of the mirror still follows the player")
	rim.hero = pivot
	rim.mirrors.cursor = 2
	rim.telegraph("prism")
	check(rim.mirrors.tip.is_equal_approx(-pivot),"exactly at the pivot the ray returns through the centre")
	var ground := Duel.new(9,Duel.EMPRESS)
	ground.telegraph("frost")
	ground.hero = Vector3(0,0,-2)
	run_ticks(ground,66)
	check(ground.origin==Vector3(0,0,4) and ground.hp==100 and ground.state=="recover","the delayed footprint stays where it was announced")
	ground.telegraph("snow")
	run_ticks(ground,45)
	run_ticks(ground,23,"jump")
	check(ground.hp==100 and ground.echoes==["snow"],"jumping over the low wave earns its seal")
	check(EmpressReplay.sweep(256),"mirror masks and both phases agree with independent floor probes")
	for guide in [false,true]:
		check(EmpressReplay.fight(2088,guide),"empress full fight and input replay, assist="+str(guide))

func empress_scene(a):
	var records:Dictionary = a.profile.fields.duplicate()
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_DPAD_UP
	a._input(pad)
	check(a.duel.encounter==Duel.EMPRESS and a.empress.visible and a.stage.hall.visible and not a.stage.ruins.visible and not a.dragon.visible and not a.knight.visible,"select the mirror hall via D-pad up")
	a.select_pad(-1)
	a.handle(KEY_3)
	a.handle(KEY_T)
	var d = a.duel
	d.telegraph("prism")
	a.refresh(0,true)
	var hall = a.stage.hall
	var ice = hall.ice
	check(d.training and not a.fx.warning.visible and ice.get_shader_parameter("tracing") and ice.get_shader_parameter("reflected"),"the mirror floor owns the full warning in training")
	check(ice.get_shader_parameter("caster")==d.origin and ice.get_shader_parameter("pivot")==d.end and ice.get_shader_parameter("target")==d.mirrors.tip and is_equal_approx(ice.get_shader_parameter("radius"),d.width+d.HERO_RADIUS),"shader endpoints and radius come directly from Duel")
	d.left = 1
	a._physics_process(1.0/60)
	check(hall.beams[0].visible and hall.beams[1].visible and d.hits==1,"both beam meshes fire on the actual damage tick")
	d.mirrors.broken[2] = true
	a.handle(KEY_ESCAPE)
	a.handle(KEY_R)
	check(a.duel.training and not a.duel.mirrors.broken.has(true) and not hall.beams[0].visible and not ice.get_shader_parameter("tracing"),"retry restores all pillars and clears the old warning")
	a.handle(KEY_ESCAPE)
	a.handle(KEY_M)
	a.handle(KEY_ENTER)
	a.duel.bhp=1
	a.duel.energy=100
	a.handle(KEY_Q)
	for i in 80: a._physics_process(1.0/60)
	check(a.mode=="result" and a.duel.outcome=="won" and a.profile.fields==records and not a.save_error,"the empress leaves version one records alone")
	a.handle(KEY_M)
	a.handle(KEY_2)
	check(not hall.visible and not a.empress.visible and a.stage.caldera.visible and a.dragon.visible,"switching to the dragon hides the entire hall")
	a.handle(KEY_1)

func skills_combat():
	for weapon in 2:
		for id in range(1,13):
			check(SkillMatrix.probe(weapon,id)==[true,true],"benefit and limit for skill %02d with weapon %d"%[id,weapon])
	var d := Duel.new(2088)
	var valid := true
	for slots in [[],[0,1,1,0,0],[1,0,0,8,8],[0,7,0,0,0],[1,0,0,1,0],[0,1,2,7,13],[2,1,2,7,8]]:
		if d.equip(slots): valid = false
	check(valid and d.weapon==0 and d.skills.active==[0,0],"invalid choices leave gear unchanged")
	var slots := [1,1,3,7,8]
	d.equip(slots)
	slots[1] = 6
	d.step()
	check(not d.equip([0,0,0,0,0]) and d.weapon==1 and d.skills.active[0]==1,"copy the loadout before combat and reject changes during a duel")
	for side in [-1,1]:
		var air := Duel.new(2088)
		air.equip([1,0,0,0,0])
		air.left = 180
		air.dash_cd = 40
		air.step(Vector3.ZERO,"jump")
		run_ticks(air,11,"light")
		SkillMatrix.ticks(air,5,"light",Vector3.RIGHT*side)
		check(air.action=="air2" and is_equal_approx(air.hero.x,1.25*side) and air.dash_cd==23 and air.invul==0,"second aerial cut shifts once and keeps the dodge clock, side="+str(side))
		run_ticks(air,7)
		air.step(Vector3.RIGHT*side,"light")
		check(air.action=="idle" and air.air_count==2,"a third air press cannot extend the side change")
	var blocked := SkillMatrix.sample(0,1,Duel.KNIGHT)
	blocked.step(Vector3.ZERO,"jump")
	blocked.hero.x += 3
	blocked.boss = blocked.skills.takeoff
	blocked.step(Vector3.ZERO,"skill1")
	check(blocked.hero.x>2 and blocked.hero.y>0,"a boss occupying the recorded takeoff blocks recall")
	var hover := SkillMatrix.sample(1,3,Duel.KNIGHT)
	run_ticks(hover,14,"jump")
	hover.telegraph("fall")
	hover.left = 1
	hover.step(Vector3.ZERO,"skill1")
	check(hover.hits==1 and hover.skills.hover_left==0,"a high strike interrupts hovering")
	var rim := SkillMatrix.sample(1,4,Duel.KNIGHT)
	rim.hero = Vector3.RIGHT*12
	rim.echoes.append("cleave")
	rim.telegraph("fall")
	rim.left = 1
	rim.step(Vector3.BACK,"skill1")
	check(rim.hits==1 and rim.hero.length()<=12.001 and rim.echoes.is_empty(),"slip cannot evade a hit by invulnerability or pass the arena rim")
	var pier := SkillMatrix.sample(1,6,Duel.EMPRESS)
	pier.hero = pier.mirrors.sites[0]*0.75
	pier.telegraph("frost")
	pier.left = 2
	run_ticks(pier,12,"skill1")
	check(pier.hits==1 and not pier.mirrors.broken.has(true),"interrupting the pillar strike before tick eight leaves it intact")
	var witness := SkillMatrix.sample(1,12,Duel.KNIGHT)
	witness.phase = 2
	witness.hero = witness.boss+Vector3.BACK*2
	witness.telegraph("twin")
	witness.left = 1
	witness.step()
	witness.hero = Vector3.BACK*10
	run_ticks(witness,13)
	witness.left = 1
	witness.step()
	check(witness.move=="return" and witness.hits==1 and not witness.skills.heal_ready,"taking the first hit disqualifies the full twin sequence")
	var hot := SkillMatrix.sample(1,5,Duel.DRAGON)
	hot.furnace.sectors = 1
	hot.furnace.axis = Vector3.BACK
	hot.furnace.burning = 7
	hot.step(Vector3.ZERO,"skill1")
	check(hot.hp==100 and hot.furnace.burning==6 and hot.furnace.cool!=Vector3.ZERO,"quench underfoot wins the tie with a burn pulse")

func gear_scene(a):
	var b = a.controls.bindings
	check(b.skill_label(false,0)=="Z" and b.skill_label(false,1)=="X" and b.skill_label(true,0)=="D←" and b.skill_label(true,1)=="D→","both active skills have keyboard and pad shortcuts")
	b.bind(Bindings.KEYBOARD,"dash",KEY_Z)
	b.bind(Bindings.PAD,"jump",JOY_BUTTON_DPAD_LEFT)
	check(b.skill_label(false,0)=="X" and b.skill_label(false,1)=="V" and b.skill_label(true,0)=="D→" and b.skill_label(true,1)=="D↓","active skill prompts leave custom dash and jump mappings intact")
	b.reset()
	send_button(KEY_B)
	send_button(KEY_RIGHT)
	check(a.gear.visible and a.hero.dual and a.hero.twins.size()==2 and not a.hero.procedural_grip.visible,"the gear preview equips two distinct grips")
	var pose := Duel.new(2088)
	pose.equip([1,0,0,0,0])
	var clear := true
	var tips := true
	var traced := 0
	for action in ["idle","light1","light2","light3","heavy","air1","air2","plunge","parry","counter","echo","totality","hurt","dash"]:
		pose.start(action)
		var timing := pose.attack_data(action) if pose.ATTACKS.has(action) else [0,19]
		for tick in timing[1]:
			pose.age = tick+1
			a.hero.pose(pose,float(tick)/60)
			for grip in a.hero.twins:
				for point in [Vector3(0.13,1.13,0),Vector3(0,-0.22,0),Vector3.ZERO]:
					if grip.to_global(point).y<0: clear = false
			if pose.age==timing[0]-1:
				var grip = a.hero.twins[0 if action in ["light2","air2"] else 1]
				tips = tips and a.hero.sword==grip
				if not a.hero.trail.history.is_empty():
					traced += 1
					tips = tips and a.hero.trail.history[0][1].is_equal_approx(grip.to_global(Vector3(0.13,1.13,0)))
	check(clear,"both tips and grips stay above the floor in fourteen dual poses")
	check(tips and traced>0,"the swing alternates grips and the ribbon reaches the curved tip")
	send_button(KEY_DOWN)
	send_button(KEY_RIGHT)
	send_button(KEY_DOWN)
	send_button(KEY_RIGHT)
	check(a.gear.draft==[1,1,2,0,0] and a.gear.equipped==[0,0,0,0,0],"draft skills skip duplicate slots without overwriting equipped gear")
	send_button(KEY_ESCAPE)
	check(not a.gear.visible and not a.hero.dual and a.hero.procedural_grip.visible and not a.hero.twins[0].visible,"cancel restores the old silhouette")
	send_button(JOY_BUTTON_B,4)
	send_button(JOY_BUTTON_DPAD_RIGHT,4)
	send_button(JOY_BUTTON_DPAD_UP,4)
	send_button(JOY_BUTTON_DPAD_LEFT,4)
	send_button(JOY_BUTTON_A,4)
	check(not a.gear.visible and a.mode=="title" and a.gear.equipped==[1,0,0,0,12],"pad applies a passive and dual grips without leaving the title")
	send_button(KEY_B)
	send_button(MOUSE_BUTTON_LEFT,-2,Vector2(445,190))
	send_button(MOUSE_BUTTON_LEFT,-2,Vector2(448,425))
	send_button(MOUSE_BUTTON_LEFT,-2,Vector2(261,520))
	check(not a.gear.visible and a.gear.equipped==[0,0,0,0,0] and not a.hero.dual,"pointer selection restores the base loadout")
	send_button(KEY_3)
	send_button(KEY_B)
	for code in [KEY_RIGHT,KEY_DOWN,KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_DOWN,KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_LEFT,KEY_ENTER]:
		send_button(code)
	send_button(KEY_T)
	check(a.duel.weapon==1 and a.duel.echoes==["breath"] and a.duel.echo_cap()==2 and a.duel.skills.active==[1,6],"menu choices reach the new duel, including the carried fire seal")
	var home:Vector3 = a.duel.hero
	send_button(KEY_SPACE)
	a.drive()
	a.duel.hero.x += 2
	send_button(KEY_Z)
	a.drive()
	check(a.duel.hero==home and a.duel.skills.recall_left==0,"the first keyboard skill recalls through the actual input queue")
	a.duel.hero = a.duel.mirrors.sites[2]*0.72
	a.duel.telegraph("prism")
	send_button(JOY_BUTTON_DPAD_RIGHT,4)
	for i in 8: a._physics_process(1.0/60)
	check(a.duel.mirrors.broken[2] and not a.stage.hall.ice.get_shader_parameter("reflected"),"the second pad skill breaks a live ray and updates the floor")
	send_button(KEY_R)
	a.duel.telegraph("frost")
	send_button(KEY_E)
	for i in 6: a._physics_process(1.0/60)
	check(a.hero.dual and not a.duel.mirrors.broken.has(true) and a.stage.hall.ice.get_shader_parameter("mist") and a.duel.left==84,"retry retains gear and resets the pillars, then mist delays only the footprint")
	send_button(KEY_ESCAPE)
	send_button(KEY_M)
	send_button(KEY_1)
	send_button(KEY_ENTER)
	a.duel.bhp=1
	a.duel.energy=100
	send_button(KEY_Q)
	for i in 80: a._physics_process(1.0/60)
	check(a.mode=="result" and a.duel.outcome=="won" and a.profile.fields.normal==0 and not a.save_error,"the classic v1 record excludes a custom loadout")
	send_button(KEY_M)
	a.gear.equipped = [0,0,0,0,0]
	a.hero.equip_twins(false)
	a.select_pad(-1)

func integration():
	var a = load("res://game/arena.tscn").instantiate()
	a.profile.path = "user://suite-"+str(Time.get_ticks_usec())+"/missing/profile.cfg"
	root.add_child(a)
	a.set_physics_process(false)
	observatory(a.stage)
	gear_scene(a)
	dragon_scene(a)
	empress_scene(a)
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
	pair_contact(a)
	parry_recovery(a)
	rig_transitions(a)
	knight_signals(a)
	knight_contact(a)
	knight_interruption(a.knight)
	warning_area(a)
	boss_hud(a.hud)
	impact_cues(a)
	cinematic_cues(a)
	empty_echo(a)
	echo_hud(a)
	interruptions(a)
	remapping(a)
	stick_limits(a)
	frame_history(a)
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
	# The simulated ticks above all run in one frame. Let the mixer finish the
	# last sounds before destroying the arena, including the slower Q cue.
	var deadline := Time.get_ticks_msec()+2000
	while a.sound.voices.any(func(voice): return voice.playing) and Time.get_ticks_msec()<deadline:
		await process_frame
	check(not a.sound.voices.any(func(voice): return voice.playing),"the final audio voices drain before arena teardown")
	a.queue_free()

func _initialize():
	call_deferred("run")

func run():
	windows()
	lance_rush()
	boundaries()
	combat_feedback()
	abilities()
	repeated_attacks()
	attack_markers()
	attack_validation()
	boss_patterns()
	dragon_combat()
	empress_combat()
	skills_combat()
	persistence()
	stress()
	await integration()
	await process_frame
	await create_timer(0.35).timeout
	print("RESULT ",checks-fails,"/",checks," failed=",fails)
	quit(1 if fails else 0)
