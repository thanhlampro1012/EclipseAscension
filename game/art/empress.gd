extends "res://game/art/regalia.gd"

const StarSkin = preload("res://game/art/star_skin.gd")
const AnimeAssets = preload("res://game/art/anime_assets.gd")
const INK_SHADER = preload("res://game/art/star_ink.gdshader")
var assets:AnimeAssets
var use_custom_models := false
var custom_rig:Dictionary = {}
var custom_outline := ShaderMaterial.new()
var skin:StarSkin
const STATURE := 1.20

var body:Node3D
var head:Node3D
var halo:Node3D
var gem:Node3D
var arms:Array[Node3D] = []
var elbows:Array[Node3D] = []
var wrists:Array[Node3D] = []
var locks:Array[Node3D] = []
var fingers:Array[Node3D] = []
var train:Array[Node3D] = []
var rays:Array[Node3D] = []
var archon_rings:Node3D
var behemoth_shields:Node3D
var applied_variant := ""
var last_flash := false
var last_anim_t := -1.0
var contact_shadow:MeshInstance3D
var contact_shadow_mat:StandardMaterial3D
var reduced := false:
	set(value):
		reduced = value
		if contact_shadow: contact_shadow.visible = not value

func _ready():
	skin = StarSkin.new(self,"Empress")
	var joints := skin.joints
	body = joints.spine
	body.scale = Vector3.ONE*STATURE
	head = joints.head
	gem = joints.gem
	halo = joints.halo
	for side in ["_L","_R"]:
		arms.append(joints["arm"+side])
		elbows.append(joints["elbow"+side])
		wrists.append(joints["grip"+side])
		for n in 4: fingers.append(joints["digit"+side+str(n)])
	for i in 4: locks.append(joints["lock"+str(i)])
	for i in 12:
		rays.append(joints["ray"+str(i)])
		train.append(joints["train"+str(i)])
	var cs := create_contact_shadow(1.35,0.024)
	contact_shadow = cs.mesh
	contact_shadow_mat = cs.mat
	contact_shadow.visible = not reduced
	archon_rings = joint(body,Vector3(0,1.45,0.22))
	for r_i in 3:
		var rg := hoop(archon_rings,Vector3.ZERO,0.92+r_i*0.32,0.022,"+ffd978" if r_i%2==0 else "+70f5ff")
		rg.rotation = Vector3(PI*0.5+r_i*0.38,r_i*0.55,0)
	shard(archon_rings,Vector3(0,0,-0.36),0.22,0.52,"+ffe184")
	archon_rings.hide()
	# Boss 8 (Behemoth): 6 Orbiting Split-Planet Stone Monolith Shields + Turquoise Core (Ảnh 4)
	behemoth_shields = joint(body,Vector3(0,1.28,0))
	for m_i in 6:
		var ang := TAU*float(m_i)/6.0
		var piv := joint(behemoth_shields,Vector3(cos(ang)*1.38,0.18*sin(m_i*2.0),sin(ang)*1.38))
		piv.rotation.y = -ang
		block(piv,Vector3.ZERO,Vector3(0.32,1.08,0.14),"1a3d4d")
		shard(piv,Vector3(0,0,0.09),0.09,0.68,"+3ef5ff")
	shard(behemoth_shields,Vector3(0,0.15,-0.44),0.32,0.74,"+42f7ff")
	behemoth_shields.hide()

