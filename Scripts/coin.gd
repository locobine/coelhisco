extends Area2D
class_name Moeda

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player") as CharacterBody2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# Variaveis pra fazer a moeda ficar dando hover
@export var amplitude : float = 30.0  # 20 pixels para cima e 20 para baixo = 40 pixels no total
@export var velocidade_flutuar : float = 3.0 # Velocidade da oscilação
var posicao_y_inicial : float
var tempo_decorrido : float = 0.0

const cooldownShinyMax = 2.0
var cooldownShiny := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cooldownShiny = cooldownShinyMax
	posicao_y_inicial = global_position.y
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if cooldownShiny > 0:
		cooldownShiny -= delta
	else:
		sprite.play("Shiny")
	
	tempo_decorrido += delta * velocidade_flutuar
	
	# 🌟 2. Atualiza a posição Y suavemente usando a função Seno
	global_position.y = posicao_y_inicial + (sin(tempo_decorrido) * amplitude)
	

func _on_body_entered(body: Node2D) -> void:
	# Uma boa prática: verificar se o corpo realmente tem a função para evitar erros de crash
	if body.has_method("addPontosCoinCollected"):
		GameManager.mostrar_pontos(global_position, body.addPontosCoinCollected(), Color.YELLOW)
		AudioManager.play_sfx_pegarCoin()
	queue_free()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if player and player.has_method("zeraComboCoin"):
		player.zeraComboCoin()
	queue_free()


func _on_animated_sprite_2d_animation_finished() -> void:
	sprite.play("Idle")
	cooldownShiny = cooldownShinyMax
