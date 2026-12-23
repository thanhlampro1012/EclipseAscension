extends "res://game/art/regalia.gd"

# Three bespoke 3D Anime Cinematic Non-Humanoid Creature Boss Rigs (Pha 39 Overhaul):
# 1. sky_wyvern -> THIÊN LONG BÃO TỐ (Colossal 14m-wingspan Cel-Anime Storm Dragon!)
# 2. arachnid   -> HẮC NHỆN VỰC THẲM (Colossal 6.8m Cel-Anime Abyssal Spider!)
# 3. eldritch   -> HƯ KHÔNG ĐA NHÃN QUÁI (Towering 6.2m Cosmic Ophanim Eye & 8-Tentacle Horror!)

const MONSTER_SHADER = preload("res://game/art/anime_monster.gdshader")
const VORTEX_SHADER = preload("res://game/art/vortex_shell.gdshader")
const PRISM_SHADER = preload("res://game/art/prism_beam.gdshader")
const INK_SHADER = preload("res://game/art/star_ink.gdshader")
const AnimeAssets = preload("res://game/art/anime_assets.gd")

var assets:AnimeAssets
var use_custom_models := false
var custom_rigs:Dictionary = {} # id -> {root, skel, bones, rest_rot, parent_gq, glow_mats, base_mats}

var wyvern_root:Node3D
var wyv_body:Node3D
var wyv_neck:Array[Node3D] = []
var wyv_head:Node3D
var wyv_jaw:Node3D
var wyv_wings:Array[Node3D] = []
var wyv_outers:Array[Node3D] = []
var wyv_tail:Array[Node3D] = []
var wyv_breath:Node3D
var wyv_light:OmniLight3D
var wyv_mats:Array[ShaderMaterial] = []

var spider_root:Node3D
var sp_body:Node3D
var sp_abdomen:Node3D
var sp_mandibles:Array[Node3D] = []
var sp_legs:Array = []
var sp_light:OmniLight3D
var sp_mats:Array[ShaderMaterial] = []

var eldritch_root:Node3D
var el_core:Node3D
var el_eye:Node3D
var el_rings:Array[Node3D] = []
var el_tentacles:Array = []
var el_beam:Node3D
var el_light:OmniLight3D
var el_mats:Array[ShaderMaterial] = []

var outline_mat := ShaderMaterial.new()
var contact_shadow:MeshInstance3D
var contact_shadow_mat:StandardMaterial3D
var active_id := ""
var reduced := false:
	set(value):
		reduced = value
		if contact_shadow: contact_shadow.visible = visible and not reduced
var focus_height := 2.4

# Smooth critically-damped kinematics state (zero robotic snapping!)
var last_duel_id := 0
var last_tick := -1
var last_time := -1.0
var last_pos := Vector3.ZERO
var last_yaw := 0.0
var wyv_y := 3.05
var wyv_pitch := 0.0
var wyv_roll := 0.0
var wyv_jaw_cur := -0.12
var sp_rear_cur := 0.0
var sp_crouch_cur := 0.0
var sp_gait := 0.0
var el_hover_cur := 2.95
var el_eye_rot := Vector3.ZERO

func _ready():
	MONSTER_SHADER.get_rid()
	VORTEX_SHADER.get_rid()
	outline_mat.shader = INK_SHADER
	finish_metal()
	build_wyvern()
	build_spider()
	build_eldritch()
	var cs := create_contact_shadow(1.0,0.026)
	contact_shadow = cs.mesh
	contact_shadow_mat = cs.mat
	set_creature("")

func make_cel_mat(base:Color,shadow:Color,rim:Color,vein:Color,vein_s:float,bucket:Array[ShaderMaterial],special:=0,with_ink:=true) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = MONSTER_SHADER
	m.set_shader_parameter("base_col",Vector3(base.r,base.g,base.b))
	m.set_shader_parameter("shadow_col",Vector3(shadow.r,shadow.g,shadow.b))
	m.set_shader_parameter("rim_col",Vector3(rim.r,rim.g,rim.b))
	m.set_shader_parameter("vein_col",Vector3(vein.r,vein.g,vein.b))
	m.set_shader_parameter("vein_strength",vein_s)
	m.set_shader_parameter("special_mode",special)
	if with_ink and special==0:
		m.next_pass = outline_mat
	bucket.append(m)
	return m

func cel_apply(node:MeshInstance3D,mat:Material) -> MeshInstance3D:
	node.material_override = mat
	return node

func _set_procedural_meshes_visible(root_n:Node3D,keep_node:Node3D,show_mesh:bool):
	if not root_n: return
	for mi in root_n.find_children("*","MeshInstance3D",true,false):
		if keep_node and (mi == keep_node or keep_node.is_ancestor_of(mi)):
			continue
		mi.visible = show_mesh

func _ensure_custom_rig(id:String) -> Dictionary:
	if not use_custom_models or assets == null or id == "":
		return {}
	if custom_rigs.has(id):
		return custom_rigs[id]
	var path:String = assets.boss_path_for(id)
	if path == "" or not (id in path.get_file().to_lower()):
		return {}
	var loaded := AnimeAssets.load_gltf_scene(path)
	if not loaded:
		return {}
	var holder := Node3D.new()
	holder.name = "SculptedMonster_" + id
	add_child(holder)
	holder.add_child(loaded)
	var skel:Skeleton3D = null
	for s in loaded.find_children("*","Skeleton3D",true,false):
		skel = s as Skeleton3D
		break
	var bones := {}
	var rest_rot := {}
	var parent_gq := {}
	if skel:
		for bi in skel.get_bone_count():
			var bn := String(skel.get_bone_name(bi)).to_lower()
			bones[bn] = bi
			rest_rot[bi] = skel.get_bone_rest(bi).basis.get_rotation_quaternion().normalized()
			var p_i := skel.get_bone_parent(bi)
			parent_gq[bi] = skel.get_bone_global_rest(p_i).basis.get_rotation_quaternion().normalized() if p_i >= 0 else Quaternion.IDENTITY
	var ap:AnimationPlayer = null
	for n_ap in loaded.find_children("*","AnimationPlayer",true,false):
		ap = n_ap as AnimationPlayer
		break
	if ap:
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for cname in ["idle","move"]:
			if ap.has_animation(cname):
				ap.get_animation(cname).loop_mode = Animation.LOOP_LINEAR
		for cname in ["wind_attack","strike","stagger","defeat"]:
			if ap.has_animation(cname):
				ap.get_animation(cname).loop_mode = Animation.LOOP_NONE
	var glow_mats:Array[StandardMaterial3D] = []
	var base_mats:Array[StandardMaterial3D] = []
	for node in loaded.find_children("*","MeshInstance3D",true,false):
		var mi := node as MeshInstance3D
		if not mi or not mi.mesh: continue
		for si in mi.mesh.get_surface_count():
			var mat:Material = mi.get_active_material(si)
			if mat is StandardMaterial3D:
				var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				var mn := String(mat.resource_name).to_lower()
				if sm.emission_enabled or "glow" in mn or "web" in mn or "iris" in mn or "void" in mn:
					sm.emission_enabled = true
					if "web" in mn:
						sm.emission = sm.emission.darkened(0.80)
						sm.cull_mode = BaseMaterial3D.CULL_DISABLED
					elif "glow" in mn or "iris" in mn: sm.emission = sm.emission.darkened(0.42)
					elif "scale" in mn or "chitin" in mn or "body" in mn: sm.emission = Color(0.30,0.30,0.30)
					sm.set_meta("base_em",sm.emission)
					sm.set_meta("base_en",clampf(sm.emission_energy_multiplier,0.65,1.25))
					glow_mats.append(sm)
				else:
					# Wave-16C Cel-PBR Boss Upgrade: richer chitin/scale/gold rim contrast without washout
					sm.roughness = clampf(sm.roughness * 0.88,0.18,0.58)
					sm.rim_enabled = true
					sm.rim = 0.42
					sm.rim_tint = 0.55
					sm.set_meta("base_alb",sm.albedo_color)
					sm.next_pass = outline_mat
					base_mats.append(sm)
				mi.set_surface_override_material(si,sm)
	var entry := {
		"root":holder,
		"skel":skel,
		"ap":ap,
		"cur_anim":"",
		"bones":bones,
		"rest_rot":rest_rot,
		"parent_gq":parent_gq,
		"glow_mats":glow_mats,
		"base_mats":base_mats
	}
	custom_rigs[id] = entry
	return entry

