extends "res://game/art/forge.gd"

const HOT = "+ff562d"
const ICE = "+59ffff"
const SUN = "+ffb332"
const WARNING_BORDER = 0.12
# Matches the motifs in impact.gdshader. Each active slot owns its fade time.
enum Mark { SWEEP, RUSH, PARRY, ECHO, MEND, SHATTER, ECLIPSE }
var plane := PlaneMesh.new()
var circle:Mesh
var warning:MeshInstance3D
var warning_ink := ShaderMaterial.new()
var pool := []
var cursor := 0
var reduced := false:
	set(value):
		reduced = value
		# Presets can change during pause, before the next physics tick.
		update_fx(0.0)

func _ready():
	plane.size = Vector2.ONE
	warning = place(self,plane,Vector3.ZERO,HOT)
	warning_ink.shader = preload("res://game/art/rail.gdshader")
	warning.material_override = warning_ink
	for i in 20:
		var root := joint(self,Vector3.ZERO)
		var ring := hoop(root,Vector3.ZERO,1,0.026,ICE)
		circle = ring.mesh
		var glyph := ShaderMaterial.new()
		glyph.shader = preload("res://game/art/impact.gdshader")
		var bits := []
		for j in 8:
			bits.append(shard(root,Vector3.ZERO,0.046,0.34,ICE))
		pool.append({"root":root,"ring":ring,"glyph":glyph,"bits":bits,"life":0.0,"max":0.5,"size":1.0,"id":""})
	clear_fx()

func clear_fx():
	for item in pool:
		item.life = 0
		item.root.visible = false
	warning.hide()

func warn(d):
	warning.visible = d.state=="wind" and d.outcome==""
	if not warning.visible: return
	var v:Vector3 = d.end-d.origin
	var half_length := v.length()*0.5
	var radius:float = d.width+d.HERO_RADIUS
	var pad := radius+WARNING_BORDER
	var extent := Vector2(pad,half_length+pad)*2.0
	warning.position = (d.origin+d.end)*0.5+Vector3.UP*0.045
	warning.rotation.y = atan2(v.x,v.z) if half_length>0.0 else 0.0
	warning.scale = Vector3(extent.x,1.0,extent.y)
	warning_ink.set_shader_parameter("extent",extent)
	warning_ink.set_shader_parameter("half_length",half_length)
	warning_ink.set_shader_parameter("radius",radius)
	warning_ink.set_shader_parameter("arena_radius",d.RADIUS)
	warning_ink.set_shader_parameter("wave",d.move=="ring")

func mark(slot:Dictionary,motif:Mark,span:Vector2,tilt:=0.0):
	var ring:MeshInstance3D = slot.ring
	ring.mesh = plane
	ring.material_override = slot.glyph
	# Stand the plane up before slanting the cut in the target's XY plane.
	ring.basis = Basis.IDENTITY if motif==Mark.RUSH else Basis(Vector3.BACK,tilt)*Basis(Vector3.RIGHT,PI/2)
	ring.scale = Vector3(span.x,1,span.y)
	slot.glyph.set_shader_parameter("motif",motif)
	slot.glyph.set_shader_parameter("hostile",slot.id=="strike")

func burst(e,d):
	if e.id=="warn": return
	var slot:Dictionary = pool[cursor]
	cursor = (cursor+1)%pool.size()
	var root:Node3D = slot.root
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
		"strike":
			# Stop before the nine-tick link ends, even with the second swing queued.
			slot.max = 0.14
			root.position = (d.origin+d.end)*0.5+Vector3.UP*0.84
			tint = HOT
			if d.move=="lance":
				mark(slot,Mark.RUSH,Vector2(d.width*2.0,d.origin.distance_to(d.end)))
			else:
				mark(slot,Mark.SWEEP,Vector2(d.width*2.0,1.23),-0.31 if d.move=="return" else 0.31)
		"parry","perfect":
			tint = SUN
			root.rotation.y = atan2(-d.facing.x,-d.facing.z)
			root.position += d.facing*0.68+Vector3.UP*0.51
			mark(slot,Mark.PARRY,Vector2(3.1,2.12))
		"hit","hurt","break":
			tint = HOT if e.id=="hurt" else SUN
			ring.visible = false
			slot.size = 1.65 if e.id=="break" else 0.87
			if e.id=="hit": root.position += Vector3.UP*0.5-e.dir*0.39
		"shift": tint = HOT
		"heal","finish": tint = SUN
		"totality":
			# Keep the expanding rim above the floor warning in the close Q shot.
			root.position.y += 1.05
			slot.size = 2.72
			mark(slot,Mark.ECLIPSE,Vector2(4.2,4.2),0.37)
		"echo":
			# Keep the seal on the near side of the cuirass, below the face.
			root.position += Vector3.UP*0.32-e.dir*0.76
			slot.size = 1.78
			var kind:String = d.Knight.MOVES[d.held_echo].kind
			var motif := Mark.MEND if kind=="seal" else (Mark.SHATTER if kind=="circle" else Mark.ECHO)
			mark(slot,motif,Vector2(3.86,2.32),0.29 if motif==Mark.ECHO else 0.0)
		"slash":
			var swing:String = e.action
			var air := swing in ["air1","air2"]
			var heavy := swing in ["heavy","plunge","counter"]
			root.position += e.dir*1.24-Vector3.UP*(0.45 if air else 0.0)
			slot.size = 0.77 if air else 1.28
			slot.max = 0.17 if air else 0.23
			var tilt := -0.41 if swing in ["light2","air2"] else 0.34
			mark(slot,Mark.SWEEP,Vector2(3.7,1.86) if heavy else Vector2(2.6,1.15),tilt)
	slot.life = slot.max
	if ring.mesh==circle: ring.material_override = ink(tint)
	for bit in slot.bits: bit.material_override = ink(tint)
	paint(slot,0.0)

func update_fx(dt:float):
	for slot in pool:
		if slot.life<=0: continue
		slot.life -= dt
		if slot.life<=0:
			slot.root.visible = false
			continue
		paint(slot,1.0-slot.life/slot.max)

func paint(slot:Dictionary,t:float):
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
		bit.visible = not reduced or i%3==0
		if not bit.visible: continue
		var a := TAU*i/8 + 0.75*t
		if ring.mesh==plane or not ring.visible:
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
