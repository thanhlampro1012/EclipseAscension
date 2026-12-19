extends Node3D

# Wave-4A (Direction J) — 8-Hero Ultimate Cinema Director & Bespoke 3D Sky Stage!
# - Dynamically mounts a hero-specific celestial sky backdrop right behind the Hero
#   relative to the camera (Ref #5 Jingliu colossal moon, crimson blood-moon, shattered
#   dimension shards, blazing phoenix sun, six-wing seraphic halo, black eclipse) WITHOUT
#   invalidating Godot's sky radiance cache (zero FPS stutter!).
# - Drives VRM facial BlendShape cues (charge -> intense -> release) and dual rim-lights
#   for crisp anime close-up portraits during the ~1.65s [Q] Ultimate sequence.

const HeroSpec = preload("res://game/core/hero_spec.gd")
const MOON_SHADER = preload("res://game/art/ult_moon.gdshader")

const HERO_THEMES := [
	{ # 0: Tinh Vệ — Star Warden (Astral Eclipse & Dual Astrolabe Rings)
		"name":"eclipse_star",
		"orb_col":Color("081428"),
		"rim_col":Color("5ef4ff"),
		"sec_col":Color("ffd66b"),
		"ground_col":Color("42eaff"),
		"orb_scale":6.2,
		"orb_y":4.8,
		"style":"astrolabe",
		"face_charge":"intense",
		"face_release":"shout"
	},
	{ # 1: Huyết Kiếm — Crimson Ronin (Colossal Blood Moon & Scarlet Mist Ribbons)
		"name":"blood_moon",
		"orb_col":Color("6b0a18"),
		"rim_col":Color("ff244e"),
		"sec_col":Color("ff7a6b"),
		"ground_col":Color("ff244e"),
		"orb_scale":7.4,
		"orb_y":4.6,
		"style":"blood_moon",
		"face_charge":"smirk",
		"face_release":"shout"
	},
	{ # 2: Thiên Vũ — Astral Valkyrie (Radiant Solar Spear Halo & Feather Blades)
		"name":"solar_valkyrie",
		"orb_col":Color("fff0b8"),
		"rim_col":Color("ffd463"),
		"sec_col":Color("78f7ff"),
		"ground_col":Color("ffd463"),
		"orb_scale":5.8,
		"orb_y":5.4,
		"style":"seraph_halo",
		"face_charge":"calm_close",
		"face_release":"intense"
	},
	{ # 3: Ảnh Sát — Void Phantom (Shattered Dimension Glass Shards & Singularity)
		"name":"void_shatter",
		"orb_col":Color("140724"),
		"rim_col":Color("c96bff"),
		"sec_col":Color("62f5ff"),
		"ground_col":Color("c96bff"),
		"orb_scale":5.2,
		"orb_y":4.5,
		"style":"shatter_glass",
		"face_charge":"smirk",
		"face_release":"intense"
	},
	{ # 4: Băng Nguyệt — Frost-Moon Swordstress (Ref #5 Colossal Silver-Blue Full Moon!)
		"name":"jingliu_moon",
		"orb_col":Color("dceeff"),
		"rim_col":Color("6ef2ff"),
		"sec_col":Color("ffffff"),
		"ground_col":Color("5ef4ff"),
		"orb_scale":8.2,
		"orb_y":5.2,
		"style":"full_moon",
		"face_charge":"calm_close",
		"face_release":"intense"
	},
	{ # 5: Viêm Vương — Blazing Sun Sovereign (Solar Phoenix Corona & Flame Rings)
		"name":"phoenix_sun",
		"orb_col":Color("ff5a18"),
		"rim_col":Color("ff9e32"),
		"sec_col":Color("ffe875"),
		"ground_col":Color("ff6a22"),
		"orb_scale":7.0,
		"orb_y":5.0,
		"style":"phoenix_sun",
		"face_charge":"intense",
		"face_release":"shout"
	},
	{ # 6: Thiên Dực — Six-Winged Celestial Seraph (Nine-Heavens Light Pillars & Halo)
		"name":"celestial_pillars",
		"orb_col":Color("c8f4ff"),
		"rim_col":Color("7cf7ff"),
		"sec_col":Color("ffe488"),
		"ground_col":Color("7cf7ff"),
		"orb_scale":6.4,
		"orb_y":5.6,
		"style":"seraph_halo",
		"face_charge":"calm_close",
		"face_release":"intense"
	},
	{ # 7: Ma Hoàng — Abyssal Demon Monarch (Black Eclipse Sun & Crimson Ruin Shards)
		"name":"abyss_eclipse",
		"orb_col":Color("08020c"),
		"rim_col":Color("ff1e56"),
		"sec_col":Color("9e3dff"),
		"ground_col":Color("ff1e56"),
		"orb_scale":7.6,
		"orb_y":4.9,
		"style":"shatter_glass",
		"face_charge":"smirk",
		"face_release":"shout"
	}
]

