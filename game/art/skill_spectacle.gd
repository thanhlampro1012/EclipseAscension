extends "res://game/art/forge.gd"

# Multi-Layer 3D Anime Skill Spectacle Engine (Pha 36):
# Orchestrates ground/sky arcane magic circles, layered volumetric vortex/beam/dome/nova shells,
# 64-particle GPU elemental bursts, branching 3D lightning bolts, shockwave spheres, and dynamic flash lights
# across ALL 24 selectable techniques and ALL 8 Hero-Exclusive Ultimates!

const CIRCLE_SHADER = preload("res://game/art/magic_circle.gdshader")
const VORTEX_SHADER = preload("res://game/art/vortex_shell.gdshader")
const BURST_SHADER = preload("res://game/art/element_burst.gdshader")
const ICE_CRYSTAL_SHADER = preload("res://game/art/ice_crystal.gdshader")
const FLIPBOOK_SHADER = preload("res://game/art/vfx_flipbook.gdshader")
const DISTORT_SHADER = preload("res://game/art/vfx_distortion.gdshader")
const TEX_FIRE_SHEET = preload("res://game/assets/vfx/fx_fire_flipbook.png")
const TEX_BOLT_SHEET = preload("res://game/assets/vfx/fx_lightning_flipbook.png")
const TEX_SLASH_ARC = preload("res://game/assets/vfx/fx_slash_arc.png")
const TEX_SMOKE_RING = preload("res://game/assets/vfx/fx_smoke_ring.png")

var circles:Array[Dictionary] = []
var circle_cursor := 0

var bursts:Array[Dictionary] = []
var burst_cursor := 0

var shocks:Array[Dictionary] = []
var shock_cursor := 0

var bolts_root := Node3D.new()
var bolts_age := -1.0
var bolts_max := 0.35
var bolts_mat := StandardMaterial3D.new()

# Dedicated 3D Multi-Layer Rigs for the 4 New Skills (21..24) + Upgraded Elemental Layers
var water_vortex_rig := Node3D.new()
var water_dome_mat := ShaderMaterial.new()
var water_ring_mat := ShaderMaterial.new()

var solar_nova_rig := Node3D.new()
var solar_disk_mat := ShaderMaterial.new()
var solar_shell_mat := ShaderMaterial.new()

var heaven_smite_rig := Node3D.new()
var smite_beam_mat := ShaderMaterial.new()
var smite_spiral_mat := ShaderMaterial.new()

var phantom_blossom_rig := Node3D.new()
var blossom_slash_mat := ShaderMaterial.new()

# 4 Additional Full-Elemental Rigs (25:Earth, 26:Wind, 27:Nature, 28:Dual Frost+Fire) + Splendid Light Crown Pool!
var earth_quake_rig := Node3D.new()
var wind_tempest_rig := Node3D.new()
var wind_core_mat := ShaderMaterial.new()
var wind_outer_mat := ShaderMaterial.new()
var nature_bloom_rig := Node3D.new()
var nature_aura_mat := ShaderMaterial.new()
var dual_eclipse_rig := Node3D.new()
var dual_ice_mat := ShaderMaterial.new()
var dual_fire_mat := ShaderMaterial.new()
var crowns:Array[Dictionary] = []
var crown_cursor := 0

# Pha 52-55: Luffy vs Doflamingo Shonen Clash Rigs (Conqueror's Haki Dome, Gatling Clones, 12 Razor Strings, King Meteor Slam!)
var haki_dome_rig := Node3D.new()
var haki_dome_mat := ShaderMaterial.new()
var haki_dome_age := -1.0
var haki_dome_max := 0.72

# Next-Gen Distinct Elemental VFX Pools (Flipbook Fire+Smoke, Forked Lightning Curtains,
# Calligraphic Cross-Slash Arcs, Screen-Space Refractive Distortion, Glacial Iceberg Fan, Dust Rings!)
var fire_plumes:Array[Dictionary] = []
var fire_cursor := 0
var bolt_curtains:Array[Dictionary] = []
var bolt_cursor := 0
var slash_arcs:Array[Dictionary] = []
var slash_cursor := 0
var distorts:Array[Dictionary] = []
var distort_cursor := 0
var dust_rings:Array[Dictionary] = []
var dust_cursor := 0
var ice_glacier_rig := Node3D.new()
var ice_glacier_age := -1.0
var ice_glacier_max := 1.15
# Phase 6 Step 2 (Ref #3 8-Elemental VFX Showcase): Sky Light/Flame Pillars, Swirling Hydro Dome & Star Constellation Web!
var sky_pillars:Array[Dictionary] = []
var pillar_cursor := 0
var hydro_dome_rig := Node3D.new()
var hydro_dome_mat:StandardMaterial3D
var hydro_dome_age := -1.0
var hydro_dome_max := 0.96
var nebula_web_rig := Node3D.new()
var nebula_star_mat:StandardMaterial3D
var nebula_line_mat:StandardMaterial3D
var nebula_web_age := -1.0
var nebula_web_max := 1.08
# Phase 6 Step 3 (Ref #2 Astral Chain Close-Up Parry/Sword Clash Radial Spark Starburst!)
var clash_starburst_rig := Node3D.new()
var clash_spark_mat:StandardMaterial3D
var clash_violet_mat:StandardMaterial3D
var clash_starburst_age := -1.0
var clash_starburst_max := 0.44
# Phase 6B-2: Boss Defeat Victory Finisher — Cross-Screen Light Cut + 36 Elemental Light-Shards + Triumph Ring!
var victory_shatter_rig := Node3D.new()
var victory_slash_mat:StandardMaterial3D
var victory_shard_mat:StandardMaterial3D
var victory_shards:Array[Dictionary] = []
var victory_ring:MeshInstance3D
var victory_shatter_age := -1.0
var victory_shatter_max := 1.65
# Wave-7D-1: 8 Unmistakable 3D Sculptural VFX Archetypes (zero generic identical rings!)
var w7_wave_rig := Node3D.new()
var w7_wave_mat:StandardMaterial3D
var w7_wave_core:StandardMaterial3D
var w7_wave_from := Vector3.ZERO
var w7_wave_to := Vector3.ZERO
var w7_wave_age := -1.0
var w7_wave_max := 0.56

var w7_spires_rig := Node3D.new()
var w7_spires:Array[Dictionary] = []
var w7_spires_mat:StandardMaterial3D
var w7_spires_rim:StandardMaterial3D
var w7_spires_age := -1.0
var w7_spires_max := 1.05

var w7_skyblade_rig := Node3D.new()
var w7_skyblade_mat:StandardMaterial3D
var w7_skyblade_edge:StandardMaterial3D
var w7_skyblade_ring:MeshInstance3D
var w7_skyblade_age := -1.0
var w7_skyblade_max := 0.92

var w7_dragon_rig := Node3D.new()
var w7_dragon_segs:Array[Node3D] = []
var w7_dragon_mat:StandardMaterial3D
var w7_dragon_from := Vector3.ZERO
var w7_dragon_to := Vector3.ZERO
var w7_dragon_age := -1.0
var w7_dragon_max := 0.88

var w7_shatter_rig := Node3D.new()
var w7_shatter_cuts:Array[Node3D] = []
var w7_shatter_shards:Array[Dictionary] = []
var w7_shatter_mat:StandardMaterial3D
var w7_shatter_age := -1.0
var w7_shatter_max := 0.72

var w7_funnel_rig := Node3D.new()
var w7_funnel_debris:Array[Dictionary] = []
var w7_funnel_mat:StandardMaterial3D
var w7_funnel_age := -1.0
var w7_funnel_max := 1.02

var w7_barrage_rig := Node3D.new()
var w7_barrage_lances:Array[Dictionary] = []
var w7_barrage_mat:StandardMaterial3D
var w7_barrage_age := -1.0
var w7_barrage_max := 0.78

var w7_domain_rig := Node3D.new()
var w7_domain_mat:StandardMaterial3D
var w7_domain_ring:MeshInstance3D
var w7_domain_age := -1.0
var w7_domain_max := 0.86
var gatling_rig := Node3D.new()
var strings_rig := Node3D.new()
var strings_mat := ShaderMaterial.new()
var kingslam_rig := Node3D.new()
var kingslam_mat := ShaderMaterial.new()

# Persistent fading elemental floor aftermath rune (lasts 2.2s after heavy skills!)
var aftermath_mesh:MeshInstance3D
var aftermath_mat := ShaderMaterial.new()
var aftermath_age := -1.0
var aftermath_max := 2.2

var flash_light := OmniLight3D.new()
var flash_age := -1.0
var flash_max := 0.45
var flash_energy := 3.5

var reduced := false

func _ready():
	CIRCLE_SHADER.get_rid()
	VORTEX_SHADER.get_rid()
	BURST_SHADER.get_rid()
	build_pools()
	build_new_skill_rigs()
	build_distinct_vfx_pools()
	build_wave7_archetypes()
	clear()

func build_distinct_vfx_pools():
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0,1.0)
	var flat_pl := PlaneMesh.new()
	flat_pl.size = Vector2(1.0,1.0)
	var d_sph := SphereMesh.new()
	d_sph.radius = 1.0
	d_sph.height = 2.0
	d_sph.radial_segments = 24
	d_sph.rings = 14

	# 1. Pool of 6 Animated 4x4 Fire + Charcoal Smoke Flipbook Plumes
	for i in 6:
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = FLIPBOOK_SHADER
		mat.set_shader_parameter("sheet_tex",TEX_FIRE_SHEET)
		mat.set_shader_parameter("grid_cols",4)
		mat.set_shader_parameter("billboard",true)
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		fire_plumes.append({"node":mi,"mat":mat,"age":-1.0,"max":0.85,"from":1.6,"to":5.2,"rise":1.8,"base_y":0.8})

	# 2. Pool of 6 Animated 4x4 Forked Sky-to-Ground Lightning Curtains
	for i in 6:
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = FLIPBOOK_SHADER
		mat.set_shader_parameter("sheet_tex",TEX_BOLT_SHEET)
		mat.set_shader_parameter("grid_cols",4)
		mat.set_shader_parameter("billboard",false)
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		bolt_curtains.append({"node":mi,"mat":mat,"age":-1.0,"max":0.42})

	# 3. Pool of 8 Giant Directional Calligraphic Anime Cross-Slash Arcs
	for i in 8:
		var mi := MeshInstance3D.new()
		mi.mesh = flat_pl
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = FLIPBOOK_SHADER
		mat.set_shader_parameter("sheet_tex",TEX_SLASH_ARC)
		mat.set_shader_parameter("grid_cols",1)
		mat.set_shader_parameter("billboard",false)
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		slash_arcs.append({"node":mi,"mat":mat,"age":-1.0,"max":0.34,"size":4.5,"spin0":0.0,"spin_spd":4.2})

	# 4. Pool of 3 True Forward+ Screen-Space Refractive Shockwave Distortion Lenses
	for i in 3:
		var mi := MeshInstance3D.new()
		mi.mesh = d_sph
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = DISTORT_SHADER
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		distorts.append({"node":mi,"mat":mat,"age":-1.0,"max":0.42,"from":0.6,"to":7.2,"str":0.036})

	# 5. Pool of 4 Expanding Billowing Ground Shockwave Dust / Foam Rings
	for i in 4:
		var mi := MeshInstance3D.new()
		mi.mesh = flat_pl
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = FLIPBOOK_SHADER
		mat.set_shader_parameter("sheet_tex",TEX_SMOKE_RING)
		mat.set_shader_parameter("grid_cols",1)
		mat.set_shader_parameter("billboard",false)
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		dust_rings.append({"node":mi,"mat":mat,"age":-1.0,"max":0.62,"from":1.4,"to":9.5})

	# 6. Asymmetric 14-Spire Jagged Glacial Iceberg Fan (Reference #3 Ice / #5 Jingliu)
	add_child(ice_glacier_rig)
	var ice_mat := ShaderMaterial.new()
	ice_mat.shader = ICE_CRYSTAL_SHADER
	for k in 14:
		var ang := TAU*float(k)/14.0+0.15*sin(float(k)*2.7)
		var ring_r := 0.85+float(k%3)*1.15
		var h_sp := 2.4+float((k*5)%4)*1.15
		var sp := shard(ice_glacier_rig,Vector3(cos(ang)*ring_r,h_sp*0.36,sin(ang)*ring_r),0.36+0.12*float(k%2),h_sp,"7ef9ff")
		sp.material_override = ice_mat
		sp.rotation = Vector3(sin(ang)*0.48,ang,-cos(ang)*0.48)
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	ice_glacier_rig.hide()

	# 7. Ref #3 Tiles 2 & 6 — Towering Volumetric Sky-to-Ground Light / Flame / Thunder Pillars (pool of 3)
	var p_cyl := CylinderMesh.new()
	p_cyl.top_radius = 0.55
	p_cyl.bottom_radius = 1.15
	p_cyl.height = 16.0
	p_cyl.radial_segments = 20
	var p_core := CylinderMesh.new()
	p_core.top_radius = 0.22
	p_core.bottom_radius = 0.42
	p_core.height = 16.5
	p_core.radial_segments = 14
	var p_flare := TorusMesh.new()
	p_flare.inner_radius = 1.1
	p_flare.outer_radius = 2.6
	p_flare.rings = 28
	p_flare.ring_segments = 8
	for i in 3:
		var proot := Node3D.new()
		var outer_m := StandardMaterial3D.new()
		outer_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		outer_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		outer_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		outer_m.cull_mode = BaseMaterial3D.CULL_DISABLED
		outer_m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		var core_m := outer_m.duplicate() as StandardMaterial3D
		var om := MeshInstance3D.new()
		om.mesh = p_cyl; om.position.y = 8.0; om.material_override = outer_m
		om.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		proot.add_child(om)
		var cm := MeshInstance3D.new()
		cm.mesh = p_core; cm.position.y = 8.2; cm.material_override = core_m
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		proot.add_child(cm)
		var fm := MeshInstance3D.new()
		fm.mesh = p_flare; fm.position.y = 0.14; fm.scale = Vector3(1.0,0.08,1.0); fm.material_override = outer_m
		fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		proot.add_child(fm)
		add_child(proot)
		proot.hide()
		sky_pillars.append({"node":proot,"outer":outer_m,"core":core_m,"age":-1.0,"max":0.72,"rad":1.2,"col":Color("ffd25a")})

	# 8. Ref #3 Tile 5 — Translucent Swirling Hydro Water Sphere + 3 Tidal Vortex Foam Arms!
	add_child(hydro_dome_rig)
	hydro_dome_mat = StandardMaterial3D.new()
	hydro_dome_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hydro_dome_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hydro_dome_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	hydro_dome_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	hydro_dome_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	hydro_dome_mat.albedo_color = Color(0.28,0.92,1.0,0.44)
	var h_sph := SphereMesh.new()
	h_sph.radius = 2.05; h_sph.height = 4.10; h_sph.radial_segments = 28; h_sph.rings = 16
	var h_orb := MeshInstance3D.new()
	h_orb.mesh = h_sph; h_orb.position.y = 1.65; h_orb.material_override = hydro_dome_mat
	h_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hydro_dome_rig.add_child(h_orb)
	var h_tor := TorusMesh.new()
	h_tor.inner_radius = 2.15; h_tor.outer_radius = 3.65; h_tor.rings = 32; h_tor.ring_segments = 8
	for w in 3:
		var wt := MeshInstance3D.new()
		wt.mesh = h_tor
		wt.position.y = 0.18 + float(w) * 0.42
		wt.scale = Vector3(1.0 + float(w) * 0.16,0.14,0.82 + float(w) * 0.14)
		wt.rotation = Vector3(0.18 * float(w),float(w) * 2.1,0.14 * float(w - 1))
		wt.material_override = hydro_dome_mat
		wt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hydro_dome_rig.add_child(wt)
	hydro_dome_rig.hide()

	# 9. Ref #3 Tile 8 — 3D Cosmic Nebula & Geometric Star-Constellation Web!
	add_child(nebula_web_rig)
	nebula_star_mat = StandardMaterial3D.new()
	nebula_star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nebula_star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	nebula_star_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	nebula_star_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	nebula_star_mat.albedo_color = Color(0.85,0.98,1.0,0.95)
	nebula_line_mat = nebula_star_mat.duplicate() as StandardMaterial3D
	nebula_line_mat.albedo_color = Color(0.42,0.82,1.0,0.68)
	var star_pts:Array[Vector3] = [
		Vector3(-2.6,1.4,-1.2),Vector3(-1.4,2.8,-0.6),Vector3(0.0,3.4,0.2),Vector3(1.5,2.7,-0.5),Vector3(2.8,1.5,-1.0),
		Vector3(-2.1,0.9,1.4),Vector3(-0.7,1.9,1.6),Vector3(0.8,2.1,1.5),Vector3(2.2,1.1,1.3),
		Vector3(-1.2,3.9,-1.8),Vector3(1.1,4.1,-1.6),Vector3(0.0,1.2,-2.2)
	]
	var s_m := PrismMesh.new()
	s_m.size = Vector3(0.28,0.44,0.28)
	for pt in star_pts:
		var sm := MeshInstance3D.new()
		sm.mesh = s_m; sm.position = pt; sm.material_override = nebula_star_mat
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nebula_web_rig.add_child(sm)
	var pairs := [[0,1],[1,2],[2,3],[3,4],[5,6],[6,7],[7,8],[1,6],[2,7],[3,8],[1,9],[9,2],[2,10],[10,3],[0,11],[11,4]]
	var ray_m := BoxMesh.new()
	ray_m.size = Vector3(0.045,0.045,1.0)
	for pr in pairs:
		var a:Vector3 = star_pts[int(pr[0])]
		var b:Vector3 = star_pts[int(pr[1])]
		var mid := (a + b) * 0.5
		var seg := MeshInstance3D.new()
		seg.mesh = ray_m
		seg.position = mid
		seg.scale = Vector3(1.0,1.0,maxf(0.1,a.distance_to(b)))
		seg.look_at_from_position(mid,b,Vector3.UP)
		seg.material_override = nebula_line_mat
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nebula_web_rig.add_child(seg)
	nebula_web_rig.hide()

	# 10. Ref #2 Astral Chain Blade-Lock Radial Spark Starburst + Violet Rim Energy Streaks!
	add_child(clash_starburst_rig)
	clash_spark_mat = StandardMaterial3D.new()
	clash_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	clash_spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clash_spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	clash_spark_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	clash_spark_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	clash_spark_mat.albedo_color = Color(1.0,0.72,0.22,0.96)
	clash_violet_mat = clash_spark_mat.duplicate() as StandardMaterial3D
	clash_violet_mat.albedo_color = Color(0.84,0.34,1.0,0.82)
	var needle_m := PrismMesh.new()
	needle_m.size = Vector3(0.055,1.45,0.045)
	var flare_m := PrismMesh.new()
	flare_m.size = Vector3(0.18,2.85,0.12)
	# Central incandescent 4-point cross-flare right at blade intersection
	for fc in 2:
		var fl := MeshInstance3D.new()
		fl.mesh = flare_m
		fl.rotation.z = PI * 0.25 + float(fc) * PI * 0.5
		fl.material_override = clash_spark_mat
		fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		clash_starburst_rig.add_child(fl)
	# 32 Radial blazing orange-gold & magenta spark streaks blasting outward (Ref #2!)
	for sp_i in 32:
		var nd := MeshInstance3D.new()
		nd.mesh = needle_m
		var phi := TAU * float(sp_i) / 32.0 + 0.13 * float(sp_i % 3)
		var elev := lerpf(-0.68,0.72,float((sp_i * 7) % 11) / 10.0)
		var dir_v := Vector3(cos(phi) * cos(elev),sin(elev),sin(phi) * cos(elev)).normalized()
		nd.position = dir_v * (0.48 + 0.34 * float(sp_i % 4))
		nd.look_at_from_position(nd.position,nd.position + dir_v,Vector3.UP)
		nd.rotate_object_local(Vector3.RIGHT,PI * 0.5)
		nd.scale = Vector3(0.75 + 0.35 * float(sp_i % 3),0.72 + 0.58 * float((sp_i + 1) % 3),0.75)
		nd.material_override = clash_violet_mat if (sp_i % 4 == 0) else clash_spark_mat
		nd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		clash_starburst_rig.add_child(nd)
	clash_starburst_rig.hide()

	# 11. Phase 6B-2: Boss Victory Finisher — X-Slash Light Cut + 36 Rising Light Shards + Triumph Ring!
	add_child(victory_shatter_rig)
	victory_slash_mat = StandardMaterial3D.new()
	victory_slash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	victory_slash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	victory_slash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	victory_slash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	victory_slash_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	victory_slash_mat.albedo_color = Color(1.0,0.92,0.58,0.96)
	victory_shard_mat = victory_slash_mat.duplicate() as StandardMaterial3D
	victory_shard_mat.albedo_color = Color(0.55,0.94,1.0,0.92)
	var cut_m := BoxMesh.new()
	cut_m.size = Vector3(11.5,0.22,0.08)
	for ci in 2:
		var cm := MeshInstance3D.new()
		cm.name = "CutPlane_" + str(ci)
		cm.mesh = cut_m
		cm.position = Vector3(0.0,1.65,0.0)
		cm.rotation = Vector3(0.0,0.0,0.46 if ci == 0 else -0.46)
		cm.material_override = victory_slash_mat
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		victory_shatter_rig.add_child(cm)
	var v_ring_m := TorusMesh.new()
	v_ring_m.inner_radius = 1.65
	v_ring_m.outer_radius = 1.92
	v_ring_m.rings = 32
	v_ring_m.ring_segments = 8
	victory_ring = MeshInstance3D.new()
	victory_ring.mesh = v_ring_m
	victory_ring.position = Vector3(0.0,0.25,0.0)
	victory_ring.material_override = victory_slash_mat
	victory_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	victory_shatter_rig.add_child(victory_ring)
	var sh_m := PrismMesh.new()
	sh_m.size = Vector3(0.16,0.42,0.12)
	victory_shards.clear()
	for si in 36:
		var sm := MeshInstance3D.new()
		sm.mesh = sh_m
		sm.material_override = victory_shard_mat if (si % 2 == 0) else victory_slash_mat
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		victory_shatter_rig.add_child(sm)
		var phi := TAU * float(si) / 36.0 + 0.19 * float(si % 5)
		var spd := 2.4 + 3.2 * float((si * 7) % 11) / 10.0
		var up_v := 1.8 + 3.8 * float((si * 3) % 9) / 8.0
		victory_shards.append({
			"node":sm,
			"vel":Vector3(cos(phi) * spd,up_v,sin(phi) * spd),
			"spin":Vector3(2.8 + float(si % 4),3.6 - float(si % 3),2.2 + float(si % 5)),
			"base_y":0.65 + 1.85 * float(si % 6) / 5.0
		})
	victory_shatter_rig.hide()

