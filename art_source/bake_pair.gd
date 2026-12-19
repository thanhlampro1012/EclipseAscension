extends SceneTree
# Source for the in-place combat clips. Use the same geometry as the game.
const Vessel = preload("res://game/art/vessel.gd")
const Knight = preload("res://game/core/knight.gd")
const FPS := 60.0
var actor
var size:float
var skeleton:Skeleton3D
var clip:Animation
var tracks := {}
var parts := {}
var rest := {}
var surfaces := {}

func _initialize():
	call_deferred("bake")

func bone(id:String,parent:String,anchor:Vector3,pivot:Node=null):
	var index := skeleton.add_bone(id)
	rest[id] = anchor
	if parent!="":
		skeleton.set_bone_parent(index,skeleton.find_bone(parent))
		anchor -= rest[parent]
	skeleton.set_bone_rest(index,Transform3D(Basis.IDENTITY,anchor*size))
	if pivot: parts[pivot] = id

func bind():
	bone("root","",Vector3.ZERO)
	bone("pelvis","root",Vector3(0,0.96,0))
	bone("spine","pelvis",actor.torso.position,actor.torso)
	bone("chest_lock","spine",Vector3(0,1.34,-0.2))
	for child in actor.torso.get_children():
		if child.position.is_equal_approx(Vector3(0,0.752,-0.024)):
			bone("head","spine",actor.torso.position+child.position,child)
	bone("crown","spine",actor.torso.position+actor.crown.position,actor.crown)
	bone("mantle","spine",actor.torso.position+actor.mantle.position,actor.mantle)
	for i in actor.strips.size():
		var flap = actor.strips[i]
		bone("hem"+str(i),"mantle",rest.mantle+flap.position,flap)
	if actor.enemy: bone("wings","spine",actor.torso.position+actor.wings.position,actor.wings)
	for i in 2:
		var side := "_L" if i==0 else "_R"
		var arm = actor.arms[i]
		var shoulder:Vector3 = actor.torso.position+arm.position
		bone("arm"+side,"spine",shoulder,arm)
		bone("elbow"+side,"arm"+side,shoulder+Vector3.DOWN*0.30)
		bone("hand"+side,"elbow"+side,shoulder+Vector3.DOWN*0.62)
		for piece in arm.get_children():
			if piece==actor.sword: continue
			if piece.position.y < -0.58:
				parts[piece] = "hand"+side
			elif piece.position.y < -0.3:
				parts[piece] = "elbow"+side
			elif is_equal_approx(piece.position.y,-0.266):
				# Shorten the old single rigid sleeve to meet the new elbow.
				piece.scale.y = 0.65
				piece.position.y = -0.162
		var leg = actor.legs[i]
		bone("thigh"+side,"pelvis",leg.position,leg)
		bone("knee"+side,"thigh"+side,leg.position+Vector3.DOWN*0.46,actor.knees[i])
		bone("foot"+side,"knee"+side,leg.position+Vector3.DOWN*0.861,actor.ankles[i])
	bone("grip_R","hand_R",rest.hand_R,actor.sword)
	bone("fx_base","grip_R",rest.grip_R+Vector3.UP*0.33)
	bone("fx_tip","grip_R",rest.grip_R+Vector3.UP*(1.92 if actor.enemy else 1.56))
	skeleton.reset_bone_poses()

# Rigid plates use a single weight. Merge by material and keep wings independently visible.
func gather(node:Node,bound:String):
	var id:String = parts.get(node,bound)
	if node is MeshInstance3D and node.material_override is StandardMaterial3D:
		var mat:StandardMaterial3D = node.material_override
		var group := "wings" if id=="wings" else "body"
		var key := "rune" if mat.emission_enabled else ("trim" if mat.metallic>0.5 else ("cloth" if mat.roughness>0.65 else "plate"))
		if not surfaces.has(group): surfaces[group] = {}
		var batch:Dictionary = surfaces[group]
		if not batch.has(key):
			var material:StandardMaterial3D = mat.duplicate()
			material.resource_name = key
			material.albedo_color = Color.WHITE
			material.vertex_color_use_as_albedo = true
			if key=="cloth": material.cull_mode = BaseMaterial3D.CULL_DISABLED
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.set_material(material)
			batch[key] = st
		var tool:SurfaceTool = batch[key]
		var arrays:Array = node.mesh.surface_get_arrays(0)
		var indices = arrays[Mesh.ARRAY_INDEX]
		var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var colors = arrays[Mesh.ARRAY_COLOR]
		var base := mat.albedo_color.srgb_to_linear()
		var normal_basis:Basis = node.global_basis.inverse().transposed()
		var joint := skeleton.find_bone(id)
		for i in (vertices.size() if indices==null else indices.size()):
			var j:int = i if indices==null else indices[i]
			tool.set_normal((normal_basis*normals[j]).normalized())
			tool.set_color(base if colors==null else base*colors[j])
			tool.set_bones(PackedInt32Array([joint,0,0,0]))
			tool.set_weights(PackedFloat32Array([1,0,0,0]))
			tool.add_vertex(node.to_global(vertices[j]))
	for child in node.get_children(): gather(child,id)

