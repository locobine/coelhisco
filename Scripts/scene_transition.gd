extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
var em_transicao: bool = false

func _ready() -> void:
	# Garante que comece invisível e sem bloquear o mouse
	color_rect.modulate.a = 0.0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func trocar_cena_com_fade(caminho_cena: String, duracao: float = 0.5) -> void:
	# Evita que o jogador clique duas vezes seguidas e dispare duas transições
	if em_transicao:
		return
	em_transicao = true
	
	# Bloqueia cliques enquanto a tela escurece
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Inicia o fade out da música do menu em paralelo (sem travar o código com await)
	AudioManager.fade_out_music(duracao)
	
	# 1. Escurece a tela (Alpha vai de 0.0 para 1.0)
	var tween_in := create_tween()
	tween_in.tween_property(color_rect, "modulate:a", 1.0, duracao)
	await tween_in.finished
	
	# 2. Troca para a cena de gameplay enquanto está tudo preto
	get_tree().change_scene_to_file(caminho_cena)
	
	# Espera 1 frame para garantir que a nova cena carregou antes de clarear
	await get_tree().process_frame
	
	# 3. Desescurece a tela (Alpha volta de 1.0 para 0.0)
	var tween_out := create_tween()
	tween_out.tween_property(color_rect, "modulate:a", 0.0, duracao)
	await tween_out.finished
	
	# Libera o mouse e finaliza
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	em_transicao = false

func trocar_cena_com_fade_sem_music_restart(caminho_cena: String, duracao: float = 0.5) -> void:
	# Evita que o jogador clique duas vezes seguidas e dispare duas transições
	if em_transicao:
		return
	em_transicao = true
	
	# Bloqueia cliques enquanto a tela escurece
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Inicia o fade out da música do menu em paralelo (sem travar o código com await)
	
	# 1. Escurece a tela (Alpha vai de 0.0 para 1.0)
	var tween_in := create_tween()
	tween_in.tween_property(color_rect, "modulate:a", 1.0, duracao)
	await tween_in.finished
	
	# 2. Troca para a cena de gameplay enquanto está tudo preto
	get_tree().change_scene_to_file(caminho_cena)
	
	# Espera 1 frame para garantir que a nova cena carregou antes de clarear
	await get_tree().process_frame
	
	# 3. Desescurece a tela (Alpha volta de 1.0 para 0.0)
	var tween_out := create_tween()
	tween_out.tween_property(color_rect, "modulate:a", 0.0, duracao)
	await tween_out.finished
	
	# Libera o mouse e finaliza
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	em_transicao = false
