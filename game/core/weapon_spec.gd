extends RefCounted

enum { SINGLE, DUAL }
const NAMES = ["Kiếm Đơn","Song Nhận"]
# Contact, total ticks, reach, health damage, posture damage.
const SWORD = {
	"light1":[5,17,2.12,2,2], "light2":[6,19,2.23,3,2],
	"light3":[9,28,2.7,5,4], "heavy":[17,39,2.8,7,6],
	"air1":[4,14,2.42,3,2], "air2":[5,15,2.52,4,3],
	"plunge":[8,28,3.05,8,6], "counter":[3,20,3.65,7,6],
	"echo":[6,28,0,0,0], "totality":[18,52,30.0,64,64]
}
# Plunge, counter, echoes and totality keep their shared timings.
const BLADES = {
	"light1":[4,13,1.87,2,1], "light2":[4,14,1.96,2,2],
	"light3":[7,22,2.26,4,3], "heavy":[14,33,2.41,6,5],
	"air1":[3,11,2.12,3,2], "air2":[5,12,2.26,4,3]
}
const CROSS_STEP := 0.25

static func flank(forward:Vector3,axis:Vector3,default_right:=false) -> Vector3:
	var side := Vector3(-forward.z,0,forward.x)
	var steer := side.dot(axis)
	if absf(steer)<=0.2: return side if default_right else Vector3.ZERO
	return side if steer>0 else -side