func _ensure_custom_empress(b_id:String) -> bool:
	if not use_custom_models or assets == null or b_id != "empress":
		if not custom_rig.is_empty():
			(custom_rig.root as Node3D).visible = false
		return false
	if not custom_rig.is_empty():
		(custom_rig.root as Node3D).visible = true
		return true
	var p:String = assets.boss_path_for("empress")
	if p == "" or not ("empress" in p.get_file().to_lower()):
		return false
	var loaded := AnimeAssets.load_gltf_scene(p)
	if not loaded: return false
	custom_outline.shader = INK_SHADER
	var holder := Node3D.new()
	holder.name = "SculptedMirrorEmpress"
	holder.scale = Vector3.ONE * 1.15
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
			var pi := skel.get_bone_parent(bi)
			parent_gq[bi] = skel.get_bone_global_rest(pi).basis.get_rotation_quaternion().normalized() if pi >= 0 else Quaternion.IDENTITY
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
	for node in loaded.find_children("*","MeshInstance3D",true,false):
		var mi := node as MeshInstance3D
		if not mi or not mi.mesh: continue
		for si in mi.mesh.get_surface_count():
			var mat:Material = mi.get_active_material(si)
			if mat is StandardMaterial3D:
				var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				var mn_l := String(mat.resource_name).to_lower()
				if "prism" in mn_l or "glow" in mn_l:
					sm.emission_enabled = true
					sm.albedo_color = Color("1472b8")
					sm.emission = Color("1b9ae6")
					sm.set_meta("base_en",clampf(sm.emission_energy_multiplier,0.42,0.58))
					glow_mats.append(sm)
				elif "gown" in mn_l:
					# Wave-14 QA fix: empress.glb ships emp_gown with white [0.9,0.9,0.9] emission -> causes chest whiteout!
					sm.emission_enabled = true
					sm.emission = Color("225588")
					sm.emission_energy_multiplier = 0.14
					sm.next_pass = custom_outline
				else:
					if "silver" in mn_l:
						sm.roughness = maxf(sm.roughness,0.30)
					if sm.emission_enabled:
						sm.emission_energy_multiplier = minf(sm.emission_energy_multiplier,0.22)
					sm.next_pass = custom_outline
				mi.set_surface_override_material(si,sm)
	custom_rig = {"root":holder,"skel":skel,"ap":ap,"cur_anim":"","bones":bones,"rest_rot":rest_rot,"parent_gq":parent_gq,"glow_mats":glow_mats}
	return true

func _step_empress_anim(rig:Dictionary,d,dt:float,victory:float) -> bool:
	var ap:AnimationPlayer = rig.get("ap",null)
	if not ap:
		return false
	var want := "idle"
	var blend_s := 0.18
	var spd := 1.18 if d.phase >= 2 else 1.0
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
	elif d.state == "approach":
		want = "move"
		blend_s = 0.22
	if not ap.has_animation(want):
		return false
	if String(rig.get("cur_anim","")) != want:
		rig["cur_anim"] = want
		ap.play(want,blend_s,spd)
	else:
		ap.speed_scale = spd
	if want == "defeat" and victory > 0.01:
		ap.seek(clampf(victory,0.0,1.0) * ap.get_animation("defeat").length,true)
	else:
		ap.advance(maxf(0.001,dt))
	return true

func _set_cr_bone(bname:String,euler_rad:Vector3):
	if custom_rig.is_empty(): return
	var skel:Skeleton3D = custom_rig.get("skel",null)
	if not skel or not custom_rig.bones.has(bname): return
	var bi:int = int(custom_rig.bones[bname])
	var p_gq:Quaternion = custom_rig.parent_gq[bi]
	var local_q := (p_gq.inverse() * Quaternion.from_euler(euler_rad) * p_gq).normalized()
	skel.set_bone_pose_rotation(bi,(local_q * (custom_rig.rest_rot[bi] as Quaternion)).normalized())

