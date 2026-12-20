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
var framing := Vector3.ZERO
var cam_roll := 0.0
var fov_kick := 0.0
var impact_punch := Vector3.ZERO
var parry_snap_t := 0.0
var parry_snap_max := 0.24
var parry_snap_side := 1.0
var parry_snap_mid := Vector3.ZERO

func trigger_parry_snap(mid_pt:Vector3,sign_s:=1.0):
	if calm or reduced: return
	parry_snap_t = parry_snap_max
	parry_snap_side = -1.0 if sign_s < 0.0 else 1.0
	parry_snap_mid = mid_pt

func punch(dir_world:Vector3,strength:float):
	if calm or reduced: return
	var d := dir_world.normalized() if dir_world.length_squared() > 0.001 else Vector3.BACK
	impact_punch += d * clampf(strength,0.0,0.42)
	if impact_punch.length() > 0.48:
		impact_punch = impact_punch.normalized() * 0.48

func fov_pulse(delta_deg:float):
	if calm or reduced: return
	fov_kick = clampf(fov_kick + delta_deg,-7.5,11.5)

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

func follow_entrance(d, dt:float, boss_focus:Vector3, u:float, style:="knight_oath"):
	# Wave-7C: Bespoke per-boss entrance camera choreography (dive-cam, quake low-angle, Dutch-roll katana cut, phantom orbit, mirror push-in!)
	var hero_pt:Vector3 = d.ground(d.hero) + Vector3.UP * 1.2
	var cam_target := Vector3.ZERO
	var look_pt := boss_focus.lerp(hero_pt,0.14)
	var want_fov := lerpf(48.0,60.0,u)
	var roll_r := 0.0
	match style:
		"titan_quake","dragon_caldera","knight_oath":
			# Dramatic low-angle Hero-to-Colossus tilt-up emphasizing towering stature!
			var ang := lerpf(-0.55,0.28,smoothstep(0.0,1.0,u))
			var off := Vector3(sin(ang) * 7.8,lerpf(0.95,2.25,u),cos(ang) * 7.8)
			cam_target = boss_focus + Vector3(off.x,off.y - boss_focus.y + 1.0,off.z)
			want_fov = lerpf(42.0,58.0,u)
		"wyvern","construct_orbital","archon_seraph":
			# Steep high-to-low vertical crane tracking supersonic descent!
			var ang := lerpf(0.65,-0.25,u)
			var dist := lerpf(13.5,8.2,smoothstep(0.0,1.0,u))
			cam_target = boss_focus + Vector3(sin(ang) * dist,lerpf(4.8,1.8,u),cos(ang) * dist)
			want_fov = lerpf(56.0,64.0,u)
		"arachnid_web":
			# High ambush top-down tilt dropping down with the spider onto the arena!
			cam_target = boss_focus + Vector3(lerpf(-5.5,3.8,u),lerpf(6.8,2.1,u),lerpf(6.2,7.8,u))
			want_fov = lerpf(52.0,60.0,u)
		"shogun_iaijutsu","eldritch_abyss":
			# Dramatic Dutch-tilt slow push-in toward blood-moon / void eye!
			cam_target = boss_focus + Vector3(lerpf(4.2,-2.2,u),lerpf(1.9,1.6,u),lerpf(9.2,6.4,u))
			roll_r = lerpf(0.16,-0.06,u) if style == "shogun_iaijutsu" else lerpf(-0.18,0.08,u)
			want_fov = lerpf(44.0,56.0,u)
		"fox_phantoms","duelist_afterimage","storm_tempest","kirin_blizzard":
			# Fast sweeping lateral whip-orbit tracking high-speed phantom/thunder reveal!
			var ang := lerpf(-1.05,0.42,smoothstep(0.0,1.0,u))
			var dist := lerpf(9.6,7.0,u)
			cam_target = boss_focus + Vector3(sin(ang) * dist,lerpf(2.8,1.75,u),cos(ang) * dist)
			roll_r = -0.09 * sin(u * PI)
			want_fov = lerpf(52.0,62.0,u)
		_:
			# Empress Mirror / Behemoth Rift: Regal centered slow push-in reveal!
			var ang := lerpf(0.32,-0.18,u)
			var dist := lerpf(10.8,7.2,smoothstep(0.0,1.0,u))
			cam_target = boss_focus + Vector3(sin(ang) * dist,lerpf(2.6,2.0,u),cos(ang) * dist)
			want_fov = lerpf(46.0,58.0,u)
	cam_target.y = maxf(0.65,cam_target.y)
	var a := 1.0 - exp(-dt * 7.2) if dt > 0 else 1.0
	position = position.lerp(cam_target,a)
	if not calm and not reduced and shake > 0:
		position += Vector3(sin(d.ticks * 4.0 + u * 28.0),cos(d.ticks * 2.72 + u * 21.0),0) * shake
	shake = maxf(0.0,shake - dt * 0.75)
	fov = lerpf(fov,want_fov,a)
	var fwd := (look_pt - position).normalized()
	if fwd.length_squared() < 0.001: fwd = Vector3.FORWARD
	var up_v := Vector3.UP.rotated(fwd,0.0 if (calm or reduced) else roll_r)
	look_at(look_pt,up_v)

