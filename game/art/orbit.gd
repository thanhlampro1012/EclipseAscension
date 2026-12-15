extends Camera3D

const TURN_SPEED = 8.0 * PI / 180.0 * 60.0
const TURN_ACCEL = TURN_SPEED * 15.0
const CROSSING_RADIUS = 0.65

var yaw := 0.0
var turn_rate := 0.0
var shoulder_shift := 0.0
var pitch := 0.26
var shake := 0.0
var calm := false
var reduced := false

func rotate_view(delta:Vector2):
	yaw = wrapf(yaw-delta.x,-PI,PI)
	pitch = clampf(pitch+delta.y,0.085,0.98)

func relative(x:float,z:float) -> Vector3:
	return Vector3(x,0,z).rotated(Vector3.UP,yaw).limit_length(1)

func track(dir:Vector3, dt:float, snap:bool):
	var target := atan2(-dir.x,-dir.z)
	if snap:
		yaw = target
		return
	if dt<=0: return
	var delta := angle_difference(yaw,target)
	# Straight crossings can land on either side of PI due to rounding.
	if absf(delta)>PI-0.001: delta = -PI if turn_rate<0 else PI
	var rate := delta*(1.0-exp(-dt*18))/dt
	turn_rate = move_toward(turn_rate,clampf(rate,-TURN_SPEED,TURN_SPEED),TURN_ACCEL*dt)
	yaw = wrapf(yaw+turn_rate*dt,-PI,PI)

func follow(d, dt:float, title:bool, snap:=false):
	if snap or title or not d.locked: turn_rate = 0
	var alpha := 1.0-exp(-dt*11) if not snap else 1.0
	var base:Vector3 = d.ground(d.hero)
	var gap := base.distance_to(d.boss)
	var height:float = 1.14+d.hero.y*0.56
	var pivot := base+Vector3.UP*height
	var length := 5.35
	var aim := pivot
	var tilt := pitch
	var angle := yaw
	var goal := 60.0
	if title:
		position = Vector3(2.4,2.2,8.6)
		look_at(Vector3(-1.9,1.65,-1))
		fov = 53
		return
	if d.locked:
		var dir:Vector3 = d.toward()
		if d.action=="dash" and gap<CROSSING_RADIUS:
			turn_rate = 0
		else:
			track(dir,dt,snap)
		angle = yaw
		tilt = clampf(0.315+0.006*gap+pitch-0.26,0.21,lerpf(0.67,0.36,smoothstep(3.0,15.0,gap)))
		aim += dir*minf(2.1,gap*0.35)
		length += 0.47+minf(2.1,gap*0.15)
		goal = 62+minf(gap*0.48,8)
	if d.action=="totality" and not reduced:
		var pulse := sin(PI*d.age/52.0)
		angle += pulse*0.69
		goal -= 12*pulse
		length -= pulse*0.71
		tilt += 0.14*pulse
	var offset := Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,angle)
	position = pivot + offset*length
	# Keep the boss visible over the near shoulder. Reduced FX avoids swaying with each jump.
	var shift := 0.0
	if d.locked:
		var lift := 1.0 if reduced else smoothstep(0.0,1.5,d.hero.y)
		shift = 2.95*lift*(1.0-smoothstep(2.4,5.0,gap))
	shoulder_shift = shift if snap else move_toward(shoulder_shift,shift,7.5*dt)
	# Move around the pair instead of pulling farther back at point-blank range.
	var advance := maxf(0.0,shoulder_shift-1.95)
	position += Vector3(1.27+shoulder_shift,0,-advance).rotated(Vector3.UP,angle)
	if not calm and not reduced and shake>0:
		position += Vector3(sin(d.ticks*4.0),cos(d.ticks*2.72),0)*shake
	shake = maxf(0,shake-dt*0.65)
	fov = lerpf(fov,goal,alpha)
	look_at(aim+Vector3.RIGHT.rotated(Vector3.UP,angle)*0.49,Vector3.UP)
