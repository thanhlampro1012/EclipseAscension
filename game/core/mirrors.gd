extends RefCounted

const COUNT := 6
const OPEN_TICKS := 30
const TURN := PI/10.0
var sites:Array[Vector3] = []
var broken:Array[bool] = []
var index := -1
var closed := -1
var cursor := 2
var normal := Vector3.ZERO
var tip := Vector3.ZERO
var reflected := false
var turn := 0.0
var mist := false

func _init(radius:float):
	for i in COUNT:
		sites.append(Vector3.BACK.rotated(Vector3.UP,i*TAU/COUNT)*radius)
		broken.append(false)

func next_mirror() -> int:
	for offset in COUNT:
		var i := (cursor+offset)%COUNT
		if not broken[i]: return i
	return -1

# Lock both segments at warning start. A removed return never acquires a new target.
func plan(d):
	index = closed if closed>=0 else next_mirror()
	reflected = false
	turn = 0.0
	var reach:float = d.moves.prism.reach
	if index<0 or d.origin.is_equal_approx(sites[index]):
		index = -1
		var along:float = d.origin.dot(d.face)
		var distance := sqrt(maxf(0.0,along*along+d.radius*d.radius-d.origin.length_squared()))-along
		d.end = d.origin+d.face*minf(maxf(reach,d.radius*2.08),distance)
		tip = d.end
		return
	cursor = (index+1)%COUNT
	var pivot := sites[index]
	d.end = pivot
	var incoming:Vector3 = (pivot-d.origin).normalized()
	d.face = incoming
	var aim:Vector3 = d.ground(d.hero)-pivot
	var outgoing := -pivot.normalized() if aim.is_zero_approx() else aim.normalized()
	if d.phase==2:
		turn = TURN if outgoing.rotated(Vector3.UP,TURN).dot(pivot)<-0.5 else -TURN
		outgoing = outgoing.rotated(Vector3.UP,turn)
	normal = (outgoing-incoming).normalized()
	var bounce := incoming-2.0*incoming.dot(normal)*normal
	tip = pivot+bounce*clampf(-2.0*pivot.dot(bounce),0.0,maxf(reach,d.radius*2.08))
	reflected = index!=closed

func seal(active:bool):
	closed = index if active and index>=0 and not broken[index] else next_mirror()
	if active: reflected = false

func shatter(foot:Vector3,reach:float,active:bool) -> int:
	for i in COUNT:
		if broken[i] or foot.distance_to(sites[i])>reach: continue
		broken[i] = true
		if i==closed: closed = -1
		if active and i==index: reflected = false
		return i
	return -1

func opening() -> int:
	if closed<0 or closed!=index: return 0
	closed = -1
	return OPEN_TICKS
