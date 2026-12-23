extends "res://game/art/forge.gd"

# Multi-Layer 3D Anime Skill Spectacle Engine (Pha 36):
# Orchestrates ground/sky arcane magic circles, layered volumetric vortex/beam/dome/nova shells,
# 64-particle GPU elemental bursts, branching 3D lightning bolts, shockwave spheres, and dynamic flash lights
# across ALL 24 selectable techniques and ALL 8 Hero-Exclusive Ultimates!

const CIRCLE_SHADER = preload("res://game/art/magic_circle.gdshader")
const VORTEX_SHADER = preload("res://game/art/vortex_shell.gdshader")
const BURST_SHADER = preload("res://game/art/element_burst.gdshader")
const ICE_CRYSTAL_SHADER = preload("res://game/art/ice_crystal.gdshader")
const INK_VFX_SHADER = preload("res://game/art/anime_vfx_ink.gdshader")
const FLIPBOOK_SHADER = preload("res://game/art/vfx_flipbook.gdshader")
const DISTORT_SHADER = preload("res://game/art/vfx_distortion.gdshader")
const ANIME_VFX_SHADER = preload("res://game/art/vfx_anime_master.gdshader")
const TEX_SMOKE_RING = preload("res://game/assets/vfx/fx_smoke_ring.png")
const TEX_W12_FLAME = preload("res://game/assets/vfx/vfx_flame_scroll.png")
const TEX_W12_WATER = preload("res://game/assets/vfx/vfx_water_caustic.png")
const TEX_W12_LIGHTNING = preload("res://game/assets/vfx/vfx_lightning_ribbon.png")
const TEX_W12_SLASH = preload("res://game/assets/vfx/vfx_slash_brush.png")
const TEX_W12_NOISE = preload("res://game/assets/vfx/vfx_erosion_noise.png")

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
var frost_plumes:Array[Dictionary] = []
var frost_cursor := 0
var bolt_curtains:Array[Dictionary] = []
var bolt_cursor := 0
# Wave-11C: Fixed pooled combat GPUParticles3D rigs (zero runtime allocations!)
var w11_gpu_embers:GPUParticles3D
var w11_gpu_frost:GPUParticles3D
var w11_gpu_sparks:GPUParticles3D
var w11_gpu_plasma:GPUParticles3D
# Wave-12: Stylized UV-scrolling anime VFX rigs & 3-beat Weapon Connection
var w12_fire_shells:Array[Dictionary] = []
var w12_ice_ground_mat:ShaderMaterial
var w12_hydro_dome_mat:ShaderMaterial
var w12_hydro_skirt_mat:ShaderMaterial
var w12_clash_halo_mat:ShaderMaterial
var w12_wrap_arcs_mat:ShaderMaterial
var w12_weapon_charge_rig := Node3D.new()
var w12_weapon_charge_mat:ShaderMaterial
var w12_travel_pool:Array[Dictionary] = []
var w12_travel_cursor := 0
var w12_last_sword_tip := Vector3.ZERO
var w12_has_sword_tip := false
var _w12_last_charge_sk := -1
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
var hydro_dome_mat:Material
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
var victory_slash_mat:ShaderMaterial
var victory_shard_mat:ShaderMaterial
var victory_shards:Array[Dictionary] = []
var victory_ring:MeshInstance3D
var victory_shatter_age := -1.0
var victory_shatter_max := 1.65
# Wave-7D-1: 8 Unmistakable 3D Sculptural VFX Archetypes (zero generic identical rings!)
var w7_wave_rig := Node3D.new()
var w7_wave_mat:ShaderMaterial
var w7_wave_core:ShaderMaterial
var w7_wave_from := Vector3.ZERO
var w7_wave_to := Vector3.ZERO
var w7_wave_age := -1.0
var w7_wave_max := 0.56

var w7_spires_rig := Node3D.new()
var w7_spires:Array[Dictionary] = []
var w7_spires_mat:StandardMaterial3D
var w7_spires_rim:ShaderMaterial
var w7_spires_age := -1.0
var w7_spires_max := 1.05

var w7_skyblade_rig := Node3D.new()
var w7_skyblade_mat:ShaderMaterial
var w7_skyblade_edge:ShaderMaterial
var w7_skyblade_ring:MeshInstance3D
var w7_skyblade_age := -1.0
var w7_skyblade_max := 0.92

var w7_dragon_rig := Node3D.new()
var w7_dragon_segs:Array[Node3D] = []
var w7_dragon_mat:ShaderMaterial
var w7_dragon_from := Vector3.ZERO
var w7_dragon_to := Vector3.ZERO
var w7_dragon_age := -1.0
var w7_dragon_max := 0.88

var w7_shatter_rig := Node3D.new()
var w7_shatter_cuts:Array[Node3D] = []
var w7_shatter_shards:Array[Dictionary] = []
var w7_shatter_mat:ShaderMaterial
var w7_shatter_age := -1.0
var w7_shatter_max := 0.72

var w7_funnel_rig := Node3D.new()
var w7_funnel_debris:Array[Dictionary] = []
var w7_funnel_mat:ShaderMaterial
var w7_funnel_age := -1.0
var w7_funnel_max := 1.02

var w7_barrage_rig := Node3D.new()
var w7_barrage_lances:Array[Dictionary] = []
var w7_barrage_mat:ShaderMaterial
var w7_barrage_age := -1.0
var w7_barrage_max := 0.78

var w7_domain_rig := Node3D.new()
var w7_domain_mat:ShaderMaterial
var w7_domain_ring:MeshInstance3D
var w7_domain_age := -1.0
var w7_domain_max := 0.86

# Wave-8A-2: 3 New Bespoke Anime Archetypes (Omni-Cut Barrage, Tether String Web, Ground Shock Ring + Lightning)
var w8_omni_rig := Node3D.new()
var w8_omni_cuts:Array[Dictionary] = []
var w8_omni_mat:ShaderMaterial
var w8_omni_age := -1.0
var w8_omni_max := 0.62

var w8_tether_rig := Node3D.new()
var w8_tether_lines:Array[Dictionary] = []
var w8_tether_mat:ShaderMaterial
var w8_tether_age := -1.0
var w8_tether_max := 0.78

var w8_shock_ring_rig := Node3D.new()
var w8_shock_rings:Array[MeshInstance3D] = []
var w8_shock_bolts:Array[MeshInstance3D] = []
var w8_shock_mat:ShaderMaterial
var w8_shock_bolt_mat:ShaderMaterial
var w8_shock_age := -1.0
var w8_shock_max := 0.74

# Wave-10C: 3 Physically Distinct 3D Elemental Geometry Rigs (Ice Cluster, Fire Vortex Helix, Ground Arcs)
var w10_ice_cluster_rig := Node3D.new()
var w10_ice_spires:Array[Dictionary] = []
var w10_ice_age := -1.0
var w10_ice_max := 1.15
var w10_ice_scale := 1.0

var w10_fire_vortex_rig := Node3D.new()
var w10_fire_helices:Array[MeshInstance3D] = []
var w10_fire_age := -1.0
var w10_fire_max := 1.02

var w10_ground_arcs_rig := Node3D.new()
var w10_ground_arcs:Array[Dictionary] = []
var w10_arcs_mat:ShaderMaterial
var w10_arcs_age := -1.0
var w10_arcs_max := 0.62
var w10_arcs_step_acc := 0.0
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
var hero_elem_light := OmniLight3D.new()
var hero_elem_age := -1.0
var hero_elem_max := 0.42
var hero_elem_energy := 2.4

var reduced := false

func _ready():
	CIRCLE_SHADER.get_rid()
	VORTEX_SHADER.get_rid()
	BURST_SHADER.get_rid()
	ANIME_VFX_SHADER.get_rid()
	build_pools()
	build_new_skill_rigs()
	build_distinct_vfx_pools()
	build_wave7_archetypes()
	build_wave12_weapon_links()
	_disable_fx_gi(self)
	clear()

func _disable_fx_gi(node:Node):
	for ch in node.get_children():
		if ch is MeshInstance3D:
			ch.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			ch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ch.get_child_count() > 0:
			_disable_fx_gi(ch)

func _make_anime_vfx_mat(mode_i:int,main_tex:Texture2D,core:Color,mid:Color,dark:Color,scroll_v:Vector2,uv_s:=Vector2.ONE,flow_s:=0.14,erosion_s:=0.85,fresnel_p:=1.6,depth_f:=0.65,rim_b:=0.45,opacity_v:=0.94) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = ANIME_VFX_SHADER
	m.set_shader_parameter("main_tex",main_tex)
	m.set_shader_parameter("noise_tex",TEX_W12_NOISE)
	m.set_shader_parameter("mode",mode_i)
	m.set_shader_parameter("progress",0.25)
	m.set_shader_parameter("uv_scale",uv_s)
	m.set_shader_parameter("scroll_vel",scroll_v)
	m.set_shader_parameter("flow_strength",flow_s)
	m.set_shader_parameter("erosion_power",erosion_s)
	m.set_shader_parameter("soft_depth_fade",depth_f)
	m.set_shader_parameter("fresnel_power",fresnel_p)
	m.set_shader_parameter("rim_boost",rim_b)
	m.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b))
	m.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b))
	m.set_shader_parameter("dark_col",Vector3(dark.r,dark.g,dark.b))
	m.set_shader_parameter("opacity",opacity_v)
	m.set_shader_parameter("sweep_head",1.0)
	return m

func _build_open_shell_cone(r_bot:float,r_top:float,height:float,segs:=28,rings:=8,flare:=0.28) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows:Array = []
	for j in rings + 1:
		var v := float(j) / float(rings)
		var y := v * height
		var waist := sin(v * PI) * flare
		var r := lerpf(r_bot,r_top,v) + waist
		var row:Array = []
		for i in segs + 1:
			var u := float(i) / float(segs)
			var a := u * TAU
			var pos := Vector3(cos(a) * r,y,sin(a) * r)
			var nrm := Vector3(cos(a),0.22 * (r_bot - r_top) / maxf(0.1,height),sin(a)).normalized()
			row.append([pos,nrm,Vector2(u,v)])
		rows.append(row)
	for j in rings:
		for i in segs:
			var a0:Array = rows[j][i]
			var a1:Array = rows[j][i + 1]
			var b0:Array = rows[j + 1][i]
			var b1:Array = rows[j + 1][i + 1]
			st.set_normal(a0[1]); st.set_uv(a0[2]); st.add_vertex(a0[0])
			st.set_normal(a1[1]); st.set_uv(a1[2]); st.add_vertex(a1[0])
			st.set_normal(b1[1]); st.set_uv(b1[2]); st.add_vertex(b1[0])
			st.set_normal(a0[1]); st.set_uv(a0[2]); st.add_vertex(a0[0])
			st.set_normal(b1[1]); st.set_uv(b1[2]); st.add_vertex(b1[0])
			st.set_normal(b0[1]); st.set_uv(b0[2]); st.add_vertex(b0[0])
	return st.commit()

