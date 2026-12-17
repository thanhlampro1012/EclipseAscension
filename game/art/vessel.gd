extends "res://game/art/forge.gd"

const PairRig = preload("res://game/art/pair_rig.gd")

# Local forward is -Z. Animation pivots are independent of the hurt volumes.
var enemy := false
var torso:Node3D
var mantle:Node3D
var arms:Array[Node3D] = []
var legs:Array[Node3D] = []
var sword:Node3D
var procedural_grip:Node3D
var twins:Array[Node3D] = []
var dual := false
var pair:PairRig
var crown:Node3D
var wings:Node3D
var strips:Array[Node3D] = []
var glow:OmniLight3D
var rune:String
var trail := preload("res://game/art/ribbon.gd").new()
var reduced := false:
	set(value):
		reduced = value
		if reduced: clear_trail()

func clear_trail():
	trail.history.clear()
	trail.strip.clear_surfaces()

func _init(is_enemy := false):
	enemy = is_enemy

func _ready():
	add_child(trail)
	var plate := "39263f" if enemy else "1c4261"
	var pale := "a24b59" if enemy else "cedfe5"
	var cloth := "8e1032" if enemy else "096984"
	var dark := "101024"
	var gold := "e5a457" if enemy else "eaba70"
	rune = "+ff4e28" if enemy else "+3decff"
	for tint in [plate,pale,gold,dark,cloth]:
		var surface := ink(tint)
		surface.metallic = 0.56 if tint==gold else (0.0 if tint==cloth else 0.32)
		surface.roughness = 0.73 if tint==cloth else 0.36
		surface.rim_enabled = true
		surface.rim = 0.19 if tint==dark else 0.36
		surface.rim_tint = 0.72
	ink(rune).emission_energy_multiplier = 1.72
	if enemy: scale = Vector3.ONE*1.58
	torso = joint(self,Vector3(0,0.96,0))
	column(torso,Vector3(0,0.29,0),0.195,0.315,0.52,plate).scale.z = 0.69
	column(torso,Vector3(0,0.095,0),0.23,0.22,0.096,gold).scale.z = 0.73
	# Overlapping breastplate, gorget and the inset hour mark.
	for s in [-1,1]:
		var chest := joint(torso,Vector3(s*0.125,0.39,-0.163))
		chest.rotation.y = -s*0.38
		chest.rotation.z = s*0.32
		facet(chest,Vector3.ZERO,[-0.15,0.09,0.09,0.15,0.159,0.018,0.02,-0.18,-0.14,-0.09],0.066,pale)
		shard(chest,Vector3(0,-0.03,-0.06),0.029,0.14,gold).rotation.z = -s*0.72
		var skirt := facet(torso,Vector3(s*0.185,0.016,-0.074),[-0.086,0.064,0.086,0.064,0.116,-0.17,0,-0.31,-0.10,-0.16],0.061,plate)
		skirt.rotation = Vector3(0.28,-s*0.49,s*0.3)
	facet(torso,Vector3(0,0.064,-0.18),[-0.102,0.035,0.102,0.035,0.09,-0.28,0,-0.4,-0.09,-0.28],0.026,cloth).rotation.x = 0.2
	shard(torso,Vector3(0,0.108,-0.209),0.072,0.074,gold).rotation.z = PI
	shard(torso,Vector3(0,0.353,-0.218),0.126,0.198,gold).rotation.z = PI
	shard(torso,Vector3(0,0.357,-0.274),0.082,0.151,dark).rotation.z = PI
	shard(torso,Vector3(0,0.361,-0.312),0.039,0.102,rune).rotation.z = PI
	var helm := joint(torso,Vector3(0,0.752,-0.024))
	column(helm,Vector3.ZERO,0.163,0.192,0.31,dark)
	column(helm,Vector3(0,0.158,0),0.203,0.072,0.155,plate,10)
	column(helm,Vector3(0,0.095,0),0.208,0.201,0.035,gold,10)
	facet(helm,Vector3(0,-0.02,-0.158),[-0.152,0.12,0.152,0.12,0.114,-0.06,0,-0.213,-0.114,-0.06],0.064,plate)
	for s in [-1,1]:
		var cheek := joint(helm,Vector3(0.136*s,-0.026,-0.116))
		cheek.rotation.y = -s*0.58
		facet(cheek,Vector3.ZERO,[-0.069,0.114,0.069,0.115,0.072,-0.045,0,-0.169,-0.071,-0.04],0.041,pale)
		shard(helm,Vector3(s*0.075,0.01,-0.219),0.076,0.029,rune).rotation.z = s*0.235
		shard(helm,Vector3(s*0.094,0.073,-0.187),0.109,0.066,gold).rotation.z = s*0.27
	shard(helm,Vector3(0,-0.007,-0.232),0.032,0.174,gold).rotation.z = PI
	shard(helm,Vector3(0,0.123,-0.207),0.065,0.252,gold)
	shard(helm,Vector3(0,0.131,-0.246),0.029,0.104,rune)
	shard(helm,Vector3(0,0.082,0.18),0.096,0.183,pale).rotation.z = PI
	mantle = joint(torso,Vector3(0,0.51,0.153))
	column(torso,Vector3(0,0.568,0),0.282,0.207,0.13,cloth)
	column(torso,Vector3(0,0.544,0),0.279,0.26,0.031,gold)
	for i in range(-2,3):
		var flap := joint(mantle,Vector3(i*0.09,0,0.032*abs(i)))
		var length:float = 1.18-abs(i)*0.125 if enemy else 0.98-abs(i)*0.112
		facet(flap,Vector3.ZERO,[-0.079,0.03,0.079,0.03,0.127,-length*0.81,0,-length,-0.127,-length*0.81],0.039,cloth if i%2 else plate)
		var hem := facet(flap,Vector3(0,0,0.027),[-0.119,-length*0.78,0,-length*0.91,0.119,-length*0.78,0,-length*0.981],0.011,gold)
		hem.scale.x = 0.94
		shard(flap,Vector3(0,-length*0.72,0.04),0.026,0.192,pale)
		flap.rotation.z = i*0.136
		strips.append(flap)
	shard(mantle,Vector3(0,-0.16,0.114),0.145,0.28,gold).rotation.z = PI
	shard(mantle,Vector3(0,-0.16,0.17),0.105,0.208,dark).rotation.z = PI
	shard(mantle,Vector3(0,-0.16,0.221),0.053,0.147,rune).rotation.z = PI
	for s in [-1,1]:
		var horn := joint(helm,Vector3(0.149*s,0.1,0))
		horn.rotation.z = -s*0.52
		horn.rotation.x = 0.32
		facet(horn,Vector3.ZERO,[-0.071,-0.082,0.064,-0.081,0.067,0.14,0,0.47 if enemy else 0.249,-0.066,0.135],0.063,gold if enemy else pale)
		shard(horn,Vector3(0,0.057,-0.05),0.033,0.264 if enemy else 0.166,plate)
		var leg := joint(self,Vector3(s*0.137,0.946,0))
		legs.append(leg)
		column(leg,Vector3(0,-0.233,0),0.085,0.122,0.48,dark)
		column(leg,Vector3(0,-0.652,0),0.071,0.118,0.41,plate)
		shard(leg,Vector3(0,-0.488,-0.084),0.118,0.18,gold).rotation.z = PI
		shard(leg,Vector3(0,-0.49,-0.118),0.095,0.254,pale).rotation.z = PI
		column(leg,Vector3(0,-0.789,0),0.098,0.094,0.036,gold)
		column(leg,Vector3(0,-0.861,-0.05),0.103,0.087,0.154,dark).scale.z = 1.72
		facet(leg,Vector3(0,-0.875,-0.12),[-0.096,-0.048,-0.085,0.054,0,0.096,0.085,0.054,0.096,-0.048],0.136,plate)
		var arm := joint(torso,Vector3(s*0.302,0.454,0))
		arms.append(arm)
		column(arm,Vector3(0,-0.266,0),0.079,0.095,0.54,dark)
		column(arm,Vector3(0,-0.43,0),0.086,0.117,0.229,plate)
		shard(arm,Vector3(0,-0.422,-0.089),0.088,0.177,pale)
		column(arm,Vector3(0,-0.54,0),0.088,0.088,0.077,gold)
		column(arm,Vector3(0,-0.615,0),0.085,0.082,0.103,dark)
		column(arm,Vector3(0,-0.11,0),0.176,0.138,0.138,plate)
		column(arm,Vector3.ZERO,0.204,0.112,0.224,pale)
		column(arm,Vector3(0,-0.09,0),0.211,0.199,0.038,gold)
		shard(arm,Vector3(s*0.065,-0.05,-0.149),0.104,0.182,plate).rotation.z = PI+s*0.34
		shard(arm,Vector3(s*0.128,0.024,0),0.101,0.29 if enemy else 0.145,plate).rotation.z = -s*0.59
	sword = joint(arms[1],Vector3(0,-0.62,0))
	procedural_grip = sword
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
				var height := 1.28-i*0.14
				facet(feather,Vector3(0,0.61,0),[-0.105,-0.54,0.112,-0.44,0.169,0.06,0,height,-0.165,0.16],0.104,plate)
				shard(feather,Vector3(0,0.68,-0.074),0.082,height*0.81,pale)
				shard(feather,Vector3(0,0.77,-0.12),0.035,height*0.69,rune)
	glow = OmniLight3D.new()
	glow.light_color = Color(rune.substr(1))
	glow.omni_range = 2.5
	glow.position = Vector3(0,1.26,-0.6)
	add_child(glow)

