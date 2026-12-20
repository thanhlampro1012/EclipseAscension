extends Node3D

# Wave-1 (Direction G) Dynamic Arena Weather & Phase-II Storm System:
# - Slanted snow blizzard (Snow Summit / Ice), rising volcanic ash/embers (Crater / Dragon),
#   and wind-driven eclipse rain/motes (Ruined Temple / Shattered Planet)
# - Distant 3D Horizon Lightning Bolts + subtle atmospheric sky flash during Phase II or Storm/Snow arenas
# - Zero-cost disabled automatically on Low/Reduced quality or classic 12m deterministic tests

var precip:GPUParticles3D
var precip_mat:ParticleProcessMaterial
var precip_mesh:QuadMesh
var precip_surf:StandardMaterial3D
var ground_mist:GPUParticles3D
var mist_mat:ParticleProcessMaterial
var mist_surf:StandardMaterial3D

var bolts:Array[MeshInstance3D] = []
var bolt_mats:Array[StandardMaterial3D] = []
var bolt_timers:PackedFloat32Array = PackedFloat32Array([0.0,0.0,0.0])
var flash_light:DirectionalLight3D
var flash_energy := 0.0
var next_bolt_cd := 1.6

var cur_theme := 0
var cur_dragon := false
var cur_ice := false
var cur_radius := 24.0
var last_phase := 1
var weather_rng := RandomNumberGenerator.new()

var soft_puff_tex:GradientTexture2D

func _ready():
	weather_rng.seed = 2026
	_build_precipitation()
	_build_ground_mist()
	_build_horizon_bolts()
	flash_light = DirectionalLight3D.new()
	flash_light.light_color = Color("b6e4ff")
	flash_light.light_energy = 0.0
	flash_light.shadow_enabled = false
	flash_light.rotation_degrees = Vector3(-42,28,0)
	add_child(flash_light)
	visible = false

func _build_precipitation():
	precip = GPUParticles3D.new()
	precip.amount = 360
	precip.lifetime = 2.5
	precip.emitting = false
	precip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	precip.visibility_aabb = AABB(Vector3(-36,-4,-36),Vector3(72,28,72))

	precip_mat = ParticleProcessMaterial.new()
	precip_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	precip_mat.emission_box_extents = Vector3(26.0,10.0,26.0)
	precip_mat.direction = Vector3(-0.35,-1.0,0.18)
	precip_mat.spread = 14.0
	precip_mat.initial_velocity_min = 6.5
	precip_mat.initial_velocity_max = 11.5
	precip_mat.gravity = Vector3(-2.5,-4.0,1.0)
	precip_mat.scale_min = 0.7
	precip_mat.scale_max = 1.35
	precip.process_material = precip_mat

	soft_puff_tex = _make_soft_puff_tex(64)
	precip_surf = StandardMaterial3D.new()
	precip_surf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	precip_surf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	precip_surf.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	precip_surf.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	if soft_puff_tex != null:
		precip_surf.albedo_texture = soft_puff_tex
	precip_surf.albedo_color = Color("d8f0ff88")
	precip_surf.emission_enabled = true
	precip_surf.emission = Color("a8dcff")
	precip_surf.emission_energy_multiplier = 1.15

	precip_mesh = QuadMesh.new()
	precip_mesh.size = Vector2(0.055,0.42)
	precip_mesh.material = precip_surf
	precip.draw_pass_1 = precip_mesh
	precip.position = Vector3(0,11.0,0)
	add_child(precip)

