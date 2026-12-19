extends Node3D

# Wave-4B (Direction K) — Dynamic Phase-II Arena Rupture & Levitating Shards (Ref #1 DMC5)!
# - When the Boss enters Phase II on wide arenas (radius > 13.5, normal quality),
#   16 obsidian monolith shards levitate around the outer battle rim, 8 crystal spires
#   erupt along the perimeter, and 6 glowing tectonic floor fissures radiate outward!
# - Zero per-frame allocations (pre-built reusable nodes), instant clean reset on rematch.

var intensity := 0.0
var radius := 24.0
var biome_color := Color("ff4a28")
var shard_nodes:Array[Node3D] = []
var shard_meta:Array[Dictionary] = []
var spire_nodes:Array[MeshInstance3D] = []
var spire_meta:Array[Dictionary] = []
var fissure_nodes:Array[MeshInstance3D] = []
var crater_slabs:Array[MeshInstance3D] = []
var crater_meta:Array[Dictionary] = []
var crater_ring:MeshInstance3D

var stone_mat:StandardMaterial3D
var crater_stone_mat:StandardMaterial3D
var glow_mat:StandardMaterial3D
var fissure_mat:StandardMaterial3D

func _ready():
	name = "Phase2ArenaFX"

	stone_mat = StandardMaterial3D.new()
	stone_mat.albedo_color = Color("161826")
	stone_mat.metallic = 0.28
	stone_mat.roughness = 0.56
	stone_mat.emission_enabled = true
	stone_mat.emission = Color("ff3b52")
	stone_mat.emission_energy_multiplier = 0.42

	# Ref #1 DMC5 glossy wet black obsidian rock slabs framing the glowing floor caldera!
	crater_stone_mat = StandardMaterial3D.new()
	crater_stone_mat.albedo_color = Color("0c0f1b")
	crater_stone_mat.metallic = 0.36
	crater_stone_mat.roughness = 0.16
	crater_stone_mat.emission_enabled = true
	crater_stone_mat.emission = Color("ff3b78")
	crater_stone_mat.emission_energy_multiplier = 0.06

	glow_mat = StandardMaterial3D.new()
	glow_mat.albedo_color = Color("ff5c72")
	glow_mat.metallic = 0.15
	glow_mat.roughness = 0.22
	glow_mat.emission_enabled = true
	glow_mat.emission = Color("ff4268")
	glow_mat.emission_energy_multiplier = 3.8

	fissure_mat = StandardMaterial3D.new()
	fissure_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fissure_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fissure_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	fissure_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	fissure_mat.albedo_color = Color(1.0,0.32,0.18,0.85)

	# 1. 16 Levitating Obsidian Shards (outer rim 0.68..0.92 R so center stays 100% clear!)
	var rock_mesh := PrismMesh.new()
	rock_mesh.size = Vector3(1.05,1.65,0.72)
	var core_mesh := BoxMesh.new()
	core_mesh.size = Vector3(0.45,1.10,0.45)
	for i in 16:
		var piv := Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = rock_mesh
		mi.material_override = stone_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piv.add_child(mi)
		if i % 2 == 0:
			var cg := MeshInstance3D.new()
			cg.mesh = core_mesh
			cg.material_override = glow_mat
			cg.scale = Vector3(0.55,0.62,0.55)
			cg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			piv.add_child(cg)
		add_child(piv)
		shard_nodes.append(piv)
		var ang := TAU * float(i) / 16.0 + 0.18
		shard_meta.append({
			"ang":ang,
			"rad_ratio":0.66 + 0.08 * float(i % 4),
			"base_h":1.35 + 0.85 * float(i % 3),
			"spd":0.55 + 0.22 * float(i % 3),
			"sc":0.68 + 0.28 * float((i + 1) % 3)
		})

	# 2. 8 Outer Perimeter Erupting Crystal Spires (North/West/East/NW/NE — keep South camera side lower!)
	var spire_m := CylinderMesh.new()
	spire_m.top_radius = 0.04
	spire_m.bottom_radius = 0.72
	spire_m.height = 5.2
	spire_m.radial_segments = 6
	for j in 8:
		var sp := MeshInstance3D.new()
		sp.mesh = spire_m
		sp.material_override = glow_mat
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sp)
		spire_nodes.append(sp)
		var ang_s := lerpf(-2.55,0.60,float(j) / 7.0) # Focus around North/Flanks, leaving South camera open!
		spire_meta.append({
			"ang":ang_s,
			"tilt":0.24 + 0.08 * float(j % 2),
			"h_scale":0.78 + 0.34 * float(j % 3)
		})

	# 3. 6 Glowing Radial Tectonic Floor Fissures
	var fis_m := BoxMesh.new()
	fis_m.size = Vector3(0.24,0.02,1.0)
	for k in 6:
		var fm := MeshInstance3D.new()
		fm.mesh = fis_m
		fm.material_override = fissure_mat
		fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fm.rotation.y = TAU * float(k) / 6.0 + 0.32
		add_child(fm)
		fissure_nodes.append(fm)

	# 4. Ref #1 DMC5 Inner Fractured Wet-Obsidian Crater Slabs tilted around the glowing central rift!
	var slab_m := PrismMesh.new()
	slab_m.size = Vector3(1.22,0.36,0.92)
	for c in 14:
		var sl := MeshInstance3D.new()
		sl.mesh = slab_m
		sl.material_override = crater_stone_mat
		sl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sl)
		crater_slabs.append(sl)
		var c_ang := TAU * float(c) / 14.0 + 0.11 * float(c % 3)
		crater_meta.append({
			"ang":c_ang,
			"r":2.95 + 0.38 * float(c % 3),
			"tilt":0.24 + 0.14 * float((c + 1) % 3),
			"sc":0.78 + 0.34 * float(c % 3)
		})
	var ring_m := TorusMesh.new()
	ring_m.inner_radius = 2.15
	ring_m.outer_radius = 2.55
	ring_m.rings = 32
	ring_m.ring_segments = 10
	crater_ring = MeshInstance3D.new()
	crater_ring.mesh = ring_m
	crater_ring.material_override = fissure_mat
	crater_ring.scale = Vector3(1.0,0.08,1.0)
	crater_ring.position = Vector3(0.0,0.025,0.0)
	crater_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(crater_ring)

	visible = false

