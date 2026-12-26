extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const Profile = preload("res://game/core/profile.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")
const TechniqueSpec = preload("res://game/core/technique_spec.gd")
const Vessel = preload("res://game/art/vessel.gd")
const Drake = preload("res://game/art/drake.gd")
const Empress = preload("res://game/art/empress.gd")
const Sanctum = preload("res://game/art/sanctum.gd")
const Omens = preload("res://game/art/omens.gd")
const Monstrosities = preload("res://game/art/monstrosities.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")

var faults := 0
var cases := 0

func check(ok:bool,msg:String):
	cases += 1
	if ok: return
	faults += 1
	printerr("FAIL [expansion]: ",msg)

func _initialize():
	call_deferred("run")

func run():
	# 1. Pha 7..34: All 15 Encounters (0.86x -> 14m Airborne Sky-Wyvern, 8-Legged Spider, Eldritch Horror)
	var specs := Duel.ALL_ENCOUNTERS
	check(specs.size()==15,"15 unique Boss encounters registered including Sky-Wyvern, 8-Legged Spider & Eldritch Horror")
	for sp in specs:
		check(sp!=null and sp.validation_error()=="","EncounterSpec valid: "+(sp.id if sp else "null"))
	check(Duel.SKY_WYVERN.max_hp==2200 and Duel.ARACHNID.max_hp==1950 and Duel.ELDRITCH.max_hp==2300
		and Duel.SKY_WYVERN.arena_radius==25.0 and Duel.ELDRITCH.arena_radius==25.0,
		"Colossal Creature Bosses 13-15 register 1950-2300 HP & 48m-50m battle maps")

	var wd := Duel.new(3001,Duel.KIRIN)
	wd.hero = Vector3(0,0,12.0)
	for i in 110:
		wd.step(Vector3(0,0,1))
	check(wd.hero.length()>20.5 and wd.hero.length()<=wd.radius+0.05,
		"Expanded 50m Snow Summit floor allows combat movement past 20.5m radius")

	var stage := Sanctum.new()
	root.add_child(stage)
	for sp in specs:
		var td := Duel.new(3002,sp)
		stage.select_arena(td.furnace!=null,td.mirrors,sp.map_theme,td.radius)
		stage.animate(1.25,td,0.0)
	check(stage.shrine!=null and stage.spire!=null and stage.citadel!=null
		and stage.maple_court!=null and stage.split_planet_ruins!=null and stage.snow_summit!=null,
		"Sanctum constructs all 6 new monumental 3D battle maps (total 9 maps)")
	stage.free()

	# 2. Pha 8: 4 Playable 3D Anime Characters & Passives
	var d0 := Duel.new(3010,Duel.KNIGHT)
	d0.hero = Vector3(0,0,1.2)
	d0.boss = Vector3(0,0,-0.8)
	d0.begin("recover",80)
	d0.step(Vector3.ZERO,"heavy")
	for i in 22: d0.step()
	var base_loss := Duel.MAX_BOSS-d0.bhp

	var d1 := Duel.new(3010,Duel.KNIGHT)
	d1.hero_id = HeroSpec.RONIN
	d1.hero = Vector3(0,0,1.2)
	d1.boss = Vector3(0,0,-0.8)
	d1.begin("recover",80)
	d1.step(Vector3.ZERO,"heavy")
	for i in 22: d1.step()
	check((Duel.MAX_BOSS-d1.bhp)>base_loss,"Huyết Kiếm passive deals +18% heavy blade damage")

	var dv := Duel.new(3010,Duel.KNIGHT)
	dv.hero_id = HeroSpec.VALKYRIE
	dv.hero = Vector3(0,0,1.2)
	dv.boss = Vector3(0,0,-0.8)
	dv.begin("recover",80)
	dv.step(Vector3.ZERO,"heavy")
	for i in 22: dv.step()
	check(dv.stagger>d0.stagger,"Thiên Vũ passive deals +25% stagger poise damage")

	var d2 := Duel.new(3010,Duel.KNIGHT)
	d2.hero_id = HeroSpec.VALKYRIE
	d2.begin("recover",80)
	d2.step(Vector3(1,0,0))
	var d_norm := Duel.new(3010,Duel.KNIGHT)
	d_norm.begin("recover",80)
	d_norm.step(Vector3(1,0,0))
	check(d2.hero.x>d_norm.hero.x,"Thiên Vũ passive grants +10% movement agility")

	var d3 := Duel.new(3010,Duel.KNIGHT)
	d3.hero_id = HeroSpec.PHANTOM
	d3.begin("recover",80)
	d3.step(Vector3.ZERO,"tech1")
	check(d3.tech.cd[0]<TechniqueSpec.SPECS[1][2]-50,"Ảnh Sát passive cuts square skill cooldowns by 22%")

	var d5 := Duel.new(3010,Duel.KNIGHT)
	d5.hero_id = HeroSpec.SOVEREIGN
	d5.hurt(20,false)
	check(d5.hp==83,"Viêm Vương passive reduces incoming damage by 15%")

	# 3. Pha 8 & 13: All 7 Playable 3D Weapons & 3D Mesh Visibility + Finite Poses
	var hero := Vessel.new()
	root.add_child(hero)
	var weapon_meshes_ok := true
	for w in WeaponSpec.COUNT:
		var pd := Duel.new(3020,Duel.KNIGHT)
		pd.hero_id = w%HeroSpec.COUNT
		pd.set_weapon(w)
		hero.equip_twins(w==WeaponSpec.DUAL)
		for act in ["idle","light1","heavy","comet","tide"]:
			pd.action = act
			pd.age = 8
			pd.left = 10
			hero.pose(pd,0.5)
		for ew_i in 5:
			var expected_vis:bool = (w==ew_i+2)
			if hero.star.extra_weapons[ew_i].visible!=expected_vis:
				weapon_meshes_ok = false
	hero.free()
	check(weapon_meshes_ok,"All 7 3D weapons toggle exact sculpted 3D meshes (including Blazing Staff & Astral Chakram)")

	# 4. Pha 9 & 14: All 6 New 2-Phase 3D Bosses simulate & pose cleanly across Phase I & Phase II
	var knight_v := Vessel.new(true)
	var drake_v := Drake.new()
	var emp_v := Empress.new()
	for node in [knight_v,drake_v,emp_v]: root.add_child(node)
	var boss_sim_ok := true
	for sp in [Duel.SHOGUN,Duel.ARCHON,Duel.STORM,Duel.CONSTRUCT,Duel.BEHEMOTH,Duel.KIRIN]:
		var bd := Duel.new(3030,sp)
		for phase_i in [1,2]:
			if phase_i==2:
				bd.bhp = bd.max_bhp/2-10
			for t in 75:
				bd.step(Vector3(0.4,0,-0.2))
			if not bd.boss.is_finite() or not bd.hero.is_finite(): boss_sim_ok = false
			if bd.mirrors: emp_v.pose(bd,1.2)
			elif bd.furnace: drake_v.pose(bd,1.2)
			else: knight_v.pose(bd,1.2)
	check(boss_sim_ok and not knight_v.star.construct_gear.is_empty() and emp_v.behemoth_shields!=null and drake_v.kirin_antlers!=null,
		"All 6 new Bosses (Shogun, Archon, Storm, Construct, Behemoth, Kirin) simulate & pose with sculpted 3D regalia")
	for node in [knight_v,drake_v,emp_v]: node.free()

	# 5. Pha 10: Skills 9..12 (Vạn Kiếm, Thiên Thạch, Thời Không, Long Hồn) + 3D Omens VFX
	check(TechniqueSpec.valid_deck([9,10,11,12]),"Deck [9,10,11,12] validates cleanly")
	var fx := Omens.new()
	root.add_child(fx)

	# Skill 9: Vạn Kiếm (9-blade 3D astral sword rain = 23 dmg, 24 stagger)
	var d := Duel.new(3040,Duel.SHOGUN)
	d.tech.equip([9,10,11,12])
	d.hero = Vector3(0,0,8.5)
	d.boss = Vector3(0,0,-3.0)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech1")
	for i in 26:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-23 and d.stagger==24,"Vạn Kiếm rains 9 3D astral swords for 23 remote damage & 24 stagger")

	# Skill 10: Thiên Thạch (burning meteor = 26 dmg + 32 stagger + 3D crater)
	d = Duel.new(3041,Duel.SHOGUN)
	d.tech.equip([9,10,11,12])
	d.hero = Vector3(0,0,7.5)
	d.boss = Vector3(0,0,-2.0)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech2")
	for i in 30:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-26 and d.stagger==32,"Thiên Thạch drops 3D eclipse meteor for 26 damage & 32 stagger")

	# Skill 11: Thời Không (chrono stasis dome = 14 dmg + slows Boss windup by +30 ticks)
	d = Duel.new(3042,Duel.SHOGUN)
	d.tech.equip([9,10,11,12])
	d.hero = Vector3(0,0,3.0)
	d.boss = Vector3(0,0,-1.0)
	d.move = "cleave"
	d.begin("wind",25)
	d.step(Vector3.ZERO,"tech3")
	for i in 12:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-14 and d.left>30,"Thời Không deals 14 pulse damage and slows Boss windup by +0.5s")

	# Skill 12: Long Hồn (twin helical dragon wave across wide arena = 25 dmg + 10 energy)
	d = Duel.new(3043,Duel.STORM)
	d.tech.equip([9,10,11,12])
	d.hero = Vector3(0,0,9.0)
	d.boss = Vector3(0,0,-2.0)
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech4")
	for i in 38:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-25 and d.energy>=10,"Long Hồn surges across wide arena for 25 damage & +10% Q energy")

	# Skills 13..16: Băng Hà, Lôi Ngục, Viêm Quyển, Tinh Đồ
	check(TechniqueSpec.valid_deck([13,14,15,16]),"Deck [13,14,15,16] validates cleanly")
	d = Duel.new(3044,Duel.CONSTRUCT)
	d.tech.equip([13,14,15,16])
	d.move = "cleave"
	d.begin("wind",24)
	d.step(Vector3.ZERO,"tech1")
	for i in 12:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==d.max_bhp-22 and d.left>26,"13 · Băng Hà erupts 16 ice spikes for 22 damage & +18t freeze delay")

	d = Duel.new(3045,Duel.BEHEMOTH)
	d.tech.equip([13,14,15,16])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech2")
	for i in 34:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==d.max_bhp-27 and d.landed==3,"14 · Lôi Ngục electrocutes Boss 3 times for 27 total damage")

	d = Duel.new(3046,Duel.KIRIN)
	d.tech.equip([13,14,15,16])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech3")
	for i in 24:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==d.max_bhp-29,"15 · Viêm Quyển unleashes 3D fire tornado for 29 damage & floor fracture")

	d = Duel.new(3047,Duel.KIRIN)
	d.tech.equip([13,14,15,16])
	d.hp = 75
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech4")
	for i in 24:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==d.max_bhp-24 and d.hp==83 and d.energy>=14,"16 · Tinh Đồ heals +8 HP, charges +14% Q & deals 24 astral damage")

	# 7. Pha 18..56: True 3D Winged Flight (5 Flying Heroes), 32 Shonen & Elemental Skills, 8 Unique Q Ultimates & SSS Combo Rank
	check(HeroSpec.COUNT==8 and TechniqueSpec.COUNT==32,"8 Playable Heroes & 32 Shonen + Full-Elemental Square Skills registered")
	var fly_count := 0
	for h_i in HeroSpec.COUNT:
		if HeroSpec.can_fly(h_i): fly_count += 1
	check(fly_count==5,"5 Heroes possess innate Space x2 3D Winged Flight (Valkyrie, Phantom, Frostmoon, Seraph, Monarch)")

	var fd := Duel.new(3050,Duel.CONSTRUCT)
	fd.hero_id = HeroSpec.SERAPH
	fd.begin("recover",120)
	fd.step(Vector3.ZERO,"jump")
	for i in 4: fd.step()
	fd.step(Vector3.ZERO,"jump")
	for i in 45: fd.step(Vector3(0.5,0,-0.5))
	check(fd.flight_ticks>140 and fd.hero.y>1.65,"Thiên Dực double-jump enters sustained 3D Winged Flight at ~1.82m altitude")
	fd.step(Vector3.ZERO,"light")
	check(fd.tech.flight_bolt_ticks>0,"Mid-air attack during 3D Flight fires homing Starlight Feather Bolt")

	var f_hero := Vessel.new()
	root.add_child(f_hero)
	f_hero.pose(fd,1.0)
	check(f_hero.star.flight_wings!=null and f_hero.star.flight_wings.visible,"3D Flight Wings unfurl and animate on StarPose during flight")
	f_hero.free()

	check(TechniqueSpec.valid_deck([17,18,19,20]),"Deck [17,18,19,20] validates cleanly")
	# Skill 17: Ngự Không Vũ (grants flight to ANY hero + 21 dmg)
	d = Duel.new(3051,Duel.CONSTRUCT)
	d.hero_id = HeroSpec.SOVEREIGN
	d.tech.equip([17,18,19,20])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech1")
	for i in 18:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.flight_ticks>170 and d.hero.y>1.65 and d.bhp<d.max_bhp,"17 · Ngự Không Vũ grants 3.5s 3D Flight to any Hero & strikes Boss")

	# Skill 18: Hư Không Trảm (Acheron 7-rift glass shatter = 38 Phase II execute dmg)
	d = Duel.new(3052,Duel.KNIGHT)
	d.tech.equip([17,18,19,20])
	d.phase = 2
	d.bhp = 500
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech2")
	for i in 24:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==462,"18 · Hư Không Trảm deals 38 execute damage in Phase II")

	# Skill 19: Hố Đen Tinh Cầu (28 dmg + 34 stagger + +22t gravitational slow)
	d = Duel.new(3053,Duel.KNIGHT)
	d.tech.equip([17,18,19,20])
	d.move = "cleave"
	d.begin("wind",25)
	d.step(Vector3.ZERO,"tech3")
	for i in 18:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-28 and d.stagger==34 and d.left>26,"19 · Hố Đen Tinh Cầu deals 28 dmg, 34 stagger & slows Boss windup")

	# Skill 20: Thiên Phạt Thần Thương (3 x 10 = 30 dmg across 6 golden portals)
	d = Duel.new(3054,Duel.KNIGHT)
	d.tech.equip([17,18,19,20])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech4")
	for i in 40:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-30 and d.landed==3,"20 · Thiên Phạt rains 3 volleys of golden sky-lances for 30 damage")

	# Hero-Exclusive Q Ultimate Domain & Combo Style Rank
	var ud := Duel.new(3055,Duel.KIRIN)
	ud.hero_id = HeroSpec.MONARCH
	ud.energy = 100
	ud.begin("recover",90)
	ud.step(Vector3.ZERO,"totality")
	for i in 24:
		ud.step()
		for e in ud.events: fx.burst(e,ud)
	check(ud.bhp<ud.max_bhp-70 and ud.combo_hits>=3 and fx.ult_domain_rig.get_child_count()==8,
		"Ma Hoàng exclusive Q Ultimate unleashes Black-Sun Singularity Domain & builds Combo Style Rank")

	# 8. Pha 24..28: Lithe 3D Anime Rig, Size-Spectrum Boss Scales (0.86x..2.22x), Fierce Agile AI, Air-Dash & Battle Dialogue
	var b_vessel := Vessel.new(true)
	root.add_child(b_vessel)
	var fox_d := Duel.new(3060,Duel.FOX)
	b_vessel.pose(fox_d,0.5)
	var fox_sc := b_vessel.scale.x
	var duel_d := Duel.new(3061,Duel.DUELIST)
	b_vessel.pose(duel_d,0.5)
	var duel_sc := b_vessel.scale.x
	var tit_d := Duel.new(3062,Duel.TITAN)
	b_vessel.pose(tit_d,0.5)
	var tit_sc := b_vessel.scale.x
	check(is_equal_approx(fox_sc,0.86) and is_equal_approx(duel_sc,0.94) and is_equal_approx(tit_sc,2.22),
		"Boss scales span 0.86x Petite Kitsune, 0.94x Lithe Duelist, to 2.22x Colossal God-Titan")
	b_vessel.free()

	# Fierce Agile AI Phantom Sidestep when pressured during recovery + Player Mid-Air Dash Clone
	fox_d.hero = Vector3(0,0,1.2)
	fox_d.boss = Vector3(0,0,-1.0)
	fox_d.begin("recover",60)
	var stepped_evade := false
	for i in 22:
		fox_d.step()
		for e in fox_d.events:
			fx.burst(e,fox_d)
			if e.id=="boss_step": stepped_evade = true
	check(stepped_evade and fox_d.boss_evade_cd>0,"Fierce Agile Boss executes Phantom Sidestep Evasion out of recovery when pressured")

	var ad := Duel.new(3063,Duel.FOX)
	ad.hero_id = HeroSpec.FROSTMOON
	ad.begin("recover",80)
	ad.step(Vector3.ZERO,"jump")
	for i in 4: ad.step()
	ad.step(Vector3(1,0,0),"dash")
	check(ad.action=="dash" and ad.tech.ghost_ticks>0 and ad.hero.y>0.2,
		"Player Mid-Air Directional Dash glides airborne and spawns 3D phantom afterimage")
	check(BattleLines.HERO_ULT_LINES.size()==8 and BattleLines.BOSS_INTRO_LINES.size()==15 and Duel.ALL_ENCOUNTERS.all(func(b): return String(BattleLines.BOSS_INTRO_LINES.get(b.id,""))!="" and String(BattleLines.BOSS_SHIFT_LINES.get(b.id,""))!=""),
		"BattleLines gives every hero an ultimate line and all 15 bosses an intro and a phase line")

	# 8b. Pha 36..40: Skills 21..24, Multi-Layer Spectacle Engine & Cel-Anime Monsters
	check(TechniqueSpec.valid_deck([21,22,23,24]),"Deck [21,22,23,24] validates cleanly")
	# Skill 21: Thủy Long Toàn (heals +8 HP, slows windup +21t, deals 25 dmg & 26 stagger)
	d = Duel.new(3081,Duel.KNIGHT)
	d.tech.equip([21,22,23,24])
	d.hp = 72
	d.move = "cleave"
	d.begin("wind",25)
	d.step(Vector3.ZERO,"tech1")
	for i in 18:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-25 and d.hp==80 and d.left>25 and fx.spectacle!=null,
		"21 · Thủy Long Toàn heals +8 HP, slows Boss windup & deals 25 water-vortex damage")

	# Skill 22: Nhật Thực Bạo Phá (34 dmg & 36 stagger)
	d = Duel.new(3082,Duel.KNIGHT)
	d.tech.equip([21,22,23,24])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech2")
	for i in 22:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-34 and d.stagger==36,"22 · Nhật Thực Bạo Phá deals 34 nuclear nova dmg & 36 stagger")

	# Skill 23: Cửu Thiên Thần Lôi (32 dmg, 32 stagger & +12% Q)
	d = Duel.new(3083,Duel.KNIGHT)
	d.tech.equip([21,22,23,24])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech3")
	for i in 22:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-32 and d.stagger==32 and d.energy>=12,"23 · Cửu Thiên Thần Lôi deals 32 smite dmg, 32 stagger & +12% Q")

	# Skill 24: Ảnh Nguyệt Liên Trảm (5 x 7 = 35 dmg, 5 landed hits)
	d = Duel.new(3084,Duel.KNIGHT)
	d.tech.equip([21,22,23,24])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech4")
	for i in 45:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-35 and d.landed==5,"24 · Ảnh Nguyệt Liên Trảm lands 5 omnidirectional phantom slashes for 35 dmg")

	# 8c. Pha 42..46: Skills 25..28 (Earth, Wind, Nature, Dual Frost+Fire), Persistent 3D Floor Destruction & 4 Distinct Blender Anime Models!
	check(TechniqueSpec.valid_deck([25,26,27,28]),"Deck [25,26,27,28] validates cleanly")
	# Skill 25: Địa Chấn Nham Thạch (30 dmg + 38 stagger + persistent 3D crater)
	d = Duel.new(3091,Duel.KNIGHT)
	d.tech.equip([25,26,27,28])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech1")
	for i in 22:
		d.step()
		for e in d.events: fx.burst(e,d)
	var active_craters := 0
	for cs in fx.destruction.slots:
		if cs.active: active_craters += 1
	check(d.bhp==Duel.MAX_BOSS-30 and d.stagger==38 and active_craters>=1,
		"25 · Địa Chấn Nham Thạch deals 30 dmg, 38 stagger & leaves persistent 3D shattered stone floor crater")

	# Skill 26: Cuồng Phong Liệt Nhận (3 x 10 = 30 dmg)
	d = Duel.new(3092,Duel.KNIGHT)
	d.tech.equip([25,26,27,28])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech2")
	for i in 36:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-30 and d.landed==3,"26 · Cuồng Phong Liệt Nhận strikes 3 times inside emerald cyclone for 30 dmg")

	# Skill 27: Huyền Mộc Hoa Vũ (heals +14 HP & deals 26 nature dmg)
	d = Duel.new(3093,Duel.KNIGHT)
	d.tech.equip([25,26,27,28])
	d.hp = 70
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech3")
	for i in 22:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-26 and d.hp==84,"27 · Huyền Mộc Hoa Vũ summons 3D Spirit-Sakura Tree healing +14 HP & dealing 26 dmg")

	# Skill 28: Băng Hỏa Lưỡng Nghi (38 dual-element dmg + slows Boss windup +24t)
	d = Duel.new(3094,Duel.KNIGHT)
	d.tech.equip([25,26,27,28])
	d.move = "cleave"
	d.begin("wind",24)
	d.step(Vector3.ZERO,"tech4")
	for i in 24:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-38 and d.left>24,"28 · Băng Hỏa Lưỡng Nghi unleashes twin Frost+Fire pillars for 38 dmg & slows Boss")

	# 8d. Pha 51..55: 4 Luffy vs Doflamingo Shonen Skills (29..32), Soru Warp Pursuit & Flying 3D Physics Debris!
	check(TechniqueSpec.valid_deck([29,30,31,32]),"Shonen Deck [29,30,31,32] validates cleanly")
	d = Duel.new(3095,Duel.KNIGHT)
	d.tech.equip([29,30,31,32])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech1")
	for i in 56:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-42 and d.landed==7,"29 · Liên Hoàn Bộc Phá lands 7 supersonic Gatling hits for 42 dmg")

	d = Duel.new(3096,Duel.KNIGHT)
	d.tech.equip([29,30,31,32])
	d.move = "cleave"
	d.begin("wind",24)
	d.step(Vector3.ZERO,"tech2")
	for i in 22:
		d.step()
		for e in d.events: fx.burst(e,d)
	var flying_debris := 0
	for db in fx.destruction.debris:
		if float(db.age)>=0.0: flying_debris += 1
	check(d.bhp==Duel.MAX_BOSS-36 and d.stagger==46 and d.left>24 and flying_debris>=8,
		"30 · Bá Vương Chấn Thiên deals 36 dmg, 46 stagger, slows Boss & blasts flying 3D physics boulders")

	d = Duel.new(3097,Duel.KNIGHT)
	d.tech.equip([29,30,31,32])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech3")
	for i in 42:
		d.step()
		for e in d.events: fx.burst(e,d)
	check(d.bhp==Duel.MAX_BOSS-36 and d.landed==4,"31 · Thiên Tuyến Đoạn Không slices Boss 4 times with 12 razor strings for 36 dmg")

	d = Duel.new(3098,Duel.KNIGHT)
	d.tech.equip([29,30,31,32])
	d.begin("recover",90)
	d.step(Vector3.ZERO,"tech4")
	var peak_y := 0.0
	for i in 28:
		d.step()
		peak_y = maxf(peak_y,d.hero.y)
		for e in d.events: fx.burst(e,d)
	check(peak_y>5.5 and d.bhp==Duel.MAX_BOSS-44 and d.stagger==48,"32 · Đại Địa Phá Toái vaults >5.5m skyward & slams Boss for 44 dmg + 48 stagger")

	# Soru Flash-Warp Pursuit across wide arena (12m away -> closes straight into combat!)
	var sw := Duel.new(3099,Duel.KNIGHT)
	sw.set_arena_radius(35.0)
	sw.agile_combat = true
	sw.hero = Vector3(0,0,10.0)
	sw.boss = Vector3(0,0,-2.0)
	sw.begin("recover",90)
	sw.step(Vector3.ZERO,"light")
	var warped_ev := false
	for e in sw.events:
		if e.id=="soru_warp": warped_ev = true
	for i in 12: sw.step()
	check(warped_ev and sw.ground(sw.hero).distance_to(sw.boss)<6.8,
		"Soru Flash-Warp Pursuit closes medium/long range instantaneously in agile combat")

	# 9. Pha 30..34 & 42: 4 Distinct Sculpted Blender Anime Models (Heroine, Male Ronin, Valkyrie, Shadow), 2-Charge Flash-Step & 3 Monster Rigs!
	var heroine_v := Vessel.new()
	root.add_child(heroine_v)
	var models_swapped_ok := true
	for mid in [0,1,2,3]:
		var hd := Duel.new(3070+mid,Duel.SKY_WYVERN)
		hd.hero_id = mid
		heroine_v.pose(hd,0.5)
		if heroine_v.star.active_model_key!=heroine_v.star.HERO_MODELS[mid]:
			models_swapped_ok = false
		if not (heroine_v.star.palette.has("skin") and heroine_v.star.palette.has("hair") and heroine_v.star.palette.has("silk")):
			models_swapped_ok = false
	check(models_swapped_ok and heroine_v.star.hero_bodies.size()==4,
		"All 4 sculpted Blender 3D anime models (Heroine, Male Ronin, Valkyrie, Shadow) hot-swap cleanly with face/hair/skin slots")
	heroine_v.free()

	# 2-Charge Flash-Step & Magnetic Gap-Closer Lunge in Agile Combat
	var ag := Duel.new(3071,Duel.ARACHNID)
	ag.hero = Vector3(0,0,5.2)
	ag.boss = Vector3(0,0,0.0)
	ag.begin("recover",90)
	ag.step(Vector3.ZERO,"dash")
	for i in 18: ag.step()
	ag.step(Vector3.ZERO,"dash")
	check(ag.action=="dash" and ag.dash_charges==0,"2-Charge Flash-Step allows consecutive chained dodges")
	var mg := Duel.new(3072,Duel.SKY_WYVERN)
	mg.hero = Vector3(0,0,5.0)
	mg.boss = Vector3(0,0,0.0)
	mg.begin("recover",90)
	var z_before := mg.hero.z
	mg.step(Vector3.ZERO,"heavy")
	for i in 18: mg.step()
	check(z_before-mg.hero.z>1.4 and mg.bhp<mg.max_bhp,"Magnetic Gap-Closer lunges smoothly into range and connects against Flying Wyvern")

	# Bespoke 3D Creature Rigs (Flying Sky-Wyvern, 8-Legged Spider, Eldritch 8-Tentacle Eye Horror)
	var mons := Monstrosities.new()
	root.add_child(mons)
	for sp_m in [Duel.SKY_WYVERN,Duel.ARACHNID,Duel.ELDRITCH]:
		var md := Duel.new(3073,sp_m)
		mons.set_creature(sp_m.id)
		mons.pose(md,1.2)
	mons.set_creature("sky_wyvern")
	mons.pose(Duel.new(3074,Duel.SKY_WYVERN),0.5)
	check(mons.wyv_body.position.y>2.5 and mons.sp_legs.size()==8 and mons.el_tentacles.size()==8 and mons.el_rings.size()==3 and mons.wyv_mats.size()>=2 and mons.sp_mats.size()>=2 and mons.el_mats.size()>=2,
		"Monstrosities animates Cel-Anime Flying Dragon (y>2.5m), 8-Legged Spider & 8-Tentacle Eldritch Horror")
	mons.free()
	fx.free()

	# 6. Live Arena Switching (Bosses 4..6, [P] Hero, [O] Weapon, [F7] Floor Scale) & Profile v2 Persistence
	var arena = load("res://game/arena.tscn").instantiate()
	var tmp_cfg := OS.get_user_data_dir()+"/exp_test_"+str(OS.get_process_id())+".cfg"
	arena.profile.path = tmp_cfg
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.handle(KEY_4)
	check(arena.duel.encounter==Duel.SHOGUN,"KEY_4 selects Boss 4 Kiếm Thánh Huyết Nguyệt in Lobby")
	arena.handle(KEY_5)
	check(arena.duel.encounter==Duel.ARCHON and arena.duel.mirrors!=null,"KEY_5 selects Boss 5 Cự Tượng Tinh Cầu")
	arena.handle(KEY_6)
	check(arena.duel.encounter==Duel.STORM and arena.duel.furnace!=null,"KEY_6 selects Boss 6 Lôi Đế Hắc Long")
	arena.handle(KEY_7)
	check(arena.duel.encounter==Duel.CONSTRUCT,"KEY_7 selects Boss 7 Kim Giáp Thần Cơ")
	arena.handle(KEY_8)
	check(arena.duel.encounter==Duel.BEHEMOTH,"KEY_8 selects Boss 8 Tinh Không Cổ Thần")
	arena.handle(KEY_9)
	check(arena.duel.encounter==Duel.KIRIN and arena.duel.max_bhp==1700,"KEY_9 selects Boss 9 Lôi Lộc Tuyết Vương (1700 HP)")
	arena.handle(KEY_0)
	check(arena.duel.encounter==Duel.FOX and arena.duel.fierce_ai,"KEY_0 selects Boss 10 Ảnh Vũ Linh Hồ (0.86x Fierce AI)")
	arena.handle(KEY_MINUS)
	check(arena.duel.encounter==Duel.DUELIST,"KEY_MINUS selects Boss 11 Song Tuyệt Kiếm Cơ (0.94x)")
	arena.handle(KEY_EQUAL)
	check(arena.duel.encounter==Duel.TITAN and arena.duel.max_bhp==2150,"KEY_EQUAL selects Boss 12 Thái Cổ Thần Vương (2.22x, 2150 HP)")
	arena.handle(KEY_F8)
	check(arena.duel.encounter==Duel.SKY_WYVERN and arena.monstrosities!=null and arena.monstrosities.visible and not arena.knight.visible,
		"KEY_F8 selects Boss 13 Thiên Long Bão Tố (14m Airborne Dragon) with bespoke Monstrosities rig")
	arena.handle(KEY_F9)
	check(arena.duel.encounter==Duel.ARACHNID and arena.monstrosities.active_id=="arachnid",
		"KEY_F9 selects Boss 14 Hắc Nhện Vực Thẳm (8-Legged Spider)")
	arena.handle(KEY_F10)
	check(arena.duel.encounter==Duel.ELDRITCH and arena.monstrosities.active_id=="eldritch",
		"KEY_F10 selects Boss 15 Hư Không Đa Nhãn Quái (Eldritch Horror)")
	check(arena.sound.bank.has("roar_dragon") and arena.sound.bank.has("screech_spider") and arena.sound.bank.has("drone_eldritch")
		and arena.sound.bank.roar_dragon.data!=arena.sound.bank.screech_spider.data,
		"AAA Fighting-Game DSP Audio Bank synthesizes distinct Dragon Roar, Spider Screech & Eldritch Drone")
	var elem_audio_ok := true
	for ak in ["slash","sword_light","sword_heavy","sword_twin","weapon_pole","weapon_chakram","haki_clash","elem_water","elem_fire","elem_lightning","elem_ice","elem_wind","elem_earth","elem_light","elem_void","elem_nature"]:
		if not arena.sound.bank.has(ak): elem_audio_ok = false
	check(elem_audio_ok and arena.sound.bank.slash.mix_rate==44100 and arena.sound.bank.elem_water.mix_rate==44100 and arena.sound.bank.haki_clash.mix_rate==44100
		and arena.sound.bank.elem_water.data!=arena.sound.bank.elem_fire.data and arena.sound.bank.sword_light.data!=arena.sound.bank.sword_heavy.data,
		"44.1 kHz Real Forged-Steel Swords, 9 Distinct Elemental Audio Banks & Conqueror's Haki Clash synthesized cleanly")
	arena.entrance.trigger("sky_wyvern",Vector3(0,0,-4),2.2,arena.stage.perimeter.get_gate_position())
	check(arena.entrance.active and arena.entrance.style=="wyvern" and arena.stage.perimeter!=null and arena.stage.perimeter.gate_root!=null and arena.stage.perimeter.trunk_mm.multimesh.instance_count>=12,
		"Dedicated North Boss Arena Gate, 2.2s Boss Gate Entrance & Sparse Unobstructed Perimeter Ring initialize cleanly")
	arena.entrance.clear()
	check(arena.hud.click_hero_portrait(arena.hud.hero_portrait_rect(1).get_center())==1 and arena.hud.click_hero_portrait(arena.hud.hero_portrait_rect(7).get_center())==7,
		"Lobby 8-Hero Portrait Selector strip hit-tests all 8 sculpted characters cleanly")
	arena.handle(KEY_Y)
	check(arena.profile.fierce_mode,"KEY_Y toggles global Fierce Agile AI mode in Lobby")
	check(arena.hud.click_boss_pill(arena.hud.boss_pill_rect(0).get_center())==0 and arena.hud.click_boss_pill(arena.hud.boss_pill_rect(9).get_center())==9,
		"Compact 2-Row 15-Boss Lobby carousel hit-tests Row 1 & Row 2 clicks cleanly")
	arena.hud.trigger_dialogue("Thiên Dực","",BattleLines.BOSS_INTRO_LINES["fox"],false,2.0)
	check(arena.hud.voice_timer>1.5 and arena.hud.voice_line!="","Cinematic Battle Voice-Line & Subtitle banner activates cleanly")
	arena.hud.push_floater(Vector3.ZERO,"3553!",Color.GOLD,true)
	check(arena.hud.floaters.size()==1,"World-space anime floating damage number spawns cleanly")
	arena.handle(KEY_P)
	arena.handle(KEY_O)
	arena.handle(KEY_O)
	arena.handle(KEY_F7)
	arena.handle(KEY_F7)
	arena.hud.skill_bar.assign(arena,0,29)
	arena.hud.skill_bar.assign(arena,1,30)
	arena.hud.skill_bar.assign(arena,2,31)
	arena.hud.skill_bar.assign(arena,3,32)
	check(arena.duel.hero_id==1 and arena.duel.weapon==WeaponSpec.GREATSWORD and arena.duel.radius>=34.5,
		"Live [P] Hero, [O] Weapon (Greatsword), [F7] Ø70m Grand Floor, and Shonen Skills 29-32 apply immediately")
	# Verify locked extra boss rejection before unlock chain
	check(not arena.profile.unlocked("storm") and not arena.profile.record("storm",false,2950),
		"Locked extra boss Storm rejects direct victory record before prior bosses are cleared")
	check(arena.profile.store(),"Profile v2 saves Hero, 3D Weapon, 32-Skill Shonen Deck & Ø70m Arena Scale")

	var reload_loadout := Profile.new()
	reload_loadout.path = tmp_cfg
	check(reload_loadout.load_profile() and reload_loadout.hero_id==1 and reload_loadout.weapon_choice==2
		and reload_loadout.deck==[29,30,31,32] and reload_loadout.arena_scale_idx==2 and reload_loadout.best("storm",false)==0,
		"Profile v2 persists Hero, 3D Weapon, 32-Skill Shonen Deck & Ø70m Arena Scale without bypassing boss unlock")

	# Unlock through the valid progression chain, then verify Storm record round-trip
	var chain_ok := true
	for boss_id in ["knight","dragon","empress","shogun","archon"]:
		if not arena.profile.record(boss_id,false,3200): chain_ok = false
	check(chain_ok and arena.profile.unlocked("storm") and arena.profile.record("storm",false,2950) and arena.profile.store(),
		"Extra boss Storm unlocks after progression chain and saves victory record cleanly")

	var reload_p := Profile.new()
	reload_p.path = tmp_cfg
	check(reload_p.load_profile() and reload_p.hero_id==1 and reload_p.weapon_choice==2
		and reload_p.deck==[29,30,31,32] and reload_p.arena_scale_idx==2 and reload_p.best("storm",false)==2950,
		"Profile v2 persists Hero, 3D Weapon, 32-Skill Shonen Deck, Ø70m Arena Scale & unlocked Extra Boss records")
	for ext in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(tmp_cfg+ext): DirAccess.remove_absolute(tmp_cfg+ext)
	arena.sound.silence()
	await create_timer(0.4).timeout
	arena.free()
	arena = null
	await process_frame

	print("EXPANSION cases=",cases," faults=",faults)
	quit(1 if faults>0 else 0)
