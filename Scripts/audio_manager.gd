extends Node

@export var mute: bool = false
@export var bgm : Array[AudioStream] = []

@onready var music : AudioStreamPlayer = $Music
@onready var sfx : AudioStreamPlayer = $SFX1
@export var streamPlayers : Array[AudioStreamPlayer]
@export var currentStream: int = 0


@export var sfx_playerJump : AudioStream
@export var sfx_playerDash : AudioStream
@export var sfx_playerSlide : AudioStream
@export var sfx_playerHook : AudioStream
@export var sfx_enemyHit : AudioStream
@export var sfx_enemyDie : AudioStream
@export var sfx_raposaFly : AudioStream
@export var sfx_abelhaFly : AudioStream
@export var sfx_pegarCoin : AudioStream
@export var sfx_select : AudioStream
@export var sfx_playerHit : AudioStream
@export var sfx_playerWalk : AudioStream

func _ready() -> void:
	if !mute:
		play_music()
	#play_bgm_area_1()

func play_music():
	if !mute:
		$Music.stop()
		$Music.play()

func stop_music():
	$Music.stop()
	
func _tocar_bgm(nova_trilha: AudioStream) -> void:
	# Se já é a mesma música e ela está tocando, não faz nada
	if $Music.stream == nova_trilha and $Music.playing:
		return
		
	$Music.stream = nova_trilha
	play_music()

func play_bgm_menu() -> void:
	_tocar_bgm(bgm[0])

func play_bgm_gameplay() -> void:
	_tocar_bgm(bgm[1])

func play_bgm_defeat() -> void:
	_tocar_bgm(bgm[2])

func play_sfx_playerJump():
	play_sfx(sfx_playerJump)
	
func play_sfx_playerDash():
	play_sfx(sfx_playerDash)

func play_sfx_playerSlide():
	play_sfx(sfx_playerSlide)
	
func play_sfx_playerHook():
	play_sfx(sfx_playerHook)
	
func play_sfx_enemyHit():
	play_sfx(sfx_enemyHit)
	
func play_sfx_enemyDie():
	play_sfx(sfx_enemyDie)
	
func play_sfx_raposaFly():
	play_sfx(sfx_raposaFly)
	
func play_sfx_abelhaFly():
	play_sfx(sfx_abelhaFly)
	
func play_sfx_pegarCoin():
	play_sfx(sfx_pegarCoin)
	
func play_sfx_select():
	play_sfx(sfx_select)
	
func play_sfx_playerHit():
	play_sfx(sfx_playerHit)

func play_sfx_playerWalk():
	play_sfx(sfx_playerWalk, 0.20, 0.10)

func play_sfx(audio: AudioStream, volume: float = 0.35, variacao_pitch: float = 0.1) -> void:
	if mute or audio == null:
		return
		
	var player_atual: AudioStreamPlayer = streamPlayers[currentStream]
	
	if not player_atual.playing:
		player_atual.stream = audio
		player_atual.volume_linear = volume
		# Sorteia um pitch levemente acima ou abaixo de 1.0 (ex: entre 0.92 e 1.08)
		player_atual.pitch_scale = randf_range(1.0 - variacao_pitch, 1.0 + variacao_pitch)
		player_atual.play()
		
	currentStream = (currentStream + 1) % streamPlayers.size()

		
func toggleMute():
	mute = !mute
	if mute:
		$Music.stop()
	else:
		$Music.play()

func toggle_bus(bus_name: String) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx != -1:
		AudioServer.set_bus_mute(idx, !AudioServer.is_bus_mute(idx))

func fade_out_music(duracao: float = 0.5) -> void:
	if not $Music.playing:
		return
		
	var tween := create_tween()
	# Diminui o volume_linear até 0.0 (silêncio)
	tween.tween_property($Music, "volume_linear", 0.0, duracao)
	await tween.finished
	$Music.stop()
	# Restaura o volume padrão para a próxima música tocar na altura normal
	$Music.volume_linear = 0.35

func _on_music_finished() -> void:
	play_music()
