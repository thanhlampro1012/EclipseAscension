extends "res://game/art/forge.gd"

const MirrorHall = preload("res://game/art/mirror_hall.gd")
const Grove = preload("res://game/art/grove.gd")
const GrandMaps = preload("res://game/art/grand_maps.gd")
const PerimeterWorld = preload("res://game/art/perimeter_world.gd")
const AnimeAssets = preload("res://game/art/anime_assets.gd")
const WeatherFX = preload("res://game/art/weather_fx.gd")
const Phase2Arena = preload("res://game/art/phase2_arena.gd")
# Wave-11B / 12-OPT: Lazy on-demand CC0 1K PBR floor paths (wide arenas only; 0 PBR loads on classic 12m!)
const PBR_ROCK_DIFF := "res://game/assets/pbr/dark_rock_diff.jpg"
const PBR_ROCK_NOR := "res://game/assets/pbr/dark_rock_nor_gl.jpg"
const PBR_ROCK_ARM := "res://game/assets/pbr/dark_rock_arm.jpg"
const PBR_JSTONE_DIFF := "res://game/assets/pbr/japanese_stone_diff.jpg"
const PBR_JSTONE_NOR := "res://game/assets/pbr/japanese_stone_nor_gl.jpg"
const PBR_JSTONE_ARM := "res://game/assets/pbr/japanese_stone_arm.jpg"
const PBR_SLATE_DIFF := "res://game/assets/pbr/slate_tiles_diff.jpg"
const PBR_SLATE_NOR := "res://game/assets/pbr/slate_tiles_nor_gl.jpg"
const PBR_SLATE_ARM := "res://game/assets/pbr/slate_tiles_arm.jpg"
const PBR_SNOW_DIFF := "res://game/assets/pbr/snow_02_diff.jpg"
const PBR_SNOW_NOR := "res://game/assets/pbr/snow_02_nor_gl.jpg"
const PBR_SNOW_ARM := "res://game/assets/pbr/snow_02_arm.jpg"
var _pbr_cache:Dictionary = {}
var _pbr_bound_theme := -1
var hall:MirrorHall
var perimeter:Node3D
var weather:WeatherFX
var phase2_fx:Phase2Arena
var mist_layer_root:Node3D
var mist_mats:Array[StandardMaterial3D] = []
var custom_map_root:Node3D
var custom_map_path := ""
var custom_map_revision := -1
var custom_map_anim_nodes:Array[Dictionary] = []
var last_animate_t := -1.0
var sun:DirectionalLight3D
var fill := DirectionalLight3D.new()
var rim_accent := DirectionalLight3D.new()
var hero_rim_omni := OmniLight3D.new()
var boss_rim_omni := OmniLight3D.new()
var bounce := OmniLight3D.new()
var _last_hero_rim := Vector3(9999,9999,9999)
var _last_boss_rim := Vector3(9999,9999,9999)
var air:Environment
var dust:GPUParticles3D
var relics:Array[Node3D] = []
var dial := ShaderMaterial.new()
var furnace := ShaderMaterial.new()
var floor_mesh:MeshInstance3D
var plinth_root:Node3D
var ruins:Node3D
var grove:Node3D
var caldera:Node3D
var shrine:Node3D
var spire:Node3D
var citadel:Node3D
var maple_court:Node3D
var split_planet_ruins:Node3D
var snow_summit:Node3D
var sunbeams:Node3D
var petals:GPUParticles3D
var beam_ink := ShaderMaterial.new()
var leaf_mat := StandardMaterial3D.new()
var sakura_mat := StandardMaterial3D.new()
var frost_mat := StandardMaterial3D.new()
var curb_mat := StandardMaterial3D.new()
var porcelain := StandardMaterial3D.new()
var is_low := false
var is_reduced := false
var is_dragon := false
var is_ice := false
var map_theme := 0
var floor_radius := 12.0
var accent_lights:Array[OmniLight3D] = []
var accent_base_e:Array[float] = [1.85,1.55]
var daylight := 0.0
var _last_sun_energy := -1.0
var _last_amb_energy := -1.0
var _last_fill_energy := -1.0
var _last_contrast := -1.0
var _last_sun_col := Color(-1,-1,-1)
var _last_p2_crack := -1.0
var _last_keeper := Vector3(9999,9999,9999)
var _last_knight := Vector3(9999,9999,9999)

func _ready():
	var world := WorldEnvironment.new()
	air = Environment.new()
	world.environment = air
	air.background_mode = Environment.BG_SKY
	air.sky = Sky.new()
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://game/art/celestial.gdshader")
	air.sky.sky_material = shader
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("8eaddf")
	air.ambient_light_energy = 0.49
	air.tonemap_mode = Environment.TONE_MAPPER_ACES
	air.tonemap_white = 2.55
	air.adjustment_enabled = true
	air.ssao_radius = 0.56
	air.ssao_intensity = 1.28
	air.ssao_power = 1.48
	air.ssao_light_affect = 0.16
	air.glow_enabled = true
	air.glow_intensity = 0.34
	air.glow_bloom = 0.038
	# Wave-15D: 2 lightweight flickering environmental accent OmniLight3D (no shadows)
	for ai in 2:
		var al := OmniLight3D.new()
		al.shadow_enabled = false
		al.omni_range = 18.0
		al.omni_attenuation = 1.5
		al.light_energy = 0.0
		al.visible = false
		add_child(al)
		accent_lights.append(al)
	air.glow_hdr_threshold = 1.42
	air.set_glow_level(1,0.55)
	air.set_glow_level(3,0.32)
	air.fog_enabled = true
	air.fog_mode = Environment.FOG_MODE_DEPTH
	air.fog_depth_begin = 9.5
	air.fog_depth_end = 43.0
	air.fog_depth_curve = 1.18
	air.fog_sky_affect = 0.04
	# Forward+ Volumetric Fog (subtle cinematic distance haze — NEVER washes out 26-38m 3D map landmarks!)
	air.volumetric_fog_enabled = false
	air.volumetric_fog_density = 0.0028
	air.volumetric_fog_anisotropy = 0.72
	air.volumetric_fog_length = 115.0
	air.volumetric_fog_sky_affect = 0.06
	air.volumetric_fog_albedo = Color("8aa4d4")
	air.volumetric_fog_emission = Color("181428")
	air.volumetric_fog_emission_energy = 0.06
	add_child(world)
	sun = DirectionalLight3D.new()
	# Match the azimuth of the disc, with extra height to keep hand shadows readable.
	sun.rotation_degrees = Vector3(-26,-160,0)
	sun.light_color = Color("ffd6af")
	sun.light_energy = 1.84
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = 0.24
	sun.directional_shadow_fade_start = 0.86
	sun.directional_shadow_max_distance = 34
	sun.shadow_blur = 0.78
	sun.shadow_normal_bias = 0.68
	add_child(sun)
	fill.rotation_degrees = Vector3(-33,43,0)
	add_child(fill)
	rim_accent.rotation_degrees = Vector3(-16,18,0)
	rim_accent.light_color = Color("bfe2ff")
	rim_accent.light_energy = 0.0
	rim_accent.shadow_enabled = false
	add_child(rim_accent)
	# Wave-11D: Lightweight non-shadowing 3-point tracking rim lights (wide arenas only)
	hero_rim_omni.omni_range = 6.8
	hero_rim_omni.omni_attenuation = 1.22
	hero_rim_omni.light_energy = 1.45
	hero_rim_omni.shadow_enabled = false
	hero_rim_omni.visible = false
	add_child(hero_rim_omni)
	boss_rim_omni.omni_range = 10.2
	boss_rim_omni.omni_attenuation = 1.12
	boss_rim_omni.light_energy = 1.78
	boss_rim_omni.shadow_enabled = false
	boss_rim_omni.visible = false
	add_child(boss_rim_omni)
	bounce.omni_range = 11.0
	bounce.omni_attenuation = 0.78
	add_child(bounce)
	grade(false,false)
	# Keep a solid plinth beneath the engraved top, scalable for Grand Colosseum 38-46m arenas.
	plinth_root = joint(self,Vector3.ZERO)
	column(plinth_root,Vector3(0,-0.57,0),12.0,12.24,1.12,"232b43",128)
	floor_mesh = column(plinth_root,Vector3(0,-0.006,0),12.23,12.23,0.012,"232b43",128)
	dial.shader = preload("res://game/art/dial.gdshader")
	furnace.shader = preload("res://game/art/furnace.gdshader")
	floor_mesh.material_override = dial
	hoop(plinth_root,Vector3(0,-0.047,0),12.23,0.055,"bb8752")
	column(plinth_root,Vector3(0,-0.54,0),12.21,12.26,0.12,"ac7855",128)
	column(plinth_root,Vector3(0,-2.2,0),7,12.0,2.2,"141b30",48)
	build_curb()
	for i in 8:
		var axis := joint(self,Vector3.ZERO)
		axis.rotation.y = TAU*i/8
		var stone := joint(axis,Vector3(0,1.8,12.95))
		relics.append(stone)
		shard(stone,Vector3.ZERO,0.30,1.44,"18283c")
		shard(stone,Vector3(0,0.22,-0.16),0.13,0.78,"b58250")
		shard(stone,Vector3(0,0.12,-0.23),0.058,0.48,"+ffb349")
		hoop(stone,Vector3.ZERO,0.54,0.028,"d7a565").rotation.x = 1.11
		hoop(stone,Vector3.ZERO,0.42,0.018,"3f6d75").rotation = Vector3(0.58,0.72,0)
	build_observatory()
	perimeter = PerimeterWorld.new()
	add_child(perimeter)
	weather = WeatherFX.new()
	add_child(weather)
	phase2_fx = Phase2Arena.new()
	add_child(phase2_fx)
	build_mist_layers()
	build_sunbeams()
	build_dust()
	build_petals()

