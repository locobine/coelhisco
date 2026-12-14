extends Node2D
class_name Fox

const EXPLOSAO_TINTA = preload("res://Scenes/explosao_tinta.tscn")

# 🌟 Configurações do movimento flutuante (Podes ajustar no Inspetor)
@export var amplitude : float = 50.0
@export var velocidade_flutuar : float = 3.0

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player") as CharacterBody2D
@onready var animationPlayer: AnimationPlayer = $AnimationPlayer

@export var gravidade_morte: float = 1500.0
@export var impulso_pulo_morte: float = -100.0 # Impulso base ao acertar no meio
@export var multiplicador_impacto_y: float = 8.0 # Força extra baseada na diferença de altura
@export var impulso_max_cima: float = -650.0 # Limite máximo para cima (valor negativo)
@export var impulso_max_baixo: float = 500.0 # Limite máximo para baixo (valor positivo)

# Variáveis internas para controlo do movimento
var posicao_y_inicial : float
var tempo_decorrido : float = 0.0
var vivo := true
var velocidade_y: float = 0.0
var velocidade_x: float = 0.0

func _ready() -> void:
	posicao_y_inicial = global_position.y

func _process(delta: float) -> void:
	if vivo:
		tempo_decorrido += delta * velocidade_flutuar
		global_position.y = posicao_y_inicial + (sin(tempo_decorrido) * amplitude)
	else:
		# Física manual de queda após morrer
		velocidade_y += gravidade_morte * delta
		position.y += velocidade_y * delta
		position.x += velocidade_x * delta
	# Limpeza de segurança caso o player passe voando muito alto por cima do inimigo
	var camera := get_viewport().get_camera_2d()
	if camera and global_position.x < camera.get_screen_center_position().x - 2000.0:
		if is_instance_valid(player):
			player.zeraCombo()
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	# Se já morreu e saiu da tela por qualquer lado (direita, cima ou baixo), pode apagar direto
	if not vivo:
		var efeito = EXPLOSAO_TINTA.instantiate()
		efeito.global_position = global_position
		# Adiciona na cena principal (fase) para não sumir junto com o inimigo
		get_tree().current_scene.add_child(efeito)
		GameManager.tremer_camera(12.0, 8.0)
		AudioManager.play_sfx_enemyDie()
		queue_free()
		return
		
	var camera := get_viewport().get_camera_2d()
	if camera:
		# Só apaga o inimigo vivo se ele saiu pela esquerda (ficou para trás do centro da câmera)
		if global_position.x > camera.get_screen_center_position().x:
			return
			
	if is_instance_valid(player):
		player.zeraCombo()
		
	queue_free()


func _on_area_matavel_body_entered(body: Node2D) -> void:
	if !vivo:
		return
	
	if body.has_method("getIsDashing") and !body.getIsDashing():
		if body.has_method("morrer"):
			body.morrer()

func morrer(player_y: float = global_position.y) -> void:
	if !vivo:
		return
		
	vivo = false
	animationPlayer.play("die")
	
	# Calcula a diferença de altura:
	# - Player abaixo da Fox (player_y > global_position.y) -> diferenca_y negativa -> joga PRA CIMA
	# - Player acima da Fox (player_y < global_position.y) -> diferenca_y positiva -> joga PRA BAIXO
	var diferenca_y: float = global_position.y - player_y
	var impulso_final: float = impulso_pulo_morte + (diferenca_y * multiplicador_impacto_y)
	
	velocidade_y = clamp(impulso_final, impulso_max_cima, impulso_max_baixo)
	velocidade_x = 2700.0 + randf_range(-200.0, 200.0)
	
	# Desativa as áreas de colisão para não interferir em mais nada
	$area_morrivel.set_deferred("monitoring", false)
	$area_matavel.set_deferred("monitoring", false)

func _on_area_morrivel_area_entered(area: Area2D) -> void:
	if !vivo:
		return
		
	if area.is_in_group("HitboxDash"):
		if player.has_method("getIsDashing") and player.getIsDashing():
			if player.has_method("addPontosEnemyKilled"):
				GameManager.mostrar_pontos(global_position, player.addPontosEnemyKilled(), Color.ORANGE_RED)
				GameManager.aplicar_hitstop(0.05, 0.1)
				GameManager.tremer_camera(12.0, 8.0)
				AudioManager.play_sfx_enemyHit()
			morrer()
