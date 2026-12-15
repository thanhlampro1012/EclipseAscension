extends "res://game/art/forge.gd"

# Local forward is -Z. Animation pivots are independent of the hurt volumes.
var enemy := false
var torso:Node3D
var mantle:Node3D
var arms:Array[Node3D] = []
var legs:Array[Node3D] = []
var sword:Node3D
var crown:Node3D
var wings:Node3D
var strips:Array[Node3D] = []
var glow:OmniLight3D
var rune:String
var trail := preload("res://game/art/ribbon.gd").new()
var reduced := false

func _init(is_enemy := false):
	enemy = is_enemy

func _ready():
	add_child(trail)
	var plate := "362941" if enemy else "254163"
	var pale := "ae6670" if enemy else "dbe4ea"
	var cloth := "971739" if enemy else "146487"
	var dark := "151328"
	var gold := "edb968"
	rune = "+ff4e28" if enemy else "+3decff"
	if enemy: scale = Vector3.ONE*1.58
	torso = joint(self,Vector3(0,0.96,0))
	column(torso,Vector3(0,0.29,0),0.195,0.315,0.52,plate).scale.z = 0.69
	column(torso,Vector3(0,0.095,0),0.23,0.22,0.096,gold).scale.z = 0.73
	shard(torso,Vector3(0,0.305,-0.173),0.19,0.252,pale)
	shard(torso,Vector3(0,0.376,-0.263),0.061,0.135,rune)
	var helm := joint(torso,Vector3(0,0.752,-0.024))
	column(helm,Vector3.ZERO,0.163,0.192,0.31,dark)
	column(helm,Vector3(0,0.17,0),0.204,0.086,0.136,pale)
	column(helm,Vector3(0,0.095,0),0.208,0.201,0.055,gold)
	facet(helm,Vector3(0,-0.02,-0.158),[-0.152,0.12,0.152,0.12,0.114,-0.06,0,-0.213,-0.114,-0.06],0.064,plate)
	shard(helm,Vector3(0,0.002,-0.217),0.148,0.022,rune)
	shard(helm,Vector3(0,0.123,-0.192),0.049,0.252,gold)
	mantle = joint(torso,Vector3(0,0.51,0.153))
	column(torso,Vector3(0,0.585,0),0.28,0.225,0.132,cloth)
	for i in range(-2,3):
		var flap := joint(mantle,Vector3(i*0.09,0,0.032*abs(i)))
		var length:float = 1.18-abs(i)*0.125 if enemy else 0.98-abs(i)*0.112
		facet(flap,Vector3.ZERO,[-0.079,0.03,0.079,0.03,0.127,-length*0.81,0,-length,-0.127,-length*0.81],0.039,cloth if i%2 else plate)
		shard(flap,Vector3(0,-length*0.74,0.031),0.038,0.186,gold)
		flap.rotation.z = i*0.136
		strips.append(flap)
	shard(mantle,Vector3(0,-0.179,0.122),0.11,0.19,gold)
	shard(mantle,Vector3(0,-0.179,0.19),0.057,0.114,rune)
	for s in [-1,1]:
		var horn := joint(helm,Vector3(0.149*s,0.1,0))
		horn.rotation.z = -s*0.52
		horn.rotation.x = 0.32
		shard(horn,Vector3.ZERO,0.076,0.46 if enemy else 0.225,gold if enemy else pale)
		var leg := joint(self,Vector3(s*0.137,0.946,0))
		legs.append(leg)
		column(leg,Vector3(0,-0.233,0),0.085,0.122,0.48,dark)
		column(leg,Vector3(0,-0.652,0),0.071,0.118,0.41,plate)
		shard(leg,Vector3(0,-0.496,-0.089),0.113,0.149,gold)
		block(leg,Vector3(0,-0.859,-0.034),Vector3(0.174,0.156,0.31),dark)
		var arm := joint(torso,Vector3(s*0.302,0.454,0))
		arms.append(arm)
		column(arm,Vector3(0,-0.266,0),0.079,0.095,0.54,dark)
		column(arm,Vector3(0,-0.43,0),0.086,0.117,0.229,pale)
		column(arm,Vector3(0,-0.54,0),0.088,0.088,0.077,gold)
		column(arm,Vector3(0,-0.615,0),0.085,0.082,0.103,dark)
		column(arm,Vector3.ZERO,0.193,0.104,0.235,pale)
		column(arm,Vector3(0,-0.09,0),0.198,0.19,0.033,gold)
		shard(arm,Vector3(s*0.128,0.024,0),0.101,0.29 if enemy else 0.145,plate).rotation.z = -s*0.59
	sword = joint(arms[1],Vector3(0,-0.62,0))
	column(sword,Vector3.ZERO,0.038,0.038,0.51,dark)
	shard(sword,Vector3(0,0.21,0),0.291,0.089,gold)
	var blade_length := 1.92 if enemy else 1.56
	facet(sword,Vector3.ZERO,[-0.065,0.19,-0.122,0.47,0,blade_length,0.122,0.47,0.065,0.19],0.053,pale)
	for z in [-1,1]:
		shard(sword,Vector3(0,0.52,z*0.051),0.046,blade_length-0.59,rune)
	shard(sword,Vector3(0,-0.24,0),0.063,0.089,gold)
	crown = joint(torso,Vector3(0,0.812,0.26))
	hoop(crown,Vector3.ZERO,0.52 if enemy else 0.295,0.014 if enemy else 0.008,gold).rotation.x = PI/2
	if enemy:
		for i in 12:
			var spoke := joint(crown,Vector3.ZERO)
			spoke.rotation.z = i*TAU/12
			shard(spoke,Vector3(0,0.53,0),0.039,0.13 if i%3 else 0.245,rune)
	wings = joint(torso,Vector3(0,0.32,0.26))
	if enemy:
		for s in [-1,1]:
			for i in 5:
				var feather := joint(wings,Vector3(s*(0.31+i*0.082),0.06,0.13+i*0.068))
				feather.rotation.z = -s*(0.49+i*0.32)
				shard(feather,Vector3(0,0.61,0),0.148,1.28-i*0.14,plate)
				shard(feather,Vector3(0,0.77,-0.079),0.059,1.15-i*0.14,rune)
	glow = OmniLight3D.new()
	glow.light_color = Color(rune.substr(1))
	glow.omni_range = 2.5
	glow.position = Vector3(0,1.26,-0.6)
	add_child(glow)

