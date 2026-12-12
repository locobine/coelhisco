extends CanvasLayer

@onready var barra_vidas: HBoxContainer = $BarraVidas

func _process(_delta: float) -> void:
	atualizar_vidas()

#func atualizar_vidas() -> void:
#	var vidas_atuais = GameManager.vidas_restantes
#	var icones = barra_vidas.get_children()
#	
#	for i in range(icones.size()):
#		# Se o índice (0, 1, 2) for menor que as vidas restantes, fica visível
#		icones[i].visible = i < vidas_atuais

func atualizar_vidas() -> void:
	var vidas_atuais = GameManager.vidas_restantes
	var icones = barra_vidas.get_children()
	
	for i in range(icones.size()):
		if i < vidas_atuais:
			# Cor original (100% visível e sem filtro de cor)
			icones[i].modulate = Color(1, 1, 1, 1)
		else:
			# Silhueta escura (RGB próximo de 0 e leve transparência no Alpha)
			icones[i].modulate = Color(0.15, 0.15, 0.15, 0.6)
