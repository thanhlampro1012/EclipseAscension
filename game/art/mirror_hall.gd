extends "res://game/art/forge.gd"

const PALE := "9cd6f8"
const LENS := "365ca0"
const GOLD := "eeb577"
const BLUE := "+66d9ff"
const AMBER := "+ff9126"

var ice := ShaderMaterial.new()
var stands := []
var beams:Array[MeshInstance3D] = []
var prints:Node3D

func build(sites):
	ice.shader = preload("res://game/art/glass_floor.gdshader")
	for point in sites:
		var pier := joint(self,point)
		column(pier,Vector3.UP*0.09,0.74,0.64,0.18,LENS)
		column(pier,Vector3.UP*0.2,0.59,0.54,0.055,GOLD)
		var pane := joint(pier,Vector3.UP*1.64)
		shard(pane,Vector3(0,-0.49,0),0.81,2.11,PALE)
		var glass := shard(pane,Vector3(0,-0.43,0.118),0.66,1.79,LENS)
		var frame := hoop(pane,Vector3.ZERO,0.84,0.034,GOLD)
		frame.rotation.x = PI/2
		frame.scale.z = 1.55
		var rune := joint(pane,Vector3(0,0,0.63))
		for s in [-1.0,1.0]:
			shard(pane,Vector3(s*0.71,-0.84,0),0.152,1.05,LENS).rotation.z = -s*0.2
			block(rune,Vector3(s*0.17,0,0),Vector3(0.055,0.53,0.055),BLUE).rotation.z = s*0.78
		var jewel := shard(pane,Vector3(0,1.42,0),0.21,0.56,BLUE)
		var seal := joint(pane,Vector3(0,0,0.7))
		for s in [-1,1]:
			block(seal,Vector3.ZERO,Vector3(0.094,1.45,0.06),BLUE).rotation.z = s*0.66
		var chips := joint(pier,Vector3.UP*0.23)
		for j in 5:
			var piece := shard(chips,Vector3((j-2)*0.18,0.08,0.14*sin(j*3.7)),0.12,0.21+0.11*(j%3),PALE if j%2 else LENS)
			piece.rotation.z = (2-j)*0.39
		stands.append({"pier":pier,"pane":pane,"glass":glass,"rune":rune,"jewel":jewel,"seal":seal,"chips":chips})
	for i in 2:
		var ray := block(self,Vector3.ZERO,Vector3.ONE,"+ffefe1")
		ray.hide()
		beams.append(ray)
	prints = joint(self,Vector3.ZERO)
	for s in [-1.0,1.0]:
		var foot := joint(prints,Vector3(s*0.15,0.034,s*0.23))
		foot.rotation.y = -s*0.12
		for z in [-0.09,0.11]:
			var stamp := column(foot,Vector3.BACK*z,0.093,0.093,0.012,BLUE)
			stamp.scale.z = 1.54 if z<0 else 0.83
	# Slender ice arches behind the six working mirrors leave the sightline clear.
	for i in sites.size():
		var arch := joint(self,Vector3.ZERO)
		arch.rotation.y = TAU*(i+0.5)/sites.size()
		for side in [-1.0,1.0]:
			var pillar := joint(arch,Vector3(5.79*side,0,23))
			column(pillar,Vector3.UP*1.0,1.42,0.77,14,"263668",6)
			column(pillar,Vector3.UP*8.1,1.09,1.16,0.34,GOLD,6)
			shard(pillar,Vector3.UP*9.6,1.32,6.0,"637ac7")
			shard(pillar,Vector3(0,1.6,-1.04),0.09,5.35,BLUE)
			for j in 6:
				var rib := joint(arch,Vector3(0,3.4,23))
				rib.rotation.z = (j+0.5)*side*PI/12
				block(rib,Vector3.UP*6.08,Vector3(1.65,0.54,0.83),"324e83")
				block(rib,Vector3(0,5.78,-0.44),Vector3(1.63,0.082,0.12),PALE)
				if j>1: shard(rib,Vector3.UP*5.42,0.16,1.53,PALE).rotation.z = PI
		get_parent().bake_sector(arch)

func beam(index:int,a:Vector3,b:Vector3,on:bool):
	var ray := beams[index]
	ray.visible = on and a.distance_to(b)>0.001
	if not ray.visible: return
	ray.position = (a+b)*0.5+Vector3.UP*1.04
	ray.rotation.y = atan2(b.x-a.x,b.z-a.z)
	ray.scale = Vector3(0.057,0.057,a.distance_to(b))

func animate(d,eye:Vector3):
	var mirrors = d.mirrors
	prints.visible = d.state=="wind" and d.move=="frost" and d.outcome==""
	ice.set_shader_parameter("mist",prints.visible and mirrors.mist)
	if prints.visible:
		prints.position = d.origin
		ice.set_shader_parameter("mist_center",d.origin)
		prints.rotation.y = atan2(d.face.x,d.face.z)
	var firing:bool = d.state=="recover" and d.duration-d.left<8
	var tracing:bool = d.move=="prism" and (d.state=="wind" or firing) and d.outcome==""
	var bounced:bool = tracing and mirrors.reflected
	for i in stands.size():
		var stand:Dictionary = stands[i]
		var point:Vector3 = mirrors.sites[i]
		var chosen:bool = tracing and i==mirrors.index
		var axis:Vector3 = mirrors.normal if chosen else -point.normalized()
		stand.pier.rotation.y = atan2(axis.x,axis.z)
		# When the camera backs through a stand, the floor cue stays in view.
		stand.pane.visible = not mirrors.broken[i] and point.dot(eye)<point.length_squared()
		stand.chips.visible = mirrors.broken[i]
		stand.rune.visible = i!=mirrors.closed
		stand.rune.rotation.z = -0.66 if d.phase==2 else 0.0
		if chosen and mirrors.turn<0: stand.rune.rotation.z = 0.66
		stand.seal.visible = i==mirrors.closed
		stand.jewel.material_override = ink(AMBER if chosen and bounced else BLUE)
		stand.glass.material_override = ink(PALE if i==mirrors.closed else ("794681" if chosen else LENS))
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
