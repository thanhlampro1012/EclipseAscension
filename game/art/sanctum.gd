extends "res://game/art/forge.gd"

var sun:DirectionalLight3D
var air:Environment
var dust:GPUParticles3D
var relics:Array[Node3D] = []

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
	air.ambient_light_color = Color("b8c7ff")
	air.ambient_light_energy = 0.82
	air.tonemap_mode = Environment.TONE_MAPPER_ACES
	air.glow_enabled = true
	air.glow_intensity = 0.62
	air.fog_enabled = true
	air.fog_light_color = Color("ad91ae")
	air.fog_density = 0.009
	air.fog_sky_affect = 0.06
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-37,-147,0)
	sun.light_color = Color("ffd6af")
	sun.light_energy = 2.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40
	add_child(sun)
	var cool := DirectionalLight3D.new()
	cool.rotation_degrees = Vector3(-48,38,0)
	cool.light_color = Color("94cfff")
	cool.light_energy = 0.62
	add_child(cool)
	column(self,Vector3(0,-0.56,0),12.0,12.68,1.12,"232b43",96)
	column(self,Vector3(0,-2.2,0),7,12.0,2.2,"141b30",48)
	for radius in [2.85,3.1,6.1,9.8,11.68,12.25]:
		hoop(self,Vector3.ZERO,radius,0.021 if radius < 11 else 0.048,"a87c50" if radius<11 else "+ffac4a")
	for i in 24:
		var root := joint(self,Vector3.ZERO)
		root.rotation.y = TAU*i/24
		block(root,Vector3(0,0.002,7.5),Vector3(0.018,0.005,8.74),"12192f")
		var mark := block(root,Vector3(0,0.009,10.73),Vector3(0.38,0.012,0.38),"c59456")
		mark.rotation.y = PI/4
		block(root,Vector3(0,0.018,10.73),Vector3(0.26,0.012,0.26),"152644").rotation.y = PI/4
		if i%3 == 0:
			var stone := joint(root, Vector3(0,1.8,12.95))
			relics.append(stone)
			shard(stone,Vector3.ZERO,0.27,1.32,"21273f")
			shard(stone,Vector3(0,0,-0.213),0.07,0.46,"+ffb349")
			hoop(stone,Vector3.ZERO,0.54,0.025,"d7a565").rotation.x = 1.11
	var rng := RandomNumberGenerator.new()
	rng.seed = 8589
	for i in 22:
		var root := joint(self,Vector3.ZERO)
		root.rotation.y = TAU*(i+0.36)/22
		var h := rng.randf_range(3.0,14.0)
		var z := rng.randf_range(24.0,37.0)
		var ruin := joint(root,Vector3(0,0,z))
		column(ruin,Vector3(0,-6,0),0.1,3.0,9.5,"292c48",6)
		column(ruin,Vector3(0,h/2-1.4,0),1.56,1.15,h,"35354b",8)
		for j in [0,1]:
			column(ruin,Vector3(0,h-1.5-j*0.68,0),1.52,1.6,0.27,"ba8657")
		shard(ruin,Vector3(0,h-1,0),1.27,h*0.48,"28304c")
		for j in [-1,1]:
			block(ruin,Vector3(j*0.58,h-3.8,-1.12),Vector3(0.063,2.32,0.1),"+ff924f")
		if i%3 == 1:
			hoop(ruin,Vector3(0,3.2,3.4),9,0.215,"966b4c").rotation.x = PI/2
	for i in 52:
		var a := TAU*i/52
		var v := Vector3(cos(a),0,sin(a))*rng.randf_range(45,78)
		column(self,v-Vector3.UP*8,rng.randf_range(6,19),0.02,rng.randf_range(20,65),"323451",6)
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

func animate(time:float, phase:int):
	for i in relics.size():
		relics[i].position.y = 1.7+sin(time*1.7+i)*0.24
		relics[i].rotation.y = sin(time+i)*0.5
	sun.light_color = Color("ff9476") if phase == 2 else Color("ffd6af")