func _build_crossed_lightning_mesh(height:float,rad:float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var ang := float(k) * (PI / 3.0)
		var dir := Vector3(cos(ang),0.0,sin(ang))
		var nrm := Vector3(-sin(ang),0.0,cos(ang))
		var segs := 8
		var prev_l := Vector3.ZERO
		var prev_r := Vector3.ZERO
		for s in segs + 1:
			var u := float(s) / float(segs)
			var y := u * height
			var sway := sin(u * PI * 3.0 + float(k) * 2.1) * rad * 0.24
			var half_w := rad * (1.0 - 0.15 * sin(u * PI))
			var center := nrm * sway + Vector3(0.0,y,0.0)
			var cur_l := center - dir * half_w
			var cur_r := center + dir * half_w
			if s > 0:
				var u0 := float(s - 1) / float(segs)
				st.set_normal(nrm); st.set_uv(Vector2(u0,0.0)); st.add_vertex(prev_l)
				st.set_normal(nrm); st.set_uv(Vector2(u0,1.0)); st.add_vertex(prev_r)
				st.set_normal(nrm); st.set_uv(Vector2(u,1.0)); st.add_vertex(cur_r)
				st.set_normal(nrm); st.set_uv(Vector2(u0,0.0)); st.add_vertex(prev_l)
				st.set_normal(nrm); st.set_uv(Vector2(u,1.0)); st.add_vertex(cur_r)
				st.set_normal(nrm); st.set_uv(Vector2(u,0.0)); st.add_vertex(cur_l)
			prev_l = cur_l; prev_r = cur_r
	return st.commit()

func _build_curved_slash_shell(radius:float,width:float,arc_rad:float,segs:=24) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start_a := -arc_rad * 0.5
	var prev_in := Vector3.ZERO
	var prev_out := Vector3.ZERO
	for s in segs + 1:
		var u := float(s) / float(segs)
		var a := start_a + u * arc_rad
		var taper := 0.35 + 0.65 * sin(u * PI)
		var r_in := maxf(0.05,radius - width * 0.5 * taper)
		var r_out := radius + width * 0.5 * taper
		var lift := sin(u * PI) * width * 0.16
		var cur_in := Vector3(cos(a) * r_in,lift * 0.25,sin(a) * r_in)
		var cur_out := Vector3(cos(a) * r_out,lift,sin(a) * r_out)
		if s > 0:
			var u0 := float(s - 1) / float(segs)
			var nrm := Vector3.UP
			st.set_normal(nrm); st.set_uv(Vector2(u0,0.0)); st.add_vertex(prev_in)
			st.set_normal(nrm); st.set_uv(Vector2(u0,1.0)); st.add_vertex(prev_out)
			st.set_normal(nrm); st.set_uv(Vector2(u,1.0)); st.add_vertex(cur_out)
			st.set_normal(nrm); st.set_uv(Vector2(u0,0.0)); st.add_vertex(prev_in)
			st.set_normal(nrm); st.set_uv(Vector2(u,1.0)); st.add_vertex(cur_out)
			st.set_normal(nrm); st.set_uv(Vector2(u,0.0)); st.add_vertex(cur_in)
		prev_in = cur_in; prev_out = cur_out
	return st.commit()

func _build_faceted_crystal_blade(w:float,d_v:float,h:float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base_pts:Array[Vector3] = []
	var mid_pts:Array[Vector3] = []
	var angles := [0.0,1.15,2.45,3.75,5.05]
	for k in 5:
		var ang:float = float(angles[k])
		var rx := w * (0.95 if k % 2 == 0 else 0.72)
		var rz := d_v * (1.05 if k == 0 else 0.78)
		base_pts.append(Vector3(cos(ang) * rx * 0.62,0.0,sin(ang) * rz * 0.62))
		mid_pts.append(Vector3(cos(ang) * rx * 1.15 + w * 0.08,h * (0.48 + 0.07 * float(k % 2)),sin(ang) * rz * 1.08))
	var tip := Vector3(w * 0.32,h,d_v * 0.14)
	for k in 5:
		var nk := (k + 1) % 5
		var b0:Vector3 = base_pts[k]; var b1:Vector3 = base_pts[nk]
		var m0:Vector3 = mid_pts[k]; var m1:Vector3 = mid_pts[nk]
		var n_lo := (b1 - b0).cross(m0 - b0).normalized()
		st.set_normal(n_lo); st.add_vertex(b0)
		st.set_normal(n_lo); st.add_vertex(b1)
		st.set_normal(n_lo); st.add_vertex(m1)
		st.set_normal(n_lo); st.add_vertex(b0)
		st.set_normal(n_lo); st.add_vertex(m1)
		st.set_normal(n_lo); st.add_vertex(m0)
		var n_hi := (m1 - m0).cross(tip - m0).normalized()
		st.set_normal(n_hi); st.add_vertex(m0)
		st.set_normal(n_hi); st.add_vertex(m1)
		st.set_normal(n_hi); st.add_vertex(tip)
	return st.commit()

func _element_colors_for_skill(sk:int) -> Array:
	match sk:
		1,6,13: return [Color("e2ffff"),Color("34dcff"),Color("081e38")]
		7,10,15,22,25: return [Color("fff2b4"),Color("ff440e"),Color("180506")]
		12,14,23: return [Color("f4fbff"),Color("52a8ff"),Color("060a22")]
		2,18,19,24: return [Color("ffd6ec"),Color("d430a8"),Color("12041c")]
		21: return [Color("f0ffff"),Color("1cc4ff"),Color("062040")]
		11: return [Color("e8f4ff"),Color("8c7cff"),Color("0c0824")]
		5,27: return [Color("ffe8f4"),Color("ff6eb4"),Color("1e081a")]
		26: return [Color("e4fff0"),Color("2ee896"),Color("062018")]
		28: return [Color("e8fcff"),Color("ff7232"),Color("100818")]
		29,30,31,32: return [Color("fff0c8"),Color("ff2244"),Color("180208")]
		_: return [Color("fff4d4"),Color("62e8ff"),Color("0a1428")]

func build_wave12_weapon_links():
	# 1. Weapon-Tip Elemental Charge Aura (Beat 1 of 3-Beat Connection)
	add_child(w12_weapon_charge_rig)
	var blade_shell := _build_open_shell_cone(0.11,0.025,1.42,16,4,0.12)
	w12_weapon_charge_mat = _make_anime_vfx_mat(0,TEX_W12_FLAME,Color("fff4d0") * 1.65,Color("54e4ff") * 1.35,Color("081428"),Vector2(0.4,-3.2),Vector2(2.0,1.0),0.16,0.65,1.4,0.35,0.45,0.88)
	var ch_m := MeshInstance3D.new()
	ch_m.mesh = blade_shell
	ch_m.material_override = w12_weapon_charge_mat
	ch_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w12_weapon_charge_rig.add_child(ch_m)
	w12_weapon_charge_rig.hide()
	# 2. Pool of 4 Traveling Energy Streaks (Beat 2: weapon tip -> Boss impact point!)
	var streak_m := _build_curved_slash_shell(1.0,0.28,PI * 0.52,14)
	for i in 4:
		var smi := MeshInstance3D.new()
		smi.mesh = streak_m
		smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var smat := _make_anime_vfx_mat(4,TEX_W12_SLASH,Color("d8ffff") * 1.35,Color("0ea6ff") * 1.18,Color("061838"),Vector2(-1.8,0.0),Vector2.ONE,0.08,0.88,1.2,0.28,0.35,0.92)
		smi.material_override = smat
		add_child(smi)
		smi.hide()
		w12_travel_pool.append({"node":smi,"mat":smat,"age":-1.0,"max":0.24,"from":Vector3.ZERO,"to":Vector3.ZERO})

func sync_weapon_charge(d,s_base:Vector3,s_tip:Vector3):
	w12_last_sword_tip = s_tip
	w12_has_sword_tip = true
	if reduced or d.outcome != "":
		w12_weapon_charge_rig.hide()
		return
	var act:String = String(d.action)
	var charging:bool = (act.begins_with("tech_") or act == "totality") and d.age <= 22
	if not charging:
		w12_weapon_charge_rig.hide()
		return
	var seg := s_tip - s_base
	var ln := seg.length()
	if ln < 0.05:
		w12_weapon_charge_rig.hide()
		return
	var sk:int = clampi(int(d.tech.active_id),1,d.TechniqueSpec.COUNT)
	if sk != _w12_last_charge_sk:
		_w12_last_charge_sk = sk
		var cols:Array = _element_colors_for_skill(sk)
		var c_core:Color = cols[0]; var c_mid:Color = cols[1]; var c_dark:Color = cols[2]
		w12_weapon_charge_mat.set_shader_parameter("core_col",Vector3(c_core.r,c_core.g,c_core.b) * 1.65)
		w12_weapon_charge_mat.set_shader_parameter("mid_col",Vector3(c_mid.r,c_mid.g,c_mid.b) * 1.32)
		w12_weapon_charge_mat.set_shader_parameter("dark_col",Vector3(c_dark.r,c_dark.g,c_dark.b))
	w12_weapon_charge_mat.set_shader_parameter("progress",clampf(float(d.age) / 22.0,0.04,0.88))
	w12_weapon_charge_rig.global_position = s_base
	w12_weapon_charge_rig.basis = Basis(Quaternion(Vector3.UP,seg.normalized()))
	w12_weapon_charge_rig.scale = Vector3(1.0,clampf(ln / 1.42,0.55,1.65),1.0)
	w12_weapon_charge_rig.show()

# Hiệu ứng phục vụ trận đấu: luôn chừa chỗ để thấy người chơi, đối thủ và vùng nguy hiểm.
const RING_SCALE := 0.60
const LENS_SCALE := 0.55
const SEAL_SCALE := 0.72

func spawn_travel_streak(origin:Vector3,target:Vector3,core_col:Color,mid_col:Color,dur:=0.22):
	if reduced or w12_travel_pool.is_empty(): return
	var slot:Dictionary = w12_travel_pool[w12_travel_cursor]
	w12_travel_cursor = (w12_travel_cursor + 1) % w12_travel_pool.size()
	slot.age = 0.0
	slot.max = maxf(0.14,dur)
	slot.from = origin
	slot.to = target
	var n:MeshInstance3D = slot.node
	var vec := target - origin
	var dist := maxf(0.8,vec.length())
	var dir := vec / dist
	var side := dir.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.05: side = Vector3.RIGHT
	n.position = origin.lerp(target,0.5)
	n.basis = Basis(side,Vector3.UP,dir).rotated(dir,randf_range(-0.6,0.6))
	n.scale = Vector3(0.55 + dist * 0.14,1.0,maxf(0.8,dist * 0.56))
	var mat:ShaderMaterial = slot.mat
	mat.set_shader_parameter("core_col",Vector3(core_col.r,core_col.g,core_col.b) * 1.28)
	mat.set_shader_parameter("mid_col",Vector3(mid_col.r,mid_col.g,mid_col.b) * 1.12)
	mat.set_shader_parameter("dark_col",Vector3(mid_col.r,mid_col.g,mid_col.b) * 0.14)
	mat.set_shader_parameter("progress",0.04)
	mat.set_shader_parameter("sweep_head",0.35)
	n.show()

func build_distinct_vfx_pools():
	var flat_pl := PlaneMesh.new()
	flat_pl.size = Vector2(1.0,1.0)
	var d_sph := SphereMesh.new()
	d_sph.radius = 1.0
	d_sph.height = 2.0
	d_sph.radial_segments = 24
	d_sph.rings = 14

	# 1. Pool of 6 Wave-12 Tapered UV-Scrolling Anime Fire Shells (zero cotton-ball spheres!)
	var fire_shell_m := _build_open_shell_cone(0.52,0.22,1.42,24,6,0.34)
	for i in 6:
		var mi := MeshInstance3D.new()
		mi.mesh = fire_shell_m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := _make_anime_vfx_mat(0,TEX_W12_FLAME,Color("fff2b4") * 1.68,Color("ff440c") * 1.32,Color("120406"),Vector2(0.28 + float(i % 2) * 0.12,-1.85),Vector2(2.0,1.1),0.16,0.88,1.5,0.75,0.38,0.92)
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		fire_plumes.append({"node":mi,"mat":mat,"age":-1.0,"max":0.85,"from":1.1,"to":2.8,"rise":1.1,"base_y":0.15})

	# 1b. Wave-12 Low Ground-Hugging Swirling Frost Mist Shells
	var frost_shell_m := _build_open_shell_cone(1.22,0.72,0.82,24,5,0.40)
	for i in 4:
		var fmi := MeshInstance3D.new()
		fmi.mesh = frost_shell_m
		fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fmat := _make_anime_vfx_mat(1,TEX_W12_WATER,Color("ecffff") * 1.32,Color("3ec8ff") * 1.12,Color("08223d"),Vector2(0.42,-0.55),Vector2(2.0,1.0),0.14,0.82,1.8,0.95,0.52,0.76)
		fmi.material_override = fmat
		add_child(fmi)
		fmi.hide()
		frost_plumes.append({"node":fmi,"mat":fmat,"age":-1.0,"max":1.05,"from":1.1,"to":3.4,"rise":0.35,"base_y":0.06})

	# 2. Pool of 6 Wave-12 3D Crossed Multi-Strand Forked Lightning Curtains (rich from every angle!)
	var bolt_3d_m := _build_crossed_lightning_mesh(1.0,0.42)
	for i in 6:
		var mi := MeshInstance3D.new()
		mi.mesh = bolt_3d_m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := _make_anime_vfx_mat(2,TEX_W12_LIGHTNING,Color("eef8ff") * 1.38,Color("429cff") * 1.18,Color("050a20"),Vector2(1.4,-3.2),Vector2(1.0,1.0),0.10,0.72,1.2,0.55,0.42,0.92)
		mi.material_override = mat
		add_child(mi)
		mi.hide()
		bolt_curtains.append({"node":mi,"mat":mat,"age":-1.0,"max":0.42})

	# 3. Pool of 8 Wave-12 Calligraphic Curved Anime Slash Arcs
	var slash_3d_m := _build_curved_slash_shell(1.0,0.42,PI * 1.18,24)
	for i in 8:
		var mi := MeshInstance3D.new()
		mi.mesh = slash_3d_m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := _make_anime_vfx_mat(4,TEX_W12_SLASH,Color("fff6e0") * 1.65,Color("ff5c28") * 1.30,Color("120416"),Vector2(-0.8,0.0),Vector2.ONE,0.06,0.92,1.2,0.42,0.35,0.94)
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

	# 6. Wave-12 Asymmetric Directional Faceted Crystal Fan (Ref #3 Ice / #5 Jingliu)
	add_child(ice_glacier_rig)
	var ice_mat := ShaderMaterial.new()
	ice_mat.shader = ICE_CRYSTAL_SHADER
	var ice_blade_m := _build_faceted_crystal_blade(0.46,0.34,1.0)
	var ice_ground_m := PlaneMesh.new(); ice_ground_m.size = Vector2(9.2,9.2)
	w12_ice_ground_mat = _make_anime_vfx_mat(1,TEX_W12_WATER,Color("8ae6ff") * 0.86,Color("167cd4") * 0.86,Color("04142b"),Vector2(0.08,0.06),Vector2(1.4,1.4),0.08,0.75,1.4,0.42,0.22,0.54)
	w12_ice_ground_mat.set_shader_parameter("radial_fade",1.0)
	var ig_disc := MeshInstance3D.new()
	ig_disc.mesh = ice_ground_m; ig_disc.position.y = 0.06; ig_disc.material_override = w12_ice_ground_mat
	ig_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ice_glacier_rig.add_child(ig_disc)
	for k in 14:
		var fan_t := float(k) / 13.0
		var ang := lerpf(-1.55,1.55,fan_t) + (0.45 if k % 3 == 0 else -0.22)
		var ring_r := 0.72 + float(k % 3) * 1.18 + absf(fan_t - 0.5) * 0.9
		var h_sp := 1.65 + (1.0 - absf(fan_t - 0.5) * 1.1) * 2.15 + float((k * 5) % 3) * 0.55
		var sp := MeshInstance3D.new()
		sp.mesh = ice_blade_m
		sp.position = Vector3(sin(ang) * ring_r,0.0,cos(ang) * ring_r - 0.85)
		sp.scale = Vector3(0.75 + 0.35 * float(k % 3),h_sp,0.75 + 0.25 * float((k + 1) % 3))
		sp.rotation = Vector3(0.36 + 0.44 * float(k % 3) * 0.5,ang,sin(float(k) * 1.7) * 0.28)
		sp.material_override = ice_mat
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ice_glacier_rig.add_child(sp)
	ice_glacier_rig.hide()

	# 7. Wave-12 Tapered UV-Scrolling Sky Light / Flame / Thunder Pillars (pool of 3, Ref #3 Tile 2!)
	var p_cyl := _build_open_shell_cone(1.22,0.58,16.0,24,6,0.22)
	var p_core := _build_open_shell_cone(0.48,0.20,16.2,18,5,0.12)
	var p_flare := _build_open_shell_cone(3.1,1.15,1.6,24,4,0.35)
	for i in 3:
		var proot := Node3D.new()
		# Wave-14 QA fix: translucent layered sky pillar so Boss & Hero stay crisp inside (zero cream-white blowout!)
		var outer_m := _make_anime_vfx_mat(0,TEX_W12_FLAME,Color("ffe6a8") * 1.02,Color("e88424") * 0.88,Color("1c0e06"),Vector2(0.45,-2.4),Vector2(2.0,2.2),0.18,0.84,1.6,0.75,0.52,0.48)
		var core_m := _make_anime_vfx_mat(0,TEX_W12_FLAME,Color("fff0c8") * 1.08,Color("ffb848") * 0.94,Color("281808"),Vector2(-0.3,-3.1),Vector2(1.5,2.4),0.14,0.76,1.3,0.65,0.44,0.58)
		var om := MeshInstance3D.new()
		om.mesh = p_cyl; om.material_override = outer_m
		om.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		proot.add_child(om)
		var cm := MeshInstance3D.new()
		cm.mesh = p_core; cm.material_override = core_m
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		proot.add_child(cm)
		var fm := MeshInstance3D.new()
		fm.mesh = p_flare; fm.position.y = 0.05; fm.material_override = outer_m
		fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		proot.add_child(fm)
		add_child(proot)
		proot.hide()
		sky_pillars.append({"node":proot,"outer":outer_m,"core":core_m,"age":-1.0,"max":0.72,"rad":1.2,"col":Color("ffd25a")})

	# 8. Wave-12 Translucent Glassy Hydro Sphere + 2 Counter-Rotating Foamy Tidal Wave Skirts (Ref #3 Tile 5!)
	add_child(hydro_dome_rig)
	w12_hydro_dome_mat = _make_anime_vfx_mat(3,TEX_W12_WATER,Color(0.72,0.96,1.18),Color(0.04,0.48,0.95),Color(0.01,0.08,0.24),Vector2(0.55,-0.85),Vector2(2.2,1.4),0.15,0.76,2.1,0.72,0.58,0.62)
	w12_hydro_skirt_mat = _make_anime_vfx_mat(3,TEX_W12_WATER,Color(0.78,0.97,1.16),Color(0.06,0.56,0.98),Color(0.01,0.10,0.28),Vector2(-0.85,0.35),Vector2(3.0,1.0),0.18,0.82,1.7,0.82,0.48,0.66)
	hydro_dome_mat = w12_hydro_dome_mat
	var h_sph := SphereMesh.new()
	h_sph.radius = 2.15; h_sph.height = 4.30; h_sph.radial_segments = 28; h_sph.rings = 16
	var h_orb := MeshInstance3D.new()
	h_orb.mesh = h_sph; h_orb.position.y = 1.65; h_orb.material_override = w12_hydro_dome_mat
	h_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hydro_dome_rig.add_child(h_orb)
	var skirt_a := MeshInstance3D.new()
	skirt_a.mesh = _build_open_shell_cone(3.8,2.0,1.35,32,6,0.48)
	skirt_a.position.y = 0.06; skirt_a.material_override = w12_hydro_skirt_mat
	skirt_a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hydro_dome_rig.add_child(skirt_a)
	var skirt_b := MeshInstance3D.new()
	skirt_b.mesh = _build_open_shell_cone(4.6,2.6,0.75,32,5,0.55)
	skirt_b.position.y = 0.04; skirt_b.rotation.y = 1.2; skirt_b.material_override = w12_hydro_skirt_mat
	skirt_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hydro_dome_rig.add_child(skirt_b)
	hydro_dome_rig.hide()

	# 9. Wave-14 QA fix: Sleek Astral Star-Gem Constellation + Swirling Cosmic Energy Ring (zero placeholder cones!)
	add_child(nebula_web_rig)
	nebula_star_mat = StandardMaterial3D.new()
	nebula_star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nebula_star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	nebula_star_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	nebula_star_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	nebula_star_mat.albedo_color = Color(0.82,0.64,1.0,0.90)
	nebula_line_mat = nebula_star_mat.duplicate() as StandardMaterial3D
	nebula_line_mat.albedo_color = Color(0.62,0.38,1.0,0.48)
	var neb_ring_m := _make_anime_vfx_mat(4,TEX_W12_WATER,Color("d8a8ff") * 0.96,Color("6e28e8") * 0.88,Color("090218"),Vector2(0.32,-0.18),Vector2(2.6,1.2),0.12,0.78,1.5,0.62,0.36,0.52)
	neb_ring_m.set_shader_parameter("radial_fade",1.0)
	var neb_disc := MeshInstance3D.new()
	var nd_pm := PlaneMesh.new(); nd_pm.size = Vector2(7.6,7.6)
	neb_disc.mesh = nd_pm; neb_disc.position.y = 0.08; neb_disc.material_override = neb_ring_m
	neb_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nebula_web_rig.add_child(neb_disc)
	var neb_shell := MeshInstance3D.new()
	neb_shell.mesh = _build_open_shell_cone(3.6,2.1,2.6,28,4,0.32)
	neb_shell.position.y = 0.12; neb_shell.material_override = neb_ring_m
	neb_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nebula_web_rig.add_child(neb_shell)
	var star_pts:Array[Vector3] = [
		Vector3(-2.6,1.4,-1.2),Vector3(-1.4,2.8,-0.6),Vector3(0.0,3.4,0.2),Vector3(1.5,2.7,-0.5),Vector3(2.8,1.5,-1.0),
		Vector3(-2.1,0.9,1.4),Vector3(-0.7,1.9,1.6),Vector3(0.8,2.1,1.5),Vector3(2.2,1.1,1.3),
		Vector3(-1.2,3.9,-1.8),Vector3(1.1,4.1,-1.6),Vector3(0.0,1.2,-2.2)
	]
	var s_m := SphereMesh.new()
	s_m.radius = 0.12; s_m.height = 0.24; s_m.radial_segments = 6; s_m.rings = 3
	for pt in star_pts:
		var sm := MeshInstance3D.new()
		sm.mesh = s_m; sm.position = pt; sm.material_override = nebula_star_mat
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nebula_web_rig.add_child(sm)
	var pairs := [[0,1],[1,2],[2,3],[3,4],[5,6],[6,7],[7,8],[1,6],[2,7],[3,8],[1,9],[9,2],[2,10],[10,3],[0,11],[11,4]]
	var ray_m := BoxMesh.new()
	ray_m.size = Vector3(0.020,0.020,1.0)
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

	# 10. Wave-12 Clean Astral-Chain Blade-Lock Glint (zero blocking starburst planks across Hero & Boss faces!)
	add_child(clash_starburst_rig)
	clash_spark_mat = StandardMaterial3D.new()
	clash_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	clash_spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clash_spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	clash_spark_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	clash_spark_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	clash_spark_mat.albedo_color = Color(1.0,0.86,0.48,0.92)
	clash_violet_mat = clash_spark_mat.duplicate() as StandardMaterial3D
	clash_violet_mat.albedo_color = Color(0.84,0.36,1.0,0.68)
	var flare_a := PrismMesh.new(); flare_a.size = Vector3(0.022,0.92,0.018)
	var flare_b := PrismMesh.new(); flare_b.size = Vector3(0.016,0.62,0.014)
	var fl0 := MeshInstance3D.new()
	fl0.mesh = flare_a; fl0.rotation.z = PI * 0.25; fl0.material_override = clash_spark_mat
	fl0.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clash_starburst_rig.add_child(fl0)
	var fl1 := MeshInstance3D.new()
	fl1.mesh = flare_b; fl1.rotation.z = -PI * 0.25; fl1.material_override = clash_spark_mat
	fl1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clash_starburst_rig.add_child(fl1)
	w12_clash_halo_mat = _make_anime_vfx_mat(4,TEX_W12_SLASH,Color("fff4cc") * 1.6,Color("b448ff") * 1.32,Color("160422"),Vector2(-1.2,0.0),Vector2.ONE,0.08,0.86,1.4,0.22,0.45,0.88)
	var halo_m := MeshInstance3D.new()
	halo_m.mesh = _build_curved_slash_shell(0.68,0.14,TAU * 0.96,24)
	halo_m.rotation = Vector3(0.45,0.2,0.35)
	halo_m.material_override = w12_clash_halo_mat
	halo_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clash_starburst_rig.add_child(halo_m)
	clash_starburst_rig.hide()

	# 11. Wave-9B: Boss Victory Finisher — Curved Ink-Edge X-Slash + 36 Shards (zero white blowout!)
	add_child(victory_shatter_rig)
	victory_slash_mat = _w8_ink_mat(Color("f0b83a"),Color("fff6da"),Color("160804"),0.92,0.68)
	victory_slash_mat.set_shader_parameter("jag_amount",0.58)
	victory_shard_mat = _w8_ink_mat(Color("34c8f2"),Color("e8fbff"),Color("081426"),0.92,0.58)
	victory_shard_mat.set_shader_parameter("jag_amount",0.32)
	var cut_m := _build_crescent_ribbon_mesh(11.6,0.92,0.85,18)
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
	v_ring_m.inner_radius = 1.68
	v_ring_m.outer_radius = 1.88
	v_ring_m.rings = 36
	v_ring_m.ring_segments = 6
	victory_ring = MeshInstance3D.new()
	victory_ring.mesh = v_ring_m
	victory_ring.position = Vector3(0.0,0.22,0.0)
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
	_set_ink_mat(victory_slash_mat,elem_col.lerp(Color("f0b83a"),0.55),Color("fff4d4"),1.0,Color("120410"))
	_set_ink_mat(victory_shard_mat,elem_col,Color("e8fbff"),1.0,Color("081020"))
	victory_shatter_rig.show()
	spawn_dust_ring(Vector3(boss_pos.x,0.0,boss_pos.z),Color("fff4c2"),elem_col,Color("0e1424"),10.5,0.85)
	spawn_slash_cross(Vector3(boss_pos.x,0.0,boss_pos.z),Color("fff8dc"),elem_col,Color("1a0a24"),3,6.4,0.38)
	flash_light.position = boss_pos + Vector3.UP * 2.2
	flash_light.light_color = Color("fff0b8").lerp(elem_col,0.45)
	flash_energy = 3.2
	flash_age = 0.0
	flash_max = 0.55
	flash_light.show()

func spawn_fire_plume(pos:Vector3,core:Color,mid:Color,smoke:Color,count:=3,size_to:=5.2,dur:=0.78):
	if reduced: return
	for k in count:
		var s:Dictionary = fire_plumes[fire_cursor]
		fire_cursor = (fire_cursor+1)%fire_plumes.size()
		var ang := float(k) * 2.1
		var off := Vector3.ZERO if k==0 else Vector3(cos(ang)*1.05,0.08*float(k),sin(ang)*1.05)
		s.age = -0.05*float(k)
		s.max = dur*(0.88+0.18*float(k%2))
		s.from = maxf(0.85,size_to*0.26)
		s.to = maxf(1.4,size_to*0.52*(1.05-0.12*float(k)))
		s.rise = 0.75+0.42*float(k)
		s.base_y = pos.y+0.06+0.12*float(k)
		var n:MeshInstance3D = s.node
		n.position = Vector3(pos.x+off.x,float(s.base_y),pos.z+off.z)
		n.rotation.y = randf()*TAU
		n.scale = Vector3(float(s.from),float(s.from)*1.45,float(s.from))
		s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.22)
		s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.04)
		s.mat.set_shader_parameter("dark_col",Vector3(smoke.r,smoke.g,smoke.b))
		s.mat.set_shader_parameter("opacity",0.82)
		s.mat.set_shader_parameter("progress",0.02)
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
		n.position = Vector3(pos.x+off.x,pos.y+0.08,pos.z+off.z)
		n.rotation = Vector3(randf_range(-0.14,0.14),ang,randf_range(-0.16,0.16))
		n.scale = Vector3(maxf(1.4,height*0.15),height,maxf(1.4,height*0.15))
		s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.68)
		s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.34)
		s.mat.set_shader_parameter("dark_col",Vector3(0.03,0.05,0.16))
		s.mat.set_shader_parameter("opacity",0.95)
		s.mat.set_shader_parameter("progress",0.02)
		n.show()

