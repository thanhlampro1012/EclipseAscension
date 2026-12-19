extends SceneTree
const Duel = preload("res://game/core/duel.gd")
const Orbit = preload("res://game/art/orbit.gd")
func _initialize():
	call_deferred("run")

func run():
	var faults := 0
	var cases := 0
	var cam := Orbit.new()
	root.add_child(cam)
	for spec in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
		for weapon in 2:
			for press in ["light","heavy"]:
				for side in [-1,1]:
					for angle in 12:
						var d := Duel.new(2088,spec)
						if not d.equip([weapon,1,2,7,10]): faults += 1
						var outside := Vector3.RIGHT.rotated(Vector3.UP,angle*TAU/12.0)
						d.hero = outside*11.99
						d.boss = outside*11.99+outside.rotated(Vector3.UP,PI*0.63)*2.1
						d.energy = 100
						for i in 20: d.step(Vector3.ZERO,"parry" if i==0 else "",true)
						var axis := d.toward().rotated(Vector3.UP,side*PI/2)
						var id:String = {"knight":"lance","dragon":"breath","empress":"prism"}[spec.id]
						d.telegraph(id)
						if d.state!="wind": faults += 1
						cam.follow(d,1.0/60.0,false,true)
						for i in 21:
							d.step(axis,press if i==0 else "",i==0)
							cam.follow(d,1.0/60.0,false)
							if d.hero.length()>12.00001 or d.hero.distance_to(d.boss)<1.0799: faults += 1
							if d.state=="wind" and cam.framing!=Vector3.ZERO: faults += 1
							if d.energy!=(80 if press=="light" else 55): faults += 1
							if d.skills.active!=[1,2] or d.skills.passive!=[7,10]: faults += 1
						cases += 1
	cam.free()
	print("ARTS_EDGE cases=",cases," faults=",faults)
	quit(1 if faults else 0)
