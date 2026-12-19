extends "res://game/art/forge.gd"

const PALE := "9cd6f8"
const LENS := "365ca0"
const GOLD := "eeb577"
const BLUE := "+66d9ff"
const AMBER := "+ff9126"

var ice := ShaderMaterial.new()
var stands := []
var beams:Array[MeshInstance3D] = []
var beam_mats:Array[ShaderMaterial] = []
var prints:Node3D
var frost_crown:Node3D
var frost_spires:Array[Node3D] = []
var frost_burst:Node3D
var burst_spikes:Array[Node3D] = []
var crystal_wind_mat := ShaderMaterial.new()
var crystal_burst_mat := ShaderMaterial.new()
var vapour:MeshInstance3D
var steam := ShaderMaterial.new()
var panes:Array[ShaderMaterial] = []

func relocate(sites):
	for i in mini(stands.size(),sites.size()):
		stands[i].pier.position = sites[i]

func build(sites):
	ice.shader = preload("res://game/art/glass_floor.gdshader")
	for state in 3:
		var material := ShaderMaterial.new()
		material.shader = preload("res://game/art/looking_glass.gdshader")
		material.set_shader_parameter("selected",state==1)
		material.set_shader_parameter("sealed",state==2)
		panes.append(material)
	for point in sites:
		var pier := joint(self,point)
		column(pier,Vector3.UP*0.09,0.74,0.64,0.18,LENS)
		column(pier,Vector3.UP*0.2,0.59,0.54,0.055,"172042")
		hoop(pier,Vector3.UP*0.22,0.55,0.025,GOLD)
		# The low glyph stays readable when the camera passes through the glass.
		var glyph := joint(pier,Vector3.UP*0.24)
		var notch := joint(glyph,Vector3.ZERO)
		var cross_mark := joint(glyph,Vector3.ZERO)
		for s in [-1,1]:
			block(notch,Vector3(s*0.16,0,0),Vector3(0.092,0.022,0.51),BLUE).rotation.y = -s*0.78
			block(cross_mark,Vector3.ZERO,Vector3(0.084,0.024,0.88),BLUE).rotation.y = s*0.78
		var pane := joint(pier,Vector3.UP*1.64)
		shard(pane,Vector3(0,-0.49,0),0.84,2.16,"202e59")
		var glass := shard(pane,Vector3(0,-0.45,0.142),0.76,1.98,LENS)
		var frame := hoop(pane,Vector3.ZERO,0.86,0.036,GOLD)
		frame.rotation.x = PI/2
		frame.scale.z = 1.56
		var inner_ring := hoop(pane,Vector3(0,0,0.06),0.62,0.018,PALE)
		inner_ring.rotation.x = PI/2
		inner_ring.scale.z = 1.48
		var rune := joint(pane,Vector3(0,0,0.63))
		for s in [-1.0,1.0]:
			shard(pane,Vector3(s*0.74,-0.82,0),0.165,1.12,LENS).rotation.z = -s*0.22
			shard(pane,Vector3(s*0.82,0.34,-0.04),0.11,0.72,GOLD).rotation.z = s*0.28
			block(rune,Vector3(s*0.17,0,0),Vector3(0.055,0.53,0.055),BLUE).rotation.z = s*0.78
		var jewel := shard(pane,Vector3(0,1.46,0),0.23,0.62,BLUE)
		hoop(pane,Vector3(0,1.46,0),0.31,0.018,GOLD).rotation.x = PI/2
		var seal := joint(pane,Vector3(0,0,0.7))
		for s in [-1,1]:
			block(seal,Vector3.ZERO,Vector3(0.094,1.48,0.06),BLUE).rotation.z = s*0.66
			shard(seal,Vector3(s*0.42,0,0.02),0.09,0.58,PALE).rotation.z = -s*0.45
		var chips := joint(pier,Vector3.UP*0.23)
		for j in 9:
			shard(chips,Vector3.ZERO,0.135,0.22+0.11*(j%3),PALE if j%2 else LENS)
		stands.append({"pier":pier,"pane":pane,"glass":glass,"rune":rune,"jewel":jewel,"seal":seal,
			"glyph":glyph,"notch":notch,"cross_mark":cross_mark,"chips":chips,"age":0,"tick":-1,"high":false})
	for i in 2:
		var ray := block(self,Vector3.ZERO,Vector3.ONE,"+ff9c51" if i==0 else "+93eaff")
		var sheath_mat := ShaderMaterial.new()
		sheath_mat.shader = preload("res://game/art/prism_beam.gdshader")
		sheath_mat.set_shader_parameter("reflected_beam",i==1)
		beam_mats.append(sheath_mat)
		var quad := QuadMesh.new()
		quad.size = Vector2(1.0,1.0)
		for rot_z in [0.0,PI*0.5]:
			var sheath := MeshInstance3D.new()
			sheath.mesh = quad
			sheath.rotation = Vector3(PI*0.5,0.0,rot_z)
			sheath.scale = Vector3(5.6,1.0,1.0)
			sheath.material_override = sheath_mat
			sheath.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ray.add_child(sheath)
		ray.hide()
		beams.append(ray)
	prints = joint(self,Vector3.ZERO)
	steam.shader = preload("res://game/art/cold_ash.gdshader")
	vapour = column(prints,Vector3.UP*0.41,0.76,0.87,1.0,BLUE,48)
	vapour.material_override = steam
	for s in [-1.0,1.0]:
		var foot := joint(prints,Vector3(s*0.15,0.034,s*0.23))
		foot.rotation.y = -s*0.12
		for z in [-0.09,0.11]:
			var sole := column(foot,Vector3.BACK*z,0.129,0.129,0.012,"081025")
			sole.scale.z = 1.45 if z<0 else 0.90
			var stamp := column(foot,Vector3(0,0.01,z),0.093,0.093,0.012,BLUE)
			stamp.scale.z = 1.54 if z<0 else 0.83
	# 3D faceted ice crystal spires growing from the footprint centre (Ảnh 3b).
	crystal_wind_mat.shader = preload("res://game/art/ice_crystal.gdshader")
	frost_crown = joint(prints,Vector3.ZERO)
	for i in 14:
		var holder := joint(frost_crown,Vector3.ZERO)
		var spire := shard(holder,Vector3(0,0.28,0),0.12 if i<6 else 0.095,0.68 if i<6 else 0.52,PALE)
		spire.material_override = crystal_wind_mat
		spire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		frost_spires.append(holder)
	# Radial 3D ice spike eruption & shattering crystal shards upon frost detonation (instant peak on contact tick).
	crystal_burst_mat.shader = preload("res://game/art/ice_crystal.gdshader")
	frost_burst = joint(self,Vector3.ZERO)
	for i in 24:
		var holder := joint(frost_burst,Vector3.ZERO)
		var outer_ring := i>=10
		var spike := shard(holder,Vector3(0,0.46 if not outer_ring else 0.36,0),
			0.18 if not outer_ring else 0.14,1.18 if not outer_ring else 0.92,PALE)
		spike.material_override = crystal_burst_mat
		spike.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		burst_spikes.append(holder)
	frost_burst.hide()
	# Slender ice arches behind the six working mirrors leave the sightline clear.
	for i in sites.size():
		var arch := joint(self,Vector3.ZERO)
		arch.rotation.y = TAU*(i+0.5)/sites.size()
		# Dark ice cliffs behind the supports, below the active mirror crowns.
		for n in 18:
			var k:float = i*18+n
			var height := -2.9+2.4*cos(0.65*k)+1.31*sin(4.7*k)
			var centre := Vector3((n-8.5)*2.48,height,36+sin(k*2.3)*3.5)
			var cliff := joint(arch,centre)
			cliff.rotation.z = 0.19*sin(k)
			cliff.rotation.y = 0.48*cos(2.5*k)
			column(cliff,Vector3.DOWN*16,5.5,1.65,32,"0b1024" if n%2 else "121832",5)
			shard(cliff,Vector3.DOWN*0.93,1.92,1.24+0.93*cos(2*k),"1c2848")
		for side in [-1.0,1.0]:
			var pillar := joint(arch,Vector3(5.79*side,0,23))
			column(pillar,Vector3.DOWN*7.0,1.96,0.77,30,"151939",8)
			column(pillar,Vector3.DOWN*8.5,3.45,1.41,14,"172445",8)
			for n in 6:
				var ledge := joint(pillar,Vector3.ZERO)
				ledge.rotation.y = TAU*n/6
				shard(ledge,Vector3(0,-4.4,1.58),0.69,4.2+1.87*sin(i*7.2+n*2.3),"253358").rotation.x = 0.24
			column(pillar,Vector3.UP*8.1,1.09,1.16,0.34,GOLD,6)
			for y in [0.1,6.6]:
				column(pillar,Vector3.UP*y,1.32,1.27,0.21,GOLD,8)
				column(pillar,Vector3.UP*(y+0.31),1.43,1.22,0.4,LENS,8)
			for k in [-1,1]:
				shard(pillar,Vector3(k*0.63,1.36,-0.81),0.31,4.67,"385277")
				shard(pillar,Vector3(k*0.94,7.2,0),0.45,3.44,PALE).rotation.z = -k*0.28
			shard(pillar,Vector3.UP*9.8,1.38,6.4,"334775")
			shard(pillar,Vector3(0,1.6,-1.04),0.09,5.35,"83b5cf")
			hoop(pillar,Vector3.UP*10.2,1.42,0.065,GOLD).rotation.x = PI/2
			for j in 6:
				var rib := joint(arch,Vector3(0,3.4,23))
				rib.rotation.z = (j+0.5)*side*PI/12
				block(rib,Vector3.UP*6.08,Vector3(1.65,0.54,0.83),"324e83")
				block(rib,Vector3(0,5.78,-0.44),Vector3(1.63,0.082,0.12),PALE)
				block(rib,Vector3(0,6.36,-0.35),Vector3(1.71,0.094,0.23),GOLD)
				shard(rib,Vector3(0,6.11,-0.43),0.24,0.39,LENS)
				if j>1: shard(rib,Vector3.UP*5.42,0.16,1.53,PALE).rotation.z = PI
		# Floating crystal astrolabe finial suspended between the twin cathedral pillars.
		var crown := joint(arch,Vector3(0,11.6,23.5))
		shard(crown,Vector3.ZERO,0.52,1.65,PALE)
		hoop(crown,Vector3.ZERO,1.35,0.055,GOLD).rotation.x = PI/2
		get_parent().bake_sector(arch)