func build_curb():
	# Chiseled broken stone coping and bronze clamps outside the playable 12.0 m circle, baked to 1 draw call.
	curb_mat.vertex_color_use_as_albedo = true
	curb_mat.metallic = 0.28
	curb_mat.roughness = 0.48
	var curb := joint(plinth_root,Vector3.ZERO)
	for i in 24:
		var ring_seg := joint(curb,Vector3.ZERO)
		ring_seg.rotation.y = TAU*(i+0.25)/24.0
		if i%5!=2:
			var tilt := 0.035*sin(i*2.7)
			var slab := block(ring_seg,Vector3(0,-0.045,12.31),Vector3(2.45 if i%3 else 1.72,0.13,0.28),"1c2840" if i%2 else "263552")
			slab.rotation.z = tilt
			block(ring_seg,Vector3(0,0.018,12.39),Vector3(0.46,0.055,0.16),"b98653")
		else:
			var chip := shard(ring_seg,Vector3(0.38,-0.26,12.48),0.24,0.72,"1a253b")
			chip.rotation = Vector3(0.42,0.2,-0.55)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var offset := 0
	var local := curb.global_transform.affine_inverse()
	for piece in curb.find_children("*","MeshInstance3D",true,false):
		var xform:Transform3D = local*piece.global_transform
		var arrays:Array = piece.mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices = arrays[Mesh.ARRAY_INDEX]
		var n_basis := xform.basis.inverse().transposed()
		var col:Color = (piece.material_override as StandardMaterial3D).albedo_color.srgb_to_linear()
		for k in vertices.size():
			st.set_normal((n_basis*normals[k]).normalized())
			st.set_color(col)
			st.add_vertex(xform*vertices[k])
		for idx in (range(vertices.size()) if indices==null else indices):
			st.add_index(offset+idx)
		offset += vertices.size()
	for child in curb.get_children(): child.free()
	var merged := MeshInstance3D.new()
	merged.mesh = st.commit()
	merged.material_override = curb_mat
	merged.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	curb.add_child(merged)

func build_observatory():
	var rng := RandomNumberGenerator.new()
	rng.seed = 8589
	porcelain.vertex_color_use_as_albedo = true
	porcelain.metallic = 0.24
	porcelain.roughness = 0.52
	ruins = joint(self,Vector3.ZERO)
	# The gap between the first two pylons frames the eclipsed sun.
	for i in 10:
		var axis := joint(ruins,Vector3.ZERO)
		axis.rotation.y = PI+0.35+(i-0.5)*TAU/10.0
		var h:float = [7,10,3,14,5,8,2,12,5,3][i]
		var z := rng.randf_range(25.0,33.0)
		var pier := joint(axis,Vector3(0,h,z))
		column(pier,Vector3(0,-h-6,0),0.24,2.4,10,"182238",6)
		column(pier,Vector3(0,-h/2-0.7,0),1.75,1.16,h+1.4,"1a3050")
		column(pier,Vector3(0,-0.5,0),1.17,1.8,0.94,"427075")
		column(pier,Vector3.ZERO,1.79,1.83,0.18,"b78855")
		column(pier,Vector3(0,0.28,0),1.64,1.57,0.42,"162a40")
		# Tapered porcelain panels and a copper setting around the amber slit.
		for j in 8:
			var panel := joint(pier,Vector3.ZERO)
			panel.rotation.y = j*TAU/8.0
			var leaf := shard(panel,Vector3(0,-h*0.63,-1.47),0.42,h*0.56,"315375")
			leaf.rotation.x = 0.46/(h+1.4)
		column(pier,Vector3(0,-h,0),1.76,1.74,0.19,"97704e")
		shard(pier,Vector3(0,-h*0.5-0.4,-1.64),0.29,h*0.44,"ac7547")
		for s in [-1,1]:
			var fin := shard(pier,Vector3(s*1.3,-0.7,0),0.38,2.65,"49706d")
			fin.rotation.z = -s*0.15
			block(pier,Vector3(s*0.66,-h/2-0.7,-1.24),Vector3(0.19,h,0.29),"885840").rotation.x = 0.053
		shard(pier,Vector3(0,-h*0.5-0.4,-1.77),0.13,h*0.37,"+ffa756")
		if i%3!=2:
			var clock := joint(pier,Vector3(0,2.25,0))
			hoop(clock,Vector3.ZERO,1.78,0.115,"b68353").rotation.x = PI/2
			hoop(clock,Vector3.ZERO,1.44,0.066,"58868a").rotation = Vector3(1.08,0.38,0)
			shard(clock,Vector3.ZERO,0.38,1.32,"d59855")
		# Broken monumental framing arch over the opening eclipse gap (i=0 right, i=1 left).
		if i in [0,1]:
			var inward := 1.0 if i==0 else -1.0
			var span_root := joint(axis,Vector3(0,h+0.4,z+0.8))
			for seg in 5:
				var u := float(seg)/4.0
				var reach := inward*(1.35+5.55*u)
				var lift := 1.4+5.85*sin(u*PI*0.54)
				var arch_rib := joint(span_root,Vector3(reach,lift,0.35*u))
				arch_rib.rotation.z = -inward*(0.32+0.78*u)
				block(arch_rib,Vector3.ZERO,Vector3(1.68-0.38*u,0.72-0.16*u,1.26-0.22*u),"22354c" if seg%2==0 else "2d425c")
				block(arch_rib,Vector3(0,0.39,-0.46),Vector3(1.72-0.36*u,0.11,0.22),"b88854")
				if seg>=2:
					shard(arch_rib,Vector3(inward*0.52,-0.52,0),0.26,0.92,"3c666d").rotation.z = inward*0.35
			# Suspended shattered keystone monoliths and snapped astrolabe arc high above the eclipse disc.
			for k in 3:
				var frag := joint(span_root,Vector3(inward*(6.4+1.35*k),6.9+0.68*(k%2)-0.35*k,0.6*(k-1)))
				frag.rotation = Vector3(0.24*(k-1),0.4*k,-inward*(0.48+0.26*k))
				shard(frag,Vector3.ZERO,0.44-0.08*k,1.38-0.22*k,"1d2e46" if k%2==0 else "ac7a4c")
			var broken_ring := joint(span_root,Vector3(inward*3.8,4.6,-0.4))
			broken_ring.rotation = Vector3(PI/2+0.18,0,-inward*0.42)
			for r_idx in 4:
				var r_node := joint(broken_ring,Vector3.ZERO)
				r_node.rotation.y = r_idx*0.34
				block(r_node,Vector3(3.4,0,0),Vector3(0.14,0.16,1.15),"c4935b")
		if i in [2,4,6,8]:
			var arch := joint(axis,Vector3(10.4,-1.8,z+5))
			hoop(arch,Vector3.ZERO,10.0,0.35,"223448").rotation.x = PI/2
			hoop(arch,Vector3.ZERO,9.45,0.075,"bd925c").rotation.x = PI/2
			for j in 9:
				if (j+i)%5==0: continue
				var rib := joint(arch,Vector3.ZERO)
				rib.rotation.z = (j-4)*PI/9
				block(rib,Vector3(0,10.56,0),Vector3(3.57,0.78,1.33),"304154")
				shard(rib,Vector3(0,10.43,-0.69),0.31,0.68,"9b794f")
		bake_sector(axis)
	build_skyline(joint(ruins,Vector3.ZERO),rng)
	grove = joint(ruins,Vector3.ZERO)
	Grove.new().populate(grove)