func trigger_victory_shatter(boss_pos:Vector3,hero_pos:Vector3,elem_col:Color):
	if reduced: return
	victory_shatter_age = 0.0
	victory_shatter_rig.position = Vector3(boss_pos.x,0.0,boss_pos.z)
	var fwd := boss_pos - hero_pos
	fwd.y = 0.0
	if fwd.length_squared() > 0.01:
		victory_shatter_rig.rotation.y = atan2(-fwd.x,-fwd.z)
	victory_slash_mat.albedo_color = Color(1.0,0.94,0.62,0.98)
	victory_shard_mat.albedo_color = Color(elem_col.r,elem_col.g,elem_col.b,0.95)
	victory_shatter_rig.show()
	spawn_dust_ring(Vector3(boss_pos.x,0.0,boss_pos.z),Color("fff4c2"),elem_col,Color("0e1424"),10.5,0.85)
	spawn_slash_cross(Vector3(boss_pos.x,0.0,boss_pos.z),Color("fff8dc"),elem_col,Color("1a0a24"),4,7.4,0.44)
	flash_light.position = boss_pos + Vector3.UP * 2.2
	flash_light.light_color = Color("fff0b8").lerp(elem_col,0.45)
	flash_energy = 7.2
	flash_age = 0.0
	flash_max = 0.65
	flash_light.show()

func spawn_fire_plume(pos:Vector3,core:Color,mid:Color,smoke:Color,count:=3,size_to:=5.2,dur:=0.78):
	if reduced: return
	for k in count:
		var s:Dictionary = fire_plumes[fire_cursor]
		fire_cursor = (fire_cursor+1)%fire_plumes.size()
		var off := Vector3.ZERO if k==0 else Vector3(cos(float(k)*2.1)*1.45,0.2*float(k),sin(float(k)*2.1)*1.45)
		s.age = -0.05*float(k)
		s.max = dur*(0.88+0.18*float(k%2))
		s.from = size_to*0.36
		s.to = size_to*(1.05-0.14*float(k))
		s.rise = 1.6+0.7*float(k)
		s.base_y = pos.y+0.85+0.35*float(k)
		var n:MeshInstance3D = s.node
		n.position = Vector3(pos.x+off.x,float(s.base_y),pos.z+off.z)
		n.scale = Vector3.ONE*float(s.from)
		s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.38)
		s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.16)
		s.mat.set_shader_parameter("smoke_col",Vector3(smoke.r,smoke.g,smoke.b))
		s.mat.set_shader_parameter("spin_rad",float(k)*1.37)
		s.mat.set_shader_parameter("opacity",0.92)
		s.mat.set_shader_parameter("progress",0.0)
		n.show()

func spawn_bolt_curtain(pos:Vector3,core:Color,mid:Color,count:=3,height:=9.5,dur:=0.42):
	if reduced: return
	for k in count:
		var s:Dictionary = bolt_curtains[bolt_cursor]
		bolt_cursor = (bolt_cursor+1)%bolt_curtains.size()
		var ang := float(k)*PI/float(maxi(1,count))+randf_range(-0.25,0.25)
		var off := Vector3.ZERO if k==0 else Vector3(cos(ang*2.0)*1.35,0.0,sin(ang*2.0)*1.35)
		s.age = 0.0
		s.max = dur*(0.85+0.25*float(k%2))
		var n:MeshInstance3D = s.node
		n.position = Vector3(pos.x+off.x,pos.y+height*0.48,pos.z+off.z)
		n.rotation = Vector3(randf_range(-0.18,0.18),ang,randf_range(-0.22,0.22))
		n.scale = Vector3(height*0.48,height,1.0)
		s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.52)
		s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.24)
		s.mat.set_shader_parameter("smoke_col",Vector3(0.02,0.03,0.08))
		s.mat.set_shader_parameter("opacity",0.95)
		s.mat.set_shader_parameter("progress",0.0)
		n.show()

func spawn_slash_cross(pos:Vector3,core:Color,mid:Color,ink_c:Color,count:=3,size_v:=5.2,dur:=0.32):
	if reduced: return
	for k in count:
		var s:Dictionary = slash_arcs[slash_cursor]
		slash_cursor = (slash_cursor+1)%slash_arcs.size()
		s.age = -0.045*float(k)
		s.max = dur
		s.size = size_v*(0.92+0.18*float(k%2))
		s.spin0 = randf()*TAU
		s.spin_spd = (5.2 if k%2==0 else -5.2)
		var n:MeshInstance3D = s.node
		n.position = pos+Vector3(randf_range(-0.4,0.4),1.05+0.28*float(k%3),randf_range(-0.4,0.4))
		# Distinct dramatic anime slash planes (diagonal, reverse diagonal, horizontal, steep cut)
		var tilt_x:float = [0.46,-0.52,0.12,0.92,-0.88][k%5]
		var tilt_z:float = [0.38,-0.44,-0.22,0.58,-0.62][k%5]
		n.rotation = Vector3(tilt_x,float(k)*1.15+randf_range(-0.3,0.3),tilt_z)
		n.scale = Vector3.ONE*(float(s.size)*0.65)
		s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.48)
		s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.18)
		s.mat.set_shader_parameter("smoke_col",Vector3(ink_c.r,ink_c.g,ink_c.b))
		s.mat.set_shader_parameter("opacity",0.94)
		s.mat.set_shader_parameter("progress",0.0)
		n.show()

func spawn_distortion(pos:Vector3,rim:Color,from_s:=0.8,to_s:=7.8,dur:=0.42,str_v:=0.036):
	if reduced: return
	var s:Dictionary = distorts[distort_cursor]
	distort_cursor = (distort_cursor+1)%distorts.size()
	s.age = 0.0
	s.max = dur
	s.from = from_s
	s.to = to_s
	s.str = str_v
	var n:MeshInstance3D = s.node
	n.position = Vector3(pos.x,pos.y+1.1,pos.z)
	n.scale = Vector3.ONE*from_s
	s.mat.set_shader_parameter("rim_tint",Vector3(rim.r,rim.g,rim.b))
	s.mat.set_shader_parameter("strength",str_v)
	s.mat.set_shader_parameter("fade",1.0)
	n.show()

func spawn_dust_ring(pos:Vector3,core:Color,mid:Color,smoke:Color,to_s:=9.2,dur:=0.62):
	if reduced: return
	var s:Dictionary = dust_rings[dust_cursor]
	dust_cursor = (dust_cursor+1)%dust_rings.size()
	s.age = 0.0
	s.max = dur
	s.from = to_s*0.22
	s.to = to_s
	var n:MeshInstance3D = s.node
	n.position = Vector3(pos.x,0.09,pos.z)
	n.rotation.y = randf()*TAU
	n.scale = Vector3.ONE*float(s.from)
	s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.12)
	s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b))
	s.mat.set_shader_parameter("smoke_col",Vector3(smoke.r,smoke.g,smoke.b))
	s.mat.set_shader_parameter("opacity",0.82)
	s.mat.set_shader_parameter("progress",0.0)
	n.show()

func spawn_ice_glacier(pos:Vector3,dur:=1.15,scale_v:=1.0):
	if reduced: return
	ice_glacier_age = 0.0
	ice_glacier_max = dur
	ice_glacier_rig.position = Vector3(pos.x,0.0,pos.z)
	ice_glacier_rig.rotation.y = randf()*TAU
	ice_glacier_rig.scale = Vector3(scale_v,0.12,scale_v)
	ice_glacier_rig.show()

func spawn_sky_pillar(pos:Vector3,col:Color,rad:=1.2,dur:=0.72):
	if reduced or sky_pillars.is_empty(): return
	var s:Dictionary = sky_pillars[pillar_cursor]
	pillar_cursor = (pillar_cursor + 1) % sky_pillars.size()
	s.age = 0.0
	s.max = dur
	s.rad = rad
	s.col = col
	var n:Node3D = s.node
	n.position = Vector3(pos.x,0.0,pos.z)
	n.scale = Vector3(rad * 0.35,1.0,rad * 0.35)
	s.outer.albedo_color = Color(col.r,col.g,col.b,0.72)
	s.core.albedo_color = Color(1.0,0.98,0.92,0.92)
	n.show()

func spawn_hydro_dome(pos:Vector3,scale_v:=1.15,dur:=0.96):
	if reduced: return
	hydro_dome_age = 0.0
	hydro_dome_max = dur
	hydro_dome_rig.position = Vector3(pos.x,0.0,pos.z)
	hydro_dome_rig.scale = Vector3.ONE * (scale_v * 0.35)
	hydro_dome_rig.show()

func spawn_nebula_web(pos:Vector3,col:Color,scale_v:=1.18,dur:=1.08):
	if reduced: return
	nebula_web_age = 0.0
	nebula_web_max = dur
	nebula_web_rig.position = Vector3(pos.x,0.0,pos.z)
	nebula_web_rig.rotation.y = randf() * TAU
	nebula_web_rig.scale = Vector3.ONE * (scale_v * 0.42)
	nebula_line_mat.albedo_color = Color(col.r,col.g,col.b,0.74)
	nebula_web_rig.show()

func spawn_clash_starburst(pos:Vector3,scale_v:=1.15,dur:=0.42):
	if reduced: return
	clash_starburst_age = 0.0
	clash_starburst_max = dur
	clash_starburst_rig.position = pos
	clash_starburst_rig.rotation = Vector3(randf_range(-0.18,0.18),randf() * TAU,randf_range(-0.18,0.18))
	clash_starburst_rig.scale = Vector3.ONE * (scale_v * 0.45)
	clash_starburst_rig.show()

func make_vortex_mat(core:Color,mid:Color,ink_c:Color,mode_i:int,twist_v:=4.5,spd:=4.2,rim_p:=2.2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = VORTEX_SHADER
	m.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.38)
	m.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.18)
	m.set_shader_parameter("ink_col",Vector3(ink_c.r,ink_c.g,ink_c.b))
	m.set_shader_parameter("mode",mode_i)
	m.set_shader_parameter("twist",twist_v)
	m.set_shader_parameter("speed",spd)
	m.set_shader_parameter("rim_power",rim_p)
	m.set_shader_parameter("intensity",0.86)
	m.set_shader_parameter("fade",1.0)
	return m