func mesh_for(group:String):
	var mesh := ArrayMesh.new()
	for tool in surfaces[group].values():
		tool.index()
		tool.commit(mesh)
	var instance := MeshInstance3D.new()
	instance.name = group
	skeleton.add_child(instance)
	instance.owner = skeleton.owner
	instance.mesh = mesh
	instance.skeleton = NodePath("..")
	instance.skin = skeleton.create_skin_from_rest_transforms()

func key(id:String,t:int,value):
	if not tracks.has(id):
		var type := Animation.TYPE_POSITION_3D if value is Vector3 else Animation.TYPE_ROTATION_3D
		tracks[id] = clip.add_track(type)
		clip.track_set_path(tracks[id],"Skeleton3D:"+id)
	clip.track_insert_key(tracks[id],t/FPS,value)

func rotate(id:String,t:int,angles:Vector3) -> Basis:
	var pose := Basis.from_euler(angles)
	key(id,t,pose.get_rotation_quaternion())
	return pose

# Two-link IK with a fixed ankle and a forward knee pole. Only the pelvis travels.
func plant(side:String,t:int,shift:Vector3):
	var sign_x := 1.0 if side=="_R" else -1.0
	var hip:Vector3 = rest["thigh"+side]+shift
	var ankle := Vector3(sign_x*0.177,0.078,sign_x*0.13)
	var axis := (ankle-hip).normalized()
	var d := ankle.distance_to(hip)
	var along := (0.46*0.46-0.401*0.401+d*d)/(2*d)
	var pole := Vector3(sign_x*0.28,0,-1).slide(axis).normalized()
	var knee := hip+axis*along+pole*sqrt(0.46*0.46-along*along)
	var thigh := Quaternion(Vector3.DOWN,(knee-hip).normalized())
	var shin := Quaternion(Vector3.DOWN,(ankle-knee).normalized())
	key("thigh"+side,t,thigh)
	key("knee"+side,t,thigh.inverse()*shin)
	key("foot"+side,t,shin.inverse()*Quaternion(Vector3.UP,-sign_x*0.14))

