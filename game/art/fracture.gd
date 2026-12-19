extends "res://game/art/forge.gd"

# Cosmetic 3D crater slabs, ballistic rock debris and upward ember bounce light.
# Shared by the Knight's ground wave (ring) and the Dragon's shockwave (landing).
const LIFETIME := 0.77
const GRAVITY := 15.2
const RIM_SLABS := 12
const COUNT := 28

var cracks := ShaderMaterial.new()
var patch:MeshInstance3D
var chips:Array[MeshInstance3D] = []
var obsidian_mats:Array[StandardMaterial3D] = []
var porcelain_mats:Array[StandardMaterial3D] = []
var quake_light := OmniLight3D.new()
var span := 0.0
var age := 0.0
var radius := 0.0
var boundary := 0.0
var is_volcanic := false

func make_rock_mat(hex:String,glossy:bool,rim_glow:String="") -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = 0.30 if glossy else 0.18
	m.roughness = 0.23 if glossy else 0.42
	if rim_glow!="":
		m.emission_enabled = true
		m.emission = Color(rim_glow)
		m.emission_energy_multiplier = 0.38
	return m

func _ready():
	hide()
	var ground := PlaneMesh.new()
	ground.size = Vector2.ONE
	patch = place(self,ground,Vector3.UP*0.014,"142238")
	cracks.shader = preload("res://game/art/fracture.gdshader")
	patch.material_override = cracks
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	quake_light.shadow_enabled = false
	quake_light.omni_range = 7.4
	quake_light.omni_attenuation = 1.28
	quake_light.position = Vector3(0,0.44,0)
	quake_light.hide()
	add_child(quake_light)

	obsidian_mats = [
		make_rock_mat("15131d",true,"4a1408"),
		make_rock_mat("221c29",true),
		make_rock_mat("2f2533",true,"5c1909"),
		make_rock_mat("191824",true),
		make_rock_mat("3c2726",false,"6e1e0a"),
	]
	porcelain_mats = [
		make_rock_mat("22324c",true),
		make_rock_mat("18243b",true),
		make_rock_mat("3c516e",false),
		make_rock_mat("263b59",true),
		make_rock_mat("987051",false,"3d220d"),
	]

	for i in COUNT:
		var chip:MeshInstance3D
		if i<RIM_SLABS:
			# Thick tilted 3D crater-rim wedge slabs heaving around the impact point.
			chip = facet(self,Vector3.ZERO,[-0.34,-0.08,-0.24,0.22,0.08,0.28,0.36,0.12,0.26,-0.16,-0.06,-0.22],
				0.135,"242d47")
		else:
			# Sharp ballistic rock shards launched outward along the radial wave.
			chip = facet(self,Vector3.ZERO,[-0.21,0.04,-0.12,0.16,0.18,0.09,0.24,-0.05,-0.05,-0.14],
				0.088,"465671")
		chip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		chips.append(chip)

func strike(point:Vector3,width:float,edge:float,duration:float,volcanic:=false):
	position = point
	age = 0.0
	span = duration
	radius = width
	boundary = edge
	is_volcanic = volcanic
	patch.scale = Vector3(width*2,1,width*2)
	cracks.set_shader_parameter("arena_radius",edge)
	cracks.set_shader_parameter("radius",width)
	cracks.set_shader_parameter("volcanic",volcanic)
	var mats := obsidian_mats if volcanic else porcelain_mats
	for i in COUNT:
		chips[i].material_override = mats[i%mats.size()]
	quake_light.light_color = Color("ff6422" if volcanic else "ffa648")
	show()

func advance(dt:float,reduced:bool):
	if not visible:
		quake_light.hide()
		return
	age += dt
	if age>=LIFETIME:
		quake_light.hide()
		hide()
		return
	var wave := radius*(1.0-pow(1.0-minf(age/span,1.0),3.0))
	cracks.set_shader_parameter("wave",radius if reduced else wave)
	cracks.set_shader_parameter("fade",(0.55 if reduced else 1.0)*(1.0-smoothstep(0.46,LIFETIME,age)))
	cracks.set_shader_parameter("reduced",reduced)

	quake_light.visible = not reduced and age<0.54
	if quake_light.visible:
		var pulse := 1.0-smoothstep(0.04,0.54,age)
		quake_light.light_energy = (2.35 if is_volcanic else 1.35)*pulse

	for i in COUNT:
		var chip := chips[i]
		chip.visible = not reduced
		if reduced: continue
		if i<RIM_SLABS:
			# Heaving perimeter slabs: tilt sharply upward as the wave passes, then slam flush before 0.62 s.
			var ring_frac := 0.14+0.26*float(i%3)/2.0
			var start_t := span*(1.0-pow(1.0-ring_frac,1.0/3.0))
			var local_t := age-start_t
			var dur := 0.46+0.04*float(i%3)
			var angle := TAU*float(i)/float(RIM_SLABS)+0.17*sin(i*2.3)
			var axis := Vector3(cos(angle),0,sin(angle))
			var dist := ring_frac*radius*0.82
			chip.visible = local_t>=0.0 and local_t<dur and (position+axis*dist).length()<boundary-0.48
			if not chip.visible: continue
			var u := clampf(local_t/dur,0.0,1.0)
			# Fast upward heave, brief peak, decisive gravity slam back into the floor (<= 0.04 m at u -> 1).
			var lift := sin(pow(u,0.62)*PI)
			var height := (0.20+0.13*float(i%3)/2.0)*lift
			var scale_s := (1.08+0.28*cos(i*1.7))*(1.0-0.35*smoothstep(0.75,1.0,u))
			chip.position = axis*dist+Vector3.UP*(height+0.022)
			chip.rotation = Vector3(0.24+0.78*lift,-angle+PI*0.5,0.18*sin(i*3.1)*lift)
			chip.scale = Vector3(scale_s*1.18,scale_s*0.92,scale_s)
		else:
			var k := i-RIM_SLABS
			var fraction := 0.16+0.44*fmod(k*0.618034,1.0)
			var t := age-span*(1.0-pow(1.0-fraction,1.0/3.0))
			var angle := k*2.39996+0.35
			var speed := 2.85+0.82*sin(k*1.34)
			var flight := 2.0*speed/GRAVITY
			var drift := clampf(t,0.0,flight)
			var travel := fraction*radius+drift*(1.45+0.55*cos(k))
			var axis := Vector3(cos(angle),0,sin(angle))
			chip.visible = t>=0.0 and (position+axis*travel).length()<boundary-0.42
			if not chip.visible: continue
			var height := drift*(speed-GRAVITY*0.5*drift)
			var size := (0.96+0.36*cos(k*1.23))*(1.0-smoothstep(0.60,LIFETIME,age))
			chip.position = axis*travel+Vector3.UP*(height+0.052*size)
			chip.rotation = Vector3(PI*0.5+TAU*drift/flight,-angle,drift*4.8)
			chip.scale = Vector3.ONE*maxf(size,0.001)