func equip_twins(enabled:bool):
	if enemy or dual==enabled: return
	clear_trail()
	dual = enabled
	procedural_grip.visible = not enabled
	if enabled and twins.is_empty():
		for i in 2:
			var grip := joint(arms[i],Vector3(0,-0.62,0))
			twins.append(grip)
			var tint := rune if i else "+ffb353"
			column(grip,Vector3.ZERO,0.037,0.037,0.39,"101024")
			shard(grip,Vector3(0,0.145,0),0.22,0.078,"eaba70")
			facet(grip,Vector3.ZERO,[-0.058,0.15,-0.109,0.39,0.13,1.13,0.117,0.42,0.052,0.15],0.043,"cedfe5")
			for side in [-1,1]:
				facet(grip,Vector3(0,0,side*0.044),[-0.053,0.32,0.099,0.96,0.054,0.37,0.0,0.19],0.006,tint)
			shard(grip,Vector3(0,-0.18,0),0.063,0.093,tint)
	for grip in twins: grip.visible = enabled

func pose_twins(action:String,lift:float,swing:float,defend:bool,down:bool):
	var lead := 0 if action in ["light2","air2"] else 1
	var both := action in ["heavy","plunge","totality","counter","shatter"]
	for i in 2:
		var side := -1.0 if i==0 else 1.0
		var weight := 1.0 if both or i==lead else 0.16
		var ready := lift*weight
		var cut := swing*weight
		arms[i].basis = Basis.from_euler(Vector3(1.12 if defend else 0.37+ready*1.87+cut,side*cut*0.51,side*(0.43+ready*0.85)))
		var tilt := 0.82 if defend else -0.87+cut*1.28
		twins[i].basis = Basis.from_euler(Vector3(-2.21+ready*0.51,side*0.32,side*tilt))
		if down: twins[i].basis = (torso.basis*arms[i].basis).inverse()*Basis(Vector3.RIGHT,-1.86)
	if lead==0: torso.rotation.y *= -1.0
	sword = twins[lead]