func _step_custom_anim(rig:Dictionary,d,horiz_speed:float,dt:float,victory:float,snap:bool) -> bool:
	var ap:AnimationPlayer = rig.get("ap",null)
	if not ap:
		return false
	var want := "idle"
	var blend_s := 0.18
	var spd := 1.20 if d.phase >= 2 else 1.0
	if d.outcome == "won":
		want = "defeat"
		blend_s = 0.16
		spd = 1.0
	elif d.state == "break":
		want = "stagger"
		blend_s = 0.10
		spd = 1.0
	elif d.state == "wind":
		want = "wind_attack"
		blend_s = 0.14
	elif d.state in ["recover","link"] and (d.duration - d.left) <= 22:
		want = "strike"
		blend_s = 0.08
	elif horiz_speed > 0.65 or d.state == "approach":
		want = "move"
		blend_s = 0.22
		spd *= clampf(0.85 + horiz_speed * 0.08,0.85,1.45)
	if not ap.has_animation(want):
		return false
	var cur := String(rig.get("cur_anim",""))
	if cur != want or snap:
		rig["cur_anim"] = want
		ap.play(want,0.0 if snap else blend_s,spd)
	else:
		ap.speed_scale = spd
	if want == "defeat" and victory > 0.01:
		var a_len := ap.get_animation("defeat").length
		ap.seek(clampf(victory,0.0,1.0) * a_len,true)
	else:
		ap.advance(maxf(0.001,dt))
	return true

func _set_rig_bone(rig:Dictionary,bname:String,euler_rad:Vector3):
	var skel:Skeleton3D = rig.get("skel",null)
	if not skel: return
	var bones:Dictionary = rig.bones
	if not bones.has(bname): return
	var bi:int = int(bones[bname])
	var rest_q:Quaternion = rig.rest_rot[bi]
	var p_gq:Quaternion = rig.parent_gq[bi]
	var char_q := Quaternion.from_euler(euler_rad)
	var local_q := (p_gq.inverse() * char_q * p_gq).normalized()
	skel.set_bone_pose_rotation(bi,(local_q * rest_q).normalized())

func _sync_custom_mats(rig:Dictionary,flash_w:float,enrage_w:float):
	for gm in rig.glow_mats:
		var m := gm as StandardMaterial3D
		# Wave-8E: Subtle emissive energy on monsters to keep PBR carapace/scales readable
		var base_en := clampf(float(m.get_meta("base_en",1.1)),0.55,1.25)
		var base_em:Color = Color(m.get_meta("base_em",m.emission))
		m.emission = base_em.lerp(Color(1.0,1.0,1.0),flash_w * 0.60)
		m.emission_energy_multiplier = clampf(base_en * (1.0 + 0.35 * enrage_w + 0.80 * flash_w),0.55,1.80)
	for bm in rig.base_mats:
		var m := bm as StandardMaterial3D
		var base_alb:Color = Color(m.get_meta("base_alb",m.albedo_color))
		m.albedo_color = base_alb.lerp(Color(1.0,0.92,0.88),flash_w * 0.55)

func set_creature(id:String):
	active_id = id
	for k in custom_rigs:
		var r_n:Node3D = custom_rigs[k].root
		if r_n: r_n.visible = false
	var rig := _ensure_custom_rig(id) if id in ["sky_wyvern","arachnid","eldritch"] else {}
	var has_c := not rig.is_empty()
	if has_c:
		(rig.root as Node3D).visible = true
	wyvern_root.visible = id=="sky_wyvern"
	spider_root.visible = id=="arachnid"
	eldritch_root.visible = id=="eldritch"
	_set_procedural_meshes_visible(wyvern_root,wyv_breath,not (id == "sky_wyvern" and has_c))
	_set_procedural_meshes_visible(spider_root,null,not (id == "arachnid" and has_c))
	_set_procedural_meshes_visible(eldritch_root,el_beam,not (id == "eldritch" and has_c))
	visible = id in ["sky_wyvern","arachnid","eldritch"]
	if contact_shadow:
		contact_shadow.visible = visible and not reduced
	last_duel_id = 0
	match id:
		"sky_wyvern": focus_height = 3.1
		"arachnid": focus_height = 1.45
		"eldritch": focus_height = 2.85
		_: focus_height = 2.0

