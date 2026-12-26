extends RefCounted

const Knight = preload("res://game/core/knight.gd")
const EncounterSpec = preload("res://game/core/encounter_spec.gd")
const Selector = preload("res://game/core/selector.gd")
const Furnace = preload("res://game/core/furnace.gd")
const Mirrors = preload("res://game/core/mirrors.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")
const SkillSpec = preload("res://game/core/skill_spec.gd")
const TechniqueSpec = preload("res://game/core/technique_spec.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const KNIGHT:EncounterSpec = preload("res://game/core/knight.tres")
const DRAGON:EncounterSpec = preload("res://game/core/dragon.tres")
const EMPRESS:EncounterSpec = preload("res://game/core/empress.tres")
const SHOGUN:EncounterSpec = preload("res://game/core/shogun.tres")
const ARCHON:EncounterSpec = preload("res://game/core/archon.tres")
const STORM:EncounterSpec = preload("res://game/core/storm.tres")
const CONSTRUCT:EncounterSpec = preload("res://game/core/construct.tres")
const BEHEMOTH:EncounterSpec = preload("res://game/core/behemoth.tres")
const KIRIN:EncounterSpec = preload("res://game/core/kirin.tres")
const FOX:EncounterSpec = preload("res://game/core/fox.tres")
const DUELIST:EncounterSpec = preload("res://game/core/duelist.tres")
const TITAN:EncounterSpec = preload("res://game/core/titan.tres")
const SKY_WYVERN:EncounterSpec = preload("res://game/core/sky_wyvern.tres")
const ARACHNID:EncounterSpec = preload("res://game/core/arachnid.tres")
const ELDRITCH:EncounterSpec = preload("res://game/core/eldritch.tres")
const ALL_ENCOUNTERS = [KNIGHT,DRAGON,EMPRESS,SHOGUN,ARCHON,STORM,CONSTRUCT,BEHEMOTH,KIRIN,FOX,DUELIST,TITAN,SKY_WYVERN,ARACHNID,ELDRITCH]
const RUN_STEP := 0.124
const RADIUS = 12.0
const MAX_HP = 100
const MAX_BOSS = 1150
const HERO_RADIUS = 0.35
const BOSS_RADIUS = 0.73
const ECHO_CAP = 3
const ATTACKS = WeaponSpec.SWORD
var radius := RADIUS
var weapon := WeaponSpec.SINGLE
var hero_id := 0
var skills := SkillSpec.new()
var tech := TechniqueSpec.new()
var cross_step := Vector3.ZERO
var hero := Vector3(0,0,4)
var boss := Vector3(0,0,-4)
var hp := MAX_HP
var max_bhp := MAX_BOSS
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
var oldest_first := false
var held_echo := ""
var ticks := 0
var freeze := 0
var boss_flash := 0
var flight_ticks := 0
var flight_max := 160
var flight_used := false
var combo_hits := 0
var combo_timer := 0
var peak_combo := 0
var fierce_ai := false
var agile_combat := false
var dash_charges := 2
var dash_refill := 0
var boss_evade_cd := 0
var boss_strafe_dir := 1.0
var parries := 0
var parry_chain := 0
var parry_chain_ticks := 0
var dodges := 0
var hits := 0
var landed := 0
var rescue_tick := 0
var rescue_move := ""
var outcome := ""
var training := false
var drill := ""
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
	fierce_ai = spec.id not in ["knight","dragon","empress"]
	agile_combat = fierce_ai
	max_bhp = spec.max_hp if spec.max_hp>0 else MAX_BOSS
	bhp = max_bhp
	patterns = spec.selector.new()
	moves = patterns.build_moves() if patterns.has_method("build_moves") else spec.selector.MOVES
	radius = spec.arena_radius if spec.arena_radius>0.0 else RADIUS
	var haz:String = spec.hazard_kind if spec.hazard_kind!="" else spec.id
	if haz=="dragon": furnace = Furnace.new()
	if haz=="empress": mirrors = Mirrors.new(radius)
	if radius>12.5:
		var sp := minf(6.2,4.0*(radius/12.0))
		hero = Vector3(0,0,sp)
		boss = Vector3(0,0,-sp)
	patterns.rng.seed = pattern_seed

func set_arena_radius(r:float):
	radius = clampf(r,12.0,36.0)
	if mirrors: mirrors = Mirrors.new(radius)
	if ticks==0 and radius>12.5:
		var sp := minf(6.2,4.0*(radius/12.0))
		hero = Vector3(0,0,sp)
		boss = Vector3(0,0,-sp)

func configure_training(enabled:bool,id:String="") -> bool:
	if ticks!=0 or (id!="" and (not enabled or not moves.has(id))): return false
	training = enabled
	drill = id
	return true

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

func set_weapon(w:int):
	weapon = clampi(w,0,WeaponSpec.COUNT-1)

func attack_data(id:String) -> Array:
	return WeaponSpec.moves_for(weapon,id)

func echo_spec(id:String) -> Knight.AttackSpec:
	return moves[id] if moves.has(id) else DRAGON.selector.MOVES.breath

func echo_index() -> int:
	return 0 if oldest_first else echoes.size()-1

func next_echo() -> String:
	return echoes[echo_index()]

func spend_echo() -> String:
	return echoes.pop_front() if oldest_first else echoes.pop_back()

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
			combo_hits += 2
			combo_timer = 270
			peak_combo = maxi(peak_combo,combo_hits)
			if hero_id>0 or fierce_ai:
				energy = mini(100,energy+8)
				invul = maxi(invul,12)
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
		combo_hits += 3
		combo_timer = 270
		peak_combo = maxi(peak_combo,combo_hits)
		# Wave-9D: 3-Beat Rhythmic Parry Chain ("keng-keng-KENG!") for Swordsman Bosses (Shogun & Duelist)!
		if parry_chain_ticks > 0:
			parry_chain += 1
		else:
			parry_chain = 1
		parry_chain_ticks = 165
		var is_chain_boss:bool = fierce_ai and encounter.id in ["shogun","duelist"]
		if is_chain_boss and data.follow_up != "" and parry_chain < 3:
			freeze = 5
			invul = 16
			begin("link",12)
			parry_open = true
			effect("parry",hero,"Phản liền ×%d" % parry_chain)
			effect("haki_clash",hero.lerp(boss,0.5),"",facing)
		elif is_chain_boss and parry_chain >= 3:
			parry_chain = 0
			parry_chain_ticks = 0
			stagger = 100
			energy = mini(100,energy + 25)
			freeze = 8
			invul = 22
			begin("recover",74 + opening)
			parry_open = true
			effect("parry",hero,"Phản liền ×3, vỡ thế")
			effect("haki_clash",hero.lerp(boss,0.5),"",facing)
		else:
			freeze = 6
			invul = 15
			begin("recover",67 + opening)
			parry_open = true
			effect("parry",hero,"Đoạt ấn")
			if agile_combat or hero_id > 0 or fierce_ai:
				effect("haki_clash",hero.lerp(boss,0.5),"",facing)
		return
	var blocked:bool = guard and data.kind != "circle"
	hurt(data.power,blocked)

func hurt(power:int,blocked:bool):
	var def_m := HeroSpec.defense_mult(hero_id) if hero_id!=0 else 1.0
	var gs_armor := false
	# Wave-9D: Greatsword Hyper-Armor during last 8 ticks before heavy/plunge contact!
	if weapon == WeaponSpec.GREATSWORD and action in ["heavy","plunge"]:
		var d_a := attack_data(action)
		if age >= maxi(1,int(d_a[0]) - 8) and age <= int(d_a[0]):
			gs_armor = true
			def_m *= 0.5
	var damage:int = ceili(power * (0.25 if blocked else 1.0) * (0.65 if assist else 1.0) * def_m)
	damage = tech.absorb_damage(self,damage)
	var before := hp
	var rescued := training and damage>=before
	if rescued and rescue_move=="":
		rescue_tick = ticks
		rescue_move = move
	hp = maxi(1 if training else 0,hp-damage)
	last_hit = move
	hits += 1
	if not blocked:
		combo_hits = 0
		combo_timer = 0
		parry_chain = 0
		parry_chain_ticks = 0
		flight_ticks = 0
	invul = 27
	freeze = 4
	var push := (ground(hero) - boss).normalized()
	hero += push*(0.25 if (blocked or gs_armor) else 0.85)
	constrain()
	var notice := "Gồng " if gs_armor else ("Đỡ " if blocked else "")
	if before>hp: notice += "−"+str(before-hp)
	if rescued: notice += (", " if before>hp else "")+"giữ lại 1 máu"
	effect("hurt",hero,notice)
	if not blocked and not gs_armor:
		start("hurt")
		chain = 0
	if hp == 0: outcome = "lost"

func damage_boss(amount:int, poise:int):
	if state == "shift": return
	if hero_id != 0:
		amount = roundi(float(amount)*HeroSpec.damage_mult(hero_id,hero.y>0.1,action,phase))
		poise = roundi(float(poise)*HeroSpec.poise_mult(hero_id))
	# Wave-9D: Distinct Weapon Identities for weapons 2..6 (preserves 0=SINGLE & 1=DUAL for regression suites!)
	var w_dist:float = ground(hero).distance_to(boss)
	if weapon == WeaponSpec.GREATSWORD:
		poise = roundi(float(poise) * 1.20)
	elif weapon == WeaponSpec.SPEAR and action in ["light3","heavy"] and w_dist >= 2.2 and w_dist <= 4.4:
		amount = roundi(float(amount) * 1.15)
	elif weapon == WeaponSpec.SCYTHE and action in ["light3","heavy"]:
		if hp < MAX_HP: hp = mini(MAX_HP,hp + 1)
		if w_dist > 2.0:
			var s_pull:Vector3 = (ground(hero) - boss).normalized()
			boss = (boss + s_pull * minf(0.85,w_dist - 1.8)).limit_length(maxf(4.0,radius - 1.15))
	elif weapon == WeaponSpec.STAFF and action == "heavy" and state == "wind":
		left += 12
		duration += 12
	if flight_ticks>0 and action=="plunge":
		amount = roundi(float(amount)*1.28)
		poise = roundi(float(poise)*1.25)
		flight_ticks = 0
	if state == "break":
		amount = roundi(amount*1.4)
		if weapon == WeaponSpec.SCYTHE and hp < MAX_HP:
			hp = mini(MAX_HP,hp+1)
	else:
		stagger += poise
	var dealt := mini(bhp,amount)
	bhp -= dealt
	landed += 1
	boss_flash = 5
	combo_hits += (3 if action=="totality" else (2 if (amount>=14 or TechniqueSpec.is_tech_action(action)) else 1)) + (2 if (weapon==WeaponSpec.CHAKRAM and action in ["light3","heavy"]) else 0)
	combo_timer = 270
	peak_combo = maxi(peak_combo,combo_hits)
	if hero_id == HeroSpec.RONIN and action == "light3" and hp < MAX_HP:
		hp = mini(MAX_HP,hp+2)
	if action!="totality" and action not in WeaponSpec.ARTS:
		var gain := 4 if action=="echo" else (2 if (weapon in [WeaponSpec.SCYTHE,WeaponSpec.STAFF] or hero_id==HeroSpec.FROSTMOON) else 1)
		if weapon == WeaponSpec.CHAKRAM and action in ["light3","heavy"]:
			gain += 3
		energy = mini(100,energy+gain)
	effect("hit",boss,str(dealt),facing)
	freeze = 5 if amount>=7 else 2
	if bhp == 0:
		outcome = "won"
		if furnace: furnace.clear()
		if mirrors: mirrors.reflected = false
		effect("finish",boss)
	elif phase == 1 and bhp <= max_bhp / 2:
		phase = 2
		stagger = 0
		begin("shift",88)
		effect("shift",boss,encounter.shift)
	elif stagger >= 100:
		stagger = 0
		begin("break",86)
		effect("break",boss,"Vỡ giáp")

func apply_bonus_damage(amount:int, poise:int = 0, lethal:bool = false) -> int:
	if state == "shift" or outcome != "" or amount <= 0:
		return 0
	var floor_hp := 0 if lethal else 1
	var prev_hp := bhp
	bhp = maxi(floor_hp, bhp - amount)
	var dealt := prev_hp - bhp
	if poise > 0 and state != "break":
		stagger = mini(100, stagger + poise)
	boss_flash = maxi(boss_flash, 5)
	if lethal and bhp <= 0:
		outcome = "won"
		if furnace: furnace.clear()
		if mirrors: mirrors.reflected = false
		effect("finish", boss)
	elif phase == 1 and bhp <= max_bhp / 2:
		phase = 2
		stagger = 0
		begin("shift", 88)
		effect("shift", boss, encounter.shift)
	elif stagger >= 100 and state != "break":
		stagger = 0
		begin("break", 86)
		effect("break", boss, "Vỡ giáp")
	return dealt

func start(id:String):
	action = id
	age = 0
	if id in ["hurt","plunge"]: skills.hover_left = 0
	if locked or id in ["counter","echo","totality","parry"] or id in WeaponSpec.ARTS or TechniqueSpec.is_tech_action(id):
		facing = toward()

func art_name(id:String) -> String:
	return WeaponSpec.ART_NAMES[weapon][WeaponSpec.ARTS.find(id)]

func guard_art(press:String,holding:bool) -> String:
	# Recognise the chord on the input edge, never reinterpret an older buffered swing.
	if not guard or not holding or hero.y>0 or action not in ["parry","idle"]: return ""
	if press=="light" and counter==0: return "comet"
	if press=="heavy": return "tide"
	return ""

func consume(axis:Vector3):
	if queued == "" or action in ["hurt","dash","totality","echo","swap","slip","shatter"] or TechniqueSpec.is_tech_action(action): return
	if queued in WeaponSpec.ARTS:
		var art := queued
		queued = ""
		if not guard or action not in ["parry","idle"] or hero.y>0: return
		var cost:int = WeaponSpec.COST[art]
		if state=="shift" or energy<cost:
			effect("hint",hero,"Chờ chuyển pha" if state=="shift" else "Cần %d năng lượng"%cost)
			return
		energy -= cost
		start(art)
		if art=="comet" and weapon==WeaponSpec.DUAL:
			cross_step = WeaponSpec.flank(facing,axis,true)
		effect("skill",hero,art_name(art),facing)
		return
	var agile_cancel:bool = agile_combat or hero_id>0 or fierce_ai
	var defense := queued in ["dash","parry"] or (agile_cancel and (queued in ["jump","light","heavy"] or queued.begins_with("tech")))
	if action == "parry" and (counter == 0 or queued != "light"): return
	if ATTACKS.has(action):
		var combo_ok:bool = agile_cancel and queued in ["light","heavy"] and action in ["light1","light2","light3","heavy","counter"]
		var need_age:int = attack_data(action)[0]+(2 if combo_ok else (1 if agile_cancel else 2))
		if not defense or age < need_age: return
	match queued:
		"skill1","skill2":
			skills.cast(self,skills.active[0 if queued=="skill1" else 1],axis)
		"tech1","tech2","tech3","tech4":
			tech.try_cast(self,int(queued.substr(4))-1,axis)
		"jump":
			if hero.y > 0:
				if flight_ticks > 0:
					flight_ticks = 0
				elif HeroSpec.can_fly(hero_id) and not flight_used:
					flight_used = true
					flight_max = HeroSpec.flight_ticks_for(hero_id)
					flight_ticks = flight_max
					vy = 0.0
					air_count = 0
					hero.y = clampf(maxf(hero.y,1.55),1.55,2.30)
					effect("flight",hero,"Bay lên")
				else:
					return
			else:
				skills.jump(ground(hero))
				vy = 9.2
				effect("jump",hero)
		"dash":
			if agile_combat or hero_id>0 or fierce_ai:
				if dash_charges <= 0 or dash_cd > 0: return
				dash_charges -= 1
				if dash_refill <= 0: dash_refill = 36
				dash_cd = 11 if dash_charges > 0 else (24 if hero_id==HeroSpec.PHANTOM else 30)
			else:
				if dash_cd > 0: return
				dash_cd = 40
			if hero.y > 0.05 and (agile_combat or hero_id>0 or fierce_ai):
				tech.ghost_from = hero
				tech.ghost_ticks = 14
				vy = maxf(vy,0.65)
			start("dash")
			dash_dir = axis.normalized() if axis.length()>0.2 else facing
			if hero_id==HeroSpec.PHANTOM: invul = maxi(invul,10)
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
				if flight_ticks > 0:
					air_count = air_count%2+1
				else:
					if air_count >= 2: return
					air_count += 1
				start("air"+str(air_count))
				if weapon==WeaponSpec.DUAL and air_count==2:
					cross_step = WeaponSpec.flank(toward(),axis)
				if flight_ticks > 0:
					tech.spawn_flight_bolt(self)
				else:
					vy = maxf(vy,3.1)
			else:
				combo = combo%3+1 if chain > 0 else 1
				chain = 48
				if agile_combat and locked:
					var dg := ground(hero).distance_to(boss)
					if dg > 3.6 and dg <= 16.5:
						tech.ghost_from = hero
						tech.ghost_ticks = 16
						effect("soru_warp",hero,"",toward())
				start("light"+str(combo))
		"heavy":
			if agile_combat and locked and hero.y<=0.05:
				var dg_h := ground(hero).distance_to(boss)
				if dg_h > 3.8 and dg_h <= 16.5:
					tech.ghost_from = hero
					tech.ghost_ticks = 16
					effect("soru_warp",hero,"",toward())
			start("plunge" if hero.y > 0 else "heavy")
		"echo":
			if echoes.is_empty() or state == "shift": return
			held_echo = spend_echo()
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
		var ult_name:String = HeroSpec.ULT_TITLES[clampi(hero_id,0,HeroSpec.COUNT-1)] if hero_id>0 else "Tận nhật"
		var ult_dmg:int = data[3]+(8 if hero_id in [HeroSpec.SERAPH,HeroSpec.MONARCH] else (5 if hero_id>0 else 0))
		effect("totality",boss,ult_name,facing)
		var poise_u:int = data[4]
		if (boss-ground(hero)).length()<=2.5 and SkillSpec.HEART in skills.passive:
			poise_u += 30
		damage_boss(ult_dmg,poise_u)
		return
	else:
		effect("slash",hero,"",facing)
	if mirrors and action in ["heavy","plunge"]:
		break_pillar(data[2])
	var gap := boss-ground(hero)
	var tall_monster:bool = encounter.id in ["sky_wyvern","arachnid","eldritch","titan"]
	var reach_pad := (BOSS_RADIUS+(0.62 if tall_monster else 0.0))
	var max_alt := 4.3 if tall_monster else 3.2
	if action == "totality" or (gap.length() <= data[2]+reach_pad and hero.y <= max_alt and (action == "plunge" or gap.dot(facing)>=0)):
		if action=="plunge" and air_count==2 and dash_cd>12 and state!="shift" and SkillSpec.THREAD in skills.passive:
			dash_cd = maxi(12,dash_cd-12)
			effect("skill",hero,"Ngân tuyến")
		var poise:int = data[4]
		if action=="totality" and gap.length()<=2.5 and SkillSpec.HEART in skills.passive:
			poise += 30
		if agile_combat and action in ["heavy","plunge","counter","light3"]:
			effect("haki_clash" if action in ["heavy","counter"] else "soru_burst",boss,"",facing)
		damage_boss(data[3],poise)

func constrain():
	var foot := ground(hero).limit_length(radius)
	var min_gap := HERO_RADIUS+BOSS_RADIUS
	# Passing through the warning must not shove the hero before the contact tick.
	var rushing := state=="wind" and left<travel_ticks and boss!=origin
	if not rushing and action != "dash" and foot.distance_to(boss) < min_gap:
		var away := -toward()
		foot = boss + away*min_gap
		if foot.length() > radius:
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
		var run_boost := 1.26 if agile_combat else 1.0
		hero += axis*((0.053 if guard else (RUN_STEP*run_boost*(1.22 if flight_ticks>0 else 1.0)))*HeroSpec.speed_mult(hero_id))
	elif action == "dash":
		var d_step := 0.39 if (agile_combat or hero_id>0 or fierce_ai) else 0.32
		if age <= 13: hero += dash_dir * d_step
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
		if action=="comet" and age<=data[0]:
			# Ease in and brake before contact. The twin step can be steered to either side.
			var step_size := smoothstep(0,data[0],age)-smoothstep(0,data[0],age-1)
			if weapon==WeaponSpec.DUAL:
				hero += cross_step*(1.18*step_size)
				facing = toward()
			var reach := 1.25 if weapon==WeaponSpec.DUAL else 2.35
			hero += facing*minf(reach*step_size,maxf(0,ground(hero).distance_to(boss)-1.6))
		elif age <= data[0] and action not in ["echo","totality"]:
			# Supersonic Soru Flash-Warp gap-closer in agile combat (chases up to 16.5m across the 70m arena!)
			var dist_b := ground(hero).distance_to(boss)
			var lunge_v := 0.083
			if agile_combat and locked and dist_b > 1.9 and dist_b <= 16.5:
				lunge_v = 1.18 if dist_b > 4.2 else (0.48 if action in ["heavy","light3","plunge","counter"] else 0.36)
			elif hero_id>0 and locked and dist_b > 2.0 and dist_b < 7.8:
				lunge_v = 0.28 if action in ["heavy","light3","plunge"] else 0.22
			hero += facing*minf(lunge_v,maxf(0,dist_b-1.52))
		if action == "plunge" and age <= 8:
			vy = 0
			hero.y *= float(8-age)/(9-age)
		if age == data[0]: resolve_attack()
		if age >= data[1]: start("idle")
	elif TechniqueSpec.is_tech_action(action):
		tech.advance(self)
	else:
		skills.advance(self)
	if flight_ticks > 0 and action != "plunge":
		flight_ticks -= 1
		vy = 0.0
		var target_alt := 1.82+0.12*sin(float(ticks)*0.09)
		hero.y = lerpf(hero.y,target_alt,0.22)
	elif skills.hover_left>0:
		skills.hover_left -= 1
	else:
		vy -= 22.0/60.0
		hero.y = maxf(0,hero.y+vy/60.0)
	if hero.y == 0:
		air_count = 0
		vy = 0
		flight_ticks = 0
		flight_used = false
	constrain()

func advance_boss():
	left -= 1
	if boss_evade_cd > 0: boss_evade_cd -= 1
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
		if fierce_ai:
			var is_swift:bool = encounter.id in ["fox","duelist","shogun","arachnid","sky_wyvern"]
			var spd := (0.155 if is_swift else 0.105)*(1.24 if phase==2 else 1.0)
			if gap > 2.35: boss += face*spd
			elif gap < 1.85 and is_swift: boss -= face*(spd*0.55)
			var lat := Vector3(-face.z,0,face.x)*boss_strafe_dir*(0.095 if is_swift else 0.055)
			boss = (boss+lat).limit_length(maxf(4.0,radius-1.15))
			face = -toward()
		elif gap > 2.45:
			boss += face*(0.071 if phase == 1 else 0.096)
		if left <= 0:
			# Only override the next opener. Linked attacks and interruptions still use the normal rules.
			if training and drill!="": telegraph(drill)
			else: telegraph(patterns.choose(phase,ground(hero).distance_to(boss)))
		return
	# Fierce Agile AI: Phantom Sidestep Evasion out of long recovery when pressured (preserves earned parry/break windows!)
	if fierce_ai and state == "recover" and not parry_open and boss_evade_cd == 0 and left > 8:
		var rec_age := duration - left
		var min_rec := 13 if encounter.id in ["fox","duelist"] else 19
		if rec_age >= min_rec and ground(hero).distance_to(boss) < 3.45:
			boss_evade_cd = 135 if encounter.id in ["fox","duelist"] else 195
			boss_strafe_dir = -boss_strafe_dir
			var prev_b := boss
			var side_step := Vector3(-face.z,0,face.x)*boss_strafe_dir*2.65 - face*1.10
			boss = (boss+side_step).limit_length(maxf(4.0,radius-1.20))
			face = -toward()
			effect("boss_step",prev_b,"Lách",(boss-prev_b).normalized())
			left = mini(left,5)
	if left <= 0:
		if state == "link": telegraph(moves[move].follow_up)
		elif fierce_ai:
			var fast_ap := (8 if phase==1 else 5) if encounter.id in ["fox","duelist"] else (13 if phase==1 else 8)
			begin("approach",fast_ap)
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
		var art := guard_art(press,holding)
		queued = press if art=="" else art
		expiry = 8
	if freeze > 0:
		freeze -= 1
		return
	if parry_chain_ticks > 0:
		parry_chain_ticks -= 1
		if parry_chain_ticks == 0: parry_chain = 0
	dash_cd = maxi(0,dash_cd-1)
	if dash_refill > 0:
		dash_refill -= 1
		if dash_refill == 0 and dash_charges < 2:
			dash_charges += 1
			if dash_charges < 2: dash_refill = 36
	parry_cd = maxi(0,parry_cd-1)
	invul = maxi(0,invul-1)
	boss_flash = maxi(0,boss_flash-1)
	if combo_timer > 0:
		combo_timer -= 1
		if combo_timer == 0: combo_hits = 0
	chain = maxi(0,chain-1)
	counter = maxi(0,counter-1)
	skills.recall_left = maxi(0,skills.recall_left-1)
	tech.tick(self)
	consume(axis)
	expiry -= 1
	if expiry <= 0: queued = ""
	advance_hero(ground(axis).limit_length(1.0),holding)
	if outcome=="" and furnace and furnace.burning>0: advance_lava()
	if outcome=="": advance_boss()
