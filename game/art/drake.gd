extends "res://game/art/forge.gd"

const SCALE := "52253c"
const BLACK := "24192e"
const COPPER := "d68049"
const FIRE := "+ff7024"
var chest:Node3D
var head:Node3D
var jaw:Node3D
var throat:MeshInstance3D
var wings:Array[Node3D] = []
var feet:Array[Node3D] = []
var tail:Array[Node3D] = []
var focus_height := 0.45

func bone(parent:Node3D,a:Vector3,b:Vector3,r:float,tip:float,color:String):
	var part := column(parent,(a+b)*0.5,r,tip,a.distance_to(b),color,6)
	part.basis = Basis(Quaternion(Vector3.UP,(b-a).normalized()))

func _ready():
	chest = joint(self,Vector3.UP*1.2)
	bone(chest,Vector3(0,-0.15,1.12),Vector3(0,0,-0.41),0.32,0.75,BLACK)
	for i in 4:
		var plate := shard(chest,Vector3(0,0.33,0.85-i*0.39),0.44,0.58,SCALE)
		plate.rotation.x = 0.83
		shard(chest,Vector3(0,0.48,0.91-i*0.39),0.09,0.58,COPPER).rotation.x = 0.54
	for i in 3:
		shard(chest,Vector3(0,-0.39+i*0.19,-0.51),0.41+i*0.07,0.24,COPPER)
	bone(chest,Vector3(0,0.23,-0.3),Vector3(0,0.82,-0.83),0.51,0.31,SCALE)
	head = joint(chest,Vector3(0,0.83,-0.8))
	bone(head,Vector3.ZERO,Vector3(0,-0.1,-0.76),0.44,0.24,BLACK)
	shard(head,Vector3(0,0.21,-0.28),0.27,0.43,COPPER).rotation.x = 1.08
	jaw = joint(head,Vector3(0,-0.24,-0.08))
	bone(jaw,Vector3.ZERO,Vector3(0,-0.03,-0.66),0.23,0.13,SCALE)
	throat = shard(jaw,Vector3(0,0.11,-0.41),0.135,0.28,FIRE)
	throat.rotation.x = PI/2
	for side in [-1,1]:
		var s := float(side)
		bone(head,Vector3(s*0.25,0.14,0),Vector3(s*0.66,0.79,0.48),0.136,0.008,"ffcf87")
		bone(head,Vector3(s*0.28,0,0),Vector3(s*0.71,0.22,0.48),0.14,0.0,COPPER)
		shard(head,Vector3(s*0.26,0.065,-0.49),0.057,0.172,"+ffca54").rotation.z = -s*1.1
		bone(head,Vector3(s*0.18,-0.19,-0.63),Vector3(s*0.16,-0.43,-0.67),0.063,0,"ffda9e")
		var wing := joint(chest,Vector3(s*0.44,0.36,0.12))
		wings.append(wing)
		var elbow := Vector3(s*1.13,1.33,0.0)
		bone(wing,Vector3.ZERO,elbow,0.19,0.115,BLACK)
		bone(wing,elbow,elbow+Vector3(s*0.1,0.56,0.0),0.105,0.0,COPPER)
		var web := [Vector2(3.28,0.49),Vector2(2.5,-0.38),Vector2(1.68,-0.68),Vector2(0.8,-0.65),Vector2.ZERO]
		for j in web.size():
			var tip:Vector2 = web[j]
			bone(wing,elbow,Vector3(s*tip.x,tip.y,0.0),0.077,0.012,COPPER if j==0 else BLACK)
			if j==0: continue
			var last:Vector2 = web[j-1]
			var notch := tip.lerp(last,0.5).lerp(Vector2(1.13,1.33),0.17)
			for pair in [[last,notch],[notch,tip]]:
				facet(wing,Vector3(0,0,0.025),[elbow.x,elbow.y,s*pair[0].x,pair[0].y,s*pair[1].x,pair[1].y],0.06,"ad362e" if j%2 else "7d2338")
			bone(wing,elbow,Vector3(s*notch.x,notch.y,-0.035),0.031,0.008,FIRE)
		var leg := joint(chest,Vector3(s*0.45,-0.12,0.26))
		feet.append(leg)
		var knee := Vector3(s*0.32,-0.43,0.43)
		var foot := Vector3(s*0.18,-0.96,-0.22)
		bone(leg,Vector3.ZERO,knee,0.29,0.19,SCALE)
		bone(leg,knee,foot,0.18,0.12,BLACK)
		for j in 3:
			bone(leg,foot,foot+Vector3((j-1)*0.17,-0.11,-0.46),0.11,0.01,"ffc88a")
	var link := joint(chest,Vector3(0,-0.15,0.94))
	for i in 6:
		tail.append(link)
		bone(link,Vector3.ZERO,Vector3.BACK*0.52,0.3-i*0.041,0.26-i*0.041,SCALE)
		shard(link,Vector3(0,0.21-i*0.028,0.21),0.07,0.37-i*0.024,COPPER).rotation.x = 0.6
		link = joint(link,Vector3.BACK*0.52)
	shard(link,Vector3.ZERO,0.23,0.6,FIRE).rotation.x = PI/2

func pose(d,time:float):
	position = d.boss
	rotation.y = atan2(-d.face.x,-d.face.z)
	var wind:bool = d.state=="wind"
	var load:float = 1.0-float(d.left)/d.duration if wind else 0.0
	var down:bool = d.state=="break" or d.outcome=="won"
	var lift := 0.0
	if wind and d.move=="landing": lift = smoothstep(0,0.58,load)*smoothstep(0,12,d.left)
	if wind and d.move=="swoop": lift = smoothstep(0,0.8,load)*smoothstep(0,6,d.left)*0.46
	if d.state=="shift": lift = sin(PI*d.left/d.duration)*0.52
	var inhale := load if d.move=="breath" else 0.0
	var strike := 1.0-smoothstep(0,14,d.duration-d.left) if d.state=="recover" else 0.0
	chest.position.y = 1.2+lift*1.39-0.21*strike+0.052*sin(time*3.7) if not down else 0.63
	chest.rotation.x = -0.28 if down else 0.22*inhale-0.18*strike
	head.rotation.x = -0.18-inhale*0.18-strike*0.4
	jaw.rotation.x = -0.13-0.78*inhale-0.42*strike
	throat.scale = Vector3.ONE*(1.0+1.28*inhale)
	focus_height = lerpf(0.44,chest.position.y,smoothstep(0,0.6,lift))
	for i in 2:
		var side := 1.0 if i else -1.0
		wings[i].rotation.y = -side*(0.43+0.81*(load if d.move=="swoop" else 0.0))
		wings[i].rotation.z = side*(-0.55 if down else 0.13+0.17*sin(time*3.7)+0.58*inhale+lift*0.41)
		feet[i].rotation.x = 0.7*lift+side*0.24*sin(time*10) if d.state=="approach" else 0.7*lift
	for i in tail.size():
		tail[i].rotation.y = 0.25*sin(time*2.1-i*0.48)
		tail[i].rotation.x = 0.094*cos(time*2.1-i*0.6)