func build_particle_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	for i in 64:
		var fi := float(i)
		var phi := fi*2.399963
		var r := 0.85+2.45*fmod(fi*0.618034,1.0)
		var yv := -0.45+2.65*fmod(fi*0.381966,1.0)
		var vel := Vector3(cos(phi)*r,yv,sin(phi)*r)
		var meta := Vector2(fmod(fi*0.754877,1.0),fmod(fi*0.569840,1.0))
		for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
			verts.append(vel)
			uvs.append(corner)
			uv2s.append(meta)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_TEX_UV2] = uv2s
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	return m

func build_pools():
	# 1. Pool of 4 Ground/Sky Arcane Magic Circles
	var c_plane := PlaneMesh.new()
	c_plane.size = Vector2(1.0,1.0)
	for i in 4:
		var mi := MeshInstance3D.new()
		mi.mesh = c_plane
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = CIRCLE_SHADER
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		circles.append({"node":mi,"mat":mat,"age":-1.0,"max":0.8,"size":4.0})

	# 2. Pool of 4 64-Particle Elemental GPU Bursts
	var p_mesh := build_particle_mesh()
	for i in 4:
		var mi := MeshInstance3D.new()
		mi.mesh = p_mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = BURST_SHADER
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		bursts.append({"node":mi,"mat":mat,"age":-1.0,"max":0.7})

	# 3. Pool of 3 Expanding 3D Fresnel Shockwave Spheres
	var s_sph := SphereMesh.new()
	s_sph.radius = 1.0
	s_sph.height = 2.0
	s_sph.radial_segments = 24
	s_sph.rings = 14
	for i in 3:
		var mi := MeshInstance3D.new()
		mi.mesh = s_sph
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := make_vortex_mat(Color("d8fbff"),Color("45e8ff"),Color("080c20"),2,3.2,3.5,3.4)
		mat.set_shader_parameter("intensity",0.54)
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		shocks.append({"node":mi,"mat":mat,"age":-1.0,"max":0.45,"from":0.5,"to":4.2})

	# 4. Procedural Branching 3D Jagged Lightning Bolt Cluster (6 multi-segment jagged ribs)
	add_child(bolts_root)
	bolts_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bolts_mat.albedo_color = Color("d8f8ff")
	bolts_mat.emission_enabled = true
	bolts_mat.emission = Color("6cf2ff")
	bolts_mat.emission_energy_multiplier = 4.2
	for b_i in 6:
		var ang := TAU*float(b_i)/6.0
		var b_piv := joint(bolts_root,Vector3(cos(ang)*1.35,0.0,sin(ang)*1.35))
		var cur := Vector3(0,0.05,0)
		for seg_i in 5:
			var nxt := Vector3(sin(float(b_i*7+seg_i*3))*0.52,float(seg_i+1)*1.35,cos(float(b_i*5+seg_i*4))*0.52)
			var mid := cur.lerp(nxt,0.5)
			var seg_len := cur.distance_to(nxt)
			var c_bolt := column(b_piv,mid,0.042,0.065,seg_len,"+a8f6ff",5)
			c_bolt.material_override = bolts_mat
			c_bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c_bolt.basis = Basis(Quaternion(Vector3.UP,(nxt-cur).normalized()))
			cur = nxt
	bolts_root.hide()

	# 5. Persistent Elemental Floor Aftermath Rune
	aftermath_mesh = MeshInstance3D.new()
	aftermath_mesh.mesh = c_plane
	aftermath_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	aftermath_mat.shader = CIRCLE_SHADER
	aftermath_mesh.material_override = aftermath_mat
	add_child(aftermath_mesh)
	aftermath_mesh.hide()

	# 6. Dynamic Elemental Impact Bounce Light
	flash_light.omni_range = 10.5
	flash_light.omni_attenuation = 1.35
	flash_light.shadow_enabled = false
	add_child(flash_light)
	flash_light.hide()

	# 7. Pool of 3 Lavish Expanding Double-Ring Radial Light Crowns (adds anime grandeur to ALL 28 skills!)
	var cr_cyl := CylinderMesh.new()
	cr_cyl.top_radius = 1.55
	cr_cyl.bottom_radius = 1.05
	cr_cyl.height = 3.2
	cr_cyl.radial_segments = 24
	cr_cyl.cap_top = false
	cr_cyl.cap_bottom = false
	for i in 3:
		var root_c := joint(self,Vector3.ZERO)
		var mat := make_vortex_mat(Color("ffffff"),Color("5cf2ff"),Color("060a1e"),1,5.5,6.0,1.9)
		var cyl_m := place(root_c,cr_cyl,Vector3(0,1.6,0),"+7ef9ff")
		cyl_m.material_override = mat
		cyl_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var h1 := hoop(root_c,Vector3(0,0.45,0),1.45,0.045,"+fff0c2")
		h1.rotation.x = PI*0.5
		var h2 := hoop(root_c,Vector3(0,1.25,0),1.95,0.032,"+6ef5ff")
		h2.rotation.x = PI*0.5
		root_c.hide()
		crowns.append({"node":root_c,"mat":mat,"r1":h1,"r2":h2,"age":-1.0,"max":0.56,"scale":1.0})

func build_new_skill_rigs():
	# 21. Thủy Long Toàn (WATER_VORTEX — Ảnh 3 bottom-left: Glassy Aqua Sphere + Swirling Hydro Rings!)
	add_child(water_vortex_rig)
	water_dome_mat = make_vortex_mat(Color("e2ffff"),Color("2ecfff"),Color("051c36"),2,5.5,4.8,2.1)
	water_ring_mat = make_vortex_mat(Color("d6fcff"),Color("22b8f5"),Color("041730"),0,6.8,5.6,1.6)
	var w_sph := SphereMesh.new()
	w_sph.radius = 1.48
	w_sph.height = 2.96
	w_sph.radial_segments = 24
	w_sph.rings = 14
	var w_dome := place(water_vortex_rig,w_sph,Vector3(0,1.42,0),"+6cf2ff")
	w_dome.material_override = water_dome_mat
	w_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for r_i in 2:
		var cyl := CylinderMesh.new()
		cyl.top_radius = 2.65+float(r_i)*0.95
		cyl.bottom_radius = 1.65+float(r_i)*0.70
		cyl.height = 1.35-float(r_i)*0.32
		cyl.radial_segments = 28
		cyl.cap_top = false
		cyl.cap_bottom = false
		var w_swirl := place(water_vortex_rig,cyl,Vector3(0,0.55+float(r_i)*0.22,0),"+4fe4ff")
		w_swirl.material_override = water_ring_mat
		w_swirl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_vortex_rig.hide()

	# 22. Nhật Thực Bạo Phá (SOLAR_NOVA — Ảnh 3 bottom-3rd: Radial Star-Shaped Nuclear Flame Burst!)
	add_child(solar_nova_rig)
	solar_disk_mat = make_vortex_mat(Color("fff6cc"),Color("ff5e14"),Color("2b0502"),3,5.2,5.8,1.5)
	solar_shell_mat = make_vortex_mat(Color("ffea99"),Color("ff440a"),Color("240302"),0,5.5,6.4,1.9)
	var nov_pl := PlaneMesh.new()
	nov_pl.size = Vector2(7.8,7.8)
	var nov_disc := place(solar_nova_rig,nov_pl,Vector3(0,0.22,0),"+ff7b24")
	nov_disc.material_override = solar_disk_mat
	nov_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var nov_sph := SphereMesh.new()
	nov_sph.radius = 2.15
	nov_sph.height = 4.30
	nov_sph.radial_segments = 22
	nov_sph.rings = 12
	var nov_core := place(solar_nova_rig,nov_sph,Vector3(0,1.45,0),"+ff8c29")
	nov_core.material_override = solar_shell_mat
	nov_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for p_i in 8:
		var ang := TAU*float(p_i)/8.0
		var pet := joint(solar_nova_rig,Vector3(cos(ang)*1.25,0.45,sin(ang)*1.25))
		pet.rotation = Vector3(0.0,-ang,0.0)
		var f_sp := shard(pet,Vector3(0,0.95,0),0.46,2.85,"+ff6a18" if p_i%2==0 else "+ffd452")
		f_sp.material_override = solar_shell_mat
		f_sp.rotation.z = -0.82
		f_sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	solar_nova_rig.hide()

	# 23. Cửu Thiên Thần Lôi (HEAVEN_SMITE — Ảnh 3 top-2nd: Sky-Piercing Divine Light Column + Helices!)
	add_child(heaven_smite_rig)
	smite_beam_mat = make_vortex_mat(Color("fffdf0"),Color("ffcf54"),Color("1f1202"),1,4.8,7.2,1.6)
	smite_spiral_mat = make_vortex_mat(Color("e6fcff"),Color("52e5ff"),Color("08142b"),0,7.5,6.8,1.8)
	var sm_in := CylinderMesh.new()
	sm_in.top_radius = 0.65
	sm_in.bottom_radius = 1.05
	sm_in.height = 14.5
	sm_in.radial_segments = 24
	sm_in.cap_top = false
	sm_in.cap_bottom = false
	var sm_m1 := place(heaven_smite_rig,sm_in,Vector3(0,7.25,0),"+fff0a6")
	sm_m1.material_override = smite_beam_mat
	sm_m1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm_out := CylinderMesh.new()
	sm_out.top_radius = 2.05
	sm_out.bottom_radius = 1.45
	sm_out.height = 12.0
	sm_out.radial_segments = 24
	sm_out.cap_top = false
	sm_out.cap_bottom = false
	var sm_m2 := place(heaven_smite_rig,sm_out,Vector3(0,6.0,0),"+7cf5ff")
	sm_m2.material_override = smite_spiral_mat
	sm_m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for r_i in 3:
		var hr := hoop(heaven_smite_rig,Vector3(0,0.85+float(r_i)*2.4,0),1.85+float(r_i)*0.45,0.06,"+ffe380" if r_i%2==0 else "+7df7ff")
		hr.rotation.x = PI*0.5+0.12*float(r_i-1)
	heaven_smite_rig.hide()

	# 24. Ảnh Nguyệt Liên Trảm (PHANTOM_BLOSSOM — Omnidirectional 8-Slash Anime Web + 4 Phantom Clones!)
	add_child(phantom_blossom_rig)
	blossom_slash_mat = make_vortex_mat(Color("fff0fa"),Color("ff2e88"),Color("1c0416"),0,4.2,6.5,1.5)
	for i in 8:
		var ang := TAU*float(i)/8.0
		var sl := joint(phantom_blossom_rig,Vector3(cos(ang)*0.75,1.15+0.42*sin(float(i)*1.9),sin(ang)*0.75))
		sl.rotation = Vector3(0.75*cos(float(i)*1.3),ang,0.82*sin(float(i)*2.1))
		var s_mesh := shard(sl,Vector3.ZERO,0.12,4.8,"+ff3385" if i%2==0 else "+6ff5ff")
		s_mesh.material_override = blossom_slash_mat
		s_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c_i in 4:
		var a2 := TAU*float(c_i)/4.0+0.4
		var cl := joint(phantom_blossom_rig,Vector3(cos(a2)*2.65,0.0,sin(a2)*2.65))
		cl.rotation.y = atan2(-cos(a2),-sin(a2))
		var torso_c := column(cl,Vector3(0,1.0,0),0.22,0.14,1.15,"+d45eff" if c_i%2==0 else "+62f2ff",8)
		torso_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var head_c := shard(cl,Vector3(0,1.68,0),0.14,0.34,"+fff0fa")
		head_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	phantom_blossom_rig.hide()

	# 25. Địa Chấn Nham Thạch (EARTH_QUAKE — 10 Jagged Tectonic Obsidian-Gold Monolith Spires!)
	add_child(earth_quake_rig)
	for i in 10:
		var inner_e := i<4
		var ang := TAU*float(i if inner_e else i-4)/(4.0 if inner_e else 6.0)+0.25
		var rad := 1.15 if inner_e else 2.55
		var piv := joint(earth_quake_rig,Vector3(cos(ang)*rad,0.0,sin(ang)*rad))
		piv.rotation = Vector3(0.0,-ang,0.0)
		var sp_e := shard(piv,Vector3(0,1.15 if inner_e else 0.88,0),0.36 if inner_e else 0.28,2.75 if inner_e else 2.15,"262130")
		sp_e.rotation.z = -0.22 if inner_e else -0.44
		var vein_e := shard(piv,Vector3(0,1.05 if inner_e else 0.80,0),0.14,2.35 if inner_e else 1.85,"+ffb838" if i%2==0 else "+ff661a")
		vein_e.rotation.z = sp_e.rotation.z
		vein_e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	earth_quake_rig.hide()

	# 26. Cuồng Phong Liệt Nhận (WIND_TEMPEST — Double-Shell Emerald Cyclone + 6 Orbiting Gale Blades!)
	add_child(wind_tempest_rig)
	wind_core_mat = make_vortex_mat(Color("e8fff5"),Color("2ef598"),Color("042218"),0,7.2,8.0,1.7)
	wind_outer_mat = make_vortex_mat(Color("d6ffec"),Color("52f2ff"),Color("041f22"),0,-5.8,6.8,2.0)
	var wc1 := CylinderMesh.new()
	wc1.top_radius = 2.05; wc1.bottom_radius = 0.65; wc1.height = 6.6; wc1.radial_segments = 24; wc1.cap_top = false; wc1.cap_bottom = false
	var wm1 := place(wind_tempest_rig,wc1,Vector3(0,3.3,0),"+42f59e")
	wm1.material_override = wind_core_mat
	wm1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wc2 := CylinderMesh.new()
	wc2.top_radius = 3.15; wc2.bottom_radius = 1.25; wc2.height = 5.4; wc2.radial_segments = 24; wc2.cap_top = false; wc2.cap_bottom = false
	var wm2 := place(wind_tempest_rig,wc2,Vector3(0,2.7,0),"+6cf7e6")
	wm2.material_override = wind_outer_mat
	wm2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 6:
		var ang := TAU*float(k)/6.0
		var wb := joint(wind_tempest_rig,Vector3(cos(ang)*2.35,0.85+float(k)*0.68,sin(ang)*2.35))
		wb.rotation = Vector3(0.28,-ang,0.72)
		var blade_w := shard(wb,Vector3.ZERO,0.16,1.85,"+5cf7b0" if k%2==0 else "+9efaff")
		blade_w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wind_tempest_rig.hide()

	# 27. Huyền Mộc Hoa Vũ (NATURE_BLOOM — Luminous 3D Spirit-Sakura Tree Canopy & Floating Blossoms!)
	add_child(nature_bloom_rig)
	nature_aura_mat = make_vortex_mat(Color("fff0f8"),Color("ff70b8"),Color("1a0616"),2,4.2,3.6,2.2)
	column(nature_bloom_rig,Vector3(0,1.65,0),0.26,0.42,3.3,"3b222e",10)
	for br in 6:
		var ang := TAU*float(br)/6.0
		var b_node := joint(nature_bloom_rig,Vector3(cos(ang)*0.22,2.45+0.22*(br%2),sin(ang)*0.22))
		b_node.rotation = Vector3(0.0,-ang,-0.78)
		column(b_node,Vector3(0,1.05,0),0.07,0.14,2.1,"4a2b38",7)
		var canopy_s := SphereMesh.new()
		canopy_s.radius = 1.15; canopy_s.height = 1.45; canopy_s.radial_segments = 14; canopy_s.rings = 8
		var can_m := place(b_node,canopy_s,Vector3(0,2.1,0),"+ff7ac4" if br%2==0 else "+7cf7b8")
		can_m.material_override = nature_aura_mat
		can_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(nature_bloom_rig,Vector3(0,0.45,0),2.65,0.045,"+7cf7b8").rotation.x = PI*0.5
	hoop(nature_bloom_rig,Vector3(0,2.85,0),3.15,0.040,"+ff85c8").rotation.x = PI*0.5
	nature_bloom_rig.hide()

	# 28. Băng Hỏa Lưỡng Nghi (DUAL_ECLIPSE — Twin Orbiting Glacial Frost & Molten Fire Pillars!)
	add_child(dual_eclipse_rig)
	dual_ice_mat = make_vortex_mat(Color("ebffff"),Color("3ee8ff"),Color("061630"),0,6.8,7.4,1.7)
	dual_fire_mat = make_vortex_mat(Color("fff4c2"),Color("ff5212"),Color("260402"),0,-6.8,7.4,1.7)
	var d_cyl := CylinderMesh.new()
	d_cyl.top_radius = 1.35; d_cyl.bottom_radius = 0.65; d_cyl.height = 7.4; d_cyl.radial_segments = 22; d_cyl.cap_top = false; d_cyl.cap_bottom = false
	var ice_p := place(dual_eclipse_rig,d_cyl,Vector3(-1.45,3.7,0),"+6cf5ff")
	ice_p.material_override = dual_ice_mat
	ice_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fire_p := place(dual_eclipse_rig,d_cyl,Vector3(1.45,3.7,0),"+ff661c")
	fire_p.material_override = dual_fire_mat
	fire_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 8:
		var ang := TAU*float(k)/8.0
		var is_ice_k := k%2==0
		var piv := joint(dual_eclipse_rig,Vector3(cos(ang)*2.35,0.2,sin(ang)*2.35))
		piv.rotation = Vector3(0,-ang,0)
		var sp_d := shard(piv,Vector3(0,1.05,0),0.24,2.35,"+7ef9ff" if is_ice_k else "+ff7324")
		sp_d.rotation.z = -0.45
		sp_d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(dual_eclipse_rig,Vector3(0,2.2,0),2.85,0.065,"+6ef5ff").rotation = Vector3(0.6,0,0.4)
	hoop(dual_eclipse_rig,Vector3(0,2.2,0),2.85,0.065,"+ff6a1c").rotation = Vector3(-0.6,0,-0.4)
	dual_eclipse_rig.hide()

	# 29. Liên Hoàn Bộc Phá (GATLING_RUSH — 5 Blazing Combat Afterimages + 10 Supersonic Shock Cones!)
	add_child(gatling_rig)
	for c_i in 5:
		var ang := TAU*float(c_i)/5.0
		var cl := joint(gatling_rig,Vector3(cos(ang)*2.3,0.0,sin(ang)*2.3))
		cl.rotation.y = atan2(-cos(ang),-sin(ang))
		column(cl,Vector3(0,1.0,0),0.24,0.16,1.18,"+ff3355" if c_i%2==0 else "+ffbe3b",8).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shard(cl,Vector3(0,1.68,0),0.16,0.36,"+fff2c4").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sr := hoop(cl,Vector3(0,1.15,-1.05),0.85,0.055,"+ff5270" if c_i%2==0 else "+ffd452")
		sr.rotation.x = 0.0
	for s_i in 10:
		var a2 := TAU*float(s_i)/10.0
		var sp := joint(gatling_rig,Vector3(cos(a2)*1.4,0.75+float(s_i%4)*0.45,sin(a2)*1.4))
		sp.rotation = Vector3(0.45*sin(s_i),a2,0.55*cos(s_i))
		shard(sp,Vector3.ZERO,0.14,3.4,"+ff425e" if s_i%2==0 else "+ffde70").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gatling_rig.hide()

	# 30 + Parry Clash: Bá Vương Sắc Conqueror's Haki Crimson-Black Lightning Sphere & 12 Haki Bolts!
	add_child(haki_dome_rig)
	haki_dome_mat = make_vortex_mat(Color("ff1a3c"),Color("1a020a"),Color("050004"),4,6.4,8.6,2.2)
	var hk_sph := SphereMesh.new()
	hk_sph.radius = 2.4; hk_sph.height = 4.8; hk_sph.radial_segments = 26; hk_sph.rings = 14
	var hk_m := place(haki_dome_rig,hk_sph,Vector3(0,1.5,0),"+ff1438")
	hk_m.material_override = haki_dome_mat
	hk_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(haki_dome_rig,Vector3(0,0.45,0),3.2,0.11,"+ff1a3d").rotation.x = PI*0.5
	hoop(haki_dome_rig,Vector3(0,1.45,0),3.8,0.08,"120208").rotation.x = PI*0.5
	for k in 12:
		var ang := TAU*float(k)/12.0
		var bp := joint(haki_dome_rig,Vector3(cos(ang)*1.2,0.8,sin(ang)*1.2))
		bp.rotation = Vector3(0.55*cos(float(k)*1.9),-ang,0.78)
		shard(bp,Vector3(0,1.9,0),0.14,4.4,"+ff1438" if k%2==0 else "14030b").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	haki_dome_rig.hide()

	# 31. Thiên Tuyến Đoạn Không (STRING_TEMPEST — 12 Colossal Doflamingo Crimson-Gold Razor Energy Threads!)
	add_child(strings_rig)
	strings_mat = make_vortex_mat(Color("fff0f5"),Color("ff1e56"),Color("1a030c"),0,5.2,8.4,1.4)
	for k in 12:
		var ang := TAU*float(k)/12.0
		var st_n := joint(strings_rig,Vector3(cos(ang)*1.6,1.65+0.55*sin(float(k)*1.7),sin(ang)*1.6))
		st_n.rotation = Vector3(0.82*cos(float(k)*1.3),ang,0.94*sin(float(k)*2.1))
		var thread := column(st_n,Vector3.ZERO,0.055,0.055,11.5,"+ff295e" if k%2==0 else "+ffde70",5)
		thread.material_override = strings_mat
		thread.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(strings_rig,Vector3(0,1.8,0),3.6,0.05,"+ff3366").rotation = Vector3(0.75,0.3,0.4)
	hoop(strings_rig,Vector3(0,1.8,0),4.4,0.04,"+ffde70").rotation = Vector3(-0.65,0.5,-0.5)
	strings_rig.hide()

	# 32. Đại Địa Phá Toái (KING_SLAM — Colossal Crimson-Gold Meteor Impact Geyser & Ground Shock Rings!)
	add_child(kingslam_rig)
	kingslam_mat = make_vortex_mat(Color("fff2c4"),Color("ff2238"),Color("180205"),0,7.5,8.2,1.6)
	var ks_cyl := CylinderMesh.new()
	ks_cyl.top_radius = 4.2; ks_cyl.bottom_radius = 1.4; ks_cyl.height = 9.2; ks_cyl.radial_segments = 26; ks_cyl.cap_top = false; ks_cyl.cap_bottom = false
	var ks_m := place(kingslam_rig,ks_cyl,Vector3(0,4.6,0),"+ff2838")
	ks_m.material_override = kingslam_mat
	ks_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for r_i in 3:
		var kr := hoop(kingslam_rig,Vector3(0,0.45+float(r_i)*1.3,0),2.6+float(r_i)*1.35,0.12,"+ff243c" if r_i%2==0 else "+ffd452")
		kr.rotation.x = PI*0.5
	kingslam_rig.hide()