func build_wyvern():
	wyvern_root = joint(self,Vector3.ZERO)
	wyv_body = joint(wyvern_root,Vector3(0,3.05,0))
	var scale_dark := make_cel_mat(Color("223668"),Color("0b1230"),Color("5cf2ff"),Color("4ef2ff"),0.78,wyv_mats,0,true)
	var scale_gold := make_cel_mat(Color("e6b85c"),Color("4a2810"),Color("fff0a8"),Color("ffd65c"),0.42,wyv_mats,0,true)
	var wing_web := make_cel_mat(Color("163d78"),Color("081438"),Color("62f5ff"),Color("4ef2ff"),0.95,wyv_mats,1,false)

	var body_m := shell(wyv_body,Vector3(0,0,0),[
		[-1.35,0.48,0.42,"1c2c54"],[-0.85,0.78,0.72,"243b70"],[-0.20,0.96,0.92,"2a4582"],
		[ 0.45,0.88,0.84,"213666"],[ 1.05,0.64,0.58,"1a2a52"],[ 1.48,0.34,0.32,"121c38"]
	],14)
	body_m.rotation.x = PI*0.5
	cel_apply(body_m,scale_dark)
	# Luminous storm-core sternum & golden chest crest
	shard(wyv_body,Vector3(0,-0.45,-0.52),0.38,1.22,"+52f4ff").rotation.x = 0.65
	shard(wyv_body,Vector3(0,-0.32,-0.64),0.24,0.88,"+ffe070").rotation.x = 0.55
	for i in 6:
		var fin := shard(wyv_body,Vector3(0,0.72-0.04*i,-0.98+0.42*i),0.15,0.84-0.06*i,"+5cf4ff" if i%2==0 else "e8b85c")
		fin.rotation.x = -0.52
		if i%2!=0: cel_apply(fin,scale_gold)
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var leg := joint(wyv_body,Vector3(sf*0.66,-0.55,0.45))
		leg.rotation = Vector3(0.45,0,sf*0.18)
		cel_apply(column(leg,Vector3(0,-0.48,0),0.19,0.27,0.96,"1d2e59",10),scale_dark)
		for cl in range(-1,2):
			var talon := cel_apply(shard(leg,Vector3(float(cl)*0.14,-1.05,-0.18),0.08,0.56,"f2d491"),scale_gold)
			talon.rotation.x = -0.68
	var prev_n:Node3D = wyv_body
	for i in 6:
		var seg := joint(prev_n,Vector3(0,0.22 if i==0 else 0.08,-1.18 if i==0 else -0.54))
		var r_s := 0.43-float(i)*0.036
		var nc := cel_apply(column(seg,Vector3(0,0,-0.25),r_s*0.92,r_s,0.60,"213466",12),scale_dark)
		nc.rotation.x = PI*0.5
		var crest := shard(seg,Vector3(0,r_s*0.96,-0.22),0.10,0.58,"+5cf4ff" if i%2==0 else "e8b85c")
		crest.rotation.x = -0.58
		if i%2!=0: cel_apply(crest,scale_gold)
		wyv_neck.append(seg)
		prev_n = seg
	wyv_head = joint(prev_n,Vector3(0,0.06,-0.48))
	var skull := cel_apply(facet(wyv_head,Vector3(0,0.08,-0.42),[-0.38,0.20,0.38,0.20,0.28,-0.24,0,-0.72,-0.28,-0.24],0.50,"223466"),scale_dark)
	skull.rotation.x = -PI*0.5
	var snout := cel_apply(shard(wyv_head,Vector3(0,0.18,-0.78),0.27,0.96,"2b4480"),scale_dark)
	snout.rotation.x = -PI*0.52
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		# Blazing golden anime slit eyes + branching celestial horns (Ảnh 6 eastern-dragon inspiration!)
		shard(wyv_head,Vector3(sf*0.24,0.12,-0.54),0.10,0.26,"+ffe466").rotation.z = -sf*0.35
		var horn := joint(wyv_head,Vector3(sf*0.22,0.24,-0.08))
		horn.rotation = Vector3(-0.62,sf*0.26,-sf*0.38)
		cel_apply(shard(horn,Vector3(0,0.74,0),0.13,1.62,"e8b85c"),scale_gold)
		shard(horn,Vector3(0,0.98,0.04),0.085,1.22,"+6cf8ff")
		cel_apply(shard(horn,Vector3(sf*0.26,0.58,-0.06),0.07,0.76,"e8b85c"),scale_gold).rotation.z = -sf*0.55
		var whisk := shard(wyv_head,Vector3(sf*0.22,-0.02,-0.88),0.042,0.95,"+66f6ff")
		whisk.rotation = Vector3(0.45,sf*0.55,-sf*0.85)
	wyv_jaw = joint(wyv_head,Vector3(0,-0.14,-0.15))
	cel_apply(shard(wyv_jaw,Vector3(0,-0.06,-0.55),0.23,0.88,"1a284f"),scale_dark).rotation.x = -PI*0.48
	for f_i in [-1.0,1.0]:
		shard(wyv_jaw,Vector3(float(f_i)*0.14,0.08,-0.78),0.048,0.24,"+fff4d6")
	# Volumetric Shader-Driven Storm-Flame Dragon Breath Torrent!
	wyv_breath = joint(wyv_head,Vector3(0,-0.06,-0.88))
	var br_mat := ShaderMaterial.new()
	br_mat.shader = VORTEX_SHADER
	br_mat.set_shader_parameter("core_col",Vector3(2.2,2.8,3.2))
	br_mat.set_shader_parameter("mid_col",Vector3(0.18,1.55,2.45))
	br_mat.set_shader_parameter("ink_col",Vector3(0.02,0.04,0.14))
	br_mat.set_shader_parameter("mode",0)
	br_mat.set_shader_parameter("twist",5.2)
	br_mat.set_shader_parameter("speed",8.5)
	var b_cyl := CylinderMesh.new()
	b_cyl.top_radius = 0.28
	b_cyl.bottom_radius = 2.85
	b_cyl.height = 12.2
	b_cyl.radial_segments = 22
	b_cyl.cap_top = false
	b_cyl.cap_bottom = false
	var b_m := place(wyv_breath,b_cyl,Vector3(0,0,-6.1),"+5cf4ff")
	b_m.rotation.x = PI*0.5
	b_m.material_override = br_mat
	b_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wyv_breath.hide()

	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var w_in := joint(wyv_body,Vector3(sf*0.68,0.42,-0.22))
		var arm_c := cel_apply(column(w_in,Vector3(sf*1.35,0.52,-0.25),0.14,0.23,2.88,"213466",10),scale_dark)
		arm_c.rotation = Vector3(0.12,0,-sf*1.18)
		var inner_web := cel_apply(facet(w_in,Vector3.ZERO,[0.0,0.0,sf*2.65,0.95,sf*2.45,-1.65,sf*0.35,-1.45],0.04,"1b4585"),wing_web)
		inner_web.rotation.x = PI*0.44
		cel_apply(shard(w_in,Vector3(sf*2.65,1.02,-0.45),0.15,0.78,"e8be6b"),scale_gold).rotation.z = -sf*0.35
		var w_out := joint(w_in,Vector3(sf*2.65,0.98,-0.42))
		var fingers := [Vector3(sf*4.45,0.88,0.35),Vector3(sf*3.90,-0.55,1.35),Vector3(sf*2.70,-1.55,2.05),Vector3(sf*1.18,-1.85,2.15)]
		for k in fingers.size():
			var tip:Vector3 = fingers[k]
			var seg_len := tip.length()
			var bone := cel_apply(column(w_out,tip*0.5,0.048,0.10,seg_len,"e8b85c" if k==0 else "223466",8),scale_gold if k==0 else scale_dark)
			bone.basis = Basis(Quaternion(Vector3.UP,tip.normalized()))
			if k<fingers.size()-1:
				var nxt:Vector3 = fingers[k+1]
				var sail := cel_apply(facet(w_out,Vector3.ZERO,[0.0,0.0,tip.x,tip.z,nxt.x,nxt.z],0.032,"1a4a8f"),wing_web)
				sail.rotation.x = PI*0.5
				sail.position.y = (tip.y+nxt.y)*0.22
		wyv_wings.append(w_in)
		wyv_outers.append(w_out)

	var prev_t:Node3D = wyv_body
	for i in 8:
		var t_seg := joint(prev_t,Vector3(0,-0.08 if i==0 else -0.02,1.25 if i==0 else 0.62))
		var r_t := maxf(0.08,0.40-float(i)*0.042)
		cel_apply(column(t_seg,Vector3(0,0,0.30),r_t,r_t*0.84,0.68,"1f305e",10),scale_dark).rotation.x = PI*0.5
		if i%2==0:
			shard(t_seg,Vector3(0,r_t*0.95,0.28),0.075,0.46,"+5cf4ff").rotation.x = 0.55
		if i==7:
			shard(t_seg,Vector3(0,0.05,0.75),0.28,1.32,"+6cf8ff").rotation.x = PI*0.5
		wyv_tail.append(t_seg)
		prev_t = t_seg

	wyv_light = OmniLight3D.new()
	wyv_light.light_color = Color("5cf2ff")
	wyv_light.omni_range = 10.5
	wyv_light.light_energy = 2.6
	wyv_body.add_child(wyv_light)