func follow_inspect(hero_pos:Vector3, dt:float, yaw_i:float, pitch_i:float, dist_i:float, snap:=false):
	# 360-degree Genshin / Wuthering Waves Lobby Character Showcase & Photo Mode!
	var zoom_t := clampf((dist_i - 1.15) / (4.4 - 1.15),0.0,1.0)
	var look_h := lerpf(1.48,1.02,zoom_t)
	var focus := Vector3(hero_pos.x,hero_pos.y + look_h,hero_pos.z)
	var off := Vector3(0.0,sin(pitch_i),cos(pitch_i)).rotated(Vector3.UP,yaw_i) * dist_i
	var target_pos := focus + off
	var a := 1.0 if (snap or dt <= 0.0) else (1.0 - exp(-dt * 12.0))
	position = position.lerp(target_pos,a)
	fov = lerpf(fov,lerpf(36.0,50.0,zoom_t),a)
	look_at(focus,Vector3.UP)

func follow_photo_mode(dt:float, focus:Vector3, yaw_p:float, pitch_p:float, dist_p:float, fov_p:float, roll_p:float, snap:=false):
	# Phase 6D-2: Live Frozen-Time Battle Photo Mode Free-Orbit Camera (FOV + Pan + Dutch Roll)!
	var off := Vector3(sin(yaw_p) * cos(pitch_p),sin(pitch_p),cos(yaw_p) * cos(pitch_p)) * clampf(dist_p,1.15,26.0)
	var target_pos := focus + off
	target_pos.y = maxf(0.28,target_pos.y)
	var a := 1.0 if (snap or dt <= 0.0) else (1.0 - exp(-dt * 14.0))
	position = position.lerp(target_pos,a)
	fov = lerpf(fov,clampf(fov_p,22.0,78.0),a)
	var fwd := (focus - position).normalized()
	if fwd.length_squared() < 0.001: fwd = Vector3.FORWARD
	var up_v := Vector3.UP.rotated(fwd,clampf(roll_p,-0.48,0.48))
	look_at(focus,up_v)

func follow_parry_zoom(d, dt:float, u:float):
	# Reference #2 (Astral Chain): Razor-tight dramatic over-shoulder blade-lock close-up!
	var h_pt:Vector3 = d.ground(d.hero) + Vector3.UP * 1.24
	var b_pt:Vector3 = d.ground(d.boss) + Vector3.UP * 1.38
	var mid := h_pt.lerp(b_pt,0.48)
	var fwd := (b_pt - h_pt)
	fwd.y = 0.0
	if fwd.length_squared() < 0.01: fwd = Vector3.FORWARD
	else: fwd = fwd.normalized()
	var side := Vector3(-fwd.z,0.0,fwd.x)
	var sweep := lerpf(-0.14,0.18,smoothstep(0.0,1.0,u))
	var cam_target := mid + (side * 1.68 - fwd * 0.98).rotated(Vector3.UP,sweep) + Vector3.UP * 0.14
	var a := 1.0 - exp(-dt * 18.0) if dt > 0.0 else 1.0
	position = position.lerp(cam_target,a)
	if not calm and not reduced and shake > 0.0:
		position += Vector3(sin(d.ticks * 5.6),cos(d.ticks * 4.2),0.0) * shake * 0.68
	shake = maxf(0.0,shake - dt * 0.85)
	fov = lerpf(fov,37.5,a)
	var roll := lerpf(0.16,0.07,u)
	var up_v := Vector3.UP.rotated((mid - position).normalized(),roll)
	look_at(mid,up_v)

