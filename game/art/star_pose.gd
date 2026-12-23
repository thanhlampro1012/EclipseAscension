extends Node3D
const StarSkin = preload("res://game/art/star_skin.gd")
const Arsenal3D = preload("res://game/art/arsenal_3d.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const AnimeAssets = preload("res://game/art/anime_assets.gd")
const AnimeAvatar = preload("res://game/art/anime_avatar.gd")
# Retarget display geometry only. Units are local to Vessel, including for the 1.58x Knight.
# The existing animation owns both grips and the soles. Extra length goes above the knees.
const HERO_RISE := 0.185
# Các đối thủ này dùng bộ StarKnight / StarEmpress / StarDrake dựng tay thay cho mẫu ghép khối.
const SCULPTED := ["knight","shogun","construct","titan","archon","behemoth","kirin","dragon","storm","empress"]
const KNIGHT_RISE := 0.284

static func span(part:Node3D,a:Vector3,b:Vector3,length:float,width:float):
	part.position = a
	part.basis = Basis(Quaternion(Vector3.DOWN,a.direction_to(b)))
	part.scale = Vector3(width,a.distance_to(b)/length,width)

static func lengthen(joints:Dictionary,enemy:bool,dual:bool,flex:=Vector2.ZERO,brace:=0.0,style_mode:=0):
	# style_mode: 0 = lithe 3D anime hero / classic knight, 1 = petite/lithe anime rival boss, 2 = colossal titan boss
	var rise := KNIGHT_RISE if enemy else HERO_RISE
	var width := (0.94 if style_mode==1 else (1.22 if style_mode==2 else 1.145)) if enemy else 1.0
	var limb_slim := (0.87 if style_mode==1 else (1.16 if style_mode==2 else 1.0)) if enemy else 1.0
	var hip := rise*0.62
	var body:Node3D = joints.spine
	var base := body.transform
	body.position += Vector3.UP*hip
	body.scale = Vector3(width,1.0+(rise-hip)/0.747,width)
	for id in ["head","crown","mantle","wings"]:
		if not joints.has(id): continue
		var item:Node3D = joints[id]
		item.position = body.transform*(base.affine_inverse()*item.position)
		var head_s := (1.04 if style_mode==1 else 1.11) if enemy else 1.0
		item.scale *= head_s if id=="head" else width
	for i in 5:
		var flap:Node3D = joints["hem"+str(i)]
		var s := i-2
		flap.scale = Vector3(width,1.0+hip*0.83,width)
		flap.position = body.transform*Vector3(s*0.071,0.071,0.108-0.022*absf(s))-flap.basis*Vector3(-s*0.022,-0.414,-0.172)
	for side in [-1,1]:
		var id := "_R" if side>0 else "_L"
		var arm:Node3D = joints["arm"+id]
		var fore:Node3D = joints["elbow"+id]
		var hand:Node3D = joints["hand_L" if side<0 and not dual else "grip"+id]
		var sh_x := (0.225 if style_mode==1 else (0.278 if style_mode==2 else 0.259)) if enemy else 0.194
		var shoulder := body.transform*Vector3(sh_x*side,0.46,0)
		var shift := shoulder-arm.position
		# Keep the free hand loose. The hand on a weapon stays at the gameplay socket.
		if side<0 and not dual: hand.position += shift*0.32
		var elbow := fore.position+shift*0.49
		var fold:float = flex.x if side<0 else flex.y
		if fold>0.0:
			# Bend outward and down as the wrist draws in. Preserve the hand socket.
			var axis := shoulder.direction_to(hand.position)
			var pole := body.basis*Vector3(side*0.78,-0.64,0.33)
			var bend := (pole-axis*axis.dot(pole)).normalized()
			var bent := shoulder.lerp(hand.position,0.48)+bend*(0.19*fold)
			elbow = elbow.lerp(bent,smoothstep(0,0.22,fold))
		span(arm,shoulder,elbow,0.30,width*limb_slim)
		span(fore,elbow,hand.position,0.32,width*limb_slim*(1.12 if enemy and style_mode!=1 else 1.0))
		var thigh:Node3D = joints["thigh"+id]
		var calf:Node3D = joints["knee"+id]
		var boot:Node3D = joints["foot"+id]
		var top := thigh.position+Vector3.UP*hip
		top.x = side*((0.105 if style_mode==1 else 0.132) if enemy else 0.086)
		var knee := calf.position+Vector3.UP*hip*0.47
		if brace>0.001:
			# Analytical 2-bone leg IK keeps both boots 100% locked while hips drop into a combat brace.
			var l1 := 0.46+hip*0.53
			var l2 := 0.401+hip*0.47
			var leg_vec := boot.position-top
			var dist := clampf(leg_vec.length(),0.18,l1+l2-0.004)
			var leg_dir := leg_vec.normalized()
			var along := (l1*l1-l2*l2+dist*dist)/(2.0*dist)
			var k_rad := sqrt(maxf(0.0,l1*l1-along*along))
			var k_pole := Vector3(side*0.32,0.08,-0.94).slide(leg_dir).normalized()
			var ik_knee := top+leg_dir*along+k_pole*k_rad
			knee = knee.lerp(ik_knee,brace)
		var girth := (0.92 if style_mode==1 else (1.34 if style_mode==2 else 1.25)) if enemy else 1.0
		span(thigh,top,knee,0.46,girth)
		span(calf,knee,boot.position,0.401,girth)
		boot.scale = Vector3(width,1,width)

# Bind the Blender skin to display bones on the existing animation skeleton.
# Rigid panels need independent lengths. Appending their bones leaves all source
# tracks, rest positions, sockets and the attack clock intact.
var joints := {}
var visual := {}
var indices := {}
var secondary := {}
var rig:Skeleton3D
var face:ShaderMaterial
var dash_outline:ShaderMaterial
var enemy:bool
var outline_enabled := true
var ink := ShaderMaterial.new()
var edged:Array[ShaderMaterial] = []
var outlined := false
var palette := {}
var hero_bodies := {}
var active_model_key := "AnimeHeroine"
const HERO_MODELS := [
	"AnimeHeroine", # 0: Tinh Vệ
	"HeroRonin",    # 1: Huyết Kiếm (Male Anime Swordsman)
	"HeroValkyrie", # 2: Thiên Vũ (Twin-Tail Armored Valkyrie)
	"HeroShadow",   # 3: Ảnh Sát (Wolf-Cut Oversized-Scarf Shinobi)
	"AnimeHeroine", # 4: Băng Nguyệt (Flowing Frost-Moon Swordstress)
	"HeroShadow",   # 5: Viêm Vương (Blazing Shinobi Sovereign)
	"HeroValkyrie", # 6: Thiên Dực (Six-Winged Valkyrie Seraph)
	"HeroRonin"     # 7: Ma Hoàng (Abyssal Male Demon Monarch)
]
var extra_weapons:Array[Node3D] = []
var back_crests:Array[Node3D] = []
var flight_wings:Node3D
var anime_streamers:Array[Node3D] = []
var shogun_gear:Array[Node3D] = []
var construct_gear:Array[Node3D] = []
var kitsune_gear:Array[Node3D] = []
var duelist_gear:Array[Node3D] = []
var titan_gear:Array[Node3D] = []
var applied_hero := -1
var applied_boss := ""
var last_flash := false
var last_aura := -1.0
var smooth_duel_id := 0
var last_smooth_tick := -1
var last_lobby_t := -1.0
var smooth_cache := {}
var last_world_pos := Vector3.ZERO
var last_world_vel := Vector3.ZERO
var last_actor_yaw := 0.0
var hair_disp := Vector3.ZERO
var hair_vel := Vector3.ZERO
var was_airborne := false
var land_squash := 0.0
var custom_avatars := {}
var active_avatar:AnimeAvatar = null
var avatar_revision := -1
var assets = null

func _get_assets():
	if assets != null: return assets
	if get_parent() != null and get_parent().get_parent() != null:
		var a = get_parent().get_parent().get("assets")
		if a != null:
			assets = a
			return assets
	return null

func _process(_dt:float):
	var camera := get_viewport().get_camera_3d()
	var active:bool = outline_enabled and not get_parent().reduced and is_visible_in_tree() and camera!=null
	if active: active = global_position.distance_squared_to(camera.global_position)<121.0
	if active==outlined: return
	outlined = active
	for material in edged: material.next_pass = ink if active else null

func bone_id(id:String) -> String:
	# Godot appends a suffix when the wing mesh and joint share a glTF name.
	return "wings" if id=="wings_2" else id

func setup(actor):
	enemy = actor.enemy
	ink.shader = preload("res://game/art/star_ink.gdshader")
	if not enemy:
		dash_outline = ShaderMaterial.new()
		dash_outline.shader = preload("res://game/art/dash_outline.gdshader")
	rig = actor.pair.bones
	var scene:PackedScene = load("res://game/assets/knight/StarKnight.glb" if enemy else "res://game/assets/warden/AnimeHeroine.glb")
	var detail:Texture2D = load("res://game/assets/knight/StarKnight.png" if enemy else "res://game/assets/warden/AnimeHeroine.png")
	var source := scene.instantiate()
	var bind:Skeleton3D = source.find_children("*","Skeleton3D",true,false)[0]
	for i in bind.get_bone_count():
		var id := bone_id(bind.get_bone_name(i))
		if id in ["root","pelvis","chest_lock","fx_base","fx_tip"]: continue
		var index := rig.add_bone("star_"+id)
		indices[id] = index
		var parent := String(bind.get_bone_name(bind.get_bone_parent(i)))
		var rest := bind.get_bone_global_rest(i)
		if parent not in ["root","pelvis"]:
			secondary[id] = [parent,bind.get_bone_rest(i)]
		rig.set_bone_rest(index,rest)
		var part := Node3D.new()
		part.name = id
		add_child(part)
		joints[id] = part
	var local_pal := {}
	for mesh in source.find_children("*","MeshInstance3D",true,false):
		var skin:Skin = mesh.skin.duplicate()
		for i in skin.get_bind_count():
			var id := bone_id(skin.get_bind_name(i))
			if indices.has(id): skin.set_bind_name(i,"star_"+id)
		mesh.skin = skin
		for i in mesh.mesh.get_surface_count():
			var slot:String = mesh.mesh.surface_get_material(i).resource_name
			if not local_pal.has(slot):
				var mat := ShaderMaterial.new()
				if slot=="face":
					mat.shader = StarSkin.surface(true,local_pal)
					mat.set_shader_parameter("detail",detail)
					mat.set_shader_parameter("skinned",true)
					face = mat
				else:
					mat.shader = StarSkin.surface(false,local_pal)
					mat.set_shader_parameter("detail",detail)
					mat.set_shader_parameter("hair",slot=="hair")
					mat.set_shader_parameter("silk",slot=="silk")
					mat.set_shader_parameter("skin",slot=="skin")
					mat.set_shader_parameter("enemy",enemy)
					edged.append(mat)
				local_pal[slot] = mat
			mesh.set_surface_override_material(i,local_pal[slot])
		visual[String(mesh.name)] = mesh
		mesh.owner = null
		mesh.get_parent().remove_child(mesh)
		add_child(mesh)
		mesh.skeleton = mesh.get_path_to(rig)
	palette = local_pal
	if not enemy and visual.has("body"):
		hero_bodies["AnimeHeroine"] = {"body":visual.body,"palette":local_pal,"face":face}
		active_model_key = "AnimeHeroine"
	source.free()
	var arsenal := Arsenal3D.new()
	if not enemy:
		extra_weapons = [
			arsenal.build_greatsword(joints.grip_R),
			arsenal.build_spear(joints.grip_R),
			arsenal.build_scythe(joints.grip_R),
			arsenal.build_staff(joints.grip_R),
			arsenal.build_chakram(joints.grip_R)
		]
		back_crests = arsenal.build_back_crests(joints.crown)
		flight_wings = arsenal.build_flight_wings(joints.spine)
		anime_streamers = []
	else:
		shogun_gear = arsenal.build_shogun_regalia(joints.head,joints.spine,joints.grip_R)
		construct_gear = arsenal.build_construct_regalia(joints.head,joints.spine,joints.grip_R,joints.hand_L)
		kitsune_gear = arsenal.build_kitsune_regalia(joints.head,joints.spine,joints.grip_R)
		duelist_gear = arsenal.build_duelist_regalia(joints.head,joints.spine,joints.grip_R,joints.hand_L)
		titan_gear = arsenal.build_titan_regalia(joints.head,joints.spine,joints.grip_R)
	arsenal.free()

func ensure_hero_model(model_key:String):
	if enemy or hero_bodies.has(model_key): return
	var glb_path := "res://game/assets/warden/"+model_key+".glb"
	var png_path := "res://game/assets/warden/"+model_key+".png"
	if not ResourceLoader.exists(glb_path): return
	var scene:PackedScene = load(glb_path)
	var detail:Texture2D = load(png_path if ResourceLoader.exists(png_path) else "res://game/assets/warden/AnimeHeroine.png")
	var source := scene.instantiate()
	var local_pal := {}
	var local_face:ShaderMaterial = null
	var body_mesh:MeshInstance3D = null
	for mesh in source.find_children("*","MeshInstance3D",true,false):
		if String(mesh.name)!="body": continue
		var skin:Skin = mesh.skin.duplicate()
		for i in skin.get_bind_count():
			var id := bone_id(skin.get_bind_name(i))
			if indices.has(id): skin.set_bind_name(i,"star_"+id)
		mesh.skin = skin
		for i in mesh.mesh.get_surface_count():
			var slot:String = mesh.mesh.surface_get_material(i).resource_name
			if not local_pal.has(slot):
				var mat := ShaderMaterial.new()
				if slot=="face":
					mat.shader = StarSkin.surface(true,local_pal)
					mat.set_shader_parameter("detail",detail)
					mat.set_shader_parameter("skinned",true)
					local_face = mat
				else:
					mat.shader = StarSkin.surface(false,local_pal)
					mat.set_shader_parameter("detail",detail)
					mat.set_shader_parameter("hair",slot=="hair")
					mat.set_shader_parameter("silk",slot=="silk")
					mat.set_shader_parameter("skin",slot=="skin")
					mat.set_shader_parameter("enemy",false)
					if outlined: mat.next_pass = ink
					edged.append(mat)
				local_pal[slot] = mat
			mesh.set_surface_override_material(i,local_pal[slot])
		mesh.owner = null
		mesh.get_parent().remove_child(mesh)
		add_child(mesh)
		mesh.skeleton = mesh.get_path_to(rig)
		mesh.visible = false
		body_mesh = mesh
		break
	source.free()
	if body_mesh:
		hero_bodies[model_key] = {"body":body_mesh,"palette":local_pal,"face":local_face}

func apply_hero_style(hero_id:int):
	if enemy or applied_hero==hero_id: return
	applied_hero = hero_id
	var idx := clampi(hero_id,0,HeroSpec.COUNT-1)
	var m_key:String = HERO_MODELS[idx]
	ensure_hero_model(m_key)
	if hero_bodies.has(m_key):
		var was_dash:bool = visual.has("body") and visual.body.material_overlay==dash_outline
		for k in hero_bodies:
			var b:MeshInstance3D = hero_bodies[k].body
			b.visible = (k==m_key)
			if k!=m_key: b.material_overlay = null
		active_model_key = m_key
		visual.body = hero_bodies[m_key].body
		palette = hero_bodies[m_key].palette
		face = hero_bodies[m_key].face
		if was_dash: visual.body.material_overlay = dash_outline
	var st:Array = HeroSpec.STYLES[idx]
	if palette.has("hair"): palette.hair.set_shader_parameter("tint_mul",st[0])
	if palette.has("silk"): palette.silk.set_shader_parameter("tint_mul",st[1])
	if palette.has("steel"): palette.steel.set_shader_parameter("tint_mul",st[2])
	if face:
		face.set_shader_parameter("iris_tint",st[3])
		face.set_shader_parameter("male_face",m_key=="HeroRonin")
	last_aura = -1.0
	var reg = _get_assets()
	var live_clean:bool = (reg != null and reg.clean_robot_gear) and get_parent() != null and get_parent().get_parent() != null and (get_parent().get_parent().get("live_wide_default") == true)
	for i in back_crests.size():
		back_crests[i].visible = (not live_clean) and (hero_id==i+1)

func show_dash(active:bool):
	if active_avatar != null: return
	var body:MeshInstance3D = visual.body
	if active!=(body.material_overlay==dash_outline):
		body.material_overlay = dash_outline if active else null

func _set_legacy_visible(vis:bool):
	for k in visual:
		if visual[k] is Node3D:
			visual[k].visible = vis
	for k in hero_bodies:
		if hero_bodies[k].has("body") and hero_bodies[k].body:
			hero_bodies[k].body.visible = vis and (k == active_model_key)
	if not vis:
		for arr in [extra_weapons,back_crests,shogun_gear,construct_gear,kitsune_gear,duelist_gear,titan_gear]:
			for item in arr:
				if item: item.visible = false
		if flight_wings: flight_wings.visible = false

func _boss_local_height(boss_id:String) -> float:
	# Wave 7B-1: Compensate for vessel.gd per-boss node scale (0.86..2.22) so EVERY boss hits true imposing world meters vs Hero (1.72m)!
	match boss_id:
		"fox": return 2.16       # 2.16 * 0.86 = 1.86m Kitsune Spirit Sovereign (fixed from 0.89m!)
		"duelist": return 2.04   # 2.04 * 0.94 = 1.92m Astral Silver Blade-Mistress (fixed from 1.05m!)
		"shogun": return 2.47    # 2.47 * 1.02 = 2.52m Crimson Demon Shogun (fixed from 1.35m!)
		"knight": return 1.70    # 1.70 * 1.58 = 2.69m Fallen Eclipse Paladin
		"archon": return 1.93    # 1.93 * 1.58 = 3.05m Seraphic Judgment Archon
		"construct": return 1.74 # 1.74 * 1.88 = 3.27m Gilded Celestial Mecha
		"kirin": return 2.28     # 2.28 * 1.58 = 3.60m Antler-Storm Warlord (Ref #6)
		"behemoth": return 2.50  # 2.50 * 1.58 = 3.95m Shattered-Planet Rift Titan (Ref #4)
		"titan": return 2.10     # 2.10 * 2.22 = 4.66m Colossal Ancient Sovereign
		_: return 1.70           # 2.69m default Dark Fantasy Boss

func prewarm_hero_avatars(hero_ids:Array):
	if enemy: return
	var reg = _get_assets()
	if reg == null: return
	if reg.revision != avatar_revision:
		for k in custom_avatars:
			var av_old = custom_avatars[k]
			if av_old and is_instance_valid(av_old): av_old.queue_free()
		custom_avatars.clear()
		active_avatar = null
		avatar_revision = reg.revision
	# Keep cache bounded to at most 4 VRM avatars so VRAM never bloats during squad swaps!
	var keep_paths:Array[String] = []
	for hid in hero_ids:
		var p:String = reg.hero_path_for(int(hid))
		if p != "" and p not in keep_paths:
			keep_paths.append(p)
	for k in custom_avatars.keys():
		if custom_avatars.size() <= 3: break
		if k not in keep_paths and custom_avatars[k] != active_avatar:
			var old_av = custom_avatars[k]
			custom_avatars.erase(k)
			if old_av and is_instance_valid(old_av): old_av.queue_free()
	for p in keep_paths:
		if not custom_avatars.has(p):
			var av := AnimeAvatar.new()
			av.assets = reg
			add_child(av)
			if av.load_from_path(p,false,1.72):
				av.visible = false
				custom_avatars[p] = av
			else:
				av.queue_free()
				custom_avatars[p] = null

func sync_custom_avatar(d) -> bool:
	var reg = _get_assets()
	if reg == null:
		return false
	var had_avatar:bool = active_avatar != null
	if reg.revision != avatar_revision:
		for k in custom_avatars:
			var av:AnimeAvatar = custom_avatars[k]
			if av and is_instance_valid(av): av.queue_free()
		custom_avatars.clear()
		active_avatar = null
		avatar_revision = reg.revision
	var desired := ""
	if not enemy: desired = reg.hero_path_for(d.hero_id)
	elif d.encounter.id in ["duelist","fox"]:
		# Hai kỳ thủ cỡ người dùng dáng nhân vật thật, tô lại bằng màu và phụ kiện riêng.
		desired = reg.hero_path_for(1 if d.encounter.id=="duelist" else 2)
		if desired=="": desired = reg.boss_path_for(d.encounter.id)
	elif d.encounter.id not in SCULPTED: desired = reg.boss_path_for(d.encounter.id)
	var cache_key:String = (d.encounter.id + "|" + desired) if enemy else desired
	if desired != "":
		if not custom_avatars.has(cache_key):
			# Evict least-needed avatar if hero cache exceeds 4 entries
			if not enemy and custom_avatars.size() >= 4:
				for old_k in custom_avatars.keys():
					if old_k != cache_key and custom_avatars[old_k] != active_avatar:
						var drop_av = custom_avatars[old_k]
						custom_avatars.erase(old_k)
						if drop_av and is_instance_valid(drop_av): drop_av.queue_free()
						break
			var av := AnimeAvatar.new()
			av.assets = reg
			add_child(av)
			var target_h := _boss_local_height(d.encounter.id) if enemy else 1.72
			if av.load_from_path(desired,enemy,target_h):
				if enemy:
					av.apply_boss_theme(d.encounter.id)
				custom_avatars[cache_key] = av
			else:
				av.queue_free()
				custom_avatars[cache_key] = null
		var picked = custom_avatars[cache_key]
		if picked is AnimeAvatar:
			if active_avatar == picked and picked.visible:
				if enemy and active_avatar.applied_boss_id != d.encounter.id:
					active_avatar.apply_boss_theme(d.encounter.id)
				return true
			for k in custom_avatars:
				var it = custom_avatars[k]
				if it is AnimeAvatar: it.visible = (k == cache_key)
			active_avatar = picked
			if enemy and active_avatar.applied_boss_id != d.encounter.id:
				active_avatar.apply_boss_theme(d.encounter.id)
			_set_legacy_visible(false)
			return true
	if had_avatar or active_avatar != null:
		for k in custom_avatars:
			var it = custom_avatars[k]
			if it is AnimeAvatar: it.visible = false
		active_avatar = null
		_set_legacy_visible(true)
		applied_hero = -1
		applied_boss = ""
	return false

func follow(actor,d,live_time:=-1.0):
	if sync_custom_avatar(d):
		active_avatar.update_avatar(actor,d,live_time,outline_enabled)
		return
	var did:int = d.get_instance_id()
	var reset_smooth:bool = (did!=smooth_duel_id) or (d.ticks==0 and last_smooth_tick>0) or (d.ticks>0 and (d.ticks<last_smooth_tick or d.ticks-last_smooth_tick>3))
	if reset_smooth:
		smooth_duel_id = did
		last_smooth_tick = -1
		last_lobby_t = -1.0
		smooth_cache.clear()
		last_world_pos = actor.position
		last_world_vel = Vector3.ZERO
		last_actor_yaw = actor.rotation.y
		hair_disp = Vector3.ZERO
		hair_vel = Vector3.ZERO
		was_airborne = false
		land_squash = 0.0
	var tick_advanced:bool = (d.ticks>last_smooth_tick) if d.ticks>0 else (live_time>0.0 and not is_equal_approx(live_time,last_lobby_t))
	var anim_t:float = (live_time if (d.ticks==0 and live_time>=0.0) else float(d.ticks)/60.0)
	if tick_advanced:
		var dt_s := clampf((live_time-last_lobby_t) if (d.ticks==0 and last_lobby_t>=0.0) else (1.0/60.0),0.004,0.05)
		var cur_vel:Vector3 = (actor.position-last_world_pos)/dt_s
		if cur_vel.length()>28.0: cur_vel = Vector3.ZERO
		var local_vel:Vector3 = actor.basis.inverse()*cur_vel
		var local_acc:Vector3 = actor.basis.inverse()*((cur_vel-last_world_vel)/dt_s)
		var yaw_v:float = clampf(angle_difference(last_actor_yaw,actor.rotation.y)/dt_s,-14.0,14.0)
		# True 2nd-order underdamped spring for lifelike hair/cloth inertia & natural breeze sway!
		var breeze := Vector3(0.08*sin(anim_t*1.9),0.04*cos(anim_t*2.4),0.06+0.05*sin(anim_t*1.3))
		var target_disp := Vector3(
			clampf(-local_vel.x*0.048-local_acc.x*0.006+yaw_v*0.055,-0.52,0.52),
			clampf(-local_vel.y*0.045-local_acc.y*0.005,-0.45,0.48),
			clampf(-local_vel.z*0.065-local_acc.z*0.008,-0.25,0.68)
		)+breeze
		var k_sp := 36.0
		var c_dp := 7.6
		hair_vel += ((target_disp-hair_disp)*k_sp-hair_vel*c_dp)*dt_s
		hair_disp += hair_vel*dt_s
		hair_disp = Vector3(clampf(hair_disp.x,-0.62,0.62),clampf(hair_disp.y,-0.52,0.52),clampf(hair_disp.z,-0.32,0.78))
		if not enemy:
			var is_air:bool = d.hero.y>0.08
			if was_airborne and not is_air and d.outcome=="":
				land_squash = 1.0
			was_airborne = is_air
			if land_squash>0.001:
				land_squash = maxf(0.0,land_squash-dt_s*5.8)
		last_world_pos = actor.position
		last_world_vel = cur_vel
		last_actor_yaw = actor.rotation.y
	var body:Transform3D = actor.torso.transform
	if actor.pair.model.visible:
		var root_to_rig:Transform3D = actor.global_transform.affine_inverse()*rig.global_transform
		for id in joints:
			if id=="grip_L" or secondary.has(id): continue
			var pose := root_to_rig*rig.get_bone_global_pose(rig.find_bone(id))
			joints[id].transform = pose.orthonormalized()
	else:
		joints.spine.transform = body
		joints.head.transform = body.translated_local(Vector3(0,0.752,-0.024))
		joints.crown.transform = body*actor.crown.transform
		joints.mantle.transform = body*actor.mantle.transform
		if enemy: joints.wings.transform = body*actor.wings.transform
		for i in 5:
			joints["hem"+str(i)].transform = joints.mantle.transform*actor.strips[i].transform
		for i in 2:
			var side := "_L" if i==0 else "_R"
			var arm:Transform3D = body*actor.arms[i].transform
			joints["arm"+side].transform = arm
			joints["elbow"+side].transform = arm.translated_local(Vector3.DOWN*0.3)
			joints["thigh"+side].transform = actor.legs[i].transform
			joints["knee"+side].transform = actor.legs[i].transform*actor.knees[i].transform
			joints["foot"+side].transform = joints["knee"+side].transform*actor.ankles[i].transform
			if i==0: joints.hand_L.transform = arm.translated_local(Vector3.DOWN*0.62)
	var right:Node3D = actor.twins[1] if actor.dual else actor.sword
	joints.grip_R.global_transform = right.global_transform
	if actor.dual: joints.grip_L.global_transform = actor.twins[0].global_transform
	for side in ["_L","_R"]:
		var leg:Node3D = joints["thigh"+side]
		leg.position.y += 0.036
		joints["elbow"+side].position += joints.spine.basis.x*(1 if side=="_R" else -1)*(-0.009 if enemy else -0.041)
		# Start the retarget from the fitted shoulder, not the old wide pauldron.
		joints["arm"+side].position = joints.spine.transform*Vector3((0.259 if enemy else 0.204)*(1 if side=="_R" else -1),0.46,0)
	var impulse := -1.0
	var brace_ik := 0.0
	var flex_override:Vector2 = actor.elbow_flex
	var style_mode := 0
	if enemy:
		var bid:String = d.encounter.id
		if bid in ["fox","duelist","shogun"]: style_mode = 1 if bid in ["fox","duelist"] else 0
		elif bid=="titan": style_mode = 2
		# Living anti-stiffness Boss breathing, predatory prowl sway & head-tracking toward player!
		if d.outcome=="" and (d.ticks>0 or live_time>0.0):
			var t_b := anim_t*4.5
			if d.state in ["approach","recover","link"] and not actor.pair.model.visible:
				var prowl := 0.068 if bid in ["fox","duelist","shogun"] else 0.042
				joints.spine.position.y += 0.015*sin(t_b)
				joints.spine.rotate_object_local(Vector3.UP,prowl*sin(t_b*0.72))
				joints.spine.rotate_object_local(Vector3.BACK,0.032*cos(t_b*0.72))
				joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))
				var to_hero:Vector3 = (d.ground(d.hero)-d.boss).normalized()
				var look_yaw := clampf(angle_difference(actor.rotation.y,atan2(-to_hero.x,-to_hero.z)),-0.52,0.52)
				joints.head.rotate_object_local(Vector3.UP,look_yaw*0.78)
				joints.head.rotate_object_local(Vector3.RIGHT,0.032*sin(t_b))
				flex_override = Vector2(maxf(flex_override.x,0.18),maxf(flex_override.y,0.14))
		# Directional physical knockback flinch when Boss takes hits (boss_flash > 0) + hit-stop shudder!
		if d.boss_flash>0 and d.outcome=="":
			var fl_w := float(d.boss_flash)/5.0
			joints.spine.position += Vector3(0.0,-0.024*fl_w,0.068*fl_w)
			joints.spine.rotate_object_local(Vector3.RIGHT,0.13*fl_w)
			joints.spine.rotate_object_local(Vector3.UP,0.15*fl_w*(1.0 if d.landed%2==0 else -1.0))
			joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))
			joints.head.rotate_object_local(Vector3.RIGHT,0.09*fl_w)
		if d.freeze>0 and d.outcome=="" and d.action not in ["hurt","parry"]:
			var sh := (1.0 if d.freeze%2==0 else -1.0)*0.036*(float(d.freeze)/5.0)
			joints.spine.position += Vector3(sh,0.0,absf(sh)*0.85)
		# Distinct boss recoil on successful parry & heavy stagger crouch on armor break.
		if d.parry_open and d.state=="recover" and d.outcome=="":
			var p_age:float = float(d.duration-d.left)
			if p_age<15.0:
				var jolt := 1.0-smoothstep(0.0,15.0,p_age)
				joints.spine.position += Vector3(0.02*jolt,-0.04*jolt,0.055*jolt)
				joints.spine.rotate_object_local(Vector3.RIGHT,0.16*jolt)
				joints.spine.rotate_object_local(Vector3.UP,-0.24*jolt)
				joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))
				brace_ik = 0.65*jolt
		elif d.state=="break" and d.outcome=="":
			var b_w := smoothstep(0.0,8.0,float(d.duration-d.left))*smoothstep(0.0,16.0,float(d.left))
			joints.spine.position += Vector3(0.0,-0.095*b_w,0.04*b_w)
			joints.head.rotate_object_local(Vector3.RIGHT,-0.24*b_w)
			brace_ik = 0.85*b_w
	else:
		# Four distinct combat silhouettes: true parry clash brace (Ảnh 2), chip guard, whiffed parry, and Q Poster Frame (Ảnh 5).
		var clash := 0.0
		if d.action=="parry" and d.parry_open and d.outcome=="":
			var c_age:int = d.duration-d.left
			if c_age>=0 and c_age<d.age and c_age<15:
				clash = 1.0-smoothstep(0.0,15.0,float(c_age))
		if clash>0.001:
			joints.spine.position += Vector3(-0.038*clash,-0.115*clash,0.068*clash)
			joints.spine.rotate_object_local(Vector3.UP,0.56*clash)
			joints.spine.rotate_object_local(Vector3.RIGHT,-0.17*clash)
			joints.spine.rotate_object_local(Vector3.BACK,-0.08*clash)
			joints.thigh_L.position += Vector3(-0.018*clash,-0.105*clash,0.055*clash)
			joints.thigh_R.position += Vector3(0.018*clash,-0.105*clash,0.055*clash)
			joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))
			joints.head.rotate_object_local(Vector3.UP,-0.48*clash)
			joints.head.rotate_object_local(Vector3.RIGHT,0.14*clash)
			joints.crown.transform = joints.spine.transform*actor.crown.transform
			joints.mantle.transform = joints.spine.transform*actor.mantle.transform
			for i in 5:
				joints["hem"+str(i)].transform = joints.mantle.transform*actor.strips[i].transform
			if not actor.dual:
				joints.hand_L.position = joints.spine.transform*Vector3(-0.06,0.22,-0.25)
			flex_override = Vector2(maxf(flex_override.x,0.65*clash),maxf(flex_override.y,0.85*clash))
			brace_ik = clash
		elif d.guard and not d.parry_open and d.outcome=="":
			var g_brace := 0.55
			joints.spine.position += Vector3(0.0,-0.052*g_brace,0.03*g_brace)
			joints.spine.rotate_object_local(Vector3.UP,0.26*g_brace)
			joints.thigh_L.position.y -= 0.048*g_brace
			joints.thigh_R.position.y -= 0.048*g_brace
			joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))
			joints.head.rotate_object_local(Vector3.UP,-0.22*g_brace)
			brace_ik = g_brace
		elif d.action=="parry" and not d.parry_open and not d.guard:
			var limit_t := 13.0 if d.assist else 9.0
			if d.age>limit_t:
				var whiff := sin(clampf((float(d.age)-limit_t)/(19.0-limit_t),0.0,1.0)*PI)
				joints.spine.rotate_object_local(Vector3.UP,-0.28*whiff)
				joints.spine.rotate_object_local(Vector3.BACK,0.09*whiff)
				joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))

		# Recoil & damped-spring impulse clock across all combat swings (pure function of action age: zero hit-stop drift).
		if d.action=="parry" and d.parry_open: impulse = d.duration-d.left
		elif d.TechniqueSpec.is_tech_action(d.action):
			impulse = d.age-d.TechniqueSpec.timing_for(d.action)[0]
		elif d.action in ["echo","totality","counter","heavy","plunge","light1","light2","light3","air1","air2"] or d.action in d.WeaponSpec.ARTS:
			impulse = d.age-d.attack_data(d.action)[0]
		elif d.action in ["dash","tech_slip"]: impulse = d.age*0.85
		elif d.action=="hurt": impulse = d.age
		elif d.action=="idle" and d.outcome=="":
			var breath := sin(anim_t*4.2)
			var sway_slow := sin(anim_t*2.1)
			if not d.walking:
				# Iconic graceful 3D anime contrapposto ready poise (works both in live Lobby & combat idle!).
				var lobby_live:bool = (d.ticks==0 and live_time>0.0)
				if d.ticks>0 or lobby_live:
					joints.spine.position.y += 0.013*breath
					joints.spine.rotate_object_local(Vector3.UP,0.11+0.028*sway_slow)
					joints.spine.rotate_object_local(Vector3.BACK,-0.032-0.022*cos(anim_t*2.1))
					joints.spine.rotate_object_local(Vector3.RIGHT,0.016*breath)
					joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))
					var aim_dir:Vector3 = d.toward()
					var look_h := 0.06 if lobby_live else clampf(angle_difference(actor.rotation.y,atan2(-aim_dir.x,-aim_dir.z)),-0.58,0.58)
					joints.head.rotate_object_local(Vector3.UP,-0.10+look_h*0.85)
					joints.head.rotate_object_local(Vector3.RIGHT,0.026*breath-0.02)
					joints.head.rotate_object_local(Vector3.BACK,0.024*cos(anim_t*1.6))
					if not actor.dual and d.weapon in [0,6]:
						# Poised anime off-hand (never a stiff straight stick!)
						joints.hand_L.position = joints.spine.transform*Vector3(-0.235,0.08+0.018*breath,-0.165)
					flex_override = Vector2(maxf(flex_override.x,0.34),maxf(flex_override.y,0.22))
			else:
				# Dynamic fluid anime sprint forward lean, lateral hip-bank, natural arm bend & counter-shoulder twist!
				var stride_w := sin(actor.cycle*TAU)
				joints.spine.position.y += 0.022*absf(cos(actor.cycle*TAU))
				joints.spine.rotate_object_local(Vector3.RIGHT,-0.135)
				joints.spine.rotate_object_local(Vector3.UP,0.125*stride_w)
				joints.spine.rotate_object_local(Vector3.BACK,-0.075*actor.travel.x-0.042*stride_w)
				joints.head.transform = joints.spine.transform.translated_local(Vector3(0,0.752,-0.024))
				joints.head.rotate_object_local(Vector3.RIGHT,0.105)
				joints.head.rotate_object_local(Vector3.UP,-0.10*stride_w)
				flex_override = Vector2(maxf(flex_override.x,0.44),maxf(flex_override.y,0.26))
		# Soft knee-cushioning landing squash after jumps/flight!
		if land_squash>0.01 and d.outcome=="" and not actor.pair.model.visible:
			var sq := sin(land_squash*PI*0.5)
			joints.spine.position.y -= 0.085*sq
			joints.thigh_L.position.y -= 0.068*sq
			joints.thigh_R.position.y -= 0.068*sq
			joints.spine.rotate_object_local(Vector3.RIGHT,-0.09*sq)
			brace_ik = maxf(brace_ik,0.72*sq)
		# Authentic Two-Handed Off-Hand Grip IK for Greatsword, Spear, Scythe & Staff!
		if not actor.dual and d.weapon in [2,3,4,5] and d.outcome=="" and not actor.pair.model.visible:
			if d.action not in ["tech_star","tech_rain","tech_constellation","tech_gatelances","tech_smite"]:
				var shaft_y := -0.20 if d.weapon in [2,4] else -0.34
				var grip_target:Vector3 = joints.grip_R.transform*Vector3(0.0,shaft_y,0.03)
				var grip_w := 0.88 if (d.action=="idle" or d.walking) else 0.72
				joints.hand_L.position = joints.hand_L.position.lerp(grip_target,grip_w)
				flex_override.x = maxf(flex_override.x,0.46)
				flex_override.y = maxf(flex_override.y,0.24)
		elif not actor.pair.model.visible:
			# Eliminate stiff straight-tube arms during all non-pair motions
			flex_override.x = maxf(flex_override.x,0.18)
			flex_override.y = maxf(flex_override.y,0.15)

		# Heroic 5-hem silhouette splay during Q Poster Frame (ticks 1-17 -> tick 18 release, Ảnh 5) & signature techniques.
		var q_splay := 0.0
		if d.action=="totality" and d.outcome=="":
			q_splay = smoothstep(2.0,16.0,float(d.age))*(1.0-smoothstep(19.0,34.0,float(d.age)))
		elif d.action in ["tech_star","tech_flurry","tech_blink","tech_upper"] and d.outcome=="":
			q_splay = 0.68*sin(PI*clampf(float(d.age)/22.0,0.0,1.0))
		if impulse>=0 or q_splay>0.001:
			for i in 5:
				var hem:Node3D = joints["hem"+str(i)]
				var s_idx := float(i-2)
				var drag := recoil(impulse-0.78*i) if impulse>=0 else 0.0
				hem.rotate_object_local(Vector3.RIGHT,-0.28*drag-0.36*q_splay)
				hem.rotate_object_local(Vector3.BACK,(0.19+0.038*i)*drag+s_idx*0.21*q_splay)
	lengthen(joints,enemy,actor.dual,flex_override,brace_ik,style_mode)
	if enemy:
		visual.wings.visible = actor.wings.visible and d.encounter.id not in ["fox","duelist","titan"]
		var boss_id:String = d.encounter.id
		var flashing:bool = d.boss_flash>0 and d.outcome==""
		if applied_boss!=boss_id or last_flash!=flashing:
			applied_boss = boss_id
			last_flash = flashing
			var is_shogun := boss_id=="shogun"
			var is_construct := boss_id=="construct"
			var is_fox := boss_id=="fox"
			var is_duelist := boss_id=="duelist"
			var is_titan := boss_id=="titan"
			var st_s := Vector3.ONE
			var sl_s := Vector3.ONE
			StarSkin.dye(palette,boss_id)
			if is_shogun:
				st_s = Vector3(0.62,0.42,0.52)
				sl_s = Vector3(1.65,0.22,0.35)
			elif is_fox:
				st_s = Vector3(0.85,0.48,1.38)
				sl_s = Vector3(1.55,0.42,1.45)
			elif is_duelist:
				st_s = Vector3(1.38,1.48,1.65)
				sl_s = Vector3(0.48,1.35,1.68)
			if flashing:
				st_s = st_s.lerp(Vector3(2.35,2.10,2.25),0.72)
				sl_s = sl_s.lerp(Vector3(2.35,1.85,2.05),0.72)
			if palette.has("steel"): palette.steel.set_shader_parameter("tint_mul",st_s)
			if palette.has("silk"): palette.silk.set_shader_parameter("tint_mul",sl_s)
			for sg in shogun_gear: sg.visible = is_shogun
			for g_i in construct_gear.size(): construct_gear[g_i].visible = is_construct and g_i<2
			for fg in kitsune_gear: fg.visible = is_fox
			for dg in duelist_gear: dg.visible = is_duelist
			for tg in titan_gear: tg.visible = is_titan
			var custom_blade := is_shogun or is_fox or is_duelist or is_titan
			if visual.has("single"): visual.single.visible = not custom_blade
			elif visual.has("sword"): visual.sword.visible = not custom_blade
		if boss_id=="fox" and kitsune_gear.size()>=2:
			var tails_n:Node3D = kitsune_gear[1]
			for ti in tails_n.get_child_count():
				var tp:Node3D = tails_n.get_child(ti)
				var ang_t := lerpf(-1.22,1.22,float(ti)/8.0)
				tp.rotation.x = 0.48+0.14*absf(ang_t)+0.16*sin(float(d.ticks)*0.12+float(ti)*0.7)
		elif boss_id=="titan" and titan_gear.size()>=2:
			titan_gear[1].rotation.z = float(d.ticks)*0.035
	else:
		apply_hero_style(d.hero_id)
		var w_id:int = 1 if actor.dual else d.weapon
		visual.single.visible = w_id==0
		visual.free_hand.visible = not actor.dual
		visual.twin_left.visible = actor.dual
		visual.twin_right.visible = actor.dual
		for ew_i in extra_weapons.size():
			var show_ew:bool = (not actor.dual and w_id==ew_i+2)
			extra_weapons[ew_i].visible = show_ew
			if show_ew and ew_i==4:
				var wh := extra_weapons[ew_i].get_node_or_null("Wheel")
				if wh: wh.rotation.x = float(d.ticks)*0.24
		if flight_wings:
			var show_fw:bool = d.flight_ticks>0 and d.outcome==""
			flight_wings.visible = show_fw
			if show_fw:
				var flap := 0.36*sin(float(d.ticks)*0.22)
				var wl := flight_wings.get_node_or_null("WingL")
				var wr := flight_wings.get_node_or_null("WingR")
				if wl: wl.rotation.y = -0.25-flap
				if wr: wr.rotation.y = 0.25+flap
		var want_aura := 0.0
		if d.hero_id>0 and d.outcome=="" and not get_parent().reduced:
			if d.flight_ticks>0 or d.action=="totality": want_aura = 0.44
			elif d.energy>=100: want_aura = 0.22
		if absf(want_aura-last_aura)>0.01:
			last_aura = want_aura
			var ac := Color(String(HeroSpec.STYLES[clampi(d.hero_id,0,HeroSpec.COUNT-1)][4]))
			var av := Vector3(ac.r,ac.g,ac.b)
			for slot_k in ["hair","silk","steel"]:
				if palette.has(slot_k):
					palette[slot_k].set_shader_parameter("aura_glow",want_aura)
					palette[slot_k].set_shader_parameter("aura_color",av)
		drape(actor,anim_t,impulse)
		animate_streamers(actor,d,impulse)
		var focus := 0.0
		if d.state=="wind" and d.outcome=="":
			focus = smoothstep(0,9,d.duration-d.left)
		elif d.state=="recover" and d.outcome=="":
			focus = 1.0-smoothstep(0,14,d.duration-d.left)
		face.set_shader_parameter("focus",focus)
		face.set_shader_parameter("head_basis",joints.head.global_basis.orthonormalized())
	# Tick-indexed critically-damped smoothing on visual display bones (eliminates 1-tick snap stiffness;
	# preserves 100% deterministic hold on repeated frames & exact gameplay grip/foot sockets!).
	var do_smooth:bool = (not actor.pair.model.visible) and (d.ticks>1 or (d.ticks==0 and live_time>0.0)) and d.freeze==0
	var smooth_ids := ["spine","head","crown","mantle","hem0","hem1","hem2","hem3","hem4","scarf","pony","cascade","cascade_end","lock0","lock1","ribbon0","ribbon1","arm_L","elbow_L","hand_L"]
	var attack_fast:bool = (not enemy and d.action!="idle") or (enemy and d.state=="wind")
	for id in indices:
		var joint:Node3D = joints[id]
		var index:int = indices[id]
		var out_pos := joint.position
		var out_rot := joint.quaternion
		var out_scl := joint.scale
		if do_smooth and id in smooth_ids:
			var cur_tr := Transform3D(Basis(out_rot),out_pos)
			if smooth_cache.has(id):
				if tick_advanced:
					var prev_tr:Transform3D = smooth_cache[id]
					var blend_w := (0.64 if attack_fast else 0.36) if id in ["spine","head","arm_L","elbow_L","hand_L"] else 0.44
					var b_pos := prev_tr.origin.lerp(cur_tr.origin,blend_w)
					var b_rot := prev_tr.basis.get_rotation_quaternion().slerp(out_rot,blend_w).normalized()
					smooth_cache[id] = Transform3D(Basis(b_rot),b_pos)
				var cached:Transform3D = smooth_cache[id]
				out_pos = cached.origin
				out_rot = cached.basis.get_rotation_quaternion()
			else:
				smooth_cache[id] = cur_tr
		elif id in smooth_ids:
			smooth_cache[id] = Transform3D(Basis(out_rot),out_pos)
		rig.set_bone_pose_position(index,out_pos)
		rig.set_bone_pose_rotation(index,out_rot)
		rig.set_bone_pose_scale(index,out_scl)
	if tick_advanced:
		if d.ticks>0: last_smooth_tick = d.ticks
		else: last_lobby_t = live_time