# Keep one culling volume per pier or island group. Only the amber inlays emit.
func bake_sector(sector:Node3D):
	var batches := {}
	var local := sector.global_transform.affine_inverse()
	var offset := 0
	for piece in sector.find_children("*","MeshInstance3D",true,false):
		var ink_mat:StandardMaterial3D = piece.material_override
		var material := ink_mat if ink_mat.emission_enabled else porcelain
		if not batches.has(material):
			batches[material] = SurfaceTool.new()
			batches[material].begin(Mesh.PRIMITIVE_TRIANGLES)
		var tool:SurfaceTool = batches[material]
		var transform_in_sector:Transform3D = local*piece.global_transform
		if material!=porcelain:
			tool.append_from(piece.mesh,0,transform_in_sector)
			continue
		var arrays:Array = piece.mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices = arrays[Mesh.ARRAY_INDEX]
		var normal_basis := transform_in_sector.basis.inverse().transposed()
		var color := ink_mat.albedo_color.srgb_to_linear()
		for i in vertices.size():
			tool.set_normal((normal_basis*normals[i]).normalized())
			tool.set_color(color)
			tool.add_vertex(transform_in_sector*vertices[i])
		for index in (range(vertices.size()) if indices==null else indices):
			tool.add_index(offset+index)
		offset += vertices.size()
	for part in sector.get_children(): part.free()
	for material in batches:
		var cluster := MeshInstance3D.new()
		cluster.mesh = batches[material].commit()
		cluster.material_override = material
		cluster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sector.add_child(cluster)

func build_skyline(skyline:Node3D,rng:RandomNumberGenerator):
	# Batch the skyline in sectors so the camera can still cull the far side.
	var group:Node3D
	for i in 38:
		if i%5==0: group = joint(skyline,Vector3.ZERO)
		var angle := -0.35+TAU*(i+0.37)/38
		var z := rng.randf_range(48,88)
		var h := rng.randf_range(-6,10) if i not in [0,1,36,37] else -9.0
		var size := rng.randf_range(1.4,5.0)
		var v := Vector3(sin(angle)*z,h,-cos(angle)*z)
		var island := joint(group,v)
		island.rotation.y = angle
		column(island,Vector3.DOWN*size*1.7,0.08,size*0.84,3.4*size,"1c2642",6)
		# Broken buttresses interrupt the silhouette, without consuming layout RNG.
		for k in 6:
			var axis := Vector3.RIGHT.rotated(Vector3.UP,k*TAU/6)
			var depth := size*(1.32+0.85*sin(4*i+7*k))
			var rock := column(island,axis*size*0.61-Vector3.UP*depth*0.5,0.03,0.41*size,depth,"2e3d59" if k%2 else "26304b",5)
			rock.rotation = Vector3(0,k*TAU/6,-0.18)
		column(island,Vector3.DOWN*size*0.28,size*0.91,size*1.034,0.27*size,"38516a",8)
		column(island,Vector3.DOWN*size*0.22,size*1.02,size*1.04,0.042*size,"ac7547",8)
		column(island,Vector3.DOWN*0.27,size,size*1.02,0.6,"574049",6)
		if i in [0,1,36,37]: continue
		for j in [-1,0,1]:
			var height := size*rng.randf_range(0.4,1.8)
			var pos := Vector3(j*size*0.49,0,0.22*size*sin(i+j))
			var width := size*(0.28 if j==0 else 0.18)
			column(island,pos+Vector3.UP*height*0.5,width*1.1,width,height,"233545",6)
			column(island,pos+Vector3.UP*height*0.84,width*1.11,width*1.09,width*0.18,"99684d",6)
			column(island,pos+Vector3.UP*height,width*1.24,width*1.16,0.09*size,"574049",6)
			if (i+j)%3!=0:
				var roof := width*(2.0+sin(i+j))
				column(island,pos+Vector3.UP*(height+roof*0.5),width*1.2,0.008,roof,"1c2642",6)
		if i%2==0:
			shard(island,Vector3(size*0.95,-size*1.27,0),size*0.17,size*0.38,"1e293c")
	for sector in skyline.get_children(): bake_sector(sector)

func build_sunbeams():
	sunbeams = joint(self,Vector3.ZERO)
	beam_ink.shader = preload("res://game/art/sunbeam.gdshader")
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0,1.0)
	# Crossed light-shaft planes streaming from the celestial azimuth into the outer perimeter.
	var shafts := [
		[Vector3(-7.8,9.8,-18.5),Vector2(5.8,21.5),Vector3(0.42,0.28,-0.32)],
		[Vector3(-2.4,10.8,-20.2),Vector2(6.6,22.8),Vector3(0.40,0.16,-0.28)],
		[Vector3(3.8,9.6,-18.8),Vector2(5.2,20.8),Vector3(0.42,-0.12,-0.30)],
		[Vector3(-12.2,8.4,-13.6),Vector2(4.8,19.2),Vector3(0.44,0.52,-0.34)],
		[Vector3(9.6,8.6,-15.2),Vector2(4.6,19.0),Vector3(0.41,-0.34,-0.28)],
	]
	for item in shafts:
		var pivot := joint(sunbeams,item[0])
		pivot.rotation = item[2]
		for cross_angle in [0.0,PI*0.5]:
			var ray := MeshInstance3D.new()
			ray.mesh = quad
			ray.scale = Vector3(item[1].x,item[1].y,1.0)
			ray.rotation.y = cross_angle
			ray.material_override = beam_ink
			ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pivot.add_child(ray)

func build_dust():
	dust = GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(13,2.5,13)
	pm.gravity = Vector3(0.12,0.26,0.01)
	pm.scale_min = 0.15
	pm.scale_max = 1.0
	dust.process_material = pm
	dust.amount = 245
	dust.lifetime = 4
	dust.preprocess = 2
	dust.visibility_aabb = AABB(Vector3(-16,-4,-16),Vector3(32,13,32))
	var mote := BoxMesh.new()
	mote.size = Vector3(0.021,0.036,0.021)
	mote.material = ink("+ffc773")
	dust.draw_pass_1 = mote
	add_child(dust)

func build_petals():
	# Swirling crimson-gold maple leaves (Observatory) / drifting ice crystals (Mirror Hall).
	petals = GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_height = 5.5
	pm.emission_ring_radius = 16.8
	pm.emission_ring_inner_radius = 10.6
	pm.direction = Vector3(0.85,-0.22,0.36)
	pm.spread = 38.0
	pm.initial_velocity_min = 1.4
	pm.initial_velocity_max = 2.9
	pm.gravity = Vector3(0.42,-0.32,0.18)
	pm.tangential_accel_min = 0.85
	pm.tangential_accel_max = 1.75
	pm.angular_velocity_min = -140.0
	pm.angular_velocity_max = 140.0
	pm.scale_min = 0.55
	pm.scale_max = 1.25
	petals.process_material = pm
	petals.amount = 110
	petals.lifetime = 5.5
	petals.preprocess = 2.5
	petals.visibility_aabb = AABB(Vector3(-24,-4,-24),Vector3(48,18,48))

	leaf_mat.albedo_color = Color("e44c26")
	leaf_mat.emission_enabled = true
	leaf_mat.emission = Color("ff8933")
	leaf_mat.emission_energy_multiplier = 0.65
	leaf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf_mat.roughness = 0.62

	frost_mat.albedo_color = Color("9be6ff")
	frost_mat.emission_enabled = true
	frost_mat.emission = Color("5fd4ff")
	frost_mat.emission_energy_multiplier = 1.05
	frost_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	frost_mat.roughness = 0.25

	sakura_mat.albedo_color = Color("ff80ab")
	sakura_mat.emission_enabled = true
	sakura_mat.emission = Color("ff5c93")
	sakura_mat.emission_energy_multiplier = 0.85
	sakura_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sakura_mat.roughness = 0.45

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(0,0.095,0)
	var b := Vector3(-0.052,0,0.014)
	var c := Vector3(0,-0.085,0)
	var d := Vector3(0.052,0,-0.014)
	for tri in [[a,b,c],[a,c,d]]:
		var n:Vector3 = (tri[2]-tri[0]).cross(tri[1]-tri[0]).normalized()
		for v in tri:
			st.set_normal(n)
			st.add_vertex(v)
	var blade := st.commit()
	blade.surface_set_material(0,leaf_mat)
	petals.draw_pass_1 = blade
	petals.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(petals)