func build_spider():
	spider_root = joint(self,Vector3.ZERO)
	sp_body = joint(spider_root,Vector3(0,1.28,0))
	var chitin := make_cel_mat(Color("2c1745"),Color("12071f"),Color("ff3b78"),Color("ff2468"),0.82,sp_mats,0,true)
	var armor_pl := make_cel_mat(Color("451d5e"),Color("1a0a2b"),Color("d46bff"),Color("b8ff38"),0.62,sp_mats,0,true)

	var ceph := SphereMesh.new()
	ceph.radius = 0.88
	ceph.height = 1.15
	ceph.radial_segments = 18
	ceph.rings = 12
	var ceph_m := cel_apply(place(sp_body,ceph,Vector3(0,0,-0.32),"2c1745"),chitin)
	ceph_m.scale = Vector3(1.18,0.72,1.22)
	for i in range(-2,3):
		var spine_s := shard(sp_body,Vector3(float(i)*0.22,0.46,-0.22+absf(float(i))*0.10),0.12,0.55,"+ff2b68" if i==0 else "421b5c")
		spine_s.rotation = Vector3(0.35,0,-float(i)*0.28)
		if i!=0: cel_apply(spine_s,armor_pl)
	for e_i in 4:
		var ang := lerpf(-0.55,0.55,float(e_i)/3.0)
		var r_e := 0.145 if e_i in [1,2] else 0.105
		var eye_s := SphereMesh.new()
		eye_s.radius = r_e
		eye_s.height = r_e*2.0
		place(sp_body,eye_s,Vector3(sin(ang)*0.68,0.14,-1.05-cos(ang)*0.25),"+ff1e52")
		place(sp_body,eye_s,Vector3(sin(ang)*0.58,0.34,-0.92-cos(ang)*0.22),"+ff7832").scale = Vector3.ONE*0.68
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var mand := joint(sp_body,Vector3(sf*0.36,-0.16,-1.18))
		cel_apply(shard(mand,Vector3(sf*0.08,-0.14,-0.36),0.15,0.70,"361a4f"),chitin).rotation = Vector3(-1.18,0,-sf*0.32)
		shard(mand,Vector3(-sf*0.06,-0.32,-0.62),0.095,0.62,"+b4ff36").rotation = Vector3(-1.35,0,sf*0.42)
		sp_mandibles.append(mand)

	sp_abdomen = joint(sp_body,Vector3(0,0.22,0.85))
	var abd := SphereMesh.new()
	abd.radius = 1.38
	abd.height = 2.15
	abd.radial_segments = 20
	abd.rings = 14
	cel_apply(place(sp_abdomen,abd,Vector3(0,0.48,1.15),"2e1747"),chitin).scale = Vector3(1.14,0.88,1.35)
	for k in 4:
		var plate_p := cel_apply(shard(sp_abdomen,Vector3(0,1.18-float(k)*0.12,0.55+float(k)*0.48),0.48-float(k)*0.07,0.64,"4a1f66"),armor_pl)
		plate_p.rotation.x = 0.65+float(k)*0.16
	shard(sp_abdomen,Vector3(0,1.35,1.12),0.38,0.92,"+ff1e5c").rotation.x = PI*0.5
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var sac := SphereMesh.new()
		sac.radius = 0.36
		sac.height = 0.72
		place(sp_abdomen,sac,Vector3(sf*1.12,0.42,1.18),"+c44dff")
		shard(sp_abdomen,Vector3(sf*0.32,0.28,2.65),0.14,0.74,"+ff295c").rotation = Vector3(1.25,sf*0.28,0)

	var base_yaws := [-0.72,-0.22,0.28,0.82]
	var leg_scales := [1.18,1.05,1.02,1.14]
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		for i in 4:
			var sc_l:float = float(leg_scales[i])
			var hip := joint(sp_body,Vector3(sf*0.76,-0.08,-0.62+float(i)*0.44))
			hip.rotation.y = sf*float(base_yaws[i])
			var femur := joint(hip,Vector3.ZERO)
			var fem_len := 1.85*sc_l
			var fem_m := cel_apply(column(femur,Vector3(sf*fem_len*0.5,0,0),0.11,0.17,fem_len,"321a4d",8),chitin)
			fem_m.rotation.z = -sf*PI*0.5
			shard(femur,Vector3(sf*fem_len*0.55,0.18,0),0.10,0.46,"+ff2b62").rotation.z = -sf*0.42
			var tibia := joint(femur,Vector3(sf*fem_len,0,0))
			var tib_len := 2.45*sc_l
			cel_apply(column(tibia,Vector3(0,-tib_len*0.5,0),0.045,0.115,tib_len,"221238",8),armor_pl)
			shard(tibia,Vector3(0,-tib_len*0.86,0),0.095,0.82,"+c4ff3b" if i==0 else "+ff2b62").rotation.x = PI
			sp_legs.append({"hip":hip,"femur":femur,"tibia":tibia,"side":sf,"idx":i,"yaw0":sf*float(base_yaws[i])})

	sp_light = OmniLight3D.new()
	sp_light.light_color = Color("ff2e6b")
	sp_light.omni_range = 9.0
	sp_light.light_energy = 2.4
	sp_body.add_child(sp_light)

