extends "res://tests/mvp_reference.gd"
# Run explicitly, outside the game. One seed and one live pose per comparison.
const Study = preload("res://art_source/m06_shape.gd")
const Lithe = preload("res://art_source/m06_lithe.gd")
const Anime = preload("res://art_source/m06_anime.gd")
const Tall = preload("res://art_source/m06_tall.gd")
const Forge = preload("res://game/art/forge.gd")
const TITLES := ["A    /    PHONG DỰC","B    /    NHẬT THÀNH","C    /    SONG NGUYỆT","D    /    VŨ ẢNH","E    /    TINH VŨ","E+    /    TINH VŨ"]
const CODES := ["A","B","C","D","E","Tall"]
var moments := [0,103,104,105,748,749,750]
var studies := [0,1,2]
var columns := ["A","B","C"]
var stage
var camera:Camera3D
var sky:Environment
var caption:Label
var figures := []
var frame_count := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size() not in [2,3] or args[0].is_empty() or args[1] not in ["quick","studio","arena","turn","film"] or (args.size()==3 and args[2] not in ["D","E","Tall"]):
		printerr("Expected a fresh output directory and quick|studio|arena|turn|film [D|E|Tall]")
		quit(2)
		return
	folder = args[0]
	mode = args[1]
	if args.size()==3:
		var last_id := CODES.find(args[2])
		studies = [last_id-1,last_id]
		columns = [CODES[studies[0]],args[2]]
		if mode=="arena":
			moments = [0,16,57,103,104,105,145,691,748,749,750]
			columns.push_front("base")
	if mode=="film": studies = [studies.back() if args.size()==3 else 3]
	if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK:
		printerr("Use a new directory for every capture")
		quit(2)
		return
	folder += "/"
	call_deferred("review")

func review():
	if DisplayServer.get_name()=="headless":
		printerr("A rendered viewport is required")
		quit(2)
		return
	print("M06.2 ",mode," ",root.size," ",RenderingServer.get_video_adapter_name())
	if mode in ["arena","film"]:
		await compare()
		arena.queue_free()
		await process_frame
		await create_timer(0.35).timeout
	else:
		studio()
		for i in studies:
			create_pair(i,stage)
			exhibit(i,1)
			if mode=="turn":
				await turntable(i)
			else:
				await portraits(i)
			for part in figures: part.free()
			figures.clear()
	var n := studies.size()
	var expected := {"quick":n,"studio":(9 if 4 in studies else 8)*n,"turn":96*n,"arena":(n+1)*moments.size(),"film":780}
	if frame_count!=expected[mode]: faults += 1
	if faults==0 and mode=="arena":
		sheet_of("arena",["0","104","749"],768)
		sheet_of("contact",["103","104","105"],768)
		if 3 in studies or 5 in studies: sheet_of("motion",["16","145","691"],768)
	if faults==0 and mode=="studio":
		sheet_of("duos",["pair-1","pair-2"],896)
		if 4 in studies: sheet_of("style",["portrait","warden-full","pair-2"],896)
		sheet_of("details",["warden-front","knight-front","warden-back","knight-back"],768)
	print("CAPTURES ",frame_count," faults=",faults)
	quit(1 if faults else 0)

func sheet_of(title:String,views:Array,width:int):
	var height := width*9/16
	var pad := 8
	var board := Image.create_empty(columns.size()*(width+pad)+pad,views.size()*(height+pad)+pad,false,Image.FORMAT_RGB8)
	board.fill(Color("0d1220"))
	for y in views.size():
		for x in columns.size():
			var file_name:String = folder+columns[x]+"-"+views[y]+".png"
			var src := Image.load_from_file(file_name)
			if not src:
				faults += 1
				return
			src.convert(Image.FORMAT_RGB8)
			src.resize(width,height,Image.INTERPOLATE_LANCZOS)
			board.blit_rect(src,Rect2i(0,0,width,height),Vector2i(pad+x*(width+pad),pad+y*(height+pad)))
	if board.save_png(folder+title+".png")!=OK: faults += 1

func create_pair(i:int,parent:Node):
	for foe in [false,true]:
		var kind = [Study,Study,Study,Lithe,Anime,Tall][i]
		var model:Node3D = kind.new(i,foe)
		parent.add_child(model)
		figures.append(model)

