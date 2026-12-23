extends "res://game/art/forge.gd"

const HOT = "+ff562d"
const ICE = "+59ffff"
const SUN = "+ffb332"
const WARNING_BORDER = 0.12
const CATCH_TICK := 6
const STONE_COLORS := {
	"knight":["374565","77889d","344159"],
	"dragon":["4b2934","9f5e41","362439"],
	"empress":["4383a4","9cd8ed","384972"],
	"shogun":["5c1828","c95b72","2d1526"],
	"archon":["3d5c8a","f0cf86","2b446e"],
	"storm":["3a245e","b57cff","251a40"],
	"construct":["5e4b22","f5cf6e","2b2838"],
	"behemoth":["17495c","54f5ff","122a38"],
	"kirin":["6e1c28","dceeff","2d2538"],
	"fox":["4c1b52","ff6bf0","261030"],
	"duelist":["1f3f5c","7ef9ff","162238"],
	"titan":["5e2b16","ffd166","2b161c"],
	"sky_wyvern":["1b3559","54f5ff","12203b"],
	"arachnid":["3d1026","ff2957","1b0a18"],
	"eldritch":["2d1247","d946ef","160926"]
}
# Matches the motifs in impact.gdshader. Each active slot owns its fade time.
enum Mark { SWEEP, RUSH, PARRY, ECHO, MEND, SHATTER, ECLIPSE, GATHER, FINISH, BLOCK, ARMOR, CUT,
	COMET, CRESCENT, WAKE, SCISSORS }
var plane := PlaneMesh.new()
var circle:Mesh
var warning:MeshInstance3D
var warning_ink := ShaderMaterial.new()
var fracture := preload("res://game/art/fracture.gd").new()
var gathering:MeshInstance3D
var gather_ink := ShaderMaterial.new()
var cut:MeshInstance3D
var cut_ink := ShaderMaterial.new()
var penumbra:MeshInstance3D
var orbit_ink := ShaderMaterial.new()
var streams:MeshInstance3D
var stream_ink := ShaderMaterial.new()
var rubble := Node3D.new()
var levitating := false
var seal_mark:Node3D
var seal_tick := -1
var seal_count := 0
var seal_hand := Vector3.ZERO
var seal_gem := Node3D.new()
var seal_transit := false
var pool := []
var cursor := 0
var bounce := OmniLight3D.new()
var flash:Node3D
var moon_wave := Node3D.new()
var moon_ink := ShaderMaterial.new()
var moon_light := OmniLight3D.new()
var star_pillar := Node3D.new()
var star_beam_ink := ShaderMaterial.new()
var star_ring_ink := ShaderMaterial.new()
var aegis_ring := Node3D.new()
var aegis_crystal_ink := ShaderMaterial.new()
var sword_rain := Node3D.new()
var meteor_rig := Node3D.new()
var chrono_dome := Node3D.new()
var dragon_helix:Node3D
var frost_nova_rig := Node3D.new()
var thunder_cage_rig := Node3D.new()
var fire_vortex_rig := Node3D.new()
var constellation_rig := Node3D.new()
var parry_halo_rig := Node3D.new()
var parry_shock_age := -1.0
var parry_shock_pos := Vector3.ZERO
var riposte_scar := Node3D.new()
var riposte_scar_age := -1.0
var phantom_clone := Node3D.new()
var dim_rift_rig := Node3D.new()
var blackhole_rig := Node3D.new()
var gate_lances_rig := Node3D.new()
var flight_bolt_rig := Node3D.new()
var ult_domain_rig := Node3D.new()
var hit_cross_rig := Node3D.new()
var hit_cross_age := -1.0
var hit_cross_heavy := false
var ult_hero_Built := -1
var spectacle := preload("res://game/art/skill_spectacle.gd").new()
var destruction := preload("res://game/art/arena_destruction.gd").new()
var reduced := false:
	set(value):
		reduced = value
		spectacle.reduced = value
		destruction.reduced = value
		if value:
			spectacle.clear()
			destruction.clear()
		seal_gem.visible = not reduced and seal_transit
		# Presets can change during pause, before the next physics tick.
		gather_ink.set_shader_parameter("reduced",reduced)
		if penumbra: penumbra.visible = not reduced
		if streams and reduced: streams.hide()
		rubble.visible = levitating and not reduced
		update_fx(0.0)

# One mesh for every pool slot. Stagger the two sprays along the glancing blow.
func spark_mesh() -> ArrayMesh:
	var velocity := PackedVector3Array()
	var uv := PackedVector2Array()
	var variation := PackedVector2Array()
	for i in 54:
		var a := i*2.39996
		if i%3!=0: a = 0.46*sin(a)-0.29+PI*(i%2)
		var v := Vector3(cos(a),sin(a),0.38*sin(3.71*i))*(6.8+4.4*cos(1.71*i))
		for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
			velocity.append(v)
			uv.append(corner)
			variation.append(Vector2(0.5+0.5*cos(2.8*i),0.5+0.5*sin(4.13*i)))
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = velocity
	data[Mesh.ARRAY_TEX_UV] = uv
	data[Mesh.ARRAY_TEX_UV2] = variation
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh

# Six tapered strips share one mesh. The vertex shader wraps them around
# the fighter in world space, driven by the same age as the weapon rig.
func stream_mesh() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var coords := PackedVector2Array()
	for band in 6:
		for j in 36:
			for p in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				var u:float = (j+p.x)/36.0
				vertices.append(Vector3(u*6.0-3.0,band*0.6,p.y*6.0-3.0))
				coords.append(Vector2(u,p.y))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = coords
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func _ready():
	# The pool assigns these shaders lazily on the first strike and parry.
	# Create their renderer resources in the lobby, before the contact tick.
	preload("res://game/art/impact.gdshader").get_rid()
	preload("res://game/art/parry.gdshader").get_rid()
	preload("res://game/art/fracture.gdshader").get_rid()
	preload("res://game/art/sunbeam.gdshader").get_rid()
	preload("res://game/art/blade_trail.gdshader").get_rid()
	preload("res://game/art/ice_crystal.gdshader").get_rid()
	preload("res://game/art/prism_beam.gdshader").get_rid()
	add_child(bounce)
	bounce.omni_range = 2.75
	bounce.omni_attenuation = 1.8
	bounce.shadow_enabled = false
	var sparks := spark_mesh()
	add_child(fracture)
	add_child(spectacle)
	add_child(destruction)
	add_child(seal_gem)
	facet(seal_gem,Vector3.ZERO,[0,0.114,-0.072,0,0,-0.114,0.072,0],0.06,SUN)
	hoop(seal_gem,Vector3.ZERO,0.138,0.011,ICE).rotation.x = PI/2
	plane.size = Vector2.ONE
	warning = place(self,plane,Vector3.ZERO,HOT)
	warning_ink.shader = preload("res://game/art/rail.gdshader")
	warning.material_override = warning_ink
	# Windup follows action age and never occupies an impact slot.
	gathering = place(self,plane,Vector3.ZERO,ICE)
	gather_ink.shader = preload("res://game/art/impact.gdshader")
	gather_ink.set_shader_parameter("motif",Mark.GATHER)
	gathering.material_override = gather_ink
	cut = place(self,plane,Vector3.ZERO,ICE)
	cut_ink.shader = preload("res://game/art/impact.gdshader")
	cut_ink.set_shader_parameter("motif",Mark.CUT)
	cut.material_override = cut_ink
	# Inherit the charging plane's transform and visibility, behind its two crescents.
	var veil := PlaneMesh.new()
	veil.size = Vector2.ONE*1.26
	penumbra = place(gathering,veil,Vector3.UP*0.19,ICE)
	orbit_ink.shader = preload("res://game/art/penumbra.gdshader")
	orbit_ink.render_priority = -1
	penumbra.material_override = orbit_ink
	penumbra.visible = not reduced
	streams = place(self,stream_mesh(),Vector3.ZERO,ICE)
	stream_ink.shader = preload("res://game/art/astral_stream.gdshader")
	streams.material_override = stream_ink
	add_child(rubble)
	for i in 12:
		facet(rubble,Vector3.ZERO,[-0.20,0.05,-0.11,0.15,0.19,0.07,0.14,-0.11,-0.07,-0.13],
			0.092,STONE_COLORS.knight[i%3])
	for i in 20:
		var root := joint(self,Vector3.ZERO)
		var ring := hoop(root,Vector3.ZERO,1,0.026,ICE)
		circle = ring.mesh
		var glyph := ShaderMaterial.new()
		glyph.shader = preload("res://game/art/impact.gdshader")
		var spray := place(root,sparks,Vector3.ZERO,SUN)
		var streaks := ShaderMaterial.new()
		streaks.shader = preload("res://game/art/sparks.gdshader")
		spray.material_override = streaks
		var bits := []
		for j in 8:
			bits.append(shard(root,Vector3.ZERO,0.046,0.34,ICE))
		pool.append({"root":root,"ring":ring,"glyph":glyph,"bits":bits,"spray":spray,
			"life":0.0,"max":0.5,"size":1.0,"id":""})
	build_technique_fx()
	clear_fx()