func clear():
	for c in circles:
		c.age = -1.0
		c.node.hide()
	for b in bursts:
		b.age = -1.0
		b.node.hide()
	for s in shocks:
		s.age = -1.0
		s.node.hide()
	bolts_age = -1.0
	bolts_root.hide()
	aftermath_age = -1.0
	aftermath_mesh.hide()
	flash_age = -1.0
	flash_light.hide()
	water_vortex_rig.hide()
	solar_nova_rig.hide()
	heaven_smite_rig.hide()
	phantom_blossom_rig.hide()
	earth_quake_rig.hide()
	wind_tempest_rig.hide()
	nature_bloom_rig.hide()
	dual_eclipse_rig.hide()
	gatling_rig.hide()
	haki_dome_rig.hide()
	haki_dome_age = -1.0
	strings_rig.hide()
	kingslam_rig.hide()
	for cr in crowns:
		cr.age = -1.0
		cr.node.hide()
	for fp in fire_plumes:
		fp.age = -1.0
		fp.node.hide()
	for bc in bolt_curtains:
		bc.age = -1.0
		bc.node.hide()
	for sa in slash_arcs:
		sa.age = -1.0
		sa.node.hide()
	for dl in distorts:
		dl.age = -1.0
		dl.node.hide()
	for dr in dust_rings:
		dr.age = -1.0
		dr.node.hide()
	ice_glacier_age = -1.0
	ice_glacier_rig.hide()
	for sp in sky_pillars:
		sp.age = -1.0
		sp.node.hide()
	hydro_dome_age = -1.0
	hydro_dome_rig.hide()
	nebula_web_age = -1.0
	nebula_web_rig.hide()
	clash_starburst_age = -1.0
	clash_starburst_rig.hide()
	victory_shatter_age = -1.0
	victory_shatter_rig.hide()
	w7_wave_age = -1.0; w7_wave_rig.hide()
	w7_spires_age = -1.0; w7_spires_rig.hide()
	w7_skyblade_age = -1.0; w7_skyblade_rig.hide()
	w7_dragon_age = -1.0; w7_dragon_rig.hide()
	w7_shatter_age = -1.0; w7_shatter_rig.hide()
	w7_funnel_age = -1.0; w7_funnel_rig.hide()
	w7_barrage_age = -1.0; w7_barrage_rig.hide()
	w7_domain_age = -1.0; w7_domain_rig.hide()