func unfold(d, time:float):
	var progress:float = 1.0-float(d.left)/d.duration if d.state=="shift" else 1.0
	var spread := smoothstep(0.13,0.84,progress)
	wings.visible = d.phase==2 and spread>0.001
	wings.scale = Vector3(lerpf(0.02,1.0,spread),lerpf(0.18,1.0,spread),1)
	wings.rotation.x = 0.13*sin(time*3)+0.68*(1.0-spread)
	crown.rotation.z = time*0.39+TAU*smoothstep(0.0,1.0,progress)
	if d.state!="shift": return
	var pulse := sin(progress*PI)
	torso.rotation.x -= pulse*(0.52-0.84*spread)
	arms[0].rotation.z -= pulse*(0.26+1.34*spread)
	arms[1].rotation.z += pulse*(0.26+1.34*spread)

func pose(d, time:float, opponent:Node3D=null):
	if not pair: pair = PairRig.new(self)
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
		if wind:
			load = 1.0-float(d.left)/d.duration
			cut = 1.0-smoothstep(0,8,d.left)
		if d.state in ["recover","link"]:
			cut = 1.0-smoothstep(0,mini(21,d.duration),d.duration-d.left)
	elif d.ATTACKS.has(d.action) or d.action=="shatter":
		var at:float = 8.0 if d.action=="shatter" else d.attack_data(d.action)[0]
		if d.age < at: load = d.age/at
		else: cut = maxf(0,1.0-(d.age-at)/12.0)
	var defend:bool = not enemy and (d.action=="parry" or d.guard)
	var lean:bool = not enemy and d.action in ["dash","slip"]
	torso.position = Vector3(0,0.96 + 0.017*sin(time*3) - (0.21 if down else 0.0),0)
	var lift := 0.0 if enemy else load
	var swing := 0.0 if enemy else cut
	# These pivots also receive blended transforms. Rebuild unit bases so a frozen
	# frame cannot inherit numerical scale from the previous sample.
	torso.basis = Basis.from_euler(Vector3(-0.85 if down else (-0.62 if lean else -0.08-0.18*swing),0.68*lift-0.78*swing,0))
	legs[0].rotation.x = 0.22+stride*0.48+(0.64 if flying else 0.0)
	legs[1].rotation.x = -0.22-stride*0.48
	arms[0].basis = Basis.from_euler(Vector3(0.94 if defend else 0.26-stride*0.38,0,-0.26-swing*0.64))
	arms[1].basis = Basis.from_euler(Vector3(1.23 if defend else 0.34+lift*2.23+swing*0.96,0,0.28+lift*0.8))
	sword = procedural_grip
	sword.basis = Basis.from_euler(Vector3(-2.04 if defend else -2.22+lift*0.61-swing*0.33,0.34,0.92 if defend else -0.91))
	if down:
		# Keep the resting edge above the floor while the torso pitches forward.
		var resting := Basis(Vector3.UP,-0.78)*Basis(Vector3.RIGHT,-PI/2-0.13)
		sword.basis = (torso.basis*arms[1].basis).inverse()*resting
	if enemy: unfold(d,time)
	if dual: pose_twins(d.action,lift,swing,defend,down)
	mantle.rotation.x = -0.32-absf(stride)*0.38-(0.61 if flying or lean else 0.0)
	for i in strips.size(): strips[i].rotation.x = -0.125*sin(time*4+i*0.67)
	glow.light_energy = 0.27+load*1.65*(1.0-cut)+cut*0.62+(1.0 if defend else 0.0)
	pair.pose(d,self,opponent)
	if pair.model.visible: sword = pair.socket
	if enemy:
		# Break and shift can already be one tick old when the arena first draws them.
		# The lunge uses its own streak across the locked segment.
		var reset:bool = d.left==d.duration and (wind or (d.move=="lance" and d.state=="recover"))
		if reset or down or d.state=="shift":
			clear_trail()
			return
	elif down or cut==1.0 or (d.action=="echo" and cut>0.0):
		clear_trail()
		return
	# On the first hit-stop tick the pose has advanced. Frozen steps clear the events.
	if not d.freeze or d.outcome!="" or (enemy and not d.events.is_empty()):
		# A new swing must not bridge the previous arc across the boss.
		if not enemy and d.age==1 and (d.ATTACKS.has(d.action) or d.action=="shatter"): trail.history.clear()
		var reach := 1.13 if dual else (1.92 if enemy else 1.56)
		var tint := Color("ffb353") if dual and sword==twins[0] else Color(rune.substr(1))
		trail.trace(sword,reach,tint,(load>0.38 or cut>0.26) and d.outcome=="",reduced,0.13 if dual else 0.0)
