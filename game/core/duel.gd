extends RefCounted

const Knight = preload("res://game/core/knight.gd")
const EncounterSpec = preload("res://game/core/encounter_spec.gd")
const Selector = preload("res://game/core/selector.gd")
const Furnace = preload("res://game/core/furnace.gd")
const Mirrors = preload("res://game/core/mirrors.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")
const SkillSpec = preload("res://game/core/skill_spec.gd")
const KNIGHT:EncounterSpec = preload("res://game/core/knight.tres")
const DRAGON:EncounterSpec = preload("res://game/core/dragon.tres")
const EMPRESS:EncounterSpec = preload("res://game/core/empress.tres")
const RUN_STEP := 0.124
const RADIUS = 12.0
const MAX_HP = 100
const MAX_BOSS = 1150
const HERO_RADIUS = 0.35
const BOSS_RADIUS = 0.73
const ECHO_CAP = 3
const ATTACKS = WeaponSpec.SWORD
var weapon := WeaponSpec.SINGLE
var skills := SkillSpec.new()
var cross_step := Vector3.ZERO
var hero := Vector3(0,0,4)
var boss := Vector3(0,0,-4)
var hp := MAX_HP
var bhp := MAX_BOSS
var state := "approach"
var phase := 1
var encounter:EncounterSpec
var patterns:Selector
var moves:Dictionary
var furnace:Furnace
var mirrors:Mirrors
var left := 50
var duration := 50
var move := ""
var face := Vector3.BACK
var origin := Vector3.ZERO
var end := Vector3.ZERO
var width := 0.0
var destination := Vector3.ZERO
var travel_ticks := 1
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

func _init(pattern_seed:int = randi(),spec:EncounterSpec = KNIGHT):
	var error := spec.validation_error()
	if error!="":
		push_error("EncounterSpec: "+error)
		outcome = "invalid"
		return
	encounter = spec
	patterns = spec.selector.new()
	moves = spec.selector.MOVES
	if spec.id=="dragon": furnace = Furnace.new()
	if spec.id=="empress": mirrors = Mirrors.new(RADIUS)
	patterns.rng.seed = pattern_seed

func equip(slots:Array) -> bool:
	if ticks!=0 or not SkillSpec.valid(slots): return false
	weapon = slots[0]
	skills = SkillSpec.new()
	skills.active = [slots[1],slots[2]]
	skills.passive = [slots[3],slots[4]]
	echoes.clear()
	# A single carried flame makes Cold Ash usable in an isolated ice encounter.
	if mirrors and SkillSpec.MIST in skills.passive: echoes.append("breath")
	return true

func attack_data(id:String) -> Array:
	if weapon==WeaponSpec.DUAL and WeaponSpec.BLADES.has(id): return WeaponSpec.BLADES[id]
	return ATTACKS[id]

func echo_spec(id:String) -> Knight.AttackSpec:
	return DRAGON.selector.MOVES.breath if id=="breath" else moves[id]

func echo_cap() -> int:
	return 2 if SkillSpec.RIM in skills.passive else ECHO_CAP

static func ground(v:Vector3) -> Vector3:
	return Vector3(v.x,0,v.z)

func toward() -> Vector3:
	var delta := boss-ground(hero)
	return delta.normalized() if delta.length_squared() > 0.0001 else Vector3.FORWARD

func effect(id:String, pos:Vector3, text := "", dir := Vector3.FORWARD):
	events.append({"id":id,"pos":pos,"text":text,"dir":dir,"action":action})

func begin(s:String, time:int):
	if furnace and s in ["shift","break"]: furnace.clear()
	if mirrors and s!="recover":
		mirrors.reflected = false
		mirrors.index = -1
	if mirrors and s!="wind": mirrors.mist = false
	parry_open = false
	state = s
	duration = time
	left = time

func telegraph(id:String):
	if not moves.has(id): return
	move = id
	skills.on_warning(self)
	if mirrors: mirrors.mist = false
	var data:Knight.AttackSpec = moves[id]
	face = -toward()
	var gap := ground(hero).distance_to(boss)
	destination = boss + face * minf(data.step,maxf(0,gap-1.5))
	travel_ticks = data.travel_ticks
	width = data.width
	origin = ground(hero) if data.kind == "seal" else boss
	end = destination + face * data.reach if data.kind == "line" else origin
	begin("wind",data.warning_ticks(assist))
	if furnace: furnace.plan(self)
	if id=="prism": mirrors.plan(self)
	effect(data.warning_cue,boss,data.title,face)