func sample(t:int):
	var boss:bool = actor.enemy
	var ready := smoothstep(0,36 if boss else 4,t)
	var cut := smoothstep(44 if boss else 4,56 if boss else 5,t)
	var follow := smoothstep(54 if boss else 5,63 if boss else 9,t)
	var settle := smoothstep(68 if boss else 9,106 if boss else 19,t)
	var wind := ready*(1.0-cut)
	var push := cut*(1.0-settle)
	var late := follow*(1.0-settle)
	var shift := Vector3(0.032*wind-0.028*push,-0.044-0.046*wind-0.064*push,0.046*wind-0.079*push)
	key("pelvis",t,(rest.pelvis+shift)*size)
	plant("_L",t,shift)
	plant("_R",t,shift)
	var body := Vector3(-0.08,0,0)
	var right := Vector3(0.28,0,0.28)
	var left := Vector3(0.21,0,-0.26)
	if boss:
		body += Vector3(-0.04,0.69,0.09)*wind+Vector3(-0.20,-0.62,0)*push+Vector3(0.05,-0.28,-0.09)*late
		right += Vector3(0.26,0,1.18)*wind+Vector3(1.24,0,-0.24)*push+Vector3(-0.37,0,-0.67)*late
		left += Vector3(0.46,0,-0.34)*wind+Vector3(-0.56,0,-0.61)*push
	else:
		body += Vector3(-0.07,0.36,-0.09)*wind+Vector3(-0.15,0.14,0.08)*push+Vector3(0.17,-0.34,0.08)*late
		right += Vector3(0.47,0,0.33)*wind+Vector3(0.86,0,-0.07)*push+Vector3(0.21,0,0.29)*late
		left += Vector3(0.64,0,-0.12)*wind+Vector3(0.72,0,0.02)*push+Vector3(-0.39,0,-0.45)*late
	var spine := rotate("spine",t,body)
	rotate("head",t,Vector3(-body.x*0.55,-body.y*0.79,-body.z*0.66))
	rotate("crown",t,Vector3(0,0,0.42*wind-0.16*push))
	if boss: rotate("wings",t,Vector3(-0.25*wind+0.19*late,0,0))
	rotate("mantle",t,Vector3(-0.32-0.12*wind-0.28*push,0,0))
	for i in 5:
		rotate("hem"+str(i),t,Vector3(-0.09*sin(t/8.0+i*0.67),0.12*late,i*(0.136+0.04*push)-0.272))
	rotate("arm_L",t,left)
	rotate("elbow_L",t,Vector3(0.12+0.41*wind+0.23*push,0,0))
	var arm := spine*rotate("arm_R",t,right)
	var forearm := arm*rotate("elbow_R",t,Vector3(0.12+0.34*wind+0.07*push,0,0))
	var hand:Vector3 = (rest.pelvis+shift+spine*(rest.arm_R-rest.pelvis)+arm*Vector3.DOWN*0.30+forearm*Vector3.DOWN*0.32)*size
	var idle := Basis.from_euler(Vector3(-0.08,0,0))*Basis.from_euler(Vector3(0.34,0,0.28))*Basis.from_euler(Vector3(-2.22,0.34,-0.91))
	var raised := Basis(Vector3.FORWARD,1.31 if boss else -0.45)*Basis(Vector3.RIGHT,-0.12 if boss else -0.31)
	# Opposed local frames at the 4 m staging mark after the knight's 1.1 m step.
	var target := Vector3(0.02,1.51,-2.20) if boss else Vector3(-0.02,1.51,-0.70)
	var impact := Basis(Quaternion(Vector3.UP,(target-hand).normalized()))
	var finish := Basis(Vector3.UP,1.39)*Basis(Vector3.RIGHT,-1.72) if boss else Basis(Vector3.FORWARD,0.44)*Basis(Vector3.RIGHT,-0.31)
	var sweep := smoothstep(44 if boss else 4,54 if boss else 5,t)
	var edge := idle.slerp(raised,ready).slerp(impact,sweep).slerp(finish,follow).slerp(idle,settle)
	key("grip_R",t,(forearm.inverse()*edge).get_rotation_quaternion())

