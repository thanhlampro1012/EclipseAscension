extends "res://art_source/m06_anime.gd"
const Fit = preload("res://game/art/star_pose.gd")

func exhibit(phase:int,dual:bool):
	super.exhibit(phase,dual)
	Fit.lengthen(bones,foe,dual)

func follow(actor):
	super.follow(actor)
	Fit.lengthen(bones,foe,actor.dual)
