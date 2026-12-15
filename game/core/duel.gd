extends RefCounted

const Knight = preload("res://game/core/knight.gd")
const RADIUS = 12.0
const MAX_HP = 100
const MAX_BOSS = 1150
const HERO_RADIUS = 0.35
const BOSS_RADIUS = 0.73
const ECHO_CAP = 3
# Contact frame, total frames, reach, health damage, posture damage.
const ATTACKS = {
	"light1":[5,17,2.12,2,2], "light2":[6,19,2.23,3,2],
	"light3":[9,28,2.7,5,4], "heavy":[17,39,2.8,7,6],
	"air1":[4,14,2.42,3,2], "air2":[5,15,2.52,4,3],
	"plunge":[8,28,3.05,8,6], "counter":[3,20,3.65,7,6],
	"echo":[6,28,0,0,0], "totality":[18,52,30.0,64,64]
}
var hero := Vector3(0,0,4)
var boss := Vector3(0,0,-4)
var hp := MAX_HP
var bhp := MAX_BOSS
var state := "approach"
var phase := 1
var patterns := Knight.new()
var left := 50
var duration := 50
var move := ""
var face := Vector3.BACK
var origin := Vector3.ZERO
var end := Vector3.ZERO
var width := 0.0
var destination := Vector3.ZERO
var action := "idle"
var age := 0
var facing := Vector3.FORWARD
var guard := false
var walking := false
var dash_cd := 0
var parry_cd := 0
var invul := 0
var counter := 0
var parry_open := false
var combo := 0
var air_count := 0
var vy := 0.0
var chain := 0
var stagger := 0
var energy := 0
var echoes:Array[String] = []
var held_echo := ""
var ticks := 0
var freeze := 0
var parries := 0
var dodges := 0
var hits := 0
var landed := 0
var rescue_tick := 0
var rescue_move := ""
var outcome := ""
var training := false
var assist := false
var queued := ""
var expiry := 0
var dash_dir := Vector3.FORWARD
var last_hit := ""
var events:Array[Dictionary] = []
var locked := true

func _init(pattern_seed:int = randi()):
	patterns.rng.seed = pattern_seed

static func ground(v:Vector3) -> Vector3:
	return Vector3(v.x,0,v.z)

func toward() -> Vector3:
	var delta := boss-ground(hero)
	return delta.normalized() if delta.length_squared() > 0.0001 else Vector3.FORWARD

func effect(id:String, pos:Vector3, text := "", dir := Vector3.FORWARD):
	events.append({"id":id,"pos":pos,"text":text,"dir":dir,"action":action})

func begin(s:String, time:int):
	parry_open = false
	state = s
	duration = time
	left = time

func telegraph(id:String):
	move = id
	var data:Dictionary = Knight.MOVES[id]
	face = -toward()
	var gap := ground(hero).distance_to(boss)
	destination = boss + face * minf(data.step,maxf(0,gap-1.5))
	width = data.width
	origin = ground(hero) if data.kind == "seal" else boss
	end = destination + face * data.reach if data.kind == "line" else origin
	begin("wind",data.wind + (12 if assist else 0))
	effect("warn",boss,data.title,face)

func caught() -> bool:
	var foot := ground(hero)
	var closest := origin
	if origin != end:
		closest = Geometry3D.get_closest_point_to_segment(foot,origin,end)
	return foot.distance_to(closest) <= width+HERO_RADIUS

func collect(parried := false):
	if echoes.size() == ECHO_CAP: echoes.pop_front()
	echoes.append(move)
	energy = mini(100,energy+(22 if parried else 6))
	counter = 41