func spawn_slash_cross(pos:Vector3,core:Color,mid:Color,ink_c:Color,count:=3,size_v:=5.2,dur:=0.32):
	if reduced: return
	for k in count:
		var s:Dictionary = slash_arcs[slash_cursor]
		slash_cursor = (slash_cursor+1)%slash_arcs.size()
		s.age = -0.045*float(k)
		s.max = dur
		s.size = size_v*0.42*(0.92+0.18*float(k%2))
		s.spin0 = randf()*TAU
		s.spin_spd = (5.2 if k%2==0 else -5.2)
		var n:MeshInstance3D = s.node
		n.position = pos+Vector3(randf_range(-0.35,0.35),1.15+0.22*float(k%3),randf_range(-0.35,0.35))
		var tilt_x:float = [0.46,-0.52,0.12,0.92,-0.88][k%5]
		var tilt_z:float = [0.38,-0.44,-0.22,0.58,-0.62][k%5]
		n.rotation = Vector3(tilt_x,float(k)*1.15+randf_range(-0.3,0.3),tilt_z)
		n.scale = Vector3.ONE*(float(s.size)*0.72)
		s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.62)
		s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.30)
		s.mat.set_shader_parameter("dark_col",Vector3(ink_c.r,ink_c.g,ink_c.b))
		s.mat.set_shader_parameter("opacity",0.94)
		s.mat.set_shader_parameter("progress",0.02)
		s.mat.set_shader_parameter("sweep_head",0.35)
		n.show()

func spawn_frost_mist(pos:Vector3,count:=3,size_to:=6.4,dur:=1.02):
	if reduced: return
	for k in count:
		var s:Dictionary = frost_plumes[frost_cursor]
		frost_cursor = (frost_cursor + 1) % frost_plumes.size()
		var ang := TAU * float(k) / float(maxi(1,count))
		var off := Vector3.ZERO if k == 0 else Vector3(cos(ang) * 0.95,0.0,sin(ang) * 0.95)
		s.age = -0.04 * float(k)
		s.max = dur * (0.90 + 0.14 * float(k % 2))
		s.from = maxf(0.85,size_to * 0.24)
		s.to = maxf(1.8,size_to * 0.56 * (1.06 - 0.10 * float(k)))
		s.rise = 0.24 + 0.16 * float(k % 2)
		s.base_y = pos.y + 0.06 + 0.06 * float(k)
		var n:MeshInstance3D = s.node
		n.position = Vector3(pos.x + off.x,float(s.base_y),pos.z + off.z)
		n.rotation.y = randf() * TAU
		n.scale = Vector3(float(s.from),0.75 + 0.25 * float(k % 2),float(s.from))
		s.mat.set_shader_parameter("core_col",Vector3(1.18,1.45,1.65))
		s.mat.set_shader_parameter("mid_col",Vector3(0.28,0.82,1.22))
		s.mat.set_shader_parameter("dark_col",Vector3(0.05,0.16,0.32))
		s.mat.set_shader_parameter("opacity",0.74)
		s.mat.set_shader_parameter("progress",0.02)
		n.show()

func spawn_combat_sparks(pos:Vector3,dir:=Vector3.UP,col:=Color("ffd468")):
	if reduced or w11_gpu_sparks == null: return
	w11_gpu_sparks.position = pos
	var pm := w11_gpu_sparks.process_material as ParticleProcessMaterial
	if pm:
		pm.direction = dir.normalized() if dir.length_squared() > 0.01 else Vector3.UP
	var sm := w11_gpu_sparks.draw_pass_1.surface_get_material(0) as StandardMaterial3D
	if sm:
		sm.albedo_color = col.lightened(0.35)
		sm.emission = col
	w11_gpu_sparks.show()
	w11_gpu_sparks.restart()
	w11_gpu_sparks.emitting = true