func build_technique_fx():
	# 1. Traveling 3D Crescent Moon Slash Wave (Nguyệt Trảm)
	add_child(moon_wave)
	var m_plane := PlaneMesh.new()
	m_plane.size = Vector2(3.3,2.5)
	var m_arc := place(moon_wave,m_plane,Vector3.UP*0.95,ICE)
	m_arc.basis = Basis(Vector3.BACK,0.34)*Basis(Vector3.RIGHT,PI*0.5)
	moon_ink.shader = preload("res://game/art/impact.gdshader")
	moon_ink.set_shader_parameter("motif",Mark.CRESCENT)
	m_arc.material_override = moon_ink
	var m_fin := facet(moon_wave,Vector3(0,0.95,0),[-1.15,-0.32,-0.55,0.42,0.0,0.72,0.55,0.42,1.15,-0.32,0.0,0.18],0.065,ICE)
	m_fin.rotation.x = 0.25
	moon_light.light_color = Color("6ef5ff")
	moon_light.omni_range = 4.2
	moon_light.omni_attenuation = 1.4
	moon_light.shadow_enabled = false
	moon_light.position = Vector3.UP*0.85
	moon_wave.add_child(moon_light)

	# 2. Towering 3D Celestial Starfall Pillar & Ground Astrolabe (Thiên Ấn)
	add_child(star_pillar)
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.92
	cyl.height = 10.5
	cyl.radial_segments = 20
	cyl.cap_top = false
	cyl.cap_bottom = false
	var col_mesh := place(star_pillar,cyl,Vector3(0,5.25,0),SUN)
	star_beam_ink.shader = preload("res://game/art/prism_beam.gdshader")
	star_beam_ink.set_shader_parameter("beam_color",Vector3(1.0,0.82,0.42))
	star_beam_ink.set_shader_parameter("core_color",Vector3(0.68,0.98,1.0))
	col_mesh.material_override = star_beam_ink
	col_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cyl_out := CylinderMesh.new()
	cyl_out.top_radius = 1.35
	cyl_out.bottom_radius = 1.68
	cyl_out.height = 10.2
	cyl_out.radial_segments = 24
	cyl_out.cap_top = false
	cyl_out.cap_bottom = false
	var star_shell := place(star_pillar,cyl_out,Vector3(0,5.1,0),SUN)
	star_shell.material_override = spectacle.make_vortex_mat(Color("fff6cc"),Color("ffc947"),Color("1a1004"),1,5.5,6.0,1.7)
	star_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s_disc := PlaneMesh.new()
	s_disc.size = Vector2(3.8,3.8)
	var floor_sigil := place(star_pillar,s_disc,Vector3.UP*0.06,SUN)
	star_ring_ink.shader = preload("res://game/art/penumbra.gdshader")
	floor_sigil.material_override = star_ring_ink

	# 3. Orbiting 3-Petal 3D Solar Aegis Shields (Nhật Giáp)
	add_child(aegis_ring)
	aegis_crystal_ink.shader = preload("res://game/art/ice_crystal.gdshader")
	aegis_crystal_ink.set_shader_parameter("rime_tint",0.72)
	var orbit_hoop := hoop(aegis_ring,Vector3.ZERO,1.06,0.014,SUN)
	orbit_hoop.rotation.x = PI*0.5
	for i in 3:
		var ang := TAU*float(i)/3.0
		var piv := joint(aegis_ring,Vector3(cos(ang)*1.08,0.0,sin(ang)*1.08))
		piv.rotation.y = -ang+PI*0.5
		var petal := shard(piv,Vector3.ZERO,0.16,0.62,SUN)
		petal.material_override = aegis_crystal_ink
		petal.rotation.z = 0.25

	# 4. Twin Helical Dragon Ribbons attached to moon_wave for Long Hồn
	dragon_helix = joint(moon_wave,Vector3(0,0.95,0))
	for s in [-1.0,1.0]:
		var head_s := shard(dragon_helix,Vector3(s*0.62,0,-0.45),0.22,1.15,SUN if s>0 else ICE)
		head_s.rotation.x = -PI*0.5
		hoop(dragon_helix,Vector3(0,0,0.35*s),0.68,0.032,SUN if s>0 else ICE)
	dragon_helix.hide()

	# 5. 9-Blade Floating 3D Astral Sword Rain (Vạn Kiếm)
	add_child(sword_rain)
	for i in 9:
		var holder := joint(sword_rain,Vector3.ZERO)
		var b_mesh := shard(holder,Vector3.ZERO,0.085,1.28,ICE if i%2==0 else SUN)
		b_mesh.material_override = aegis_crystal_ink
		hoop(holder,Vector3(0,-0.32,0),0.16,0.016,SUN).rotation.x = PI*0.5

	# 6. 3D Burning Eclipse Meteor Sphere (Thiên Thạch)
	add_child(meteor_rig)
	var sph := SphereMesh.new()
	sph.radius = 0.72
	sph.height = 1.44
	sph.radial_segments = 18
	sph.rings = 10
	var core_m := place(meteor_rig,sph,Vector3.ZERO,HOT)
	core_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m_aura := SphereMesh.new()
	m_aura.radius = 1.18
	m_aura.height = 2.36
	m_aura.radial_segments = 20
	m_aura.rings = 12
	var m_shell := place(meteor_rig,m_aura,Vector3.ZERO,HOT)
	m_shell.material_override = spectacle.make_vortex_mat(Color("fff2b8"),Color("ff5210"),Color("240402"),0,5.2,6.4,1.8)
	m_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for r_i in 2:
		var m_ring := hoop(meteor_rig,Vector3.ZERO,1.05+r_i*0.26,0.045,SUN if r_i==0 else HOT)
		m_ring.rotation = Vector3(0.55+r_i*0.7,0.4*r_i,0)

	# 7. 3D Chrono-Stasis Astrolabe Dome (Thời Không)
	add_child(chrono_dome)
	for r_i in 3:
		var c_ring := hoop(chrono_dome,Vector3.UP*1.15,1.85,0.024,ICE if r_i!=1 else SUN)
		c_ring.rotation = Vector3(r_i*0.52,r_i*0.65,0.35*r_i)
	var c_sph := SphereMesh.new()
	c_sph.radius = 2.05
	c_sph.height = 4.10
	c_sph.radial_segments = 22
	c_sph.rings = 12
	var c_shell := place(chrono_dome,c_sph,Vector3.UP*1.25,ICE)
	c_shell.material_override = spectacle.make_vortex_mat(Color("ece8ff"),Color("8878ff"),Color("080a24"),2,3.4,2.8,2.2)
	c_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dome_disc := PlaneMesh.new()
	dome_disc.size = Vector2(4.0,4.0)
	var d_floor := place(chrono_dome,dome_disc,Vector3.UP*0.05,ICE)
	d_floor.material_override = star_ring_ink

	# 8. 16-Spike 3D Glacial Ice-Crystal Nova (Băng Hà — Ảnh 3b!)
	add_child(frost_nova_rig)
	var f_mist_p := PlaneMesh.new()
	f_mist_p.size = Vector2(6.4,6.4)
	var f_mist := place(frost_nova_rig,f_mist_p,Vector3.UP*0.14,ICE)
	f_mist.material_override = spectacle.make_vortex_mat(Color("f2ffff"),Color("6ef2ff"),Color("071a33"),3,4.2,4.0,1.6)
	f_mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 16:
		var inner_r:bool = i<6
		var ang := TAU*float(i if inner_r else i-6)/(6.0 if inner_r else 10.0)
		var rad := 0.85 if inner_r else 1.85
		var sp_holder := joint(frost_nova_rig,Vector3(cos(ang)*rad,0.0,sin(ang)*rad))
		sp_holder.rotation = Vector3(0.0,-ang,0.0)
		var ice_sp := shard(sp_holder,Vector3(0,0.65,0),0.18 if inner_r else 0.15,1.65 if inner_r else 1.32,ICE)
		ice_sp.material_override = aegis_crystal_ink
		ice_sp.rotation.z = -0.34 if inner_r else -0.52

	# 9. 3D Electric Thunder-Cage Dome (Lôi Ngục — Ảnh 3 top-right!)
	add_child(thunder_cage_rig)
	var tc_sph := SphereMesh.new()
	tc_sph.radius = 2.05
	tc_sph.height = 4.10
	tc_sph.radial_segments = 22
	tc_sph.rings = 12
	var tc_dome := place(thunder_cage_rig,tc_sph,Vector3.UP*1.35,"+8cf6ff")
	tc_dome.material_override = spectacle.make_vortex_mat(Color("f0fcff"),Color("a26bff"),Color("0b0622"),4,5.0,6.0,2.0)
	tc_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 6:
		var ang := TAU*float(i)/6.0
		var bolt_p := joint(thunder_cage_rig,Vector3(cos(ang)*1.55,1.15,sin(ang)*1.55))
		bolt_p.rotation = Vector3(0.18*sin(i),-ang,0.22)
		shard(bolt_p,Vector3.ZERO,0.09,2.35,"+8cf6ff" if i%2==0 else "+c775ff")
	for r_i in 2:
		var el_ring := hoop(thunder_cage_rig,Vector3.UP*(0.75+r_i*0.85),1.68,0.028,"+7df9ff" if r_i==0 else "+cf78ff")
		el_ring.rotation.x = PI*0.5+0.32*(r_i*2-1)

	# 10. Towering 3D Helical Fire Tornado Vortex (Viêm Quyển — Ảnh 3c!)
	add_child(fire_vortex_rig)
	var fv_cyl := CylinderMesh.new()
	fv_cyl.top_radius = 1.65
	fv_cyl.bottom_radius = 0.58
	fv_cyl.height = 6.2
	fv_cyl.radial_segments = 24
	fv_cyl.cap_top = false
	fv_cyl.cap_bottom = false
	var fv_core := place(fire_vortex_rig,fv_cyl,Vector3(0,3.1,0),HOT)
	fv_core.material_override = spectacle.make_vortex_mat(Color("fff6c4"),Color("ff5c10"),Color("260402"),0,6.5,6.8,1.6)
	fv_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fv_out := CylinderMesh.new()
	fv_out.top_radius = 2.45
	fv_out.bottom_radius = 1.05
	fv_out.height = 5.4
	fv_out.radial_segments = 24
	fv_out.cap_top = false
	fv_out.cap_bottom = false
	var fv_outer := place(fire_vortex_rig,fv_out,Vector3(0,2.7,0),SUN)
	fv_outer.material_override = spectacle.make_vortex_mat(Color("ffda73"),Color("ff3d0a"),Color("1a0302"),0,-5.2,5.6,1.9)
	fv_outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for r_i in 4:
		var f_ring := hoop(fire_vortex_rig,Vector3(0,0.65+r_i*1.25,0),0.92+r_i*0.32,0.055,SUN if r_i%2==0 else HOT)
		f_ring.rotation = Vector3(PI*0.5+0.18,0,0.16*r_i)

	# 11. 3D Star-Constellation Winged Summon (Tinh Đồ — Ảnh 3 bottom-right!)
	add_child(constellation_rig)
	for s in [-1.0,1.0]:
		var pts := [Vector3(s*0.35,0.2,0),Vector3(s*0.95,0.75,-0.12),Vector3(s*1.65,1.25,-0.22),Vector3(s*2.15,0.85,-0.15),Vector3(s*1.35,0.32,-0.08)]
		for p_i in pts.size():
			shard(constellation_rig,pts[p_i],0.075,0.20,SUN if p_i%2==0 else ICE)
			if p_i>0:
				var seg_mid:Vector3 = pts[p_i-1].lerp(pts[p_i],0.5)
				var seg_len:float = pts[p_i-1].distance_to(pts[p_i])
				var ln := column(constellation_rig,seg_mid,0.016,0.016,seg_len,ICE,6)
				ln.look_at_from_position(seg_mid,pts[p_i],Vector3.UP)
				ln.rotate_object_local(Vector3.RIGHT,PI*0.5)

	# 12. Video Signature Double Concentric Golden Parry Shockwave Rings (Frames #16, #25, #49!)
	# Pure amber-gold (+ffaa22, B=0.13) keeps RGB>=0.95 glare pixels at zero while looking blazing gold!
	add_child(parry_halo_rig)
	hoop(parry_halo_rig,Vector3.ZERO,1.18,0.028,"+ffb024")
	hoop(parry_halo_rig,Vector3.ZERO,0.78,0.018,"+ff8818")
	parry_halo_rig.hide()

	# 13. Video Frame #68 Crimson-Obsidian Spatial Floor Lightning Scar on Riposte / Heavy Strike
	add_child(riposte_scar)
	for k in 5:
		var z_off := -1.6+float(k)*0.82
		var x_zig := (0.16 if k%2==0 else -0.16)
		var seg := block(riposte_scar,Vector3(x_zig,0.035,z_off),Vector3(0.11,0.02,0.92),"+ff1f4b" if k%2==0 else "120818")
		seg.rotation.y = 0.28 if k%2==0 else -0.28
	riposte_scar.hide()

	# 14. 3D Astral Phantom Afterimage Clone (Ảnh 2 & Video Frame #88!)
	add_child(phantom_clone)
	column(phantom_clone,Vector3(0,0.98,0),0.24,0.16,1.15,"+b05cff",8)
	shard(phantom_clone,Vector3(0,1.66,0),0.15,0.34,"+70f5ff")
	for s in [-1.0,1.0]:
		var tail_c := shard(phantom_clone,Vector3(s*0.22,0.55,0.18),0.14,0.88,"+9e4fff")
		tail_c.rotation = Vector3(0.38,0,s*0.25)
	phantom_clone.hide()

	# 15. Acheron 7-Rift Reality Glass-Shatter Domain (18 · Hư Không Trảm!)
	add_child(dim_rift_rig)
	for i in 7:
		var ang := TAU*float(i)/7.0
		var slash_n := joint(dim_rift_rig,Vector3(cos(ang)*0.65,1.25+0.35*sin(i*2.1),sin(ang)*0.65))
		slash_n.rotation = Vector3(0.65*cos(i*1.7),ang,0.72*sin(i*2.3))
		shard(slash_n,Vector3.ZERO,0.065,4.25,"+ff1e56" if i%2==0 else "+d670ff")
		shard(slash_n,Vector3(0.18,0,0),0.22,0.55,"+fff0f6")
	dim_rift_rig.hide()

	# 16. 3D Event-Horizon Black Hole Accretion Sphere (19 · Hố Đen Tinh Cầu!)
	add_child(blackhole_rig)
	var bh_sph := SphereMesh.new()
	bh_sph.radius = 0.92
	bh_sph.height = 1.84
	bh_sph.radial_segments = 20
	bh_sph.rings = 12
	var bh_core := place(blackhole_rig,bh_sph,Vector3.ZERO,"06030d")
	bh_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bh_disk_pl := PlaneMesh.new()
	bh_disk_pl.size = Vector2(5.6,5.6)
	var bh_disk := place(blackhole_rig,bh_disk_pl,Vector3.ZERO,"+ff9d3b")
	bh_disk.rotation = Vector3(0.45,0.0,0.22)
	bh_disk.material_override = spectacle.make_vortex_mat(Color("ffe8a6"),Color("c454ff"),Color("0a0214"),3,6.4,5.4,1.5)
	bh_disk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(blackhole_rig,Vector3.ZERO,1.58,0.085,"+ff9d3b").rotation = Vector3(0.45,0.0,0.22)
	hoop(blackhole_rig,Vector3.ZERO,2.15,0.042,"+c46bff").rotation = Vector3(0.45,0.0,0.22)
	hoop(blackhole_rig,Vector3.ZERO,1.12,0.036,"+7af7ff").rotation = Vector3(PI*0.5-0.2,0.3,0)
	blackhole_rig.hide()

	# 17. 6-Portal Golden Sky-Lance Bombardment Array (20 · Thiên Phạt Thần Thương!)
	add_child(gate_lances_rig)
	for i in 6:
		var portal_n := joint(gate_lances_rig,Vector3.ZERO)
		hoop(portal_n,Vector3.ZERO,0.46,0.028,"+ffd65e").rotation.x = PI*0.5
		var lance_b := shard(portal_n,Vector3(0,-0.65,0),0.095,1.85,"+ffe380")
		lance_b.rotation.z = PI
	gate_lances_rig.hide()

	# 18. Homing Mid-Air Flight Star-Feather Bolt (Ngự Không!)
	add_child(flight_bolt_rig)
	for s in [-1.0,1.0]:
		var fb := shard(flight_bolt_rig,Vector3(float(s)*0.22,0,0),0.075,0.95,"+7cf8ff" if s>0 else "+ffe082")
		fb.rotation.x = -PI*0.5
	flight_bolt_rig.hide()

	# 19. 8 Hero-Exclusive 3D Cinematic Ultimate Domain Monuments (Q — Chiêu Cuối Độc Quyền!)
	add_child(ult_domain_rig)
	build_ult_domains()
	ult_domain_rig.hide()

