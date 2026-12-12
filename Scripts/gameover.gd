extends Control

@onready var label_mensagem = $CanvasLayer/Message
@onready var label_best = $CanvasLayer/Best

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label_mensagem.text = "GAME OVER\n" + str(GameManager.soma_score_final()) + "\nENTER TO EXIT"
	label_best.text = "BEST:\n" + str(GameManager.best_pontuacao)


func _input(event: InputEvent) -> void:
	var apertou_tecla = event is InputEventKey and event.pressed and not event.is_echo()
	var apertou_mouse = event is InputEventMouseButton and event.pressed
	var apertou_controle = event is InputEventJoypadButton and event.pressed

	if apertou_tecla or apertou_mouse or apertou_controle:
		GameManager.trocar_pra_menuIni()
