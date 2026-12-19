extends "res://tests/mvp_reference.gd"
# Same simulation tape as M06.1. Movie output can use 15 FPS to inspect each tick.
var log_file:FileAccess
var lowest := INF
var worst_grip := 0.0

func point(actor,joint:String,offset:Vector3) -> Vector3:
	var pose:Transform3D = actor.pair.bones.get_bone_global_pose(actor.star.indices[joint])
	return actor.to_global(pose*offset)

func advance(t:int) -> Array:
	var input := super.advance(t)
	if not log_file:
		log_file = FileAccess.open(folder+"motion.csv",FileAccess.WRITE)
		log_file.store_line("tick,action,move,left_toe,left_heel,right_toe,right_heel,tip,boss_tip,grip_error")
	var row := [t,arena.duel.action,arena.duel.move]
	for foot in ["foot_L","foot_R"]:
		for z in [-0.2,0.068]:
			var sole := point(arena.hero,foot,Vector3(0,-0.076,z))
			lowest = minf(lowest,sole.y)
			row.append(sole)
	var gap := 0.0
	for actor in [arena.hero,arena.knight]:
		var edge := Vector3.UP*(1.92 if actor.enemy else 1.56)
		var tip := point(actor,"grip_R",edge)
		gap = maxf(gap,tip.distance_to(actor.sword.to_global(edge)))
		row.append(tip)
	row.append(gap)
	worst_grip = maxf(worst_grip,gap)
	log_file.store_csv_line(PackedStringArray(row))
	if t==limit:
		log_file.close()
		print("SOLES min_y=",lowest," TIP max_error=",worst_grip)
		verify(worst_grip<0.0001,"live tip follows attack socket")
		verify(lowest>=-0.001,"sole above floor")
	return input