func _w7_mat(col:Color,alpha:=0.92,add_blend:=true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add_blend else BaseMaterial3D.BLEND_MODE_MIX
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(col.r,col.g,col.b,alpha)
	return m

func build_wave7_archetypes():
	# 1. TRAVELING 6.2m CRESCENT BLADE WAVE
	add_child(w7_wave_rig)
	w7_wave_mat = _w7_mat(Color("5cf2ff"),0.92,true)
	w7_wave_core = _w7_mat(Color("ffffff"),0.98,true)
	var arc_seg := PrismMesh.new()
	arc_seg.size = Vector3(1.15,0.22,0.72)
	for i in 9:
		var u := (float(i) / 8.0) * 2.0 - 1.0
		var ang := u * 1.18
		var seg := MeshInstance3D.new()
		seg.mesh = arc_seg
		seg.position = Vector3(sin(ang) * 2.85,1.05 + (1.0 - absf(u)) * 0.45,-cos(ang) * 1.55 + 1.55)
		seg.rotation = Vector3(-0.18,ang,u * 0.32)
		seg.scale = Vector3(1.0 + (1.0 - absf(u)) * 0.45,1.0,1.25 - absf(u) * 0.55)
		seg.material_override = w7_wave_core if (i >= 3 and i <= 5) else w7_wave_mat
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w7_wave_rig.add_child(seg)
	w7_wave_rig.hide()

	# 2. CASCADING 7-SPIRE EARTH / ICE / MAGMA ERUPTION LINE
	add_child(w7_spires_rig)
	w7_spires_mat = _w7_mat(Color("282026"),0.98,false)
	w7_spires_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	w7_spires_mat.roughness = 0.42
	w7_spires_rim = _w7_mat(Color("ff6a1c"),0.95,true)
	var sp_cone := CylinderMesh.new()
	sp_cone.top_radius = 0.05; sp_cone.bottom_radius = 0.62; sp_cone.height = 1.0; sp_cone.radial_segments = 6
	for i in 7:
		var piv := Node3D.new()
		var body_m := MeshInstance3D.new()
		body_m.mesh = sp_cone
		body_m.position.y = 0.5
		body_m.material_override = w7_spires_mat
		body_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piv.add_child(body_m)
		var rim_m := MeshInstance3D.new()
		rim_m.mesh = sp_cone
		rim_m.position.y = 0.54
		rim_m.scale = Vector3(0.55,1.06,0.55)
		rim_m.material_override = w7_spires_rim
		rim_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piv.add_child(rim_m)
		w7_spires_rig.add_child(piv)
		w7_spires.append({"node":piv,"delay":float(i) * 0.048,"max_h":1.9 + float(i) * 0.78,"lean":(0.24 if i % 2 == 0 else -0.22)})
	w7_spires_rig.hide()

	# 3. COLOSSAL 12m CELESTIAL SKY GREATSWORD / DIVINE SPEAR IMPALE
	add_child(w7_skyblade_rig)
	w7_skyblade_mat = _w7_mat(Color("ffd966"),0.95,true)
	w7_skyblade_edge = _w7_mat(Color("ffffff"),0.98,true)
	var bl_body := BoxMesh.new(); bl_body.size = Vector3(1.05,8.8,0.22)
	var bl_m := MeshInstance3D.new(); bl_m.mesh = bl_body; bl_m.position.y = 5.2; bl_m.material_override = w7_skyblade_mat
	bl_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_skyblade_rig.add_child(bl_m)
	var bl_core := BoxMesh.new(); bl_core.size = Vector3(0.42,9.2,0.34)
	var bc_m := MeshInstance3D.new(); bc_m.mesh = bl_core; bc_m.position.y = 5.3; bc_m.material_override = w7_skyblade_edge
	bc_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_skyblade_rig.add_child(bc_m)
	var bl_tip := PrismMesh.new(); bl_tip.size = Vector3(1.15,2.2,0.26)
	var bt_m := MeshInstance3D.new(); bt_m.mesh = bl_tip; bt_m.position.y = 0.0; bt_m.rotation.z = PI; bt_m.material_override = w7_skyblade_edge
	bt_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_skyblade_rig.add_child(bt_m)
	var bl_guard := BoxMesh.new(); bl_guard.size = Vector3(3.4,0.48,0.52)
	var bg_m := MeshInstance3D.new(); bg_m.mesh = bl_guard; bg_m.position.y = 9.8; bg_m.material_override = w7_skyblade_mat
	bg_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_skyblade_rig.add_child(bg_m)
	var bl_hilt := CylinderMesh.new(); bl_hilt.top_radius = 0.22; bl_hilt.bottom_radius = 0.22; bl_hilt.height = 2.4; bl_hilt.radial_segments = 8
	var bh_m := MeshInstance3D.new(); bh_m.mesh = bl_hilt; bh_m.position.y = 11.2; bh_m.material_override = w7_skyblade_edge
	bh_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_skyblade_rig.add_child(bh_m)
	var r_tor := TorusMesh.new(); r_tor.inner_radius = 1.6; r_tor.outer_radius = 1.95; r_tor.rings = 24; r_tor.ring_segments = 6
	w7_skyblade_ring = MeshInstance3D.new(); w7_skyblade_ring.mesh = r_tor; w7_skyblade_ring.position.y = 0.16; w7_skyblade_ring.material_override = w7_skyblade_mat
	w7_skyblade_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_skyblade_rig.add_child(w7_skyblade_ring)
	w7_skyblade_rig.hide()

	# 4. ARTICULATED 12-SEGMENT 3D ELEMENTAL SPIRIT DRAGON MISSILE
	add_child(w7_dragon_rig)
	w7_dragon_mat = _w7_mat(Color("45f0ff"),0.95,true)
	var dr_head := PrismMesh.new(); dr_head.size = Vector3(1.15,1.85,1.05)
	var dr_seg := SphereMesh.new(); dr_seg.radius = 0.52; dr_seg.height = 1.04; dr_seg.radial_segments = 10; dr_seg.rings = 6
	var dr_fin := PrismMesh.new(); dr_fin.size = Vector3(1.65,0.18,0.85)
	for i in 12:
		var sn := Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = dr_head if i == 0 else dr_seg
		if i == 0: mi.rotation.x = -PI * 0.5
		var t_sc := 1.18 if i == 0 else lerpf(1.05,0.28,float(i) / 11.0)
		mi.scale = Vector3.ONE * t_sc
		mi.material_override = w7_dragon_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sn.add_child(mi)
		if i == 0 or i == 3 or i == 6:
			var fi := MeshInstance3D.new()
			fi.mesh = dr_fin; fi.scale = Vector3.ONE * (1.25 if i == 0 else 0.85)
			fi.material_override = w7_dragon_mat; fi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sn.add_child(fi)
		w7_dragon_rig.add_child(sn)
		w7_dragon_segs.append(sn)
	w7_dragon_rig.hide()

	# 5. VERGIL / ACHERON DIMENSIONAL SHATTER LATTICE (10 Crossing Razor Cut Planes + 16 Prism Shards)
	add_child(w7_shatter_rig)
	w7_shatter_mat = _w7_mat(Color("ff2e88"),0.96,true)
	var cut_q := BoxMesh.new(); cut_q.size = Vector3(11.5,0.085,0.04)
	for i in 10:
		var cm := MeshInstance3D.new()
		cm.mesh = cut_q
		cm.position = Vector3(sin(float(i) * 1.9) * 1.4,1.3 + cos(float(i) * 2.3) * 1.1,cos(float(i) * 1.4) * 1.2)
		cm.rotation = Vector3(sin(float(i) * 2.1) * 1.1,float(i) * 0.62,cos(float(i) * 1.7) * 1.2)
		cm.material_override = w7_shatter_mat
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w7_shatter_rig.add_child(cm)
		w7_shatter_cuts.append(cm)
	var sh_p := PrismMesh.new(); sh_p.size = Vector3(0.52,0.88,0.10)
	for i in 16:
		var ang := float(i) * TAU / 16.0
		var sm := MeshInstance3D.new()
		sm.mesh = sh_p
		sm.material_override = w7_shatter_mat
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w7_shatter_rig.add_child(sm)
		w7_shatter_shards.append({"node":sm,"dir":Vector3(cos(ang),0.28 + 0.55 * absf(sin(float(i) * 1.7)),sin(ang)).normalized(),"r0":1.6 + 0.9 * fmod(float(i),3.0)})
	w7_shatter_rig.hide()

	# 6. TOWERING 10.5m SWIRLING VORTEX FUNNEL + ORBITING DEBRIS
	add_child(w7_funnel_rig)
	w7_funnel_mat = _w7_mat(Color("ff621c"),0.84,true)
	for ri in 5:
		var ft := TorusMesh.new()
		var fr := 1.15 + float(ri) * 0.85
		ft.inner_radius = fr - 0.14; ft.outer_radius = fr + 0.14; ft.rings = 24; ft.ring_segments = 6
		var fm := MeshInstance3D.new()
		fm.mesh = ft
		fm.position.y = 0.65 + float(ri) * 1.85
		fm.rotation = Vector3(0.18 * sin(float(ri)),float(ri) * 0.8,0.18 * cos(float(ri)))
		fm.material_override = w7_funnel_mat
		fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w7_funnel_rig.add_child(fm)
	var deb_m := PrismMesh.new(); deb_m.size = Vector3(0.45,0.68,0.38)
	for i in 12:
		var dm := MeshInstance3D.new()
		dm.mesh = deb_m
		dm.material_override = w7_funnel_mat
		dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w7_funnel_rig.add_child(dm)
		w7_funnel_debris.append({"node":dm,"ang0":float(i) * TAU / 12.0,"h0":0.5 + fmod(float(i) * 0.82,7.5),"rad":1.4 + fmod(float(i) * 0.55,3.2)})
	w7_funnel_rig.hide()

	# 7. GILGAMESH-STYLE 8-LANCE ROYAL BARRAGE FAN
	add_child(w7_barrage_rig)
	w7_barrage_mat = _w7_mat(Color("ffe070"),0.96,true)
	var ln_mesh := CylinderMesh.new(); ln_mesh.top_radius = 0.03; ln_mesh.bottom_radius = 0.16; ln_mesh.height = 3.2; ln_mesh.radial_segments = 6
	for i in 8:
		var lm := MeshInstance3D.new()
		lm.mesh = ln_mesh
		lm.material_override = w7_barrage_mat
		lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w7_barrage_rig.add_child(lm)
		w7_barrage_lances.append({"node":lm,"start":Vector3.ZERO,"end":Vector3.ZERO,"delay":float(i) * 0.045})
	w7_barrage_rig.hide()

	# 8. COLOSSAL 15m EXPANDING CONQUEROR / DOMAIN SHOCK-SHELL
	add_child(w7_domain_rig)
	w7_domain_mat = _w7_mat(Color("ff1c42"),0.78,true)
	var dom_sp := SphereMesh.new(); dom_sp.radius = 1.0; dom_sp.height = 2.0; dom_sp.radial_segments = 24; dom_sp.rings = 12
	var dom_m := MeshInstance3D.new(); dom_m.mesh = dom_sp; dom_m.material_override = w7_domain_mat
	dom_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_domain_rig.add_child(dom_m)
	var dom_tor := TorusMesh.new(); dom_tor.inner_radius = 1.18; dom_tor.outer_radius = 1.32; dom_tor.rings = 32; dom_tor.ring_segments = 6
	w7_domain_ring = MeshInstance3D.new(); w7_domain_ring.mesh = dom_tor; w7_domain_ring.material_override = w7_domain_mat
	w7_domain_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_domain_rig.add_child(w7_domain_ring)
	w7_domain_rig.hide()

func spawn_blade_wave(origin:Vector3,target:Vector3,col1:Color,col2:Color,dur:=0.54):
	if reduced: return
	w7_wave_from = Vector3(origin.x,0.0,origin.z)
	var dir := Vector3(target.x - origin.x,0.0,target.z - origin.z)
	if dir.length_squared() < 0.05: dir = Vector3.FORWARD
	w7_wave_to = w7_wave_from + dir.normalized() * maxf(8.5,dir.length() + 3.2)
	w7_wave_rig.position = w7_wave_from
	w7_wave_rig.rotation.y = atan2(-dir.x,-dir.z)
	w7_wave_mat.albedo_color = Color(col1.r,col1.g,col1.b,0.94)
	w7_wave_core.albedo_color = Color(col2.r,col2.g,col2.b,0.98)
	w7_wave_age = 0.0; w7_wave_max = dur
	w7_wave_rig.show()

func spawn_cascading_spires(origin:Vector3,target:Vector3,body_col:Color,rim_col:Color,dur:=1.05):
	if reduced: return
	var p0 := Vector3(origin.x,0.0,origin.z)
	var p1 := Vector3(target.x,0.0,target.z)
	var dir := (p1 - p0)
	if dir.length_squared() < 0.25: dir = Vector3.FORWARD * 6.0
	var side := Vector3(-dir.z,0.0,dir.x).normalized()
	w7_spires_mat.albedo_color = body_col
	w7_spires_rim.albedo_color = Color(rim_col.r,rim_col.g,rim_col.b,0.95)
	for i in w7_spires.size():
		var u := lerpf(0.22,1.12,float(i) / float(w7_spires.size() - 1))
		var lat := (0.95 if i % 2 == 0 else -0.95) * (1.0 - 0.55 * u)
		var sp_n:Node3D = w7_spires[i].node
		sp_n.position = p0 + dir * u + side * lat
		sp_n.rotation = Vector3(0.18,float(i) * 0.9,float(w7_spires[i].lean))
		sp_n.scale = Vector3(1.0,0.02,1.0)
	w7_spires_age = 0.0; w7_spires_max = dur
	w7_spires_rig.show()

func spawn_sky_weapon(target:Vector3,col1:Color,col2:Color,dur:=0.92):
	if reduced: return
	w7_skyblade_rig.position = Vector3(target.x,14.0,target.z)
	w7_skyblade_rig.rotation = Vector3(0.08,randf() * TAU,0.04)
	w7_skyblade_mat.albedo_color = Color(col1.r,col1.g,col1.b,0.95)
	w7_skyblade_edge.albedo_color = Color(col2.r,col2.g,col2.b,0.98)
	w7_skyblade_age = 0.0; w7_skyblade_max = dur
	w7_skyblade_rig.show()

func spawn_spirit_dragon(origin:Vector3,target:Vector3,col:Color,dur:=0.88):
	if reduced: return
	w7_dragon_from = Vector3(origin.x,1.2,origin.z)
	w7_dragon_to = Vector3(target.x,1.4,target.z)
	w7_dragon_mat.albedo_color = Color(col.r,col.g,col.b,0.96)
	w7_dragon_age = 0.0; w7_dragon_max = dur
	w7_dragon_rig.show()

func spawn_shatter_lattice(target:Vector3,col:Color,dur:=0.72):
	if reduced: return
	w7_shatter_rig.position = Vector3(target.x,0.0,target.z)
	w7_shatter_mat.albedo_color = Color(col.r,col.g,col.b,0.96)
	w7_shatter_age = 0.0; w7_shatter_max = dur
	w7_shatter_rig.show()

func spawn_vortex_funnel(target:Vector3,col:Color,dur:=1.02):
	if reduced: return
	w7_funnel_rig.position = Vector3(target.x,0.0,target.z)
	w7_funnel_mat.albedo_color = Color(col.r,col.g,col.b,0.88)
	w7_funnel_age = 0.0; w7_funnel_max = dur
	w7_funnel_rig.show()

func spawn_barrage_lances(origin:Vector3,target:Vector3,col:Color,dur:=0.78):
	if reduced: return
	var fwd := Vector3(target.x - origin.x,0.0,target.z - origin.z)
	if fwd.length_squared() < 0.05: fwd = Vector3.FORWARD
	fwd = fwd.normalized()
	var right := Vector3(-fwd.z,0.0,fwd.x)
	w7_barrage_mat.albedo_color = Color(col.r,col.g,col.b,0.96)
	for i in w7_barrage_lances.size():
		var u := (float(i) / 7.0) * 2.0 - 1.0
		var st := Vector3(origin.x,2.6 + (1.0 - absf(u)) * 2.4,origin.z) - fwd * 1.4 + right * (u * 3.8)
		var en := Vector3(target.x,0.4 + fmod(float(i) * 0.35,1.8),target.z) + right * (u * 0.9)
		w7_barrage_lances[i].start = st
		w7_barrage_lances[i].end = en
		var lm:Node3D = w7_barrage_lances[i].node
		lm.position = st
		var d_v := (en - st).normalized()
		if d_v.length_squared() > 0.01:
			lm.basis = Basis(Quaternion(Vector3.UP,d_v))
	w7_barrage_age = 0.0; w7_barrage_max = dur
	w7_barrage_rig.show()

func spawn_domain_burst(target:Vector3,col:Color,dur:=0.86):
	if reduced: return
	w7_domain_rig.position = Vector3(target.x,0.1,target.z)
	w7_domain_mat.albedo_color = Color(col.r,col.g,col.b,0.82)
	w7_domain_age = 0.0; w7_domain_max = dur
	w7_domain_rig.show()

func spawn_crown(pos:Vector3,core:Color,mid:Color,scale_v:=1.25,dur:=0.54):
	if reduced: return
	var slot:Dictionary = crowns[crown_cursor]
	crown_cursor = (crown_cursor+1)%crowns.size()
	slot.age = 0.0
	slot.max = dur
	slot.scale = scale_v
	var n:Node3D = slot.node
	n.position = pos
	n.rotation.y = randf()*TAU
	n.scale = Vector3.ONE*(scale_v*0.45)
	slot.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.35)
	slot.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.15)
	slot.mat.set_shader_parameter("fade",1.0)
	n.show()

func spawn_circle(pos:Vector3,size:float,pri:Color,sec:Color,style_i:int,dur:=0.72,tilt_rot:=Vector3.ZERO):
	if reduced: return
	var slot:Dictionary = circles[circle_cursor]
	circle_cursor = (circle_cursor+1)%circles.size()
	slot.age = 0.0
	slot.max = dur
	slot.size = size
	var n:MeshInstance3D = slot.node
	n.position = pos+Vector3.UP*0.07
	n.rotation = tilt_rot
	n.scale = Vector3(size,1.0,size)
	slot.mat.set_shader_parameter("primary_col",Vector3(pri.r,pri.g,pri.b))
	slot.mat.set_shader_parameter("secondary_col",Vector3(sec.r,sec.g,sec.b))
	slot.mat.set_shader_parameter("style",style_i)
	slot.mat.set_shader_parameter("reduced",reduced)
	slot.mat.set_shader_parameter("age",0.02)
	n.show()

func spawn_burst(pos:Vector3,pri:Color,sec:Color,mode_i:int,dur:=0.62,scale_v:=1.0):
	if reduced: return
	var slot:Dictionary = bursts[burst_cursor]
	burst_cursor = (burst_cursor+1)%bursts.size()
	slot.age = 0.0
	slot.max = dur
	var n:MeshInstance3D = slot.node
	n.position = pos
	n.rotation = Vector3(0,randf()*TAU,0)
	n.scale = Vector3.ONE*scale_v
	slot.mat.set_shader_parameter("primary_col",Vector3(pri.r,pri.g,pri.b))
	slot.mat.set_shader_parameter("secondary_col",Vector3(sec.r,sec.g,sec.b))
	slot.mat.set_shader_parameter("mode",mode_i)
	slot.mat.set_shader_parameter("age",0.02)
	n.show()

func spawn_shock(pos:Vector3,core:Color,mid:Color,from_r:float,to_r:float,dur:=0.38):
	if reduced: return
	var slot:Dictionary = shocks[shock_cursor]
	shock_cursor = (shock_cursor+1)%shocks.size()
	slot.age = 0.0
	slot.max = dur
	slot.from = from_r
	slot.to = to_r
	var n:MeshInstance3D = slot.node
	n.position = pos+Vector3.UP*1.15
	n.scale = Vector3.ONE*from_r
	slot.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.32)
	slot.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.12)
	slot.mat.set_shader_parameter("fade",1.0)
	n.show()

func spawn_bolts(pos:Vector3,col:Color,dur:=0.32,scale_v:=1.0):
	if reduced: return
	bolts_age = 0.0
	bolts_max = dur
	bolts_root.position = pos
	bolts_root.rotation.y = randf()*TAU
	bolts_root.scale = Vector3.ONE*scale_v
	bolts_mat.emission = col
	bolts_root.show()

func spawn_aftermath(pos:Vector3,size:float,pri:Color,sec:Color,style_i:int):
	if reduced: return
	aftermath_age = 0.0
	aftermath_max = 2.4
	aftermath_mesh.position = pos+Vector3.UP*0.045
	aftermath_mesh.scale = Vector3(size,1.0,size)
	aftermath_mat.set_shader_parameter("primary_col",Vector3(pri.r,pri.g,pri.b)*0.82)
	aftermath_mat.set_shader_parameter("secondary_col",Vector3(sec.r,sec.g,sec.b)*0.75)
	aftermath_mat.set_shader_parameter("style",style_i)
	aftermath_mat.set_shader_parameter("reduced",reduced)
	aftermath_mat.set_shader_parameter("age",0.15)
	aftermath_mesh.show()

func spawn_flash(pos:Vector3,col:Color,energy:=4.2,dur:=0.36):
	if reduced: return
	flash_age = 0.0
	flash_max = dur
	flash_energy = energy
	flash_light.position = pos+Vector3.UP*1.65
	flash_light.light_color = col
	flash_light.light_energy = energy
	flash_light.show()

