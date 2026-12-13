extends Node

var best_pontuacao : float = 0
var vidas_restantes : int = 3

const vidas_maximas : int = 3

var score1 : float = 0
var score2 : float = 0
var score3 : float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func atualizar_pontuacao(pontuacao : int) -> void:
	match vidas_restantes:
		3:
			score1 = pontuacao
		2:
			score2 = pontuacao
		1:
			score3 = pontuacao

func soma_score_final() -> float:
	var result = score1 + score2 + score3
	if result > best_pontuacao:
		best_pontuacao = result
	return result

func zerar_scores() -> void:
	score1 = 0
	score2 = 0
	score3 = 0

func jogador_faleceu() -> void:
	#vidas_restantes -= 1
	trocar_pra_runover()

func trocar_pra_gameover() -> void:
	get_tree().change_scene_to_file("res://Scenes/gameover.tscn")

func trocar_pra_runover() -> void:
	await get_tree().create_timer(1.5).timeout
	vidas_restantes -= 1
	get_tree().change_scene_to_file("res://Scenes/menu_intermed.tscn")

func trocar_pra_menuIni() -> void:
	reseta_vidas()
	zerar_scores()
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")

func trocar_pra_gameplay() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func reseta_vidas() -> void:
	vidas_restantes = vidas_maximas
	
