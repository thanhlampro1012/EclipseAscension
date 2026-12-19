extends RefCounted

enum { EMPTY, RECALL, SWAP, HOVER, SLIP, QUENCH, SHATTER, RIM, OVERFLOW, THREAD, HEART, MIST, WITNESS }
const NAMES = ["Chưa gắn","Hồi tuyến","Lệch pha","Neo trời","Xé màn","Tro ngược","Phá kính",
	"Vành mỏng","Tàn âm","Ngân tuyến","Nhật tâm","Tro lạnh","Chứng nhật"]
const SHATTER_REACH := 4.25
const HOVER_TICKS := 21
const MIST_TICKS := 24
var active := [0,0]
var passive := [0,0]
var takeoff := Vector3.ZERO
var recall_left := 0
var hover_left := 0
var hovered := false
var overflowed := false
var twin_hits := -1
var heal_ready := false
var heal_phase := 0
var pillar := -1

static func valid(slots:Array) -> bool:
	if slots.size()!=5: return false
	for i in slots.size():
		var id = slots[i]
		if typeof(id)!=TYPE_INT: return false
		if id==EMPTY: continue
		if i==0 and id!=1: return false
		if i in [1,2] and (id<RECALL or id>SHATTER): return false
		if i in [3,4] and (id<RIM or id>WITNESS): return false
		if i in [2,4] and id==slots[i-1]: return false
	return true

static func unavailable(id:int,encounter:String) -> String:
	if id==QUENCH and encounter!="dragon": return "Cần dung nham của Rồng Lửa"
	if id in [SHATTER,MIST] and encounter!="empress": return "Cần Điện Gương"
	if id==WITNESS and encounter!="knight": return "Cần chuỗi đôi của Kỵ Sĩ"
	return ""

func jump(foot:Vector3):
	takeoff = foot
	recall_left = 120
	hovered = false

func target(d) -> int:
	if not d.mirrors: return -1
	var reach := SHATTER_REACH*maxf(1.0,d.radius/12.0)
	for i in d.mirrors.COUNT:
		if not d.mirrors.broken[i] and d.ground(d.hero).distance_to(d.mirrors.sites[i])<=reach:
			return i
	return -1

func reason(d,id:int) -> String:
	var arena := unavailable(id,d.encounter.id)
	if arena!="": return arena
	match id:
		RECALL:
			if recall_left<=0: return "Cần bật nhảy trong 2 giây qua"
			if takeoff.length()>d.radius or takeoff.distance_to(d.boss)<d.HERO_RADIUS+d.BOSS_RADIUS:
				return "Điểm đáp bị chặn"
			if d.furnace and d.furnace.burning>0 and d.furnace.hot(takeoff,d.HERO_RADIUS):
				return "Điểm đáp có dung nham"
		SWAP:
			if d.echoes.size()<2: return "Cần hai ấn"
		HOVER:
			if d.hero.y<=0 or hovered: return "Cần một lần nhảy mới"
		SLIP:
			if d.echoes.is_empty(): return "Cần một ấn"
		QUENCH:
			if d.furnace.burning<=0 or not d.furnace.hot(d.ground(d.hero),d.HERO_RADIUS) or d.hero.y>0:
				return "Cần đứng trên dung nham"
		SHATTER:
			if target(d)<0: return "Cần đứng gần trụ còn nguyên"
	return ""

func cast(d,id:int,axis:Vector3):
	if id==EMPTY: return
	var blocked := reason(d,id)
	if blocked!="":
		d.effect("hint",d.hero,blocked)
		return
	match id:
		RECALL:
			d.hero = takeoff
			d.vy = 0.0
			recall_left = 0
			hover_left = 0
			d.start("recall")
		SWAP:
			var index:int = d.echo_index()
			var other := 1 if d.oldest_first else index-1
			var next:String = d.echoes[index]
			d.echoes[index] = d.echoes[other]
			d.echoes[other] = next
			d.start("swap")
		HOVER:
			hovered = true
			hover_left = HOVER_TICKS
		SLIP:
			d.spend_echo()
			d.start("slip")
			d.dash_dir = d.WeaponSpec.flank(d.toward(),axis,true)
		QUENCH:
			d.furnace.quench(d.ground(d.hero),d.HERO_RADIUS)
		SHATTER:
			pillar = target(d)
			hover_left = 0
			d.start("shatter")
			var gap:Vector3 = d.mirrors.sites[pillar]-d.ground(d.hero)
			if not gap.is_zero_approx(): d.facing = gap.normalized()
	d.effect("skill",d.hero,NAMES[id],d.facing)

func advance(d):
	match d.action:
		"recall": d.start("idle")
		"swap":
			if d.age>=14: d.start("idle")
		"slip":
			d.hero += d.dash_dir*0.28
			if d.age>=8: d.start("idle")
		"shatter":
			if d.age<=8:
				var gap:Vector3 = d.mirrors.sites[pillar]-d.ground(d.hero)
				d.hero += gap.limit_length(0.21)
				d.vy = 0.0
				d.hero.y *= float(8-d.age)/(9-d.age)
			if d.age==8:
				d.effect("slash",d.hero,"",d.facing)
				d.break_pillar(3.05*maxf(1.0,d.radius/12.0))
			if d.age>=18: d.start("idle")

func on_warning(d):
	# A linked Return shares Twin's budget. Its standalone drill is a new chain.
	if d.move!="return" or d.drill=="return":
		overflowed = false
		twin_hits = d.hits if d.move=="twin" else -1

func after_contact(d):
	if d.move!="return": return
	if WITNESS in passive and twin_hits==d.hits and heal_phase!=d.phase:
		heal_ready = true
		heal_phase = d.phase
		d.effect("skill",d.hero,NAMES[WITNESS])
	twin_hits = -1
