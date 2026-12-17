extends "res://game/art/forge.gd"

const MirrorHall = preload("res://game/art/mirror_hall.gd")
var hall:MirrorHall
var sun:DirectionalLight3D
var air:Environment
var dust:GPUParticles3D
var relics:Array[Node3D] = []
var dial := ShaderMaterial.new()
var furnace := ShaderMaterial.new()
var floor_mesh:MeshInstance3D
var ruins:Node3D
var caldera:Node3D
var porcelain := StandardMaterial3D.new()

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
	air.ambient_light_color = Color("9bb4ed")
	air.ambient_light_energy = 0.64
	air.tonemap_mode = Environment.TONE_MAPPER_ACES
	air.glow_enabled = true
	air.glow_intensity = 0.44
	air.fog_enabled = true
	air.fog_light_color = Color("8b799a")
	air.fog_density = 0.009
	air.fog_sky_affect = 0.025
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-37,-147,0)
	sun.light_color = Color("ffd6af")
	sun.light_energy = 1.84
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40
	add_child(sun)
	var cool := DirectionalLight3D.new()
	cool.rotation_degrees = Vector3(-48,38,0)
	cool.light_color = Color("94cdff")
	cool.light_energy = 0.84
	add_child(cool)
	# Keep a solid plinth beneath the engraved top, including in static exports.
	column(self,Vector3(0,-0.57,0),12.0,12.24,1.12,"232b43",128)
	floor_mesh = column(self,Vector3(0,-0.006,0),12.23,12.23,0.012,"232b43",128)
	dial.shader = preload("res://game/art/dial.gdshader")
	floor_mesh.material_override = dial
	hoop(self,Vector3(0,-0.047,0),12.23,0.055,"bb8752")
	column(self,Vector3(0,-0.54,0),12.21,12.26,0.12,"ac7855",128)
	column(self,Vector3(0,-2.2,0),7,12.0,2.2,"141b30",48)
	for i in 8:
		var axis := joint(self,Vector3.ZERO)
		axis.rotation.y = TAU*i/8
		var stone := joint(axis,Vector3(0,1.8,12.95))
		relics.append(stone)
		shard(stone,Vector3.ZERO,0.27,1.32,"18283c")
		shard(stone,Vector3(0,0,-0.176),0.11,0.68,"b58250")
		shard(stone,Vector3(0,0,-0.228),0.052,0.42,"+ffb349")
		hoop(stone,Vector3.ZERO,0.51,0.026,"d7a565").rotation.x = 1.11
	build_observatory()
	build_dust()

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
			var clock := joint(pier,Vector3(0,2.1,0))
			hoop(clock,Vector3.ZERO,1.63,0.11,"b68353").rotation.x = PI/2
			hoop(clock,Vector3.ZERO,1.33,0.062,"58868a").rotation = Vector3(1.08,0.38,0)
			shard(clock,Vector3.ZERO,0.36,1.2,"d59855")
		if i in [1,3,5,7]:
			var arch := joint(axis,Vector3(10.4,-1.8,z+5))
			hoop(arch,Vector3.ZERO,10.0,0.35,"223448").rotation.x = PI/2
			hoop(arch,Vector3.ZERO,9.45,0.075,"bd925c").rotation.x = PI/2
			for j in 9:
				if (j+i)%7==0: continue
				var rib := joint(arch,Vector3.ZERO)
				rib.rotation.z = (j-4)*PI/9
				block(rib,Vector3(0,10.56,0),Vector3(3.57,0.78,1.33),"304154")
				shard(rib,Vector3(0,10.43,-0.69),0.31,0.68,"9b794f")
		bake_sector(axis)
	build_skyline(joint(ruins,Vector3.ZERO),rng)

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
		column(island,Vector3.DOWN*size*1.7,0.08,size,3.4*size,"1c2642",6)
		column(island,Vector3.DOWN*0.27,size,size*1.02,0.6,"574049",6)
		if i in [0,1,36,37]: continue
		for j in [-1,0,1]:
			var height := size*rng.randf_range(0.4,1.8)
			var pos := Vector3(j*size*0.49,0,0.22*size*sin(i+j))
			var width := size*(0.28 if j==0 else 0.18)
			column(island,pos+Vector3.UP*height*0.5,width*1.1,width,height,"233545",6)
			column(island,pos+Vector3.UP*height,width*1.24,width*1.16,0.09*size,"574049",6)
			if (i+j)%3!=0:
				var roof := width*(2.0+sin(i+j))
				column(island,pos+Vector3.UP*(height+roof*0.5),width*1.2,0.008,roof,"1c2642",6)
		if i%2==0:
			shard(island,Vector3(size*0.95,-size*1.27,0),size*0.17,size*0.38,"1e293c")
	for sector in skyline.get_children(): bake_sector(sector)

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

