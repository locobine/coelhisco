extends Node2D
class_name Bee

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player") as CharacterBody2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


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
