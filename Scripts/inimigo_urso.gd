extends Node2D
class_name Bear

@onready var raycast: RayCast2D = $RayCast2D
@onready var sprite := $Sprite2D
@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player") as CharacterBody2D

@export var offset_padding_pes: float = 5.0

@onready var setChao = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Força o raycast a checar a colisão imediatamente no spawn
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if !setChao:
		setChao = true
		raycast.force_raycast_update()
		if raycast.is_colliding():
			var ponto_colisao_y = raycast.get_collision_point().y
			var metade_altura = 0.0
			metade_altura = (sprite.texture.get_height() * sprite.scale.y) / 2.0
			# Cola a posição Y do urso exatamente onde o raycast bateu (menos o offset se houver)
			global_position.y = ponto_colisao_y - metade_altura + offset_padding_pes


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	player.zeraCombo()
	queue_free()


func _on_area_morrivel_body_entered(body: Node2D) -> void:
	if body.has_method("getIsDashing") and body.getIsDashing():
		if body.has_method("addPontosEnemyKilled"):
			body.addPontosEnemyKilled()
		queue_free()


func _on_area_matavel_body_entered(body: Node2D) -> void:
		# Uma boa prática: verificar se o corpo realmente tem a função para evitar erros de crash
	if body.has_method("getIsDashing") and body.getIsDashing():
		if body.has_method("addPontosEnemyKilled"):
			body.addPontosEnemyKilled()
		queue_free()
	elif body.has_method("morrer"):
		body.morrer()
