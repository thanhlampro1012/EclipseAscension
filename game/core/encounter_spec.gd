extends Resource

# Shared definition only. Each duel owns a fresh selector and hazard state.
@export var id := ""
@export var title := ""
@export var arena := ""
@export var shift := ""
@export var selector:Script
@export var arena_radius := 12.0
@export var map_theme := 0
@export var hazard_kind := ""
@export var max_hp := 1150

func validation_error() -> String:
	if id.strip_edges()=="" or title.strip_edges()=="" or arena.strip_edges()=="" or shift.strip_edges()=="":
		return "missing encounter metadata"
	if not selector or selector.get_base_script()!=preload("res://game/core/selector.gd"):
		return "missing move selector"
	if selector.ID!=id: return "selector does not match encounter"
	return selector.catalog_error
