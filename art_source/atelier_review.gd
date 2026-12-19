extends SceneTree
# An isolated 1080p viewport avoids resizing the play camera or the desktop.
const Duel = preload("res://game/core/duel.gd")
const Vessel = preload("res://game/art/vessel.gd")
const Drake = preload("res://game/art/drake.gd")
const Empress = preload("res://game/art/empress.gd")
var viewport := SubViewport.new()
var camera := Camera3D.new()
var env := Environment.new()
var folder:String
var actor
var d:Duel
var log_file:FileAccess
var quick:bool
var first:bool
var faults := 0

func _initialize():
	call_deferred("review")

func setup():
	viewport.size = Vector2i(1920,1080)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_3d = Viewport.MSAA_4X
	root.add_child(viewport)
	viewport.add_child(camera)
	camera.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("334361")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c4d4ff")
	env.ambient_light_energy = .32
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = false
	env.adjustment_enabled = true
	for pair in [[Vector3(-3,4,-5),"fff2da",1.1],[Vector3(4,2,4),"9fe0ff",1.55],
			[Vector3(3,1,-3),"e4cfff",.33]]:
		var light := DirectionalLight3D.new()
		viewport.add_child(light)
		light.position = pair[0]
		light.look_at(Vector3.ZERO)
		light.light_color = Color(pair[1])
		light.light_energy = pair[2]
		light.shadow_enabled = pair[2]==1.1
		light.directional_shadow_max_distance = 22.
	camera.position = Vector3(0,1,-5)
	camera.look_at(Vector3.UP)

func review():
	var args := OS.get_cmdline_user_args()
	folder = args[0]+"/"
	if DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	quick = args.has("quick")
	first = args.has("first")
	log_file = FileAccess.open(folder+"views.csv",FileAccess.WRITE)
	log_file.store_line("name,metres,fov,saturation,video_bytes,texture_bytes,buffer_bytes,draws,ortho_height_m")
	setup()
	for id in ["Warden","Knight","Drake","Empress"]:
		for i in 12: await RenderingServer.frame_post_draw
		record(id+"_empty",0.)
		await exhibit(id)
		actor.free()
	log_file.close()
	viewport.queue_free()
	await process_frame
	quit(1 if faults else 0)

func record(tag:String,gap:float):
	log_file.store_csv_line(PackedStringArray([tag,gap,camera.fov,env.adjustment_saturation,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			camera.size if camera.projection==Camera3D.PROJECTION_ORTHOGONAL else 0]))
	log_file.flush()

func exhibit(id:String):
	var beast := id=="Drake"
	var queen := id=="Empress"
	var knight := id=="Knight"
	d = Duel.new(2088,Duel.DRAGON if beast else Duel.EMPRESS if queen else Duel.KNIGHT)
	d.phase = 1 if first else 2
	d.hero = Vector3.FORWARD*6
	d.boss = Vector3.ZERO
	d.face = Vector3.FORWARD
	d.facing = Vector3.FORWARD
	d.state = "idle"
	if beast or queen:
		actor = Drake.new() if beast else Empress.new()
		d.telegraph("breath" if beast else "prism")
		for i in int(d.duration*.7): d.step()
	else:
		actor = Vessel.new(knight)
		if not knight:
			d.hero = Vector3.ZERO
			d.boss = Vector3.FORWARD*6
	viewport.add_child(actor)
	actor.pose(d,.42)
	var facing:Basis = actor.global_basis.orthonormalized()
	if not beast and not queen:
		actor.glow.hide()
		actor.trail.hide()
	var joints:Dictionary = actor.skin.joints if beast or queen else actor.star.joints
	var face:Vector3 = joints.head.global_position
	var head := face+Vector3.FORWARD*.47 if beast else face
	var framing:float = {"Drake":2.04,"Empress":1.83,"Knight":2.31,"Warden":1.06}[id]
	var fov:float = {"Drake":88.,"Empress":49.,"Knight":68.,"Warden":33.}[id]
	for i in 8: await RenderingServer.frame_post_draw
	await photo(id+"_face",head,facing*Vector3(.38,.022,-1),2,60. if beast else 32. if knight else 18. if queen else 14.)
	if beast:
		await photo(id+"_wing",Vector3(2.79,3.13,.4),Vector3(.27,.24,-1),5,52)
	elif queen:
		await photo(id+"_hand",joints.grip_L.to_global(Vector3.DOWN*.085),Vector3(-.91,-.46,-.54),2,15)
	else:
		await photo(id+"_grip",joints.grip_R.to_global(Vector3.UP*.055),joints.grip_R.global_basis*Vector3(1,.32,-.92),2,20 if knight else 13)
	if quick:
		await photo(id+"_full",Vector3.UP*framing,Vector3(.37,.067,-1),5,fov)
		await photo(id+"_rear",Vector3.UP*framing,Vector3(-.24,.09,1),5,fov)
	else:
		var sheet := Image.create_empty(5120,2160,false,Image.FORMAT_RGB8)
		for row in 6:
			var gap:float = [2,5,12][row/2]
			# Orthographic at 5 m so the near wing cannot hide the other half
			# of the silhouette. Keep a shared perspective lens at 12 m.
			camera.projection = Camera3D.PROJECTION_ORTHOGONAL if gap==5 else Camera3D.PROJECTION_PERSPECTIVE
			camera.size = {"Drake":6.6,"Knight":6.6,"Warden":2.8,"Empress":4.7}[id]
			env.adjustment_saturation = 1.0 if row%2==0 else 0.
			for col in 8:
				var elevation := .18 if beast and gap==5 else .075
				if gap==2 and col in [3,4,5] and (knight or beast): elevation = 1.13
				var axis := facing*Vector3(0,elevation,-1).rotated(Vector3.UP,TAU*col/8)
				var tag := "%s_%02d_%d_%03d"%[id,gap,row%2,45*col]
				var target := head if gap==2 else Vector3.UP*framing
				if beast and gap>2: target += facing.z*1.03
				if queen and gap==2: target.y += .11
				var degrees := (69. if beast else 39. if knight or queen else 22.) if gap==2 else fov
				if gap==12: degrees = 40.
				var frame := await photo(tag,target,axis,gap,degrees)
				frame.resize(640,360,Image.INTERPOLATE_LANCZOS)
				sheet.blit_rect(frame,Rect2i(0,0,640,360),Vector2i(col*640,row*360))
		if sheet.save_png(folder+id+".png")!=OK: faults += 1
		env.adjustment_saturation = 1.
	if id=="Warden":
		actor.equip_twins(true)
		d.weapon = Duel.WeaponSpec.DUAL
		actor.pose(d,.42)
		for side in ["_L","_R"]:
			var grip:Node3D = joints["grip"+side]
			await photo(id+"_twin"+side,grip.to_global(Vector3.UP*.055),grip.global_basis*Vector3(-1 if side=="_L" else 1,.27,-.84),2,13)
	print("REVIEW ",id," faults=",faults)

func photo(tag:String,target:Vector3,axis:Vector3,gap:float,degrees:float) -> Image:
	camera.fov = degrees
	camera.position = target+axis.normalized()*gap
	camera.look_at(target)
	for i in 4: await RenderingServer.frame_post_draw
	var img := viewport.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if img.get_size()!=Vector2i(1920,1080) or img.save_png(folder+tag+".png")!=OK: faults += 1
	record(tag,target.distance_to(camera.position))
	return img
