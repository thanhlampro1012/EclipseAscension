extends "res://game/art/regalia.gd"

const StarSkin = preload("res://game/art/star_skin.gd")
const AnimeAssets = preload("res://game/art/anime_assets.gd")
const INK_SHADER = preload("res://game/art/star_ink.gdshader")
const BLACK := "1c1931"
var assets:AnimeAssets
var use_custom_models := false
var custom_rig:Dictionary = {}
var custom_rigs:Dictionary = {}
var custom_outline := ShaderMaterial.new()
var star_meshes:Array[MeshInstance3D] = []
var skin:StarSkin
var chest:Node3D
var head:Node3D
var jaw:Node3D
var throat:Node3D
var ribs:Node3D
var membrane:ShaderMaterial
var plume:MeshInstance3D
var flame := ShaderMaterial.new()
var wake := Node3D.new()
var contact_shadow:MeshInstance3D
var contact_shadow_mat:StandardMaterial3D
var reduced := false:
	set(value):
		reduced = value
		flame.set_shader_parameter("reduced",value)
		if value: wake.hide()
		if contact_shadow: contact_shadow.visible = not value
var wings:Array[Node3D] = []
var feet:Array[Node3D] = []
var thighs:Array[Node3D] = []
var shins:Array[Node3D] = []
var tail:Array[Node3D] = []
var focus_height := 0.45
var storm_horns:Node3D
var kirin_antlers:Node3D
var kirin_mane:Node3D
var applied_variant := ""
var last_flash := false
var last_anim_t := -1.0

func _ready():
	skin = StarSkin.new(self,"Drake")
	for node in find_children("*","MeshInstance3D",true,false):
		if node is MeshInstance3D:
			star_meshes.append(node as MeshInstance3D)
	var cs := create_contact_shadow(2.65,0.025)
	contact_shadow = cs.mesh
	contact_shadow_mat = cs.mat
	contact_shadow.visible = not reduced
	var joints := skin.joints
	chest = joints.spine
	ribs = joints.ribs
	head = joints.head
	jaw = joints.jaw
	throat = joints.throat
	membrane = skin.materials.web
	for side in ["_L","_R"]:
		wings.append(joints["wing"+side])
	for label in ["_L","_R","_hind_L","_hind_R"]:
		feet.append(joints["foot"+label])
		thighs.append(joints["thigh"+label])
		shins.append(joints["shin"+label])
	for i in 6: tail.append(joints["tail"+str(i)])
	flame.shader = preload("res://game/art/breath.gdshader")
	plume = place(self,fire_fan(),Vector3.ZERO,BLACK)
	plume.material_override = flame
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plume.hide()
	add_child(wake)
	for i in 12:
		var chip := shard(wake,Vector3.ZERO,0.044,0.153,"+ff8a32" if i%3==0 else "65334a")
		chip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wake.hide()
	storm_horns = joint(head,Vector3(0,0.22,0.05))
	for s in [-1.0,1.0]:
		for k in 3:
			var h := shard(storm_horns,Vector3(s*(0.16+k*0.09),0.12+k*0.14,0.12*k),0.075,0.62-k*0.08,"+c97aff")
			h.rotation = Vector3(-0.48,0,-s*(0.38+k*0.18))
	storm_horns.hide()
	# Boss 9 (Kirin — Lôi Lộc Tuyết Vương): Colossal Branching Golden-Coral Antlers & Crimson War-Mane (Ảnh 6!)
	kirin_antlers = joint(head,Vector3(0,0.20,-0.02))
	for s in [-1.0,1.0]:
		var beam := joint(kirin_antlers,Vector3(s*0.18,0.12,0.06))
		beam.rotation = Vector3(-0.32,s*0.24,-s*0.48)
		column(beam,Vector3(0,0.48,0),0.055,0.085,1.05,"e8b55a",7)
		shard(beam,Vector3(0,1.12,0),0.065,0.48,"+ffe082")
		for br in 4:
			var tine := shard(beam,Vector3(s*(0.08+0.05*br),0.26+br*0.24,-0.08+0.05*br),0.048,0.46-br*0.04,"f0c46c" if br%2==0 else "+d8f0ff")
			tine.rotation = Vector3(-0.42+0.15*br,0,-s*(0.58+0.12*br))
	kirin_antlers.hide()
	kirin_mane = joint(chest,Vector3(0,0.34,0.18))
	for m_i in 7:
		var ang := -0.9+float(m_i)*0.3
		var fur := shard(kirin_mane,Vector3(sin(ang)*0.68,0.26+0.12*(m_i%2),cos(ang)*0.45),0.24,0.78,"8f1628" if m_i%2==0 else "b51e32")
		fur.rotation = Vector3(0.48,ang*0.5,sin(ang)*0.42)
	for s in [-1.0,1.0]:
		shard(kirin_mane,Vector3(s*0.58,0.52,-0.12),0.07,0.64,"+e2f2ff").rotation.z = -s*0.45
	kirin_mane.hide()