func build_caldera():
	caldera = joint(self,Vector3.ZERO)
	furnace.shader = preload("res://game/art/furnace.gdshader")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2042
	for i in 6:
		var ridge := joint(caldera,Vector3.ZERO)
		ridge.rotation.y = TAU*(i+0.5)/6
		for j in range(-5,6):
			var height := rng.randf_range(2.0,12.0) if j!=0 else 15.0
			var rock := joint(ridge,Vector3(j*2.22,-5,rng.randf_range(23.0,30.0)))
			rock.rotation.z = rng.randf_range(-0.4,0.4)
			column(rock,Vector3.UP*height*0.5,2.78,1.15,height,"392238",6)
			column(rock,Vector3.UP*height,1.17,1.14,0.18,"+ff6423",6)
			column(rock,Vector3.UP*(height+0.75),1.14,0.12,1.33,"803846",6)
			shard(rock,Vector3(0,height*0.62,-1.78),0.13,height*0.25,"+ff6229")
		bake_sector(ridge)

func select_arena(dragon:bool,mirrors=null):
	if dragon and not caldera: build_caldera()
	if caldera: caldera.visible = dragon
	if mirrors and not hall:
		hall = MirrorHall.new()
		add_child(hall)
		hall.build(mirrors.sites)
	if hall: hall.visible = mirrors!=null
	ruins.visible = not dragon and not mirrors
	floor_mesh.material_override = furnace if dragon else dial
	air.fog_light_color = Color("bf533c") if dragon else Color("8b799a")
	if mirrors:
		floor_mesh.material_override = hall.ice
		air.fog_light_color = Color("7fb9f7")
	air.fog_density = 0.019 if dragon else 0.009
	dust.process_material.gravity = Vector3(1.6,0.65,0) if dragon else Vector3(0.12,0.26,0.01)

func animate(time:float, d):
	if d.mirrors:
		sun.light_color = Color("b9deff")
		return
	if d.furnace:
		var f = d.furnace
		sun.light_color = Color("ff8051") if d.phase==2 else Color("ffbe88")
		dust.process_material.gravity = Vector3(-1.6 if d.phase==2 else 1.6,0.65,0)
		furnace.set_shader_parameter("keeper",d.hero)
		furnace.set_shader_parameter("knight",d.boss)
		furnace.set_shader_parameter("pour",Vector2(f.axis.x,f.axis.z))
		furnace.set_shader_parameter("cooled",Vector2(f.cool.x,f.cool.z))
		furnace.set_shader_parameter("spread",sin(f.sectors*f.SECTOR*0.5))
		furnace.set_shader_parameter("hub",f.HUB)
		furnace.set_shader_parameter("lane",f.LANE)
		furnace.set_shader_parameter("padding",d.HERO_RADIUS)
		furnace.set_shader_parameter("active",f.burning>0)
		furnace.set_shader_parameter("progress",1.0-float(d.left)/d.duration)
		return
	for i in relics.size():
		relics[i].position.y = 1.7+sin(time*1.7+i)*0.24
		relics[i].rotation.y = sin(time+i)*0.5
	sun.light_color = Color("ff9476") if d.phase == 2 else Color("ffd6af")
	dial.set_shader_parameter("keeper",d.hero)
	dial.set_shader_parameter("knight",d.boss)