func on_event(e,d):
	if reduced: return
	var id:String = String(e.id)
	var pos:Vector3 = e.pos
	match id:
		"tech_cast":
			# Immediate arcane invocation sigil beneath hero on EVERY skill cast!
			var sk:int = clampi(d.tech.active_id,1,d.TechniqueSpec.COUNT)
			var st := 0
			var c1 := Color("62f5ff")
			var c2 := Color("ffd66b")
			match sk:
				1,6,13:
					st = 1; c1 = Color("7ef9ff"); c2 = Color("d8f8ff")
				7,10,15,22:
					st = 2; c1 = Color("ff6e24"); c2 = Color("ffd452")
				12,14:
					st = 3; c1 = Color("8ef7ff"); c2 = Color("c96bff")
				2,18,19,24:
					st = 4; c1 = Color("ff2e88"); c2 = Color("c96bff")
				21:
					st = 5; c1 = Color("45e8ff"); c2 = Color("a6ffff")
				11:
					st = 6; c1 = Color("a894ff"); c2 = Color("6ef5ee")
				5:
					st = 4; c1 = Color("ff7fa8"); c2 = Color("ffe08c")
				23:
					st = 0; c1 = Color("ffe680"); c2 = Color("7cf7ff")
				25:
					st = 2; c1 = Color("ffb838"); c2 = Color("ff661a")
				26:
					st = 5; c1 = Color("42f59e"); c2 = Color("8cfaff")
				27:
					st = 0; c1 = Color("ff80c4"); c2 = Color("7cf7b8")
				28:
					st = 1; c1 = Color("5cf2ff"); c2 = Color("ff661c")
				29:
					st = 4; c1 = Color("ff3b5c"); c2 = Color("ffd852")
				30:
					st = 3; c1 = Color("ff1438"); c2 = Color("1f030c")
				31:
					st = 4; c1 = Color("ff245e"); c2 = Color("ffe070")
				32:
					st = 2; c1 = Color("ff2838"); c2 = Color("ffd448")
			spawn_circle(d.hero,2.1,c1,c2,st,0.34)
			spawn_burst(d.hero+Vector3.UP*1.05,c1,c2,1,0.32,0.58)
			# Wave-7D-1: Kick off archetype-distinct cast visuals immediately on invocation!
			match sk:
				1,6: spawn_blade_wave(d.hero,d.boss,c1,c2,0.56)
				9,20: spawn_barrage_lances(d.hero,d.boss,c1,0.78)
				12,16,27: spawn_spirit_dragon(d.hero,d.boss,c1,0.88)
				15,26: spawn_vortex_funnel(d.boss,c1,1.02)
				18,31: spawn_shatter_lattice(d.boss,c1,0.72)
				25,32: spawn_cascading_spires(d.hero,d.boss,Color("261d1a"),c1,1.05)
				3,23: spawn_sky_weapon(d.boss,c1,c2,0.92)
				30: spawn_domain_burst(d.hero,c1,0.86)
		"sword_clash":
			# Ref #2 Astral Chain High-Drama Blade-Lock Radial Spark Starburst + Violet Rim Streaks + Warp!
			spawn_clash_starburst(pos,1.25,0.44)
			spawn_slash_cross(pos,Color("fff6d6"),Color("ff922b"),Color("1a0422"),3,4.8,0.34)
			spawn_bolt_curtain(pos,Color("fff0ff"),Color("c84dff"),2,6.5,0.34)
			spawn_distortion(pos,Color("ff8832"),0.55,6.4,0.36,0.040)
			spawn_burst(pos,Color("ff9e38"),Color("d45eff"),0,0.52,1.65)
			spawn_flash(pos,Color("ffaa42"),7.8,0.34)
		"parry_spark":
			spawn_clash_starburst(pos,1.08,0.36)
			spawn_slash_cross(pos,Color("fff8dc"),Color("ffae38"),Color("140424"),2,4.2,0.28)
			spawn_burst(pos,Color("ffaa38"),Color("d45eff"),0,0.42,1.42)
			spawn_flash(pos,Color("ffc254"),6.4,0.26)
		"haki_clash":
			haki_dome_age = 0.0
			haki_dome_max = 0.68
			haki_dome_rig.position = Vector3(pos.x,0.0,pos.z)
			haki_dome_rig.scale = Vector3.ONE*0.55
			haki_dome_rig.show()
			spawn_bolt_curtain(pos,Color("fff0f5"),Color("ff1438"),5,11.5,0.52)
			spawn_distortion(pos,Color("ff1a3c"),0.9,10.5,0.48,0.048)
			spawn_dust_ring(pos,Color("ff5568"),Color("451828"),Color("0c050a"),12.5,0.72)
			spawn_burst(pos+Vector3.UP*0.8,Color("ff1e42"),Color("ffd452"),0,0.82,1.85)
			spawn_flash(pos,Color("ff2442"),6.8,0.44)
		"soru_warp":
			spawn_dust_ring(pos,Color("b8f8ff"),Color("42c4e8"),Color("122238"),4.8,0.32)
			spawn_burst(pos+Vector3.UP*0.8,Color("6cf5ff"),Color("ffd86b"),0,0.34,1.05)
		"soru_burst":
			spawn_distortion(pos,Color("ff6a24"),0.6,5.4,0.32,0.032)
			spawn_dust_ring(pos,Color("ffbe78"),Color("784c3e"),Color("161018"),7.4,0.52)
			spawn_burst(pos+Vector3.UP*0.9,Color("ff5e24"),Color("ffd86b"),0,0.48,1.25)
		"strike":
			if d.fierce_ai:
				spawn_slash_cross(pos,Color("ffd8dc"),Color("ff2448"),Color("1a040c"),2,4.4,0.28)
				spawn_dust_ring(pos,Color("ff94a8"),Color("522a38"),Color("140a12"),6.2,0.42)
				spawn_burst(pos+Vector3.UP*0.9,Color("ff2e52"),Color("ffb84d"),0,0.44,1.20)
		"tech_burst":
			# 1: Nguyet Tram — Massive Traveling 6m Frost-Moon Blade Wave + Ice Shatter!
			spawn_blade_wave(d.hero,pos,Color("48f0ff"),Color("e8ffff"),0.56)
			spawn_ice_glacier(pos,0.85,0.78)
			spawn_burst(pos+Vector3.UP*0.8,Color("7ef9ff"),Color("c49bff"),2,0.62,1.35)
			spawn_flash(pos,Color("6cf5ff"),5.2,0.36)
		"tech_scissors":
			# 2: Anh Kich — Vergil Dimensional Shatter Lattice + Violet Spatial Distortion!
			spawn_shatter_lattice(pos,Color("d058ff"),0.68)
			spawn_distortion(pos,Color("c84dff"),0.6,6.4,0.38,0.038)
			spawn_burst(pos+Vector3.UP*0.9,Color("e87aff"),Color("6ef5ff"),0,0.62,1.38)
			spawn_flash(pos,Color("d95eff"),5.2,0.34)
		"tech_star":
			# 3: Thien An — 12m Celestial Sky Greatsword Impale + Sky Pillar!
			spawn_sky_weapon(pos,Color("ffd86b"),Color("ffffff"),0.94)
			spawn_sky_pillar(pos,Color("ffcf5c"),1.28,0.82)
			spawn_bolt_curtain(pos,Color("fff8cc"),Color("ffc847"),4,12.5,0.48)
			spawn_aftermath(pos,6.4,Color("ffd86b"),Color("7af5ff"),0)
			spawn_flash(pos,Color("ffd466"),6.0,0.44)
		"tech_aegis":
			spawn_domain_burst(d.hero,Color("ffd86b"),0.78)
			spawn_hydro_dome(d.hero,1.05,0.88)
			spawn_circle(d.hero,6.2,Color("ffd66b"),Color("79f7c8"),0,0.88)
			spawn_flash(d.hero,Color("ffd66b"),4.8,0.36)
		"tech_flurry":
			spawn_vortex_funnel(d.hero,Color("ff6ca8"),0.74)
			spawn_slash_cross(d.hero+Vector3.UP*0.3,Color("ffeaf2"),Color("ff4f94"),Color("1a0616"),3,4.8,0.28)
			spawn_flash(d.hero,Color("ff7fa8"),3.6,0.22)
		"tech_upper":
			spawn_blade_wave(d.hero,pos,Color("52e8ff"),Color("fff6cc"),0.52)
			spawn_dust_ring(d.hero,Color("a8f0ff"),Color("456888"),Color("121a28"),6.4,0.46)
			spawn_flash(d.hero,Color("7ee4ff"),4.2,0.28)
		"tech_pierce":
			spawn_shatter_lattice(pos,Color("ff2e4c"),0.62)
			spawn_distortion(pos,Color("ff2e4c"),0.5,5.6,0.34,0.036)
			spawn_burst(pos+Vector3.UP*0.9,Color("ff3b52"),Color("ffd07a"),0,0.56,1.28)
			spawn_flash(pos,Color("ff3648"),5.0,0.32)
		"tech_rain":
			spawn_barrage_lances(d.hero,pos,Color("7ef5ff"),0.78)
			spawn_circle(pos,6.0,Color("85f2ff"),Color("ffd980"),0,0.84)
			spawn_burst(pos+Vector3.UP*0.6,Color("85f2ff"),Color("ffd980"),0,0.64,1.30)
			spawn_flash(pos,Color("85f2ff"),4.8,0.34)
		"tech_meteor":
			# 10: Thien Thach — Cascading Magma Spires + Billowing Fire+Charcoal Explosion!
			spawn_cascading_spires(d.hero,pos,Color("241414"),Color("ff5210"),1.02)
			spawn_fire_plume(pos,Color("fff2a8"),Color("ff4410"),Color("0d070a"),5,6.8,0.94)
			spawn_distortion(pos,Color("ff5814"),0.9,8.8,0.48,0.046)
			spawn_dust_ring(pos,Color("ff9e58"),Color("58362a"),Color("120b0e"),11.2,0.72)
			spawn_aftermath(pos,6.8,Color("ff5e1a"),Color("ffd04a"),2)
			spawn_flash(pos,Color("ff6a1c"),6.2,0.46)
		"tech_chrono":
			spawn_vortex_funnel(pos,Color("a799ff"),1.08)
			spawn_circle(pos,6.8,Color("a799ff"),Color("72f7ee"),6,1.22)
			spawn_distortion(pos,Color("9c8cff"),0.8,7.4,0.52,0.040)
			spawn_aftermath(pos,6.0,Color("a799ff"),Color("72f7ee"),6)
			spawn_flash(pos,Color("a799ff"),4.8,0.40)
		"tech_dragon_hit":
			spawn_spirit_dragon(d.hero,pos,Color("42f5d8"),0.86)
			spawn_bolt_curtain(pos,Color("e8fff8"),Color("32f5c8"),4,10.5,0.44)
			spawn_burst(pos,Color("62f5d9"),Color("ffd26e"),1,0.74,1.42)
			spawn_flash(pos,Color("62f5d9"),5.4,0.38)
		"tech_frost":
			# 13: Bang Ha — Cascading Glacial Spires + Asymmetric 14-Spire Iceberg!
			spawn_cascading_spires(d.hero,pos,Color("163656"),Color("6cf7ff"),1.08)
			spawn_ice_glacier(pos,1.28,1.18)
			spawn_dust_ring(pos,Color("d8fbff"),Color("5ec8e8"),Color("16263c"),10.2,0.68)
			spawn_aftermath(pos,6.6,Color("7cf7ff"),Color("d6f8ff"),1)
			spawn_flash(pos,Color("7cf7ff"),5.2,0.40)
		"tech_thunder":
			# 14: Loi Nguc — Colossal Thunder Spear Impale + Multi-Forked Sky Bolts!
			spawn_sky_weapon(pos,Color("78b8ff"),Color("e8f8ff"),0.82)
			spawn_sky_pillar(pos,Color("68b4ff"),1.18,0.62)
			spawn_bolt_curtain(pos,Color("f0fcff"),Color("72b8ff"),6,13.5,0.48)
			spawn_distortion(pos,Color("9472ff"),0.6,6.8,0.38,0.038)
			spawn_flash(pos,Color("a87aff"),5.6,0.32)
		"tech_inferno":
			# 15: Viem Quyen — Towering 10.5m Swirling Fire Cyclone + Volcanic Plumes!
			spawn_vortex_funnel(pos,Color("ff5212"),1.04)
			spawn_sky_pillar(pos,Color("ff4e14"),1.35,0.88)
			spawn_fire_plume(pos,Color("fff0a8"),Color("ff3d0e"),Color("0c0608"),5,6.8,0.98)
			spawn_dust_ring(pos,Color("ff9248"),Color("522a1e"),Color("12080a"),10.4,0.68)
			spawn_aftermath(pos,6.4,Color("ff6218"),Color("ffd84a"),2)
			spawn_flash(pos,Color("ff6a18"),6.0,0.46)
		"tech_constellation":
			# 16: Tinh Tu — 3D Star Constellation Web + Celestial Spirit Dragon!
			spawn_spirit_dragon(d.hero,pos,Color("ffd97d"),0.92)
			spawn_nebula_web(pos,Color("6cf2ff"),1.32,1.12)
			spawn_circle(pos,6.2,Color("72f5ff"),Color("ffd97d"),0,0.88)
			spawn_flash(pos,Color("ffd97d"),5.2,0.38)
		"tech_soar":
			spawn_vortex_funnel(d.hero,Color("7ef9ff"),0.68)
			spawn_dust_ring(d.hero,Color("c8fbff"),Color("58a8c8"),Color("142032"),6.8,0.48)
			spawn_flash(d.hero,Color("7ef9ff"),4.6,0.34)
		"tech_dimslash":
			# 18: Hu Khong — Vergil 10-Plane Glass-Shatter Dimensional Cage!
			spawn_shatter_lattice(pos,Color("ff2468"),0.78)
			spawn_slash_cross(pos,Color("ffe8f4"),Color("ff1e68"),Color("120218"),5,7.6,0.40)
			spawn_distortion(pos,Color("ff2468"),0.8,8.4,0.44,0.048)
			spawn_aftermath(pos,6.4,Color("ff2968"),Color("c46bff"),4)
			spawn_flash(pos,Color("ff2968"),6.0,0.42)
		"tech_blackhole":
			# 19: Ho Den — Swirling Gravitational Accretion Funnel + Singularity Domain!
			spawn_vortex_funnel(pos,Color("b84dff"),1.08)
			spawn_domain_burst(pos,Color("c462ff"),0.92)
			spawn_nebula_web(pos,Color("c970ff"),1.35,1.06)
			spawn_distortion(pos,Color("b84dff"),1.2,9.2,0.62,0.054)
			spawn_aftermath(pos,6.8,Color("b84dff"),Color("ff9e3d"),4)
			spawn_flash(pos,Color("c95eff"),6.2,0.46)
		"tech_gatelances":
			spawn_barrage_lances(d.hero,pos,Color("ffd852"),0.78)
			spawn_bolt_curtain(pos,Color("fff6cc"),Color("ffd248"),4,11.5,0.38)
			spawn_flash(pos,Color("ffe074"),5.2,0.28)
		"tech_water":
			# 21: Thuy Long — Coiled 3D Aqua Dragon + Translucent Hydro Dome!
			spawn_spirit_dragon(d.hero,pos,Color("38e8ff"),0.90)
			spawn_hydro_dome(pos,1.28,1.02)
			spawn_dust_ring(pos,Color("e8ffff"),Color("32c8ff"),Color("0c2a42"),10.6,0.74)
			spawn_aftermath(pos,7.0,Color("32dcff"),Color("9cf7ff"),5)
			spawn_flash(pos,Color("3ee4ff"),5.2,0.42)
		"tech_nova":
			# 22: Nhat Thuc — Colossal Solar-Nova Expanding Dome + Flame Pillar!
			spawn_domain_burst(pos,Color("ff5a14"),0.92)
			spawn_sky_pillar(pos,Color("ff5a14"),1.52,0.96)
			spawn_fire_plume(pos,Color("fff8c4"),Color("ff4c0e"),Color("120608"),6,8.0,1.08)
			spawn_distortion(pos,Color("ff520e"),1.0,9.8,0.52,0.050)
			spawn_aftermath(pos,7.6,Color("ff5810"),Color("ffd647"),2)
			spawn_flash(pos,Color("ff731c"),6.8,0.50)
		"tech_smite":
			# 23: Than Loi — 12m Divine Judgment Sky-Sword Impale + Orbital Bolts!
			spawn_sky_weapon(pos,Color("ffe270"),Color("ffffff"),0.96)
			spawn_sky_pillar(pos,Color("ffde68"),1.42,0.86)
			spawn_bolt_curtain(pos,Color("fffef0"),Color("ffd24d"),6,15.0,0.54)
			spawn_dust_ring(pos,Color("fff2b8"),Color("786438"),Color("181410"),11.4,0.68)
			spawn_aftermath(pos,7.4,Color("ffd866"),Color("7af7ff"),0)
			spawn_flash(pos,Color("ffe680"),6.6,0.48)
		"tech_blossom":
			# 24: Anh Nguyet — Dimensional Sakura Shatter Cage + Rapid Phantom Barrage!
			spawn_shatter_lattice(pos,Color("ff4796"),0.66)
			spawn_barrage_lances(d.hero,pos,Color("ff6eb2"),0.66)
			spawn_flash(pos,Color("ff4796"),5.2,0.32)
		"tech_earth":
			# 25: Dia Chan — 7 Cascading Tectonic Obsidian Spires + Shockwave!
			spawn_cascading_spires(d.hero,pos,Color("28201a"),Color("ff9e2b"),1.08)
			spawn_dust_ring(pos,Color("e8b87a"),Color("684e3c"),Color("1a1412"),12.0,0.76)
			spawn_distortion(pos,Color("ff8824"),0.8,8.4,0.48,0.042)
			spawn_aftermath(pos,7.4,Color("ff9e2b"),Color("ff5210"),2)
			spawn_flash(pos,Color("ff9e2b"),6.0,0.46)
		"tech_wind":
			# 26: Cuong Phong — Traveling Emerald Wind Blade Wave + Cyclone Funnel!
			spawn_blade_wave(d.hero,pos,Color("38f59c"),Color("d8fff0"),0.56)
			spawn_vortex_funnel(pos,Color("32f096"),0.96)
			spawn_dust_ring(pos,Color("a8ffdb"),Color("328868"),Color("0c201c"),10.8,0.64)
			spawn_flash(pos,Color("42f59e"),5.2,0.36)
		"tech_nature":
			spawn_spirit_dragon(d.hero,pos,Color("ff85c8"),0.94)
			spawn_domain_burst(pos,Color("7cf7b8"),0.90)
			spawn_aftermath(pos,7.2,Color("ff85c8"),Color("7cf7b8"),0)
			spawn_flash(pos,Color("ff85c8"),5.2,0.44)
		"tech_dual":
			# 28: Bang Hoa Luong Nghi — Giant Frost-Fire Crescent Wave + Iceberg + Fire Plume!
			spawn_blade_wave(d.hero,pos,Color("5cf2ff"),Color("ff661c"),0.58)
			spawn_ice_glacier(pos,1.25,1.12)
			spawn_fire_plume(pos+Vector3(0,0.4,0),Color("fff4b8"),Color("ff4410"),Color("0e070c"),4,6.4,0.96)
			spawn_aftermath(pos,8.0,Color("5cf2ff"),Color("ff661c"),1)
			spawn_flash(pos,Color("ff9248"),6.4,0.48)
		"tech_gatling":
			# 29: Lien Hoan Boc Pha — 8-Lance High-Speed Blitz Barrage + Slash Cross!
			spawn_barrage_lances(d.hero,pos,Color("ff3b5c"),0.58)
			spawn_slash_cross(pos,Color("fff0c2"),Color("ff2e52"),Color("18040c"),3,5.6,0.26)
			spawn_flash(pos,Color("ff4258"),5.2,0.22)
		"tech_haki":
			# 30: Ba Vuong Chan Thien — Colossal 15m Conqueror Haki Dome + Black-Red Lightning!
			spawn_domain_burst(pos,Color("ff1438"),0.96)
			spawn_bolt_curtain(pos,Color("ffe8ec"),Color("ff1030"),6,14.0,0.60)
			spawn_distortion(pos,Color("ff1438"),1.0,12.2,0.56,0.056)
			spawn_dust_ring(pos,Color("ff4258"),Color("3e0a16"),Color("0a0206"),14.0,0.80)
			spawn_aftermath(pos,9.2,Color("ff1a3c"),Color("24030c"),3)
		"tech_strings":
			# 31: Thien Tuyen Doan Khong — 10-Plane Razor Crimson-Gold Shatter Lattice!
			spawn_shatter_lattice(pos,Color("ff245e"),0.74)
			spawn_burst(pos+Vector3.UP*1.1,Color("ff2962"),Color("ffe070"),0,0.58,1.55)
			spawn_flash(pos,Color("ff295e"),5.8,0.32)
		"tech_kingslam":
			# 32: Dai Dia Pha Toai — 12m Meteor Sky-Blade Impale + Cascading Spires + Huge Explosion!
			spawn_sky_weapon(pos,Color("ff2838"),Color("ffd448"),0.96)
			spawn_cascading_spires(d.hero,pos,Color("1e0d12"),Color("ff2838"),1.08)
			spawn_fire_plume(pos,Color("fff2a8"),Color("ff2438"),Color("0e0508"),5,7.4,1.02)
			spawn_distortion(pos,Color("ff2238"),1.0,11.2,0.54,0.054)
			spawn_dust_ring(pos,Color("ffb878"),Color("522628"),Color("12080a"),13.8,0.84)
			spawn_aftermath(pos,9.2,Color("ff2438"),Color("ffd448"),2)
			spawn_flash(pos,Color("ff3824"),7.4,0.56)
		"totality":
			# Keep hero_id==0 classic totality outline_review clean; unleash huge elemental domain for heroes 1..7!
			if d.hero_id>0:
				var st_h:Array = d.HeroSpec.STYLES[clampi(d.hero_id,0,d.HeroSpec.COUNT-1)]
				var hc := Color(String(st_h[4]))
				var h_style := 4 if d.hero_id in [1,3,7] else (1 if d.hero_id==4 else (2 if d.hero_id==5 else 0))
				spawn_slash_cross(pos,Color("fff8e8"),hc,Color("0e0618"),5,7.8,0.44)
				spawn_distortion(pos,hc,1.0,9.8,0.54,0.048)
				spawn_dust_ring(pos,Color("ffe8c0"),hc.darkened(0.35),Color("0e0a16"),11.8,0.74)
				if d.hero_id == 4: spawn_ice_glacier(pos,1.15,1.05)
				elif d.hero_id == 5: spawn_fire_plume(pos,Color("fff2a8"),Color("ff4410"),Color("0e0608"),5,7.2,0.96)
				elif d.hero_id in [2,6,7]: spawn_bolt_curtain(pos,Color("ffffff"),hc,5,13.5,0.52)
				spawn_aftermath(pos,8.2,hc,Color("ffe68a"),h_style)
				spawn_flash(pos,hc,6.4,0.52)

