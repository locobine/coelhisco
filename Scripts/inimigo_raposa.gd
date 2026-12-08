extends Node2D
class_name Fox

# 🌟 Configurações do movimento flutuante (Podes ajustar no Inspetor)
@export var amplitude : float = 50.0  # 20 pixels para cima e 20 para baixo = 40 pixels no total
@export var velocidade_flutuar : float = 3.0 # Velocidade da oscilação

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player") as CharacterBody2D

# Variáveis internas para controlo do movimento
var posicao_y_inicial : float
var tempo_decorrido : float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# 🌟 Guarda a posição Y original onde o inimigo foi colocado no cenário
	posicao_y_inicial = global_position.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# 🌟 1. Acumula o tempo decorrido multiplicado pela velocidade
	tempo_decorrido += delta * velocidade_flutuar
	
	# 🌟 2. Atualiza a posição Y suavemente usando a função Seno
	global_position.y = posicao_y_inicial + (sin(tempo_decorrido) * amplitude)


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	player.zeraCombo()
	queue_free()


func _on_area_matavel_body_entered(body: Node2D) -> void:
	# Uma boa prática: verificar se o corpo realmente tem a função para evitar erros de crash
	if body.has_method("getIsDashing") and body.getIsDashing():
		if body.has_method("addPontosEnemyKilled"):
			body.addPontosEnemyKilled()
		queue_free()
	elif body.has_method("morrer"):
		body.morrer()


func _on_area_morrivel_body_entered(body: Node2D) -> void:
	if body.has_method("getIsDashing") and body.getIsDashing():
		if body.has_method("addPontosEnemyKilled"):
			body.addPontosEnemyKilled()
		queue_free()
