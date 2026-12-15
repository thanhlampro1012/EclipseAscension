extends "res://game/art/forge.gd"

const HOT = "+ff562d"
const ICE = "+59ffff"
const SUN = "+ffb332"
var rings := []
var rails := []
var pool := []
var cursor := 0
var reduced := false

func _ready():
	for i in 3: rings.append(hoop(self,Vector3.ZERO,1,0.017,HOT))
	var stripe := ShaderMaterial.new()
	stripe.shader = preload("res://game/art/rail.gdshader")
	for i in 2:
		var rail := block(self,Vector3.ZERO,Vector3.ONE,HOT)
		rail.material_override = stripe
		rails.append(rail)
	for i in 20:
		var root := joint(self,Vector3.ZERO)
		var ring := hoop(root,Vector3.ZERO,1,0.026,ICE)
		var bits := []
		for j in 8:
			bits.append(shard(root,Vector3.ZERO,0.046,0.34,ICE))
		pool.append({"root":root,"ring":ring,"bits":bits,"life":0.0,"max":0.5,"size":1.0,"id":""})
	clear_fx()

func clear_fx():
	for item in pool:
		item.life = 0
		item.root.visible = false
	for m in rings+rails: m.visible = false

func warn(d):
	var active:bool = d.state=="wind" and d.outcome==""
	for m in rings+rails: m.visible = active
	if not active: return
	var v:Vector3 = d.end-d.origin
	var col := SUN if d.move=="ring" else HOT
	var radius:float = d.width+d.HERO_RADIUS
	var rise := Vector3.UP*0.065
	for i in 3:
		var r:MeshInstance3D = rings[i]
		r.material_override = ink(col)
		r.position = (d.origin if i==0 else d.end)+rise
		r.visible = i!=0 or v.length()>0.01
		var k:float = maxf(0.03,float(d.left)/d.duration) if i==2 else 1.0
		r.scale = Vector3(radius*k,1.55,radius*k)
	for i in 2:
		var bar:MeshInstance3D = rails[i]
		bar.visible = v.length()>0.01
		if bar.visible:
			bar.position = (d.origin+d.end)*0.5+rise+v.normalized().cross(Vector3.UP)*radius*(1 if i else -1)
			bar.rotation.y = atan2(v.x,v.z)
			bar.scale = Vector3(0.16,0.04,v.length())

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
	slot.life = slot.max
	slot.size = 1.0
	var tint := ICE
	match e.id:
		"quake":
			slot.size = d.width
			tint = HOT
		"strike":
			root.position = (d.origin+d.end)*0.5+Vector3.UP*0.94
			slot.size = d.width+0.5
			tint = HOT
		"hurt","shift": tint = HOT
		"parry","perfect","heal","break","hit","finish": tint = SUN
		"totality","echo": slot.size = 4.5 if e.id=="totality" else 2.2
		"slash":
			root.position += e.dir*1.24
			slot.size = 1.52
	slot.ring.material_override = ink(tint)
	for bit in slot.bits: bit.material_override = ink(tint)
	update_fx(0)

func update_fx(dt:float):
	for slot in pool:
		if slot.life<=0: continue
		slot.life -= dt
		if slot.life<=0:
			slot.root.visible = false
			continue
		var t:float = 1.0-slot.life/slot.max
		var size:float = slot.size*(1.0-pow(1.0-t,3.0))
		var ring:Node3D = slot.ring
		ring.scale = Vector3(maxf(0.01,size),1.0-t,maxf(0.01,size))
		ring.rotation = Vector3(0,0,0)
		if slot.id in ["slash","strike","echo"]: ring.rotation.z = 0.45-t*0.91
		if slot.id in ["parry","hit","hurt","perfect","heal","dash"]: ring.rotation.x = PI/2
		for i in 8:
			var bit:Node3D = slot.bits[i]
			var a := TAU*i/8 + 0.75*t
			bit.visible = not reduced or i%3==0
			bit.position = Vector3(cos(a)*size,(sin(3*a)+0.5)*size*0.66-t*t,sin(a)*size)
			bit.rotation = Vector3(0,-a,-1.1)
			bit.scale = Vector3.ONE*(1.0-t)*(2.6 if slot.id=="totality" else 1.0)