func beam(index:int,a:Vector3,b:Vector3,on:bool):
	var ray := beams[index]
	ray.visible = on and a.distance_to(b)>0.001
	if not ray.visible: return
	ray.position = (a+b)*0.5+Vector3.UP*1.04
	ray.rotation.y = atan2(b.x-a.x,b.z-a.z)
	ray.scale = Vector3(0.057,0.057,a.distance_to(b))

func fragments(stand:Dictionary,d,broken:bool,high:bool):
	stand.glyph.visible = not broken
	stand.chips.visible = broken
	if not broken:
		stand.tick = -1
		stand.age = 0
		stand.high = false
		return
	if stand.tick==d.ticks: return
	if stand.tick<0:
		stand.age = 0
		stand.high = high
	elif d.freeze==0:
		stand.age += 1
	if not high: stand.high = false
	stand.tick = d.ticks
	if stand.age>26: return
	for j:int in stand.chips.get_child_count():
		var piece:Node3D = stand.chips.get_child(j)
		var t := minf(1.0,float(stand.age)/(20+j))
		var rest := (j-3)*0.17
		var height := (0.48+0.28*(j%5)) if stand.high else 0.07
		piece.position = Vector3(rest*(0.5+t),0.14+height*(1.0-t*t)+0.74*t*(1.0-t),0.25*sin(j*3.7)*t)
		piece.rotation.z = (3-j)*(0.09+0.42*t)
		piece.rotation.x = t*(0.64 if j%2 else -0.74)