func follow_parry_chain_break(d, dt:float, u:float):
	# Wave-10D: 3-Beat Anime Stance-Break Camera (Hút -> Cắt -> Ngân) on Parry Chain x3!
	if calm or reduced:
		follow(d,dt,false,false)
		return
	var h_pt:Vector3 = d.ground(d.hero) + Vector3.UP * 1.24
	var b_pt:Vector3 = d.ground(d.boss) + Vector3.UP * 1.42
	var mid := h_pt.lerp(b_pt,0.50)
	var fwd := (b_pt - h_pt)
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3.FORWARD
	var side := Vector3(-fwd.z,0.0,fwd.x)
	var a := 1.0 - exp(-dt * 18.0) if dt > 0.0 else 1.0
	var cam_target:Vector3
	var goal_fov := 42.0
	var roll := 0.0
	if u < 0.28:
		# Beat 1 (Hút): Tight low-angle clash framing
		var t1 := smoothstep(0.0,0.28,u)
		cam_target = mid + side * lerpf(2.15,1.95,t1) - fwd * lerpf(1.22,0.96,t1) + Vector3.UP * 0.14
		goal_fov = lerpf(40.0,36.0,t1)
		roll = lerpf(-0.08,-0.12,t1)
	elif u < 0.65:
		# Beat 2 (Cắt): Whip lateral sweep bursting outward on stance shatter
		var t2 := smoothstep(0.28,0.65,u)
		cam_target = mid + side * lerpf(1.95,3.25,t2) - fwd * lerpf(0.96,1.90,t2) + Vector3.UP * lerpf(0.14,0.40,t2)
		goal_fov = lerpf(36.0,56.0,t2)
		roll = lerpf(-0.12,0.09,t2)
	else:
		# Beat 3 (Ngân): Dignified settle holding staggered Boss silhouette
		var t3 := smoothstep(0.65,1.0,u)
		cam_target = mid + side * lerpf(2.95,2.55,t3) - fwd * lerpf(1.62,2.45,t3) + Vector3.UP * lerpf(0.34,0.62,t3)
		goal_fov = lerpf(56.0,48.0,t3)
		roll = lerpf(0.10,0.0,t3)
	position = position.lerp(cam_target,a)
	if shake > 0.0:
		position += Vector3(sin(d.ticks * 6.2),cos(d.ticks * 4.8),0.0) * shake * 0.72
	shake = maxf(0.0,shake - dt * 0.85)
	fov = lerpf(fov,goal_fov,a)
	look_at(mid,Vector3.UP.rotated((mid - position).normalized(),roll))