func recoil(t:float) -> float:
	if t<=0.0 or t>=20.0: return 0.0
	# Underdamped spring oscillation settling smoothly to rest without accumulating across frozen samples.
	return exp(-0.15*t)*sin(t*0.49)*(1.0-smoothstep(13.0,20.0,t))

func drape(actor,anim_t:float,impulse:float):
	var sway:Vector3 = actor.strips[4].rotation
	var lift:float = actor.mantle.rotation.x
	for id in secondary: joints[id].transform = secondary[id][1]
	var silk := recoil(impulse-1.2)
	var hair := recoil(impulse-0.4)
	# Couple 2nd-order inertia spring displacement (hair_disp) for silky anime momentum!
	var hx := hair_disp.x
	var hz := hair_disp.z
	var hy := hair_disp.y
	joints.scarf.rotation = Vector3(0.39*lift-0.40*silk-0.52*hz+0.25*hy,0.58*sway.y+0.45*hx,1.32*(sway.z-0.26)+0.36*silk+0.55*hx)
	joints.pony.rotation = Vector3(0.78*lift-0.34*hair-0.58*hz+0.22*hy,0.68*sway.y+0.52*hx,sway.z-0.26+0.26*hair+0.48*hx)
	for i in 2:
		var flow:Node3D = joints["cascade" if i==0 else "cascade_end"]
		var delay := recoil(impulse-1.6-1.55*i)
		var mult := 1.0+0.45*float(i)
		flow.rotation = Vector3(
			0.18*lift-0.22*delay-0.38*hz*mult+0.045*sin(anim_t*3.8-1.1*i),
			0.17*sway.y+0.34*hx*mult,
			0.072*sin(anim_t*3.6-1.1*i)+0.21*delay+0.36*hx*mult
		)
	for i in 2:
		var side := 2*i-1
		joints["lock"+str(i)].rotation = Vector3(0.35*lift-0.16*hair-0.26*hz,0.32*sway.y+0.28*hx,-0.13*side*lift+0.26*hx+0.03*sin(anim_t*3.2+i))
		joints["ribbon"+str(i)].rotation = Vector3(0.26*lift-0.28*silk-0.36*hz,sway.y*0.38+0.32*hx,side*0.24*lift+0.26*silk+0.34*hx)
	for id in secondary: joints[id].transform = joints[secondary[id][0]].transform*joints[id].transform
	var blink_phase := fposmod(anim_t,3.35)
	face.set_shader_parameter("blink",maxf(0.0,1.0-absf(blink_phase-1.45)/0.072))