func build_caldera():
	caldera = joint(self,Vector3.ZERO)
	furnace.shader = preload("res://game/art/furnace.gdshader")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2042
	for i in 6:
		var ridge := joint(caldera,Vector3.ZERO)
		ridge.rotation.y = TAU*(i+0.5)/6
		for j in range(-5,6):
			var height := rng.randf_range(2.6,13.5) if j!=0 else 16.8
			var z_dist := rng.randf_range(23.0,30.0)
			var rock := joint(ridge,Vector3(j*2.25,-5,z_dist))
			rock.rotation.z = rng.randf_range(-0.38,0.38)
			# Broken basalt spires with a cooler silhouette behind the red wing membrane.
			column(rock,Vector3.UP*height*0.5,2.85,1.12,height,"1d1e31",6)
			var crown := joint(rock,Vector3.UP*height)
			crown.rotation.z = sin(j*3.7+i)*0.56
			var peak := 0.78+1.28*absf(cos(j*7.1+i))
			column(crown,Vector3.UP*peak*0.28,1.32,0.58,peak,"462f40",5)
			column(crown,Vector3(0.72,0,-0.17),0.74,0.15,peak*1.92,"282136",5)
			# Overhanging shattered volcanic fangs & glowing magma cascades.
			if abs(j) in [1,3]:
				var fang := joint(rock,Vector3(-sign(j)*0.8,height*0.86,-1.1))
				fang.rotation = Vector3(-0.38,0,sign(j)*0.44)
				shard(fang,Vector3.ZERO,0.68,2.85,"2b2238")
			for side in [-1,1]:
				var spur := joint(rock,Vector3(side*1.38,0,-0.94))
				spur.rotation.z = -side*(0.12+0.09*cos(i*2+j))
				var ridge_h := height*(0.70+0.23*sin(j*2+side))
				column(spur,Vector3.UP*ridge_h*0.5,1.50,0.60,ridge_h,"161827",5)
				column(spur,Vector3.UP*(ridge_h+0.55),0.62,0.05,1.22,"58263b",5)
				shard(spur,Vector3(0,ridge_h*0.71,-0.83),0.08,ridge_h*0.20,"+ff6229")
			shard(rock,Vector3(0,height*0.42,-2.12),0.10,height*0.42,"+ff6229")
		# Distant outer caldera rim wall & broken magma aqueduct ribs for deep horizon parallax.
		for m in 5:
			var far_x := (m-2)*6.8
			var far_h := 14.0+5.5*absf(sin(i*2.1+m*1.7))
			var crag := joint(ridge,Vector3(far_x,-7.0,41.0+3.5*(m%2)))
			crag.rotation.z = 0.16*sin(m*3.1-i)
			column(crag,Vector3.UP*far_h*0.5,4.6,1.45,far_h,"141626",5)
			shard(crag,Vector3(0,far_h*0.88,-1.4),1.15,3.4,"2c2033").rotation.x = -0.28
			if m%2==1:
				shard(crag,Vector3(0,far_h*0.45,-2.6),0.14,far_h*0.38,"+ff6229")
		bake_sector(ridge)

func update_atmosphere():
	var full := not is_low and not is_reduced
	var wide_cine := full and floor_radius > 13.5
	air.volumetric_fog_enabled = wide_cine
	air.ssil_enabled = false
	air.ssao_intensity = 1.62 if wide_cine else 1.28
	air.ssao_radius = 0.64 if wide_cine else 0.56
	if air.volumetric_fog_enabled:
		air.volumetric_fog_density = 0.0040
		air.volumetric_fog_temporal_reprojection_enabled = true
		air.volumetric_fog_detail_spread = 2.0
		var vf_col := Color("6a5288")
		var vf_em := Color("1c1228")
		if is_dragon and map_theme == 0:
			vf_col = Color("8c3844"); vf_em = Color("2a0e12")
		elif is_ice or map_theme == 2:
			vf_col = Color("467ab8"); vf_em = Color("0c1c36")
		elif map_theme == 1:
			vf_col = Color("7e385a"); vf_em = Color("240e1c")
		elif map_theme == 3:
			vf_col = Color("523882"); vf_em = Color("180e30")
		elif map_theme == 4:
			vf_col = Color("825a48"); vf_em = Color("241610")
		elif map_theme == 5:
			vf_col = Color("2e6a7e"); vf_em = Color("0c242e")
		elif map_theme == 6:
			vf_col = Color("48628a"); vf_em = Color("121c30")
		air.volumetric_fog_albedo = vf_col
		air.volumetric_fog_emission = vf_em
	if sunbeams:
		sunbeams.visible = full
		beam_ink.set_shader_parameter("beam_color",
			Vector3(1.0,0.34,0.12) if is_dragon else (Vector3(0.26,0.78,0.98) if is_ice else Vector3(1.0,0.66,0.30)))
		beam_ink.set_shader_parameter("intensity",0.14 if is_dragon else (0.19 if is_ice else 0.21))
	if rim_accent:
		var use_rim := full and floor_radius > 13.5
		rim_accent.visible = use_rim
		if use_rim:
			rim_accent.light_energy = 0.88 if map_theme in [5,6,2] else (0.78 if map_theme in [1,3] else 0.72)
			rim_accent.light_color = Color("5cf2ff") if map_theme == 5 else (Color("c4e4ff") if map_theme in [2,6] else (Color("ff92b6") if map_theme == 1 else (Color("d498ff") if map_theme == 3 else Color("ffe0b8"))))
		else:
			rim_accent.light_energy = 0.0
	if hero_rim_omni and boss_rim_omni:
		var use_3pt := full and floor_radius > 13.5
		hero_rim_omni.visible = use_3pt
		boss_rim_omni.visible = use_3pt
		if use_3pt:
			hero_rim_omni.light_color = Color("d8ecff") if map_theme in [0,2,4,6] else (Color("ffe0ea") if map_theme == 1 else (Color("e2d2ff") if map_theme == 3 else Color("b4fbff")))
			boss_rim_omni.light_color = Color("ff7ca8") if map_theme == 1 else (Color("7ae4ff") if map_theme in [2,5] else (Color("c87cff") if map_theme == 3 else (Color("ffc888") if map_theme == 4 else (Color("b8dcff") if map_theme == 6 else Color("ffb670")))))
	if petals:
		petals.visible = full and (not is_dragon or map_theme==3)
		petals.emitting = petals.visible
		var p_mat:StandardMaterial3D = frost_mat if (is_ice or map_theme==2) else (sakura_mat if map_theme==1 else leaf_mat)
		petals.draw_pass_1.surface_set_material(0,p_mat)

