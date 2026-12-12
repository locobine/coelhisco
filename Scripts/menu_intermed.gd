extends Control

@onready var label1 = $PanelContainer/MarginContainer/VBoxContainer/Label
@onready var label2 = $PanelContainer/MarginContainer/VBoxContainer/Label2
@onready var label3 = $PanelContainer/MarginContainer/VBoxContainer/Label3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label1.text = str(GameManager.score1)
	label2.text = str(GameManager.score2)
	if GameManager.score2 <= 0:
		label2.text = " "
	label3.text = str(GameManager.score3)
	if GameManager.score3 <= 0:
		label3.text = " "


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _input(event: InputEvent) -> void:
	var apertou_tecla = event is InputEventKey and event.pressed and not event.is_echo()
	var apertou_mouse = event is InputEventMouseButton and event.pressed
	var apertou_controle = event is InputEventJoypadButton and event.pressed

	if apertou_tecla or apertou_mouse or apertou_controle:
		if GameManager.vidas_restantes > 0:
			GameManager.trocar_pra_gameplay()
		else:
			GameManager.trocar_pra_gameover()
