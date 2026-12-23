extends RefCounted
# Drive Blender bones from the same local frames as the encounter choreography.
# The imported rig stays intact, including unweighted FX sockets.
var rig:Skeleton3D
var joints := {}
var materials := {}
var controls:Array[Node3D] = []

static func surface(face:bool,palette:Dictionary) -> Shader:
	# Share one shader per rig. Its lifetime follows the actor.
	if not face:
		for key in ["steel","silk","hair","skin"]:
			if palette.has(key): return palette[key].shader
	# Keep the approved lighting code in one place. The new skins add roughness
	# in atlas A and use the glTF vertex alpha mask for the crystal inlays.
	var base:Shader = preload("res://game/art/star_face.gdshader") if face else preload("res://game/art/star_cloth.gdshader")
	var code := base.code
	var end := code.rfind("}",code.find("void light("))
	assert(end>code.find("void fragment("))
	if face:
		code = code.insert(end,"""
	vec4 sculpt = texture(detail,UV);
	NORMAL = normalize(NORMAL + (TANGENT*(sculpt.r-.5)+BINORMAL*(sculpt.g-.5))*.38);
	AO = mix(.77,1.,sculpt.b);
	ROUGHNESS = sculpt.a;
	ALBEDO *= mix(vec3(1.),vec3(.8,.91,1.12),frost);
""")
		code = code.insert(code.find("void vertex("),"uniform sampler2D detail : filter_linear_mipmap, repeat_disable;\nuniform float frost = 0.;\n")
	else:
		code = code.insert(end,"""
	ROUGHNESS = mix(ROUGHNESS,texture(detail,UV).a,.78);
	EMISSION += base*(1.-smoothstep(.2,.6,COLOR.a))*1.42;
""")
	var shader := Shader.new()
	shader.code = code
	return shader

# Màu riêng của từng đối thủ dùng chung một bộ mẫu: [độ nhuộm, sắc tối, sắc sáng].
const DYES := {
	"shogun":[0.45,Vector3(0.46,0.03,0.05),Vector3(1.0,0.62,0.34)],
	"construct":[0.86,Vector3(0.34,0.20,0.07),Vector3(1.0,0.78,0.36)],
	"titan":[0.80,Vector3(0.06,0.20,0.19),Vector3(0.62,0.86,0.70)],
	"archon":[0.82,Vector3(0.42,0.27,0.16),Vector3(1.0,0.92,0.76)],
	"behemoth":[0.86,Vector3(0.05,0.13,0.17),Vector3(0.42,0.60,0.62)],
	"storm":[0.88,Vector3(0.17,0.10,0.42),Vector3(0.72,0.66,1.0)],
	"kirin":[0.90,Vector3(0.13,0.26,0.42),Vector3(0.93,0.97,1.0)]
}
const WEBS := {
	"storm":[Vector3(0.07,0.03,0.24),Vector3(0.26,0.13,0.66),Vector3(0.52,0.36,1.0)],
	"kirin":[Vector3(0.05,0.14,0.26),Vector3(0.36,0.58,0.72),Vector3(0.62,0.84,1.0)]
}

static func dye(mats:Dictionary,boss_id:String):
	var spec:Array = DYES.get(boss_id,[0.0,Vector3.ONE,Vector3.ONE])
	for k in mats:
		var m = mats[k]
		if not (m is ShaderMaterial) or k=="face": continue
		if k=="web":
			var web:Array = WEBS.get(boss_id,[Vector3(0.22,0.012,0.041),Vector3(0.58,0.065,0.017),Vector3(1.0,0.108,0.015)])
			m.set_shader_parameter("web_low",web[0])
			m.set_shader_parameter("web_high",web[1])
			m.set_shader_parameter("web_glow",web[2])
			continue
		m.set_shader_parameter("dye",spec[0])
		m.set_shader_parameter("dye_low",spec[1])
		m.set_shader_parameter("dye_high",spec[2])

func _init(actor:Node3D,id:String):
	var path := "res://game/assets/"+id.to_lower()+"/Star"+id
	var source:Node3D = load(path+".glb").instantiate()
	var detail:Texture2D = load(path+".png")
	actor.add_child(source)
	rig = source.find_children("*","Skeleton3D",true,false)[0]
	for i in rig.get_bone_count():
		var key := String(rig.get_bone_name(i))
		var pivot := Node3D.new()
		var parent := rig.get_bone_parent(i)
		if parent<0: actor.add_child(pivot)
		else: controls[parent].add_child(pivot)
		pivot.transform = rig.get_bone_rest(i)
		joints[key] = pivot
		controls.append(pivot)
	for piece in source.find_children("*","MeshInstance3D",true,false):
		piece.extra_cull_margin = 3.0
		for i in piece.mesh.get_surface_count():
			var slot:String = piece.mesh.surface_get_material(i).resource_name
			if not materials.has(slot):
				materials[slot] = material(slot,detail,id=="Drake")
			piece.set_surface_override_material(i,materials[slot])

func material(slot:String,detail:Texture2D,dragon:bool) -> Material:
	if slot=="veil":
		var veil := StandardMaterial3D.new()
		veil.vertex_color_use_as_albedo = true
		veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		veil.cull_mode = BaseMaterial3D.CULL_DISABLED
		veil.albedo_color = Color(.93,.97,1,.50)
		veil.roughness = .22
		veil.rim_enabled = true
		veil.rim = 0.52
		veil.rim_tint = 0.35
		return veil
	var mat := ShaderMaterial.new()
	if slot=="web":
		mat.shader = preload("res://game/art/pinion.gdshader")
		return mat
	mat.shader = surface(slot=="face",materials)
	mat.set_shader_parameter("detail",detail)
	if slot=="face":
		mat.set_shader_parameter("skinned",true)
		mat.set_shader_parameter("frost",1.0)
	else:
		mat.set_shader_parameter("hair",slot=="hair")
		mat.set_shader_parameter("enemy",dragon)
	return mat

func sync():
	for i in controls.size():
		rig.set_bone_pose(i,controls[i].transform)
