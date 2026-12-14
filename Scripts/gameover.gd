extends Control

@onready var label_mensagem = $CanvasLayer/Message
@onready var label_best = $CanvasLayer/Best
@onready var coelhisco_idle: AnimatedSprite2D = $CanvasLayer/CoelhiscoIdle
@onready var animation_player: AnimationPlayer = $CanvasLayer/AnimationPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label_mensagem.text = "FIM DE JOGO\n" + str(GameManager.soma_score_final()) + "\nPRESSIONE QUALQUER TECLA"
	label_best.text = "RECORDE:\n" + str(GameManager.best_pontuacao)
	AudioManager.play_bgm_defeat()
	animation_player.play("animacao_menu_idle")


func _input(event: InputEvent) -> void:
	var apertou_tecla = event is InputEventKey and event.pressed and not event.is_echo()
	var apertou_mouse = event is InputEventMouseButton and event.pressed
	var apertou_controle = event is InputEventJoypadButton and event.pressed

	if apertou_tecla or apertou_mouse or apertou_controle:
		GameManager.trocar_pra_menuIni()

func _on_coelhisco_idle_animation_finished() -> void:
	if coelhisco_idle.animation == "default":
		coelhisco_idle.play("Idle")
	#pass

func corre() -> void:
	coelhisco_idle.play("Running")
	

func pula() -> void:
	coelhisco_idle.play("Jumping")
	

func desliza() -> void:
	coelhisco_idle.play("Sliding")
	

func dasha() -> void:
	coelhisco_idle.play("Dashing")
	

func cai() -> void:
	coelhisco_idle.play("Falling")
	

func idla() -> void:
	coelhisco_idle.play("default")
	