# Preserve the five distinct procedural windups and their locked contact axes.
func sample_move(spec,t:int):
	var id:String = spec.animation
	var before:int = spec.contact_tick-t
	var ready := smoothstep(0.0,0.74,float(t)/spec.contact_tick) if before>=0 else 0.0
	var cut := 1.0-smoothstep(0,8,before) if before>=0 else 1.0-smoothstep(0,mini(21,spec.recover),-before)
	var wind := ready*(1.0-cut)
	var shift := Vector3.DOWN*(0.044+0.028*wind+0.022*cut)
	key("pelvis",t,(rest.pelvis+shift)*size)
	plant("_L",t,shift)
	plant("_R",t,shift)
	var body := Vector3.ZERO
	var offhand := Vector3.ZERO
	var arm := Vector3.ZERO
	var cant := 0.0
	var pitch := 0.0
	match id:
		"lance":
			body = Vector3(-0.18,0.57,0.36)
			offhand = Vector3(1.66,0,-0.41)
			arm = Vector3(-0.62,0,0.39)
			cant = 1.32
			pitch = 1.25
		"fall":
			body = Vector3(0.16,-0.12,0)
			offhand = Vector3(2.17,0,-0.52)
			arm = Vector3(2.69,0,0.17)
			cant = -0.27
			pitch = -0.38
		"ring":
			body = Vector3(-0.19,-0.32,-0.17)
			offhand = Vector3(0.37,0,-1.68)
			arm = Vector3(0.77,0,1.09)
			cant = 2.03
			pitch = 0.27
		"twin":
			body = Vector3(-0.18,0.46,0.23)
			offhand = Vector3(1.31,0,-0.27)
			arm = Vector3(1.86,0,0.91)
			cant = 0.68
			pitch = 0.26
		"return":
			body = Vector3(-0.17,-0.76,-0.16)
			offhand = Vector3(-0.68,0,-0.97)
			arm = Vector3(1.36,0,-0.58)
			cant = -1.14
			pitch = 0.36
	var neutral := Vector3(-0.08,0,0)
	var relaxed := Vector3(0.34,0,0.28)
	var idle := Basis.from_euler(neutral)*Basis.from_euler(relaxed)*Basis.from_euler(Vector3(-2.22,0.34,-0.91))
	body = neutral.lerp(body,ready)
	offhand = Vector3(0.26,0,-0.26).lerp(offhand,ready)
	arm = relaxed.lerp(arm,ready)
	var raised := Basis(Vector3.FORWARD,cant)*Basis(Vector3.RIGHT,-pitch)
	var blade := idle.slerp(raised,ready)
	if cut>0.0:
		var turn := -0.52 if id=="twin" else 0.0
		var hand := Vector3(1.62,0,0.3+turn)
		var sweep := -turn
		# The sword is in the right hand. A mirrored shoulder turn alone misses the line.
		if id=="return":
			turn = 0.60
			hand = Vector3(1.5,0,-0.4)
			sweep = -0.28
		elif id=="lance":
			turn = 0.5
			hand = Vector3(0.1,0,0.2)
			sweep = 0.24
		var drop := 0.41 if id in ["fall","ring"] else 0.17
		if id=="lance": drop = 0.09
		body = body.lerp(Vector3(-0.28,turn,0),cut)
		offhand = offhand.lerp(Vector3(-0.35,0,-0.87),cut)
		arm = arm.lerp(hand,cut)
		var contact := Basis(Vector3.UP,sweep)*Basis(Vector3.RIGHT,-PI/2-drop)
		blade = blade.slerp(contact,cut)
	var spine := rotate("spine",t,body)
	rotate("head",t,Vector3(-body.x*0.55,-body.y*0.79,-body.z*0.66))
	rotate("crown",t,Vector3(0,0,0.42*wind-0.16*cut))
	rotate("wings",t,Vector3(wind*(0.42 if id=="lance" else -0.25),0,0))
	rotate("mantle",t,Vector3(-0.32-0.12*wind-0.28*cut,0,0))
	for i in 5:
		rotate("hem"+str(i),t,Vector3(-0.09*sin(t/8.0+i*0.67),0,(i-2)*(0.136+0.04*cut)))
	rotate("arm_L",t,offhand)
	rotate("elbow_L",t,Vector3(0.12+0.29*wind,0,0))
	var shoulder := spine*rotate("arm_R",t,arm)
	var wrist := shoulder*rotate("elbow_R",t,Vector3(0.18*wind,0,0))
	key("grip_R",t,(wrist.inverse()*blade).get_rotation_quaternion())

func add_clip(library:AnimationLibrary,id:String,ticks:int,spec=null):
	tracks.clear()
	clip = Animation.new()
	clip.length = ticks/FPS
	clip.step = 1.0/FPS
	for t in ticks+1:
		if id in ["cleave","parry"]: sample(t)
		else: sample_move(spec,t)
	library.add_animation(id,clip)
	print(id," ticks=",ticks)

func build(enemy:bool) -> Error:
	parts.clear()
	rest.clear()
	surfaces.clear()
	actor = Vessel.new(enemy)
	root.add_child(actor)
	size = actor.scale.x
	var scene := Node3D.new()
	scene.name = "Knight" if enemy else "Warden"
	root.add_child(scene)
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	scene.add_child(skeleton)
	skeleton.owner = scene
	bind()
	gather(actor,"root")
	for group in surfaces: mesh_for(group)
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	scene.add_child(player)
	player.owner = scene
	var library := AnimationLibrary.new()
	if enemy:
		for spec in Knight.MOVES.values():
			add_clip(library,spec.animation,spec.clip_ticks,spec)
	else:
		add_clip(library,"parry",19)
	player.add_animation_library("",library)
	var folder := "res://game/assets/"+String(scene.name).to_lower()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	state.bake_fps = FPS
	var err := doc.append_from_scene(scene,state)
	if err==OK: err = doc.write_to_filesystem(state,folder+"/"+scene.name+".glb")
	print(scene.name," bones=",skeleton.get_bone_count()," result=",err)
	actor.free()
	scene.free()
	return err

func bake():
	if Knight.catalog_error!="":
		quit(1)
		return
	var ok := build(true)==OK and build(false)==OK
	quit(0 if ok else 1)