func _ensure_custom_dragon(b_id:String) -> bool:
	for k in custom_rigs:
		var rn_k:Node3D = custom_rigs[k].get("root",null)
		if rn_k: rn_k.visible = false
	custom_rig = {}
	if not use_custom_models or assets == null or b_id not in ["dragon","storm"]:
		return false
	if custom_rigs.has(b_id):
		custom_rig = custom_rigs[b_id]
		(custom_rig.root as Node3D).visible = true
		return true
	var p:String = assets.boss_path_for(b_id)
	if p == "" or not (b_id in p.get_file().to_lower()):
		return false
	var loaded := AnimeAssets.load_gltf_scene(p)
	if not loaded: return false
	custom_outline.shader = INK_SHADER
	var holder := Node3D.new()
	holder.name = "SculptedStormDragon" if b_id == "storm" else "SculptedFurnaceDragon"
	holder.scale = Vector3.ONE * (1.08 if b_id == "storm" else 1.14)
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
				var mn := String(mat.resource_name).to_lower()
				if "glow" in mn or "lava" in mn or "web" in mn or "plasma" in mn:
					sm.emission_enabled = true
					# Wave-8E: Keep emissive veins subtle so sculpted dragon scales stay crisp!
					var base_e := clampf(sm.emission_energy_multiplier,0.65,1.25)
					sm.emission_energy_multiplier = base_e
					sm.set_meta("base_en",base_e)
					glow_mats.append(sm)
				else:
					sm.roughness = clampf(sm.roughness * 0.90,0.20,0.56)
					sm.rim_enabled = true
					sm.rim = 0.40
					sm.rim_tint = 0.50
					sm.next_pass = custom_outline
				mi.set_surface_override_material(si,sm)
	custom_rig = {"root":holder,"skel":skel,"ap":ap,"cur_anim":"","bones":bones,"rest_rot":rest_rot,"parent_gq":parent_gq,"glow_mats":glow_mats}
	custom_rigs[b_id] = custom_rig
	return true

func _step_drake_anim(rig:Dictionary,d,dt:float,victory:float) -> bool:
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
	elif d.state in ["break","stun"]:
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

func fire_fan() -> Mesh:
	# Four volumetric 3D sheets share 1 draw call (plasma core, fire vortex, dark smoke mantle, flying embers).
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in 4:
		var prev := []
		var l_norm := float(layer)/3.0
		for i in 21:
			var t := float(i)/20.0
			var row := []
			for j in 33:
				var u := float(j)/32.0
				row.append([Vector3((u-0.5)*8.0,layer,-8.0*t),Color(u,t,l_norm)])
				if i==0 or j==0: continue
				for v in [prev[j-1],row[j-1],row[j],prev[j-1],row[j],prev[j]]:
					tool.set_color(v[1])
					tool.add_vertex(v[0])
			prev = row
	tool.index()
	return tool.commit()

func align_leg(part:Node3D,a:Vector3,b:Vector3):
	part.position = a
	part.basis = Basis(Quaternion(Vector3.DOWN,a.direction_to(b)))
	part.scale = Vector3(1,a.distance_to(b),1)

