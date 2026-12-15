extends Control

func _ready() -> void:
	AudioManager.play_bgm_menu()

func _input(event: InputEvent) -> void:
	var apertou_tecla = event is InputEventKey and event.pressed and not event.is_echo()
	var apertou_mouse = event is InputEventMouseButton and event.pressed
	var apertou_controle = event is InputEventJoypadButton and event.pressed

	if apertou_tecla and event.keycode == KEY_ESCAPE:
		get_tree().quit()
	elif apertou_tecla and event.keycode == KEY_M:
		AudioManager.toggleMute()
	elif apertou_tecla and event.keycode == KEY_C:
		GameManager.trocar_pra_creditos()
	elif apertou_tecla or apertou_mouse or apertou_controle:
		AudioManager.play_sfx_select()
		GameManager.trocar_pra_gameplay()