func sync_pose(d):
	if reduced or d.outcome!="":
		water_vortex_rig.hide()
		solar_nova_rig.hide()
		heaven_smite_rig.hide()
		phantom_blossom_rig.hide()
		earth_quake_rig.hide()
		wind_tempest_rig.hide()
		nature_bloom_rig.hide()
		dual_eclipse_rig.hide()
		gatling_rig.hide()
		strings_rig.hide()
		kingslam_rig.hide()
		return
	# 21. Thủy Long Toàn
	water_vortex_rig.visible = d.tech.water_ticks>0
	if water_vortex_rig.visible:
		var wt:float = 1.0-float(d.tech.water_ticks)/float(maxi(1,d.tech.water_max))
		water_vortex_rig.position = d.tech.water_pos
		water_vortex_rig.rotation.y = float(d.ticks)*0.18
		var ws := smoothstep(0.0,0.22,wt)*(1.0-smoothstep(0.74,1.0,wt))
		water_vortex_rig.scale = Vector3(0.72+0.56*ws,maxf(0.08,0.68+0.48*ws),0.72+0.56*ws)
		water_dome_mat.set_shader_parameter("fade",ws)
		water_ring_mat.set_shader_parameter("fade",ws)
	# 22. Nhật Thực Bạo Phá
	solar_nova_rig.visible = d.tech.nova_ticks>0
	if solar_nova_rig.visible:
		var nt:float = 1.0-float(d.tech.nova_ticks)/float(maxi(1,d.tech.nova_max))
		solar_nova_rig.position = d.tech.nova_pos
		solar_nova_rig.rotation.y = float(d.ticks)*0.14
		var ns := smoothstep(0.08,0.30,nt)*(1.0-smoothstep(0.68,1.0,nt))
		solar_nova_rig.scale = Vector3.ONE*maxf(0.10,0.45+1.15*smoothstep(0.05,0.52,nt))
		solar_disk_mat.set_shader_parameter("fade",ns)
		solar_shell_mat.set_shader_parameter("fade",ns)
	# 23. Cửu Thiên Thần Lôi
	heaven_smite_rig.visible = d.tech.smite_ticks>0
	if heaven_smite_rig.visible:
		var smt:float = 1.0-float(d.tech.smite_ticks)/float(maxi(1,d.tech.smite_max))
		heaven_smite_rig.position = d.tech.smite_pos
		heaven_smite_rig.rotation.y = float(d.ticks)*0.24
		var sms := smoothstep(0.14,0.32,smt)*(1.0-smoothstep(0.66,1.0,smt))
		heaven_smite_rig.scale = Vector3(0.42+0.92*sms,1.0,0.42+0.92*sms)
		smite_beam_mat.set_shader_parameter("fade",sms)
		smite_spiral_mat.set_shader_parameter("fade",sms)
	# 24. Ảnh Nguyệt Liên Trảm
	phantom_blossom_rig.visible = d.tech.blossom_ticks>0
	if phantom_blossom_rig.visible:
		var blt:float = 1.0-float(d.tech.blossom_ticks)/float(maxi(1,d.tech.blossom_max))
		phantom_blossom_rig.position = d.tech.blossom_pos
		phantom_blossom_rig.rotation.y = float(d.ticks)*0.22
		var bls := smoothstep(0.0,0.22,blt)*(1.0-smoothstep(0.75,1.0,blt))
		phantom_blossom_rig.scale = Vector3.ONE*maxf(0.12,0.62+0.68*bls)
		blossom_slash_mat.set_shader_parameter("fade",bls)
	# 25. Địa Chấn Nham Thạch
	earth_quake_rig.visible = d.tech.earth_ticks>0
	if earth_quake_rig.visible:
		var et:float = 1.0-float(d.tech.earth_ticks)/float(maxi(1,d.tech.earth_max))
		earth_quake_rig.position = d.tech.earth_pos
		var es := smoothstep(0.12,0.30,et)*(1.0-smoothstep(0.76,1.0,et))
		earth_quake_rig.scale = Vector3(0.75+0.42*es,maxf(0.05,1.28*es),0.75+0.42*es)
	# 26. Cuồng Phong Liệt Nhận
	wind_tempest_rig.visible = d.tech.wind_ticks>0
	if wind_tempest_rig.visible:
		var wwt:float = 1.0-float(d.tech.wind_ticks)/float(maxi(1,d.tech.wind_max))
		wind_tempest_rig.position = d.tech.wind_pos
		wind_tempest_rig.rotation.y = float(d.ticks)*0.34
		var wws := smoothstep(0.0,0.22,wwt)*(1.0-smoothstep(0.74,1.0,wwt))
		wind_tempest_rig.scale = Vector3(0.68+0.56*wws,maxf(0.08,0.55+0.68*wws),0.68+0.56*wws)
		wind_core_mat.set_shader_parameter("fade",wws)
		wind_outer_mat.set_shader_parameter("fade",wws)
	# 27. Huyền Mộc Hoa Vũ
	nature_bloom_rig.visible = d.tech.nature_ticks>0
	if nature_bloom_rig.visible:
		var nbt:float = 1.0-float(d.tech.nature_ticks)/float(maxi(1,d.tech.nature_max))
		nature_bloom_rig.position = d.tech.nature_pos
		nature_bloom_rig.rotation.y = float(d.ticks)*0.05
		var nbs := smoothstep(0.06,0.28,nbt)*(1.0-smoothstep(0.74,1.0,nbt))
		nature_bloom_rig.scale = Vector3.ONE*maxf(0.08,0.45+0.78*nbs)
		nature_aura_mat.set_shader_parameter("fade",nbs)
	# 28. Băng Hỏa Lưỡng Nghi
	dual_eclipse_rig.visible = d.tech.dual_ticks>0
	if dual_eclipse_rig.visible:
		var dut:float = 1.0-float(d.tech.dual_ticks)/float(maxi(1,d.tech.dual_max))
		dual_eclipse_rig.position = d.tech.dual_pos
		dual_eclipse_rig.rotation.y = float(d.ticks)*0.24
		var dus := smoothstep(0.08,0.26,dut)*(1.0-smoothstep(0.72,1.0,dut))
		dual_eclipse_rig.scale = Vector3(0.65+0.60*dus,maxf(0.08,0.55+0.68*dus),0.65+0.60*dus)
		dual_ice_mat.set_shader_parameter("fade",dus)
		dual_fire_mat.set_shader_parameter("fade",dus)
	# 29. Liên Hoàn Bộc Phá
	gatling_rig.visible = d.tech.gatling_ticks>0
	if gatling_rig.visible:
		var gt:float = 1.0-float(d.tech.gatling_ticks)/float(maxi(1,d.tech.gatling_max))
		gatling_rig.position = d.tech.gatling_pos
		gatling_rig.rotation.y = float(d.ticks)*0.55
		var gs := smoothstep(0.0,0.16,gt)*(1.0-smoothstep(0.76,1.0,gt))
		gatling_rig.scale = Vector3.ONE*maxf(0.12,0.72+0.58*gs)
	# 31. Thiên Tuyến Đoạn Không
	strings_rig.visible = d.tech.strings_ticks>0
	if strings_rig.visible:
		var srt:float = 1.0-float(d.tech.strings_ticks)/float(maxi(1,d.tech.strings_max))
		strings_rig.position = d.tech.strings_pos
		strings_rig.rotation.y = float(d.ticks)*0.22
		var srs := smoothstep(0.0,0.18,srt)*(1.0-smoothstep(0.74,1.0,srt))
		strings_rig.scale = Vector3.ONE*maxf(0.15,0.65+0.62*srs)
		strings_mat.set_shader_parameter("fade",srs)
	# 32. Đại Địa Phá Toái
	kingslam_rig.visible = d.tech.kingslam_ticks>0 and d.tech.kingslam_ticks<d.tech.kingslam_max-12
	if kingslam_rig.visible:
		var kt:float = 1.0-float(d.tech.kingslam_ticks)/float(maxi(1,d.tech.kingslam_max-12))
		kingslam_rig.position = d.tech.kingslam_pos
		kingslam_rig.rotation.y = float(d.ticks)*0.28
		var ks := smoothstep(0.0,0.22,kt)*(1.0-smoothstep(0.70,1.0,kt))
		kingslam_rig.scale = Vector3(0.75+0.85*kt,maxf(0.12,0.65+0.85*ks),0.75+0.85*kt)
		kingslam_mat.set_shader_parameter("fade",ks)