func configure(theme:int,is_dragon:bool,is_ice:bool,arena_r:float):
	radius = clampf(arena_r,12.0,36.0)
	if is_ice or theme in [2,6]:
		biome_color = Color("54dcff") # Ref #6 Glacial Thunder Frost (check BEFORE is_dragon so Kirin stays glacial!)
	elif theme == 5:
		biome_color = Color("28f5e2") # Split-Planet Turquoise Rift (Ref #4!)
	elif theme == 3 or theme == 1:
		biome_color = Color("ff2e86") # DMC5 Crimson-Violet Crystal Rift (Ref #1!)
	elif is_dragon or theme == 4:
		biome_color = Color("ff4818") # Molten Volcanic Magma
	else:
		biome_color = Color("ff5c38") # Eclipse Ember Rift
	stone_mat.emission = biome_color * 0.55
	crater_stone_mat.albedo_color = Color("162438") if (is_ice or theme == 6) else Color("0c0f1b")
	crater_stone_mat.emission = biome_color * 0.25
	glow_mat.albedo_color = biome_color.lightened(0.18)
	glow_mat.emission = biome_color

func reset():
	intensity = 0.0
	visible = false

func advance(dt:float,time:float,phase:int,enabled:bool) -> float:
	var target := 1.0 if (enabled and phase >= 2 and radius > 13.5) else 0.0
	if target > intensity:
		intensity = minf(1.0,intensity + dt * 0.85)
	elif target < intensity:
		intensity = maxf(0.0,intensity - dt * 2.2)
	visible = intensity > 0.01
	if not visible:
		return 0.0

	var ease_i := smoothstep(0.0,1.0,intensity)
	var pulse := 0.85 + 0.15 * sin(time * 4.5)
	glow_mat.emission_energy_multiplier = (2.1 + 1.6 * ease_i) * pulse
	fissure_mat.albedo_color = Color(biome_color.r * 0.95,biome_color.g * 0.95,biome_color.b * 0.95,0.42 * ease_i * pulse)

	# Levitate & orbit obsidian shards
	for i in shard_nodes.size():
		var m:Dictionary = shard_meta[i]
		var ang := float(m.ang) + time * 0.14 * float(m.spd)
		var r_cur := radius * float(m.rad_ratio)
		var h_cur := lerpf(-1.8,float(m.base_h) + 0.55 * sin(time * 2.1 * float(m.spd) + float(i)),ease_i)
		var nd := shard_nodes[i]
		nd.position = Vector3(cos(ang) * r_cur,h_cur,sin(ang) * r_cur)
		nd.rotation = Vector3(time * 0.55 + float(i),ang + time * 0.4,0.35 * sin(time + float(i)))
		nd.scale = Vector3.ONE * float(m.sc) * ease_i

	# Erupt perimeter crystal spires
	for j in spire_nodes.size():
		var sm:Dictionary = spire_meta[j]
		var ang_s := float(sm.ang)
		var r_sp := radius * 0.94
		var sp := spire_nodes[j]
		var h_sc := float(sm.h_scale) * ease_i
		sp.position = Vector3(cos(ang_s) * r_sp,lerpf(-3.0,1.85 * h_sc,ease_i),sin(ang_s) * r_sp)
		sp.rotation = Vector3(sin(ang_s) * float(sm.tilt),ang_s,-cos(ang_s) * float(sm.tilt))
		sp.scale = Vector3(0.85 * ease_i,maxf(0.05,h_sc),0.85 * ease_i)

	# Radiate floor tectonic cracks outward starting at R=3.6m (keeps center hero/boss feet crisp!)
	for k in fissure_nodes.size():
		var fm := fissure_nodes[k]
		var len_f := (radius * 0.68) * ease_i
		var ang_f := TAU * float(k) / 6.0 + 0.32
		fm.position = Vector3(sin(ang_f) * (3.6 + len_f * 0.5),0.024,cos(ang_f) * (3.6 + len_f * 0.5))
		fm.scale = Vector3(0.85 + 0.25 * ease_i,1.0,maxf(0.1,len_f))

	# Rise & tilt DMC5 jagged wet-obsidian crater rim slabs around the glowing caldera core
	for c in crater_slabs.size():
		var cm:Dictionary = crater_meta[c]
		var ang_c := float(cm.ang)
		var r_c := float(cm.r)
		var sl := crater_slabs[c]
		var lift := lerpf(-0.42,0.10 + 0.04 * sin(time * 2.4 + float(c)),ease_i)
		sl.position = Vector3(cos(ang_c) * r_c,lift,sin(ang_c) * r_c)
		sl.rotation = Vector3(sin(ang_c) * float(cm.tilt) * ease_i,-ang_c + PI * 0.5,-cos(ang_c) * float(cm.tilt) * ease_i)
		sl.scale = Vector3(float(cm.sc),1.0,float(cm.sc) * 0.85) * maxf(0.05,ease_i)
	if crater_ring:
		crater_ring.rotation.y = time * 0.35
		crater_ring.scale = Vector3(ease_i * (0.96 + 0.06 * pulse),0.08,ease_i * (0.96 + 0.06 * pulse))

	return ease_i