func pose(d, time:float):
	position = d.boss if enemy else d.hero
	var f:Vector3 = d.face if enemy else d.facing
	rotation.y = atan2(-f.x,-f.z)
	var stride:float = sin(time*12.0) if (d.state=="approach" if enemy else d.walking) else 0.0
	var wind:bool = enemy and d.state=="wind"
	var down:bool = (d.state=="break" or d.outcome=="won") if enemy else (d.action=="hurt" or d.outcome=="lost")
	var flying:bool = not enemy and d.hero.y>0
	var load := 0.0
	var cut := 0.0
	if enemy:
		if wind: load = 1.0-float(d.left)/d.duration
		if d.state in ["recover","link"]: cut = maxf(0,1.0-(d.duration-d.left)/21.0)
		wings.visible = d.phase==2
		wings.rotation.x = 0.16*sin(time*3)
		crown.rotation.z = time*0.39
	elif d.ATTACKS.has(d.action):
		var at:float = d.ATTACKS[d.action][0]
		if d.age < at: load = d.age/at
		else: cut = maxf(0,1.0-(d.age-at)/12.0)
	var defend:bool = not enemy and (d.action=="parry" or d.guard)
	var lean:bool = not enemy and d.action=="dash"
	torso.position.y = 0.96 + 0.017*sin(time*3) - (0.21 if down else 0.0)
	torso.rotation = Vector3(-0.85 if down else (-0.62 if lean else -0.08-0.18*cut),0.68*load-0.78*cut,0)
	legs[0].rotation.x = 0.22+stride*0.48+(0.64 if flying else 0.0)
	legs[1].rotation.x = -0.22-stride*0.48
	arms[0].rotation = Vector3(0.94 if defend else 0.26-stride*0.38,0,-0.26-cut*0.64)
	arms[1].rotation = Vector3(1.23 if defend else 0.34+load*2.23+cut*0.96,0,0.28+load*0.8)
	sword.rotation = Vector3(-2.04 if defend else -2.22+load*0.61-cut*0.33,0.34,0.92 if defend else -0.91)
	mantle.rotation.x = -0.32-absf(stride)*0.38-(0.61 if flying or lean else 0.0)
	for i in strips.size(): strips[i].rotation.x = -0.125*sin(time*4+i*0.67)
	glow.light_energy = 0.27+load*1.65+cut*0.62+(1.0 if defend else 0.0)
	if not d.freeze or d.outcome!="":
		# A new swing must not bridge the previous arc across the boss.
		if not enemy and d.age==1 and d.ATTACKS.has(d.action): trail.history.clear()
		trail.trace(sword,1.92 if enemy else 1.56,Color(rune.substr(1)),(load>0.38 or cut>0.26) and d.outcome=="",reduced)