func build_ult_domains():
	# Child 0: Tinh Vệ — Orbital Solar Astrolabe Crown
	var u0 := joint(ult_domain_rig,Vector3.ZERO)
	hoop(u0,Vector3.UP*2.2,3.2,0.045,SUN)
	u0.hide()
	# Child 1: Huyết Kiếm — Colossal Crimson Blood-Moon Torii Ring & 8 Giant Blood Blades
	var u1 := joint(ult_domain_rig,Vector3.ZERO)
	hoop(u1,Vector3.UP*2.6,3.8,0.08,"+ff1e48").rotation.x = PI*0.5
	for i in 8:
		var a := TAU*float(i)/8.0
		var b := joint(u1,Vector3(cos(a)*2.8,1.5+0.4*(i%2),sin(a)*2.8))
		b.rotation = Vector3(0.55,-a,0.4)
		shard(b,Vector3.ZERO,0.14,3.4,"+ff2452")
	u1.hide()
	# Child 2: Thiên Vũ — Colossal 7.5 m Golden Valkyrie Sky-Judgment Spear & Triple Halo
	var u2 := joint(ult_domain_rig,Vector3.ZERO)
	for r_i in 3:
		hoop(u2,Vector3.UP*(4.6-r_i*1.2),2.8-r_i*0.55,0.055,"+ffd966")
	shard(u2,Vector3.UP*3.6,0.38,6.8,"+ffe680").rotation.z = PI
	u2.hide()
	# Child 3: Ảnh Sát — Dimensional Glass-Shatter Void Prism Dome (12 Floating Shards + X-Rift)
	var u3 := joint(ult_domain_rig,Vector3.ZERO)
	for i in 12:
		var a := TAU*float(i)/12.0
		var sh := shard(u3,Vector3(cos(a)*3.1,1.2+(i%3)*0.9,sin(a)*3.1),0.36,1.45,"+d47aff" if i%2==0 else "+78f6ff")
		sh.rotation = Vector3(0.4*i,a,0.5*i)
	for s in [-1.0,1.0]:
		shard(u3,Vector3.UP*1.6,0.12,5.6,"+ff2e7e").rotation.z = float(s)*0.78
	u3.hide()
	# Child 4: Băng Nguyệt — Giant 12-Petal 3D Glacial Ice-Lotus Abyss Crown
	var u4 := joint(ult_domain_rig,Vector3.ZERO)
	for i in 12:
		var a := TAU*float(i)/12.0
		var pet := joint(u4,Vector3(cos(a)*2.35,0.2,sin(a)*2.35))
		pet.rotation = Vector3(0,-a,0)
		var cr := shard(pet,Vector3(0,1.25,0),0.34,2.85,ICE)
		cr.material_override = aegis_crystal_ink
		cr.rotation.z = -0.46
	hoop(u4,Vector3.UP*0.18,3.25,0.045,ICE)
	u4.hide()
	# Child 5: Viêm Vương — Colossal Blazing Sun-Phoenix Wingspan (7.6 m) & Twin Flame Columns
	var u5 := joint(ult_domain_rig,Vector3.ZERO)
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		for k in 4:
			var pw := joint(u5,Vector3(sf*(0.8+k*0.65),1.8+k*0.35,0))
			pw.rotation.z = -sf*(0.48+k*0.22)
			shard(pw,Vector3(0,1.1,0),0.24,2.8-k*0.28,"+ff6e1f" if k%2==0 else "+ffd24d")
	hoop(u5,Vector3.UP*2.2,2.95,0.075,"+ff8824").rotation.x = PI*0.5
	u5.hide()
	# Child 6: Thiên Dực — 6 Towering Celestial Starlight Judgment Pillars Encircling Domain
	var u6 := joint(ult_domain_rig,Vector3.ZERO)
	for i in 6:
		var a := TAU*float(i)/6.0
		var col_p := column(u6,Vector3(cos(a)*3.2,4.2,sin(a)*3.2),0.24,0.36,8.4,"+7ef9ff" if i%2==0 else "+ffe68a",10)
		col_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(u6,Vector3.UP*3.2,3.4,0.055,"+ffe68a")
	u6.hide()
	# Child 7: Ma Hoàng — Colossal Pitch-Black Singularity Eclipse Sun & Crimson Accretion Rings
	var u7 := joint(ult_domain_rig,Vector3.ZERO)
	var b_sun := SphereMesh.new()
	b_sun.radius = 1.35
	b_sun.height = 2.70
	place(u7,b_sun,Vector3.UP*3.4,"07030c").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(u7,Vector3.UP*3.4,2.25,0.095,"+ff1a4b").rotation = Vector3(0.52,0,0.28)
	hoop(u7,Vector3.UP*3.4,2.85,0.048,"+c95cff").rotation = Vector3(-0.44,0.3,0)
	u7.hide()

	# 17. Heavy 3D Anime Cross-Slash Hit-Impact Flare + Anamorphic Flash + Shockwave Ring (every landed attack!)
	add_child(hit_cross_rig)
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var blade_x := shard(hit_cross_rig,Vector3.ZERO,0.11,2.85,ICE if s>0 else SUN)
		blade_x.rotation = Vector3(0.0,0.0,sf*0.64)
		blade_x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var h_flare := shard(hit_cross_rig,Vector3.ZERO,0.06,3.55,"+fff7e6")
	h_flare.rotation = Vector3(0.0,0.0,PI*0.5)
	h_flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var h_ring := hoop(hit_cross_rig,Vector3.ZERO,1.08,0.042,SUN)
	h_ring.rotation.x = PI*0.5
	var h_ring2 := hoop(hit_cross_rig,Vector3.ZERO,0.68,0.022,ICE)
	h_ring2.rotation = Vector3(0.55,0.25,0.4)
	hit_cross_rig.hide()