func quality(low:bool,reduced:bool):
	is_low = low
	is_reduced = reduced
	sun.shadow_enabled = not low
	air.ssao_enabled = not low and not reduced
	air.glow_enabled = air.ssao_enabled
	RenderingServer.directional_soft_shadow_filter_set_quality(
		RenderingServer.SHADOW_QUALITY_SOFT_LOW if reduced or low else RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
	if perimeter: perimeter.set_quality(low)
	update_atmosphere()

func grade(dragon:bool,ice:bool):
	# Directional fill remains in all modes. Keep the haze beyond the duelling pair.
	var wide_cine := floor_radius > 13.5
	air.ambient_light_color = Color("af91ae" if dragon else ("91b4e7" if ice else "a69fda"))
	air.ambient_light_energy = (0.38 if ice else 0.44) if wide_cine else (0.53 if ice else 0.62)
	air.tonemap_exposure = (0.98 if dragon else (0.96 if ice else 1.00)) if wide_cine else (1.01 if dragon else (0.98 if ice else 1.04))
	air.adjustment_contrast = 1.12 if wide_cine else (1.075 if ice else 1.065)
	air.adjustment_saturation = 0.96 if wide_cine else (1.085 if dragon else (1.06 if ice else 1.11))
	air.fog_light_color = Color("813952" if dragon else ("4879be" if ice else "746899"))
	air.fog_density = 0.34 if dragon else (0.26 if ice else 0.28)
	fill.light_color = Color("a3bcff" if dragon else ("8cdaff" if ice else "adc8ff"))
	fill.light_energy = 0.83 if ice else 0.93
	bounce.visible = dragon or ice
	bounce.light_color = Color("ff622c" if dragon else "47fada")
	bounce.position = Vector3(1.6,0.36,-1.6) if dragon else Vector3(-3.6,4.2,-2.2)
	bounce.light_energy = 1.12 if dragon else 1.42

func build_mist_layers():
	# Wave-14B: 3 layered atmospheric parallax mist rings beyond the battle rim (wide arenas only)
	mist_layer_root = joint(self,Vector3.ZERO)
	mist_layer_root.name = "MistLayerRoot"
	mist_mats.clear()
	var heights := [3.8,6.8,11.5]
	var y_offs := [1.1,2.3,4.2]
	var alphas := [0.068,0.050,0.034]
	for i in 3:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mat.albedo_color = Color(0.42,0.52,0.78,alphas[i])
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.0
		cyl.bottom_radius = 1.0
		cyl.height = heights[i]
		cyl.radial_segments = 40
		cyl.cap_top = false
		cyl.cap_bottom = false
		var mi := MeshInstance3D.new()
		mi.mesh = cyl
		mi.material_override = mat
		mi.position = Vector3(0.0,y_offs[i],0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mist_layer_root.add_child(mi)
		mist_mats.append(mat)
	mist_layer_root.hide()

func set_floor_radius(r:float):
	floor_radius = clampf(r,12.0,36.0)
	var s := floor_radius/12.0
	if plinth_root: plinth_root.scale = Vector3(s,1.0,s)
	for group in [ruins,caldera]:
		if group: group.scale = Vector3.ONE*s
	if shrine: shrine.scale = Vector3.ONE*(floor_radius/20.0)
	if spire: spire.scale = Vector3.ONE*(floor_radius/21.0)
	if citadel: citadel.scale = Vector3.ONE*(floor_radius/23.0)
	if maple_court: maple_court.scale = Vector3.ONE*(floor_radius/22.0)
	if split_planet_ruins: split_planet_ruins.scale = Vector3.ONE*(floor_radius/24.0)
	if snow_summit: snow_summit.scale = Vector3.ONE*(floor_radius/25.0)
	if custom_map_root and is_instance_valid(custom_map_root):
		var ms := floor_radius / 24.0
		custom_map_root.scale = Vector3(ms,maxf(0.88,ms * 0.92),ms)
		custom_map_root.visible = floor_radius > 13.5
	if perimeter: perimeter.apply_layout(floor_radius)
	if weather: weather.configure(map_theme,is_dragon,is_ice,floor_radius)
	if phase2_fx: phase2_fx.configure(map_theme,is_dragon,is_ice,floor_radius)
	if mist_layer_root:
		var show_m := floor_radius > 13.5 and not is_low and not is_reduced
		mist_layer_root.visible = show_m
		var m_scales := [1.12,1.48,1.92]
		for mi_c in mini(mist_layer_root.get_child_count(),3):
			var rm:float = floor_radius * float(m_scales[mi_c])
			mist_layer_root.get_child(mi_c).scale = Vector3(rm,1.0,rm)
		var m_alphas := [0.068,0.050,0.034]
		var m_col := Color("8b4266") if map_theme == 1 else (Color("3a6ea8") if map_theme == 2 else (Color("5a2e7c") if map_theme == 3 else (Color("9c7458") if map_theme == 4 else (Color("246f84") if map_theme == 5 else (Color("6e88b8") if map_theme == 6 else Color("4a5a82"))))))
		for mi_i in mist_mats.size():
			var ma:float = m_alphas[mi_i] if mi_i < m_alphas.size() else 0.034
			mist_mats[mi_i].albedo_color = Color(m_col.r,m_col.g,m_col.b,ma)
	for stone in relics:
		stone.position.z = 12.95*s
	if dust and dust.process_material is ParticleProcessMaterial:
		var dp:ParticleProcessMaterial = dust.process_material
		dp.emission_box_extents = Vector3(floor_radius+1.0,2.8,floor_radius+1.0)
		dust.visibility_aabb = AABB(Vector3(-floor_radius-4,-4,-floor_radius-4),Vector3((floor_radius+4)*2,15,(floor_radius+4)*2))
	if petals and petals.process_material is ParticleProcessMaterial:
		var pp:ParticleProcessMaterial = petals.process_material
		petals.amount = 160 if (floor_radius > 13.5 and not is_low and not is_reduced) else 110
		pp.emission_ring_radius = floor_radius+5.2
		pp.emission_ring_inner_radius = maxf(4.8,floor_radius*0.42) if floor_radius > 13.5 else maxf(6.0,floor_radius-1.5)
		petals.visibility_aabb = AABB(Vector3(-floor_radius-9,-4,-floor_radius-9),Vector3((floor_radius+9)*2,20,(floor_radius+9)*2))
	if floor_radius > 13.5:
		# Keep all 26m-38m 3D temple/shrine/planet/mountain landmarks 100% razor-sharp!
		air.fog_depth_begin = floor_radius * 1.72
		air.fog_depth_end = floor_radius * 4.80
	else:
		air.fog_depth_begin = 9.5+(floor_radius-12.0)*0.95
		air.fog_depth_end = 43.0+(floor_radius-12.0)*2.35
	sun.directional_shadow_max_distance = maxf(34.0,floor_radius*2.65)
	dial.set_shader_parameter("arena_radius",floor_radius)
	dial.set_shader_parameter("use_pbr_floor",floor_radius > 13.5)
	if floor_radius > 13.5:
		_bind_pbr_floor(map_theme)
	furnace.set_shader_parameter("arena_radius",floor_radius)
	if hall: hall.ice.set_shader_parameter("arena_radius",floor_radius)
	update_atmosphere()

func _apply_custom_map_visibility():
	var has_custom:bool = custom_map_root != null and is_instance_valid(custom_map_root) and floor_radius > 13.5
	if custom_map_root and is_instance_valid(custom_map_root):
		custom_map_root.visible = has_custom
	if has_custom:
		for g in [ruins,caldera,shrine,spire,citadel,maple_court,split_planet_ruins,snow_summit]:
			if g: g.visible = false
		if perimeter: perimeter.visible = false
	else:
		if perimeter: perimeter.visible = floor_radius > 13.5

func sync_custom_map(reg,theme:int,boss_id:String):
	if reg == null: return
	var want:String = reg.map_path_for(theme,boss_id) if floor_radius > 13.5 else ""
	if want == custom_map_path and reg.revision == custom_map_revision:
		_apply_custom_map_visibility()
		return
	custom_map_revision = reg.revision
	custom_map_path = want
	if custom_map_root and is_instance_valid(custom_map_root):
		remove_child(custom_map_root)
		custom_map_root.free()
		custom_map_root = null
	custom_map_anim_nodes.clear()
	if want != "":
		var loaded := AnimeAssets.load_gltf_scene(want)
		if loaded:
			# Perf: Disable GI & drop shadow casting on distant/emissive/foliage map props
			var skip_sh := ["glow","halo","ring","beam","petal","leaf","leaves","foliage","canopy","mist","cloud","moon","sun","star","sky","water","ripple","sigil","rune","lantern","flame","fire","ice","crystal","chain","banner"]
			for m_node in loaded.find_children("*","MeshInstance3D",true,false):
				var mi := m_node as MeshInstance3D
				if not mi: continue
				mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				var mn := String(mi.name).to_lower()
				var off_sh := false
				for tok in skip_sh:
					if tok in mn:
						off_sh = true
						break
				if not off_sh and mi.mesh:
					var ab := mi.get_aabb()
					var ctr:Vector3 = ab.get_center()
					if Vector2(ctr.x,ctr.z).length() > 18.0:
						off_sh = true
				if off_sh:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				# Wave-14B: Enforce alpha-scissor cutout + double-sided rendering on foliage card materials
				if mi.mesh:
					for si in mi.mesh.get_surface_count():
						var sm := mi.get_active_material(si)
						if sm is StandardMaterial3D:
							var sm_n := String(sm.resource_name).to_lower()
							var is_fol:bool = sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR or "foliage" in sm_n or "blossom" in sm_n or "maple" in sm_n or "pine" in sm_n
							if is_fol:
								sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
								sm.alpha_scissor_threshold = 0.42
								sm.cull_mode = BaseMaterial3D.CULL_DISABLED
								mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			custom_map_root = Node3D.new()
			custom_map_root.name = "CustomMapRoot"
			var ms := floor_radius / 24.0
			custom_map_root.scale = Vector3(ms,maxf(0.88,ms * 0.92),ms)
			add_child(custom_map_root)
			custom_map_root.add_child(loaded)
			_cache_custom_map_anim_nodes(loaded)
			_apply_custom_map_visibility()
			return
	_apply_custom_map_visibility()

func _cache_custom_map_anim_nodes(root:Node):
	var stack:Array[Node] = [root]
	var idx := 0
	while not stack.is_empty():
		var cur:Node = stack.pop_back()
		if cur is Node3D:
			var nm := String(cur.name)
			var kind := ""
			if nm.begins_with("AnimSpin_Armillary"): kind = "armillary"
			elif nm.begins_with("AnimSpin_Halo"): kind = "halo"
			elif nm.begins_with("AnimPulse_"): kind = "pulse"
			elif nm.begins_with("AnimBob_"): kind = "bob"
			elif nm.begins_with("AnimSway_"): kind = "sway"
			elif nm.begins_with("AnimPendulum_"): kind = "pendulum"
			elif nm.begins_with("AnimOrbit_"): kind = "orbit"
			elif nm.begins_with("AnimDrift_"): kind = "drift"
			elif nm.begins_with("AnimBell_"): kind = "bell"
			if kind != "":
				custom_map_anim_nodes.append({
					"node":cur,
					"kind":kind,
					"name":nm,
					"base_pos":cur.position,
					"base_rot":cur.rotation,
					"base_scale":cur.scale,
					"idx":idx
				})
				idx += 1
		for ch in cur.get_children():
			stack.append(ch)

func _animate_custom_map(time:float, d):
	if custom_map_anim_nodes.is_empty() or custom_map_root == null or not is_instance_valid(custom_map_root) or not custom_map_root.visible:
		return
	var p2 := 1.0 if (d != null and d.phase >= 2) else 0.0
	var spd := 1.0 + p2 * 1.15
	for item in custom_map_anim_nodes:
		var nd:Node3D = item.node
		if nd == null or not is_instance_valid(nd): continue
		var k:String = item.kind
		var bp:Vector3 = item.base_pos
		var br:Vector3 = item.base_rot
		var bs:Vector3 = item.base_scale
		var i:int = int(item.idx)
		var nm:String = item.name
		if k == "armillary":
			var ring_i := 2 if nm.ends_with("2") else (1 if nm.ends_with("1") else 0)
			var dir := -1.0 if ring_i == 1 else 1.0
			nd.rotation = br + Vector3(
				sin(time * (0.34 + 0.12 * ring_i) * spd + ring_i) * 0.22,
				time * (0.28 + 0.14 * ring_i) * dir * spd,
				time * (0.18 + 0.08 * ring_i) * -dir * spd
			)
		elif k == "halo":
			var dir := -1.0 if nm.ends_with("1") else 1.0
			nd.rotation = br + Vector3(sin(time * 0.42 * spd + i) * 0.08, sin(time * 0.28 + i) * 0.06, time * 0.24 * dir * spd)
		elif k == "pulse":
			var sc := 1.0 + (0.045 + 0.04 * p2) * sin(time * (2.2 + 1.4 * p2) + i)
			nd.scale = bs * sc
			nd.position = bp + Vector3(0.0, sin(time * 1.35 + i) * 0.36, 0.0)
			nd.rotation = br + Vector3(0.0, time * (0.45 + 0.55 * p2), 0.0)
		elif k == "bob":
			nd.position = bp + Vector3(0.0, sin(time * 0.92 + i * 0.65) * 0.52, 0.0)
		elif k == "sway":
			var w := (0.016 + 0.014 * p2)
			nd.rotation = br + Vector3(sin(time * 1.15 + i * 1.3) * w, 0.0, cos(time * 0.95 + i * 1.7) * w * 1.2)
			nd.position = bp + Vector3(sin(time * 1.05 + i) * 0.16, 0.0, 0.0)
		elif k == "pendulum":
			var amp := 0.095 + 0.085 * p2
			nd.rotation = br + Vector3(sin(time * 1.8 + i * 1.1) * amp * 0.55, 0.0, sin(time * 2.15 + i * 0.9) * amp)
		elif k == "orbit":
			var dir := -1.0 if nm.ends_with("1") else 1.0
			nd.rotation = br + Vector3(0.0, time * 0.14 * dir * spd, 0.0)
			nd.position = bp + Vector3(0.0, sin(time * (1.25 + 0.8 * p2) + i * 2.0) * (0.65 + 0.55 * p2) + p2 * 0.9, 0.0)
		elif k == "drift":
			nd.rotation = br + Vector3(sin(time * 0.22) * 0.04, time * 0.055 * spd, cos(time * 0.19) * 0.04)
			nd.position = bp + Vector3(0.0, sin(time * 0.72) * 0.68, 0.0)
		elif k == "bell":
			var amp := 0.085 + 0.175 * p2
			var freq := 1.65 + 1.35 * p2
			nd.rotation = br + Vector3(sin(time * freq * 0.7) * amp * 0.35, 0.0, sin(time * freq) * amp)

func select_arena(dragon:bool,mirrors=null,theme:=0,radius:=12.0):
	map_theme = theme
	if dragon and theme==0 and not caldera: build_caldera()
	if theme==1 and not shrine:
		var gm := GrandMaps.new()
		shrine = gm.build_shrine(self)
		gm.free()
	if theme==2 and not spire:
		var gm := GrandMaps.new()
		spire = gm.build_spire(self)
		gm.free()
	if theme==3 and not citadel:
		var gm := GrandMaps.new()
		citadel = gm.build_citadel(self)
		gm.free()
	if theme==4 and not maple_court:
		var gm := GrandMaps.new()
		maple_court = gm.build_maple_sanctuary(self)
		gm.free()
	if theme==5 and not split_planet_ruins:
		var gm := GrandMaps.new()
		split_planet_ruins = gm.build_split_planet(self)
		gm.free()
	if theme==6 and not snow_summit:
		var gm := GrandMaps.new()
		snow_summit = gm.build_snow_peak(self)
		gm.free()
	if caldera: caldera.visible = dragon and theme==0
	if shrine: shrine.visible = theme==1
	if spire: spire.visible = theme==2
	if citadel: citadel.visible = theme==3
	if maple_court: maple_court.visible = theme==4
	if split_planet_ruins: split_planet_ruins.visible = theme==5
	if snow_summit: snow_summit.visible = theme==6
	if mirrors and not hall:
		hall = MirrorHall.new()
		add_child(hall)
		hall.build(mirrors.sites)
	if hall:
		hall.visible = mirrors!=null
		if mirrors: hall.relocate(mirrors.sites)
	ruins.visible = not dragon and not mirrors and theme==0
	air.sky.sky_material.set_shader_parameter("observatory",ruins.visible or theme in [1,4])
	air.sky.sky_material.set_shader_parameter("caldera",dragon and theme==0)
	air.sky.sky_material.set_shader_parameter("map_theme",theme)
	dial.set_shader_parameter("map_theme",theme)
	# Wave-11B / 12-OPT: Lazy-load CC0 1K PBR floor maps per biome ONLY when wide arena is active!
	if floor_radius > 13.5:
		_bind_pbr_floor(theme)
	furnace.set_shader_parameter("storm_mode",theme in [3,6])
	furnace.set_shader_parameter("snow_mode",theme==6)
	floor_mesh.material_override = furnace if dragon else dial
	is_dragon = dragon
	is_ice = mirrors!=null
	grade(dragon,is_ice)
	var wide_l := radius > 13.5
	air.tonemap_white = 2.85 if wide_l else 2.55
	air.glow_hdr_threshold = 1.62 if wide_l else 1.42
	air.glow_bloom = 0.026 if wide_l else 0.038
	if theme==1:
		air.ambient_light_color = Color("b896a8") if wide_l else Color("f0a4c2")
		air.ambient_light_energy = 0.36 if wide_l else 0.76
		air.fog_light_color = Color("461e34") if wide_l else Color("6b2648")
		air.fog_density = 0.16 if wide_l else 0.18
		air.adjustment_saturation = 1.04 if wide_l else 1.16
		sun.rotation_degrees = Vector3(-28,-146,0) if wide_l else Vector3(-26,-160,0)
	elif theme==2:
		air.ambient_light_color = Color("8ca8d4") if wide_l else Color("9cc8ff")
		air.ambient_light_energy = 0.38 if wide_l else 0.74
		air.fog_light_color = Color("1e3a6e") if wide_l else Color("224488")
		air.fog_density = 0.15 if wide_l else 0.16
		air.adjustment_saturation = 1.06 if wide_l else 1.14
		sun.rotation_degrees = Vector3(-30,-136,0) if wide_l else Vector3(-26,-160,0)
	elif theme==3:
		air.ambient_light_color = Color("9480b8") if wide_l else Color("b698ec")
		air.ambient_light_energy = 0.34 if wide_l else 0.68
		air.fog_light_color = Color("321a4e") if wide_l else Color("4a226c")
		air.fog_density = 0.20 if wide_l else 0.22
		air.adjustment_saturation = 1.05 if wide_l else 1.16
		bounce.light_color = Color("e84896")
		sun.rotation_degrees = Vector3(-26,-152,0) if wide_l else Vector3(-26,-160,0)
	elif theme==4:
		air.ambient_light_color = Color("c2a68c") if wide_l else Color("e4be9c")
		air.ambient_light_energy = 0.44 if wide_l else 0.78
		air.fog_light_color = Color("644438") if wide_l else Color("7a5040")
		air.fog_density = 0.11
		air.tonemap_exposure = 0.94
		air.adjustment_saturation = 1.06 if wide_l else 1.16
		sun.rotation_degrees = Vector3(-35,-118,0) if wide_l else Vector3(-26,-160,0)
	elif theme==5:
		air.ambient_light_color = Color("7eb6c6") if wide_l else Color("8ed8ea")
		air.ambient_light_energy = 0.36 if wide_l else 0.72
		air.fog_light_color = Color("14384a") if wide_l else Color("16445a")
		air.fog_density = 0.15 if wide_l else 0.16
		air.adjustment_saturation = 1.05 if wide_l else 1.15
		bounce.light_color = Color("36f2ff")
		sun.rotation_degrees = Vector3(-24,-152,0) if wide_l else Vector3(-26,-160,0)
	elif theme==6:
		air.ambient_light_color = Color("96acc8") if wide_l else Color("b2c8eb")
		air.ambient_light_energy = 0.42 if wide_l else 0.74
		air.fog_light_color = Color("2a3e60") if wide_l else Color("344a72")
		air.fog_density = 0.16 if wide_l else 0.17
		air.tonemap_exposure = 0.96 if wide_l else 0.98
		air.adjustment_saturation = 1.02 if wide_l else 1.12
		bounce.light_color = Color("8cc2ff")
		sun.rotation_degrees = Vector3(-31,-138,0) if wide_l else Vector3(-26,-160,0)
	else:
		air.ambient_light_energy = 0.40 if wide_l else (0.53 if is_ice else 0.62)
		air.fog_density = 0.16 if wide_l else (0.34 if dragon else (0.26 if is_ice else 0.28))
		sun.rotation_degrees = Vector3(-28,-132,0) if wide_l else Vector3(-26,-160,0)
	set_floor_radius(radius)
	if perimeter: perimeter.set_biome(theme,dragon,is_ice)
	if weather: weather.configure(theme,dragon,is_ice,floor_radius)
	if phase2_fx:
		phase2_fx.configure(theme,dragon,is_ice,floor_radius)
		phase2_fx.reset()
		dial.set_shader_parameter("phase2_crack",0.0)
	_apply_custom_map_visibility()
	_sync_accent_lights(theme)
	update_atmosphere()
	if mirrors:
		floor_mesh.material_override = hall.ice
	dust.process_material.gravity = Vector3(1.6,0.65,0) if dragon else Vector3(0.12,0.26,0.01)
	dust.draw_pass_1.size = Vector3(0.12,0.016,0.016) if dragon else Vector3(0.021,0.036,0.021)
	dust.draw_pass_1.material = ink("+e6f2ff" if theme==6 else ("+42f5ff" if theme==5 else ("+ff3b4e" if theme==4 else ("+c875ff" if theme==3 else ("+ff72a8" if theme==1 else ("+ff6b20" if dragon else "+ffc773"))))))

func animate(time:float, d,dawn:=0.0,gate_boost:=0.0):
	if perimeter: perimeter.animate_gate(time,gate_boost)
	if mist_layer_root:
		mist_layer_root.visible = floor_radius > 13.5 and not is_low and not is_reduced
		if mist_layer_root.visible and mist_layer_root.get_child_count() >= 3:
			mist_layer_root.get_child(0).rotation.y = time * 0.032
			mist_layer_root.get_child(1).rotation.y = -time * 0.021
			mist_layer_root.get_child(2).rotation.y = time * 0.013
	_animate_custom_map(time,d)
	var dt_w := clampf(time - last_animate_t,0.0,0.05) if last_animate_t >= 0.0 else (1.0 / 60.0)
	last_animate_t = time
	if weather:
		weather.advance(dt_w,d.phase,not is_low and not is_reduced and floor_radius > 13.5)
	if phase2_fx:
		var p2_e:float = phase2_fx.advance(dt_w,time,d.phase,not is_low and not is_reduced and floor_radius > 13.5 and d.outcome == "")
		if absf(p2_e - _last_p2_crack) > 0.001:
			_last_p2_crack = p2_e
			dial.set_shader_parameter("phase2_crack",p2_e)
			if p2_e > 0.005:
				var pc:Color = phase2_fx.biome_color
				dial.set_shader_parameter("phase2_col",Vector3(pc.r,pc.g,pc.b))
	# A changed sky uniform invalidates the radiance cache. Leave it alone during combat.
	if daylight!=dawn:
		daylight = dawn
		air.sky.sky_material.set_shader_parameter("daylight",dawn)
	# Cinematic Theater Stage Dimming during Q Ultimates & Signature Skill Scenes elevates VFX & rim-light contrast!
	var q_focus := 0.0
	if not is_low and not is_reduced and d.outcome=="":
		if d.action=="totality":
			q_focus = smoothstep(1.0,12.0,float(d.age))*(1.0-smoothstep(22.0,38.0,float(d.age)))
		elif d.TechniqueSpec.is_tech_action(d.action):
			var td:Array = d.TechniqueSpec.timing_for(d.action)
			q_focus = 0.78*smoothstep(0.0,5.0,float(d.age))*(1.0-smoothstep(float(td[0])+4.0,float(td[1]),float(d.age)))
		elif d.hero_id>0 and d.action in d.WeaponSpec.ARTS:
			q_focus = 0.55*sin(PI*clampf(float(d.age)/20.0,0.0,1.0))
	var wide_c := floor_radius > 13.5
	var base_amb := (0.38 if map_theme in [1,3,5] else (0.43 if map_theme in [4,6] else 0.40)) if wide_c else (0.40 if map_theme in [4,6] else (0.51 if d.mirrors!=null else 0.58))
	var base_fill := (0.52 if map_theme in [1,3,5] else 0.60) if wide_c else (0.64 if map_theme in [4,6] else (0.80 if d.mirrors!=null else 0.88))
	var base_con := 1.13 if wide_c else (1.095 if map_theme in [4,6] else (1.055 if d.mirrors!=null else 1.045))
	var want_sun_e := (1.52 if map_theme in [4,6] else 1.88)*(1.0-0.18*q_focus)
	var want_amb_e := base_amb*(1.0-0.44*q_focus)
	var want_fill_e := base_fill*(1.0-0.40*q_focus)
	var want_con := base_con+0.085*q_focus
	if wide_c and not is_low and not is_reduced and hero_rim_omni and boss_rim_omni:
		var h_rim_p:Vector3 = d.hero + Vector3(-1.6,2.35,-1.8)
		var b_y_off := 4.2 if d.encounter.id in ["sky_wyvern","eldritch"] else 3.1
		var b_rim_p:Vector3 = d.boss + Vector3(2.2,b_y_off,-2.2)
		if h_rim_p.distance_squared_to(_last_hero_rim) > 0.0025:
			_last_hero_rim = h_rim_p
			hero_rim_omni.position = h_rim_p
		if b_rim_p.distance_squared_to(_last_boss_rim) > 0.0025:
			_last_boss_rim = b_rim_p
			boss_rim_omni.position = b_rim_p
	if absf(want_sun_e - _last_sun_energy) > 0.0005:
		_last_sun_energy = want_sun_e
		sun.light_energy = want_sun_e
	if absf(want_amb_e - _last_amb_energy) > 0.0005:
		_last_amb_energy = want_amb_e
		air.ambient_light_energy = want_amb_e
	if absf(want_fill_e - _last_fill_energy) > 0.0005:
		_last_fill_energy = want_fill_e
		fill.light_energy = want_fill_e
	if absf(want_con - _last_contrast) > 0.0005:
		_last_contrast = want_con
		air.adjustment_contrast = want_con
	if spire and spire.visible:
		var arm := spire.get_node_or_null("Armillary")
		if arm:
			for r_idx in arm.get_child_count():
				var rg:Node3D = arm.get_child(r_idx)
				rg.rotation.y = time*(0.08 if r_idx%2==0 else -0.06)+r_idx*0.85
				rg.rotation.x = 0.52+r_idx*0.44+0.06*sin(time*0.4+r_idx)
	if d.mirrors:
		sun.light_color = Color("b9deff").lerp(Color("ffe6cb"),dawn)
		return
	if d.furnace:
		var f = d.furnace
		var heat:float = maxf(0.0,float(f.burning)/f.BURN_TICKS)
		bounce.light_energy = 1.12+1.63*heat
		bounce.position = Vector3(1.6,0.36,-1.6).lerp(f.axis*4.6+Vector3.UP*0.34,smoothstep(0,0.52,heat))
		var base_sun := Color("d6e6ff") if map_theme==6 else (Color("cca2ff") if map_theme==3 else (Color("ff8051") if d.phase==2 else Color("ffbe88")))
		sun.light_color = base_sun.lerp(Color("ffdec0"),dawn)
		dust.process_material.gravity = Vector3(-2.8 if d.phase==2 else 2.8,0.65,0)
		furnace.set_shader_parameter("keeper",d.hero)
		furnace.set_shader_parameter("knight",d.boss)
		furnace.set_shader_parameter("pour",Vector2(f.axis.x,f.axis.z))
		furnace.set_shader_parameter("cooled",Vector2(f.cool.x,f.cool.z))
		furnace.set_shader_parameter("spread",sin(f.sectors*f.SECTOR*0.5))
		furnace.set_shader_parameter("hub",f.HUB)
		furnace.set_shader_parameter("lane",f.LANE)
		furnace.set_shader_parameter("padding",d.HERO_RADIUS)
		furnace.set_shader_parameter("active",f.burning>0)
		furnace.set_shader_parameter("heat",float(f.burning)/f.BURN_TICKS)
		furnace.set_shader_parameter("reduced",not dust.visible)
		furnace.set_shader_parameter("progress",1.0-float(d.left)/d.duration)
		return
	for i in accent_lights.size():
		var al:OmniLight3D = accent_lights[i]
		if al.visible:
			if is_low or is_reduced:
				al.visible = false
			else:
				var flick := 0.86 + 0.14 * sin(time * (3.7 + float(i) * 1.1) + float(i) * 2.1) + 0.06 * cos(time * 7.3 + float(i))
				al.light_energy = accent_base_e[i] * flick
	for i in relics.size():
		relics[i].position.y = 1.7+sin(time*1.7+i)*0.24
		relics[i].rotation.y = sin(time+i)*0.5
	var k_sun := Color("fff0d4") if map_theme==4 else (Color("9beeff") if map_theme==5 else (Color("ff94b2") if map_theme==1 else (Color("ff9476") if d.phase == 2 else Color("ffc287"))))
	var want_sc := k_sun.lerp(Color("ffe5bb"),dawn)
	if not want_sc.is_equal_approx(_last_sun_col):
		_last_sun_col = want_sc
		sun.light_color = want_sc
	if _last_keeper.distance_squared_to(d.hero) > 0.00001:
		_last_keeper = d.hero
		dial.set_shader_parameter("keeper",d.hero)
	if _last_knight.distance_squared_to(d.boss) > 0.00001:
		_last_knight = d.boss
		dial.set_shader_parameter("knight",d.boss)

func _sync_accent_lights(theme:int):
	if accent_lights.size() < 2: return
	var allow := (not is_low) and (not is_reduced)
	var col := Color("ffae48")
	var p0 := Vector3(-6.8,4.6,-25.2)
	var p1 := Vector3(6.8,4.6,-25.2)
	var en0 := 1.85
	var en1 := 1.65
	match theme:
		0: col = Color("ffaa44"); p0 = Vector3(-9.5,5.2,-24.8); p1 = Vector3(9.5,5.2,-24.8); en0 = 2.0; en1 = 2.0
		1: col = Color("ff78a8"); p0 = Vector3(-6.5,4.2,-25.0); p1 = Vector3(6.5,4.2,-25.0); en0 = 1.5; en1 = 1.5
		2: col = Color("64d8ff"); p0 = Vector3(-6.6,5.8,-25.5); p1 = Vector3(6.6,5.8,-25.5); en0 = 1.9; en1 = 1.9
		3: col = Color("ff5824"); p0 = Vector3(-6.0,4.8,-26.5); p1 = Vector3(6.0,4.8,-26.5); en0 = 2.4; en1 = 2.2
		4: col = Color("ff9440"); p0 = Vector3(-6.2,4.4,-24.5); p1 = Vector3(6.2,4.4,-24.5); en0 = 1.6; en1 = 1.6
		5: col = Color("36f2ff"); p0 = Vector3(-4.5,3.8,-24.8); p1 = Vector3(4.5,3.8,-24.8); en0 = 2.1; en1 = 2.1
		6: col = Color("92ccff"); p0 = Vector3(-5.8,4.6,-25.2); p1 = Vector3(5.8,4.6,-25.2); en0 = 1.6; en1 = 1.6
	accent_base_e = [en0,en1]
	var pts := [p0,p1]
	for i in 2:
		var l:OmniLight3D = accent_lights[i]
		l.position = pts[i]
		l.light_color = col
		l.light_energy = accent_base_e[i] if allow else 0.0
		l.visible = allow

func _load_pbr_tex(path:String) -> Texture2D:
	if _pbr_cache.has(path):
		return _pbr_cache[path]
	var tex := load(path) as Texture2D
	_pbr_cache[path] = tex
	return tex

func _bind_pbr_floor(theme:int):
	if _pbr_bound_theme == theme:
		return
	_pbr_bound_theme = theme
	if theme in [1,4]:
		dial.set_shader_parameter("pbr_albedo",_load_pbr_tex(PBR_JSTONE_DIFF))
		dial.set_shader_parameter("pbr_normal",_load_pbr_tex(PBR_JSTONE_NOR))
		dial.set_shader_parameter("pbr_arm",_load_pbr_tex(PBR_JSTONE_ARM))
		dial.set_shader_parameter("pbr_uv_scale",0.25)
		dial.set_shader_parameter("pbr_normal_strength",0.92)
		dial.set_shader_parameter("pbr_albedo_mix",0.58)
	elif theme in [2,3]:
		dial.set_shader_parameter("pbr_albedo",_load_pbr_tex(PBR_ROCK_DIFF))
		dial.set_shader_parameter("pbr_normal",_load_pbr_tex(PBR_ROCK_NOR))
		dial.set_shader_parameter("pbr_arm",_load_pbr_tex(PBR_ROCK_ARM))
		dial.set_shader_parameter("pbr_uv_scale",0.20)
		dial.set_shader_parameter("pbr_normal_strength",1.05 if theme == 3 else 0.72)
		dial.set_shader_parameter("pbr_albedo_mix",0.64 if theme == 3 else 0.42)
	elif theme == 6:
		dial.set_shader_parameter("pbr_albedo",_load_pbr_tex(PBR_SNOW_DIFF))
		dial.set_shader_parameter("pbr_normal",_load_pbr_tex(PBR_SNOW_NOR))
		dial.set_shader_parameter("pbr_arm",_load_pbr_tex(PBR_SNOW_ARM))
		dial.set_shader_parameter("pbr_uv_scale",0.18)
		dial.set_shader_parameter("pbr_normal_strength",0.95)
		dial.set_shader_parameter("pbr_albedo_mix",0.66)
	else:
		dial.set_shader_parameter("pbr_albedo",_load_pbr_tex(PBR_SLATE_DIFF))
		dial.set_shader_parameter("pbr_normal",_load_pbr_tex(PBR_SLATE_NOR))
		dial.set_shader_parameter("pbr_arm",_load_pbr_tex(PBR_SLATE_ARM))
		dial.set_shader_parameter("pbr_uv_scale",0.22)
		dial.set_shader_parameter("pbr_normal_strength",0.88)
		dial.set_shader_parameter("pbr_albedo_mix",0.60)