func spawn_distortion(pos:Vector3,rim:Color,from_s:=0.8,to_s:=7.8,dur:=0.42,str_v:=0.036,mode_i:=0):
	if reduced: return
	var s:Dictionary = distorts[distort_cursor]
	distort_cursor = (distort_cursor+1)%distorts.size()
	s.age = 0.0
	s.max = dur
	s.from = from_s
	s.to = to_s*LENS_SCALE
	s.str = str_v*0.5
	var n:MeshInstance3D = s.node
	n.position = Vector3(pos.x,pos.y+1.1,pos.z)
	n.scale = Vector3.ONE*from_s
	s.mat.set_shader_parameter("rim_tint",Vector3(rim.r,rim.g,rim.b))
	s.mat.set_shader_parameter("strength",str_v*0.5)
	s.mat.set_shader_parameter("fade",1.0)
	s.mat.set_shader_parameter("mode",mode_i)
	n.show()

func spawn_dust_ring(pos:Vector3,core:Color,mid:Color,smoke:Color,to_s:=9.2,dur:=0.62):
	if reduced: return
	var s:Dictionary = dust_rings[dust_cursor]
	dust_cursor = (dust_cursor+1)%dust_rings.size()
	s.age = 0.0
	s.max = dur
	s.from = to_s*0.22*RING_SCALE
	s.to = to_s*RING_SCALE
	var n:MeshInstance3D = s.node
	n.position = Vector3(pos.x,0.09,pos.z)
	n.rotation.y = randf()*TAU
	n.scale = Vector3.ONE*float(s.from)
	s.mat.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*0.90)
	s.mat.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*0.94)
	var sm_d := smoke.darkened(0.22)
	s.mat.set_shader_parameter("smoke_col",Vector3(sm_d.r,sm_d.g,sm_d.b))
	s.mat.set_shader_parameter("opacity",0.50)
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
	var om:ShaderMaterial = s.outer
	var cm:ShaderMaterial = s.core
	om.set_shader_parameter("mid_col",Vector3(col.r,col.g,col.b) * 0.90)
	om.set_shader_parameter("core_col",Vector3(minf(1.08,col.r + 0.24),minf(1.08,col.g + 0.24),minf(1.08,col.b + 0.24)))
	om.set_shader_parameter("progress",0.04)
	cm.set_shader_parameter("mid_col",Vector3(col.r,col.g,col.b) * 0.98)
	cm.set_shader_parameter("core_col",Vector3(1.12,1.06,0.92))
	cm.set_shader_parameter("progress",0.04)
	n.show()

func spawn_hydro_dome(pos:Vector3,scale_v:=1.15,dur:=0.96):
	if reduced: return
	hydro_dome_age = 0.0
	hydro_dome_max = dur
	hydro_dome_rig.position = Vector3(pos.x,0.0,pos.z)
	hydro_dome_rig.scale = Vector3.ONE * (scale_v * 0.45)
	if w12_hydro_dome_mat: w12_hydro_dome_mat.set_shader_parameter("progress",0.04)
	if w12_hydro_skirt_mat: w12_hydro_skirt_mat.set_shader_parameter("progress",0.04)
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

	# 6. Dynamic Elemental Impact Bounce Light (max 2 shadowless OmniLight3D)
	flash_light.omni_range = 10.5
	flash_light.omni_attenuation = 1.6
	flash_light.shadow_enabled = false
	add_child(flash_light)
	flash_light.hide()
	hero_elem_light.omni_range = 7.2
	hero_elem_light.omni_attenuation = 1.6
	hero_elem_light.shadow_enabled = false
	add_child(hero_elem_light)
	hero_elem_light.hide()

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
	hero_elem_age = -1.0
	hero_elem_light.hide()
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
	for frp in frost_plumes:
		frp.age = -1.0
		frp.node.hide()
	for gp in [w11_gpu_embers,w11_gpu_frost,w11_gpu_sparks,w11_gpu_plasma]:
		if gp:
			gp.emitting = false
			gp.hide()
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
	w8_omni_age = -1.0; w8_omni_rig.hide()
	w8_tether_age = -1.0; w8_tether_rig.hide()
	w8_shock_age = -1.0; w8_shock_ring_rig.hide()
	w10_ice_age = -1.0; w10_ice_cluster_rig.hide()
	w10_fire_age = -1.0; w10_fire_vortex_rig.hide()
	w10_arcs_age = -1.0; w10_ground_arcs_rig.hide()
	w10_arcs_step_acc = 0.0
	_w12_last_charge_sk = -1
	w12_weapon_charge_rig.hide()
	for tr in w12_travel_pool:
		tr.age = -1.0
		(tr.node as Node3D).hide()

func _w8_ink_mat(mid_col:Color,core_col:Color,ink_col:=Color("0b0416"),alpha:=0.92,rim:=0.58) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = INK_VFX_SHADER
	sm.set_shader_parameter("mid_color",mid_col)
	sm.set_shader_parameter("core_color",core_col)
	sm.set_shader_parameter("ink_color",ink_col)
	sm.set_shader_parameter("alpha_val",alpha)
	sm.set_shader_parameter("rim_ink",rim)
	sm.set_shader_parameter("energy_boost",1.24)
	sm.set_shader_parameter("fade",1.0)
	return sm

func _set_ink_mat(mat:ShaderMaterial,mid_col:Color,core_col:Color,fade_v:=1.0,ink_col:=Color("0b0416")):
	if mat == null: return
	mat.set_shader_parameter("mid_color",mid_col)
	mat.set_shader_parameter("core_color",core_col)
	mat.set_shader_parameter("ink_color",ink_col)
	mat.set_shader_parameter("fade",clampf(fade_v,0.0,1.0))

static func _build_crescent_ribbon_mesh(span_len:float,max_width:float,arc_depth:float,segs:=16) -> ArrayMesh:
	# Wave-9B: Tapered, bowed 3D anime crescent blade ribbon (sharp razor tips, volumetric bow!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		var t0 := u0 * 2.0 - 1.0
		var t1 := u1 * 2.0 - 1.0
		var w0 := max_width * pow(maxf(0.0,1.0 - t0 * t0),0.65)
		var w1 := max_width * pow(maxf(0.0,1.0 - t1 * t1),0.65)
		var x0 := t0 * span_len * 0.5
		var x1 := t1 * span_len * 0.5
		var z0 := -arc_depth * (1.0 - t0 * t0)
		var z1 := -arc_depth * (1.0 - t1 * t1)
		var p00 := Vector3(x0,-w0 * 0.5,z0)
		var p01 := Vector3(x0, w0 * 0.5,z0 + w0 * 0.18)
		var p10 := Vector3(x1,-w1 * 0.5,z1)
		var p11 := Vector3(x1, w1 * 0.5,z1 + w1 * 0.18)
		var n0 := Vector3(0.0,0.0,1.0)
		st.set_normal(n0); st.set_uv(Vector2(u0,0.0)); st.add_vertex(p00)
		st.set_normal(n0); st.set_uv(Vector2(u1,0.0)); st.add_vertex(p10)
		st.set_normal(n0); st.set_uv(Vector2(u1,1.0)); st.add_vertex(p11)
		st.set_normal(n0); st.set_uv(Vector2(u0,0.0)); st.add_vertex(p00)
		st.set_normal(n0); st.set_uv(Vector2(u1,1.0)); st.add_vertex(p11)
		st.set_normal(n0); st.set_uv(Vector2(u0,1.0)); st.add_vertex(p01)
	return st.commit()

static func _build_zigzag_bolt_mesh(length_z:float,jitter:float,width:float,seed_i:int) -> ArrayMesh:
	# Wave-9B: Jagged 6-segment branching lightning ribbon replacing straight BoxMesh sticks!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts:Array[Vector3] = []
	var segs := 6
	for i in segs + 1:
		var u := float(i) / float(segs)
		var jx := 0.0 if (i == 0 or i == segs) else sin(float(i * 7 + seed_i * 13) * 1.7) * jitter
		var jy := 0.0 if (i == 0 or i == segs) else cos(float(i * 5 + seed_i * 11) * 2.1) * jitter * 0.48
		pts.append(Vector3(jx,jy,u * length_z))
	for i in segs:
		var a:Vector3 = pts[i]
		var b:Vector3 = pts[i + 1]
		var w0 := width * (1.0 - float(i) / float(segs) * 0.62)
		var w1 := width * (1.0 - float(i + 1) / float(segs) * 0.62)
		var n := Vector3(0.0,1.0,0.0)
		st.set_normal(n); st.set_uv(Vector2(float(i)/segs,0.0)); st.add_vertex(a + Vector3(-w0,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i+1)/segs,0.0)); st.add_vertex(b + Vector3(-w1,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i+1)/segs,1.0)); st.add_vertex(b + Vector3(w1,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i)/segs,0.0)); st.add_vertex(a + Vector3(-w0,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i+1)/segs,1.0)); st.add_vertex(b + Vector3(w1,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i)/segs,1.0)); st.add_vertex(a + Vector3(w0,0,0))
	return st.commit()

static func _build_helix_ribbon_mesh(turns:float,height:float,r_bot:float,r_top:float,width:float,segs:=32) -> ArrayMesh:
	# Wave-10C: 3D tapered helical ribbon mesh for swirling heat-fire vortexes!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		var a0 := u0 * TAU * turns
		var a1 := u1 * TAU * turns
		var r0 := lerpf(r_bot,r_top,pow(u0,0.85))
		var r1 := lerpf(r_bot,r_top,pow(u1,0.85))
		var w0 := width * sin(u0 * PI * 0.92 + 0.14)
		var w1 := width * sin(u1 * PI * 0.92 + 0.14)
		var c0 := Vector3(cos(a0) * r0,u0 * height,sin(a0) * r0)
		var c1 := Vector3(cos(a1) * r1,u1 * height,sin(a1) * r1)
		var rad0 := Vector3(cos(a0),0.15,sin(a0)).normalized()
		var rad1 := Vector3(cos(a1),0.15,sin(a1)).normalized()
		var p00 := c0 - Vector3.UP * (w0 * 0.5) - rad0 * (w0 * 0.22)
		var p01 := c0 + Vector3.UP * (w0 * 0.5) + rad0 * (w0 * 0.22)
		var p10 := c1 - Vector3.UP * (w1 * 0.5) - rad1 * (w1 * 0.22)
		var p11 := c1 + Vector3.UP * (w1 * 0.5) + rad1 * (w1 * 0.22)
		st.set_normal(rad0); st.set_uv(Vector2(u0,0.0)); st.add_vertex(p00)
		st.set_normal(rad1); st.set_uv(Vector2(u1,0.0)); st.add_vertex(p10)
		st.set_normal(rad1); st.set_uv(Vector2(u1,1.0)); st.add_vertex(p11)
		st.set_normal(rad0); st.set_uv(Vector2(u0,0.0)); st.add_vertex(p00)
		st.set_normal(rad1); st.set_uv(Vector2(u1,1.0)); st.add_vertex(p11)
		st.set_normal(rad0); st.set_uv(Vector2(u0,1.0)); st.add_vertex(p01)
	return st.commit()

static func _build_ground_arc_mesh(length_z:float,segs:int,seed_i:int,elev_end:=0.08) -> ArrayMesh:
	# Wave-10C: Jagged multi-segment lightning arc crawling along the arena floor (or shooting skyward!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts:Array[Vector3] = []
	for i in segs + 1:
		var u := float(i) / float(segs)
		var jx := 0.0 if i == 0 else sin(float(i * 11 + seed_i * 7) * 1.93) * (0.48 + 0.36 * u)
		var jy := 0.08 if i == 0 else lerpf(0.14,elev_end,u) + absf(cos(float(i * 9 + seed_i * 13) * 1.71)) * 0.44 * (1.0 - 0.35 * u)
		pts.append(Vector3(jx,jy,u * length_z))
	for i in segs:
		var a:Vector3 = pts[i]
		var b:Vector3 = pts[i + 1]
		# Wave-11C: Razor-thin crackling lightning bolts (38% tip taper instead of thick ribbons!)
		var w0 := 0.078 * (1.0 - float(i) / float(segs) * 0.62)
		var w1 := 0.078 * (1.0 - float(i + 1) / float(segs) * 0.62)
		var n := Vector3.UP
		st.set_normal(n); st.set_uv(Vector2(float(i)/segs,0.0)); st.add_vertex(a + Vector3(-w0,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i+1)/segs,0.0)); st.add_vertex(b + Vector3(-w1,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i+1)/segs,1.0)); st.add_vertex(b + Vector3(w1,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i)/segs,0.0)); st.add_vertex(a + Vector3(-w0,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i+1)/segs,1.0)); st.add_vertex(b + Vector3(w1,0,0))
		st.set_normal(n); st.set_uv(Vector2(float(i)/segs,1.0)); st.add_vertex(a + Vector3(w0,0,0))
	return st.commit()

