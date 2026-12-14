extends CanvasLayer

@onready var label: Label = $Label

func iniciar(posicao_mundo: Vector2, valor_pontos: int, cor: Color = Color.WHITE) -> void:
	label.text = "+" + str(valor_pontos)
	label.modulate = cor
	
	# Converte a posição do inimigo/moeda no mundo para a coordenada exata na tela
	var viewport := get_viewport()
	var pos_inicial_tela: Vector2 = viewport.get_canvas_transform() * posicao_mundo
	var centro_tela: Vector2 = viewport.get_visible_rect().size / 2.0
	
	# Espera 1 frame para o Label calcular o próprio tamanho e centralizar o pivô
	await get_tree().process_frame
	label.pivot_offset = label.size / 2.0
	label.position = pos_inicial_tela - label.pivot_offset
	label.scale = Vector2(0.5, 0.5) # Começa pequeno para dar impacto
	
	var destino: Vector2 = centro_tela - label.pivot_offset
	
	# Cria a animação paralela: vai ao centro, cresce e depois desaparece
	var tween := create_tween().set_parallel(true)
	
	# 1. Movimento suave até o meio da tela (0.5s)
	tween.tween_property(label, "position", destino, 0.5)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# 2. Cresce até 1.5x o tamanho (0.45s)
	tween.tween_property(label, "scale", Vector2(1.5, 1.5), 0.45)\
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	# 3. Desaparece (fade out) depois de chegar perto do meio (delay de 0.35s)
	tween.tween_property(label, "modulate:a", 0.0, 0.3)\
		.set_delay(0.35)
	
	# Apaga o nó automaticamente quando a animação acabar
	await tween.finished
	queue_free()

func iniciar_com_string(posicao_mundo: Vector2, valor: String, cor: Color = Color.WHITE) -> void:
	label.text = valor
	label.modulate = cor
	
	# Converte a posição do inimigo/moeda no mundo para a coordenada exata na tela
	var viewport := get_viewport()
	var pos_inicial_tela: Vector2 = viewport.get_canvas_transform() * posicao_mundo
	var centro_tela: Vector2 = viewport.get_visible_rect().size / 2.0
	
	# Espera 1 frame para o Label calcular o próprio tamanho e centralizar o pivô
	await get_tree().process_frame
	label.pivot_offset = label.size / 2.0
	label.position = pos_inicial_tela - label.pivot_offset
	label.scale = Vector2(0.5, 0.5) # Começa pequeno para dar impacto
	
	var destino: Vector2 = centro_tela - label.pivot_offset
	
	# Cria a animação paralela: vai ao centro, cresce e depois desaparece
	var tween := create_tween().set_parallel(true)
	
	# 1. Movimento suave até o meio da tela (0.5s)
	tween.tween_property(label, "position", destino, 0.5)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# 2. Cresce até 1.5x o tamanho (0.45s)
	tween.tween_property(label, "scale", Vector2(1.5, 1.5), 0.45)\
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	# 3. Desaparece (fade out) depois de chegar perto do meio (delay de 0.35s)
	tween.tween_property(label, "modulate:a", 0.0, 0.3)\
		.set_delay(0.35)
	
	# Apaga o nó automaticamente quando a animação acabar
	await tween.finished
	queue_free()