func build_eldritch():
	eldritch_root = joint(self,Vector3.ZERO)
	el_core = joint(eldritch_root,Vector3(0,2.95,0))
	var void_shell := make_cel_mat(Color("261445"),Color("0b041a"),Color("d95eff"),Color("ff2e78"),0.88,el_mats,0,true)
	var gold_halo := make_cel_mat(Color("e8bc62"),Color("472612"),Color("fff2a6"),Color("ffd866"),0.55,el_mats,0,true)
	var iris_mat := make_cel_mat(Color("ff2a48"),Color("120418"),Color("ffe066"),Color("ff2a68"),1.0,el_mats,2,false)

	var body_s := SphereMesh.new()
	body_s.radius = 1.15
	body_s.height = 2.30
	body_s.radial_segments = 22
	body_s.rings = 14
	cel_apply(place(el_core,body_s,Vector3.ZERO,"261445"),void_shell)
	el_eye = joint(el_core,Vector3.ZERO)
	var sclera := SphereMesh.new()
	sclera.radius = 0.84
	sclera.height = 1.68
	sclera.radial_segments = 24
	sclera.rings = 14
	var eye_m := cel_apply(place(el_eye,sclera,Vector3(0,0,-0.66),"+fff0d4"),iris_mat)
	eye_m.rotation = Vector3.ZERO
	# Volumetric Prism-Beam Cosmic Gaze Laser!
	el_beam = joint(el_eye,Vector3(0,0,-1.48))
	var bm_mat := ShaderMaterial.new()
	bm_mat.shader = PRISM_SHADER
	bm_mat.set_shader_parameter("reflected_beam",false)
	var bm_cyl := CylinderMesh.new()
	bm_cyl.top_radius = 0.34
	bm_cyl.bottom_radius = 0.78
	bm_cyl.height = 24.0
	bm_cyl.radial_segments = 20
	bm_cyl.cap_top = false
	bm_cyl.cap_bottom = false
	var bm_m := place(el_beam,bm_cyl,Vector3(0,0,-12.0),"+ff2a6d")
	bm_m.rotation.x = PI*0.5
	bm_m.material_override = bm_mat
	bm_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	el_beam.hide()

	var r_specs := [[1.78,0.085,"e8bc62",6],[2.42,0.068,"+c454ff",6],[3.08,0.058,"3d1f66",6]]
	for r_i in 3:
		var spc:Array = r_specs[r_i]
		var r_node := joint(el_core,Vector3.ZERO)
		var ring_m := hoop(r_node,Vector3.ZERO,float(spc[0]),float(spc[1]),String(spc[2]))
		ring_m.rotation.x = PI*0.5
		if r_i==0: cel_apply(ring_m,gold_halo)
		elif r_i==2: cel_apply(ring_m,void_shell)
		for k in int(spc[3]):
			var a := TAU*float(k)/float(spc[3])
			var pt := Vector3(cos(a)*float(spc[0]),sin(a)*float(spc[0]),0.0)
			var mini_eye := SphereMesh.new()
			mini_eye.radius = 0.165
			mini_eye.height = 0.33
			place(r_node,mini_eye,pt,"+ff295c" if k%2==0 else "+ffe066")
			var spk := cel_apply(shard(r_node,pt*1.16,0.12,0.72,"2b164d"),gold_halo if r_i==0 else void_shell)
			spk.rotation.z = a-PI*0.5
		el_rings.append(r_node)

	for t_i in 8:
		var ang := TAU*float(t_i)/8.0
		var segs:Array[Node3D] = []
		var parent_n:Node3D = el_core
		for s_i in 5:
			var seg := joint(parent_n,Vector3(cos(ang)*1.05,-0.55+sin(ang)*0.65,sin(ang)*0.85) if s_i==0 else Vector3(0,-0.88,0))
			var rad_t := maxf(0.08,0.24-float(s_i)*0.036)
			cel_apply(column(seg,Vector3(0,-0.44,0),rad_t*0.84,rad_t,0.92,"2a154d",10),void_shell)
			shard(seg,Vector3(0,-0.42,-rad_t*1.15),0.065,0.36,"+ff336e" if s_i%2==0 else "+70f5ff").rotation.x = -0.65
			if s_i==4:
				shard(seg,Vector3(0,-0.98,0),0.16,0.98,"+d95eff").rotation.x = PI
			segs.append(seg)
			parent_n = seg
		el_tentacles.append(segs)

	el_light = OmniLight3D.new()
	el_light.light_color = Color("d946ef")
	el_light.omni_range = 11.5
	el_light.light_energy = 2.8
	el_core.add_child(el_light)

func sync_cel_mats(mats:Array[ShaderMaterial],flash_w:float,enrage_w:float):
	for m in mats:
		m.set_shader_parameter("hit_flash",flash_w)
		m.set_shader_parameter("enrage",enrage_w)
		m.set_shader_parameter("vein_strength",lerpf(0.76,1.72,enrage_w))

func _attack_motion_weights(d,load:float,strike_w:float) -> Dictionary:
	var wind:bool = d.state == "wind"
	var antic := smoothstep(0.05,0.78,load) if wind else 0.0
	var strike := (smoothstep(0.78,1.0,load) if wind else 0.0)
	strike = maxf(strike,strike_w)
	var recoil := (float(d.boss_flash) / 5.0) if (d.boss_flash > 0 and d.outcome == "") else 0.0
	var settle := clampf(1.0 - smoothstep(0.0,0.65,strike_w),0.0,1.0) if d.state in ["recover","link"] else 0.0
	return {
		"anticipation":antic,
		"strike":strike,
		"recoil":recoil,
		"settle":settle
	}

func _hit_stagger_side(d) -> float:
	var rel:Vector3 = d.hero - d.boss
	rel.y = 0.0
	if rel.length_squared() < 0.001:
		return 0.0
	var side_dir:Vector3 = global_transform.basis.x
	side_dir.y = 0.0
	if side_dir.length_squared() < 0.001:
		return 0.0
	return clampf(rel.normalized().dot(side_dir.normalized()),-1.0,1.0)