func _w7_mat(col:Color,alpha:=0.92,add_blend:=true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add_blend else BaseMaterial3D.BLEND_MODE_MIX
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(col.r,col.g,col.b,alpha)
	return m

func build_wave7_archetypes():
	# 1. TRAVELING 6.2m CRESCENT BLADE WAVE (Ink-Edge Cel-Shader, zero white-out!)
	add_child(w7_wave_rig)
	w7_wave_mat = _w8_ink_mat(Color("34d6ff"),Color("ecfbff"),Color("081428"),0.92,0.62)
	w7_wave_core = _w8_ink_mat(Color("a8f6ff"),Color("ffffff"),Color("102844"),0.96,0.44)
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
	w7_spires_mat = _w7_mat(Color("221a20"),0.98,false)
	w7_spires_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	w7_spires_mat.roughness = 0.44
	w7_spires_rim = _w8_ink_mat(Color("ff5a18"),Color("ffd868"),Color("140608"),0.90,0.58)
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
	w7_skyblade_mat = _w8_ink_mat(Color("f4b838"),Color("fff6d2"),Color("1a1004"),0.93,0.64)
	w7_skyblade_edge = _w8_ink_mat(Color("ffe894"),Color("ffffff"),Color("221406"),0.95,0.48)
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
	var r_tor := TorusMesh.new(); r_tor.inner_radius = 1.6; r_tor.outer_radius = 1.92; r_tor.rings = 24; r_tor.ring_segments = 6
	w7_skyblade_ring = MeshInstance3D.new(); w7_skyblade_ring.mesh = r_tor; w7_skyblade_ring.position.y = 0.16; w7_skyblade_ring.material_override = w7_skyblade_mat
	w7_skyblade_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_skyblade_rig.add_child(w7_skyblade_ring)
	w7_skyblade_rig.hide()

	# 4. ARTICULATED 12-SEGMENT 3D ELEMENTAL SPIRIT DRAGON MISSILE
	add_child(w7_dragon_rig)
	w7_dragon_mat = _w8_ink_mat(Color("28d6cc"),Color("e4fff8"),Color("081a24"),0.92,0.58)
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
	w7_shatter_mat = _w8_ink_mat(Color("dc2478"),Color("ffe6f4"),Color("120218"),0.95,0.62)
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
	w7_funnel_mat = _w8_ink_mat(Color("ee5218"),Color("ffe29c"),Color("16080c"),0.78,0.60)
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
	w7_barrage_mat = _w8_ink_mat(Color("e8bc40"),Color("fff8da"),Color("1a1006"),0.94,0.58)
	var ln_mesh := CylinderMesh.new(); ln_mesh.top_radius = 0.03; ln_mesh.bottom_radius = 0.16; ln_mesh.height = 3.2; ln_mesh.radial_segments = 6
	for i in 8:
		var lm := MeshInstance3D.new()
		lm.mesh = ln_mesh
		lm.material_override = w7_barrage_mat
		lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w7_barrage_rig.add_child(lm)
		w7_barrage_lances.append({"node":lm,"start":Vector3.ZERO,"end":Vector3.ZERO,"delay":float(i) * 0.045})
	w7_barrage_rig.hide()

	# 8. EXPANDING DOMAIN SHELL (Crisp low-opacity ink shell — never blinds the arena!)
	add_child(w7_domain_rig)
	w7_domain_mat = _w8_ink_mat(Color("d82448"),Color("ffd6e0"),Color("140410"),0.42,0.74)
	var dom_sp := SphereMesh.new(); dom_sp.radius = 1.0; dom_sp.height = 2.0; dom_sp.radial_segments = 24; dom_sp.rings = 12
	var dom_m := MeshInstance3D.new(); dom_m.mesh = dom_sp; dom_m.material_override = w7_domain_mat
	dom_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_domain_rig.add_child(dom_m)
	var dom_tor := TorusMesh.new(); dom_tor.inner_radius = 1.18; dom_tor.outer_radius = 1.28; dom_tor.rings = 32; dom_tor.ring_segments = 6
	w7_domain_ring = MeshInstance3D.new(); w7_domain_ring.mesh = dom_tor; w7_domain_ring.material_override = w7_domain_mat
	w7_domain_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w7_domain_rig.add_child(w7_domain_ring)
	w7_domain_rig.hide()

	# 9. WAVE-8A-2 / 9B: OMNI-CUT 7-ANGLE CURVED TAPERED BLADE RIBBONS (zero blocky boxes!)
	add_child(w8_omni_rig)
	w8_omni_mat = _w8_ink_mat(Color("e62850"),Color("fff4de"),Color("14020a"),0.96,0.66)
	w8_omni_mat.set_shader_parameter("jag_amount",0.56)
	var oc_mesh := _build_crescent_ribbon_mesh(8.4,0.72,1.15,16)
	for i in 7:
		var om := MeshInstance3D.new()
		om.mesh = oc_mesh
		om.position = Vector3(sin(float(i) * 1.45) * 0.45,1.25 + cos(float(i) * 2.1) * 0.65,cos(float(i) * 1.2) * 0.35)
		om.rotation = Vector3(float(i) * 0.58 - 0.8,float(i) * 0.92,sin(float(i) * 1.8) * 1.1)
		om.material_override = w8_omni_mat
		om.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w8_omni_rig.add_child(om)
		w8_omni_cuts.append({"node":om,"delay":float(i) * 0.052,"base_rot":om.rotation})
	w8_omni_rig.hide()

	# 10. WAVE-8A-2: TETHER STRING WEB (8 taut converging razor strings for String Tempest & Thunder Cage)
	add_child(w8_tether_rig)
	w8_tether_mat = _w8_ink_mat(Color("ff2862"),Color("ffe278"),Color("18020c"),0.94,0.58)
	w8_tether_mat.set_shader_parameter("jag_amount",0.28)
	var tl_mesh := CylinderMesh.new(); tl_mesh.top_radius = 0.022; tl_mesh.bottom_radius = 0.022; tl_mesh.height = 1.0; tl_mesh.radial_segments = 6
	for i in 8:
		var tm := MeshInstance3D.new()
		tm.mesh = tl_mesh
		tm.material_override = w8_tether_mat
		tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w8_tether_rig.add_child(tm)
		var ang_t := float(i) * TAU / 8.0
		var anchor := Vector3(cos(ang_t) * 8.2,1.6 + fmod(float(i) * 1.35,4.2),sin(ang_t) * 8.2)
		w8_tether_lines.append({"node":tm,"anchor":anchor})
	w8_tether_rig.hide()

	# 11. WAVE-8A-2 / 9B: LOW JAGGED GROUND SHOCK RINGS + 8 REAL ZIG-ZAG LIGHTNING BOLTS (never plain toruses/bars!)
	add_child(w8_shock_ring_rig)
	w8_shock_mat = _w8_ink_mat(Color("d81634"),Color("ffd068"),Color("0b0106"),0.90,0.72)
	w8_shock_mat.set_shader_parameter("jag_amount",0.68)
	w8_shock_mat.set_shader_parameter("edge_noise",22.0)
	w8_shock_bolt_mat = _w8_ink_mat(Color("ff1e42"),Color("fff0f2"),Color("0a0004"),0.96,0.62)
	w8_shock_bolt_mat.set_shader_parameter("jag_amount",0.48)
	for ri in 2:
		var sr_m := TorusMesh.new()
		sr_m.inner_radius = 0.88 if ri == 0 else 0.70
		sr_m.outer_radius = 1.08 if ri == 0 else 0.86
		sr_m.rings = 36; sr_m.ring_segments = 6
		var sr_n := MeshInstance3D.new()
		sr_n.mesh = sr_m
		sr_n.position.y = 0.14 + float(ri) * 0.22
		sr_n.material_override = w8_shock_mat
		sr_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w8_shock_ring_rig.add_child(sr_n)
		w8_shock_rings.append(sr_n)
	for bi in 8:
		var bn := MeshInstance3D.new()
		bn.mesh = _build_zigzag_bolt_mesh(3.8,0.42,0.16,bi + 1)
		var ba := float(bi) * TAU / 8.0
		bn.position = Vector3(sin(ba) * 2.2,0.28 + float(bi % 2) * 0.35,cos(ba) * 2.2)
		bn.rotation = Vector3(0.10 if bi % 2 == 0 else -0.08,ba,0.0)
		bn.material_override = w8_shock_bolt_mat
		bn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w8_shock_ring_rig.add_child(bn)
		w8_shock_bolts.append(bn)
	w8_shock_ring_rig.hide()

	# 12. WAVE-12 Asymmetric Faceted Glacial Crystal Outcrops + Low Frost Ground Sheet
	add_child(w10_ice_cluster_rig)
	w10_ice_spires.clear()
	var w10_ice_mat := ShaderMaterial.new()
	w10_ice_mat.shader = ICE_CRYSTAL_SHADER
	var w10_blade_m := _build_faceted_crystal_blade(0.42,0.32,1.0)
	var w10_sheet_m := PlaneMesh.new(); w10_sheet_m.size = Vector2(7.6,7.6)
	var w10_sheet_n := MeshInstance3D.new()
	w10_sheet_n.mesh = w10_sheet_m; w10_sheet_n.position.y = 0.055; w10_sheet_n.material_override = w12_ice_ground_mat
	w10_sheet_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w10_ice_cluster_rig.add_child(w10_sheet_n)
	var clusters_cfg := [
		[-0.95,0.25,0.42,6,0.0],   # Cluster A: sweeping left crystal shelf
		[1.15,-0.55,-0.52,6,0.08]  # Cluster B: jagged right counter-thrust
	]
	for cl in clusters_cfg:
		var cx:float = float(cl[0]); var cz:float = float(cl[1]); var base_tilt:float = float(cl[2])
		var cnt:int = int(cl[3]); var d_base:float = float(cl[4])
		for k in cnt:
			var ang := float(k) * (TAU / float(cnt)) + base_tilt
			var rr := 0.35 + float(k % 3) * 0.72
			var h_sp := 1.25 + float((k * 3) % 4) * 0.58 + (0.55 if k == 0 else 0.0)
			var piv := Node3D.new()
			piv.position = Vector3(cx + cos(ang) * rr,0.0,cz + sin(ang) * rr)
			piv.rotation = Vector3(sin(ang) * 0.42 + base_tilt * 0.45,ang,-cos(ang) * 0.42)
			var sp := MeshInstance3D.new()
			sp.mesh = w10_blade_m
			sp.scale = Vector3(0.75 + 0.35 * float(k % 2),h_sp,0.72 + 0.28 * float((k + 1) % 2))
			sp.material_override = w10_ice_mat
			sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			piv.add_child(sp)
			w10_ice_cluster_rig.add_child(piv)
			w10_ice_spires.append({"node":piv,"delay":d_base + float(k % 3) * 0.025,"h":h_sp})
	w10_ice_cluster_rig.hide()

	# 13. WAVE-12 3 Nested Counter-Rotating Tapered Flame Tornado Shells (sleek crimson-orange-gold, ZERO vase/whiteout!)
	add_child(w10_fire_vortex_rig)
	w10_fire_helices.clear()
	w12_fire_shells.clear()
	var shell_cfgs := [
		[1.15,0.32,5.8,0.08,Vector2(0.75,-2.6),Color(1.38,0.86,0.22),Color(1.02,0.22,0.03),0.78,5.6],  # inner blazing spire
		[2.05,1.05,4.8,0.12,Vector2(-0.58,-2.0),Color(1.18,0.62,0.12),Color(0.86,0.12,0.02),0.74,-4.2], # mid roaring tornado cone
		[2.95,1.95,1.85,0.08,Vector2(0.92,-1.5),Color(0.98,0.42,0.08),Color(0.68,0.08,0.02),0.66,3.1]   # outer low flame skirt
	]
	for si in shell_cfgs.size():
		var sc_c:Array = shell_cfgs[si]
		var smat := _make_anime_vfx_mat(0,TEX_W12_FLAME,sc_c[5],sc_c[6],Color(0.05,0.01,0.02),sc_c[4],Vector2(2.6 if si == 2 else 2.2,1.35),0.18,0.88,1.5,0.78,0.32,float(sc_c[7]))
		var hm := MeshInstance3D.new()
		hm.mesh = _build_open_shell_cone(float(sc_c[0]),float(sc_c[1]),float(sc_c[2]),28,7,float(sc_c[3]))
		hm.position.y = 0.05
		hm.material_override = smat
		hm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w10_fire_vortex_rig.add_child(hm)
		w10_fire_helices.append(hm)
		w12_fire_shells.append({"node":hm,"mat":smat,"spin":float(sc_c[8])})
	w10_fire_vortex_rig.hide()

	# 14. WAVE-12 Crawling Ground Lightning Arcs + 3 Curved Boss-Wrapping Aerial Plasma Arcs (Ref #3d / #6 Wukong!)
	add_child(w10_ground_arcs_rig)
	w10_ground_arcs.clear()
	w10_arcs_mat = _w8_ink_mat(Color("4caeff"),Color("f2fbff"),Color("060818"),0.96,0.68)
	w10_arcs_mat.set_shader_parameter("jag_amount",0.54)
	w10_arcs_mat.set_shader_parameter("edge_noise",24.0)
	for ai in 8:
		var an := MeshInstance3D.new()
		an.mesh = _build_ground_arc_mesh(6.4,7,ai + 1,0.14)
		var base_y_a := TAU * float(ai) / 8.0
		an.rotation = Vector3(0.0,base_y_a,0.0)
		an.material_override = w10_arcs_mat
		an.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w10_ground_arcs_rig.add_child(an)
		w10_ground_arcs.append({"node":an,"base_y":base_y_a,"pitch":0.0,"sky":false})
	w12_wrap_arcs_mat = _make_anime_vfx_mat(2,TEX_W12_LIGHTNING,Color("eef8ff") * 1.38,Color("4ca8ff") * 1.18,Color("060c26"),Vector2(2.1,-1.8),Vector2(1.4,1.0),0.12,0.70,1.2,0.45,0.45,0.92)
	var wrap_m := _build_curved_slash_shell(1.75,0.72,PI * 1.48,20)
	for wi in 3:
		var wn := MeshInstance3D.new()
		wn.mesh = wrap_m
		wn.position = Vector3(0.0,1.15 + float(wi) * 0.72,0.0)
		wn.rotation = Vector3(0.55 - float(wi) * 0.42,float(wi) * 2.1,0.38 if wi % 2 == 0 else -0.46)
		wn.material_override = w12_wrap_arcs_mat
		wn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w10_ground_arcs_rig.add_child(wn)
		w10_ground_arcs.append({"node":wn,"base_y":float(wi) * 2.1,"pitch":wn.rotation.x,"sky":true,"wrap":true})
	w10_ground_arcs_rig.hide()

	# 15. WAVE-11C / 12 Pooled Combat GPUParticles3D Rigs (Velocity-Stretched Embers, Frost Shards, 64 Astral-Chain Sparks, Plasma)
	w11_gpu_embers = _build_gpu_burst(64,0.96,Vector3(0.0,4.8,0.0),3.8,7.8,0.78,Color("ff7818"),Color("fff0a8"),0.022,0.22,true)
	w11_gpu_frost = _build_gpu_burst(56,0.96,Vector3(0.0,-8.5,0.0),4.2,9.2,1.25,Color("7ee8ff"),Color("eafcff"),0.085,0.20,false)
	w11_gpu_sparks = _build_gpu_burst(64,0.46,Vector3(0.0,-13.5,0.0),9.0,18.5,1.45,Color("ff6a10"),Color("ffbc48"),0.012,0.34,true)
	w11_gpu_plasma = _build_gpu_burst(48,0.52,Vector3(0.0,1.6,0.0),5.6,13.6,1.55,Color("5eaaff"),Color("f8fdff"),0.022,0.26,true)

func _build_gpu_burst(amt:int,life:float,grav:Vector3,vmin:float,vmax:float,spread_rad:float,col_mid:Color,col_core:Color,rad_w:float,len_h:float,align_vel:bool) -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.amount = amt
	gp.lifetime = life
	gp.one_shot = true
	gp.explosiveness = 0.88
	gp.emitting = false
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gp.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	gp.visibility_aabb = AABB(Vector3(-14,-4,-14),Vector3(28,18,28))
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = rad_to_deg(spread_rad)
	pm.initial_velocity_min = vmin
	pm.initial_velocity_max = vmax
	pm.gravity = grav
	pm.damping_min = 1.6
	pm.damping_max = 3.2
	pm.scale_min = 0.55
	pm.scale_max = 1.35
	if align_vel:
		pm.particle_flag_align_y = true
	else:
		pm.angular_velocity_min = -220.0
		pm.angular_velocity_max = 220.0
	gp.process_material = pm
	var m := BoxMesh.new()
	m.size = Vector3(rad_w,len_h,rad_w)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col_core
	mat.emission_enabled = true
	mat.emission = col_mid
	mat.emission_energy_multiplier = 1.65 if align_vel else 1.45
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.surface_set_material(0,mat)
	gp.draw_pass_1 = m
	add_child(gp)
	return gp

func spawn_blade_wave(origin:Vector3,target:Vector3,col1:Color,col2:Color,dur:=0.54):
	if reduced: return
	w7_wave_from = Vector3(origin.x,0.0,origin.z)
	var dir := Vector3(target.x - origin.x,0.0,target.z - origin.z)
	if dir.length_squared() < 0.05: dir = Vector3.FORWARD
	w7_wave_to = w7_wave_from + dir.normalized() * maxf(8.5,dir.length() + 3.2)
	w7_wave_rig.position = w7_wave_from
	w7_wave_rig.rotation.y = atan2(-dir.x,-dir.z)
	_set_ink_mat(w7_wave_mat,col1,col2,1.0,col1.darkened(0.78))
	_set_ink_mat(w7_wave_core,col2,Color.WHITE,1.0,col1.darkened(0.65))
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
	_set_ink_mat(w7_spires_rim,rim_col,rim_col.lightened(0.55),1.0,body_col.darkened(0.5))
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
	_set_ink_mat(w7_skyblade_mat,col1,col2,1.0,col1.darkened(0.82))
	_set_ink_mat(w7_skyblade_edge,col2,Color.WHITE,1.0,col1.darkened(0.72))
	w7_skyblade_age = 0.0; w7_skyblade_max = dur
	w7_skyblade_rig.show()

func spawn_spirit_dragon(origin:Vector3,target:Vector3,col:Color,dur:=0.88):
	if reduced: return
	w7_dragon_from = Vector3(origin.x,1.2,origin.z)
	w7_dragon_to = Vector3(target.x,1.4,target.z)
	_set_ink_mat(w7_dragon_mat,col,col.lightened(0.65),1.0,col.darkened(0.80))
	w7_dragon_age = 0.0; w7_dragon_max = dur
	w7_dragon_rig.show()

func spawn_shatter_lattice(target:Vector3,col:Color,dur:=0.72):
	if reduced: return
	w7_shatter_rig.position = Vector3(target.x,0.0,target.z)
	_set_ink_mat(w7_shatter_mat,col,Color("fff0fa"),1.0,col.darkened(0.82))
	w7_shatter_age = 0.0; w7_shatter_max = dur
	w7_shatter_rig.show()

func spawn_vortex_funnel(target:Vector3,col:Color,dur:=1.02):
	if reduced: return
	w7_funnel_rig.position = Vector3(target.x,0.0,target.z)
	_set_ink_mat(w7_funnel_mat,col,col.lightened(0.55),1.0,col.darkened(0.80))
	w7_funnel_age = 0.0; w7_funnel_max = dur
	w7_funnel_rig.show()

func spawn_barrage_lances(origin:Vector3,target:Vector3,col:Color,dur:=0.78):
	if reduced: return
	var fwd := Vector3(target.x - origin.x,0.0,target.z - origin.z)
	if fwd.length_squared() < 0.05: fwd = Vector3.FORWARD
	fwd = fwd.normalized()
	var right := Vector3(-fwd.z,0.0,fwd.x)
	_set_ink_mat(w7_barrage_mat,col,Color("fff8e2"),1.0,col.darkened(0.80))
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
	_set_ink_mat(w7_domain_mat,col,col.lightened(0.55),1.0,col.darkened(0.82))
	w7_domain_age = 0.0; w7_domain_max = dur
	w7_domain_rig.show()

func spawn_omni_cuts(target:Vector3,col:Color,dur:=0.62):
	if reduced: return
	w8_omni_rig.position = Vector3(target.x,0.0,target.z)
	_set_ink_mat(w8_omni_mat,col,Color("fff6e6"),1.0,Color("14020a"))
	w8_omni_age = 0.0; w8_omni_max = dur
	w8_omni_rig.show()

func spawn_tether_web(target:Vector3,col1:Color,col2:Color,dur:=0.78):
	if reduced: return
	w8_tether_rig.position = Vector3(target.x,0.0,target.z)
	_set_ink_mat(w8_tether_mat,col1,col2,1.0,Color("12020a"))
	w8_tether_age = 0.0; w8_tether_max = dur
	w8_tether_rig.show()

func spawn_ground_shock(target:Vector3,col1:Color,col2:Color,dur:=0.74):
	if reduced: return
	w8_shock_ring_rig.position = Vector3(target.x,0.0,target.z)
	_set_ink_mat(w8_shock_mat,col1,col2,1.0,Color("0b0106"))
	_set_ink_mat(w8_shock_bolt_mat,col1.lightened(0.18),Color("fff0f4"),1.0,Color("090004"))
	w8_shock_age = 0.0; w8_shock_max = dur
	w8_shock_ring_rig.show()

func spawn_ice_cluster(target:Vector3,scale_v:=1.0,dur:=1.15):
	if reduced: return
	w10_ice_cluster_rig.position = Vector3(target.x,0.0,target.z)
	w10_ice_cluster_rig.rotation.y = randf() * TAU
	w10_ice_scale = scale_v
	w10_ice_age = 0.0; w10_ice_max = dur
	w10_ice_cluster_rig.show()
	# Wave-11C: Pair geometric crystals with volumetric frost mist, GPU crystal shards & cryo refraction!
	spawn_frost_mist(target,3,5.8 * scale_v,dur * 0.92)
	if w11_gpu_frost:
		w11_gpu_frost.position = Vector3(target.x,0.35,target.z)
		w11_gpu_frost.show()
		w11_gpu_frost.restart()
		w11_gpu_frost.emitting = true
	spawn_distortion(target,Color("7ef2ff"),0.9,6.8 * scale_v,0.38,0.026,2)

func spawn_fire_vortex(target:Vector3,col_core:Color,col_mid:Color,dur:=1.02):
	if reduced: return
	w10_fire_vortex_rig.position = Vector3(target.x,0.0,target.z)
	for sh in w12_fire_shells:
		var sm:ShaderMaterial = sh.mat
		sm.set_shader_parameter("core_col",Vector3(col_core.r,col_core.g,col_core.b) * 1.18)
		sm.set_shader_parameter("mid_col",Vector3(col_mid.r,col_mid.g,col_mid.b) * 1.02)
		sm.set_shader_parameter("dark_col",Vector3(0.05,0.01,0.02))
		sm.set_shader_parameter("progress",0.02)
	w10_fire_age = 0.0; w10_fire_max = dur
	w10_fire_vortex_rig.show()
	# Wave-12: Single clean focal vortex + rising velocity-stretched embers + thermal heat-haze (zero cotton balls!)
	if w11_gpu_embers:
		w11_gpu_embers.position = Vector3(target.x,0.45,target.z)
		w11_gpu_embers.show()
		w11_gpu_embers.restart()
		w11_gpu_embers.emitting = true
	spawn_distortion(target,col_mid,1.1,6.2,0.44,0.024,1)

func spawn_ground_arcs(target:Vector3,col_edge:Color,col_core:Color,dur:=0.62):
	if reduced: return
	w10_ground_arcs_rig.position = Vector3(target.x,0.0,target.z)
	_set_ink_mat(w10_arcs_mat,col_edge,col_core,1.0,col_edge.darkened(0.84))
	if w12_wrap_arcs_mat:
		w12_wrap_arcs_mat.set_shader_parameter("core_col",Vector3(col_core.r,col_core.g,col_core.b) * 1.38)
		w12_wrap_arcs_mat.set_shader_parameter("mid_col",Vector3(col_edge.r,col_edge.g,col_edge.b) * 1.18)
		w12_wrap_arcs_mat.set_shader_parameter("progress",0.02)
	w10_arcs_age = 0.0; w10_arcs_max = dur; w10_arcs_step_acc = 0.0
	w10_ground_arcs_rig.show()
	# Wave-12: 3D crossed lightning curtain + velocity-aligned plasma sparks + crisp shockwave!
	spawn_bolt_curtain(target,col_core,col_edge,2,8.8,minf(0.42,dur * 0.72))
	if w11_gpu_plasma:
		w11_gpu_plasma.position = Vector3(target.x,0.6,target.z)
		w11_gpu_plasma.show()
		w11_gpu_plasma.restart()
		w11_gpu_plasma.emitting = true
	spawn_distortion(target,col_edge,0.7,6.4,0.30,0.028,0)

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
	n.scale = Vector3(size,1.0,size)*Vector3(SEAL_SCALE,1.0,SEAL_SCALE)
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
	aftermath_max = 1.1
	aftermath_mesh.position = pos+Vector3.UP*0.045
	aftermath_mesh.scale = Vector3(size*0.62,1.0,size*0.62)
	aftermath_mat.set_shader_parameter("primary_col",Vector3(pri.r,pri.g,pri.b)*0.82)
	aftermath_mat.set_shader_parameter("secondary_col",Vector3(sec.r,sec.g,sec.b)*0.75)
	aftermath_mat.set_shader_parameter("style",style_i)
	aftermath_mat.set_shader_parameter("reduced",reduced)
	aftermath_mat.set_shader_parameter("aftermath_mode",1.0)
	aftermath_mat.set_shader_parameter("age",0.15)
	aftermath_mesh.show()

func spawn_flash(pos:Vector3,col:Color,energy:=4.2,dur:=0.36):
	if reduced: return
	flash_age = 0.0
	flash_max = dur
	flash_energy = clampf(energy*0.5,0.3,1.7)
	flash_light.position = pos+Vector3.UP*1.65
	flash_light.light_color = col
	flash_light.light_energy = flash_energy
	flash_light.show()

func spawn_hero_elem_light(pos:Vector3,col:Color,energy:=2.6,dur:=0.38):
	if reduced: return
	hero_elem_age = 0.0
	hero_elem_max = maxf(0.12,dur)
	hero_elem_energy = clampf(energy*0.6,0.3,1.8)
	hero_elem_light.position = pos + Vector3.UP * 1.35
	hero_elem_light.light_color = col
	hero_elem_light.light_energy = hero_elem_energy
	hero_elem_light.show()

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
			spawn_circle(d.hero,1.45,c1,c2,st,0.22)
			# Wave-8A: Removed duplicate archetype launch from tech_cast so every skill fires ONE crisp focal read on impact!
		"sword_clash":
			# Wave-12 / Ref #2 Astral Chain: Compact blade-lock glint + 64 ultra-fine stretched sparks (zero blocking planks!)
			spawn_clash_starburst(pos,0.92,0.34)
			spawn_combat_sparks(pos,Vector3.UP,Color("ffb442"))
			spawn_distortion(pos,Color("b45cff"),0.5,4.8,0.24,0.026,0)
			spawn_flash(pos,Color("ffaa42"),2.8,0.24)
		"parry_spark":
			spawn_clash_starburst(pos,0.82,0.28)
			spawn_combat_sparks(pos,Vector3.UP,Color("ffd45a"))
			spawn_distortion(pos,Color("ffd068"),0.45,4.2,0.20,0.022,0)
			spawn_flash(pos,Color("ffc254"),2.5,0.20)
		"haki_clash":
			# Va chạm nặng: bụi và một vành sáng nhạt. Màu đỏ chỉ dành cho vùng nguy hiểm.
			spawn_dust_ring(pos,Color("efe4d2"),Color("8d7a68"),Color("241d22"),7.4,0.46)
			spawn_combat_sparks(pos+Vector3.UP*1.1,Vector3.UP,Color("ffc070"))
			spawn_distortion(pos,Color("ffd9a0"),0.8,7.2,0.34,0.030)
			spawn_flash(pos,Color("ffb870"),2.4,0.26)
		"soru_warp":
			spawn_dust_ring(pos,Color("b8f8ff"),Color("42c4e8"),Color("122238"),4.4,0.28)
		"soru_burst":
			spawn_dust_ring(pos,Color("ffbe78"),Color("784c3e"),Color("161018"),6.8,0.46)
			spawn_flash(pos,Color("ff6a24"),2.4,0.24)
		"strike":
			if d.fierce_ai:
				spawn_slash_cross(pos,Color("ffe2d2"),Color("ff5a3c"),Color("1a060c"),1,4.0,0.20)
		"tech_burst":
			# 1: Nguyet Tram — Crisp Traveling Frost-Moon Blade Wave from Hero Sword Tip
			var o_b:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.25)
			spawn_travel_streak(o_b,pos + Vector3.UP * 1.1,Color("e8ffff"),Color("30dcff"),0.22)
			spawn_blade_wave(d.hero,pos,Color("30dcff"),Color("e8ffff"),0.54)
			spawn_flash(pos,Color("50e0ff"),2.4,0.26)
		"tech_scissors":
			# 2: Anh Kich — Violet X-Cut Dimensional Shatter
			spawn_shatter_lattice(pos,Color("c844ff"),0.60)
			spawn_flash(pos,Color("c844ff"),2.4,0.24)
		"tech_star":
			# 3: Thien An — 12m Celestial Sky Greatsword Impale
			spawn_sky_weapon(pos,Color("f2b838"),Color("fff8dc"),0.88)
			spawn_aftermath(pos,5.6,Color("f2b838"),Color("7af5ff"),0)
			spawn_flash(pos,Color("ffd058"),2.8,0.32)
		"tech_aegis":
			# 4: Nhat Giap — Golden Solar Ward Dome
			spawn_hydro_dome(d.hero,0.95,0.78)
			spawn_circle(d.hero,5.4,Color("ffd66b"),Color("79f7c8"),0,0.76)
			spawn_flash(d.hero,Color("ffd66b"),2.2,0.26)
		"tech_flurry":
			# 5: Lien Vu — Sakura Pink Rapid Cross-Cuts
			spawn_omni_cuts(pos,Color("ff5ca0"),0.46)
			spawn_flash(d.hero,Color("ff7fa8"),2.0,0.18)
		"tech_upper":
			# 6: Pha Khong — Rising Azure Blade Wave connected from Weapon Tip
			var o_u:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.25)
			spawn_travel_streak(o_u,pos + Vector3.UP * 1.35,Color("fff2c4"),Color("3cc8ff"),0.20)
			spawn_blade_wave(d.hero,pos,Color("3cc8ff"),Color("fff2c4"),0.50)
			spawn_flash(pos,Color("3cc8ff"),2.2,0.22)
		"tech_pierce":
			# 7: Huyet Nhat — Crimson Lance Piercer + Travel Streak + Distortion
			var o_p:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.2)
			spawn_travel_streak(o_p,pos + Vector3.UP * 1.05,Color("ffe2e8"),Color("ff2244"),0.18)
			spawn_slash_cross(pos,Color("ffe2e8"),Color("ff2244"),Color("1a020a"),2,5.6,0.32)
			spawn_distortion(pos,Color("ff2e4c"),0.5,5.2,0.30,0.032)
			spawn_flash(pos,Color("ff3648"),2.6,0.24)
		"tech_rain":
			# 9: Van Kiem — 8-Lance Cyan Sword Rain Barrage + Weapon Launch Streak
			var o_r:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.35)
			spawn_travel_streak(o_r,pos + Vector3.UP * 1.2,Color("e8ffff"),Color("50e0ff"),0.24)
			spawn_barrage_lances(d.hero,pos,Color("50e0ff"),0.76)
			spawn_aftermath(pos,5.2,Color("68e4ff"),Color("ffd980"),0)
			spawn_flash(pos,Color("68e4ff"),2.2,0.24)
		"tech_meteor":
			# 10: Thien Thach — Magma Spires + Tapered UV-Scrolling Fire Plume Shells (clean, zero clutter!)
			spawn_cascading_spires(d.hero,pos,Color("241414"),Color("ff5210"),0.96)
			spawn_fire_plume(pos,Color("fff0a8"),Color("ff4410"),Color("120406"),2,5.8,0.82)
			spawn_aftermath(pos,6.0,Color("ff5e1a"),Color("ffd04a"),2)
			spawn_flash(pos,Color("ff6a1c"),2.9,0.34)
		"tech_chrono":
			# 11: Thoi Khong — Indigo Astrolabe Ground Seal + Subtle Warp
			spawn_circle(pos,6.4,Color("9a86ff"),Color("6ef5ee"),6,1.10)
			spawn_distortion(pos,Color("9c8cff"),0.8,6.8,0.44,0.034)
			spawn_flash(pos,Color("9a86ff"),2.2,0.28)
		"tech_dragon_hit":
			# 12: Long Hon — Jade Spirit Dragon Spiral + Weapon Launch Streak
			var o_d:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.25)
			spawn_travel_streak(o_d,pos + Vector3.UP * 1.2,Color("e8ffff"),Color("30e8c8"),0.24)
			spawn_spirit_dragon(d.hero,pos,Color("30e8c8"),0.86)
			spawn_flash(pos,Color("48ecc8"),2.4,0.28)
		"tech_frost":
			# 13: Bang Ha — Single Focal Directional Translucent Glacial Crystal Fan + Frost Mist + GPU Shards!
			spawn_ice_glacier(pos,1.15,1.15)
			spawn_frost_mist(pos,3,5.8,1.02)
			if w11_gpu_frost:
				w11_gpu_frost.position = Vector3(pos.x,0.35,pos.z)
				w11_gpu_frost.show()
				w11_gpu_frost.restart()
				w11_gpu_frost.emitting = true
			spawn_distortion(pos,Color("7ef2ff"),0.9,6.8,0.38,0.026,2)
			spawn_aftermath(pos,6.2,Color("6ce8ff"),Color("d6f8ff"),1)
			spawn_flash(pos,Color("6ce8ff"),2.4,0.28)
		"tech_thunder":
			# 14: Loi Nguc — 3D Crossed Lightning Curtain + Wrapping Plasma Arcs + Weapon Arc Streak!
			var o_t:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.25)
			spawn_travel_streak(o_t,pos + Vector3.UP * 1.2,Color("f4fbff"),Color("52a8ff"),0.18)
			spawn_bolt_curtain(pos,Color("f0f9ff"),Color("4ea8ff"),2,11.0,0.40)
			spawn_ground_arcs(pos,Color("58a6ff"),Color("f4fcff"),0.66)
			spawn_flash(pos,Color("7aa8ff"),2.6,0.24)
		"tech_inferno":
			# 15: Viem Quyen — Single Focal 3-Shell UV-Scrolling Flame Vortex + GPU Embers + Heat-Haze!
			spawn_fire_vortex(pos,Color("ffb838"),Color("e82406"),1.04)
			spawn_aftermath(pos,5.6,Color("ff4810"),Color("ffd04a"),2)
			spawn_flash(pos,Color("ff5a18"),2.6,0.30)
		"tech_constellation":
			# 16: Tinh Do — 3D Star Constellation Web
			spawn_nebula_web(pos,Color("6cf2ff"),1.22,1.02)
			spawn_circle(pos,5.6,Color("72f5ff"),Color("ffd97d"),0,0.78)
			spawn_flash(pos,Color("ffd97d"),2.3,0.28)
		"tech_soar":
			# 17: Ngu Khong — Air Gust Dust Ring
			spawn_dust_ring(d.hero,Color("c8fbff"),Color("4c98b8"),Color("101c2c"),6.2,0.44)
			spawn_flash(d.hero,Color("6ce8ff"),2.0,0.24)
		"tech_dimslash":
			# 18: Hu Khong — Dimensional Glass-Shatter Lattice + Weapon Rift Streak
			var o_dm:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.25)
			spawn_travel_streak(o_dm,pos + Vector3.UP * 1.25,Color("ffe0f0"),Color("e82068"),0.20)
			spawn_shatter_lattice(pos,Color("e82068"),0.74)
			spawn_distortion(pos,Color("e82068"),0.7,7.6,0.38,0.040)
			spawn_aftermath(pos,5.8,Color("e82068"),Color("c46bff"),4)
			spawn_flash(pos,Color("e82068"),2.8,0.30)
		"reaction":
			# Hai nguyên tố gặp nhau xảy ra liên tục, nên chỉ một chớp sáng.
			spawn_flash(pos,e.get("color",Color("ffd9a0")),3.0,0.24)
		"tech_blackhole":
			# 19: Ho Den — Gravitational Funnel + Low Domain Rim
			spawn_vortex_funnel(pos,Color("a844ff"),0.98)
			spawn_domain_burst(pos,Color("9e3eff"),0.82)
			spawn_aftermath(pos,6.0,Color("a844ff"),Color("ff9e3d"),4)
			spawn_flash(pos,Color("b44eff"),2.7,0.32)
		"tech_gatelances":
			# 20: Thien Phat — Golden Gate 8-Lance Barrage Fan + Launch Streak
			var o_gl:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.35)
			spawn_travel_streak(o_gl,pos + Vector3.UP * 1.2,Color("fff8dc"),Color("f2c842"),0.22)
			spawn_barrage_lances(d.hero,pos,Color("f2c842"),0.74)
			spawn_flash(pos,Color("f2c842"),2.4,0.22)
		"tech_water":
			# 21: Thuy Long — Translucent Fresnel Hydro Dome + Swirling Foam Wave Skirts + Cryo Distortion
			spawn_hydro_dome(pos,1.18,0.96)
			spawn_distortion(pos,Color("38dcff"),0.8,7.6,0.42,0.030,2)
			spawn_aftermath(pos,6.4,Color("32dcff"),Color("9cf7ff"),5)
			spawn_flash(pos,Color("38d4ff"),2.4,0.28)
		"tech_nova":
			# 22: Nhat Thuc — Solar Flare Ground Shock + Single Clean 3-Shell Fire Vortex
			spawn_ground_shock(pos,Color("ff5210"),Color("ffe068"),0.76)
			spawn_fire_vortex(pos,Color("ffc442"),Color("eb2a08"),1.02)
			spawn_aftermath(pos,6.8,Color("ff5810"),Color("ffd647"),2)
			spawn_flash(pos,Color("ff6a18"),3.0,0.34)
		"tech_smite":
			# 23: Than Loi — Divine Sky Greatsword + Wrapping Lightning Arcs + Launch Streak
			var o_sm:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.35)
			spawn_travel_streak(o_sm,pos + Vector3.UP * 1.25,Color("fffaf0"),Color("f2c240"),0.22)
			spawn_sky_weapon(pos,Color("f2cc52"),Color("fffaf0"),0.90)
			spawn_ground_arcs(pos,Color("f2be38"),Color("fffaf0"),0.66)
			spawn_flash(pos,Color("f2d258"),2.8,0.32)
		"tech_blossom":
			# 24: Anh Nguyet — Pink-Gold 7-Angle Omni-Slash
			spawn_omni_cuts(pos,Color("ff4492"),0.52)
			spawn_flash(pos,Color("ff4492"),2.2,0.22)
		"tech_earth":
			# 25: Dia Chan — Cascading Obsidian Spires + Heavy Earth Dust
			spawn_cascading_spires(d.hero,pos,Color("261c16"),Color("f29224"),1.02)
			spawn_dust_ring(pos,Color("d8a86a"),Color("5c4230"),Color("16100e"),10.0,0.66)
			spawn_aftermath(pos,6.6,Color("f29224"),Color("ff5210"),2)
			spawn_flash(pos,Color("f29224"),2.5,0.30)
		"tech_wind":
			# 26: Cuong Phong — Emerald Razor Funnel + Weapon Wind Streak
			var o_w:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.25)
			spawn_travel_streak(o_w,pos + Vector3.UP * 1.1,Color("e2fff0"),Color("2ce08e"),0.20)
			spawn_vortex_funnel(pos,Color("2ce08e"),0.90)
			spawn_flash(pos,Color("38e896"),2.2,0.26)
		"tech_nature":
			# 27: Huyen Moc — Sakura-Jade Spirit Dragon + Blossom Ring
			spawn_spirit_dragon(d.hero,pos,Color("ff78be"),0.90)
			spawn_circle(pos,6.2,Color("ff80c4"),Color("7cf7b8"),0,0.88)
			spawn_flash(pos,Color("ff80c4"),2.2,0.28)
		"tech_dual":
			# 28: Bang Hoa Luong Nghi — Offset Side-by-Side Glacial Fan (Left) vs Flame Vortex (Right)!
			spawn_ice_glacier(pos + Vector3(-1.3,0.0,0.0),1.12,1.02)
			spawn_fire_vortex(pos + Vector3(1.3,0.0,0.0),Color("ffb838"),Color("e82406"),0.98)
			spawn_aftermath(pos,6.8,Color("5cf2ff"),Color("ff661c"),1)
			spawn_flash(pos,Color("ff9248"),2.8,0.32)
		"tech_gatling":
			# 29: Lien Hoan Boc Pha — Bespoke 7-Angle Supersonic Omni-Cut Barrage!
			spawn_omni_cuts(pos,Color("ff2e56"),0.56)
			spawn_flash(pos,Color("ff3e58"),2.4,0.18)
		"tech_haki":
			# 30: Ba Vuong Chan Thien — Crisp Low Ground Shock Rings + Black-Red Lightning Arcs
			spawn_ground_shock(pos,Color("7a6cff"),Color("e8e2ff"),0.62)
			spawn_ground_arcs(pos,Color("7a6cff"),Color("f0ecff"),0.50)
			spawn_distortion(pos,Color("b0a4ff"),0.9,8.0,0.40,0.034)
			spawn_flash(pos,Color("9a8cff"),2.6,0.30)
		"tech_strings":
			# 31: Thien Tuyen Doan Khong — Bespoke 8-Anchor Converging Razor Tether Web + Weapon Launch Streak!
			var o_st:Vector3 = w12_last_sword_tip if w12_has_sword_tip else (d.hero + Vector3.UP * 1.2)
			spawn_travel_streak(o_st,pos + Vector3.UP * 1.2,Color("ffe070"),Color("ff2058"),0.20)
			spawn_tether_web(pos,Color("ff2058"),Color("ffe070"),0.74)
			spawn_flash(pos,Color("ff285c"),2.3,0.22)
		"tech_kingslam":
			# 32: Dai Dia Pha Toai — Ground Shock Ring + Cascading Tectonic Spires + Dust (distinct from Sky Sword!)
			spawn_ground_shock(pos,Color("ff2238"),Color("ffd448"),0.82)
			spawn_cascading_spires(d.hero,pos,Color("1e0d12"),Color("ff2838"),1.02)
			spawn_dust_ring(pos,Color("d8a068"),Color("4c2224"),Color("100608"),11.4,0.72)
			spawn_aftermath(pos,7.6,Color("ff2438"),Color("ffd448"),2)
			spawn_flash(pos,Color("ff3824"),3.2,0.38)
		"totality":
			# Keep hero_id==0 classic totality outline_review clean; unleash huge elemental domain for heroes 1..7!
			if d.hero_id>0:
				var st_h:Array = d.HeroSpec.STYLES[clampi(d.hero_id,0,d.HeroSpec.COUNT-1)]
				var hc := Color(String(st_h[4]))
				var h_style := 4 if d.hero_id in [1,3,7] else (1 if d.hero_id==4 else (2 if d.hero_id==5 else 0))
				spawn_slash_cross(pos,Color("fff8e8"),hc,Color("0e0618"),5,7.8,0.44)
				spawn_distortion(pos,hc,1.0,9.8,0.54,0.048)
				spawn_dust_ring(pos,Color("ffe8c0"),hc.darkened(0.35),Color("0e0a16"),11.8,0.74)
				if d.hero_id == 4:
					spawn_ice_glacier(pos,1.15,1.05)
					spawn_ice_cluster(pos,1.25,1.18)
				elif d.hero_id == 5:
					spawn_fire_plume(pos,Color("fff2a8"),Color("ff4410"),Color("0e0608"),5,7.2,0.96)
					spawn_fire_vortex(pos,Color("fff4b8"),Color("ff4810"),1.12)
				elif d.hero_id in [2,6,7]:
					spawn_bolt_curtain(pos,Color("ffffff"),hc,5,13.5,0.52)
					spawn_ground_arcs(pos,hc,Color("fff8ff"),0.72)
				spawn_aftermath(pos,8.2,hc,Color("ffe68a"),h_style)
				spawn_flash(pos,hc,6.4,0.52)

