extends Camera2D

# Arraste o nó Character aqui pelo Inspetor (ou o código pega automaticamente)
@export var target: Node2D

# Quanto menor o valor, maior o "atraso" (delay) no eixo Y. 
# Experimente valores entre 3.0 (bem suave) e 10.0 (mais rápido).
@export var suavizacao_y: float = 5.0

# Caso queira deslocar a câmera em relação ao personagem (ex: jogar o player para a esquerda)
@export var offset_personalizado: Vector2 = Vector2(500.0, -50.0)

func _ready() -> void:
	# Se você esquecer de arrastar no Inspetor, ele busca o irmão chamado "Character"
	if not target:
		target = get_parent().get_node_or_null("Character")
	
	# Posiciona a câmera imediatamente no início para não dar um "pulo" no frame 1
	if target:
		global_position = target.global_position + offset_personalizado

# Usamos _physics_process para sincronizar perfeitamente com o movimento do CharacterBody2D
# e evitar aquele efeito de "tremida" (jitter) no personagem
func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or target.morreu:
		return
	
	# Eixo X: Cravado instantaneamente no personagem
	global_position.x = target.global_position.x + offset_personalizado.x
	
	# Eixo Y: Segue com suavização (delay ajustável)
	var alvo_y: float = target.global_position.y + offset_personalizado.y
	global_position.y = lerp(global_position.y, alvo_y, suavizacao_y * delta)