func clear_fx():
	bounce.hide()
	flash = null
	fracture.hide()
	levitating = false
	rubble.hide()
	for item in pool:
		item.life = 0
		item.root.visible = false
	warning.hide()
	gathering.hide()
	streams.hide()
	cut.hide()
	seal_mark = null
	seal_transit = false
	seal_gem.hide()
	moon_wave.hide()
	star_pillar.hide()
	aegis_ring.hide()
	sword_rain.hide()
	meteor_rig.hide()
	chrono_dome.hide()
	frost_nova_rig.hide()
	thunder_cage_rig.hide()
	fire_vortex_rig.hide()
	constellation_rig.hide()
	parry_halo_rig.hide()
	hit_cross_rig.hide()
	hit_cross_age = -1.0
	parry_shock_age = -1.0
	riposte_scar.hide()
	riposte_scar_age = -1.0
	phantom_clone.hide()
	dim_rift_rig.hide()
	blackhole_rig.hide()
	gate_lances_rig.hide()
	flight_bolt_rig.hide()
	destruction.clear()
	ult_domain_rig.hide()
	spectacle.clear()

func seal_age(d) -> int:
	if not seal_mark or d.echoes.is_empty() or d.echoes.size()!=seal_count or d.outcome!="": return -1
	var age:int = d.ticks-seal_tick
	return age if age<28 else -1

func seal_point(age:float) -> Vector3:
	var t := clampf(age/CATCH_TICK,0.0,1.0)
	# Follow the actual edge to the wrist, even when the blade tilts.
	return seal_mark.global_position.lerp(seal_hand,t)

func phase_stones(d):
	# The phase clock stops in hit stop. Never start a new flight on a preset change.
	levitating = d.state=="shift" and d.outcome=="" and d.left>9
	rubble.visible = levitating and not reduced
	if not levitating: return
	rubble.position = d.boss
	var time:float = (d.duration-d.left)/60.0
	var foot:Vector3 = d.ground(d.hero)
	var palette:Array = STONE_COLORS.get(d.encounter.id,STONE_COLORS.knight)
	for i in rubble.get_child_count():
		var stone:MeshInstance3D = rubble.get_child(i)
		var a := i*2.39996
		var axis := Vector3(cos(a),0,sin(a))
		var peak := 0.95+0.45*sin(i*1.94)
		var t := time-0.022*(i%6)
		var fall := maxf(t-0.62-0.042*(i%3),0.0)
		var lift := smoothstep(0.0,0.46,t)
		var height := peak*lift-0.5*13.5*fall*fall
		var offset := axis*(1.62+0.48*(i%5)-0.27*lift)
		var point:Vector3 = d.boss+offset
		var clearance := smoothstep(0.64,1.12,point.distance_to(foot))
		stone.visible = height>0 and point.length()<d.radius-0.36 and clearance>0
		if not stone.visible: continue
		var size := (0.52+0.23*(i%5))*smoothstep(0.0,0.14,height)*clearance
		stone.position = offset+Vector3.UP*(height+0.1*size)
		stone.scale = Vector3.ONE*maxf(0.001,size)
		stone.rotation = Vector3(1.57+t*(2.3+cos(a)),-a,t*sin(a)*3.6)
		stone.material_override = ink(palette[i%3])