func illuminate(at:Vector3,tint:String,energy:float,shadows:=false):
	var sun := DirectionalLight3D.new()
	stage.add_child(sun)
	sun.position = at
	sun.look_at(Vector3.ZERO)
	sun.light_color = Color(tint)
	sun.light_energy = energy
	sun.shadow_enabled = shadows
	sun.directional_shadow_max_distance = 21.0

func studio():
	stage = Forge.new()
	root.add_child(stage)
	var world := WorldEnvironment.new()
	sky = Environment.new()
	world.environment = sky
	root.msaa_3d = Viewport.MSAA_4X
	sky.background_mode = Environment.BG_SKY
	sky.sky = Sky.new()
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = """
shader_type sky;
void sky() {
	vec2 p = SCREEN_UV - vec2(.5,.43);
	float wash = exp(-dot(p,p)*5.4);
	COLOR = mix(vec3(.002,.005,.012),vec3(.052,.085,.139),wash);
}
"""
	sky.sky.sky_material = paint
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("bacbee")
	sky.ambient_light_energy = 0.35
	sky.tonemap_mode = Environment.TONE_MAPPER_ACES
	sky.tonemap_exposure = 0.83
	stage.add_child(world)
	illuminate(Vector3(4,5,-4),"ffe5cd",1.51,true)
	illuminate(Vector3(-4,2,2),"aaccff",1.09)
	illuminate(Vector3(2,1,4),"ffbc70",1.36)
	illuminate(Vector3(-2,0,-4),"9abaff",0.32)
	var floor_mat:StandardMaterial3D = stage.ink("161c2a")
	floor_mat.metallic = 0.0
	floor_mat.metallic_specular = 0.04
	floor_mat.roughness = 0.96
	stage.column(stage,Vector3(0,-0.165,0),9.0,9.0,0.324,"161c2a",128)
	for r in [3.58,3.68,4.67]:
		stage.hoop(stage,Vector3(0,-0.001,0),r,0.006,"675540")
	camera = Camera3D.new()
	stage.add_child(camera)
	camera.current = true
	var overlay := CanvasLayer.new()
	stage.add_child(overlay)
	caption = Label.new()
	caption.position = Vector2(38,27)
	caption.add_theme_font_size_override("font_size",24)
	caption.add_theme_color_override("font_color",Color("ffe3ac"))
	overlay.add_child(caption)

func exhibit(i:int,phase:int):
	for actor in figures:
		actor.exhibit(phase,phase==2 and not actor.foe)
		actor.scale = Vector3.ONE*(1.58 if actor.foe else 1.0)
		actor.position = Vector3.ZERO
		actor.rotation = Vector3.ZERO
	caption.text = TITLES[i]

func view(distance:float,target:Vector3,yaw:float,fov:float,pitch:=0.04):
	camera.position = target+Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))*distance
	camera.look_at(target)
	camera.fov = fov

func frame() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func capture(file_name:String) -> Image:
	var img := await frame()
	if img.save_png(folder+file_name+".png")!=OK:
		faults += 1
		printerr("Could not write ",file_name)
	frame_count += 1
	return img

func portraits(i:int):
	var hero:Node3D = figures[0]
	var knight:Node3D = figures[1]
	for phase in [1,2]:
		exhibit(i,phase)
		hero.position.x = 1.68 if phase==1 else 2.38
		hero.rotation.y = 0.31
		knight.position.x = -1.99 if phase==1 else -1.58
		knight.rotation.y = 0.34
		view(12.5 if 5 in studies else 11.0,Vector3(0,1.8,0),0,23.6 if phase==1 else 28,0.035)
		await frame()
		await capture(CODES[i]+"-pair-"+str(phase))
		if mode=="quick": return
	exhibit(i,1)
	for actor in figures:
		hero.visible = not actor.foe
		knight.visible = actor.foe
		var h:float = actor.scale.x
		var id:String = CODES[i]+("-knight" if actor.foe else "-warden")
		if 4 in studies and not actor.foe:
			view(1.59,Vector3(0,1.654+(Tall.Fit.HERO_RISE if i==5 else 0.0),0),-0.064,23,0.035)
			await capture(CODES[i]+"-portrait")
		for side in [0,1]:
			view(2.0,Vector3(0,(1.55 if 5 in studies else 1.393)*h,0),0.42+PI*side,46 if not actor.foe else 65,0.057)
			await capture(id+("-front" if side==0 else "-back"))
		view(5.0,Vector3(0,1.11*h,0),0.25,31 if not actor.foe else 52)
		await capture(id+"-full")

