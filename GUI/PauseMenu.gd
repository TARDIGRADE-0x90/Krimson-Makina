extends CanvasLayer;

@export var Display: Control;

func _ready() -> void:
	Display.visible = false;

func _input(event: InputEvent) -> void:
	if (event.is_action_pressed("pause")):
		_toggle_pause()

func _toggle_pause() -> void:
	if (Global.current_game_state == Global.GAME_STATES.GAME_LOOP):
		get_tree().paused = !get_tree().paused
		Display.visible = get_tree().paused