func animate(d,eye:Vector3,reduced:=false):
	var mirrors = d.mirrors
	var charge_val:float = 1.0-float(d.left)/float(d.duration)
	var full_radius:float = float(d.width)+float(d.HERO_RADIUS)
	prints.visible = d.state=="wind" and d.move=="frost" and d.outcome==""
	ice.set_shader_parameter("footprint",prints.visible)
	ice.set_shader_parameter("mist",prints.visible and mirrors.mist)
	vapour.visible = prints.visible and mirrors.mist and not reduced
	if vapour.visible:
		vapour.scale = Vector3(full_radius,0.78,full_radius)
		steam.set_shader_parameter("charge",charge_val)
	if prints.visible:
		prints.position = d.origin
		ice.set_shader_parameter("mist_center",d.origin)
		prints.rotation.y = atan2(d.face.x,d.face.z)
		frost_crown.visible = not reduced
		if frost_crown.visible:
			crystal_wind_mat.set_shader_parameter("cold_ash",mirrors.mist)
			crystal_wind_mat.set_shader_parameter("fade",0.55+0.45*charge_val)
			for i in frost_spires.size():
				var holder:Node3D = frost_spires[i]
				var inner:bool = i<6
				var ring_idx:int = i if inner else i-6
				var count:float = 6.0 if inner else 8.0
				var ang:float = TAU*float(ring_idx)/count + (0.0 if inner else 0.39)
				var rad:float = full_radius*(0.24 if inner else 0.54)*(0.45+0.55*charge_val)
				var grow:float = smoothstep(0.05 if inner else 0.24,0.68 if inner else 0.94,charge_val)
				holder.position = Vector3(cos(ang)*rad,0.0,sin(ang)*rad)
				holder.rotation = Vector3(0.0,-ang+PI*0.5,-(0.32 if inner else 0.58))
				var s:float = maxf(0.001,grow*(0.85+0.25*sin(i*2.1)))
				holder.scale = Vector3(s,s*(1.05 if inner else 0.88),s)
	var det_elapsed:int = int(d.duration)-int(d.left)
	frost_burst.visible = not reduced and d.move=="frost" and d.state=="recover" and d.outcome=="" and det_elapsed<18
	if frost_burst.visible:
		var bt:float = clampf(float(det_elapsed)/17.0,0.0,1.0)
		var burst_out:float = 1.0-pow(1.0-bt,3.0)
		frost_burst.position = d.origin
		crystal_burst_mat.set_shader_parameter("cold_ash",false)
		crystal_burst_mat.set_shader_parameter("fade",1.0-smoothstep(0.38,1.0,bt))
		for i in burst_spikes.size():
			var holder:Node3D = burst_spikes[i]
			var outer_ring:bool = i>=10
			var ring_i:int = i-10 if outer_ring else i
			var ring_n:float = 14.0 if outer_ring else 10.0
			var ang:float = TAU*float(ring_i)/ring_n + (0.22 if outer_ring else 0.0) + 0.08*sin(i*3.1)
			var base_r:float = 0.56 if outer_ring else 0.26
			var dist:float = full_radius*(base_r + 0.34*burst_out)*(0.82+0.18*(i%3)/2.0)
			# Instant full crystal spike silhouette at det_elapsed == 0 (contact tick), tapering smoothly.
			var erupt:float = (0.90 + 0.10*sin(minf(1.0,bt*4.0)*PI*0.5))*(1.0-smoothstep(0.45,1.0,bt))
			holder.position = Vector3(cos(ang)*dist,0.02,sin(ang)*dist)
			var tilt:float = (0.66 if outer_ring else 0.34) + 0.26*burst_out
			holder.rotation = Vector3(0.0,-ang+PI*0.5,-tilt)
			var sc:float = maxf(0.001,erupt*(1.18 if not outer_ring else 0.96)*(1.0-0.12*(i%2)))
			holder.scale = Vector3(sc*0.95,sc*1.36,sc*0.95)
	for mat in beam_mats:
		mat.set_shader_parameter("reduced",reduced)
	var firing:bool = d.state=="recover" and d.duration-d.left<8
	var tracing:bool = d.move=="prism" and (d.state=="wind" or firing) and d.outcome==""
	var bounced:bool = tracing and mirrors.reflected
	for i in stands.size():
		var stand:Dictionary = stands[i]
		var point:Vector3 = mirrors.sites[i]
		var chosen:bool = tracing and i==mirrors.index
		var axis:Vector3 = mirrors.normal if chosen else -point.normalized()
		if not mirrors.broken[i]: stand.pier.rotation.y = atan2(axis.x,axis.z)
		# When the camera backs through a stand, the floor cue stays in view.
		var facing_camera := point.dot(eye)<point.length_squared()
		fragments(stand,d,mirrors.broken[i],facing_camera and not reduced)
		stand.pane.visible = not mirrors.broken[i] and facing_camera
		stand.rune.visible = i!=mirrors.closed
		stand.rune.rotation.z = -0.66 if d.phase==2 else 0.0
		if chosen and mirrors.turn<0: stand.rune.rotation.z = 0.66
		stand.seal.visible = i==mirrors.closed
		stand.cross_mark.visible = stand.seal.visible
		stand.notch.visible = stand.rune.visible
		stand.notch.rotation.y = stand.rune.rotation.z
		stand.jewel.material_override = ink(AMBER if chosen and bounced else BLUE)
		stand.glass.material_override = panes[2 if i==mirrors.closed else (1 if chosen else 0)]
	ice.set_shader_parameter("keeper",d.hero)
	ice.set_shader_parameter("caster",d.origin if tracing else d.boss)
	ice.set_shader_parameter("pivot",d.end)
	ice.set_shader_parameter("target",mirrors.tip)
	ice.set_shader_parameter("tracing",tracing)
	ice.set_shader_parameter("reflected",bounced)
	ice.set_shader_parameter("firing",firing)
	ice.set_shader_parameter("radius",d.width+d.HERO_RADIUS)
	ice.set_shader_parameter("charge",1.0-float(d.left)/d.duration)
	beam(0,d.origin,d.end,tracing and firing)
	beam(1,d.end,mirrors.tip,bounced and firing)