func animate_streamers(actor,d,impulse:float):
	if anime_streamers.is_empty(): return
	var show_s:bool = not get_parent().reduced
	var spd := 0.85 if (d.action in ["dash","tech_blink"] or d.flight_ticks>0) else (0.52 if d.walking else (0.35 if d.hero.y>0.05 else 0.10))
	var t_w := float(d.ticks)*0.115
	var whip := recoil(impulse-0.5) if impulse>=0.0 else 0.0
	for idx in anime_streamers.size():
		var root_c:Node3D = anime_streamers[idx]
		root_c.visible = show_s
		if not show_s: continue
		var is_silk := idx>=2
		var s_gn := -1.0 if idx%2==0 else 1.0
		var base_lift := (0.48 if is_silk else 0.34)+spd*(0.62 if is_silk else 0.50)
		root_c.rotation = Vector3(
			base_lift+0.12*sin(t_w+idx*0.9)-0.32*whip,
			s_gn*(0.12+0.16*spd)+0.10*cos(t_w*0.8+idx),
			s_gn*(0.10+0.14*spd)+0.22*whip
		)
		if root_c.get_child_count()>1:
			var seg1:Node3D = root_c.get_child(1)
			seg1.rotation = Vector3(0.18*sin(t_w-0.75+idx)+0.22*spd-0.24*whip,0.12*cos(t_w-0.6),s_gn*0.08*sin(t_w-0.5))
			if seg1.get_child_count()>1:
				var seg2:Node3D = seg1.get_child(1)
				seg2.rotation = Vector3(0.24*sin(t_w-1.45+idx)+0.18*spd-0.20*whip,0.14*cos(t_w-1.2),s_gn*0.12*sin(t_w-1.1))