func _make_soft_puff_tex(sz:=64) -> GradientTexture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0,0.45,1.0])
	grad.colors = PackedColorArray([Color(1.0,1.0,1.0,1.0),Color(1.0,1.0,1.0,0.45),Color(1.0,1.0,1.0,0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5,0.5)
	tex.fill_to = Vector2(0.5,0.0)
	tex.width = sz
	tex.height = sz
	return tex

func _build_ground_mist():
	# Ref #6 Black Myth: Wukong low-lying wind-driven snowdrift & ember ground mist!
	ground_mist = GPUParticles3D.new()
	ground_mist.amount = 72
	ground_mist.lifetime = 3.2
	ground_mist.emitting = false
	ground_mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground_mist.visibility_aabb = AABB(Vector3(-34,-2,-34),Vector3(68,12,68))

	mist_mat = ParticleProcessMaterial.new()
	mist_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mist_mat.emission_box_extents = Vector3(22.0,0.8,22.0)
	mist_mat.direction = Vector3(-1.0,0.14,0.28)
	mist_mat.spread = 18.0
	mist_mat.initial_velocity_min = 4.8
	mist_mat.initial_velocity_max = 9.5
	mist_mat.gravity = Vector3(-1.8,0.25,0.4)
	mist_mat.scale_min = 0.85
	mist_mat.scale_max = 1.95
	ground_mist.process_material = mist_mat

	mist_surf = StandardMaterial3D.new()
	mist_surf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mist_surf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mist_surf.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mist_surf.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mist_surf.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if soft_puff_tex != null:
		mist_surf.albedo_texture = soft_puff_tex
	mist_surf.albedo_color = Color(0.75,0.88,1.0,0.068)

	var q := QuadMesh.new()
	q.size = Vector2(3.8,1.35)
	q.material = mist_surf
	ground_mist.draw_pass_1 = q
	ground_mist.position = Vector3(0,0.95,0)
	add_child(ground_mist)

func _build_jagged_bolt_mesh(seed_val:int) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = seed_val
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts:Array[Vector3] = []
	var segs := 11
	var cur := Vector3(0.0,34.0,0.0)
	pts.append(cur)
	for i in range(1,segs + 1):
		var u := float(i) / float(segs)
		cur = Vector3(
			r.randf_range(-3.6,3.6) * sin(u * PI),
			34.0 * (1.0 - u),
			r.randf_range(-1.8,1.8) * sin(u * PI)
		)
		pts.append(cur)
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var w := lerpf(0.42,0.14,float(i) / float(segs))
		var side := Vector3(w,0.0,w * 0.35)
		st.add_vertex(a - side)
		st.add_vertex(a + side)
		st.add_vertex(b + side)
		st.add_vertex(a - side)
		st.add_vertex(b + side)
		st.add_vertex(b - side)
	# Fork branch midway
	var fork_start := pts[4]
	var fork_mid := fork_start + Vector3(r.randf_range(2.2,4.5) * (1.0 if seed_val % 2 == 0 else -1.0),-6.5,1.2)
	var fork_end := fork_mid + Vector3(r.randf_range(1.5,3.2) * (1.0 if seed_val % 2 == 0 else -1.0),-7.5,0.8)
	for pair in [[fork_start,fork_mid,0.22],[fork_mid,fork_end,0.12]]:
		var pa:Vector3 = pair[0]
		var pb:Vector3 = pair[1]
		var fw:float = pair[2]
		var fs := Vector3(fw,0.0,0.0)
		st.add_vertex(pa - fs); st.add_vertex(pa + fs); st.add_vertex(pb + fs)
		st.add_vertex(pa - fs); st.add_vertex(pb + fs); st.add_vertex(pb - fs)
	st.generate_normals()
	return st.commit()

func _build_horizon_bolts():
	for i in 3:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = Color("d4f4ff")
		m.emission_enabled = true
		m.emission = Color("8ae6ff")
		m.emission_energy_multiplier = 4.5
		var mi := MeshInstance3D.new()
		mi.mesh = _build_jagged_bolt_mesh(700 + i * 37)
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		bolts.append(mi)
		bolt_mats.append(m)

func configure(theme:int,dragon:bool,ice:bool,radius:float):
	cur_theme = theme
	cur_dragon = dragon
	cur_ice = ice
	cur_radius = maxf(12.0,radius)
	var ext := cur_radius + 4.0
	precip_mat.emission_box_extents = Vector3(ext,10.0,ext)
	precip.visibility_aabb = AABB(Vector3(-ext - 6,-4,-ext - 6),Vector3((ext + 6) * 2,30,(ext + 6) * 2))
	if ground_mist and mist_mat:
		mist_mat.emission_box_extents = Vector3(cur_radius * 0.92,0.85,cur_radius * 0.92)
		ground_mist.visibility_aabb = AABB(Vector3(-ext - 4,-2,-ext - 4),Vector3((ext + 4) * 2,12,(ext + 4) * 2))
	_apply_weather_style(last_phase)

func _apply_weather_style(phase:int):
	var intense := phase >= 2
	var is_snow := cur_ice or cur_theme in [2,6]
	var is_volcanic := (cur_dragon and cur_theme == 0) or cur_theme == 3
	if is_snow:
		# Ref #6 Wukong wind-whipped slanted blizzard snow!
		precip_mesh.size = Vector2(0.11,0.11) if not intense else Vector2(0.14,0.14)
		precip_surf.albedo_color = Color("ebf6ffb8")
		precip_surf.emission = Color("cde8ff")
		precip_surf.emission_energy_multiplier = 1.15 if intense else 0.92
		precip_mat.direction = Vector3(-0.78 if intense else -0.42,-0.85,0.22)
		precip_mat.initial_velocity_min = 9.5 if intense else 4.2
		precip_mat.initial_velocity_max = 16.5 if intense else 7.5
		precip_mat.gravity = Vector3(-6.0 if intense else -2.2,-1.8,0.8)
	elif is_volcanic:
		# Ref #1 DMC5 swirling volcanic embers & glowing crimson ash!
		precip_mesh.size = Vector2(0.08,0.14)
		precip_surf.albedo_color = Color("ff7842cc") if cur_dragon else Color("ff5896cc")
		precip_surf.emission = Color("ff5822") if cur_dragon else Color("ff3d88")
		precip_surf.emission_energy_multiplier = 1.45 if intense else 1.10
		precip_mat.direction = Vector3(-0.45,0.85,0.20)
		precip_mat.initial_velocity_min = 4.2 if intense else 2.0
		precip_mat.initial_velocity_max = 9.5 if intense else 4.5
		precip_mat.gravity = Vector3(-3.5 if intense else -1.2,1.6,0.5)
	else:
		# Ref #4 Ruined Eclipse Temple diagonal arcane mist/rain streaks!
		precip_mesh.size = Vector2(0.032,0.52 if intense else 0.34)
		precip_surf.albedo_color = Color("7ce8ff82" if intense else "a6d6ff56")
		precip_surf.emission = Color("58e2ff")
		precip_surf.emission_energy_multiplier = 1.9 if intense else 1.1
		precip_mat.direction = Vector3(-0.32 if intense else -0.16,-1.0,0.12)
		precip_mat.initial_velocity_min = 14.0 if intense else 8.5
		precip_mat.initial_velocity_max = 21.0 if intense else 13.0
		precip_mat.gravity = Vector3(-4.0 if intense else -1.4,-8.0,0.4)
	precip.amount_ratio = 1.0 if (intense or cur_theme == 6) else 0.62
	if ground_mist and mist_surf:
		var show_mist := is_snow or is_volcanic or intense or cur_theme == 5
		ground_mist.visible = show_mist
		ground_mist.emitting = show_mist and visible
		if is_snow:
			mist_surf.albedo_color = Color(0.78,0.88,1.0,0.125 if (intense or cur_theme == 6) else 0.08)
		elif is_volcanic:
			mist_surf.albedo_color = Color(0.95,0.38,0.22,0.095 if intense else 0.06)
		else:
			mist_surf.albedo_color = Color(0.32,0.86,0.96,0.075)

func trigger_lightning_burst(col:=Color("9eeaff")):
	for i in bolts.size():
		if bolt_timers[i] <= 0.0:
			var ang := weather_rng.randf_range(-2.35,-0.78) # North / East / West horizon arc (never behind camera!)
			var dist := cur_radius + weather_rng.randf_range(16.0,34.0)
			bolts[i].position = Vector3(cos(ang) * dist,-1.0,sin(ang) * dist)
			bolts[i].rotation.y = weather_rng.randf_range(0.0,TAU)
			bolts[i].scale = Vector3.ONE * weather_rng.randf_range(0.85,1.45)
			bolt_mats[i].albedo_color = col
			bolt_mats[i].emission = col
			bolts[i].visible = true
			bolt_timers[i] = weather_rng.randf_range(0.14,0.26)
			flash_light.light_color = col
			flash_energy = maxf(flash_energy,1.35)
			break

func advance(dt:float,phase:int,enabled:bool):
	visible = enabled
	if not enabled:
		precip.emitting = false
		if ground_mist: ground_mist.emitting = false
		flash_light.light_energy = 0.0
		for b in bolts: b.visible = false
		return
	precip.emitting = true
	if ground_mist:
		ground_mist.emitting = ground_mist.visible
	if phase != last_phase:
		last_phase = phase
		_apply_weather_style(phase)
		if phase >= 2:
			trigger_lightning_burst(Color("ff6c88") if cur_dragon else Color("98eeff"))
	var storm_active := (phase >= 2) or (cur_theme in [3,5,6])
	if storm_active:
		next_bolt_cd -= dt
		if next_bolt_cd <= 0.0:
			var bcol := Color("ff6ca4") if cur_theme == 3 else (Color("c8f2ff") if cur_theme == 6 else Color("6ef2ff"))
			trigger_lightning_burst(bcol)
			next_bolt_cd = weather_rng.randf_range(1.4,3.2) if phase >= 2 else weather_rng.randf_range(3.2,6.2)
	for i in bolts.size():
		if bolt_timers[i] > 0.0:
			bolt_timers[i] = maxf(0.0,bolt_timers[i] - dt)
			var u := clampf(bolt_timers[i] / 0.22,0.0,1.0)
			bolt_mats[i].albedo_color.a = u
			bolt_mats[i].emission_energy_multiplier = 1.5 + 5.0 * u
			if bolt_timers[i] <= 0.0:
				bolts[i].visible = false
	if flash_energy > 0.001:
		flash_energy = maxf(0.0,flash_energy - dt * 6.8)
		flash_light.light_energy = flash_energy
	else:
		flash_light.light_energy = 0.0
