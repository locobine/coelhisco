extends Node2D

enum types {URSO, ABELHA, RAPOSA, CAMINHANTE, MOEDA}
@export var enemy_type: types
@onready var enemy

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !enemy_type == types.MOEDA:
		if randf() < 0.3:
			var spawn_target = get_tree().current_scene
			match enemy_type:
				types.URSO:
					enemy = preload("res://Scenes/inimigo_urso.tscn")
					var e = enemy.instantiate() as Bear
					e.position = global_position
					spawn_target.call_deferred("add_child", e)
				types.ABELHA:
					enemy = preload("res://Scenes/inimigo_abelha.tscn")
					var e = enemy.instantiate() as Bee
					e.position = global_position
					spawn_target.call_deferred("add_child", e)
				types.RAPOSA:
					enemy = preload("res://Scenes/inimigo_raposa.tscn")
					var e = enemy.instantiate() as Fox
					e.position = global_position
					spawn_target.call_deferred("add_child", e)
				types.CAMINHANTE:
					enemy = preload("res://Scenes/inimigo_caminhante.tscn")
					var e = enemy.instantiate() as Walker
					e.position = global_position
					spawn_target.call_deferred("add_child", e)
	else:
		if randf() < 0.5:
			var spawn_target = get_tree().current_scene
			enemy = preload("res://Scenes/coin.tscn")
			var e = enemy.instantiate() as Moeda
			e.position = global_position
			spawn_target.call_deferred("add_child", e)
	
	queue_free()
	