func pose(d,time:float,victory:=0.0):
	var b_id:String = d.encounter.id
	var flashing:bool = d.boss_flash>0 and d.outcome==""
	if applied_variant!=b_id or last_flash!=flashing:
		applied_variant = b_id
		last_flash = flashing
		var is_storm := b_id=="storm"
		var is_kirin := b_id=="kirin"
		scale = Vector3.ONE*(1.35 if is_kirin else (1.14 if is_storm else 1.0))
		if storm_horns: storm_horns.visible = is_storm
		if kirin_antlers: kirin_antlers.visible = is_kirin
		if kirin_mane: kirin_mane.visible = is_kirin
		flame.set_shader_parameter("storm_mode",is_storm or is_kirin)
		var dr_tint := Vector3(1.25,0.42,0.52) if is_kirin else (Vector3(0.68,0.56,1.38) if is_storm else Vector3.ONE)
		if flashing: dr_tint = dr_tint.lerp(Vector3(2.35,2.15,2.28),0.72)
		for k in skin.materials:
			var m = skin.materials[k]
			if m is ShaderMaterial and k!="web":
				m.set_shader_parameter("tint_mul",dr_tint)
	position = d.boss
	if d.freeze>0 and d.outcome=="" and d.action not in ["hurt","parry"]:
		var sh := (1.0 if d.freeze%2==0 else -1.0)*0.042*(float(d.freeze)/5.0)
		position += Vector3(sh,0,absf(sh))
	rotation.y = atan2(-d.face.x,-d.face.z)
	var wind:bool = d.state=="wind" and d.outcome==""
	var load:float = 1.0-float(d.left)/d.duration if wind else 0.0
	var fall := smoothstep(0.04,0.72,victory)
	var down := 1.0 if d.state=="break" else fall
	var lift := 0.0
	var breath:bool = d.move=="breath"
	var rush:bool = d.move=="swoop"
	var elapsed:int = d.duration-d.left if d.state=="recover" else 100
	var strike := 1.0-smoothstep(0,16,elapsed)
	var beat := sin(time*3.7)
	if wind and d.move=="landing": lift = smoothstep(0,0.58,load)*smoothstep(0,12,d.left)
	if wind and rush: lift = smoothstep(0,0.8,load)*smoothstep(0,6,d.left)*0.46
	if d.state=="shift": lift = sin(PI*d.left/d.duration)*0.52
	var fill := smoothstep(0.06,0.74,load) if breath else 0.0
	var release := smoothstep(0.82,1.0,load) if breath else 0.0
	var press := maxf(strike,release)
	if rush and wind: press = 1.0-smoothstep(0,6,d.left)
	var inhale := fill*(1.0-0.91*release)
	var brace := smoothstep(0.54,0.96,load) if breath else 0.0
	var tuck := maxf(smoothstep(0.41,0.81,load),strike) if rush else 0.0
	var heat := maxf(fill,strike if breath else 0.0)
	# Fold the neck over the planted hips instead of driving the snout through
	# the Warden. Anticipate the end of a dive, keeping the locked root untouched.
	var gap:float = d.ground(d.hero).distance_to(d.boss)
	var close := clampf(2.46-gap,0.0,1.38)
	if rush and wind:
		var end_gap:float = d.ground(d.hero).distance_to(d.destination)
		close = maxf(close,clampf(2.46-end_gap,0.0,1.38)*smoothstep(0.79,1.0,load))
	var jolt := art_reaction(d)
	chest.position.z = 0.53*close+0.10*jolt
	chest.position.y = lerpf(1.46+lift*1.39+0.29*inhale-0.16*press+0.048*beat+0.14*close,0.79,down)
	chest.rotation.x = lerpf(0.19*inhale-0.11*press-0.12*tuck+0.20*close,-0.26,down)+0.09*jolt
	ribs.position.z = 0.13*close
	ribs.scale = Vector3(1.0+0.21*inhale,1.0+0.045*inhale,1.0+0.08*inhale)
	# Distribute compression across the neck. The head ends at the original
	# chest-local target even when the Warden closes during a dive.
	var target := Vector3(0,1.08,-0.82+0.32*close)
	var previous := Vector3.ZERO
	for i in 3:
		var t := (i+1)/4.0
		var point := target*t+Vector3.BACK*sin(PI*t)*(.075*inhale+.082*close)
		skin.joints["neck"+str(i)].position = point-previous
		previous = point
	head.position = target-previous
	head.rotation.x = -0.23-inhale*0.19-0.1*press+0.16*jolt
	heat *= 1.0-fall
	jaw.rotation.x = -0.13-0.77*heat
	throat.scale = Vector3.ONE*(1.0+1.14*heat)
	membrane.set_shader_parameter("heat",heat)
	membrane.set_shader_parameter("second_phase",d.phase==2)
	focus_height = lerpf(0.55,chest.position.y,smoothstep(0,0.6,lift))
	var landing:bool = d.move=="landing" and elapsed<36
	var hold := maxf(brace,strike if breath or landing else 0.0)
	var walking:bool = d.state=="approach" and gap>2.45
	for i in 2:
		var side := 1.0 if i else -1.0
		wings[i].rotation.y = -side*lerpf(0.24+0.47*hold+0.82*tuck,1.04,smoothstep(0.24,0.95,victory))
		wings[i].rotation.z = side*lerpf(0.09+0.12*beat+0.21*inhale-0.16*hold+0.38*lift,-0.54,down)
		var fan:Node3D = skin.joints["fan_R" if i else "fan_L"]
		fan.rotation.y = -side*(.13*hold+.33*tuck+.08*beat)
		fan.rotation.z = side*(.14*lift-.11*hold)
		var step:float = side*sin(time*10) if walking else 0.0
		var hip:Vector3 = chest.transform*Vector3(side*0.49,-0.09,0.21)
		feet[i].position = Vector3(side*0.77,0.145+1.63*lift+0.22*maxf(0,step),-0.04+0.7*lift+0.29*step)
		var knee := hip.lerp(feet[i].position,0.46)+Vector3(side*0.33,0,0.55+0.21*strike)
		align_leg(thighs[i],hip,knee)
		align_leg(shins[i],knee,feet[i].position)
		var rear := feet[i+2]
		rear.position = Vector3(side*.91,.145+1.52*lift+.18*maxf(0,-step),1.32+.65*lift-.29*step)
		hip = chest.transform*Vector3(side*.37,-.14,.87)
		knee = hip.lerp(rear.position,.54)+Vector3(side*.22,0,-.36)
		align_leg(thighs[i+2],hip,knee)
		align_leg(shins[i+2],knee,rear.position)
	for i in tail.size():
		var lag := smoothstep(0.0,4.0,elapsed-i*1.2) if elapsed<16 else 0.0
		tail[i].rotation.y = 0.25*sin(time*2.1-i*0.48)*(1.0-tuck)+0.17*tuck*lag*sin(0.28*elapsed-i*0.64)
		tail[i].rotation.x = 0.094*cos(time*2.1-i*0.6)
		if landing:
			# A single wave travels from the planted hips to the tip.
			var phase := clampf((elapsed-1.65*i)/19.0,0.0,1.0)
			tail[i].rotation.y += 0.24*sin(TAU*phase)*sin(PI*phase)
			tail[i].rotation.x -= 0.092*sin(PI*phase)
	# Ash trails the actual displacement. A point-blank strike has no wake.
	wake.visible = rush and d.outcome=="" and not reduced and elapsed<18 and d.boss.distance_to(d.origin)>0.5
	if wake.visible:
		var t := elapsed/18.0
		for i in wake.get_child_count():
			var chip:Node3D = wake.get_child(i)
			var side := -1.0 if i%2 else 1.0
			var distance := minf(d.boss.distance_to(d.origin),0.35+i*0.29)
			chip.position = Vector3(side*(0.68+t*(1.1+0.34*cos(i))),0.09+(1.6+0.59*sin(i))*t*(1.0-t),distance)
			chip.rotation = Vector3(t*5.0,0,-side*(0.52+1.52*t))
			chip.scale = Vector3.ONE*(1.0-t*t)
	plume.visible = breath and d.furnace.burning>0 and elapsed<15
	if plume.visible:
		flame.set_shader_parameter("mouth",to_local(skin.joints.fx_mouth.global_position))
		flame.set_shader_parameter("reach",d.moves.breath.reach)
		flame.set_shader_parameter("spread",asin(d.width/d.moves.breath.reach))
		flame.set_shader_parameter("age",elapsed/15.0)
		flame.set_shader_parameter("parried",d.parry_open)
		flame.set_shader_parameter("guard",d.hero+Vector3.UP*1.22)
	skin.sync()
	var using_c := _ensure_custom_dragon(d.encounter.id)
	for sm in star_meshes:
		sm.visible = not using_c
	for ch in get_children():
		if ch is MeshInstance3D and ch != plume and ch != contact_shadow:
			ch.visible = not using_c
	if contact_shadow and contact_shadow_mat:
		contact_shadow.visible = not reduced
		if contact_shadow.visible:
			var sc_d := lerpf(1.0,0.72,clampf(lift,0.0,1.0))
			contact_shadow.scale = Vector3(sc_d,1.0,sc_d * 1.15)
			contact_shadow_mat.albedo_color.a = lerpf(0.64,0.34,clampf(lift,0.0,1.0))
	if using_c:
		if storm_horns: storm_horns.visible = false
		if kirin_antlers: kirin_antlers.visible = false
		if kirin_mane: kirin_mane.visible = false
	else:
		if storm_horns: storm_horns.visible = (b_id == "storm")
		if kirin_antlers: kirin_antlers.visible = (b_id == "kirin")
		if kirin_mane: kirin_mane.visible = (b_id == "kirin")
	if using_c:
		var dt_c := clampf((time - last_anim_t) if last_anim_t >= 0.0 else (1.0 / 60.0),0.004,0.05)
		last_anim_t = time
		var enrage_w := 1.0 if d.phase == 2 else 0.0
		var fl_w := (float(d.boss_flash) / 5.0) if (d.boss_flash > 0 and d.outcome == "") else 0.0
		var is_down:bool = (d.state in ["break","stun"]) or d.outcome == "won"
		var rel_h:Vector3 = d.hero - d.boss
		rel_h.y = 0.0
		var stag_s := clampf(rel_h.normalized().dot(global_transform.basis.x.normalized()),-1.0,1.0) if (rel_h.length_squared() > 0.001 and global_transform.basis.x.length_squared() > 0.001) else 0.0
		var antic_d := smoothstep(0.08,0.80,load) if wind else 0.0
		var defeat_d := smoothstep(0.05,0.95,victory) if d.outcome == "won" else 0.0
		var rn:Node3D = custom_rig.root
		for gm in custom_rig.glow_mats:
			var m := gm as StandardMaterial3D
			m.emission_energy_multiplier = clampf(float(m.get_meta("base_en",1.0)) * (1.0 + 0.35 * enrage_w + 0.85 * fl_w),0.55,1.85)
		if _step_drake_anim(custom_rig,d,dt_c,victory):
			rn.position = Vector3(stag_s * 0.14 * fl_w,(0.52 * antic_d if d.state == "wind" and d.move == "landing" else 0.0) - 0.12 * fl_w,0.24 * fl_w)
			rn.rotation = Vector3(-0.18 * fl_w,0.0,0.08 * fl_w + stag_s * 0.16 * fl_w)
		else:
			rn.position = Vector3(stag_s * 0.14 * fl_w,0.08 * sin(time * 2.4) + (0.65 * antic_d if d.state == "wind" and d.move == "landing" else (-0.28 - 0.18 * defeat_d if is_down else 0.0)) - 0.14 * fl_w,0.28 * fl_w)
			rn.rotation = Vector3(-0.22 * fl_w + 0.16 * antic_d + (-0.26 - 0.16 * defeat_d if is_down else 0.0),0.0,0.08 * fl_w + stag_s * 0.16 * fl_w)
			var flap := sin(time * (4.6 if d.phase == 2 else (1.4 if is_down else 3.2)))
			_set_cr_bone("wing_l_0",Vector3(0.14 * flap,-0.16,-(0.45 * flap + (0.48 if is_down else 0.12))))
			_set_cr_bone("wing_l_1",Vector3(0.08 * flap,0.0,-0.32 * flap))
			_set_cr_bone("wing_r_0",Vector3(0.14 * flap,0.16,(0.45 * flap + (0.48 if is_down else 0.12))))
			_set_cr_bone("wing_r_1",Vector3(0.08 * flap,0.0,0.32 * flap))
			_set_cr_bone("neck_0",Vector3(0.10 * sin(time * 2.6) - 0.24 * fl_w + (0.28 if is_down else 0.0),0.08 * cos(time * 1.9),0.0))
			_set_cr_bone("neck_1",Vector3(-0.08 * sin(time * 2.6) - 0.20 * fl_w,0.08 * sin(time * 1.9),0.0))
			_set_cr_bone("jaw",Vector3(-0.52 if (d.state == "wind" or plume.visible or fl_w > 0.2) else -0.10,0.0,0.0))
			for ti in 3:
				_set_cr_bone("tail_" + str(ti),Vector3(0.06 * sin(time * 3.0 - float(ti) * 0.6),0.22 * sin(time * 2.4 - float(ti) * 0.6),0.0))
