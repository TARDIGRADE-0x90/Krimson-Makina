extends Camera2D
class_name MainCamera

"""
do later;
remove any "offset" when camera is not focused; apply it when camera is focused
"""

const DEFAULT_ZOOM := Vector2(0.3, 0.3)
const FOCUS_ZOOM := Vector2(0.25, 0.25)
const ZOOM_LERP: float = 0.12

const TILT_LERP: float = 0.025
const TILT_TIME: float = 0.25
const TILT_DAMP: float = 0.2

const PUSH_TIME: float = 0.2
const PUSH_DAMP: float = 1.2

var current_target := Vector2(0, 0)
var target_zoom := DEFAULT_ZOOM

func _ready():
	Global.active_camera = self
	zoom = target_zoom

func _physics_process(delta) -> void:
	smooth_to_target(current_target)
	smooth_to_zoom(target_zoom)

func _process(delta) -> void:
	pass

func snap_to_target(target: Vector2) -> void:
	global_position = target

func smooth_to_target(target: Vector2 = Global.player_position) -> void:
	global_position.x = lerpf(global_position.x, target.x, PUSH_TIME)
	global_position.y = lerpf(global_position.y, target.y, PUSH_TIME)

func smooth_to_zoom(new_zoom := DEFAULT_ZOOM) -> void:
	zoom.x = lerpf(zoom.x, new_zoom.x, ZOOM_LERP)
	zoom.y = lerpf(zoom.y, new_zoom.y, ZOOM_LERP)

func tilt_to_angle(target_angle: float) -> void:
	rotation = lerpf(rotation, target_angle, TILT_LERP)

func set_current_target(target: Vector2) -> void:
	current_target = target

func set_current_zoom(new_zoom: Vector2) -> void:
	target_zoom = new_zoom