var active := false
var active_hero_id := 0
var progress := 0.0
var duration := 1.55
var stage_root:Node3D
var backdrop_pivot:Node3D
var night_curtain:MeshInstance3D
var celestial_orb:MeshInstance3D
var corona_ring:MeshInstance3D
var ring_a:MeshInstance3D
var ring_b:MeshInstance3D
const MIRROR_SHADER = preload("res://game/art/ult_mirror.gdshader")
var ground_sigil:MeshInstance3D
var ground_ring_outer:MeshInstance3D
var mirror_pool:MeshInstance3D
var mirror_mat:ShaderMaterial
var ult_motes:GPUParticles3D
var motes_surf:StandardMaterial3D
var shard_pivot:Node3D
var shards:Array[MeshInstance3D] = []
var ribbon_arcs:Array[MeshInstance3D] = []
var key_light:OmniLight3D
var rim_light:OmniLight3D

var curtain_mat:StandardMaterial3D
var orb_mat:ShaderMaterial
var corona_mat:StandardMaterial3D
var ring_mat_a:StandardMaterial3D
var ring_mat_b:StandardMaterial3D
var ground_mat:StandardMaterial3D
var shard_mat:StandardMaterial3D
var ribbon_mat:StandardMaterial3D

func _ready():
	stage_root = Node3D.new()
	stage_root.name = "UltStageRoot"
	add_child(stage_root)

	backdrop_pivot = Node3D.new()
	backdrop_pivot.name = "UltBackdropPivot"
	stage_root.add_child(backdrop_pivot)

	# 0. Subtle Deep-Indigo Night Backdrop Plane behind Moon for crisp Ref #5 Jingliu contrast!
	curtain_mat = StandardMaterial3D.new()
	curtain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	curtain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	curtain_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	curtain_mat.disable_fog = true
	curtain_mat.albedo_color = Color(0.02,0.04,0.11,0.78)
	var quad_c := QuadMesh.new()
	quad_c.size = Vector2(56.0,34.0)
	night_curtain = MeshInstance3D.new()
	night_curtain.mesh = quad_c
	night_curtain.position = Vector3(0.0,0.0,-3.2)
	night_curtain.material_override = curtain_mat
	night_curtain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop_pivot.add_child(night_curtain)

	# 1. Colossal Celestial Body (Sculpted Lunar / Blood-Moon / Black-Eclipse Shader — zero HDR blowout!)
	orb_mat = ShaderMaterial.new()
	orb_mat.shader = MOON_SHADER
	var sph := SphereMesh.new()
	sph.radius = 1.0
	sph.height = 2.0
	sph.radial_segments = 40
	sph.rings = 20
	celestial_orb = MeshInstance3D.new()
	celestial_orb.mesh = sph
	celestial_orb.material_override = orb_mat
	celestial_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop_pivot.add_child(celestial_orb)

	# 2. Blazing Outer Corona Halo
	corona_mat = StandardMaterial3D.new()
	corona_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	corona_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	corona_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	corona_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	corona_mat.disable_fog = true
	var tor_c := TorusMesh.new()
	tor_c.inner_radius = 0.96
	tor_c.outer_radius = 1.24
	tor_c.rings = 40
	tor_c.ring_segments = 12
	corona_ring = MeshInstance3D.new()
	corona_ring.mesh = tor_c
	corona_ring.rotation.x = PI * 0.5
	corona_ring.material_override = corona_mat
	corona_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop_pivot.add_child(corona_ring)

	# 3. Dual Spinning Astrolabe / Seraph Rings
	ring_mat_a = corona_mat.duplicate() as StandardMaterial3D
	ring_mat_b = corona_mat.duplicate() as StandardMaterial3D
	var tor_r := TorusMesh.new()
	tor_r.inner_radius = 1.32
	tor_r.outer_radius = 1.39
	tor_r.rings = 48
	tor_r.ring_segments = 10
	ring_a = MeshInstance3D.new()
	ring_a.mesh = tor_r
	ring_a.material_override = ring_mat_a
	ring_a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop_pivot.add_child(ring_a)

	var tor_r2 := TorusMesh.new()
	tor_r2.inner_radius = 1.54
	tor_r2.outer_radius = 1.59
	tor_r2.rings = 48
	tor_r2.ring_segments = 10
	ring_b = MeshInstance3D.new()
	ring_b.mesh = tor_r2
	ring_b.material_override = ring_mat_b
	ring_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop_pivot.add_child(ring_b)

	# 4. 16 Floating Dimensional Glass Shards / Feather Blades / Sun Pillars
	shard_pivot = Node3D.new()
	backdrop_pivot.add_child(shard_pivot)
	shard_mat = StandardMaterial3D.new()
	shard_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shard_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shard_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	shard_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	shard_mat.disable_fog = true
	var prism := PrismMesh.new()
	prism.size = Vector3(0.75,2.2,0.18)
	for i in 16:
		var mi := MeshInstance3D.new()
		mi.mesh = prism
		mi.material_override = shard_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang := TAU * float(i) / 16.0
		var rad := 7.8 + float(i % 3) * 2.1
		mi.position = Vector3(cos(ang) * rad,sin(ang) * rad * 0.72,float((i % 4) - 2) * 0.9)
		mi.rotation = Vector3(float(i) * 0.41,float(i) * 0.73,ang + PI * 0.5)
		mi.scale = Vector3(0.65 + 0.35 * float(i % 3),0.8 + 0.45 * float((i + 1) % 3),1.0)
		shard_pivot.add_child(mi)
		shards.append(mi)

	# 5. Sweeping Anime Cloud / Energy Silk Ribbons flanking the Hero & Moon (Ref #5!)
	ribbon_mat = StandardMaterial3D.new()
	ribbon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ribbon_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ribbon_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ribbon_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ribbon_mat.disable_fog = true
	var arc_m := TorusMesh.new()
	arc_m.inner_radius = 5.8
	arc_m.outer_radius = 6.95
	arc_m.rings = 40
	arc_m.ring_segments = 8
	for ri in 6:
		var rmi := MeshInstance3D.new()
		rmi.mesh = arc_m
		rmi.material_override = ribbon_mat
		rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rmi.rotation = Vector3(0.36 + float(ri) * 0.24,-0.32 + float(ri) * 0.28,float(ri) * 0.52)
		rmi.scale = Vector3(1.08 + float(ri) * 0.16,0.68 + 0.08 * float(ri % 2),1.08 + float(ri) * 0.16)
		backdrop_pivot.add_child(rmi)
		ribbon_arcs.append(rmi)

	# 5b. Ref #5 Jingliu Reflective Lunar Mirror-Water Floor Pool with Concentric Magic Circles!
	mirror_mat = ShaderMaterial.new()
	mirror_mat.shader = MIRROR_SHADER
	var pool_pl := PlaneMesh.new()
	pool_pl.size = Vector2(13.6,13.6)
	mirror_pool = MeshInstance3D.new()
	mirror_pool.mesh = pool_pl
	mirror_pool.material_override = mirror_mat
	mirror_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage_root.add_child(mirror_pool)

	# 5c. Drifting Crystalline Starlight / Snowflake Motes across the Ultimate Close-Up!
	ult_motes = GPUParticles3D.new()
	ult_motes.amount = 64
	ult_motes.lifetime = 2.4
	ult_motes.emitting = false
	ult_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ult_motes.visibility_aabb = AABB(Vector3(-12,-2,-12),Vector3(24,14,24))
	var mp := ParticleProcessMaterial.new()
	mp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mp.emission_box_extents = Vector3(5.2,3.4,5.2)
	mp.direction = Vector3(0.0,1.0,0.0)
	mp.spread = 42.0
	mp.initial_velocity_min = 0.35
	mp.initial_velocity_max = 1.15
	mp.gravity = Vector3(0.0,0.22,0.0)
	mp.scale_min = 0.65
	mp.scale_max = 1.55
	ult_motes.process_material = mp
	motes_surf = StandardMaterial3D.new()
	motes_surf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	motes_surf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	motes_surf.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	motes_surf.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	motes_surf.albedo_color = Color(0.85,0.96,1.0,0.88)
	var mq := QuadMesh.new()
	mq.size = Vector2(0.09,0.09)
	mq.material = motes_surf
	ult_motes.draw_pass_1 = mq
	stage_root.add_child(ult_motes)

	# 6. Luminous Ground Magic Sigil Ring right beneath the Hero's feet (Ref #5!)
	ground_mat = StandardMaterial3D.new()
	ground_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ground_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ground_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ground_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var g_tor1 := TorusMesh.new()
	g_tor1.inner_radius = 1.45
	g_tor1.outer_radius = 1.68
	g_tor1.rings = 40
	g_tor1.ring_segments = 8
	ground_sigil = MeshInstance3D.new()
	ground_sigil.mesh = g_tor1
	ground_sigil.material_override = ground_mat
	ground_sigil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage_root.add_child(ground_sigil)

	var g_tor2 := TorusMesh.new()
	g_tor2.inner_radius = 2.45
	g_tor2.outer_radius = 2.58
	g_tor2.rings = 48
	g_tor2.ring_segments = 8
	ground_ring_outer = MeshInstance3D.new()
	ground_ring_outer.mesh = g_tor2
	ground_ring_outer.material_override = ground_mat
	ground_ring_outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage_root.add_child(ground_ring_outer)

	# 7. Dedicated Anime Heroine Portrait Key + Back-Rim Lights during Ultimate Close-Up!
	key_light = OmniLight3D.new()
	key_light.omni_range = 9.0
	key_light.light_energy = 0.0
	key_light.shadow_enabled = false
	stage_root.add_child(key_light)

	rim_light = OmniLight3D.new()
	rim_light.omni_range = 11.0
	rim_light.light_energy = 0.0
	rim_light.shadow_enabled = false
	stage_root.add_child(rim_light)

	stage_root.visible = false