func caught() -> bool:
	return covered(ground(hero),HERO_RADIUS)

func covered(foot:Vector3,padding:float) -> bool:
	if move=="breath":
		var reach:float = moves[move].reach
		return foot.distance_to(origin)<=reach+padding and Furnace.edge(foot-origin,face,width/reach)<=padding
	var closest := origin
	if origin != end:
		closest = Geometry3D.get_closest_point_to_segment(foot,origin,end)
	if move=="prism" and mirrors.reflected and end!=mirrors.tip:
		var back := Geometry3D.get_closest_point_to_segment(foot,end,mirrors.tip)
		if foot.distance_to(back)<=width+padding: return true
	return foot.distance_to(closest) <= width+padding

func collect(parried := false):
	if echoes.size()>=echo_cap():
		echoes.pop_front()
		if SkillSpec.OVERFLOW in skills.passive and not skills.overflowed:
			skills.overflowed = true
			energy = mini(100,energy+10)
			effect("skill",hero,"Tàn âm")
	echoes.append(move)
	energy = mini(100,energy+(22 if parried else 6))
	counter = 56 if SkillSpec.RIM in skills.passive else 41

func strike():
	var data:Knight.AttackSpec = moves[move]
	boss = destination
	if furnace and furnace.sectors>0: furnace.burning = Furnace.BURN_TICKS
	effect(data.contact_cue(),end,"",face)
	var opening := mirrors.opening() if move=="prism" else 0
	begin("link" if data.follow_up!="" else "recover",data.recover+opening)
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
		begin("recover",67+opening)
		parry_open = true
		effect("parry",hero,"Đoạt ấn")
		return
	var blocked:bool = guard and data.kind != "circle"
	hurt(data.power,blocked)

func hurt(power:int,blocked:bool):
	var damage:int = ceili(power * (0.25 if blocked else 1.0) * (0.65 if assist else 1.0))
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
		if furnace: furnace.clear()
		if mirrors: mirrors.reflected = false
		effect("finish",boss)
	elif phase == 1 and bhp <= MAX_BOSS / 2:
		phase = 2
		stagger = 0
		begin("shift",88)
		effect("shift",boss,encounter.shift)
	elif stagger >= 100:
		stagger = 0
		begin("break",86)
		effect("break",boss,"Vỡ giáp")

func start(id:String):
	action = id
	age = 0
	if id in ["hurt","plunge"]: skills.hover_left = 0
	if locked or id in ["counter","echo","totality","parry"]:
		facing = toward()

func consume(axis:Vector3):
	if queued == "" or action in ["hurt","dash","totality","echo","swap","slip","shatter"]: return
	var defense := queued in ["dash","parry"]
	if action == "parry" and (counter == 0 or queued != "light"): return
	if ATTACKS.has(action):
		if not defense or age < attack_data(action)[0]+2: return
	match queued:
		"skill1","skill2":
			skills.cast(self,skills.active[0 if queued=="skill1" else 1],axis)
		"jump":
			if hero.y > 0: return
			skills.jump(ground(hero))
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
				if weapon==WeaponSpec.DUAL and air_count==2:
					cross_step = WeaponSpec.flank(toward(),axis)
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

func break_pillar(reach:float):
	var broken := mirrors.shatter(ground(hero),reach,state=="wind" and move=="prism")
	if broken>=0: effect("break",mirrors.sites[broken],"Vỡ trụ")