func pose(d, time:float, victory:=0.0):
	if not visible: return
	var did:int = d.get_instance_id()
	var snap:bool = (did!=last_duel_id) or (d.ticks>0 and (d.ticks<last_tick or d.ticks-last_tick>4))
	var dt := clampf((time-last_time) if (last_time>=0.0 and not snap) else (1.0/60.0),0.004,0.05)
	var horiz_speed := 0.0
	var yaw_rate := 0.0
	var target_yaw := atan2(-d.face.x,-d.face.z)
	if not snap:
		horiz_speed = Vector2(d.boss.x-last_pos.x,d.boss.z-last_pos.z).length()/dt
		yaw_rate = clampf(angle_difference(last_yaw,target_yaw)/dt,-6.0,6.0)
	else:
		last_duel_id = did
		sp_gait = 0.0
	last_tick = d.ticks
	last_time = time
	last_pos = d.boss
	last_yaw = target_yaw

	position = d.boss
	rotation.y = target_yaw
	var wind:bool = d.state=="wind"
	var load := (1.0-float(d.left)/float(maxi(1,d.duration))) if wind else 0.0
	var strike_w := (1.0-smoothstep(0.0,16.0,float(d.duration-d.left))) if d.state in ["recover","link"] else 0.0
	var mw := _attack_motion_weights(d,load,strike_w)
	var antic_w:float = float(mw.anticipation)
	var strike_pk:float = float(mw.strike)
	var stag_side:float = _hit_stagger_side(d)
	var down:bool = d.state=="break" or d.outcome=="won"
	var fl_jolt := (float(d.boss_flash)/5.0) if (d.boss_flash>0 and d.outcome=="") else 0.0
	var p2 := 1.25 if d.phase==2 else 1.0
	var enrage_w := 1.0 if d.phase==2 else 0.0
	var smooth_a := 1.0 if snap else (1.0-exp(-dt*10.5))
	var defeat_w := smoothstep(0.05,0.95,victory) if d.outcome == "won" else 0.0

	if active_id=="sky_wyvern":
		sync_cel_mats(wyv_mats,fl_jolt,enrage_w)
		var flap_spd := (1.2 if defeat_w > 0.2 else (4.4*p2 if wind else 2.8*p2))
		var flap := sin(time*flap_spd) * (1.0 - defeat_w * 0.78)
		var lift_bob := -0.34*cos(time*flap_spd) * (1.0 - defeat_w * 0.85) # Body lifts naturally on downstroke!
		var goal_y := 3.12+lift_bob
		var goal_pitch := 0.11*sin(time*flap_spd)
		if wind:
			if d.move=="swoop":
				goal_y = lerpf(4.45 + 0.55 * antic_w,1.15,strike_pk)
				goal_pitch = lerpf(0.36 * antic_w,-0.58,strike_pk)
			elif d.move=="breath":
				goal_y = 2.45+0.48*antic_w - 0.18*strike_pk
				goal_pitch = 0.34*antic_w - 0.16*strike_pk
			else:
				goal_y = lerpf(4.55 + 0.35 * antic_w,0.98,strike_pk)
				goal_pitch = lerpf(0.28 * antic_w,-0.40,strike_pk)
		elif strike_w>0.01:
			goal_y = lerpf(1.45,3.12,1.0-strike_w)
		if down:
			goal_y = lerpf(1.10,0.48,defeat_w)
			goal_pitch = lerpf(-0.35,-0.52,defeat_w)
		var goal_roll := clampf(-yaw_rate*0.14+0.11*sin(time*1.5) + stag_side * 0.26 * fl_jolt,-0.46,0.46)
		var goal_jaw := -0.74*maxf(antic_w,strike_pk) if (wind or strike_w>0.2) else (-0.12-0.08*sin(time*3.0))
		wyv_y = lerpf(wyv_y,goal_y,smooth_a)
		wyv_pitch = lerpf(wyv_pitch,goal_pitch,smooth_a)
		wyv_roll = lerpf(wyv_roll,goal_roll,smooth_a)
		wyv_jaw_cur = lerpf(wyv_jaw_cur,goal_jaw,smooth_a)
		wyv_body.position = Vector3(stag_side * 0.18 * fl_jolt,wyv_y-0.24*fl_jolt,0.34*fl_jolt)
		wyv_body.rotation = Vector3(wyv_pitch+0.18*fl_jolt,0.12*fl_jolt*stag_side,wyv_roll)
		var lag := sin(time*flap_spd-0.95) * (1.0 - defeat_w * 0.78)
		var sweep_fwd := cos(time*flap_spd)*0.22 + 0.28 * antic_w - 0.36 * strike_pk
		for i in 2:
			var sf := -1.0 if i==0 else 1.0
			wyv_wings[i].rotation = Vector3(0.16+0.16*flap - 0.18 * antic_w + 0.22 * strike_pk,sf*(0.16+sweep_fwd),sf*(0.56*flap-0.16 - 0.32 * defeat_w if not down else -0.65 - 0.26 * defeat_w))
			wyv_outers[i].rotation = Vector3(0.08*lag,0,sf*(0.52*lag-0.22 if not down else -0.52 - 0.24 * defeat_w))
		for i in wyv_neck.size():
			wyv_neck[i].rotation = Vector3(0.09*sin(time*3.0-float(i)*0.55)-(0.18 * antic_w if wind and d.move=="breath" else 0.0) + 0.14 * defeat_w,0.10*cos(time*2.0-float(i)*0.5)+clampf(yaw_rate*0.03,-0.12,0.12),0)
		wyv_jaw.rotation.x = wyv_jaw_cur
		wyv_breath.visible = not reduced and d.move=="breath" and ((wind and load>0.72) or strike_w>0.25) and d.outcome==""
		for i in wyv_tail.size():
			wyv_tail[i].rotation = Vector3(0.07*sin(time*3.2-float(i)*0.6),0.24*sin(time*2.6-float(i)*0.58)-clampf(yaw_rate*0.04,-0.16,0.16),0)
		wyv_light.light_energy = (5.8 if fl_jolt>0.1 else (3.8 if d.phase==2 else 2.6))*(1.0-victory)
		if custom_rigs.has("sky_wyvern") and (custom_rigs["sky_wyvern"].root as Node3D).visible:
			var cr:Dictionary = custom_rigs["sky_wyvern"]
			_sync_custom_mats(cr,fl_jolt,enrage_w)
			var rn:Node3D = cr.root
			if _step_custom_anim(cr,d,horiz_speed,dt,victory,snap):
				rn.position = Vector3(stag_side * 0.18 * fl_jolt,wyv_y - 0.24 * fl_jolt,0.34 * fl_jolt)
				rn.rotation = Vector3(wyv_pitch * 0.42 + 0.16 * fl_jolt,0.12 * fl_jolt * stag_side,wyv_roll)
			else:
				rn.position = wyv_body.position
				rn.rotation = wyv_body.rotation
				_set_rig_bone(cr,"wing_l_0",Vector3(0.14 * flap - 0.14 * antic_w + 0.18 * strike_pk,-(0.14 + sweep_fwd),-(0.52 * flap - 0.12 if not down else -0.58 - 0.22 * defeat_w)))
				_set_rig_bone(cr,"wing_l_1",Vector3(0.06 * lag,0.0,-(0.48 * lag - 0.18 if not down else -0.46 - 0.20 * defeat_w)))
				_set_rig_bone(cr,"wing_r_0",Vector3(0.14 * flap - 0.14 * antic_w + 0.18 * strike_pk,(0.14 + sweep_fwd),(0.52 * flap - 0.12 if not down else -0.58 - 0.22 * defeat_w)))
				_set_rig_bone(cr,"wing_r_1",Vector3(0.06 * lag,0.0,(0.48 * lag - 0.18 if not down else -0.46 - 0.20 * defeat_w)))
				for ni in 3:
					_set_rig_bone(cr,"neck_" + str(ni),Vector3(0.08 * sin(time * 3.0 - float(ni) * 0.55) - (0.16 * antic_w if wind and d.move == "breath" else 0.0) + 0.12 * defeat_w,0.09 * cos(time * 2.0 - float(ni) * 0.5),0.0))
				_set_rig_bone(cr,"jaw",Vector3(wyv_jaw_cur * 0.72,0.0,0.0))
				for ti in 4:
					_set_rig_bone(cr,"tail_" + str(ti),Vector3(0.07 * sin(time * 3.2 - float(ti) * 0.6),0.22 * sin(time * 2.6 - float(ti) * 0.58),0.0))

	elif active_id=="arachnid":
		sync_cel_mats(sp_mats,fl_jolt,enrage_w)
		var goal_rear := 0.0
		if wind and d.move in ["cleave","twin","return"]:
			goal_rear = antic_w * (1.0 - strike_pk * 0.85)
		var goal_crouch := maxf(antic_w * 0.75,strike_pk * 0.35) if (wind and d.move=="lance") else (0.55 + 0.32 * defeat_w if down else 0.0)
		sp_rear_cur = lerpf(sp_rear_cur,goal_rear,smooth_a)
		sp_crouch_cur = lerpf(sp_crouch_cur,goal_crouch,smooth_a)
		# Velocity-coupled organic tetrapod crawl (legs settle gracefully when idle instead of frantic spinning!)
		var move_w := clampf(horiz_speed*0.26,0.0,1.4) * (1.0 - defeat_w * 0.85)
		sp_gait += dt*(1.4+move_w*8.8)*p2 * (1.0 - defeat_w * 0.75)
		var lunge_z := -0.45 * strike_pk if (wind or strike_w > 0.05) else 0.0
		sp_body.position = Vector3(stag_side * 0.16 * fl_jolt,1.28+0.78*sp_rear_cur-0.52*sp_crouch_cur+0.055*sin(time*4.2)-0.16*fl_jolt,0.28*fl_jolt + lunge_z)
		sp_body.rotation = Vector3(0.66*sp_rear_cur-0.22*sp_crouch_cur-0.24*strike_pk+0.15*fl_jolt,0.14*fl_jolt*stag_side,0.045*sin(sp_gait)*clampf(move_w,0.25,1.0) + stag_side * 0.18 * fl_jolt + 0.16 * defeat_w)
		sp_abdomen.rotation.x = -0.34*sp_rear_cur+0.14*strike_pk+0.09*sin(time*3.6)
		for i in 2:
			var sf := -1.0 if i==0 else 1.0
			var snap_m := 0.34*sin(time*8.5+float(i)*0.8)+(0.38 * antic_w + 0.25 * strike_pk if wind else 0.0)
			sp_mandibles[i].rotation.y = sf*snap_m
		var lift_amp := lerpf(0.08,0.44,clampf(move_w,0.0,1.0)) * (1.0 - defeat_w * 0.85)
		var fwd_amp := lerpf(0.04,0.24,clampf(move_w,0.0,1.0)) * (1.0 - defeat_w * 0.85)
		for leg in sp_legs:
			var idx:int = int(leg.idx)
			var sf:float = float(leg.side)
			var phase := sp_gait+float(idx)*1.65+(PI if sf>0 else 0.0)
			var step_h := maxf(0.0,sin(phase))*lift_amp
			var step_f := cos(phase)*fwd_amp
			var front_raise := (1.28 if idx==0 else 0.82)*sp_rear_cur if idx<=1 else 0.0
			var curl_d := -0.42 * defeat_w
			leg.hip.rotation.y = float(leg.yaw0)+sf*step_f
			leg.femur.rotation.z = sf*(0.62+step_h+front_raise-0.45*sp_crouch_cur + curl_d)
			leg.tibia.rotation.z = -sf*(1.12+0.32*step_h-0.45*front_raise-0.25*sp_crouch_cur - curl_d * 0.8)
		sp_light.light_energy = (5.4 if fl_jolt>0.1 else (3.6 if d.phase==2 else 2.4))*(1.0-victory)
		if custom_rigs.has("arachnid") and (custom_rigs["arachnid"].root as Node3D).visible:
			var cr:Dictionary = custom_rigs["arachnid"]
			_sync_custom_mats(cr,fl_jolt,enrage_w)
			var rn:Node3D = cr.root
			if _step_custom_anim(cr,d,horiz_speed,dt,victory,snap):
				rn.position = Vector3(stag_side * 0.14 * fl_jolt,-0.08 * fl_jolt,0.22 * fl_jolt)
				rn.rotation = Vector3(0.10 * fl_jolt,0.09 * fl_jolt * stag_side,stag_side * 0.14 * fl_jolt)
			else:
				rn.position = Vector3(stag_side * 0.14 * fl_jolt,0.62 * sp_rear_cur - 0.38 * sp_crouch_cur + 0.04 * sin(time * 4.2) - 0.12 * fl_jolt,0.22 * fl_jolt + lunge_z * 0.72)
				rn.rotation = Vector3(0.52 * sp_rear_cur - 0.16 * sp_crouch_cur - 0.20 * strike_pk + 0.12 * fl_jolt,0.10 * fl_jolt * stag_side,0.035 * sin(sp_gait) * clampf(move_w,0.25,1.0) + stag_side * 0.14 * fl_jolt + 0.14 * defeat_w)
				_set_rig_bone(cr,"abdomen",Vector3(-0.26 * sp_rear_cur + 0.12 * strike_pk + 0.07 * sin(time * 3.6),0.0,0.0))
				var snap_m0 := 0.28 * sin(time * 8.5) + (0.34 * antic_w + 0.20 * strike_pk if wind else 0.0)
				_set_rig_bone(cr,"mand_l",Vector3(0.0,-snap_m0,0.0))
				_set_rig_bone(cr,"mand_r",Vector3(0.0,snap_m0,0.0))
				for s_i in 2:
					var s_nm := "l" if s_i == 0 else "r"
					var sf := -1.0 if s_i == 0 else 1.0
					for idx in 4:
						var ph := sp_gait + float(idx) * 1.65 + (PI if sf > 0.0 else 0.0)
						var step_h := maxf(0.0,sin(ph)) * lift_amp * 0.72
						var step_f := cos(ph) * fwd_amp * 0.85
						var front_r := (0.76 if idx == 0 else 0.48) * sp_rear_cur if idx <= 1 else 0.0
						var curl_c := -0.34 * defeat_w
						_set_rig_bone(cr,"leg_%s_%d_hip" % [s_nm,idx],Vector3(0.0,sf * step_f,0.0))
						_set_rig_bone(cr,"leg_%s_%d_fem" % [s_nm,idx],Vector3(0.0,0.0,sf * (step_h + front_r - 0.28 * sp_crouch_cur + curl_c)))
						_set_rig_bone(cr,"leg_%s_%d_tib" % [s_nm,idx],Vector3(0.0,0.0,-sf * (0.25 * step_h - 0.30 * front_r - curl_c * 0.8)))

	elif active_id=="eldritch":
		sync_cel_mats(el_mats,fl_jolt,enrage_w)
		var goal_h := (2.95+0.32*sin(time*1.9) + 0.35 * antic_w - 0.24 * strike_pk) if not down else lerpf(1.65,0.72,defeat_w)
		el_hover_cur = lerpf(el_hover_cur,goal_h,smooth_a)
		el_core.position = Vector3(stag_side * 0.16 * fl_jolt,el_hover_cur-0.22*fl_jolt,0.30*fl_jolt)
		el_core.rotation = Vector3(0.18*fl_jolt + 0.22 * defeat_w,0.14*sin(time*1.0),0.09*cos(time*1.2) + stag_side * 0.20 * fl_jolt + 0.28 * defeat_w)
		var to_p:Vector3 = (d.hero+Vector3.UP*1.1-global_position-el_core.position)
		if to_p.length_squared()>0.05:
			var local_to := global_transform.basis.inverse()*to_p.normalized()
			var goal_eye := Vector3(clampf(local_to.y*0.65,-0.55,0.55),clampf(atan2(-local_to.x,-local_to.z),-0.65,0.65),0)
			el_eye_rot = el_eye_rot.lerp(goal_eye,smooth_a)
			el_eye.rotation = el_eye_rot
		var ring_spd := (0.25 * (1.0 - defeat_w * 0.82)) if down else ((0.45 + 2.4 * strike_pk) * p2 if wind else 1.0*p2)
		var ring_scale := lerpf(1.0,0.82,antic_w * (1.0 - strike_pk)) * (1.0 - defeat_w * 0.18)
		el_rings[0].rotation = Vector3(time*0.85*ring_spd,time*1.25*ring_spd,0.4 + 0.35 * defeat_w)
		el_rings[1].rotation = Vector3(-time*1.05*ring_spd,0.6 - 0.32 * defeat_w,time*1.45*ring_spd)
		el_rings[2].rotation = Vector3(0.8 + 0.25 * defeat_w,-time*0.75*ring_spd,-time*1.15*ring_spd)
		for ri in 3:
			el_rings[ri].scale = Vector3.ONE * ring_scale
		var whip_amp := (0.64 * strike_pk + 0.42 * antic_w) if (wind or strike_w>0.1) else 0.30 * (1.0 - defeat_w * 0.72)
		for t_i in el_tentacles.size():
			var segs:Array = el_tentacles[t_i]
			var base_a := TAU*float(t_i)/8.0
			for s_i in segs.size():
				var seg:Node3D = segs[s_i]
				var w_v := sin(time*3.4*p2-float(s_i)*0.82+float(t_i)*1.15)
				var splay := (0.48+0.50*strike_pk-0.18*antic_w) if s_i==0 else 0.22
				seg.rotation = Vector3(
					cos(base_a)*splay+whip_amp*w_v,
					0.14*sin(time*2.0+float(t_i)),
					sin(base_a)*splay+whip_amp*cos(time*3.1*p2-float(s_i)*0.78+float(t_i))
				)
		el_beam.visible = not reduced and d.move=="prism" and ((wind and load>0.72) or strike_w>0.25) and d.outcome==""
		el_light.light_energy = (6.0 if fl_jolt>0.1 else (4.0 if d.phase==2 else 2.8))*(1.0-victory)
		if custom_rigs.has("eldritch") and (custom_rigs["eldritch"].root as Node3D).visible:
			var cr:Dictionary = custom_rigs["eldritch"]
			_sync_custom_mats(cr,fl_jolt,enrage_w)
			var rn:Node3D = cr.root
			if _step_custom_anim(cr,d,horiz_speed,dt,victory,snap):
				rn.position = Vector3(stag_side * 0.16 * fl_jolt,el_hover_cur - 0.22 * fl_jolt,0.30 * fl_jolt)
				rn.rotation = Vector3(0.16 * fl_jolt,0.0,stag_side * 0.18 * fl_jolt)
				# Keep living eye tracking aimed at Hero on top of baked Ophanim animations!
				_set_rig_bone(cr,"eye",el_eye_rot)
			else:
				rn.position = el_core.position
				rn.rotation = el_core.rotation
				_set_rig_bone(cr,"eye",el_eye_rot)
				_set_rig_bone(cr,"ring_0",Vector3(time * 0.85 * ring_spd,time * 1.25 * ring_spd,0.4 + 0.35 * defeat_w))
				_set_rig_bone(cr,"ring_1",Vector3(-time * 1.05 * ring_spd,0.6 - 0.32 * defeat_w,time * 1.45 * ring_spd))
				_set_rig_bone(cr,"ring_2",Vector3(0.8 + 0.25 * defeat_w,-time * 0.75 * ring_spd,-time * 1.15 * ring_spd))
				for ti in 8:
					for si in 3:
						var w_v := sin(time * 3.4 * p2 - float(si) * 0.82 + float(ti) * 1.15)
						_set_rig_bone(cr,"tent_%d_%d" % [ti,si],Vector3(whip_amp * 0.55 * w_v,0.12 * sin(time * 2.0 + float(ti)),whip_amp * 0.55 * cos(time * 3.1 * p2 - float(si) * 0.78 + float(ti))))
	if contact_shadow and contact_shadow_mat:
		contact_shadow.visible = visible and not reduced
		if contact_shadow.visible:
			if active_id == "sky_wyvern":
				var alt_t := clampf((wyv_y - 1.0) / 4.2,0.0,1.0)
				var r_w := lerpf(5.4,3.8,alt_t)
				contact_shadow.scale = Vector3(r_w,1.0,r_w * 0.85)
				contact_shadow_mat.albedo_color.a = lerpf(0.84,0.56,alt_t)
			elif active_id == "arachnid":
				var r_s := lerpf(3.45,2.90,sp_rear_cur)
				contact_shadow.scale = Vector3(r_s,1.0,r_s)
				contact_shadow_mat.albedo_color.a = lerpf(0.84,0.62,sp_rear_cur)
			else:
				var h_e := clampf((el_hover_cur - 0.8) / 3.0,0.0,1.0)
				var r_e := lerpf(3.15,2.45,h_e)
				contact_shadow.scale = Vector3(r_e,1.0,r_e)
				contact_shadow_mat.albedo_color.a = lerpf(0.78,0.52,h_e)
