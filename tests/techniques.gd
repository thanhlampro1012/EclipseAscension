extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const Profile = preload("res://game/core/profile.gd")
const TechniqueSpec = preload("res://game/core/technique_spec.gd")
const Vessel = preload("res://game/art/vessel.gd")

var faults := 0
var cases := 0

func check(ok:bool,msg:String):
	cases += 1
	if ok: return
	faults += 1
	printerr("FAIL [techniques]: ",msg)

func _initialize():
	call_deferred("run")

func run():
	# 1. Deck validation & unique swap
	check(TechniqueSpec.valid_deck([1,2,3,4]) and TechniqueSpec.valid_deck([5,6,7,8]),"valid 4-skill decks")
	check(not TechniqueSpec.valid_deck([1,1,3,4]) and not TechniqueSpec.valid_deck([0,2,3,4]),"rejects duplicate or zero skills")

	# 2. All 8 skills deal expected combat effects & start exact cooldowns
	# Skill 1: Nguyệt Trảm (ranged crescent projectile)
	var d := Duel.new(2088,Duel.KNIGHT)
	d.hero = Vector3(0,0,5.2)
	d.boss = Vector3(0,0,-2.0)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech1")
	for i in 26: d.step()
	check(d.bhp==Duel.MAX_BOSS-14 and d.tech.cd[0]>320 and d.energy>=8,"Nguyệt Trảm travels across arena and hits boss")

	# Skill 2: Ảnh Kích (phantom blink behind boss + scissor cut)
	d = Duel.new(2088,Duel.KNIGHT)
	d.hero = Vector3(0,0,4.0)
	d.boss = Vector3(0,0,-1.5)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech2")
	check(d.hero.z<0.0 and d.invul>=10,"Ảnh Kích blinks past boss with i-frames")
	for i in 27: d.step()
	check(d.bhp==Duel.MAX_BOSS-16 and d.action=="idle","Ảnh Kích lands scissor slash and recovers")

	# Skill 3: Thiên Ấn (celestial starfall pillar)
	d = Duel.new(2088,Duel.KNIGHT)
	d.hero = Vector3(0,0,5.8)
	d.boss = Vector3(0,0,-3.0)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech3")
	for i in 25: d.step()
	check(d.bhp==Duel.MAX_BOSS-19 and d.stagger==26,"Thiên Ấn calls remote celestial pillar on boss")

	# Skill 4: Nhật Giáp (heal + pulse + 50% damage shield)
	d = Duel.new(2088,Duel.KNIGHT)
	d.hp = 70
	d.hero = Vector3(0,0,1.2)
	d.boss = Vector3(0,0,-1.2)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech4")
	for i in 18: d.step()
	check(d.hp==80 and d.tech.aegis_ticks>200 and d.bhp==Duel.MAX_BOSS-10,"Nhật Giáp heals +10 HP, pulses boss, and raises shield")
	d.hurt(20,false)
	check(d.hp==70 and d.tech.aegis_ticks==0,"Nhật Giáp halves incoming hit and consumes ward")

	# Skills 5..8 in second deck [5,6,7,8]
	# Skill 5: Liên Vũ (3-hit 360 cyclone = 6+6+9 = 21 dmg)
	d = Duel.new(2088,Duel.KNIGHT)
	d.tech.equip([5,6,7,8])
	d.hero = Vector3(0,0,1.1)
	d.boss = Vector3(0,0,-1.1)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech1")
	for i in 25: d.step()
	check(d.bhp==Duel.MAX_BOSS-21 and d.landed==3,"Liên Vũ lands 3 whirlwind hits")

	# Skill 6: Phá Không (rising uppercut into mid-air)
	d = Duel.new(2088,Duel.KNIGHT)
	d.tech.equip([5,6,7,8])
	d.hero = Vector3(0,0,1.2)
	d.boss = Vector3(0,0,-1.2)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech2")
	for i in 12: d.step()
	check(d.hero.y>0.65 and d.bhp==Duel.MAX_BOSS-15,"Phá Không launches Warden airborne while slicing boss")

	# Skill 7: Huyết Nhật (dash pierce + Phase II execute bonus 28)
	d = Duel.new(2088,Duel.KNIGHT)
	d.tech.equip([5,6,7,8])
	d.phase = 2
	d.bhp = 500
	d.hero = Vector3(0,0,3.4)
	d.boss = Vector3(0,0,-1.2)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech3")
	for i in 25: d.step()
	check(d.bhp==472 and d.ground(d.hero).distance_to(d.boss)<2.2,"Huyết Nhật lunges 3.6m and deals 28 execute damage in Phase II")

	# Skill 8: Tinh Lưu (back-glide + cd reset + +28% Q energy)
	d = Duel.new(2088,Duel.KNIGHT)
	d.tech.equip([5,6,7,8])
	d.dash_cd = 35
	d.parry_cd = 22
	d.energy = 40
	d.begin("recover",90)
	var z0 := d.hero.z
	d.step(Vector3.ZERO,"tech4")
	for i in 16: d.step()
	check(d.dash_cd==0 and d.parry_cd==0 and d.energy==68 and d.hero.z>z0+1.5,"Tinh Lưu back-glides, clears dash/parry CD, and charges +28% Q")

	# 3. Pose & blade-above-floor safety across all 8 skills on Single & Dual weapons
	var hero := Vessel.new()
	root.add_child(hero)
	var pose_ok := true
	for dual in [false,true]:
		hero.equip_twins(dual)
		for id in range(1,9):
			var act:String = TechniqueSpec.ACTIONS[id]
			var tm:Array = TechniqueSpec.SPECS[id]
			var pd := Duel.new(2088)
			pd.weapon = 1 if dual else 0
			for f in range(1,tm[1]+1):
				pd.ticks = f
				pd.action = act
				pd.age = f
				hero.pose(pd,float(f)/60.0)
				var grips := [hero.twins[0],hero.twins[1]] if dual else [hero.procedural_grip]
				var tip_local := Vector3(0.13,1.13,0) if dual else Vector3.UP*1.56
				for g in grips:
					var tip:Vector3 = g.to_global(tip_local)
					if not tip.is_finite() or tip.y<-0.05: pose_ok = false
	hero.free()
	check(pose_ok,"all 8 technique animations keep blade tips finite and clear of floor on Single & Dual")

	# 4. Live Arena & LoL Skill Picker UI integration
	var arena = load("res://game/arena.tscn").instantiate()
	var tmp_cfg := OS.get_user_data_dir()+"/tech_test_"+str(OS.get_process_id())+".cfg"
	arena.profile.path = tmp_cfg
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.launch(true,2088)
	arena.handle(KEY_N)
	check(arena.hud.skill_bar.open,"KEY_N opens on-screen 8-skill LoL picker")
	arena.hud.skill_bar.assign(arena,0,5)
	arena.hud.skill_bar.assign(arena,2,7)
	arena.handle(KEY_N)
	check(not arena.hud.skill_bar.open and arena.duel.tech.slots==[5,2,7,4],"picker assigns skills to slots 1 & 3 and closes cleanly")
	var reload_p := Profile.new()
	reload_p.path = tmp_cfg
	check(reload_p.load_profile() and reload_p.deck==[5,2,7,4],"custom 4-skill deck persists in Profile v2")
	for ext in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(tmp_cfg+ext): DirAccess.remove_absolute(tmp_cfg+ext)
	arena.sound.silence()
	arena.queue_free()
	arena = null
	await create_timer(0.06).timeout
	await process_frame
	await process_frame

	print("TECHNIQUES cases=",cases," faults=",faults)
	quit(1 if faults>0 else 0)
