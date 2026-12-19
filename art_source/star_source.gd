extends SceneTree
# Export source geometry, before shading, into actor-local space in metres.
const Tall = preload("res://art_source/m06_tall.gd")
var groups := {}
var anchors := {}
var rig := {}
var actor

func _initialize():
	call_deferred("write")

func attach(node:Node3D,id:String,parent:String,at:Vector3):
	anchors[node] = id
	rig[id] = [parent,at.x,at.y,at.z]

func bind():
	rig = {"root":["",0,0,0],"pelvis":["root",0,0.93,0]}
	anchors.clear()
	var joints:Dictionary = actor.bones
	for id in joints:
		var p:Vector3 = joints[id].position
		# Unbent rest limbs, separated from one another for texture baking.
		var s := -1 if id.ends_with("_L") else 1
		if id=="spine": p = Vector3(0,0.96,0)
		if id=="head": p = Vector3(0,1.712,-0.024)
		if id=="mantle": p = Vector3(0,1.469,0.14)
		if id.begins_with("hem"): p = Vector3((int(id[-1])-2)*0.092,1.446,0.27)
		if id.begins_with("arm"): p = Vector3(0.35*s,1.42,0)
		if id.begins_with("elbow"): p = Vector3(0.35*s,1.12,0)
		if id.begins_with("hand") or id.begins_with("grip"): p = Vector3(0.35*s,0.80,0)
		if id.begins_with("thigh"): p = Vector3(0.106*s,0.939,0)
		if id.begins_with("knee"): p = Vector3(0.106*s,0.479,0)
		if id.begins_with("foot"): p = Vector3(0.106*s,0.078,0)
		attach(joints[id],id,"pelvis" if id=="spine" or id.begins_with("thigh") else "root",p)
	rig.chest_lock = ["spine",0,1.34,-0.2]
	rig.fx_base = ["grip_R",0.35,1.13,0]
	rig.fx_tip = ["grip_R",0.35,0.8+(1.92 if actor.foe else 1.56),0]
	if actor.foe: return
	secondary(actor.pony,"pony",joints.head)
	secondary(actor.scarf,"scarf",joints.mantle)
	for i in 2:
		secondary(actor.side_locks[i],"lock"+str(i),joints.head)
		secondary(actor.streamers[i],"ribbon"+str(i),joints["hem"+str(4*i)])

func secondary(child:Node3D,id:String,parent:Node3D):
	var info:Array = rig[anchors[parent]]
	var local := parent.global_transform.affine_inverse()*child.global_transform
	attach(child,id,anchors[parent],Vector3(info[1],info[2],info[3])+local.origin)

func collect(node:Node3D,anchor:Node3D,section:String):
	if anchors.has(node): anchor = node
	if node==actor.weapon: section = "single"
	if node==actor.wing_root: section = "wings"
	if not actor.foe:
		if node==actor.twin: section = "twin_right"
		if node==actor.bones.grip_L: section = "twin_left"
		if node==actor.left_hand: section = "free_hand"
	if node is MeshInstance3D:
		var id:String = anchors[anchor]
		var row:Array = rig[id]
		var at:Transform3D = anchor.global_transform.affine_inverse()*node.global_transform
		# Accessory rest positions already include the head's fixed scale.
		if id.begins_with("lock") or id=="pony":
			at = Transform3D(anchor.get_parent().basis,Vector3.ZERO)*at
		at.origin += Vector3(row[1],row[2],row[3])
		var mat:ShaderMaterial = node.material_override
		var face:bool = mat==actor.face_paint
		var slot := "steel"
		var tint := Color.WHITE
		var glow := false
		if face: slot = "face"
		else:
			if mat.get_shader_parameter("hair"): slot = "hair"
			elif mat.get_shader_parameter("silk"): slot = "silk"
			if not mat.get_shader_parameter("vertex_paint"):
				tint = mat.get_shader_parameter("tint")
				tint = tint.srgb_to_linear()
			glow = mat.get_shader_parameter("rune")
		if not groups.has(section): groups[section] = []
		var arrays:Array = node.mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices = arrays[Mesh.ARRAY_INDEX]
		var colors = arrays[Mesh.ARRAY_COLOR]
		var points := []
		for i in vertices.size():
			var v := vertices[i]
			var p := at*v
			var c:Color = colors[i] if colors!=null else tint
			points.append([p.x,p.y,p.z,c.r,c.g,c.b,0.1 if glow else 1.0,v.x,v.y])
		groups[section].append([id,slot,points,range(vertices.size()) if indices==null else Array(indices)])
	for child in node.get_children(): collect(child,anchor,section)

func write():
	var folder := OS.get_cmdline_user_args()[0]
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(1)
		return
	for enemy in [false,true]:
		actor = Tall.new(5,enemy)
		root.add_child(actor)
		actor.exhibit(2,not enemy)
		groups.clear()
		bind()
		collect(actor,null,"body")
		var file := FileAccess.open(folder+("/Knight.json" if enemy else "/Warden.json"),FileAccess.WRITE)
		file.store_string(JSON.stringify({"rig":rig,"groups":groups}))
		print("SOURCE ",enemy," ",groups.keys()," bones=",rig.size()," bytes=",file.get_length())
		file.close()
		actor.free()
	quit()