func follow_ult_cutin(d, dt:float, u:float, hero_id:=0):
	# Wave-4A (Direction J): 8-Hero Bespoke 3-Cut Anime Ultimate Camera Choreography!
	# Cut 1 (0.00..0.38): Tight VRM Facial BlendShape Close-Up + Signature Weapon!
	# Cut 2 (0.38..0.70): Low-Angle Heroic Full-Body against Colossal Moon / Eclipse (Ref #5)!
	# Cut 3 (0.70..1.00): Dynamic Whip-Pan Wide Arc tearing across the Boss!
	var h_pos:Vector3 = d.ground(d.hero)
	var b_pos:Vector3 = d.ground(d.boss)
	var fwd:Vector3 = d.toward()
	if fwd.length_squared() < 0.01: fwd = Vector3.FORWARD
	else: fwd = fwd.normalized()
	var side := Vector3(-fwd.z,0.0,fwd.x)
	var hid:int = clampi(hero_id,0,7)
	var s_sign := 1.0 if (hid % 2 == 0) else -1.0
	var a := 1.0 - exp(-dt * 14.0) if dt > 0.0 else 1.0
	var cam_target:Vector3
	var look_pt:Vector3
	var goal_fov := 38.0
	var roll := 0.0

	if u < 0.38:
		var t1 := smoothstep(0.0,0.38,u)
		match hid:
			1,7:
				# Huyết Kiếm / Ma Hoàng: Razor-sharp diagonal dutch-angle eye close-up!
				cam_target = h_pos + fwd * lerpf(1.42,1.18,t1) + side * lerpf(0.55,-0.28,t1) + Vector3.UP * lerpf(1.42,1.52,t1)
				look_pt = h_pos + Vector3.UP * 1.48
				goal_fov = lerpf(32.0,36.0,t1)
				roll = lerpf(-0.12,0.08,t1) * s_sign
			2,6:
				# Thiên Vũ / Thiên Dực: Ascending angelic spiral framing face & wings!
				cam_target = h_pos + fwd * lerpf(1.65,1.45,t1) + side * lerpf(-0.72,0.65,t1) + Vector3.UP * lerpf(1.25,1.62,t1)
				look_pt = h_pos + Vector3.UP * 1.44
				goal_fov = lerpf(36.0,40.0,t1)
				roll = lerpf(0.06,-0.06,t1)
			4:
				# Băng Nguyệt (Ref #5 Jingliu): Serene front close-up gliding smoothly across icy eyes!
				cam_target = h_pos + fwd * lerpf(1.55,1.32,t1) + side * lerpf(0.32,-0.18,t1) + Vector3.UP * lerpf(1.44,1.50,t1)
				look_pt = h_pos + Vector3.UP * 1.46
				goal_fov = lerpf(34.0,37.0,t1)
				roll = lerpf(-0.04,0.03,t1)
			_:
				# Tinh Vệ / Ảnh Sát / Viêm Vương: Tight Hút close-up before dynamic cut!
				cam_target = h_pos + fwd * lerpf(1.52,1.22,t1) + side * s_sign * lerpf(0.62,-0.28,t1) + Vector3.UP * lerpf(1.38,1.48,t1)
				look_pt = h_pos + Vector3.UP * 1.44
				goal_fov = lerpf(36.0,33.0,t1)
				roll = s_sign * lerpf(-0.09,0.06,t1)
	elif u < 0.70:
		var t2 := smoothstep(0.38,0.70,u)
		match hid:
			4:
				# Ref #5 Jingliu Signature Shot: Symmetrical low-angle hero silhouette centered in front of the Colossal Moon!
				cam_target = h_pos + fwd * lerpf(3.15,3.75,t2) + side * lerpf(-0.18,0.14,t2) + Vector3.UP * lerpf(0.72,0.92,t2)
				look_pt = h_pos + Vector3.UP * 1.42 - fwd * 1.2
				goal_fov = lerpf(44.0,50.0,t2)
				roll = 0.0
			3,7:
				# Ảnh Sát / Ma Hoàng: Aggressive low tilted shot surrounded by shattered glass shards!
				cam_target = h_pos + fwd * lerpf(2.85,3.45,t2) + side * s_sign * lerpf(1.15,-0.85,t2) + Vector3.UP * lerpf(0.68,1.10,t2)
				look_pt = h_pos + Vector3.UP * 1.38 - fwd * 0.9
				goal_fov = lerpf(46.0,54.0,t2)
				roll = s_sign * lerpf(0.11,-0.08,t2)
			5:
				# Viêm Vương: High solar crane pull-back revealing Phoenix flame rings!
				cam_target = h_pos + fwd * lerpf(2.95,3.85,t2) + side * lerpf(-0.95,0.85,t2) + Vector3.UP * lerpf(1.05,1.85,t2)
				look_pt = h_pos + Vector3.UP * 1.45 - fwd * 0.8
				goal_fov = lerpf(45.0,55.0,t2)
				roll = lerpf(-0.07,0.05,t2)
			_:
				# Heroic low-angle 3/4 against Eclipse / Blood Moon / Seraph Halo!
				cam_target = h_pos + fwd * lerpf(2.95,3.55,t2) + side * s_sign * lerpf(0.78,-0.48,t2) + Vector3.UP * lerpf(0.82,1.12,t2)
				look_pt = h_pos + Vector3.UP * 1.38 - fwd * 0.95
				goal_fov = lerpf(43.0,50.0,t2)
				roll = s_sign * lerpf(-0.06,0.05,t2)
	else:
		var t3 := smoothstep(0.70,1.0,u)
		# Beat 2->3 (Cắt -> Ngân): Whip-cut wide arc tearing across Boss, settling smoothly at end!
		var settle := smoothstep(0.78,1.0,u)
		cam_target = h_pos - fwd * lerpf(3.2,5.9,t3) + side * s_sign * lerpf(2.8,1.3,t3) + Vector3.UP * lerpf(1.62,2.28,t3)
		look_pt = h_pos.lerp(b_pos,0.58) + Vector3.UP * 1.28
		goal_fov = lerpf(lerpf(36.0,64.0,smoothstep(0.70,0.82,u)),56.0,settle)
		roll = s_sign * lerpf(0.11,0.0,settle)
	position = position.lerp(cam_target,a)
	if not calm and not reduced and shake > 0.0:
		position += Vector3(sin(d.ticks * 4.5),cos(d.ticks * 3.1),0.0) * shake * 0.5
	shake = maxf(0.0,shake - dt * 0.7)
	fov = lerpf(fov,goal_fov,a)
	look_at(look_pt,Vector3.UP.rotated((look_pt - position).normalized(),roll))