func strike():
	var data:Dictionary = Knight.MOVES[move]
	boss = destination
	effect("strike" if data.kind == "line" else "quake",end,"",face)
	begin("recover", data.recover)
	if move == "twin": begin("link",9)
	if not caught(): return
	if action == "dash" and age <= 14:
		if age <= (9 if assist else 6):
			collect()
			dodges += 1
			freeze = 3
			effect("perfect",hero,"Né hoàn hảo")
		return
	if invul > 0: return
	if data.kind == "circle" and hero.y > 0.72:
		collect()
		dodges += 1
		effect("perfect",hero,"Vượt sóng")
		return
	if action == "parry" and age <= (13 if assist else 9) and data.kind != "circle":
		collect(true)
		parries += 1
		freeze = 6
		invul = 15
		begin("recover",67)
		parry_open = true
		effect("parry",hero,"Đoạt ấn")
		return
	var blocked:bool = guard and data.kind != "circle"
	var damage:int = ceili(data.power * (0.25 if blocked else 1.0) * (0.65 if assist else 1.0))
	var before := hp
	var rescued := training and damage>=before
	if rescued and rescue_move=="":
		rescue_tick = ticks
		rescue_move = move
	hp = maxi(1 if training else 0,hp-damage)
	last_hit = move
	hits += 1
	invul = 27
	freeze = 4
	var push := (ground(hero) - boss).normalized()
	hero += push*(0.25 if blocked else 0.85)
	constrain()
	var notice := "Đỡ  " if blocked else ""
	if before>hp: notice += "−"+str(before-hp)
	if rescued: notice += ("  •  " if before>hp else "")+"Luyện tập giữ 1 HP"
	effect("hurt",hero,notice)
	if not blocked:
		start("hurt")
		chain = 0
	if hp == 0: outcome = "lost"

func damage_boss(amount:int, poise:int):
	if state == "shift": return
	if state == "break":
		amount = roundi(amount*1.4)
	else:
		stagger += poise
	var dealt := mini(bhp,amount)
	bhp -= dealt
	landed += 1
	if action!="totality": energy = mini(100,energy+(4 if action=="echo" else 1))
	effect("hit",boss,str(dealt),facing)
	freeze = 5 if amount>=7 else 2
	if bhp == 0:
		outcome = "won"
		effect("finish",boss)
	elif phase == 1 and bhp <= MAX_BOSS / 2:
		phase = 2
		stagger = 0
		begin("shift",88)
		effect("shift",boss,"Nhật thực toàn phần")
	elif stagger >= 100:
		stagger = 0
		begin("break",86)
		effect("break",boss,"Vỡ giáp")

func start(id:String):
	action = id
	age = 0
	if locked or id in ["counter","echo","totality","parry"]:
		facing = toward()

func consume(axis:Vector3):
	if queued == "" or action in ["hurt","dash","totality","echo"]: return
	var defense := queued in ["dash","parry"]
	if action == "parry" and (counter == 0 or queued != "light"): return
	if ATTACKS.has(action):
		if not defense or age < ATTACKS[action][0]+2: return
	match queued:
		"jump":
			if hero.y > 0: return
			vy = 9.2
			effect("jump",hero)
		"dash":
			if dash_cd > 0: return
			start("dash")
			dash_dir = axis.normalized() if axis.length()>0.2 else facing
			dash_cd = 40
			effect("dash",hero,"",dash_dir)
		"parry":
			if parry_cd > 0: return
			start("parry")
			parry_cd = 29
		"light":
			if counter > 0:
				start("counter")
				counter = 0
			elif hero.y > 0.0:
				if air_count >= 2: return
				air_count += 1
				start("air"+str(air_count))
				vy = maxf(vy,3.1)
			else:
				combo = combo%3+1 if chain > 0 else 1
				chain = 44
				start("light"+str(combo))
		"heavy": start("plunge" if hero.y > 0 else "heavy")
		"echo":
			if echoes.is_empty() or state == "shift": return
			held_echo = echoes.pop_back()
			start("echo")
		"totality":
			if energy < 100 or state == "shift": return
			energy = 0
			invul = 53
			start("totality")
	queued = ""

