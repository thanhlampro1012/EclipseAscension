extends SceneTree

# 6-Panel Visual Inspection Capture for Pha 42..47 (Wave 2):
# 1. Lobby: 8-Hero Portrait Strip + Male Swordsman (HeroRonin) + Ø70m Rock & Tree Perimeter Ring
# 2. Armored Twin-Tail Valkyrie (HeroValkyrie) + Blazing Solar Sun-Portal Boss Entrance
# 3. Wolf-Cut Shinobi (HeroShadow) + 25 · Địa Chấn Nham Thạch + Persistent 3D Shattered Floor Craters
# 4. 27 · Huyền Mộc Hoa Vũ (3D Spirit-Sakura Tree) in Ø70m Rock-and-Tree-Ringed Arena
# 5. 28 · Băng Hỏa Lưỡng Nghi (Twin Frost + Fire Pillars) vs Cel-Anime Sky-Wyvern + Craters
# 6. 28-Skill Elemental Picker Grid ([N] 4x7) with Vô Cực 70m & 8 Heroes

const Duel = preload("res://game/core/duel.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")

func _initialize():
	call_deferred("run")

func wait_frames(n:=4):
	for i in n:
		await process_frame

func snap_panel() -> Image:
	await wait_frames(5)
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(640,360,Image.INTERPOLATE_LANCZOS)
	return img

func run():
	root.size = Vector2i(1280,720)
	var arena = load("res://game/arena.tscn").instantiate()
	var tmp_cfg := OS.get_user_data_dir()+"/cap42_47_"+str(OS.get_process_id())+".cfg"
	arena.profile.path = tmp_cfg
	root.add_child(arena)
	arena.profile.arena_scale_idx = 2
	arena.profile.fierce_mode = true
	arena.profile.deck = [25,26,27,28]
	arena.set_physics_process(false)
	arena.set_process_input(false)
	await wait_frames(4)

	var panels:Array[Image] = []

	# Panel 1: Lobby — Male Swordsman (HeroRonin) + 8-Hero Portrait Strip + Ø70m Rock & Maple Tree Perimeter
	arena.select_encounter(Duel.CONSTRUCT)
	arena.select_hero(HeroSpec.RONIN)
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.apply_player_loadout()
	arena.entrance.clear()
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 2: Armored Twin-Tail Valkyrie (HeroValkyrie) + Blazing Solar Sun-Portal Boss Entrance!
	arena.select_encounter(Duel.KNIGHT)
	arena.select_hero(HeroSpec.VALKYRIE)
	arena.profile.weapon_choice = WeaponSpec.SPEAR
	arena.launch(false,4202)
	arena.duel.hero = Vector3(0,0,5.4)
	arena.duel.boss = Vector3(0,0,-3.2)
	arena.duel.facing = Vector3.FORWARD
	arena.entrance.set_preview("knight",arena.duel.boss,0.44)
	arena.cam.yaw = 0.22
	arena.cam.pitch = 0.24
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 3: Wolf-Cut Shinobi (HeroShadow) + 25 · Địa Chấn Nham Thạch + Persistent 3D Shattered Floor Craters!
	arena.select_encounter(Duel.SHOGUN)
	arena.select_hero(HeroSpec.PHANTOM)
	arena.profile.weapon_choice = WeaponSpec.DUAL
	arena.profile.deck = [25,26,27,28]
	arena.launch(false,4203)
	arena.entrance.clear()
	arena.duel.hero = Vector3(-1.4,0,3.2)
	arena.duel.boss = Vector3(0.4,0,-1.4)
	arena.duel.begin("recover",90)
	# Pre-scar floor with 2 real battle craters (Boss slam + fire blast) plus Skill 25 earth crater!
	arena.fx.destruction.add_crater(Vector3(-3.8,0,-0.4),2.65,"fire",arena.duel.radius)
	arena.fx.destruction.add_crater(Vector3(3.4,0,-2.2),2.55,"ice",arena.duel.radius)
	arena.fx.destruction.advance(0.45)
	arena.duel.step(Vector3.ZERO,"tech1")
	for t in 13:
		arena.duel.step()
		for e in arena.duel.events: arena.fx.burst(e,arena.duel)
		arena.fx.update_fx(1.0/60.0)
	arena.time = 1.6
	arena.cam.yaw = -0.34
	arena.cam.pitch = 0.34
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 4: Sculpted AnimeHeroine + 27 · Huyền Mộc Hoa Vũ (3D Spirit-Sakura Tree) in Ø70m Rock & Tree Arena!
	arena.select_encounter(Duel.CONSTRUCT)
	arena.select_hero(HeroSpec.WARDEN)
	arena.profile.weapon_choice = WeaponSpec.SINGLE
	arena.profile.deck = [25,26,27,28]
	arena.launch(false,4204)
	arena.entrance.clear()
	arena.duel.hero = Vector3(0.0,0,4.2)
	arena.duel.boss = Vector3(0.0,0,-2.2)
	arena.duel.begin("recover",90)
	arena.duel.step(Vector3.ZERO,"tech3")
	for t in 12:
		arena.duel.step()
		for e in arena.duel.events: arena.fx.burst(e,arena.duel)
		arena.fx.update_fx(1.0/60.0)
	arena.time = 2.2
	arena.cam.yaw = 0.42
	arena.cam.pitch = 0.28
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 5: 28 · Băng Hỏa Lưỡng Nghi (Twin Frost+Fire Pillars) vs 14m Sky-Wyvern + Floor Craters!
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.select_hero(HeroSpec.FROSTMOON)
	arena.profile.weapon_choice = WeaponSpec.SCYTHE
	arena.profile.deck = [25,26,27,28]
	arena.launch(false,4205)
	arena.entrance.clear()
	arena.duel.hero = Vector3(0.0,0,5.2)
	arena.duel.boss = Vector3(0.0,0,-2.5)
	arena.duel.begin("recover",90)
	arena.fx.destruction.add_crater(Vector3(-3.2,0,-1.2),2.8,"void",arena.duel.radius)
	arena.fx.destruction.advance(0.4)
	arena.duel.step(Vector3.ZERO,"tech4")
	for t in 14:
		arena.duel.step()
		for e in arena.duel.events: arena.fx.burst(e,arena.duel)
		arena.fx.update_fx(1.0/60.0)
	arena.time = 3.1
	arena.cam.yaw = -0.36
	arena.cam.pitch = 0.26
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 6: 28-Skill Full-Elemental Picker Grid ([N] 4x7) + Vô Cực 70m!
	arena.change("title")
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.select_hero(HeroSpec.RONIN)
	arena.entrance.clear()
	arena.handle(KEY_N)
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	var sheet := Image.create(1920,720,false,Image.FORMAT_RGBA8)
	for idx in 6:
		var gx := (idx%3)*640
		var gy := (idx/3)*360
		sheet.blit_rect(panels[idx],Rect2i(0,0,640,360),Vector2i(gx,gy))
	var out_path := "res://art_source/Phase42_47_Roster_Elements_World.png"
	var err := sheet.save_png(out_path)
	print("CAPTURE_42_47 ok=",err==OK," path=",out_path)

	for ext in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(tmp_cfg+ext): DirAccess.remove_absolute(tmp_cfg+ext)
	arena.sound.silence()
	arena.free()
	quit(0 if err==OK else 1)
