extends "res://game/art/forge.gd"

var sun:DirectionalLight3D
var air:Environment
var dust:GPUParticles3D
var relics:Array[Node3D] = []
var dial := ShaderMaterial.new()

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
	var face := column(self,Vector3(0,-0.006,0),12.23,12.23,0.012,"232b43",128)
	dial.shader = preload("res://game/art/dial.gdshader")
	face.material_override = dial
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
	var ruins := joint(self,Vector3.ZERO)
	# The gap between the first two pylons frames the eclipsed sun.
	for i in 10:
		var axis := joint(ruins,Vector3.ZERO)
		axis.rotation.y = PI+0.35+(i-0.5)*TAU/10.0
		var h:float = [7,10,3,14,5,8,2,12,5,3][i]
		var z := rng.randf_range(25.0,33.0)
		var pier := joint(axis,Vector3(0,h,z))
		column(pier,Vector3(0,-h-6,0),0.24,2.4,10,"182238",6)
		column(pier,Vector3(0,-h/2-0.7,0),1.75,1.16,h+1.4,"24374a")
		column(pier,Vector3(0,-0.5,0),1.17,1.8,0.94,"315265")
		column(pier,Vector3.ZERO,1.79,1.83,0.18,"b78855")
		column(pier,Vector3(0,0.28,0),1.64,1.57,0.42,"162a40")
		for s in [-1,1]:
			var fin := shard(pier,Vector3(s*1.3,-0.7,0),0.38,2.65,"49706d")
			fin.rotation.z = -s*0.15
			block(pier,Vector3(s*0.66,-h/2-0.7,-1.24),Vector3(0.19,h,0.29),"885840").rotation.x = 0.053
		shard(pier,Vector3(0,-h*0.5-0.4,-1.45),0.13,h*0.37,"+ffa756")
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
	build_skyline(joint(ruins,Vector3.ZERO),rng)
	# Background structures stand outside the court. Keep shadows for actors and relics.
	for piece in ruins.find_children("*","MeshInstance3D",true,false):
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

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
	for sector in skyline.get_children():
		var batches := {}
		for island in sector.get_children():
			for piece in island.get_children():
				var material = piece.material_override
				if not batches.has(material):
					batches[material] = SurfaceTool.new()
					batches[material].begin(Mesh.PRIMITIVE_TRIANGLES)
				batches[material].append_from(piece.mesh,0,island.transform*piece.transform)
			island.free()
		for material in batches:
			var cluster := MeshInstance3D.new()
			cluster.mesh = batches[material].commit()
			cluster.material_override = material
			sector.add_child(cluster)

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

func animate(time:float, d):
	for i in relics.size():
		relics[i].position.y = 1.7+sin(time*1.7+i)*0.24
		relics[i].rotation.y = sin(time+i)*0.5
	sun.light_color = Color("ff9476") if d.phase == 2 else Color("ffd6af")
	dial.set_shader_parameter("keeper",d.hero)
	dial.set_shader_parameter("knight",d.boss)