func follow_sword_clash(d, dt:float, mid:Vector3, fwd:Vector3, u:float, power:float):
	# Reference #2 (Astral Chain): Tight dramatic over-shoulder Shonen Sword Clash framing BOTH faces & crossed sparks!
	var side := Vector3(-fwd.z,0.0,fwd.x)
	var orbit_ang := lerpf(-0.28,0.34,u) + (power - 0.5) * 0.28
	var cam_target := mid + (side * 1.98 - fwd * 1.26).rotated(Vector3.UP,orbit_ang) + Vector3.UP * (0.14 + 0.10 * sin(u * PI * 3.0))
	var a := 1.0 - exp(-dt * 16.0) if dt > 0.0 else 1.0
	position = position.lerp(cam_target,a)
	if not calm and not reduced:
		var jitter := 0.042 + 0.055 * absf(power - 0.5)
		position += Vector3(sin(u * 95.0),cos(u * 78.0),0.0) * jitter
	fov = lerpf(fov,40.5 + (power - 0.5) * 6.0,a)
	var roll := 0.14 + (power - 0.5) * 0.14
	look_at(mid + Vector3.UP * 0.08,Vector3.UP.rotated((mid - position).normalized(),roll))

func follow_phase_shift(d, dt:float, boss_pos:Vector3, u:float):
	# Direction-D Boss Phase II Awakening Set-Piece Camera!
	var h_pos:Vector3 = d.ground(d.hero)
	var b_focus := Vector3(boss_pos.x,1.85,boss_pos.z)
	var to_h := h_pos - boss_pos
	to_h.y = 0.0
	var fwd := to_h.normalized() if to_h.length_squared() > 0.01 else Vector3.BACK
	var side := Vector3(-fwd.z,0.0,fwd.x)
	var burst := smoothstep(0.38,0.58,u)
	var dist := lerpf(5.8,3.6,smoothstep(0.0,0.45,u)) + burst * 2.8
	var cam_target := b_focus + fwd * dist + side * lerpf(1.9,-1.4,u) + Vector3.UP * lerpf(-0.35,0.65,burst)
	var a := 1.0 - exp(-dt * 12.0) if dt > 0.0 else 1.0
	position = position.lerp(cam_target,a)
	if not calm and not reduced:
		var sk := (0.04 + 0.14 * burst * (1.0 - u)) + shake * 0.65
		position += Vector3(sin(u * 85.0),cos(u * 68.0),0.0) * sk
	shake = maxf(0.0,shake - dt * 0.75)
	fov = lerpf(fov,lerpf(42.0,68.0,burst),a)
	var roll := lerpf(-0.08,0.07,burst) * (1.0 - smoothstep(0.75,1.0,u))
	look_at(b_focus,Vector3.UP.rotated((b_focus - position).normalized(),roll))

func follow_finisher(d, dt:float, mid:Vector3, fwd:Vector3, u:float):
	# Direction-D 3-Cut Anime Execution Finisher Camera (respects F1/F2 calm & reduced!)
	if calm or reduced:
		follow(d,dt,false,false)
		return
	var side := Vector3(-fwd.z,0.0,fwd.x)
	var a := 1.0 - exp(-dt * 16.0) if dt > 0.0 else 1.0
	var cam_target:Vector3
	var look_pt := mid + Vector3.UP * 1.15
	var goal_fov := 46.0
	var roll := 0.0
	if u < 0.34:
		var t1 := smoothstep(0.0,0.34,u)
		# Cut 1: Low-angle tight front-3/4 charge before the slash!
		cam_target = mid - fwd * lerpf(3.6,2.75,t1) + side * lerpf(1.95,1.42,t1) + Vector3.UP * lerpf(1.12,1.28,t1)
		goal_fov = lerpf(46.0,54.0,t1)
		roll = -0.07
	elif u < 0.68:
		var t2 := smoothstep(0.34,0.68,u)
		# Cut 2: Crisp lateral X-slash cross-through framing BOTH Hero & Boss!
		cam_target = mid + side * lerpf(-4.2,-4.9,t2) + fwd * lerpf(0.35,1.2,t2) + Vector3.UP * lerpf(1.58,1.88,t2)
		look_pt = mid + Vector3.UP * 1.45
		goal_fov = lerpf(54.0,66.0,t2)
		roll = lerpf(0.11,-0.03,t2)
	else:
		var t3 := smoothstep(0.68,1.0,u)
		# Cut 3: Heroic sheathing wide frame behind Hero while Boss erupts behind!
		var h_p:Vector3 = d.ground(d.hero) + Vector3.UP * 1.24
		cam_target = h_p + fwd * lerpf(3.4,4.8,t3) + side * lerpf(1.6,0.9,t3) + Vector3.UP * lerpf(0.65,1.05,t3)
		look_pt = h_p.lerp(d.ground(d.boss) + Vector3.UP * 1.45,0.52)
		goal_fov = lerpf(54.0,62.0,t3)
		roll = 0.02 * (1.0 - t3)
	position = position.lerp(cam_target,a)
	if not calm and not reduced and shake > 0.0:
		position += Vector3(sin(u * 110.0),cos(u * 92.0),0.0) * shake * 0.65
	shake = maxf(0.0,shake - dt * 0.82)
	fov = lerpf(fov,goal_fov,a)
	look_at(look_pt,Vector3.UP.rotated((look_pt - position).normalized(),roll))

