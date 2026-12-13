extends Node2D

func _ready() -> void:
	$ManchaPrincipal.emitting = true
	$Gotas.emitting = true # Remova esta linha se usar apenas a mancha principal
	
	# Espera a partícula terminar e remove a cena da memória automaticamente
	await $ManchaPrincipal.finished
	queue_free()

func configurar_tamanho(multiplicador: float) -> void:
	$ManchaPrincipal.scale_amount_min *= multiplicador
	$ManchaPrincipal.scale_amount_max *= multiplicador
	
	# Opcional: se quiser que as gotas também fiquem maiores (não só mais longe)
	if has_node("Gotas"):
		$Gotas.scale_amount_min *= multiplicador
		$Gotas.scale_amount_max *= multiplicador