func sync_pose(d,hero,knight):
	phase_stones(d)
	var ultimate:bool = d.action=="totality"
	var tech_stream:bool = d.action in ["tech_star","tech_flurry","tech_upper","tech_rain","tech_dragon","tech_soar","tech_dimslash","tech_blackhole","tech_gatelances","tech_water","tech_nova","tech_smite","tech_blossom","tech_earth","tech_wind","tech_nature","tech_dual"]
	streams.visible = not reduced and d.outcome=="" and (ultimate or ((d.action in d.WeaponSpec.ARTS or tech_stream) and d.state!="wind"))
	if streams.visible:
		var strike:float = d.TechniqueSpec.timing_for(d.action)[0] if tech_stream else d.attack_data(d.action)[0]
		var after := 18.0 if ultimate else 11.0
		streams.visible = d.age<strike+after
		streams.position = d.hero
		streams.rotation.y = atan2(-d.facing.x,-d.facing.z)
		stream_ink.set_shader_parameter("charge",minf(1.0,d.age/strike))
		stream_ink.set_shader_parameter("release",clampf((d.age-strike)/after,0,1))
		stream_ink.set_shader_parameter("ultimate",ultimate)
		stream_ink.set_shader_parameter("twin",d.weapon==d.WeaponSpec.DUAL)
	# Live 3D Anime Technique Rigs (Nguyệt Trảm wave, Thiên Ấn pillar, Nhật Giáp shields)
	moon_wave.visible = d.tech.proj_ticks>0 and d.outcome==""
	if moon_wave.visible:
		var pt:float = 1.0-float(d.tech.proj_ticks)/float(maxi(1,d.tech.proj_max))
		moon_wave.position = d.tech.proj_pos
		moon_wave.rotation.y = atan2(-d.tech.proj_dir.x,-d.tech.proj_dir.z)
		moon_wave.scale = Vector3.ONE*((1.15+0.42*pt) if d.tech.proj_dragon else (0.88+0.38*pt))
		dragon_helix.visible = d.tech.proj_dragon and not reduced
		if dragon_helix.visible: dragon_helix.rotation.z = float(d.ticks)*0.34
		moon_ink.set_shader_parameter("age",clampf(pt*0.72,0.05,0.88))
		moon_ink.set_shader_parameter("reduced",reduced)
		moon_light.visible = not reduced
		moon_light.light_color = Color("ffd26e" if d.tech.proj_dragon else "6ef5ff")
		moon_light.light_energy = 2.4*(1.0-pt*0.60)
	sword_rain.visible = d.tech.rain_ticks>0 and d.outcome==""
	if sword_rain.visible:
		var rt:float = 1.0-float(d.tech.rain_ticks)/float(maxi(1,d.tech.rain_max))
		sword_rain.position = Vector3.ZERO
		var dir_r:Vector3 = (d.tech.rain_pos-d.tech.rain_from).normalized()
		if dir_r.is_zero_approx(): dir_r = Vector3.FORWARD
		var right_r := Vector3(-dir_r.z,0,dir_r.x)
		for b_i in sword_rain.get_child_count():
			var blade_n:Node3D = sword_rain.get_child(b_i)
			var arch_a := lerpf(-1.15,1.15,float(b_i)/8.0)
			var start_p:Vector3 = d.tech.rain_from+Vector3.UP*(2.35+0.75*cos(arch_a))+right_r*(sin(arch_a)*1.75)-dir_r*0.65
			var end_p:Vector3 = d.tech.rain_pos+right_r*(sin(arch_a)*0.85)+dir_r*(cos(arch_a*2.0)*0.55)+Vector3.UP*0.42
			var delay_b := float(b_i%3)*0.06
			var fly := clampf((rt-0.22-delay_b)/0.24,0.0,1.0)
			blade_n.position = start_p.lerp(end_p,smoothstep(0.0,1.0,fly))
			blade_n.look_at_from_position(blade_n.position,end_p-Vector3.UP*0.5+dir_r*0.05,Vector3.UP)
			blade_n.rotate_object_local(Vector3.RIGHT,-PI*0.5)
			blade_n.scale = Vector3.ONE*(1.0-smoothstep(0.75,1.0,rt))
	# Wave-12A: On wide arenas (>13.5m, non-reduced), hide duplicate legacy Wave 1-6 procedural shell rigs
	# so ONLY the crisp Wave-12 UV-scrolling stylized anime focal VFX read on screen!
	var use_w12_clean:bool = (d.radius > 13.5) and not reduced
	meteor_rig.visible = (not use_w12_clean) and d.tech.meteor_ticks>0 and d.outcome==""
	if meteor_rig.visible:
		var mt:float = 1.0-float(d.tech.meteor_ticks)/float(maxi(1,d.tech.meteor_max))
		var fall_u := clampf(mt/0.46,0.0,1.0)
		var sky_start:Vector3 = d.tech.meteor_pos+Vector3(-2.4,8.6,2.2)
		meteor_rig.position = sky_start.lerp(d.tech.meteor_pos+Vector3.UP*0.55,fall_u*fall_u)
		meteor_rig.rotation = Vector3(float(d.ticks)*0.18,float(d.ticks)*0.24,0)
		var m_fade := 1.0-smoothstep(0.46,0.72,mt)
		meteor_rig.visible = m_fade>0.02
		meteor_rig.scale = Vector3.ONE*maxf(0.05,(0.75+0.55*fall_u)*m_fade)
	chrono_dome.visible = d.tech.chrono_ticks>0 and d.outcome==""
	if chrono_dome.visible:
		var ct:float = 1.0-float(d.tech.chrono_ticks)/float(maxi(1,d.tech.chrono_max))
		chrono_dome.position = d.tech.chrono_pos
		for c_i in 3:
			chrono_dome.get_child(c_i).rotation.y = float(d.ticks)*(0.05 if c_i%2==0 else -0.04)+c_i
		chrono_dome.scale = Vector3.ONE*(1.0-0.25*smoothstep(0.82,1.0,ct))
		star_ring_ink.set_shader_parameter("age",clampf(ct,0.05,0.95))
	frost_nova_rig.visible = (not use_w12_clean) and d.tech.frost_ticks>0 and d.outcome==""
	if frost_nova_rig.visible:
		var ft:float = 1.0-float(d.tech.frost_ticks)/float(maxi(1,d.tech.frost_max))
		frost_nova_rig.position = d.tech.frost_pos
		var burst_s := smoothstep(0.14,0.34,ft)*(1.0-smoothstep(0.74,1.0,ft))
		frost_nova_rig.scale = Vector3(0.55+0.65*burst_s,maxf(0.05,1.25*burst_s),0.55+0.65*burst_s)
	thunder_cage_rig.visible = (not use_w12_clean) and d.tech.thunder_ticks>0 and d.outcome==""
	if thunder_cage_rig.visible:
		var tt:float = 1.0-float(d.tech.thunder_ticks)/float(maxi(1,d.tech.thunder_max))
		thunder_cage_rig.position = d.tech.thunder_pos
		thunder_cage_rig.rotation.y = float(d.ticks)*0.22
		thunder_cage_rig.scale = Vector3.ONE*(1.0-0.35*smoothstep(0.78,1.0,tt))
	fire_vortex_rig.visible = (not use_w12_clean) and d.tech.inferno_ticks>0 and d.outcome==""
	if fire_vortex_rig.visible:
		var it:float = 1.0-float(d.tech.inferno_ticks)/float(maxi(1,d.tech.inferno_max))
		fire_vortex_rig.position = d.tech.inferno_pos
		fire_vortex_rig.rotation.y = float(d.ticks)*0.32
		var iv_s := smoothstep(0.0,0.28,it)*(1.0-smoothstep(0.72,1.0,it))
		fire_vortex_rig.scale = Vector3(0.75+0.55*iv_s,maxf(0.05,0.45+0.75*iv_s),0.75+0.55*iv_s)
	constellation_rig.visible = d.tech.constel_ticks>0 and d.outcome=="" and not reduced
	if constellation_rig.visible:
		var cst:float = 1.0-float(d.tech.constel_ticks)/float(maxi(1,d.tech.constel_max))
		constellation_rig.position = d.hero+Vector3.UP*1.12
		constellation_rig.rotation.y = atan2(-d.facing.x,-d.facing.z)
		constellation_rig.scale = Vector3.ONE*(0.85+0.32*sin(PI*clampf(cst,0.0,1.0)))
	phantom_clone.visible = d.tech.ghost_ticks>0 and d.outcome=="" and not reduced
	if phantom_clone.visible:
		phantom_clone.position = d.tech.ghost_from
		phantom_clone.rotation.y = atan2(-d.facing.x,-d.facing.z)
		phantom_clone.scale = Vector3.ONE*clampf(float(d.tech.ghost_ticks)/18.0,0.1,1.0)
	dim_rift_rig.visible = (not use_w12_clean) and d.tech.dim_ticks>0 and d.outcome=="" and not reduced
	if dim_rift_rig.visible:
		var dt_u:float = 1.0-float(d.tech.dim_ticks)/float(maxi(1,d.tech.dim_max))
		dim_rift_rig.position = d.tech.dim_pos
		dim_rift_rig.rotation.y = float(d.ticks)*0.08
		dim_rift_rig.scale = Vector3.ONE*(0.75+0.65*smoothstep(0.0,0.4,dt_u))*(1.0-smoothstep(0.75,1.0,dt_u))
	blackhole_rig.visible = (not use_w12_clean) and d.tech.blackhole_ticks>0 and d.outcome==""
	if blackhole_rig.visible:
		var bh_u:float = 1.0-float(d.tech.blackhole_ticks)/float(maxi(1,d.tech.blackhole_max))
		blackhole_rig.position = d.tech.blackhole_pos+Vector3.UP*1.95
		blackhole_rig.rotation.y = float(d.ticks)*0.28
		blackhole_rig.scale = Vector3.ONE*(0.55+0.72*sin(PI*clampf(bh_u,0.0,1.0)))
	gate_lances_rig.visible = d.tech.lances_ticks>0 and d.outcome==""
	if gate_lances_rig.visible:
		var gl_u:float = 1.0-float(d.tech.lances_ticks)/float(maxi(1,d.tech.lances_max))
		var dir_g:Vector3 = (d.tech.lances_pos-d.tech.lances_from).normalized()
		if dir_g.is_zero_approx(): dir_g = Vector3.FORWARD
		var right_g := Vector3(-dir_g.z,0,dir_g.x)
		for l_i in gate_lances_rig.get_child_count():
			var pn:Node3D = gate_lances_rig.get_child(l_i)
			var arch_g := lerpf(-1.35,1.35,float(l_i)/5.0)
			var p_start:Vector3 = d.tech.lances_from+Vector3.UP*(2.95+0.65*cos(arch_g))+right_g*(sin(arch_g)*2.25)-dir_g*0.8
			var p_end:Vector3 = d.tech.lances_pos+right_g*(sin(arch_g)*0.95)+Vector3.UP*0.5
			pn.position = p_start
			pn.look_at_from_position(p_start,p_end,Vector3.UP)
			var lance_child:Node3D = pn.get_child(1)
			var launch_w := clampf((gl_u-0.18-float(l_i%3)*0.10)/0.26,0.0,1.0)
			lance_child.position = Vector3(0,0,-launch_w*p_start.distance_to(p_end)*0.82)
			pn.scale = Vector3.ONE*(1.0-smoothstep(0.76,1.0,gl_u))
	flight_bolt_rig.visible = d.tech.flight_bolt_ticks>0 and d.outcome=="" and not reduced
	if flight_bolt_rig.visible:
		var fb_u:float = 1.0-float(d.tech.flight_bolt_ticks)/11.0
		flight_bolt_rig.position = d.tech.flight_bolt_from.lerp(d.tech.flight_bolt_to,fb_u)
		flight_bolt_rig.look_at_from_position(flight_bolt_rig.position,d.tech.flight_bolt_to+Vector3.FORWARD*0.05,Vector3.UP)
	# Wave-12C: Live 3-Beat Weapon Connection (charge aura along Hero blade during skill windup/ult)
	var s_base:Vector3 = d.hero + Vector3.UP * 1.05
	var s_tip:Vector3 = d.hero + Vector3.UP * 1.35 + d.facing * 1.35
	if hero and hero.sword and hero.sword.is_inside_tree():
		s_base = hero.sword.to_global(Vector3.UP * 0.22)
		s_tip = hero.sword.to_global(Vector3.UP * 1.62)
	spectacle.sync_weapon_charge(d, s_base, s_tip)
	# Hero-Exclusive 3D Cinematic Ultimate Domain (active on Q totality when hero_id > 0!)
	spectacle.sync_pose(d)
	var show_ult_dom:bool = d.action=="totality" and d.hero_id>0 and d.outcome=="" and not reduced
	ult_domain_rig.visible = show_ult_dom
	if show_ult_dom:
		var h_idx := clampi(d.hero_id,0,ult_domain_rig.get_child_count()-1)
		var u_prog := clampf(float(d.age)/52.0,0.0,1.0)
		ult_domain_rig.position = d.boss
		ult_domain_rig.rotation.y = float(d.ticks)*0.06
		var dom_s := smoothstep(0.0,0.28,u_prog)*(1.0-smoothstep(0.74,1.0,u_prog))
		ult_domain_rig.scale = Vector3.ONE*maxf(0.05,0.65+0.55*dom_s)
		for c_idx in ult_domain_rig.get_child_count():
			ult_domain_rig.get_child(c_idx).visible = (c_idx==h_idx)
	# Video Signature Pre-Parry Converging Halo & Post-Parry Expanding Double Golden Ring!
	if parry_shock_age>=0.0 and not reduced and d.outcome=="":
		parry_halo_rig.visible = true
		parry_halo_rig.position = parry_shock_pos
		if get_viewport() and get_viewport().get_camera_3d():
			parry_halo_rig.look_at_from_position(parry_shock_pos,get_viewport().get_camera_3d().global_position,Vector3.UP)
			parry_halo_rig.rotate_object_local(Vector3.RIGHT,PI*0.5)
		parry_halo_rig.scale = Vector3.ONE*(0.85+1.15*parry_shock_age)
	elif not reduced and d.outcome=="" and d.state=="wind" and d.left<=15 and d.left>0 and d.move not in ["ring","landing","snow","breath"] and d.caught():
		parry_halo_rig.visible = true
		var c_pt:Vector3 = d.hero.lerp(d.boss,0.38)+Vector3.UP*1.25
		parry_halo_rig.position = c_pt
		if get_viewport() and get_viewport().get_camera_3d():
			parry_halo_rig.look_at_from_position(c_pt,get_viewport().get_camera_3d().global_position,Vector3.UP)
			parry_halo_rig.rotate_object_local(Vector3.RIGHT,PI*0.5)
		var shrink_u:float = float(d.left)/15.0
		parry_halo_rig.get_child(0).scale = Vector3.ONE*(0.42+0.62*shrink_u)
		parry_halo_rig.get_child(1).scale = Vector3.ONE*0.42
		parry_halo_rig.scale = Vector3.ONE
	else:
		parry_halo_rig.visible = false
		parry_halo_rig.get_child(0).scale = Vector3.ONE
		parry_halo_rig.get_child(1).scale = Vector3.ONE
	star_pillar.visible = (not use_w12_clean) and d.tech.star_ticks>0 and d.outcome==""
	if star_pillar.visible:
		var st:float = 1.0-float(d.tech.star_ticks)/float(maxi(1,d.tech.star_max))
		star_pillar.position = d.tech.star_pos
		star_pillar.rotation.y = float(d.ticks)*0.09
		var beam_w := smoothstep(0.28,0.44,st)*(1.0-smoothstep(0.62,1.0,st))
		star_pillar.get_child(0).visible = beam_w>0.02 and not reduced
		star_pillar.get_child(0).scale = Vector3(0.45+0.85*beam_w,1.0,0.45+0.85*beam_w)
		star_ring_ink.set_shader_parameter("age",clampf(st,0.0,1.0))
	aegis_ring.visible = d.tech.aegis_ticks>0 and d.outcome==""
	if aegis_ring.visible:
		aegis_ring.position = d.hero+Vector3.UP*1.02
		aegis_ring.rotation.y = float(d.ticks)*0.075
		var pulse_s := 0.94+0.06*sin(float(d.ticks)*0.16)
		aegis_ring.scale = Vector3.ONE*pulse_s
		aegis_crystal_ink.set_shader_parameter("growth",1.0)
		aegis_crystal_ink.set_shader_parameter("pulse",0.65)
	var impact:int = d.ATTACKS.totality[0]
	gathering.visible = d.action=="totality" and d.age<impact and d.outcome==""
	if gathering.visible:
		gathering.position = d.boss+Vector3.UP*2.08
		gathering.basis = Basis(Vector3.UP,atan2(-d.facing.x,-d.facing.z))*Basis(Vector3.BACK,0.37)*Basis(Vector3.RIGHT,PI/2)
		gathering.scale = Vector3(4.2,1,4.2)
		gather_ink.set_shader_parameter("age",float(d.age)/impact)
		orbit_ink.set_shader_parameter("age",float(d.age)/impact)
	# Anchor the flash once, before recoil. Keep the default position for
	# area attacks, dodges and guards without a matched pair of blades.
	if seal_mark and seal_tick==d.ticks and d.parry_open and not hero.dual and d.move in ["cleave","lance","twin","return"]:
		var pair := Geometry3D.get_closest_points_between_segments(
			hero.sword.to_global(Vector3.UP*0.33),hero.sword.to_global(Vector3.UP*1.56),
			knight.sword.to_global(Vector3.UP*0.33),knight.sword.to_global(Vector3.UP*1.92))
		if pair[0].distance_to(pair[1])<0.05:
			seal_mark.global_position = pair[0].lerp(pair[1],0.5)
	var age := seal_age(d)
	# Cache the catch point before the first possible counter moves the wrist.
	# Only this transfer advances during hit stop, with no change to the pose.
	if age>=0 and age<=CATCH_TICK:
		seal_hand = hero.star.joints.grip_R.global_position
		seal_gem.global_position = seal_point(age)
		seal_gem.rotation.y = hero.rotation.y+PI*float(age)/CATCH_TICK
	seal_transit = age>0 and age<=CATCH_TICK
	seal_gem.visible = not reduced and seal_transit

