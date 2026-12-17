extends Resource

# One contact on the last tick of the warning. The aim locks on the first tick.
@export var id := ""
@export var title := ""
@export_enum("line","seal","circle","cone") var kind := ""
@export var contact_tick := 0
@export var recover := 0
@export var clip_ticks := 0
@export var power := 0
@export var width := 0.0
@export var step := 0.0
@export var reach := 0.0
@export var travel_ticks := 1
@export var follow_up := ""
@export var animation := ""
@export var warning_cue := ""

func warning_ticks(assist:bool) -> int:
	# Assist delays the start of the motion, not the marker inside the clip.
	return contact_tick+(12 if assist else 0)

func contact_cue() -> String:
	return "strike" if kind=="line" else "quake"

func validation_error() -> String:
	if id.strip_edges()=="" or title.strip_edges()=="": return "missing ID or title"
	if warning_cue!="warn" or animation.strip_edges()=="": return "missing warning or animation"
	if contact_tick<1 or contact_tick>clip_ticks: return "contact outside clip"
	if travel_ticks<1 or travel_ticks>contact_tick: return "travel outside warning"
	if recover<1 or power<1: return "invalid recovery or damage"
	if not is_finite(width) or width<=0: return "invalid radius"
	if not is_finite(step) or not is_finite(reach) or step<0: return "invalid sweep"
	if kind=="line":
		if reach<=0: return "empty line"
	elif kind=="cone":
		# Width is the half-chord at the outer arc, in metres.
		if reach<=width or step!=0 or travel_ticks!=1: return "invalid cone"
	elif kind not in ["seal","circle"] or step!=0 or reach!=0 or travel_ticks!=1:
		return "invalid disc"
	return ""