func resolve_attack():
	var data:Array = attack_data(action)
	if action == "echo":
		var echo := echo_spec(held_echo)
		var kind:String = echo.kind
		var power := 9
		var poise := 24
		var healing := 8 if skills.heal_ready else 0
		skills.heal_ready = false
		if mirrors and held_echo in ["prism","frost"]:
			mirrors.seal(state=="wind" and move=="prism")
		elif kind=="cone" and mirrors:
			if move=="frost" and state=="wind" and not mirrors.mist and SkillSpec.MIST in skills.passive:
				mirrors.mist = true
				left += SkillSpec.MIST_TICKS
				duration += SkillSpec.MIST_TICKS
				effect("skill",origin,"Tro lạnh")
		elif kind=="cone":
			furnace.quench(ground(hero),HERO_RADIUS)
		elif kind == "circle":
			poise = 100
			power = 8
		elif kind == "seal":
			healing += 14
		elif state == "wind":
			power = 17
		var healed := mini(MAX_HP-hp,healing)
		if healed>0:
			hp += healed
			effect("heal",hero,"+"+str(healed))
		if parry_open: power += 16
		effect("echo",boss,echo.title,facing)
		damage_boss(power,poise)
		return
	if action == "totality":
		effect("totality",boss,"Tận nhật",facing)
	else:
		effect("slash",hero,"",facing)
	if mirrors and action in ["heavy","plunge"]:
		break_pillar(data[2])
	var gap := boss-ground(hero)
	if action == "totality" or (gap.length() <= data[2]+BOSS_RADIUS and hero.y <= 3.2 and (action == "plunge" or gap.dot(facing)>=0)):
		if action=="plunge" and air_count==2 and dash_cd>12 and state!="shift" and SkillSpec.THREAD in skills.passive:
			dash_cd = maxi(12,dash_cd-12)
			effect("skill",hero,"Ngân tuyến")
		var poise:int = data[4]
		if action=="totality" and gap.length()<=2.5 and SkillSpec.HEART in skills.passive:
			poise += 30
		damage_boss(data[3],poise)

func constrain():
	var foot := ground(hero).limit_length(RADIUS)
	var min_gap := HERO_RADIUS+BOSS_RADIUS
	# Passing through the warning must not shove the hero before the contact tick.
	var rushing := state=="wind" and left<travel_ticks and boss!=origin
	if not rushing and action != "dash" and foot.distance_to(boss) < min_gap:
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
		hero += axis*(0.053 if guard else RUN_STEP)
	elif action == "dash":
		if age <= 13: hero += dash_dir * 0.32
		if age >= 18: start("idle")
	elif action == "parry":
		guard = holding and hero.y==0 and age>(13 if assist else 9)
		if age >= 19: start("idle")
	elif action == "hurt":
		if age >= 14: start("idle")
	elif ATTACKS.has(action):
		var data := attack_data(action)
		if action=="air2" and weapon==WeaponSpec.DUAL and age<=data[0]:
			hero += cross_step*WeaponSpec.CROSS_STEP
		if age <= data[0] and action not in ["echo","totality"]:
			hero += facing*minf(0.083,maxf(0,ground(hero).distance_to(boss)-1.6))
		if action == "plunge" and age <= 8:
			vy = 0
			hero.y *= float(8-age)/(9-age)
		if age == data[0]: resolve_attack()
		if age >= data[1]: start("idle")
	else:
		skills.advance(self)
	if skills.hover_left>0:
		skills.hover_left -= 1
	else:
		vy -= 22.0/60.0
		hero.y = maxf(0,hero.y+vy/60.0)
	if hero.y == 0:
		air_count = 0
		vy = 0
	constrain()

func advance_boss():
	left -= 1
	if state == "wind":
		if left <= 0:
			strike()
			skills.after_contact(self)
			constrain()
		elif left < travel_ticks:
			# Keep the full locked capsule for strike(), including ground already crossed.
			boss = origin.lerp(destination,1.0-float(left)/travel_ticks)
		return
	if state == "approach":
		face = -toward()
		var gap := ground(hero).distance_to(boss)
		if gap > 2.45: boss += face*(0.071 if phase == 1 else 0.096)
		if left <= 0:
			telegraph(patterns.choose(phase,ground(hero).distance_to(boss)))
		return
	if left <= 0:
		if state == "link": telegraph(moves[move].follow_up)
		else: begin("approach",25 if phase == 1 else 15)

func advance_lava():
	furnace.burning -= 1
	if furnace.burning==0:
		furnace.clear()
	elif furnace.burning%30==6 and invul==0 and hero.y==0 and furnace.hot(ground(hero),HERO_RADIUS):
		hurt(9,false)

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
	skills.recall_left = maxi(0,skills.recall_left-1)
	consume(axis)
	expiry -= 1
	if expiry <= 0: queued = ""
	advance_hero(ground(axis).limit_length(1.0),holding)
	if outcome=="" and furnace and furnace.burning>0: advance_lava()
	if outcome=="": advance_boss()