func warn(d):
	# The glass floor draws the two segments as one continuous warning.
	warning.visible = d.state=="wind" and d.outcome=="" and d.move!="prism"
	if not warning.visible: return
	var v:Vector3 = d.end-d.origin
	var half_length := v.length()*0.5
	var radius:float = d.width+d.HERO_RADIUS
	var cone:bool = d.move=="breath"
	if cone:
		radius = d.moves[d.move].reach+d.HERO_RADIUS
		warning_ink.set_shader_parameter("direction",Vector2(d.face.x,d.face.z))
		warning_ink.set_shader_parameter("origin",Vector2(d.origin.x,d.origin.z))
		warning_ink.set_shader_parameter("padding",d.HERO_RADIUS)
	warning_ink.set_shader_parameter("cone_sine",d.width/d.moves[d.move].reach if cone else 0.0)
	var pad := radius+WARNING_BORDER
	var extent := Vector2(pad,half_length+pad)*2.0
	warning.position = (d.origin+d.end)*0.5+Vector3.UP*0.045
	warning.rotation.y = atan2(v.x,v.z) if half_length>0.0 else 0.0
	warning.scale = Vector3(extent.x,1.0,extent.y)
	warning_ink.set_shader_parameter("extent",extent)
	warning_ink.set_shader_parameter("half_length",half_length)
	warning_ink.set_shader_parameter("radius",radius)
	warning_ink.set_shader_parameter("arena_radius",d.radius)
	warning_ink.set_shader_parameter("wave",d.move in ["ring","landing","snow"])
	var prog := clampf(1.0 - float(d.left) / float(maxi(1,d.duration)),0.0,1.0)
	var parry_win := 13 if d.assist else 9
	var can_parry:bool = d.moves.has(d.move) and d.moves[d.move].kind != "circle"
	warning_ink.set_shader_parameter("progress",prog)
	warning_ink.set_shader_parameter("parry_ready",can_parry and d.left <= parry_win)
	warning_ink.set_shader_parameter("reduced",reduced)

func mark(slot:Dictionary,motif:Mark,span:Vector2,tilt:=0.0):
	var ring:MeshInstance3D = slot.ring
	ring.mesh = plane
	ring.material_override = slot.glyph
	# Stand the plane up before slanting the cut in the target's XY plane.
	ring.basis = Basis.IDENTITY if motif==Mark.RUSH else Basis(Vector3.BACK,tilt)*Basis(Vector3.RIGHT,PI/2)
	var trim := 1.0 if motif in [Mark.PARRY,Mark.BLOCK,Mark.RUSH] else 0.74
	ring.scale = Vector3(span.x*trim,1,span.y*trim)
	if motif==Mark.PARRY:
		slot.glyph.shader = preload("res://game/art/parry.gdshader")
	else:
		slot.glyph.shader = preload("res://game/art/impact.gdshader")
		slot.glyph.set_shader_parameter("motif",motif)
		slot.glyph.set_shader_parameter("hostile",slot.id=="strike")

