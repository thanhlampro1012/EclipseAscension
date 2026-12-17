extends "res://game/art/forge.gd"

const NIGHT := "24204d"
const BLUE := "4256a8"
const LILAC := "9dacf1"
const SILVER := "c2e8fa"
const GOLD := "efbf77"
const ICE := "+69ecff"

var body:Node3D
var head:Node3D
var halo:Node3D
var gem:Node3D
var arms:Array[Node3D] = []
var train:Array[Node3D] = []
var rays:Array[Node3D] = []

func _ready():
	body = joint(self,Vector3.ZERO)
	# A fluted skirt, split into alternating facets around a dark underskirt.
	column(body,Vector3(0,0.66,0),0.72,0.22,1.12,NIGHT,12)
	column(body,Vector3(0,0.18,0),0.74,0.71,0.065,GOLD,12)
	for i in 12:
		var petal := joint(body,Vector3.UP*1.22)
		petal.rotation.y = TAU*i/12
		var fold := joint(petal,Vector3(0,0,-0.21))
		fold.rotation.x = 0.48
		facet(fold,Vector3.ZERO,[0,0.04,0.17,-0.71,0,-1.27,-0.17,-0.71],0.08,BLUE if i%2 else LILAC)
		shard(fold,Vector3(0,-0.91,-0.065),0.046,0.31,ICE if i%2==0 else GOLD)
		train.append(fold)
	column(body,Vector3(0,1.39,0),0.19,0.35,0.43,BLUE)
	column(body,Vector3(0,1.19,0),0.24,0.22,0.085,GOLD)
	column(body,Vector3(0,1.69,0),0.12,0.105,0.23,"bd9ca0")
	for i in 3:
		shard(body,Vector3(0,1.32+i*0.092,-0.25-i*0.041),0.24-i*0.034,0.18,SILVER).rotation.z = PI
	shard(body,Vector3(0,1.57,-0.39),0.095,0.19,ICE)
	head = joint(body,Vector3.UP*1.88)
	column(head,Vector3.ZERO,0.177,0.225,0.39,"efbfab",10)
	column(head,Vector3(0,0.16,0.06),0.28,0.19,0.26,SILVER,10)
	column(head,Vector3(0,0.16,0),0.253,0.27,0.075,GOLD,10)
	for i in 7:
		var peak := joint(head,Vector3.ZERO)
		peak.rotation.y = (i-3)*0.47
		shard(peak,Vector3(0,0.25,-0.24),0.071,0.46-0.068*absf(i-3),GOLD if i%2 else SILVER).rotation.x = -0.24
	shard(head,Vector3(0,0.15,-0.275),0.056,0.14,ICE)
	for s in [-1.0,1.0]:
		shard(head,Vector3(s*0.096,0.012,-0.18),0.028,0.088,NIGHT).rotation.z = -s*1.15
		shard(head,Vector3(s*0.22,0.03,-0.12),0.072,0.52,SILVER).rotation.z = PI+s*0.19
		shard(head,Vector3(s*0.17,-0.02,0.19),0.174,1.04,LILAC).rotation.x = PI-0.37
		var shoulder := joint(body,Vector3(s*0.34,1.6,0))
		arms.append(shoulder)
		shard(shoulder,Vector3(0,0.04,0),0.181,0.33,SILVER).rotation.z = -s*0.63
		column(shoulder,Vector3(0,-0.19,0),0.087,0.126,0.37,BLUE)
		var elbow := joint(shoulder,Vector3(0,-0.35,0))
		elbow.rotation.x = 0.74
		column(elbow,Vector3(0,-0.17,0),0.133,0.084,0.33,LILAC)
		column(elbow,Vector3(0,-0.33,0),0.14,0.14,0.043,GOLD)
		column(elbow,Vector3(0,-0.41,0),0.047,0.081,0.13,SILVER)
	halo = joint(body,Vector3(0,1.91,0.45))
	hoop(halo,Vector3.ZERO,0.79,0.018,GOLD).rotation.x = PI/2
	hoop(halo,Vector3.ZERO,0.73,0.012,ICE).rotation.x = PI/2
	for i in 12:
		var axis := joint(halo,Vector3.ZERO)
		axis.rotation.z = TAU*i/12
		var ray := joint(axis,Vector3.UP*0.86)
		rays.append(ray)
		shard(ray,Vector3.ZERO,0.096,0.79 if i%2==0 else 0.36,SILVER if i%2==0 else BLUE)
		shard(ray,Vector3(0,0.055,-0.076),0.034,0.27,ICE)
	gem = joint(body,Vector3(0,1.52,-0.83))
	shard(gem,Vector3.ZERO,0.112,0.33,ICE)
	hoop(gem,Vector3.ZERO,0.23,0.023,GOLD).rotation.x = PI/2

func pose(d,time:float):
	position = d.boss
	rotation.y = atan2(-d.face.x,-d.face.z)
	var wind:bool = d.state=="wind"
	var amount:float = smoothstep(0,0.76,1.0-float(d.left)/d.duration) if wind else 0.0
	var beam:float = amount if d.move=="prism" else 0.0
	var mark:float = amount if d.move=="frost" else 0.0
	var wave:float = amount if d.move=="snow" else 0.0
	var fall:bool = d.state=="break" or d.outcome=="won"
	var cast:float = 1.0-smoothstep(0,16,d.duration-d.left) if d.state=="recover" else 0.0
	var shift:float = sin(PI*d.left/d.duration) if d.state=="shift" else 0.0
	body.position.y = -0.18 if fall else 0.09+sin(time*2.3)*0.047+0.45*wave+0.35*shift
	body.rotation.x = -0.38 if fall else 0.12*mark-0.17*cast
	head.rotation.x = 0.14*mark-0.19*beam
	for i in 2:
		var side := 1.0 if i else -1.0
		arms[i].rotation.z = side*(0.18 if fall else 0.46+1.32*wave+1.4*shift+(1.92*mark if i else 0.0))
		arms[i].rotation.x = 0.11+beam*1.02+cast*0.6
	halo.rotation.z = 0.12*time+shift*PI
	halo.scale = Vector3.ONE*(0.78 if fall else 1.0+0.18*beam+0.37*shift)
	for i in rays.size():
		rays[i].position.y = 0.87+0.064*sin(2.7*time+i)+0.31*wave
		rays[i].rotation.z = 0.42 if d.phase==2 else 0.0
		train[i].rotation.x = 0.49+0.034*sin(time*2.7+i)+wave*0.25
	gem.visible = not fall
	gem.rotation.z = time*1.4
	gem.position.x = 0.86*mark
	gem.position.y = 1.46+0.091*sin(time*3.0)+0.69*mark
	gem.scale = Vector3.ONE*(0.63+1.5*beam+0.42*mark)