func pose(d,time:float,victory:=0.0):
	var b_id:String = d.encounter.id
	var flashing:bool = d.boss_flash>0 and d.outcome==""
	if applied_variant!=b_id or last_flash!=flashing:
		applied_variant = b_id
		last_flash = flashing
		var is_archon := b_id=="archon"
		var is_behemoth := b_id=="behemoth"
		scale = Vector3.ONE*(1.38 if is_behemoth else (1.14 if is_archon else 1.0))
		if archon_rings: archon_rings.visible = is_archon
		if behemoth_shields: behemoth_shields.visible = is_behemoth
		var ar_tint := Vector3(0.46,1.38,1.58) if is_behemoth else (Vector3(1.32,1.18,0.82) if is_archon else Vector3.ONE)
		if flashing: ar_tint = ar_tint.lerp(Vector3(2.35,2.15,2.30),0.72)
		for k in skin.materials:
			var m = skin.materials[k]
			if m is ShaderMaterial and k!="face":
				m.set_shader_parameter("tint_mul",ar_tint)
	if archon_rings and archon_rings.visible:
		for c_i in 3:
			archon_rings.get_child(c_i).rotation.z = time*(0.9 if c_i%2==0 else -0.7)+c_i
	if behemoth_shields and behemoth_shields.visible:
		behemoth_shields.rotation.y = time*0.75
	position = d.boss
	if d.freeze>0 and d.outcome=="" and d.action not in ["hurt","parry"]:
		var sh := (1.0 if d.freeze%2==0 else -1.0)*0.034*(float(d.freeze)/5.0)
		position += Vector3(sh,0,absf(sh))
	rotation.y = atan2(-d.face.x,-d.face.z)
	var wind:bool = d.state=="wind"
	var amount:float = smoothstep(0,0.76,1.0-float(d.left)/d.duration) if wind else 0.0
	# Hold the pointing hand through all eight active ray frames, including hit stop.
	var release:float = 1.0-smoothstep(8,21,d.duration-d.left) if d.state=="recover" else 0.0
	var beam:float = maxf(amount,release) if d.move=="prism" and d.outcome=="" else 0.0
	var mark:float = amount if d.move=="frost" else 0.0
	var wave:float = amount if d.move=="snow" else 0.0
	var fall := 1.0 if d.state=="break" else smoothstep(0.12,0.82,victory)
	var dim := smoothstep(0.18,0.94,victory)
	mark *= 1.0-fall
	wave *= 1.0-fall
	var cast:float = 1.0-smoothstep(0,16,d.duration-d.left) if d.state=="recover" and d.move!="prism" else 0.0
	var shift:float = sin(PI*d.left/d.duration) if d.state=="shift" else 0.0
	var rel_h:Vector3 = d.hero - d.boss
	rel_h.y = 0.0
	var side_b := clampf(rel_h.normalized().dot(global_transform.basis.x.normalized()),-1.0,1.0) if (rel_h.length_squared() > 0.001 and global_transform.basis.x.length_squared() > 0.001) else 0.0
	var defeat_e := smoothstep(0.05,0.95,victory) if d.outcome == "won" else 0.0
	body.position.y = lerpf(0.09+sin(time*2.3)*0.047*(1.0-beam)+0.45*wave+0.35*shift,0.052 if victory>0.0 else -0.18,fall) - 0.14 * defeat_e
	var jolt := art_reaction(d)*(1.0-beam)
	body.rotation.x = lerpf(0.12*mark-0.17*cast,-0.12 if victory>0.0 else -0.38,fall)+0.093*jolt
	body.rotation.z = side_b * 0.11 * jolt + 0.08 * defeat_e
	# Local forward is the locked incoming segment. Look down to the mirror
	# before the arm extends, then uncurl the casting hand from index to pinky.
	var sight := smoothstep(0.0,0.36,beam)
	var lead := sight*(1.0-smoothstep(0.36,0.98,beam))
	head.rotation.x = -0.24*mark-0.18*sight-0.42*dim
	head.rotation.z = 0.12*lead-0.16*jolt
	for i in locks.size():
		var side := -1.0 if i<2 else 1.0
		locks[i].rotation.z = side*(0.16+0.13*(1-i%2)+0.12*beam+0.31*wave+0.035*sin(time*2.7+i))
		locks[i].rotation.x = -0.13-0.12*wave-0.07*sin(time*2.3+i*0.8)
		skin.joints["fall"+str(i)].rotation.z = side*(.12*wave+.064*sin(time*2.7+i-1))
	for i in 2:
		var side := 1.0 if i else -1.0
		var reach := lerpf(0.46+1.32*wave+1.4*shift+(1.92*mark if i else 0.0),0.18,fall)
		arms[i].rotation.z = lerpf(side*reach,-0.44 if i else -1.12,beam)
		arms[i].rotation.x = lerpf(0.11+cast*0.6,0.32 if i else -0.29,beam)
		elbows[i].rotation.x = lerpf(0.74,0.32 if i else 1.31,beam)
		wrists[i].rotation.x = (0.22 if i else 0.62)*lead-0.18*beam
		wrists[i].rotation.z = side*(0.34*lead+0.12*beam)
		var suffix := "_R" if i else "_L"
		skin.joints["digit"+suffix+"4"].rotation.z = -side*(.63+.18*beam)
		for n in 4:
			var extend := smoothstep(0.12+0.1*n,0.6+0.1*n,beam)
			skin.joints["nail"+suffix+str(n)].rotation.x = (.42+.07*n)*(1.-extend)
			fingers[4*i+n].rotation.x = 0.38-extend*0.37+0.08*n
			fingers[4*i+n].rotation.z = (n-1.5)*(0.08+0.14*beam)
	halo.rotation.z = 0.12*time+shift*PI+dim*0.75
	halo.scale = Vector3.ONE*lerpf(1.0+0.18*beam+0.37*shift,0.78-0.47*dim,fall)
	for i in rays.size():
		var angle := TAU*i/12
		rays[i].position = Vector3.UP.rotated(Vector3.BACK,angle)*(.87+.064*sin(2.7*time+i)+.31*wave)
		rays[i].rotation.z = 0.42 if d.phase==2 else 0.0
		train[i].basis = Basis(Vector3.RIGHT.rotated(Vector3.UP,angle),.49+.034*sin(time*2.7+i)+wave*.25)
	gem.visible = fall==0 and d.outcome!="won"
	gem.rotation.z = time*1.4
	gem.position.x = 0.86*mark
	gem.position.y = lerpf(1.46+0.091*sin(time*3.0)+0.69*mark,(1.04-body.position.y)/STATURE,beam)
	gem.position.z = lerpf(-0.83,-0.57,beam)
	gem.scale = Vector3.ONE*(0.63+0.47*beam+0.42*mark)
	if not gem.visible: gem.scale = Vector3.ONE*.0001
	skin.materials.face.set_shader_parameter("head_basis",head.global_basis.orthonormalized())
	skin.materials.face.set_shader_parameter("focus",.6*beam)
	skin.materials.face.set_shader_parameter("blink",maxf(0.,1.-absf(d.ticks%244-97)/4.)*(1.-beam))
	skin.sync()
	var using_c := _ensure_custom_empress(d.encounter.id)
	if body: body.visible = not using_c
	for ch in get_children():
		if ch is MeshInstance3D and ch != contact_shadow:
			ch.visible = not using_c
	if contact_shadow and contact_shadow_mat:
		contact_shadow.visible = not reduced
		if contact_shadow.visible:
			var hover_t := clampf((body.position.y - 0.15) / 1.4,0.0,1.0)
			var sc_e := lerpf(1.0,0.76,hover_t)
			contact_shadow.scale = Vector3(sc_e,1.0,sc_e)
			contact_shadow_mat.albedo_color.a = lerpf(0.56,0.32,hover_t)
	if using_c:
		var dt_e := clampf((time - last_anim_t) if last_anim_t >= 0.0 else (1.0 / 60.0),0.004,0.05)
		last_anim_t = time
		var rn:Node3D = custom_rig.root
		var enrage_w := 1.0 if d.phase == 2 else 0.0
		var fl_w := (float(d.boss_flash) / 5.0) if (d.boss_flash > 0 and d.outcome == "") else 0.0
		for gm in custom_rig.glow_mats:
			var m := gm as StandardMaterial3D
			m.emission_energy_multiplier = clampf(float(m.get_meta("base_en",0.50)) * (1.0 + 0.30 * enrage_w + 0.42 * fl_w),0.38,0.88)
		if _step_empress_anim(custom_rig,d,dt_e,victory):
			rn.position = Vector3(side_b * 0.10 * fl_w,0.0,0.0)
			rn.rotation = Vector3(0.08 * fl_w,0.0,side_b * 0.11 * fl_w)
		else:
			rn.position = Vector3(side_b * 0.10 * fl_w,body.position.y * 0.85,0.0)
			rn.rotation = Vector3(body.rotation.x * 0.75,0.0,body.rotation.z * 0.85)
			_set_cr_bone("halo",Vector3(0.0,0.0,time * (1.35 if d.phase == 2 else 0.75)))
			var arm_lift := -0.75 if d.state == "wind" else (-0.18 + 0.12 * sin(time * 2.2))
			_set_cr_bone("arm_l",Vector3(arm_lift,0.0,0.18))
			_set_cr_bone("arm_r",Vector3(arm_lift,0.0,-0.18))
			for wi in 3:
				var sp := 0.24 * sin(time * 2.8 + float(wi) * 0.7) + (0.35 if d.phase == 2 else 0.0)
				_set_cr_bone("wing_l_" + str(wi),Vector3(0.0,-sp,-0.12 * sin(time * 2.2 + float(wi))))
				_set_cr_bone("wing_r_" + str(wi),Vector3(0.0,sp,0.12 * sin(time * 2.2 + float(wi))))