func burst(e,d):
	if e.id in ["warn","hint"] or (e.id=="strike" and d.move=="prism"): return
	# The breaking halo carries the final impact, including a lethal Q.
	if d.outcome=="won" and e.id in ["totality","hit"]: return
	var slot:Dictionary = pool[cursor]
	cursor = (cursor+1)%pool.size()
	var root:Node3D = slot.root
	if root==seal_mark: seal_mark = null
	root.visible = true
	root.position = e.pos+Vector3.UP*(0.12 if e.id in ["dash","jump","quake"] else 1.03)
	root.rotation = Vector3(0,atan2(-e.dir.x,-e.dir.z),0)
	slot.id = e.id
	slot.max = 0.27 if reduced else (0.72 if e.id in ["totality","shift","finish","echo"] else 0.34)
	slot.size = 1.0
	var ring:MeshInstance3D = slot.ring
	ring.visible = true
	ring.mesh = circle
	var tint := ICE
	match e.id:
		"quake":
			slot.size = d.width
			tint = HOT
			if d.move in ["ring","landing"]:
				fracture.strike(e.pos,d.width,d.radius,slot.max,d.furnace!=null)
				if d.move=="ring": slot.id = "ring"
			elif d.move=="breath":
				# Carry the burst down the locked fan, not out in a full ring.
				slot.id = "breath"
				slot.size = d.moves.breath.reach
				slot.sine = d.width/slot.size
				slot.max = 0.24
				ring.visible = false
		"strike":
			# Stop before the nine-tick link ends, even with the second swing queued.
			slot.max = 0.14
			root.position = (d.origin+d.end)*0.5+Vector3.UP*0.84
			tint = HOT
			if d.move in ["lance","swoop"]:
				mark(slot,Mark.RUSH,Vector2(d.width*2.0,d.origin.distance_to(d.end)))
			else:
				mark(slot,Mark.SWEEP,Vector2(d.width*2.0,1.23),-0.31 if d.move=="return" else 0.31)
		"parry","perfect":
			tint = SUN
			seal_mark = root
			seal_tick = d.ticks
			seal_count = d.echoes.size()
			root.rotation.y = atan2(-d.facing.x,-d.facing.z)
			root.position += d.facing*0.68+Vector3.UP*0.51
			mark(slot,Mark.PARRY,Vector2(2.48,1.86))
			if d.hero_id!=0 or d.weapon>1 or d.encounter.map_theme>0:
				parry_shock_age = 0.0
				parry_shock_pos = root.position
		"hit","hurt","break":
			tint = HOT if e.id=="hurt" else SUN
			ring.visible = false
			slot.size = 1.65 if e.id=="break" else 0.87
			if e.id=="hurt" and d.guard and d.action!="hurt":
				tint = ICE
				ring.visible = true
				root.position += d.facing*0.55+Vector3.UP*0.25
				root.rotation.y = atan2(-d.facing.x,-d.facing.z)
				mark(slot,Mark.BLOCK,Vector2(1.94,1.7))
			# A pillar can also break on the same heavy hit that staggers its owner.
			if e.id=="break" and d.state=="break" and e.pos==d.boss:
				ring.visible = true
				slot.max = 0.30 if reduced else 0.46
				root.position += Vector3.UP*0.46-d.toward()*0.46
				mark(slot,Mark.ARMOR,Vector2(2.86,2.28))
				slot.glyph.set_shader_parameter("totality_break",d.action=="totality")
			if e.id=="hit":
				root.position += Vector3.UP*0.5-e.dir*0.39
				if not reduced:
					hit_cross_age = 0.0
					hit_cross_heavy = d.action in ["heavy","plunge","light3","counter","echo"] or d.action in d.WeaponSpec.ARTS or d.TechniqueSpec.is_tech_action(d.action)
					hit_cross_rig.position = d.boss+Vector3.UP*1.12-e.dir*0.42
					hit_cross_rig.rotation = Vector3(0.0,atan2(-e.dir.x,-e.dir.z),float((d.landed*37)%11-5)*0.11)
					hit_cross_rig.show()
		"shift": tint = HOT
		"heal": tint = SUN
		"skill":
			if e.action in d.WeaponSpec.ARTS:
				slot.max = d.attack_data(e.action)[0]/60.0
				slot.size = 0.54
				root.position += Vector3.UP*0.22
				mark(slot,Mark.GATHER,Vector2(2.32,2.32),0.31)
			else:
				slot.size = 1.12
				mark(slot,Mark.ECHO,Vector2(1.58,1.03),0.31)
		"tech_cast":
			slot.max = 0.24
			slot.size = 0.92
			root.position += Vector3.UP*0.18
			mark(slot,Mark.GATHER,Vector2(2.15,2.15),0.28)
		"tech_burst":
			slot.max = 0.36
			slot.size = 1.95
			root.position += Vector3.UP*0.28
			mark(slot,Mark.CRESCENT,Vector2(4.4,3.1),0.36)
		"tech_scissors":
			tint = ICE
			slot.max = 0.38
			slot.size = 2.05
			root.position += Vector3.UP*0.35
			mark(slot,Mark.SCISSORS,Vector2(4.9,3.7),-0.12)
		"tech_star":
			tint = SUN
			slot.max = 0.44
			slot.size = 2.35
			root.position = e.pos+Vector3.UP*0.32
			mark(slot,Mark.SHATTER,Vector2(4.6,2.8),0.0)
		"tech_aegis":
			tint = SUN
			slot.max = 0.36
			slot.size = 1.85
			root.position = d.hero+Vector3.UP*0.35
			mark(slot,Mark.MEND,Vector2(3.6,2.4),0.0)
		"tech_flurry":
			tint = ICE
			slot.max = 0.24
			slot.size = 1.58
			root.position = d.hero+Vector3.UP*0.95
			mark(slot,Mark.WAKE,Vector2(4.5,2.6),0.38*sin(float(d.age)))
		"tech_upper":
			tint = ICE
			slot.max = 0.34
			slot.size = 1.65
			root.position += e.dir*0.85+Vector3.UP*0.55
			mark(slot,Mark.COMET,Vector2(4.2,2.7),1.16)
		"tech_pierce":
			tint = HOT
			slot.max = 0.36
			slot.size = 1.92
			root.position += Vector3.UP*0.34
			mark(slot,Mark.COMET,Vector2(4.8,2.5),0.08)
		"tech_slip":
			tint = SUN
			slot.max = 0.30
			slot.size = 1.35
			root.position = d.tech.ghost_from+Vector3.UP*0.82
			mark(slot,Mark.ECHO,Vector2(2.4,1.6),0.45)
		"boss_step":
			tint = HOT
			slot.max = 0.28
			slot.size = 1.45
			root.position = e.pos+Vector3.UP*0.85
			mark(slot,Mark.WAKE,Vector2(3.4,2.1),0.32)
		"tech_rain":
			tint = ICE
			slot.max = 0.42
			slot.size = 2.25
			root.position = e.pos+Vector3.UP*0.35
			mark(slot,Mark.SHATTER,Vector2(4.5,2.8),0.0)
		"tech_meteor":
			tint = HOT
			slot.max = 0.54
			slot.size = 2.65
			root.position = e.pos+Vector3.UP*0.24
			fracture.strike(e.pos,3.85,d.radius,0.68,true)
			mark(slot,Mark.ECLIPSE,Vector2(4.8,4.8),0.25)
		"tech_chrono":
			tint = ICE
			slot.max = 0.42
			slot.size = 2.15
			root.position = e.pos+Vector3.UP*0.42
			mark(slot,Mark.MEND,Vector2(4.2,2.8),0.0)
		"tech_dragon_hit":
			tint = SUN
			slot.max = 0.44
			slot.size = 2.35
			root.position = e.pos+Vector3.UP*0.38
			mark(slot,Mark.SCISSORS,Vector2(5.1,3.8),0.28)
		"tech_frost":
			tint = ICE
			slot.max = 0.46
			slot.size = 2.45
			root.position = e.pos+Vector3.UP*0.28
			mark(slot,Mark.SHATTER,Vector2(4.8,3.2),0.0)
		"tech_thunder":
			tint = ICE
			slot.max = 0.34
			slot.size = 2.15
			root.position = e.pos+Vector3.UP*0.55
			mark(slot,Mark.SCISSORS,Vector2(4.4,3.4),0.35*sin(float(d.age)))
		"tech_inferno":
			tint = HOT
			slot.max = 0.52
			slot.size = 2.55
			root.position = e.pos+Vector3.UP*0.32
			fracture.strike(e.pos,3.55,d.radius,0.62,true)
			mark(slot,Mark.ECLIPSE,Vector2(4.6,4.6),0.18)
		"tech_constellation":
			tint = SUN
			slot.max = 0.46
			slot.size = 2.40
			root.position = e.pos+Vector3.UP*0.44
			mark(slot,Mark.FINISH,Vector2(4.6,3.8),0.12)
		"tech_soar","flight":
			tint = ICE
			slot.max = 0.38
			slot.size = 2.05
			root.position = d.hero+Vector3.UP*0.95
			mark(slot,Mark.WAKE,Vector2(4.6,2.8),0.22)
		"tech_dimslash":
			tint = HOT
			slot.max = 0.52
			slot.size = 2.65
			root.position = e.pos+Vector3.UP*0.65
			mark(slot,Mark.SCISSORS,Vector2(5.4,4.2),-0.24)
		"tech_blackhole":
			tint = HOT
			slot.max = 0.54
			slot.size = 2.75
			root.position = e.pos+Vector3.UP*0.45
			fracture.strike(e.pos,3.65,d.radius,0.64,true)
			mark(slot,Mark.ECLIPSE,Vector2(5.0,5.0),0.32)
		"tech_gatelances":
			tint = SUN
			slot.max = 0.38
			slot.size = 2.25
			root.position = e.pos+Vector3.UP*0.36
			mark(slot,Mark.COMET,Vector2(4.6,3.0),0.95)
		"tech_water":
			tint = ICE
			slot.max = 0.48
			slot.size = 2.55
			root.position = e.pos+Vector3.UP*0.35
			mark(slot,Mark.MEND,Vector2(5.2,3.4),0.0)
		"tech_nova":
			tint = HOT
			slot.max = 0.56
			slot.size = 2.85
			root.position = e.pos+Vector3.UP*0.28
			fracture.strike(e.pos,4.25,d.radius,0.72,true)
			mark(slot,Mark.ECLIPSE,Vector2(5.6,5.6),0.22)
		"tech_smite":
			tint = SUN
			slot.max = 0.52
			slot.size = 2.65
			root.position = e.pos+Vector3.UP*0.32
			fracture.strike(e.pos,3.85,d.radius,0.68,true)
			mark(slot,Mark.FINISH,Vector2(5.4,4.2),0.0)
		"tech_blossom":
			tint = HOT
			slot.max = 0.34
			slot.size = 2.35
			root.position = e.pos+Vector3.UP*0.65
			mark(slot,Mark.SCISSORS,Vector2(5.2,4.0),0.36*sin(float(d.age)*1.4))
		"tech_earth":
			tint = SUN
			slot.max = 0.56
			slot.size = 2.85
			root.position = e.pos+Vector3.UP*0.26
			fracture.strike(e.pos,4.45,d.radius,0.75,true)
			mark(slot,Mark.SHATTER,Vector2(5.6,3.8),0.0)
		"tech_wind":
			tint = ICE
			slot.max = 0.36
			slot.size = 2.45
			root.position = e.pos+Vector3.UP*0.58
			mark(slot,Mark.WAKE,Vector2(5.4,3.4),0.35*sin(float(d.age)))
		"tech_nature":
			tint = SUN
			slot.max = 0.52
			slot.size = 2.65
			root.position = e.pos+Vector3.UP*0.38
			mark(slot,Mark.MEND,Vector2(5.4,3.8),0.0)
		"tech_dual":
			tint = HOT
			slot.max = 0.58
			slot.size = 2.95
			root.position = e.pos+Vector3.UP*0.36
			fracture.strike(e.pos,4.35,d.radius,0.74,true)
			mark(slot,Mark.ECLIPSE,Vector2(5.8,5.8),0.28)
		"haki_clash","tech_haki":
			tint = HOT
			slot.max = 0.30
			slot.size = 1.6
			root.position = e.pos+Vector3.UP*0.42
			fracture.strike(e.pos,2.6,d.radius,0.50,true)
			mark(slot,Mark.SWEEP,Vector2(3.6,1.6),0.24)
		"tech_gatling","soru_burst":
			tint = SUN
			slot.max = 0.28
			slot.size = 2.45
			root.position = e.pos+Vector3.UP*0.75
			mark(slot,Mark.SCISSORS,Vector2(5.4,4.2),0.42*sin(float(d.age)*1.8))
		"tech_strings":
			tint = HOT
			slot.max = 0.36
			slot.size = 2.85
			root.position = e.pos+Vector3.UP*0.85
			mark(slot,Mark.SCISSORS,Vector2(6.2,4.6),-0.36*cos(float(d.age)))
		"tech_kingslam":
			tint = HOT
			slot.max = 0.68
			slot.size = 3.95
			root.position = e.pos+Vector3.UP*0.35
			fracture.strike(e.pos,5.8,d.radius,0.88,true)
			mark(slot,Mark.FINISH,Vector2(7.0,6.2),0.18)
		"soru_warp":
			tint = ICE
			slot.max = 0.24
			slot.size = 1.65
			root.position = e.pos+Vector3.UP*0.82
			mark(slot,Mark.WAKE,Vector2(4.2,2.4),0.22)
		"finish":
			tint = SUN
			var dir:Vector3 = d.toward()
			root.rotation.y = atan2(-dir.x,-dir.z)
			root.position.y += 1.24
			slot.max = 0.52 if reduced else 0.78
			slot.size = 2.4
			mark(slot,Mark.FINISH,Vector2(5.2,5.2),0.37)
		"totality":
			# Keep the expanding rim above the floor warning in the close Q shot.
			root.position.y += 1.05
			slot.size = 2.72
			mark(slot,Mark.ECLIPSE,Vector2(4.2,4.2),0.37)
			# Leave the halo behind the boss. Only the short stroke crosses the armour.
			cut.transform = root.transform*ring.transform
			cut.position += root.basis.z*0.74
			# The Empress's face sits below the Knight's helm. Aim at her cuirass
			# and leave the existing white light from the mirror crown alone.
			if d.mirrors: cut.position.y -= 0.46
		"echo":
			# Keep the seal on the near side of the cuirass, below the face.
			root.position += Vector3.UP*0.32-e.dir*0.76
			slot.size = 1.78
			var kind:String = d.echo_spec(d.held_echo).kind
			var motif := Mark.MEND if kind=="seal" and not d.mirrors else (Mark.SHATTER if kind=="circle" else Mark.ECHO)
			mark(slot,motif,Vector2(3.86,2.32),0.29 if motif==Mark.ECHO else 0.0)
		"slash":
			var swing:String = e.action
			var air := swing in ["air1","air2"]
			var heavy := swing in ["heavy","plunge","counter","shatter"]
			root.position += e.dir*1.24-Vector3.UP*(0.45 if air else 0.0)
			slot.size = 0.77 if air else 1.28
			slot.max = 0.17 if air else 0.23
			var tilt := -0.41 if swing in ["light2","air2"] else 0.34
			if swing in d.WeaponSpec.ARTS:
				var twin:bool = d.weapon==d.WeaponSpec.DUAL
				var quick := swing=="comet"
				slot.size = 1.32 if quick else 1.87
				slot.max = 0.22 if reduced else (0.31 if quick else 0.43)
				root.position += e.dir*0.22+Vector3.UP*0.34
				if quick:
					mark(slot,Mark.WAKE if twin else Mark.COMET,Vector2(4.58,2.55),-0.33 if twin else 0.18)
				else:
					tint = SUN
					mark(slot,Mark.SCISSORS if twin else Mark.CRESCENT,Vector2(5.05,3.65),-0.08 if twin else 0.44)
			else:
				var big_w:bool = d.weapon in [d.WeaponSpec.GREATSWORD,d.WeaponSpec.SCYTHE,d.WeaponSpec.STAFF]
				var span_w := (Vector2(4.6,2.25) if heavy else Vector2(3.45,1.52)) if big_w else (Vector2(3.7,1.86) if heavy else Vector2(2.6,1.15))
				mark(slot,Mark.SWEEP,span_w,tilt)
				if swing=="counter" and not reduced:
					riposte_scar_age = 0.0
					riposte_scar.position = d.hero+e.dir*1.45
					riposte_scar.rotation.y = atan2(-e.dir.x,-e.dir.z)
					riposte_scar.show()
	slot.life = slot.max
	slot.delay = 0.0
	slot.hot = e.id in ["parry","echo","totality","finish","haki_clash","soru_burst","tech_burst","tech_scissors","tech_star","tech_pierce","tech_rain","tech_meteor","tech_dragon_hit","tech_frost","tech_thunder","tech_inferno","tech_constellation","tech_soar","tech_dimslash","tech_blackhole","tech_gatelances","tech_water","tech_nova","tech_smite","tech_blossom","tech_earth","tech_wind","tech_nature","tech_dual","tech_gatling","tech_haki","tech_strings","tech_kingslam"]
	spectacle.on_event(e,d)
	# Persistent 3D arena floor craters & flying physics rock debris on Boss slams, Haki Clashes & destructive Hero skills!
	if not reduced and (d.radius>13.0 or d.hero_id>0 or e.id not in ["quake","totality"]):
		match e.id:
			"quake":
				if d.move in ["ring","landing","snow"]:
					destruction.add_crater(e.pos,clampf(d.width*0.62,2.1,3.6),"ice" if d.mirrors or d.encounter.map_theme==6 else ("void" if d.encounter.map_theme==3 else "fire"),d.radius)
			"haki_clash","tech_haki":
				destruction.add_crater(e.pos,2.4,"earth",d.radius)
				destruction.spawn_debris(e.pos,8,0.95)
			"tech_kingslam":
				destruction.add_crater(e.pos,4.15,"earth",d.radius)
				destruction.spawn_debris(e.pos,22,1.5)
			"tech_meteor","tech_inferno","tech_nova":
				destruction.add_crater(e.pos,3.4 if e.id=="tech_nova" else 2.85,"fire",d.radius)
			"tech_earth":
				destruction.add_crater(e.pos,3.5,"earth",d.radius)
			"tech_frost","tech_water":
				destruction.add_crater(e.pos,2.75,"ice",d.radius)
			"tech_blackhole","tech_dimslash","tech_thunder","tech_strings":
				destruction.add_crater(e.pos,2.95,"void",d.radius)
			"tech_star","tech_smite":
				destruction.add_crater(e.pos,3.15,"light",d.radius)
			"tech_dual":
				destruction.add_crater(e.pos,3.45,"fire",d.radius)
			"tech_nature","tech_wind":
				destruction.add_crater(e.pos,2.45,"nature",d.radius)
			"totality":
				if d.hero_id>0:
					var u_elem := "ice" if d.hero_id==4 else ("fire" if d.hero_id==5 else ("void" if d.hero_id in [1,3,7] else "light"))
					destruction.add_crater(e.pos,3.6,u_elem,d.radius)
					destruction.spawn_debris(e.pos,20,1.4)
	if slot.hot:
		flash = root
		slot.spray.position = root.transform.affine_inverse()*cut.position if e.id=="totality" else Vector3.ZERO
		slot.energy = 0.24 if d.mirrors and e.id=="totality" else 2.1
		slot.spray.material_override.set_shader_parameter("echo",e.id=="echo")
		slot.spray.material_override.set_shader_parameter("eclipse",e.id in ["totality","finish"])
		bounce.light_color = Color("90edff" if e.id=="echo" else "ffb356")
	if ring.mesh==circle: ring.material_override = ink(tint)
	for bit in slot.bits: bit.material_override = ink(tint)
	paint(slot,0.0)