func sync_pose(d):
	# Wave-12A: Suppress old Wave 4-5 overlapping procedural rigs on wide arenas (>13.5m, non-reduced)!
	if reduced or d.outcome!="" or d.radius > 13.5:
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
			if flash_light.light_energy < 0.02:
				flash_light.hide()
	if hero_elem_age >= 0.0:
		hero_elem_age += dt
		if hero_elem_age >= hero_elem_max or reduced:
			hero_elem_age = -1.0
			hero_elem_light.hide()
		else:
			var hu := clampf(hero_elem_age / hero_elem_max,0.0,1.0)
			hero_elem_light.light_energy = hero_elem_energy * (1.0 - hu) * (1.0 - hu)
			if hero_elem_light.light_energy < 0.02:
				hero_elem_light.hide()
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
			var r_sc := lerpf(float(fp.from),float(fp.to),ease_u)
			fp.node.scale = Vector3(r_sc,r_sc * lerpf(1.25,1.85,ease_u),r_sc)
			fp.node.rotation.y += dt * 2.2
			fp.node.position.y = float(fp.base_y)+float(fp.rise)*u
			fp.mat.set_shader_parameter("progress",u)
			fp.node.show()
	for frp in frost_plumes:
		if float(frp.age) < -0.9: continue
		frp.age = float(frp.age) + dt
		if float(frp.age) >= float(frp.max) or reduced:
			frp.age = -1.0
			frp.node.hide()
		elif float(frp.age) >= 0.0:
			var u_fr := clampf(float(frp.age) / float(frp.max),0.0,1.0)
			var ease_fr := 1.0 - pow(1.0 - u_fr,2.2)
			var fr_sc := lerpf(float(frp.from),float(frp.to),ease_fr)
			frp.node.scale = Vector3(fr_sc,0.72 + 0.35 * sin(u_fr * PI),fr_sc)
			frp.node.rotation.y -= dt * 1.4
			frp.node.position.y = float(frp.base_y) + float(frp.rise) * u_fr
			frp.mat.set_shader_parameter("progress",u_fr)
			frp.node.show()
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
			var sc := float(sa.size)*(0.72+0.48*smoothstep(0.0,0.45,u))
			sa.node.scale = Vector3.ONE*sc
			sa.mat.set_shader_parameter("progress",u)
			sa.mat.set_shader_parameter("sweep_head",clampf(u * 2.4,0.18,1.0))
			sa.node.rotation.y += dt * float(sa.spin_spd) * 0.55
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
			ice_glacier_rig.scale.y = maxf(0.06,grow*1.12)
			if w12_ice_ground_mat:
				w12_ice_ground_mat.set_shader_parameter("progress",iu)
	for sp in sky_pillars:
		if float(sp.age) < 0.0: continue
		sp.age = float(sp.age) + dt
		if float(sp.age) >= float(sp.max) or reduced:
			sp.age = -1.0
			sp.node.hide()
		else:
			var pu := clampf(float(sp.age) / float(sp.max),0.0,1.0)
			var rad_cur := float(sp.rad) * (0.45 + 0.95 * smoothstep(0.0,0.28,pu)) * (1.0 - 0.35 * smoothstep(0.55,1.0,pu))
			sp.node.scale = Vector3(maxf(0.05,rad_cur),1.0,maxf(0.05,rad_cur))
			sp.node.rotation.y += dt * 4.2
			(sp.outer as ShaderMaterial).set_shader_parameter("progress",pu)
			(sp.core as ShaderMaterial).set_shader_parameter("progress",pu)
	if hydro_dome_age >= 0.0:
		hydro_dome_age += dt
		if hydro_dome_age >= hydro_dome_max or reduced:
			hydro_dome_age = -1.0
			hydro_dome_rig.hide()
		else:
			var hu := clampf(hydro_dome_age / hydro_dome_max,0.0,1.0)
			var sc := lerpf(0.52,1.22,smoothstep(0.0,0.38,hu))
			hydro_dome_rig.scale = Vector3.ONE * sc
			hydro_dome_rig.rotation.y += dt * 3.8
			if w12_hydro_dome_mat: w12_hydro_dome_mat.set_shader_parameter("progress",hu)
			if w12_hydro_skirt_mat: w12_hydro_skirt_mat.set_shader_parameter("progress",hu)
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
			var env := smoothstep(0.0,0.10,cu) * (1.0 - smoothstep(0.42,1.0,cu))
			var sc := lerpf(0.40,1.05,smoothstep(0.0,0.45,cu))
			clash_starburst_rig.scale = Vector3.ONE * sc
			clash_starburst_rig.rotation.z += dt * 2.1
			clash_spark_mat.albedo_color = Color(1.0,0.86,0.48,0.92 * env)
			clash_violet_mat.albedo_color = Color(0.84,0.36,1.0,0.68 * env)
			if w12_clash_halo_mat:
				w12_clash_halo_mat.set_shader_parameter("progress",cu)
				w12_clash_halo_mat.set_shader_parameter("sweep_head",clampf(cu * 2.8,0.28,1.0))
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
			victory_slash_mat.set_shader_parameter("fade",maxf(slash_env,shard_env * 0.52))
			victory_shard_mat.set_shader_parameter("fade",shard_env)
	# Wave-7D-1 & Wave-8A: Advance all 11 Ink-Edge Sculptural 3D VFX Archetypes cleanly!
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
			w7_wave_mat.set_shader_parameter("fade",fade_w)
			w7_wave_core.set_shader_parameter("fade",fade_w)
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
			w7_spires_rim.set_shader_parameter("fade",fade_s)
	if w7_skyblade_age >= 0.0:
		w7_skyblade_age += dt
		if w7_skyblade_age >= w7_skyblade_max or reduced:
			w7_skyblade_age = -1.0; w7_skyblade_rig.hide()
		else:
			var ku := clampf(w7_skyblade_age / w7_skyblade_max,0.0,1.0)
			var drop_t := smoothstep(0.14,0.28,ku)
			w7_skyblade_rig.position.y = lerpf(13.5,0.0,drop_t * drop_t)
			var env_k := smoothstep(0.0,0.08,ku) * (1.0 - smoothstep(0.58,1.0,ku))
			var ring_t := smoothstep(0.26,0.92,ku)
			w7_skyblade_ring.visible = ku >= 0.25
			w7_skyblade_ring.scale = Vector3.ONE * lerpf(0.6,3.4,1.0 - pow(1.0 - ring_t,2.2))
			w7_skyblade_mat.set_shader_parameter("fade",env_k)
			w7_skyblade_edge.set_shader_parameter("fade",env_k)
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
			w7_dragon_mat.set_shader_parameter("fade",1.0 - smoothstep(0.72,1.0,du))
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
			w7_shatter_mat.set_shader_parameter("fade",1.0 - smoothstep(0.68,1.0,xu))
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
			w7_funnel_mat.set_shader_parameter("fade",env_f)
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
			w7_barrage_mat.set_shader_parameter("fade",1.0 - smoothstep(0.75,1.0,bu))
	if w7_domain_age >= 0.0:
		w7_domain_age += dt
		if w7_domain_age >= w7_domain_max or reduced:
			w7_domain_age = -1.0; w7_domain_rig.hide()
		else:
			var mu := clampf(w7_domain_age / w7_domain_max,0.0,1.0)
			var ease_m := 1.0 - pow(1.0 - mu,2.6)
			var rad_m := lerpf(1.0,6.0,ease_m)
			w7_domain_rig.scale = Vector3(rad_m,rad_m * 0.55,rad_m)
			w7_domain_ring.rotation.y += dt * 4.6
			w7_domain_mat.set_shader_parameter("fade",1.0 - smoothstep(0.32,1.0,mu))
	if w8_omni_age >= 0.0:
		w8_omni_age += dt
		if w8_omni_age >= w8_omni_max or reduced:
			w8_omni_age = -1.0; w8_omni_rig.hide()
		else:
			var ou := clampf(w8_omni_age / w8_omni_max,0.0,1.0)
			for oc in w8_omni_cuts:
				var lt_o := clampf((w8_omni_age - float(oc.delay)) / 0.20,0.0,1.0)
				var om:Node3D = oc.node
				om.visible = w8_omni_age >= float(oc.delay) * 0.45 and lt_o < 0.99
				var flash_w := sin(lt_o * PI)
				om.scale = Vector3(lerpf(0.2,1.25,lt_o),maxf(0.18,2.1 * flash_w),1.0)
			w8_omni_mat.set_shader_parameter("fade",1.0 - smoothstep(0.62,1.0,ou))
	if w8_tether_age >= 0.0:
		w8_tether_age += dt
		if w8_tether_age >= w8_tether_max or reduced:
			w8_tether_age = -1.0; w8_tether_rig.hide()
		else:
			var tu := clampf(w8_tether_age / w8_tether_max,0.0,1.0)
			var tighten := smoothstep(0.0,0.68,tu)
			var center_t := Vector3(0.0,1.25,0.0)
			for tl in w8_tether_lines:
				var anch:Vector3 = tl.anchor
				var outer := anch * lerpf(1.0,0.22,tighten)
				var vec := outer - center_t
				var dist := maxf(0.2,vec.length())
				var tn:Node3D = tl.node
				tn.position = center_t.lerp(outer,0.5)
				tn.scale = Vector3(lerpf(1.0,1.8,sin(tu * PI)),dist,lerpf(1.0,1.8,sin(tu * PI)))
				tn.basis = Basis(Quaternion(Vector3.UP,vec.normalized())).scaled(tn.scale)
			w8_tether_mat.set_shader_parameter("fade",1.0 - smoothstep(0.65,1.0,tu))
	if w8_shock_age >= 0.0:
		w8_shock_age += dt
		if w8_shock_age >= w8_shock_max or reduced:
			w8_shock_age = -1.0; w8_shock_ring_rig.hide()
		else:
			var rru := clampf(w8_shock_age / w8_shock_max,0.0,1.0)
			var ease_r := 1.0 - pow(1.0 - rru,2.8)
			for ri in w8_shock_rings.size():
				var r_sc := lerpf(0.85 if ri == 0 else 0.45,6.2 if ri == 0 else 4.0,ease_r)
				w8_shock_rings[ri].scale = Vector3(r_sc,1.0,r_sc)
			for bi in w8_shock_bolts.size():
				var bn:Node3D = w8_shock_bolts[bi]
				var ba := float(bi) * TAU / 8.0
				var rad_b := lerpf(1.2,4.6,ease_r)
				bn.position = Vector3(sin(ba) * rad_b,0.24 + float(bi % 2) * 0.28,cos(ba) * rad_b)
				bn.scale = Vector3(1.0,1.0,lerpf(0.45,1.35,sin(rru * PI)))
			var fade_r := 1.0 - smoothstep(0.45,1.0,rru)
			w8_shock_mat.set_shader_parameter("fade",fade_r)
			w8_shock_bolt_mat.set_shader_parameter("fade",fade_r)
	if w10_ice_age >= 0.0:
		w10_ice_age += dt
		if w10_ice_age >= w10_ice_max or reduced:
			w10_ice_age = -1.0; w10_ice_cluster_rig.hide()
		else:
			var iu := clampf(w10_ice_age / w10_ice_max,0.0,1.0)
			var recede := 1.0 - smoothstep(0.68,1.0,iu)
			for sp_d in w10_ice_spires:
				var lt_i := clampf((w10_ice_age - float(sp_d.delay)) / 0.16,0.0,1.0)
				var grow := (1.0 - pow(1.0 - lt_i,3.0)) * recede
				var pn:Node3D = sp_d.node
				pn.visible = w10_ice_age >= float(sp_d.delay) and grow > 0.02
				pn.scale = Vector3(w10_ice_scale * (0.45 + 0.55 * minf(1.0,lt_i * 1.4)),maxf(0.02,grow * w10_ice_scale),w10_ice_scale * (0.45 + 0.55 * minf(1.0,lt_i * 1.4)))
	if w10_fire_age >= 0.0:
		w10_fire_age += dt
		if w10_fire_age >= w10_fire_max or reduced:
			w10_fire_age = -1.0; w10_fire_vortex_rig.hide()
		else:
			var fu := clampf(w10_fire_age / w10_fire_max,0.0,1.0)
			var f_in := smoothstep(0.0,0.14,fu)
			var f_out := 1.0 - smoothstep(0.66,1.0,fu)
			for sh in w12_fire_shells:
				var hn:MeshInstance3D = sh.node
				var sm:ShaderMaterial = sh.mat
				hn.rotation.y += dt * float(sh.spin)
				var h_sc := lerpf(0.45,1.12,f_in) * (0.78 + 0.22 * f_out)
				hn.scale = Vector3(h_sc,lerpf(0.32,1.06,f_in) * (0.72 + 0.28 * f_out),h_sc)
				sm.set_shader_parameter("progress",fu)
	if w10_arcs_age >= 0.0:
		w10_arcs_age += dt
		w10_arcs_step_acc += dt
		if w10_arcs_age >= w10_arcs_max or reduced:
			w10_arcs_age = -1.0; w10_ground_arcs_rig.hide()
		else:
			var au := clampf(w10_arcs_age / w10_arcs_max,0.0,1.0)
			if w12_wrap_arcs_mat:
				w12_wrap_arcs_mat.set_shader_parameter("progress",au)
			if w10_arcs_step_acc >= 0.055:
				w10_arcs_step_acc = 0.0
				for arc_d in w10_ground_arcs:
					var an:MeshInstance3D = arc_d.node
					var jitter_y := sin(w10_arcs_age * 137.0 + float(arc_d.base_y) * 9.0) * 0.28
					an.rotation.y = float(arc_d.base_y) + jitter_y
					if not bool(arc_d.get("wrap",false)):
						var ext := lerpf(0.62,1.24,sin(au * PI))
						an.scale = Vector3(0.85 + 0.45 * absf(jitter_y),1.0,ext)
			w10_arcs_mat.set_shader_parameter("fade",1.0 - smoothstep(0.45,1.0,au))
	for tr in w12_travel_pool:
		if float(tr.age) < 0.0: continue
		tr.age = float(tr.age) + dt
		if float(tr.age) >= float(tr.max) or reduced:
			tr.age = -1.0
			(tr.node as Node3D).hide()
		else:
			var tu := clampf(float(tr.age) / float(tr.max),0.0,1.0)
			var tm:ShaderMaterial = tr.mat
			tm.set_shader_parameter("progress",tu)
			tm.set_shader_parameter("sweep_head",clampf(tu * 2.6,0.22,1.0))
