extends Node2D

@onready var nuvens: Array[Sprite2D] = [
	$NuvemPequena,
	$NuvemMedia,
	$NuvemGrande
]

var posicoes_originais: Array[Vector2] = []
var tween_aparicao: Tween
var tempo_flutuacao: float = 0.0

func _ready() -> void:
	for nuvem in nuvens:
		# Guarda a posição montada no editor
		posicoes_originais.append(nuvem.position)
		# Faz a nuvem não mover rigidamente com o player (permite o atraso no pulo/queda)
		nuvem.top_level = true
		nuvem.global_position = global_position + nuvem.position
		nuvem.visible = false
		nuvem.scale = Vector2.ZERO

func _physics_process(delta: float) -> void:
	tempo_flutuacao += delta * 4.0
	
	# X mais rápido (18.0) para acompanhar para os lados; Y mais lento (8.0) para atrasar no pulo/queda
	var vel_x = clamp(18.0 * delta, 0.0, 1.0)
	var vel_y = clamp(8.0 * delta, 0.0, 1.0)
	
	for i in range(nuvens.size()):
		var nuvem = nuvens[i]
		# Cada nuvem oscila levemente fora de sincronia e com amplitude maior conforme cresce
		var balanco_y = sin(tempo_flutuacao - (i * 0.8)) * (2.5 + i * 0.8)
		
		# Define quem cada nuvem segue:
		# A 0 (pequena) segue o PensamentoDash (player); a 1 segue a 0; a 2 segue a 1
		var posicao_base: Vector2
		var deslocamento: Vector2
		
		if i == 0:
			posicao_base = global_position
			deslocamento = posicoes_originais[0]
		else:
			posicao_base = nuvens[i - 1].global_position
			# Calcula a diferença de posição que você montou no editor entre uma nuvem e outra
			deslocamento = posicoes_originais[i] - posicoes_originais[i - 1]
			
		var alvo = posicao_base + deslocamento + Vector2(0, balanco_y)
		
		# Reduz um pouco a velocidade de cada nuvem seguinte (1.0, 0.88, 0.76) para criar efeito cascata
		var fator_atraso = 1.0 - (i * 0.12)
		nuvem.global_position.x = lerp(nuvem.global_position.x, alvo.x, vel_x * fator_atraso)
		nuvem.global_position.y = lerp(nuvem.global_position.y, alvo.y, vel_y * fator_atraso)

func iniciar_cooldown_visual() -> void:
	if tween_aparicao and tween_aparicao.is_valid():
		tween_aparicao.kill()
		
	tween_aparicao = create_tween()
	
	for i in range(nuvens.size()):
		var nuvem = nuvens[i]
		# Reposiciona na hora de aparecer para não vir voando de longe se o player andou muito
		nuvem.global_position = global_position + posicoes_originais[i]
		nuvem.visible = true
		nuvem.scale = Vector2.ZERO
		
		var atraso = i * 0.08
		tween_aparicao.parallel().tween_property(nuvem, "scale", Vector2.ONE, 0.2)\
			.set_delay(atraso)\
			.set_trans(Tween.TRANS_BACK)\
			.set_ease(Tween.EASE_OUT)

func finalizar_cooldown_visual() -> void:
	if tween_aparicao and tween_aparicao.is_valid():
		tween_aparicao.kill()
		
	tween_aparicao = create_tween()
	
	for nuvem in nuvens:
		tween_aparicao.parallel().tween_property(nuvem, "scale", Vector2.ZERO, 0.15)
		
	await tween_aparicao.finished
	for nuvem in nuvens:
		nuvem.visible = false
