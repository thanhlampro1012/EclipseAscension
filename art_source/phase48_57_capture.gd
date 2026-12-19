extends SceneTree

# 6-Panel Visual Audit for Pha 48..57 ("Luffy vs Doflamingo" 10-Phase Big Update):
# 1. Rim-Guard Camera Test: Hero standing right at Ø70m edge facing inward toward Boss & North Boss Gate (ZERO occlusion!)
# 2. 2.2s Cinematic Boss Gate Entrance: Knight descending through Solar Sun Portal right in front of North Boss Gate!
# 3. 29 · Liên Hoàn Bộc Phá (7-Hit Shonen Gatling Rush + 5 Combat Clones + Shock Cones!)
# 4. 30 · Bá Vương Chấn Thiên (Conqueror's Haki Crimson-Black Dome + Flying 3D Physics Boulders + Wano Impact Frame!)
# 5. 31 · Thiên Tuyến Đoạn Không (12 Crimson-Gold Doflamingo Energy Strings) + Shattered 3D Floor Craters!
# 6. Upgraded 4x8 32-Skill Picker ([N]) + 4 1-Click Quick-Deck Presets!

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
	var tmp_cfg := OS.get_user_data_dir()+"/cap48_57_"+str(OS.get_process_id())+".cfg"
	arena.profile.path = tmp_cfg
	root.add_child(arena)
	arena.profile.arena_scale_idx = 2
	arena.profile.fierce_mode = true
	arena.profile.deck = [29,30,31,32]
	arena.set_physics_process(false)
	arena.set_process_input(false)
	await wait_frames(4)

	var panels:Array[Image] = []

	# Panel 1: Rim-Guard Camera Test! Hero stands right at the south rim (z=+33.2m on Ø70m arena) with back to perimeter facing inward toward Boss & North Boss Gate!
	arena.select_encounter(Duel.CONSTRUCT)
	arena.select_hero(HeroSpec.RONIN)
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.launch(false,4801)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(2.0,0,33.2)
	arena.duel.boss = Vector3(0.0,0,18.0)
	arena.duel.facing = Vector3.FORWARD
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 2: 2.2s Cinematic Boss Gate Entrance (Knight descending from blazing Sun Portal right in front of the Monumental North Boss Gate!)
	arena.select_encounter(Duel.KNIGHT)
	arena.select_hero(HeroSpec.VALKYRIE)
	arena.profile.weapon_choice = WeaponSpec.SPEAR
	arena.launch(false,4802)
	var gate_p:Vector3 = arena.stage.perimeter.get_gate_position()
	arena.duel.hero = Vector3(0,0,-18.0)
	arena.duel.boss = Vector3(0,0,-26.5)
	arena.entrance.set_preview("knight",arena.duel.boss,0.38,gate_p)
	arena.intro_timer = 1.35
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 3: 29 · Liên Hoàn Bộc Phá (7-Hit Shonen Gatling Barrage + 5 Combat Clones + Shock Cones!)
	arena.select_encounter(Duel.SHOGUN)
	arena.select_hero(HeroSpec.PHANTOM)
	arena.profile.weapon_choice = WeaponSpec.DUAL
	arena.profile.deck = [29,30,31,32]
	arena.launch(false,4803)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,2.8)
	arena.duel.boss = Vector3(0,0,-1.8)
	arena.duel.begin("recover",90)
	arena.duel.step(Vector3.ZERO,"tech1")
	for t in 14:
		arena.duel.step()
		for e in arena.duel.events: arena.fx.burst(e,arena.duel)
		arena.fx.update_fx(1.0/60.0)
	arena.time = 1.8
	arena.cam.yaw = -0.32
	arena.cam.pitch = 0.28
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 4: 30 · Bá Vương Chấn Thiên (Conqueror's Haki Crimson-Black Lightning Dome + Flying 3D Physics Boulders + Wano Impact Flash + Shattered Floor Crater!)
	arena.select_encounter(Duel.CONSTRUCT)
	arena.select_hero(HeroSpec.RONIN)
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.profile.deck = [29,30,31,32]
	arena.launch(false,4804)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,3.4)
	arena.duel.boss = Vector3(0,0,-2.0)
	arena.duel.begin("recover",90)
	arena.duel.step(Vector3.ZERO,"tech2")
	for t in 14:
		arena.duel.step()
		for e in arena.duel.events: arena.fx.burst(e,arena.duel)
		arena.fx.update_fx(1.0/60.0)
	arena.hud.trigger_impact_frame(0.068)
	arena.time = 2.4
	arena.cam.yaw = 0.28
	arena.cam.pitch = 0.28
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 5: 31 · Thiên Tuyến Đoạn Không (12 Crimson-Gold Doflamingo Energy Strings) + 32 · Đại Địa Phá Toái Crater vs 14m Sky-Wyvern!
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.select_hero(HeroSpec.WARDEN)
	arena.profile.weapon_choice = WeaponSpec.SINGLE
	arena.profile.deck = [29,30,31,32]
	arena.launch(false,4805)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,4.8)
	arena.duel.boss = Vector3(0,0,-2.2)
	arena.duel.begin("recover",90)
	arena.fx.destruction.add_crater(Vector3(-3.0,0,-1.2),3.2,"earth",arena.duel.radius)
	arena.fx.destruction.spawn_debris(Vector3(0,0,-2.0),16,1.25)
	arena.fx.destruction.advance(0.28)
	arena.duel.step(Vector3.ZERO,"tech3")
	for t in 14:
		arena.duel.step()
		for e in arena.duel.events: arena.fx.burst(e,arena.duel)
		arena.fx.update_fx(1.0/60.0)
	arena.time = 3.2
	arena.cam.yaw = -0.34
	arena.cam.pitch = 0.26
	arena.refresh(0.016,true)
	panels.append(await snap_panel())

	# Panel 6: 4x8 32-Skill Picker ([N]) + 4 1-Click Quick-Deck Preset Buttons!
	arena.change("title")
	arena.select_encounter(Duel.CONSTRUCT)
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
	var out_path := "res://art_source/Phase48_57_Shonen_BigUpdate.png"
	var err := sheet.save_png(out_path)
	print("CAPTURE_48_57 ok=",err==OK," path=",out_path)

	for ext in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(tmp_cfg+ext): DirAccess.remove_absolute(tmp_cfg+ext)
	arena.sound.silence()
	arena.free()
	quit(0 if err==OK else 1)
