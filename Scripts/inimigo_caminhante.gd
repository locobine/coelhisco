extends Node2D
class_name Walker

const EXPLOSAO_TINTA = preload("res://Scenes/explosao_tinta.tscn")

@export var velocidade: float = 150.0

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player") as CharacterBody2D
@onready var raycast_chao: RayCast2D = $RayCastChao     # RayCast central para colar no chão
@onready var raycast_frente: RayCast2D = $RayCastFrente # RayCast posicionado mais à frente para ver o abismo
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animationPlayer: AnimationPlayer = $AnimationPlayer

@export var offset_padding_pes: float = 5.0
@export var velocidade_rotacao_sprite: float = 15.0
@export var gravidade_morte: float = 1400.0
@export var impulso_pulo_morte: float = -100.0 # Pulinho antes de despencar

var direcao: float = 1.0 # 1 para a direita, -1 para a esquerda
var vivo := true
var velocidade_y: float = 0.0
var velocidade_x: float = 0.0
var timer_inversao: float = 0.0
const COOLDOWN_INVERSAO: float = 0.15 # Impede que ele trave vibrando na quina

func _ready() -> void:
	# Garante que os RayCasts detetam colisões logo no início
	raycast_chao.enabled = true
	raycast_frente.enabled = true

func _physics_process(delta: float) -> void:
	if vivo:
		if timer_inversao > 0.0:
			timer_inversao -= delta
			
		_mover(delta)
		
		# Força os RayCasts a lerem a posição exata após o movimento deste frame
		raycast_chao.force_raycast_update()
		raycast_frente.force_raycast_update()
		
		_atualizar_posicao_no_chao()
		_atualizar_rotacao_sprite(delta)
		_verificar_abismo()
	else:
		velocidade_y += gravidade_morte * delta
		position.y += velocidade_y * delta
		position.x += velocidade_x * delta

	# Limpeza de segurança caso o player passe voando muito alto por cima do inimigo
	var camera := get_viewport().get_camera_2d()
	if camera and global_position.x < camera.get_screen_center_position().x - 2000.0:
		if is_instance_valid(player):
			player.zeraCombo()
		queue_free()

func _atualizar_rotacao_sprite(delta: float) -> void:
	var angulo_alvo: float = 0.0
	
	if raycast_chao.is_colliding():
		var normal_chao: Vector2 = raycast_chao.get_collision_normal()
		angulo_alvo = normal_chao.angle() + PI / 2.0
		angulo_alvo = clamp(angulo_alvo, -PI / 4.0, PI / 4.0)
	
	sprite.rotation = lerp_angle(sprite.rotation, angulo_alvo, velocidade_rotacao_sprite * delta)

func _mover(delta: float) -> void:
	# Move o inimigo no eixo X baseado na direção e velocidade
	position.x += direcao * velocidade * delta

func _verificar_abismo() -> void:
	# Só permite inverter se o cooldown já passou
	if not raycast_frente.is_colliding() and timer_inversao <= 0.0:
		_inverter_direcao()


func _inverter_direcao() -> void:
	timer_inversao = COOLDOWN_INVERSAO
	direcao *= -1.0
	
	sprite.flip_h = (direcao == -1.0)
	raycast_frente.position.x *= -1.0
	
	# Dá um micro-empurrão na nova direção para tirar ele de cima da quina
	position.x += direcao * 2.0
	raycast_frente.force_raycast_update()

func _atualizar_posicao_no_chao() -> void:
	# Usa o RayCast central para colar o inimigo verticalmente ao chão
	if raycast_chao.is_colliding():
		var ponto_colisao = raycast_chao.get_collision_point()
		
		# 1. Obtém a animação atual e o frame atual que está a passar
		var anim_atual = sprite.animation
		var frame_atual = sprite.frame
		
		# 2. Pega na textura desse frame específico
		var textura = sprite.get_sprite_frames().get_frame_texture(anim_atual, frame_atual)
		
		if textura:
			# 3. Calcula metade da altura da sprite (considerando também a escala do nó se a alteraste)
			var metade_da_altura = (textura.get_size().y * sprite.scale.y) / 2.0
			
			# 4. Ajusta a posição global: o centro do inimigo fica "metade da altura" ACIMA do chão
			global_position.y = ponto_colisao.y - metade_da_altura + offset_padding_pes
		else:
			# Caso falhe por algum motivo na leitura da textura, usa um valor padrão aproximado
			global_position.y = ponto_colisao.y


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

func morrer() -> void:
	if !vivo:
		return
		
	vivo = false
	animationPlayer.play("die")
	
	# Dá o impulso para cima e um empurrãozinho para a direita (impacto do dash)
	velocidade_y = impulso_pulo_morte
	velocidade_x = 2300.0 + randf_range(-200.0, 200.0)
	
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