func update_fx(dt:float,stopped:=false):
	bounce.hide()
	fracture.advance(dt,reduced)
	spectacle.advance(dt)
	destruction.advance(dt)
	if parry_shock_age>=0.0:
		parry_shock_age += dt*2.4
		if parry_shock_age>=1.0:
			parry_shock_age = -1.0
			parry_halo_rig.hide()
	if riposte_scar_age>=0.0:
		riposte_scar_age += dt*2.1
		if riposte_scar_age>=1.0:
			riposte_scar_age = -1.0
			riposte_scar.hide()
		else:
			riposte_scar.scale = Vector3(1.0-0.6*riposte_scar_age,1.0,1.0)
	if hit_cross_age>=0.0:
		hit_cross_age += dt*(0.45 if stopped else 1.0)
		if hit_cross_age>=0.22 or reduced:
			hit_cross_age = -1.0
			hit_cross_rig.hide()
		else:
			var hc_u := hit_cross_age/0.22
			var hc_s := (0.92 if hit_cross_heavy else 0.62)*(0.55+0.85*smoothstep(0.0,0.45,hc_u))*(1.0-smoothstep(0.45,1.0,hc_u))
			hit_cross_rig.scale = Vector3.ONE*maxf(0.05,hc_s)
	for slot in pool:
		if slot.life<=0: continue
		slot.life -= dt
		if slot.life<=0:
			slot.root.visible = false
			if slot.id=="totality": cut.hide()
			continue
		# Drift through the hold, then catch up by the original expiry tick.
		# Never extend a sweep over the next warning or delay the guard prompt.
		if stopped and not reduced and slot.id in ["slash","break","parry","hit","totality"]:
			slot.delay += dt*0.62
		paint(slot,1.0-slot.life/(slot.max-slot.delay))

func paint(slot:Dictionary,t:float):
	if slot.id=="totality":
		cut.visible = t<0.44
		cut_ink.set_shader_parameter("age",t/0.44)
		cut_ink.set_shader_parameter("reduced",reduced)
	# Sustain only the newest reflection. It follows the blade snap in sync_pose.
	var age:float = t*slot.max/0.34
	slot.spray.visible = slot.hot and not reduced and age<1.0
	if slot.spray.visible:
		slot.spray.material_override.set_shader_parameter("age",age)
		if slot.root==flash and age<0.55:
			bounce.global_position = slot.spray.global_position
			bounce.light_energy = slot.energy*(1.0-smoothstep(0.0,0.55,age))
			bounce.show()
	var size:float = slot.size*(1.0-pow(1.0-t,3.0))
	var ring:MeshInstance3D = slot.ring
	if ring.mesh==plane:
		slot.glyph.set_shader_parameter("age",t)
		slot.glyph.set_shader_parameter("reduced",reduced)
	elif ring.visible:
		ring.scale = Vector3(maxf(0.01,size),1.0-t,maxf(0.01,size))
		ring.rotation = Vector3(PI/2 if slot.id in ["heal","dash"] else 0.0,0,0)
	for i in 8:
		var bit:Node3D = slot.bits[i]
		bit.visible = slot.id!="ring" and (not reduced or i%3==0)
		if not bit.visible: continue
		var a := TAU*i/8 + 0.75*t
		if slot.id=="breath":
			var spread:float = asin(slot.sine)*(float(i)/3.5-1.0)
			var travel:float = minf(slot.size,1.3+size*0.9)
			bit.position = Vector3(sin(spread)*travel,1.45*(1.0-travel/slot.size),-cos(spread)*travel)
			bit.rotation = Vector3(-1.78,-spread,0)
			bit.scale = Vector3(0.67,0.98,0.67)*(1.0-t)
		elif slot.id=="break" and ring.visible:
			# Bronze splinters fan out from the cuirass, then fall away.
			var side := -1.0 if i%2==0 else 1.0
			bit.position = Vector3(side*size*(0.43+0.09*(i/2)),size*(0.73-0.18*(i/2))-1.53*t*t,0.24*cos(a))
			bit.rotation = Vector3(3.4*t,0,side*(0.38+4.2*t))
			bit.scale = Vector3(1.32,1.06+0.18*(i%3),1.32)*(1.0-t)
		elif slot.id=="finish":
			var side := -1.0 if i%2==0 else 1.0
			bit.position = Vector3(side*(0.48+0.19*(i/2))*size,0.30*sin(i*4.1)+t*(1.2+0.18*i),0.25*cos(a))
			bit.rotation = Vector3(t*PI,0,side*(0.42+t*2.4))
			bit.scale = Vector3(1.4,1.7,1.4)*(1.0-t)
		elif ring.mesh==plane or not ring.visible:
			# Asymmetric sparks travel in the plane of impact, away from the centre.
			a = TAU*i/8 + sin(i*3.7)*0.19
			var axis := Vector3(cos(a),sin(a)*0.68,0.28*sin(3*a))
			bit.position = axis*(size+0.18)*(0.84+0.25*sin(i*7.7))-Vector3.UP*t*t*0.58
			bit.rotation = Vector3(0,0,a-PI/2)
			bit.scale = Vector3(0.62,0.54+0.33*cos(i*2.7),0.62)*(1.0-t)
		else:
			bit.position = Vector3(cos(a)*size,(sin(3*a)+0.5)*size*0.66-t*t,sin(a)*size)
			bit.rotation = Vector3(0,-a,-1.1)
			bit.scale = Vector3.ONE*(1.0-t)