static func theme_for(hero_id:int) -> Dictionary:
	return HERO_THEMES[clampi(hero_id,0,HERO_THEMES.size() - 1)]

func start_ult(hero_id:int,dur:=1.55):
	active = true
	active_hero_id = clampi(hero_id,0,HERO_THEMES.size() - 1)
	duration = maxf(0.6,dur)
	progress = 0.0
	stage_root.visible = true

func stop_ult():
	active = false
	progress = 0.0
	if stage_root:
		stage_root.visible = false
	if ult_motes:
		ult_motes.emitting = false
	if key_light: key_light.light_energy = 0.0
	if rim_light: rim_light.light_energy = 0.0

func current_face_expression() -> String:
	if not active: return ""
	var th := theme_for(active_hero_id)
	if progress < 0.42:
		return String(th.face_charge)
	if progress < 0.72:
		return "intense"
	return String(th.face_release)

func update_stage(u:float,hero_pos:Vector3,fwd:Vector3,cam_pos:Vector3,time:float,enabled:bool):
	if not active or not enabled:
		if stage_root and stage_root.visible:
			stage_root.visible = false
		return
	progress = clampf(u,0.0,1.0)
	var th := theme_for(active_hero_id)
	var fade := smoothstep(0.0,0.12,progress) * (1.0 - smoothstep(0.84,1.0,progress))
	stage_root.visible = fade > 0.01
	if not stage_root.visible: return

	# Place colossal celestial backdrop behind the Hero along Camera -> Hero axis!
	var cam_to_hero := Vector3(hero_pos.x - cam_pos.x,0.0,hero_pos.z - cam_pos.z)
	if cam_to_hero.length_squared() < 0.01:
		cam_to_hero = -fwd
		cam_to_hero.y = 0.0
	var back_dir := cam_to_hero.normalized() if cam_to_hero.length_squared() > 0.001 else Vector3.FORWARD
	var dist_back := 24.5
	var orb_y:float = float(th.orb_y) - 0.65 + 0.35 * sin(progress * PI)
	backdrop_pivot.global_position = Vector3(hero_pos.x,0.0,hero_pos.z) + back_dir * dist_back + Vector3.UP * orb_y
	backdrop_pivot.look_at(Vector3(cam_pos.x,backdrop_pivot.global_position.y,cam_pos.z),Vector3.UP)

	var orb_sc:float = float(th.orb_scale) * 0.78 * lerpf(0.86,1.04,smoothstep(0.0,0.68,progress))
	celestial_orb.scale = Vector3.ONE * orb_sc
	corona_ring.scale = Vector3.ONE * (orb_sc * 1.02)

	var orb_c:Color = Color(th.orb_col)
	var rim_c:Color = Color(th.rim_col)
	var sec_c:Color = Color(th.sec_col)
	var gnd_c:Color = Color(th.ground_col)
	var style:String = String(th.style)
	var is_dark_eclipse:bool = active_hero_id in [0,3,7]

	curtain_mat.albedo_color = Color(0.025,0.042,0.115,fade * 0.78)
	var base_moon:Color = orb_c.lerp(Color("a2bede"),0.35) if not is_dark_eclipse else orb_c
	var dark_moon:Color = base_moon.darkened(0.58)
	orb_mat.set_shader_parameter("base_col",Vector3(base_moon.r * 0.88,base_moon.g * 0.88,base_moon.b * 0.88))
	orb_mat.set_shader_parameter("dark_col",Vector3(dark_moon.r,dark_moon.g,dark_moon.b))
	orb_mat.set_shader_parameter("rim_col",Vector3(rim_c.r,rim_c.g,rim_c.b))
	orb_mat.set_shader_parameter("eclipse_core",1.0 if is_dark_eclipse else 0.0)
	orb_mat.set_shader_parameter("fade",fade)

	corona_mat.albedo_color = Color(rim_c.r * 0.85,rim_c.g * 0.85,rim_c.b * 0.85,fade * 0.36)
	ring_mat_a.albedo_color = Color(rim_c.r * 0.82,rim_c.g * 0.82,rim_c.b * 0.82,fade * 0.44)
	ring_mat_b.albedo_color = Color(sec_c.r * 0.82,sec_c.g * 0.82,sec_c.b * 0.82,fade * 0.38)
	ground_mat.albedo_color = Color(gnd_c.r * 0.95,gnd_c.g * 0.95,gnd_c.b * 0.95,fade * 0.56)
	shard_mat.albedo_color = Color(rim_c.r * 0.88,rim_c.g * 0.88,rim_c.b * 0.88,fade * 0.48)
	ribbon_mat.albedo_color = Color(sec_c.r * 0.85,sec_c.g * 0.85,sec_c.b * 0.85,fade * 0.24)
	if mirror_pool and mirror_mat:
		mirror_pool.global_position = Vector3(hero_pos.x,0.032,hero_pos.z)
		mirror_mat.set_shader_parameter("primary_col",Vector3(gnd_c.r,gnd_c.g,gnd_c.b))
		mirror_mat.set_shader_parameter("secondary_col",Vector3(sec_c.r,sec_c.g,sec_c.b))
		mirror_mat.set_shader_parameter("intensity",fade * 1.15)
	if ult_motes and motes_surf:
		ult_motes.global_position = Vector3(hero_pos.x,1.65,hero_pos.z)
		ult_motes.emitting = fade > 0.1
		motes_surf.albedo_color = Color(sec_c.r,sec_c.g,sec_c.b,0.88 * fade)

	var show_rings := style in ["astrolabe","seraph_halo","phoenix_sun"]
	ring_a.visible = show_rings
	ring_b.visible = show_rings
	if show_rings:
		ring_a.scale = Vector3.ONE * (orb_sc * 1.05)
		ring_b.scale = Vector3.ONE * (orb_sc * 1.12)
		ring_a.rotation = Vector3(0.32 + time * 1.1,time * 0.9,0.2)
		ring_b.rotation = Vector3(-0.45 - time * 0.85,0.4,time * 1.25)

	var show_shards := style in ["shatter_glass","seraph_halo","phoenix_sun","blood_moon"]
	shard_pivot.visible = show_shards
	if show_shards:
		shard_pivot.rotation.z = time * (1.25 if style == "shatter_glass" else 0.55)
		var sc_sh := lerpf(0.75,1.22,smoothstep(0.0,0.75,progress))
		shard_pivot.scale = Vector3.ONE * sc_sh

	for ri in ribbon_arcs.size():
		var rmi := ribbon_arcs[ri]
		rmi.visible = style in ["full_moon","blood_moon","astrolabe","phoenix_sun"]
		if rmi.visible:
			rmi.rotation.z = time * (0.45 if ri % 2 == 0 else -0.38) + float(ri) * 1.1

	# Glowing magic circle right under the Hero's feet
	var g_pos := Vector3(hero_pos.x,0.06,hero_pos.z)
	ground_sigil.global_position = g_pos
	ground_ring_outer.global_position = g_pos + Vector3.UP * 0.02
	ground_sigil.rotation.y = time * 1.4
	ground_ring_outer.rotation.y = -time * 0.95
	var g_sc := lerpf(0.65,1.35,smoothstep(0.0,0.55,progress))
	ground_sigil.scale = Vector3.ONE * g_sc
	ground_ring_outer.scale = Vector3.ONE * (g_sc * 1.08)

	# Hero close-up portrait lighting (balanced front fill + cool rim behind — zero white-out!)
	key_light.global_position = hero_pos - back_dir * 2.4 + Vector3.UP * 1.8
	key_light.light_color = Color("d8ecff").lerp(rim_c,0.30)
	key_light.light_energy = 0.82 * fade

	rim_light.global_position = hero_pos + back_dir * 2.6 + Vector3.UP * 2.2
	rim_light.light_color = rim_c
	rim_light.light_energy = 1.35 * fade