func resolve_attack():
	var data:Array = ATTACKS[action]
	if action == "echo":
		var kind:String = Knight.MOVES[held_echo].kind
		var power := 9
		var poise := 24
		if kind == "circle":
			poise = 100
			power = 8
		elif kind == "seal":
			var healed := mini(MAX_HP-hp,14)
			if healed>0:
				hp += healed
				effect("heal",hero,"+"+str(healed))
		elif state == "wind":
			power = 17
		if parry_open: power += 16
		effect("echo",boss,Knight.MOVES[held_echo].title,facing)
		damage_boss(power,poise)
		return
	if action == "totality":
		effect("totality",boss,"Tận nhật",facing)
	else:
		effect("slash",hero,"",facing)
	var gap := boss-ground(hero)
	if action == "totality" or (gap.length() <= data[2]+BOSS_RADIUS and hero.y <= 3.2 and (action == "plunge" or gap.dot(facing)>=0)):
		damage_boss(data[3],data[4])

func constrain():
	var foot := ground(hero).limit_length(RADIUS)
	var min_gap := HERO_RADIUS+BOSS_RADIUS
	if action != "dash" and foot.distance_to(boss) < min_gap:
		var away := -toward()
		foot = boss + away*min_gap
		if foot.length() > RADIUS:
			foot = boss - boss.normalized()*min_gap
	hero = foot+Vector3.UP*hero.y

func advance_hero(axis:Vector3, holding:bool):
	age += 1
	walking = false
	guard = false
	if action == "idle":
		guard = holding and hero.y == 0
		walking = axis.length()>0.2
		if locked: facing = toward()
		elif walking: facing = axis.normalized()
		hero += axis*(0.053 if guard else 0.124)
	elif action == "dash":
		if age <= 13: hero += dash_dir * 0.32
		if age >= 18: start("idle")
	elif action == "parry":
		guard = holding and hero.y==0 and age>(13 if assist else 9)
		if age >= 19: start("idle")
	elif action == "hurt":
		if age >= 14: start("idle")
	elif ATTACKS.has(action):
		var data:Array = ATTACKS[action]
		if age <= data[0] and action not in ["echo","totality"]:
			hero += facing*minf(0.083,maxf(0,ground(hero).distance_to(boss)-1.6))
		if action == "plunge" and age <= 8:
			vy = 0
			hero.y *= float(8-age)/(9-age)
		if age == data[0]: resolve_attack()
		if age >= data[1]: start("idle")
	vy -= 22.0/60.0
	hero.y = maxf(0,hero.y+vy/60.0)
	if hero.y == 0:
		air_count = 0
		vy = 0
	constrain()

func advance_knight():
	left -= 1
	if state == "wind":
		if left <= 0:
			strike()
			constrain()
		return
	if state == "approach":
		face = -toward()
		var gap := ground(hero).distance_to(boss)
		if gap > 2.45: boss += face*(0.071 if phase == 1 else 0.096)
		if left <= 0:
			telegraph(patterns.choose(phase,ground(hero).distance_to(boss)))
		return
	if left <= 0:
		if state == "link": telegraph("return")
		else: begin("approach",25 if phase == 1 else 15)

# Fixed step. Keep the latest press through hit stop.
func step(axis := Vector3.ZERO, press := "", holding := false):
	events.clear()
	if outcome != "": return
	ticks += 1
	if press != "":
		queued = press
		expiry = 8
	if freeze > 0:
		freeze -= 1
		return
	dash_cd = maxi(0,dash_cd-1)
	parry_cd = maxi(0,parry_cd-1)
	invul = maxi(0,invul-1)
	chain = maxi(0,chain-1)
	counter = maxi(0,counter-1)
	consume(axis)
	expiry -= 1
	if expiry <= 0: queued = ""
	advance_hero(ground(axis).limit_length(1.0),holding)
	if outcome == "": advance_knight()
