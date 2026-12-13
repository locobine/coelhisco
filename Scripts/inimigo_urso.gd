extends Node2D
class_name Bear

const EXPLOSAO_TINTA = preload("res://Scenes/explosao_tinta.tscn")

@onready var raycast: RayCast2D = $RayCast2D
@onready var sprite := $Sprite2D
@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player") as CharacterBody2D
@onready var animationPlayer: AnimationPlayer = $AnimationPlayer

@export var offset_padding_pes: float = 5.0
@export var gravidade_morte: float = 1500.0
@export var impulso_pulo_morte: float = -100.0 # Pulinho antes de despencar

var setChao := false
var vivo := true
var velocidade_y: float = 0.0
var velocidade_x: float = 0.0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if vivo:
		if !setChao:
			setChao = true
			raycast.force_raycast_update()
			if raycast.is_colliding():
				var ponto_colisao_y = raycast.get_collision_point().y
				var metade_altura = (sprite.texture.get_height() * sprite.scale.y) / 2.0
				global_position.y = ponto_colisao_y - metade_altura + offset_padding_pes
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
		#efeito.global_position.y -= 50.0
		efeito.configurar_tamanho(1.5)
		# Adiciona na cena principal (fase) para não sumir junto com o inimigo
		get_tree().current_scene.add_child(efeito)
		GameManager.tremer_camera(20.0, 8.0)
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


func _on_area_morrivel_body_entered(body: Node2D) -> void:
	if !vivo:
		return
	
	if body.has_method("getIsDashing") and body.getIsDashing():
		if body.has_method("addPontosEnemyKilled"):
			body.addPontosEnemyKilled()
			GameManager.aplicar_hitstop(0.05, 0.1)
			GameManager.tremer_camera(12.0, 8.0)
		morrer()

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
	velocidade_x = 400.0 + randf_range(-50.0, 100.0)
	
	# Desativa as áreas de colisão para não interferir em mais nada
	$area_morrivel.set_deferred("monitoring", false)
	$area_matavel.set_deferred("monitoring", false)


func _on_area_morrivel_area_entered(area: Area2D) -> void:
	if area.is_in_group("HitboxDash"):
		if player.has_method("getIsDashing") and player.getIsDashing():
			if player.has_method("addPontosEnemyKilled"):
				player.addPontosEnemyKilled()
				GameManager.aplicar_hitstop(0.05, 0.1)
				GameManager.tremer_camera(12.0, 8.0)
			morrer()
