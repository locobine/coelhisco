extends TextureProgressBar

@export var player: CharacterBody2D
@onready var crosshair: TextureRect = $Crosshair # Ajuste o nome se necessário

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	
	min_value = 0.0
	max_value = 1.0
	step = 0.01
	value = 1.0
	
	if not player:
		player = get_tree().get_first_node_in_group("Player") as CharacterBody2D

func _process(_delta: float) -> void:
	# Centraliza o círculo na posição do mouse na tela
	var metade_tamanho: Vector2 = (size * scale) * 0.5
	position = get_viewport().get_mouse_position() - metade_tamanho
	
	if not is_instance_valid(player):
		return
	
	# --- VISIBILIDADE DO CROSSHAIR ---
	if is_instance_valid(crosshair):
		var mouse_mundo: Vector2 = player.get_global_mouse_position()
		var origem_tiro: Vector2 = player.chain.global_position
		
		var esta_na_frente: bool = mouse_mundo.x > origem_tiro.x
		var pode_agir: bool = not player.is_dashing and not player.is_sliding
		
		# Só exibe o crosshair se todas as condições para atirar forem verdadeiras
		crosshair.visible = esta_na_frente and pode_agir
	
	# --- ATUALIZAÇÃO DO COOLDOWN (sempre visível) ---
	var progresso: float = 1.0 - (player.hook_cooldown_timer / player.HOOK_COOLDOWN_MAX)
	value = clamp(progresso, 0.0, 1.0)
	modulate.a = 0.5 if value >= 1.0 else 1.0