func follow_victory_finisher(d, dt:float, boss_pos:Vector3, u:float):
	# Phase 6B-2: 2-Beat Boss Defeat Finisher & Weapon-Specific Victory Pose Showcase Camera!
	var h_pos:Vector3 = d.ground(d.hero)
	var fwd:Vector3 = d.facing
	fwd.y = 0.0
	if fwd.length_squared() < 0.01:
		fwd = (boss_pos - h_pos)
		fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3.FORWARD
	var side := Vector3(-fwd.z,0.0,fwd.x)
	var a := 1.0 - exp(-dt * 9.5) if dt > 0.0 else 1.0
	var cam_target:Vector3
	var look_pt:Vector3
	var goal_fov := 46.0
	var roll := 0.0
	if u < 0.36:
		var t1 := smoothstep(0.0,0.36,u)
		# Beat 1: Dramatic low-angle sweep framing the shattering Boss burst behind the Hero!
		var mid := h_pos.lerp(boss_pos,0.48)
		cam_target = mid - fwd * lerpf(4.8,5.6,t1) + side * lerpf(2.8,2.1,t1) + Vector3.UP * lerpf(1.35,1.65,t1)
		look_pt = mid + Vector3.UP * 1.42
		goal_fov = lerpf(44.0,56.0,t1)
		roll = lerpf(0.065,0.0,t1)
	else:
		var t2 := smoothstep(0.36,1.0,u)
		# Beat 2: Heroic ~118° cinematic sheathe slow-pan orbiting Hero & Boss aftermath (calm/reduced holds steady!)
		var ang := 0.32 if (calm or reduced) else lerpf(-0.95,1.10,t2)
		var orbit_dir := (fwd * cos(ang) + side * sin(ang)).normalized()
		cam_target = h_pos + orbit_dir * (3.55 if (calm or reduced) else lerpf(3.85,3.15,t2)) + Vector3.UP * (1.32 if (calm or reduced) else lerpf(1.48,1.24,t2))
		look_pt = h_pos + Vector3.UP * 1.18
		goal_fov = 42.0 if (calm or reduced) else lerpf(48.0,37.5,t2)
		roll = 0.0 if (calm or reduced) else -0.028 * (1.0 - t2)
	position = position.lerp(cam_target,a)
	if not calm and not reduced and shake > 0.0:
		position += Vector3(sin(u * 95.0),cos(u * 80.0),0.0) * shake * 0.55
	shake = maxf(0.0,shake - dt * 0.85)
	fov = lerpf(fov,goal_fov,a)
	look_at(look_pt,Vector3.UP.rotated((look_pt - position).normalized(),roll))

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
		framing = Vector3.ZERO
		cam_roll = 0.0
		fov_kick = 0.0
		position = Vector3(2.2,2.05,8.75)
		look_at(Vector3(-2.65,1.52,-0.85))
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
		# Wave-11E / 16D: Tight cinematic over-the-shoulder melee framing & flying-boss comfort on wide arenas (classic 12m untouched!)
		if d.radius > 13.5:
			var melee_t := 1.0 - smoothstep(3.2,10.5,gap)
			var b_id := String(d.encounter.id)
			var is_giant := b_id in ["sky_wyvern","dragon","titan","behemoth","arachnid","eldritch","storm"]
			var is_flying_boss := b_id in ["sky_wyvern","eldritch"]
			var giant_pad := lerpf(0.55,1.85,smoothstep(4.5,13.0,gap)) if is_giant else 0.0
			var air_pad := clampf((d.hero.y - 1.2) * 0.45,0.0,1.65)
			length = maxf(3.45,length - lerpf(0.88,1.62,melee_t) + giant_pad + air_pad)
			tilt = maxf(0.115,tilt - lerpf(0.055,0.095,melee_t))
			aim.y += lerpf(0.18,0.06,melee_t) + (0.58 if is_flying_boss else (0.35 if is_giant else 0.0))
			goal = lerpf(56.0,51.5,melee_t) + (3.5 if is_flying_boss else (3.0 if is_giant else 0.0))
	# A local lens move leaves control yaw and aim untouched. Ease back even
	# when the player cancels or an enemy interrupts the windup.
	var shot := Vector3.ZERO
	var target_roll := 0.0
	var close_scale := 1.0-smoothstep(4.0,9.0,gap)
	if snap or reduced or calm or not d.locked:
		framing = Vector3.ZERO
		cam_roll = 0.0
		fov_kick = 0.0
	elif d.outcome=="":
		if d.action=="dash" and d.agile_combat:
			fov_kick = maxf(fov_kick,10.5)
		elif d.radius > 13.5 and d.action in ["light3","heavy","plunge","counter","air2"]:
			var h_u := clampf(float(d.age) / 16.0,0.0,1.0)
			var h_wave := sin(PI * h_u)
			var h_str := 1.15 if d.action in ["heavy","plunge","counter"] else 0.78
			shot = Vector3(0.30 * h_wave * h_str,0.68 * h_wave * h_str,-0.058 * h_wave * h_str) * maxf(0.50,close_scale)
			target_roll = (0.062 if d.action in ["heavy","plunge"] else -0.042) * h_wave * maxf(0.50,close_scale)
			fov_kick = maxf(fov_kick,(11.5 if d.action in ["heavy","plunge","counter"] else 7.2) * h_wave)
		elif d.action=="totality" or d.action in d.WeaponSpec.ARTS:
			var data:Array = d.attack_data(d.action)
			var contact:float = data[0]
			var pull := smoothstep(0,contact,d.age)*(1.0-smoothstep(contact,data[1]-5,d.age))
			var release := smoothstep(contact-2,contact+3,d.age)*(1.0-smoothstep(contact+3,data[1]-6,d.age))
			var twin:bool = d.weapon==d.WeaponSpec.DUAL
			if d.action=="totality":
				if d.hero_id>0:
					var domain_wide := smoothstep(contact-1,contact+9,d.age)*(1.0-smoothstep(contact+14,data[1]-4,d.age))
					var sign_h := 1.0 if d.hero_id%2==1 else -1.0
					shot = Vector3(sign_h*0.92*pull-sign_h*0.35*domain_wide,1.45*pull-1.35*domain_wide,0.18*domain_wide-0.18*pull)*maxf(0.45,close_scale)
					target_roll = (-sign_h*0.045*pull+sign_h*0.055*release)*maxf(0.45,close_scale)
					fov_kick = maxf(fov_kick,14.0*release)
				else:
					shot = Vector3(0.86*pull+0.16*release,1.36*pull-0.31*release,0.14*release-0.16*pull)*close_scale
					target_roll = (-0.028*pull+0.042*release)*close_scale
			elif d.state!="wind":
				if d.action=="comet":
					shot = Vector3(0.48*pull,0.69*pull-0.48*release,-0.09*pull)*close_scale
					target_roll = 0.024*pull*close_scale
				else:
					shot = Vector3((0.75 if twin else 0.59)*pull,0.94*pull-0.48*release,0.11*release-0.13*pull)*close_scale
					target_roll = 0.030*pull*close_scale
		elif d.action=="parry" and d.parry_open:
			var clash_age:int = d.duration-d.left
			if clash_age>=0 and clash_age<d.age and clash_age<14:
				var clash := 1.0-smoothstep(0.0,14.0,float(clash_age))
				var near_clash := 1.0-smoothstep(3.4,7.8,gap)
				shot = Vector3(0.18*clash,0.62*clash,-0.062*clash)*near_clash
				target_roll = 0.042*clash*near_clash
				if d.agile_combat: fov_kick = maxf(fov_kick,12.0*clash)
		elif d.action=="echo":
			var e_data:Array = d.attack_data("echo")
			var e_pull := smoothstep(0.0,float(e_data[0]),float(d.age))*(1.0-smoothstep(float(e_data[0]),float(e_data[1]-4),float(d.age)))
			shot = Vector3(-0.10*e_pull,0.38*e_pull,-0.038*e_pull)*close_scale
			target_roll = -0.026*e_pull*close_scale
		elif d.TechniqueSpec.is_tech_action(d.action) and d.state!="wind":
			var t_data:Array = d.TechniqueSpec.timing_for(d.action)
			var t_c:float = float(t_data[0])
			var t_end:float = float(t_data[1])
			var t_pull := smoothstep(0.0,t_c,float(d.age))*(1.0-smoothstep(t_c+2.0,maxf(t_c+3.0,t_end-2.0),float(d.age)))
			var t_rel := smoothstep(maxf(0.0,t_c-1.0),t_c+5.0,float(d.age))*(1.0-smoothstep(t_c+6.0,maxf(t_c+7.0,t_end-1.0),float(d.age)))
			var sc_tech := maxf(0.62,close_scale)
			if d.action in ["tech_dimslash","tech_blink","tech_pierce","tech_blossom","tech_wind","tech_gatling","tech_strings"]:
				var s_dir := -1.0 if d.action in ["tech_blink","tech_blossom","tech_strings"] else 1.0
				shot = Vector3(s_dir*0.82*t_pull-s_dir*0.26*t_rel,1.42*t_pull-0.62*t_rel,-0.14*t_pull+0.09*t_rel)*sc_tech
				target_roll = s_dir*(0.075*t_pull-0.038*t_rel)*sc_tech
				fov_kick = maxf(fov_kick,12.5*t_rel)
			elif d.action in ["tech_soar","tech_rain","tech_gatelances","tech_constellation","tech_upper","tech_smite","tech_nature"]:
				shot = Vector3(0.58*t_pull,0.96*t_pull-0.88*t_rel,-0.16*t_pull+0.06*t_rel)*sc_tech
				target_roll = 0.045*t_pull*sc_tech
			elif d.action in ["tech_blackhole","tech_meteor","tech_inferno","tech_frost","tech_thunder","tech_chrono","tech_star","tech_water","tech_nova","tech_earth","tech_dual","tech_haki","tech_kingslam"]:
				shot = Vector3(-0.62*t_pull+0.34*t_rel,1.34*t_pull-1.28*t_rel,-0.13*t_pull+0.16*t_rel)*sc_tech
				target_roll = (-0.055*t_pull+0.044*t_rel)*sc_tech
				fov_kick = maxf(fov_kick,15.0*t_rel)
			else:
				shot = Vector3(0.64*t_pull,0.92*t_pull-0.36*t_rel,-0.085*t_pull)*sc_tech
				target_roll = 0.038*t_pull*sc_tech
	if not calm and not reduced and parry_snap_t > 0.0:
		parry_snap_t = maxf(0.0,parry_snap_t - dt)
		var pu := 1.0 - parry_snap_t / maxf(0.01,parry_snap_max)
		var p_env := sin(pu * PI)
		fov_kick = minf(fov_kick,-6.5 * p_env)
		target_roll += 0.11 * parry_snap_side * p_env
	var lens_lerp := 1.0-exp(-dt*23.0)
	framing = framing.lerp(shot,lens_lerp)
	cam_roll = lerpf(cam_roll,target_roll,lens_lerp)
	fov_kick = move_toward(fov_kick,0.0,dt*36.0)
	angle += framing.x
	length -= framing.y
	goal += fov_kick-11.0*framing.y
	tilt += framing.z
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

	# Smart Perimeter Rim-Guard (Pha 48 / Wave-16D): Keep camera cleanly inside perimeter rocks/pillars/trees on wide arenas!
	if d.radius>13.0:
		var cam_xz := Vector2(position.x,position.z)
		var limit_r:float = d.radius+1.35
		if cam_xz.length()>limit_r:
			var excess := cam_xz.length()-limit_r
			var clamped_xz := cam_xz.normalized()*limit_r
			position.x = clamped_xz.x
			position.z = clamped_xz.y
			position.y += minf(2.9,excess*0.48)

	if not calm and not reduced and shake>0:
		position += Vector3(sin(d.ticks*4.0),cos(d.ticks*2.72),0)*shake
	if not calm and not reduced and impact_punch.length_squared() > 0.0001:
		position += impact_punch
		impact_punch = impact_punch.lerp(Vector3.ZERO,clampf(dt * 18.0,0.0,1.0))
	shake = maxf(0,shake-dt*0.65)
	fov = lerpf(fov,clampf(goal,48.0,82.0),alpha)
	var target_pt:Vector3 = aim+Vector3.RIGHT.rotated(Vector3.UP,angle)*0.49
	var up_vec := Vector3.UP
	if absf(cam_roll)>0.0001:
		up_vec = Vector3.UP.rotated((target_pt-position).normalized(),cam_roll)
	look_at(target_pt,up_vec)
