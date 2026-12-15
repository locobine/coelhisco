extends Node

var best_pontuacao : int = 0
var vidas_restantes : int = 3

const vidas_maximas : int = 3

var score1 : int = 0
var score2 : int = 0
var score3 : int = 0

var tremor_intensidade: float = 0.0
var tremor_decaimento: float = 5.0

const TEXTO_FLUTUANTE = preload("res://Scenes/texto_flutuante.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Garante que este script continue rodando mesmo quando o jogo estiver pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioManager.play_bgm_menu()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if tremor_intensidade > 0.0:
		# Diminui o tremor suavemente até zerar
		tremor_intensidade = lerpf(tremor_intensidade, 0.0, tremor_decaimento * delta)
		
		var camera = get_viewport().get_camera_2d()
		if is_instance_valid(camera):
			camera.offset = Vector2(
				randf_range(-tremor_intensidade, tremor_intensidade),
				randf_range(-tremor_intensidade, tremor_intensidade)
			)
			
			# Quando o tremor ficar imperceptível, zera completamente para centralizar a câmera
			if tremor_intensidade < 0.1:
				tremor_intensidade = 0.0
				camera.offset = Vector2.ZERO

func atualizar_pontuacao(pontuacao : int) -> void:
	match vidas_restantes:
		3:
			score1 = pontuacao
		2:
			score2 = pontuacao
		1:
			score3 = pontuacao

func soma_score_final() -> int:
	var result = score1 + score2 + score3
	if result > best_pontuacao:
		best_pontuacao = result
	return result

func zerar_scores() -> void:
	score1 = 0
	score2 = 0
	score3 = 0

func jogador_faleceu() -> void:
	#vidas_restantes -= 1
	trocar_pra_runover()

func trocar_pra_gameover() -> void:
	#get_tree().change_scene_to_file("res://Scenes/gameover.tscn")
	SceneTransition.trocar_cena_com_fade("res://Scenes/gameover.tscn", 0.6)

func trocar_pra_runover() -> void:
	await get_tree().create_timer(1.5).timeout
	vidas_restantes -= 1
	get_tree().change_scene_to_file("res://Scenes/menu_intermed.tscn")

func trocar_pra_menuIni() -> void:
	reseta_vidas()
	zerar_scores()
	#get_tree().change_scene_to_file("res://Scenes/menu.tscn")
	SceneTransition.trocar_cena_com_fade("res://Scenes/menu.tscn", 0.6)

func trocar_pra_gameplay() -> void:
	#get_tree().change_scene_to_file("res://Scenes/main.tscn")
	SceneTransition.trocar_cena_com_fade("res://Scenes/main.tscn", 0.6)
	
func trocar_pra_creditos() -> void:
	SceneTransition.trocar_cena_com_fade("res://Scenes/menu_credits.tscn", 0.6)

func reseta_vidas() -> void:
	vidas_restantes = vidas_maximas
	

func aplicar_hitstop(escala_tempo: float = 0.05, duracao_real: float = 0.08) -> void:
	Engine.time_scale = escala_tempo
	
	# Os parâmetros (true, false, true) garantem que o timer use o tempo real do relógio,
	# ignorando o Engine.time_scale que acabamos de diminuir!
	await get_tree().create_timer(duracao_real, true, false, true).timeout
	
	Engine.time_scale = 1.0

# Chame esta função de qualquer script passando a força (em pixels) e a rapidez que o tremor some
func tremer_camera(forca: float = 8.0, decaimento: float = 10.0) -> void:
	# Garante que um tremor fraco não sobrescreva um tremor mais forte que já esteja acontecendo
	if forca > tremor_intensidade:
		tremor_intensidade = forca
		tremor_decaimento = decaimento

func _notification(what: int) -> void:
	match what:
		# Dispara quando clica na barra da janela, minimiza ou muda de janela
		NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			get_tree().paused = true
			
		# Dispara quando volta para a janela do jogo
		NOTIFICATION_WM_WINDOW_FOCUS_IN:
			get_tree().paused = false

func mostrar_pontos(posicao_mundo: Vector2, pontos: int, cor: Color = Color.BLACK) -> void:
	var instancia = TEXTO_FLUTUANTE.instantiate()
	get_tree().current_scene.add_child(instancia)
	instancia.iniciar(posicao_mundo, pontos, cor)

func mostrar_pontos_string(posicao_mundo: Vector2, pontos: String, cor: Color = Color.BLACK) -> void:
	var instancia = TEXTO_FLUTUANTE.instantiate()
	get_tree().current_scene.add_child(instancia)
	instancia.iniciar_com_string(posicao_mundo, pontos, cor)
