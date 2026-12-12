extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event: InputEvent) -> void:
	var apertou_tecla = event is InputEventKey and event.pressed and not event.is_echo()
	var apertou_mouse = event is InputEventMouseButton and event.pressed
	var apertou_controle = event is InputEventJoypadButton and event.pressed

	if apertou_tecla or apertou_mouse or apertou_controle:
		GameManager.trocar_pra_gameplay()