func advance(dt:float):
	for c in circles:
		if float(c.age)<0.0: continue
		c.age = float(c.age)+dt
		if float(c.age)>=float(c.max) or reduced:
			c.age = -1.0
			c.node.hide()
		else:
			c.mat.set_shader_parameter("age",clampf(float(c.age)/float(c.max),0.0,1.0))
	for b in bursts:
		if float(b.age)<0.0: continue
		b.age = float(b.age)+dt
		if float(b.age)>=float(b.max) or reduced:
			b.age = -1.0
			b.node.hide()
		else:
			b.mat.set_shader_parameter("age",clampf(float(b.age)/float(b.max),0.0,1.0))
	for s in shocks:
		if float(s.age)<0.0: continue
		s.age = float(s.age)+dt
		if float(s.age)>=float(s.max) or reduced:
			s.age = -1.0
			s.node.hide()
		else:
			var u:float = clampf(float(s.age)/float(s.max),0.0,1.0)
			var ease_u := 1.0-pow(1.0-u,2.4)
			s.node.scale = Vector3.ONE*lerpf(float(s.from),float(s.to),ease_u)
			s.mat.set_shader_parameter("fade",1.0-smoothstep(0.35,1.0,u))
	if bolts_age>=0.0:
		bolts_age += dt
		if bolts_age>=bolts_max or reduced:
			bolts_age = -1.0
			bolts_root.hide()
		else:
			bolts_root.rotation.y += dt*12.5
			var flick := 0.72+0.55*absf(sin(bolts_age*48.0))
			bolts_root.scale = Vector3(flick,1.0,flick)
	if aftermath_age>=0.0:
		aftermath_age += dt
		if aftermath_age>=aftermath_max or reduced:
			aftermath_age = -1.0
			aftermath_mesh.hide()
		else:
			var au := clampf(aftermath_age/aftermath_max,0.0,1.0)
			aftermath_mat.set_shader_parameter("age",lerpf(0.28,0.99,au))
	if flash_age>=0.0:
		flash_age += dt
		if flash_age>=flash_max or reduced:
			flash_age = -1.0
			flash_light.hide()
		else:
			var fu := clampf(flash_age/flash_max,0.0,1.0)
			flash_light.light_energy = flash_energy*(1.0-fu)*(1.0-fu)
	for cr in crowns:
		if float(cr.age)<0.0: continue
		cr.age = float(cr.age)+dt
		if float(cr.age)>=float(cr.max) or reduced:
			cr.age = -1.0
			cr.node.hide()
		else:
			var cu:float = clampf(float(cr.age)/float(cr.max),0.0,1.0)
			var cs:float = float(cr.scale)*(0.45+1.15*smoothstep(0.0,0.65,cu))
			cr.node.scale = Vector3(cs,float(cr.scale)*(0.6+0.8*cu),cs)
			cr.node.rotation.y += dt*3.8
			cr.r1.scale = Vector3.ONE*(0.7+1.4*cu)
			cr.r2.scale = Vector3.ONE*(0.6+1.8*cu)
			cr.mat.set_shader_parameter("fade",1.0-smoothstep(0.42,1.0,cu))
	if haki_dome_age>=0.0:
		haki_dome_age += dt
		if haki_dome_age>=haki_dome_max or reduced:
			haki_dome_age = -1.0
			haki_dome_rig.hide()
		else:
			var hu := clampf(haki_dome_age/haki_dome_max,0.0,1.0)
			var h_sc := 0.55+3.65*smoothstep(0.0,0.75,hu)
			haki_dome_rig.scale = Vector3(h_sc,0.65+1.85*smoothstep(0.0,0.65,hu),h_sc)
			haki_dome_rig.rotation.y += dt*6.8
			haki_dome_mat.set_shader_parameter("fade",1.0-smoothstep(0.36,1.0,hu))
	for fp in fire_plumes:
		if float(fp.age)<-0.9: continue
		fp.age = float(fp.age)+dt
		if float(fp.age)>=float(fp.max) or reduced:
			fp.age = -1.0
			fp.node.hide()
		elif float(fp.age)>=0.0:
			var u := clampf(float(fp.age)/float(fp.max),0.0,1.0)
			var ease_u := 1.0-pow(1.0-u,2.0)
			fp.node.scale = Vector3.ONE*lerpf(float(fp.from),float(fp.to),ease_u)
			fp.node.position.y = float(fp.base_y)+float(fp.rise)*u
			fp.mat.set_shader_parameter("progress",u)
			fp.node.show()
	for bc in bolt_curtains:
		if float(bc.age)<0.0: continue
		bc.age = float(bc.age)+dt
		if float(bc.age)>=float(bc.max) or reduced:
			bc.age = -1.0
			bc.node.hide()
		else:
			var u := clampf(float(bc.age)/float(bc.max),0.0,1.0)
			bc.mat.set_shader_parameter("progress",u)
	for sa in slash_arcs:
		if float(sa.age)<-0.9: continue
		sa.age = float(sa.age)+dt
		if float(sa.age)>=float(sa.max) or reduced:
			sa.age = -1.0
			sa.node.hide()
		elif float(sa.age)>=0.0:
			var u := clampf(float(sa.age)/float(sa.max),0.0,1.0)
			var sc := float(sa.size)*(0.62+0.58*smoothstep(0.0,0.55,u))
			sa.node.scale = Vector3.ONE*sc
			sa.mat.set_shader_parameter("progress",u)
			sa.mat.set_shader_parameter("spin_rad",float(sa.spin0)+u*float(sa.spin_spd))
			sa.node.show()
	for dl in distorts:
		if float(dl.age)<0.0: continue
		dl.age = float(dl.age)+dt
		if float(dl.age)>=float(dl.max) or reduced:
			dl.age = -1.0
			dl.node.hide()
		else:
			var u := clampf(float(dl.age)/float(dl.max),0.0,1.0)
			var ease_u := 1.0-pow(1.0-u,2.2)
			dl.node.scale = Vector3.ONE*lerpf(float(dl.from),float(dl.to),ease_u)
			dl.mat.set_shader_parameter("fade",1.0-smoothstep(0.28,1.0,u))
	for dr in dust_rings:
		if float(dr.age)<0.0: continue
		dr.age = float(dr.age)+dt
		if float(dr.age)>=float(dr.max) or reduced:
			dr.age = -1.0
			dr.node.hide()
		else:
			var u := clampf(float(dr.age)/float(dr.max),0.0,1.0)
			var ease_u := 1.0-pow(1.0-u,2.0)
			dr.node.scale = Vector3.ONE*lerpf(float(dr.from),float(dr.to),ease_u)
			dr.mat.set_shader_parameter("progress",u)
	if ice_glacier_age>=0.0:
		ice_glacier_age += dt
		if ice_glacier_age>=ice_glacier_max or reduced:
			ice_glacier_age = -1.0
			ice_glacier_rig.hide()
		else:
			var iu := clampf(ice_glacier_age/ice_glacier_max,0.0,1.0)
			var grow := smoothstep(0.0,0.14,iu)*(1.0-smoothstep(0.76,1.0,iu))
			ice_glacier_rig.scale.y = maxf(0.06,grow*1.18)
	for sp in sky_pillars:
		if float(sp.age) < 0.0: continue
		sp.age = float(sp.age) + dt
		if float(sp.age) >= float(sp.max) or reduced:
			sp.age = -1.0
			sp.node.hide()
		else:
			var pu := clampf(float(sp.age) / float(sp.max),0.0,1.0)
			var env := smoothstep(0.0,0.12,pu) * (1.0 - smoothstep(0.45,1.0,pu))
			var rad_cur := float(sp.rad) * (0.45 + 0.95 * smoothstep(0.0,0.28,pu)) * (1.0 - 0.35 * smoothstep(0.55,1.0,pu))
			sp.node.scale = Vector3(maxf(0.05,rad_cur),1.0,maxf(0.05,rad_cur))
			sp.node.rotation.y += dt * 4.2
			var col_p:Color = sp.col
			sp.outer.albedo_color = Color(col_p.r,col_p.g,col_p.b,0.72 * env)
			sp.core.albedo_color = Color(1.0,0.98,0.92,0.94 * env)
	if hydro_dome_age >= 0.0:
		hydro_dome_age += dt
		if hydro_dome_age >= hydro_dome_max or reduced:
			hydro_dome_age = -1.0
			hydro_dome_rig.hide()
		else:
			var hu := clampf(hydro_dome_age / hydro_dome_max,0.0,1.0)
			var env := smoothstep(0.0,0.16,hu) * (1.0 - smoothstep(0.58,1.0,hu))
			var sc := lerpf(0.45,1.35,smoothstep(0.0,0.42,hu))
			hydro_dome_rig.scale = Vector3.ONE * sc
			hydro_dome_rig.rotation.y += dt * 4.8
			hydro_dome_mat.albedo_color = Color(0.28,0.92,1.0,0.48 * env)
	if nebula_web_age >= 0.0:
		nebula_web_age += dt
		if nebula_web_age >= nebula_web_max or reduced:
			nebula_web_age = -1.0
			nebula_web_rig.hide()
		else:
			var nu := clampf(nebula_web_age / nebula_web_max,0.0,1.0)
			var env := smoothstep(0.0,0.15,nu) * (1.0 - smoothstep(0.62,1.0,nu))
			var sc := lerpf(0.55,1.32,smoothstep(0.0,0.38,nu))
			nebula_web_rig.scale = Vector3.ONE * sc
			nebula_web_rig.rotation.y += dt * 1.15
			nebula_star_mat.albedo_color = Color(0.90,0.98,1.0,0.96 * env)
			var nl_c:Color = nebula_line_mat.albedo_color
			nebula_line_mat.albedo_color = Color(nl_c.r,nl_c.g,nl_c.b,0.72 * env)
	if clash_starburst_age >= 0.0:
		clash_starburst_age += dt
		if clash_starburst_age >= clash_starburst_max or reduced:
			clash_starburst_age = -1.0
			clash_starburst_rig.hide()
		else:
			var cu := clampf(clash_starburst_age / clash_starburst_max,0.0,1.0)
			var env := smoothstep(0.0,0.10,cu) * (1.0 - smoothstep(0.45,1.0,cu))
			var sc := lerpf(0.55,1.95,smoothstep(0.0,0.55,cu))
			clash_starburst_rig.scale = Vector3.ONE * sc
			clash_starburst_rig.rotation.z += dt * 1.4
			clash_spark_mat.albedo_color = Color(1.0,0.74,0.24,0.96 * env)
			clash_violet_mat.albedo_color = Color(0.84,0.36,1.0,0.85 * env)
	if victory_shatter_age >= 0.0:
		victory_shatter_age += dt
		if victory_shatter_age >= victory_shatter_max or reduced:
			victory_shatter_age = -1.0
			victory_shatter_rig.hide()
		else:
			var vu := clampf(victory_shatter_age / victory_shatter_max,0.0,1.0)
			var slash_env := smoothstep(0.0,0.06,vu) * (1.0 - smoothstep(0.24,0.52,vu))
			var shard_env := smoothstep(0.0,0.08,vu) * (1.0 - smoothstep(0.56,1.0,vu))
			var cut0 := victory_shatter_rig.get_node_or_null("CutPlane_0") as Node3D
			var cut1 := victory_shatter_rig.get_node_or_null("CutPlane_1") as Node3D
			var cut_len := lerpf(0.25,1.45,smoothstep(0.0,0.22,vu))
			var cut_th := maxf(0.05,1.35 * (1.0 - smoothstep(0.14,0.48,vu)))
			if cut0: cut0.scale = Vector3(cut_len,cut_th,1.0)
			if cut1: cut1.scale = Vector3(cut_len,cut_th,1.0)
			if victory_ring:
				var r_sc := lerpf(0.45,5.8,1.0 - pow(1.0 - vu,2.4))
				victory_ring.scale = Vector3(r_sc,1.0,r_sc)
			var t_sh := 1.0 - pow(1.0 - vu,1.8)
			for sh in victory_shards:
				var sn:MeshInstance3D = sh.node
				var vel:Vector3 = sh.vel
				var spn:Vector3 = sh.spin
				sn.position = Vector3(vel.x * t_sh * 1.45,float(sh.base_y) + vel.y * t_sh * 1.15 - 1.1 * vu * vu,vel.z * t_sh * 1.45)
				sn.rotation = spn * victory_shatter_age
				sn.scale = Vector3.ONE * maxf(0.05,(1.15 - 0.85 * vu))
			var sc0 := victory_slash_mat.albedo_color
			victory_slash_mat.albedo_color = Color(sc0.r,sc0.g,sc0.b,0.96 * maxf(slash_env,shard_env * 0.65))
			var sc1 := victory_shard_mat.albedo_color
			victory_shard_mat.albedo_color = Color(sc1.r,sc1.g,sc1.b,0.94 * shard_env)
	# Wave-7D-1: Advance all 8 Sculptural 3D VFX Archetypes cleanly!
	if w7_wave_age >= 0.0:
		w7_wave_age += dt
		if w7_wave_age >= w7_wave_max or reduced:
			w7_wave_age = -1.0; w7_wave_rig.hide()
		else:
			var wu := clampf(w7_wave_age / w7_wave_max,0.0,1.0)
			var ease_w := 1.0 - pow(1.0 - wu,2.2)
			w7_wave_rig.position = w7_wave_from.lerp(w7_wave_to,ease_w)
			w7_wave_rig.scale = Vector3(0.75 + 0.95 * ease_w,1.0 + 0.35 * sin(wu * PI),0.85 + 0.55 * ease_w)
			var fade_w := 1.0 - smoothstep(0.55,1.0,wu)
			w7_wave_mat.albedo_color.a = 0.94 * fade_w
			w7_wave_core.albedo_color.a = 0.98 * fade_w
	if w7_spires_age >= 0.0:
		w7_spires_age += dt
		if w7_spires_age >= w7_spires_max or reduced:
			w7_spires_age = -1.0; w7_spires_rig.hide()
		else:
			var su := clampf(w7_spires_age / w7_spires_max,0.0,1.0)
			var fade_s := 1.0 - smoothstep(0.68,1.0,su)
			for sp_d in w7_spires:
				var loc_t := maxf(0.0,w7_spires_age - float(sp_d.delay))
				var pop := clampf(loc_t / 0.14,0.0,1.0)
				var h_cur := float(sp_d.max_h) * (1.0 - pow(1.0 - pop,3.0)) * fade_s
				(sp_d.node as Node3D).scale = Vector3(1.0 + 0.25 * pop,maxf(0.02,h_cur),1.0 + 0.25 * pop)
			w7_spires_rim.albedo_color.a = 0.95 * fade_s
	if w7_skyblade_age >= 0.0:
		w7_skyblade_age += dt
		if w7_skyblade_age >= w7_skyblade_max or reduced:
			w7_skyblade_age = -1.0; w7_skyblade_rig.hide()
		else:
			var ku := clampf(w7_skyblade_age / w7_skyblade_max,0.0,1.0)
			# Beat 1 (0..0.16): Hover high in dramatic tension; Beat 2 (0.16..0.30): Violent vertical slam!
			var drop_t := smoothstep(0.14,0.28,ku)
			w7_skyblade_rig.position.y = lerpf(13.5,0.0,drop_t * drop_t)
			var env_k := smoothstep(0.0,0.08,ku) * (1.0 - smoothstep(0.58,1.0,ku))
			var ring_t := smoothstep(0.26,0.92,ku)
			w7_skyblade_ring.visible = ku >= 0.25
			w7_skyblade_ring.scale = Vector3.ONE * lerpf(0.6,5.4,1.0 - pow(1.0 - ring_t,2.2))
			w7_skyblade_mat.albedo_color.a = 0.95 * env_k
			w7_skyblade_edge.albedo_color.a = 0.98 * env_k
	if w7_dragon_age >= 0.0:
		w7_dragon_age += dt
		if w7_dragon_age >= w7_dragon_max or reduced:
			w7_dragon_age = -1.0; w7_dragon_rig.hide()
		else:
			var du := clampf(w7_dragon_age / w7_dragon_max,0.0,1.0)
			var fwd_d := (w7_dragon_to - w7_dragon_from)
			if fwd_d.length_squared() < 0.1: fwd_d = Vector3.FORWARD * 8.0
			var side_d := Vector3(-fwd_d.z,0.0,fwd_d.x).normalized()
			for i in w7_dragon_segs.size():
				var su_d := clampf(du * 1.35 - float(i) * 0.048,0.0,1.0)
				var base_p := w7_dragon_from.lerp(w7_dragon_to,su_d)
				var helix := su_d * TAU * 1.65
				var amp := sin(su_d * PI) * 2.4
				var p_seg := base_p + side_d * (sin(helix) * amp) + Vector3.UP * (1.2 + absf(cos(helix)) * amp * 0.72)
				var sn_d:Node3D = w7_dragon_segs[i]
				sn_d.position = p_seg
				sn_d.visible = su_d > 0.01 and su_d < 0.99
				if i == 0 and fwd_d.length_squared() > 0.01:
					sn_d.rotation.y = atan2(-fwd_d.x,-fwd_d.z)
			w7_dragon_mat.albedo_color.a = 0.96 * (1.0 - smoothstep(0.72,1.0,du))
	if w7_shatter_age >= 0.0:
		w7_shatter_age += dt
		if w7_shatter_age >= w7_shatter_max or reduced:
			w7_shatter_age = -1.0; w7_shatter_rig.hide()
		else:
			var xu := clampf(w7_shatter_age / w7_shatter_max,0.0,1.0)
			var freeze_w := smoothstep(0.0,0.08,xu) * (1.0 - smoothstep(0.45,0.78,xu))
			var blast_w := smoothstep(0.32,1.0,xu)
			for ci in w7_shatter_cuts.size():
				var cm:Node3D = w7_shatter_cuts[ci]
				cm.scale = Vector3(lerpf(0.15,1.25,smoothstep(0.0,0.18,xu)),maxf(0.12,1.6 * freeze_w),1.0)
			for sh in w7_shatter_shards:
				var sm:Node3D = sh.node
				var dv:Vector3 = sh.dir
				sm.position = dv * (float(sh.r0) + blast_w * 5.8) + Vector3.UP * 1.35
				sm.rotation = Vector3(xu * 6.0,xu * 8.0,xu * 4.5)
				sm.scale = Vector3.ONE * (1.0 - blast_w * 0.78)
			w7_shatter_mat.albedo_color.a = 0.96 * (1.0 - smoothstep(0.68,1.0,xu))
	if w7_funnel_age >= 0.0:
		w7_funnel_age += dt
		if w7_funnel_age >= w7_funnel_max or reduced:
			w7_funnel_age = -1.0; w7_funnel_rig.hide()
		else:
			var fu := clampf(w7_funnel_age / w7_funnel_max,0.0,1.0)
			var env_f := smoothstep(0.0,0.14,fu) * (1.0 - smoothstep(0.62,1.0,fu))
			w7_funnel_rig.rotation.y += dt * (8.5 + 6.0 * fu)
			w7_funnel_rig.scale = Vector3(0.45 + 0.95 * smoothstep(0.0,0.35,fu),maxf(0.1,1.15 * env_f),0.45 + 0.95 * smoothstep(0.0,0.35,fu))
			for db in w7_funnel_debris:
				var dn:Node3D = db.node
				var a_d := float(db.ang0) + w7_funnel_age * 7.2
				var r_d := float(db.rad) * (1.1 - 0.35 * sin(fu * PI))
				dn.position = Vector3(cos(a_d) * r_d,fmod(float(db.h0) + w7_funnel_age * 5.2,9.0),sin(a_d) * r_d)
				dn.rotation = Vector3(a_d,a_d * 1.3,a_d * 0.7)
			w7_funnel_mat.albedo_color.a = 0.88 * env_f
	if w7_barrage_age >= 0.0:
		w7_barrage_age += dt
		if w7_barrage_age >= w7_barrage_max or reduced:
			w7_barrage_age = -1.0; w7_barrage_rig.hide()
		else:
			var bu := clampf(w7_barrage_age / w7_barrage_max,0.0,1.0)
			for bl in w7_barrage_lances:
				var lt := clampf((w7_barrage_age - float(bl.delay)) / 0.24,0.0,1.0)
				var lm:Node3D = bl.node
				lm.position = (bl.start as Vector3).lerp(bl.end as Vector3,lt * lt)
				lm.visible = w7_barrage_age >= float(bl.delay) * 0.35 and lt < 0.99
			w7_barrage_mat.albedo_color.a = 0.96 * (1.0 - smoothstep(0.75,1.0,bu))
	if w7_domain_age >= 0.0:
		w7_domain_age += dt
		if w7_domain_age >= w7_domain_max or reduced:
			w7_domain_age = -1.0; w7_domain_rig.hide()
		else:
			var mu := clampf(w7_domain_age / w7_domain_max,0.0,1.0)
			var ease_m := 1.0 - pow(1.0 - mu,2.6)
			var rad_m := lerpf(1.2,11.5,ease_m)
			w7_domain_rig.scale = Vector3(rad_m,rad_m * 0.65,rad_m)
			w7_domain_ring.rotation.y += dt * 4.6
			w7_domain_mat.albedo_color.a = 0.82 * (1.0 - smoothstep(0.32,1.0,mu))
