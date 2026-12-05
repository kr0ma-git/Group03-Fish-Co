extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/MainMenu.tscn"

@onready var message_label: Label = $CenterContainer/MessageLabel

var _finished: bool = false
var _tween: Tween = null

func _ready() -> void:
	if not message_label:
		_go_to_main_menu()
		return

	message_label.modulate.a = 0.0
	_play_intro_sequence()

func _play_intro_sequence() -> void:
	_tween = create_tween()

	# 1. "3G1K Team presents..."
	_tween.tween_callback(func():
		message_label.text = "3G1K Team presents..."
		message_label.add_theme_font_size_override("font_size", 46)
		message_label.add_theme_color_override("font_color", Color(0.352941, 0.85098, 0.941176, 1.0)))
	_tween.tween_property(message_label, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(1.6)
	_tween.tween_property(message_label, "modulate:a", 0.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	_tween.tween_interval(0.35)

	# 2. "A very fishy game project for Game Development and still be in development..."
	_tween.tween_callback(func():
		message_label.text = "A very fishy game project for Game Development\nand still be in development..."
		message_label.add_theme_font_size_override("font_size", 34)
		message_label.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0, 1.0)))
	_tween.tween_property(message_label, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(2.2)
	_tween.tween_property(message_label, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	_tween.tween_interval(0.25)
	_tween.tween_callback(_go_to_main_menu)

func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if kc in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER]:
			_go_to_main_menu()
	elif event is InputEventMouseButton and event.pressed:
		_go_to_main_menu()

func _go_to_main_menu() -> void:
	if _finished:
		return
	_finished = true
	if _tween:
		_tween.kill()
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
	if has_node("/root/FadeTransition"):
		get_node("/root/FadeTransition").fade_in_from_black(0.6)
