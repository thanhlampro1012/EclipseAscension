extends RefCounted

const SECTOR := TAU/6.0
const HUB := 2.6
const LANE := 1.4
const BURN_TICKS := 66
const CLEARANCE := 1.0
var sectors := 0
var axis := Vector3.ZERO
var cool := Vector3.ZERO
var burning := 0
var escape := Vector3.ZERO
var lead := Vector3.ZERO
const LEAD_TICKS := 10

# Signed distance to the nearer edge of a symmetric fan.
static func edge(offset:Vector3,forward:Vector3,sine:float) -> float:
	return absf(offset.x*forward.z-offset.z*forward.x)*sqrt(1.0-sine*sine)-offset.dot(forward)*sine

func hot(foot:Vector3,padding:float) -> bool:
	if sectors==0 or foot.length()<HUB-padding: return false
	if cool!=Vector3.ZERO and foot.dot(cool)>0 and absf(foot.cross(cool).y)<LANE-padding: return false
	return edge(foot,axis,sin(sectors*SECTOR*0.5))<=padding

func clear():
	axis = Vector3.ZERO
	sectors = 0
	burning = 0
	cool = Vector3.ZERO

func quench(foot:Vector3,padding:float):
	if sectors==0: return
	cool = foot.normalized() if hot(foot,padding) else axis

func plan(d):
	clear()
	var foot:Vector3 = d.ground(d.hero)
	if d.move=="breath":
		var start := roundf(atan2(foot.x,foot.z)/SECTOR)
		var wind := 1 if d.phase==1 else -1
		# Try the aimed sector first. Rotate the pour if the rim or boss blocks the exit.
		for count in range(d.phase,0,-1):
			sectors = count
			for turn in 6:
				axis = Vector3.BACK.rotated(Vector3.UP,SECTOR*(start+wind*(turn+0.5*(count-1))))
				if find_exit(d,foot): return
		clear()
	if not find_exit(d,foot):
		if not d.agile_combat: push_error("No reachable furnace exit for "+d.move)
		# Đối thủ có thể bị đẩy sát người chơi trên sân rộng. Khi đó chỉ hướng xa tâm đòn; nhảy hoặc né vẫn thoát được.
		var away:Vector3 = foot-d.destination
		away.y = 0.0
		escape = (foot+(away.normalized() if away.length_squared()>0.001 else Vector3.BACK)*4.0).limit_length(d.radius-1.0)

func find_exit(d,foot:Vector3) -> bool:
	lead = Vector3.ZERO
	if straight(d,foot,d.left-10): return true
	if foot.length()<d.radius-2.0: return false
	# A player pinned between the rim and the dragon must run along the rim
	# before turning in. Project each step exactly as Duel.constrain does.
	var tangent := foot.cross(Vector3.UP).normalized()
	if tangent.dot(d.boss)>0: tangent = -tangent
	for side in [tangent,-tangent]:
		var at := foot
		for tick in LEAD_TICKS:
			at = (at+side*d.RUN_STEP).limit_length(d.radius)
			if at.distance_to(d.boss)<d.BOSS_RADIUS+d.HERO_RADIUS: break
			if tick==LEAD_TICKS-1 and straight(d,at,d.left-10-LEAD_TICKS):
				lead = side
				return true
	return false

func straight(d,foot:Vector3,ticks:int) -> bool:
	# Reserve ten ticks for reaction. The destination fits a 2 m wide path
	# after accounting for the player radius. Do not route through the boss.
	var margin:float = CLEARANCE+d.HERO_RADIUS+d.RUN_STEP*0.5
	var budget:float = ticks*d.RUN_STEP
	var separation:float = d.BOSS_RADIUS+d.HERO_RADIUS
	for step in range(1,ceili(budget)+1):
		for i in 48:
			var target := foot+Vector3.BACK.rotated(Vector3.UP,i*TAU/48)*minf(step,budget)
			if target.length()>d.radius-margin or hot(target,margin) or d.covered(target,margin): continue
			var closest := Geometry3D.get_closest_point_to_segment(d.boss,foot,target)
			if closest.distance_to(d.boss)+0.0001<minf(foot.distance_to(d.boss),separation): continue
			if target.distance_to(d.boss)<margin+d.BOSS_RADIUS or target.distance_to(d.destination)<margin+d.BOSS_RADIUS: continue
			escape = target
			return true
	return false