# Two sheets with four views each. All at 48 degrees.
func turntable(i:int):
	if root.size!=Vector2i(1280,720):
		printerr("Turntable requires 1280x720")
		faults += 1
		return
	caption.visible = false
	sky.adjustment_enabled = true
	sky.adjustment_saturation = 0.0
	for phase in [1,2]:
		exhibit(i,phase)
		for actor in figures:
			figures[0].visible = not actor.foe
			figures[1].visible = actor.foe
			var id:String = CODES[i]+("-knight-" if actor.foe else "-warden-")+str(phase)
			for d in [2,5,12]:
				var sheet := Image.create_empty(2560,1440,false,Image.FORMAT_RGB8)
				for n in 8:
					var y:float = (1.36 if d==2 else 1.04)*actor.scale.x
					view(float(d),Vector3(0,y,0),n*PI/4.0,48.0)
					var img := await frame()
					img.convert(Image.FORMAT_RGB8)
					sheet.blit_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i(n%2,(n%4)>>1)*Vector2i(1280,720))
					if n%4==3:
						if sheet.save_png(folder+id+"-"+str(d)+"m-"+("a" if n==3 else "b")+".png")!=OK: faults += 1
					frame_count += 1

func compare():
	scene = "match"
	limit = LENGTH.match
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"preview.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.profile.fields.low = false
	arena.profile.fields.reduced = false
	arena.settings()
	reset()
	for i in studies: create_pair(i,arena)
	for model in figures: model.visible = false
	# Leave the actor pivots, trail, original lights and animation graph live.
	var originals := {}
	for actor in [arena.hero,arena.knight]:
		for node in actor.find_children("*","MeshInstance3D",true,false):
			if not actor.trail.is_ancestor_of(node) and node!=actor.trail: originals[node] = node.visible
	var log := FileAccess.open(folder+"poses.csv",FileAccess.WRITE)
	log.store_line("tick,id,hero,boss,move,action,age,hp,bhp,parries,eye,fov,grip_R,enemy_grip_R")
	if mode=="film":
		for node in originals: node.visible = false
	else:
		await frame()
	for tick in range(780 if mode=="film" else 751):
		if tick>0: advance(tick)
		if mode!="film" and tick not in moments: continue
		var d = arena.duel
		if tick in [749,750]: verify(d.action=="totality" and d.age==tick-732,"Q age")
		var cam:Transform3D = arena.cam.global_transform
		for node in originals: originals[node] = node.visible
		for model in figures:
			model.follow(arena.knight if model.foe else arena.hero)
		for slot in range(0 if mode=="film" else -1,studies.size()):
			var i:int = -1 if slot<0 else studies[slot]
			for node in originals: node.visible = originals[node] and i<0
			for model in figures: model.visible = model.design==i
			var code:String = "base" if i<0 else CODES[i]
			var grip:Node3D = arena.hero.sword if i<0 else figures[slot*2].bones.grip_R
			var foe_grip:Node3D = arena.knight.sword if i<0 else figures[slot*2+1].bones.grip_R
			verify(grip.global_transform.is_equal_approx(arena.hero.sword.global_transform),"grip")
			verify(foe_grip.global_transform.is_equal_approx(arena.knight.sword.global_transform),"boss grip")
			if mode=="film":
				await RenderingServer.frame_post_draw
				frame_count += 1
			else:
				await capture(code+"-"+str(tick))
			verify(cam.is_equal_approx(arena.cam.global_transform) and d.ticks==tick,"camera and simulation")
			log.store_csv_line(PackedStringArray([tick,code,d.hero,d.boss,d.move,d.action,d.age,d.hp,d.bhp,d.parries,
				arena.cam.global_position,arena.cam.fov,grip.global_position,foe_grip.global_position]))
		for node in originals: node.visible = originals[node]
		for model in figures: model.visible = false
	log.close()
	print("REPLAY seed=",SEED," pauses=",resumes," end=",arena.duel.ticks)
