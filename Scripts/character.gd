extends CharacterBody2D

var morreu := false

var speed_inicial = 750.0
var speed_atual = 750.0
const CHAIN_MAX_LENGTH = 800.0
const CHAIN_MAX_STRETCH = 500.0
const JUMP_VELOCITY = -600.0
const MAX_JUMPS = 2
const JUMP_CUT_MULTIPLIER: float = 0.4 # Quanto menor, mais seco/baixo é o pulo ao soltar o botão rapidamente (experimente entre 0.3 e 0.5)

const DASH_SPEED = 300.0
const DASH_DURATION = 0.5
const DASH_COOLDOWN_MAX = 1.2  # Tempo de espera em segundos entre um dash e outro
var dash_cooldown_timer = 0.0  # Cronômetro que vai diminuindo até chegar a 0

const HOOK_COOLDOWN_MAX = 0.5
var hook_cooldown_timer = 0.0

const SLIDE_DURATION = 0.4
const SLIDE_COOLDOWN_MAX = 0.1
var slide_cooldown_timer = 0.0

@export var aceleracao_por_segundo: float = 10.0
@export var velocidade_rotacao_sprite: float = 15.0

# Distância ideal que o centro/pé do player deve ficar do chão
# Ajuste este valor baseado no tamanho do seu sprite (ex: 32 ou 64 pixels)
var distancia_alvo_chao: float = 0.0

var jump_count = 0
var is_dashing = false
var dashTimer = 0.0
var is_sliding = false
var slideTimer = 0.0
var no_chao = false # Substitui o is_on_floor() nativo

var is_hooking = false
var chain_velocity := Vector2(0,0)
@export var CHAIN_PULL = 30

var altura_normal : float
var posicao_y_normal : float
const ALTURA_SLIDE = 30.0    # Nova altura/tamanho vertical durante o slide
const OFFSET_Y_SLIDE = 50.0  # Deslocamento para baixo (deve ser metade da diferença de altura)

var comboMoedasColetadas: int = 0
var comboInimigosKilled: int = 0
var pontuacao: float = 0.0
@onready var label_pontuacao = $"../CanvasLayer/LabelPontuacao" # Ajuste o caminho para a sua UI
@export var fonte_tamanho_inicial: int = 24
@export var fonte_tamanho_maximo: int = 192
@export var pontuacao_para_fonte_maxima: float = 10000.0 # Pontuação onde a fonte atinge o tamanho máximo
var ultimo_tamanho_fonte: int = -1
const VALORUPDATESCORE = 100.0

@onready var sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var raycast = $RayCast2D # Adicione o seu nó RayCast2D aqui
@onready var chain = $Chain
@onready var raycastTeto = $RayCastTeto
@onready var particulas_poeira: GPUParticles2D = $ParticulasPoeira


func _ready():
	AudioManager.play_bgm_gameplay()
	# Garante que o RayCast está ativo
	raycast.enabled = true
	
	# Pega a textura do frame atual da animação do sprite
	var textura_atual = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if textura_atual:
		# A altura total dividida por 2 dá a distância exata do centro até o pé
		distancia_alvo_chao = (textura_atual.get_size().y / 4.0) / 2.0
	else:
		# Um valor de segurança caso o sprite falhe ao carregar no primeiro frame
		distancia_alvo_chao = 32.0 
		
	# Ajusta o RayCast automaticamente para apontar um pouco além do pé (ex: 20 pixels a mais)
	raycast.target_position = Vector2(0, distancia_alvo_chao + 20.0)
	
	# Deteta automaticamente se o formato é retângulo ou cápsula e guarda o tamanho inicial
	if collision_shape.shape is CapsuleShape2D:
		altura_normal = collision_shape.shape.height
	elif collision_shape.shape is RectangleShape2D:
		altura_normal = collision_shape.shape.size.y
		
	posicao_y_normal = collision_shape.position.y
	comboInimigosKilled = 0
	comboMoedasColetadas = 0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if !is_dashing and !is_sliding:
			if event.pressed and hook_cooldown_timer <= 0:
				# GODOT 4 FIX: Usar a posição global do rato garante precisão com câmaras
				atirar_corrente()
			else:
				# We released the mouse -> release()
				soltar_corrente()

func _physics_process(delta: float) -> void:
	if !morreu:
		var pontos_deste_frame := 0.0
		if global_position.y > 1750:
			morrer()
		if dash_cooldown_timer > 0:
			dash_cooldown_timer -= delta
		else:
			$PensamentoDash.finalizar_cooldown_visual()
		if slide_cooldown_timer > 0:
			slide_cooldown_timer -= delta
		if hook_cooldown_timer > 0:
			hook_cooldown_timer -= delta
		
		# Atualiza o estado do chão usando o RayCast antes de qualquer lógica
		verificar_chao_com_raycast()
		
		# Atualiza a rotação visual do sprite com base no terreno
		atualizar_rotacao_sprite(delta)
		
		# Verifica colisão com paredes (Morte)
		verificar_colisao_parede()
		
		particulas_poeira.emitting = no_chao
		atualizar_ui_pontuacao()
		if is_instance_valid(label_pontuacao):
			label_pontuacao.text = str(roundi(pontuacao))
		
		if chain.hooked:
			if sprite.animation != "Hooked":
				sprite.play("Hooked")
			# Verifica se o gancho esticou além do limite máximo OU se o jogador já passou para a frente do ponto de ancoragem
			var passou_do_limite: bool = chain.current_length > CHAIN_MAX_LENGTH
			var passou_do_ponto_x: bool = chain.global_position.x > chain.tip.x + CHAIN_MAX_STRETCH # Margem de 250px após passar do ponto
			
			if passou_do_limite or passou_do_ponto_x:
				soltar_corrente()
				chain_velocity = Vector2.ZERO
				if jump_count > 0: #se quebrou a corrente por segurar até o fim, ganha 1 pulo
					jump_count -= 1
					GameManager.mostrar_pontos_string(global_position, "+1 Jump", Color.ORANGE_RED)
			else:
				chain_velocity = to_local(chain.tip).normalized() * CHAIN_PULL
				
				if chain_velocity.y > 0:
					chain_velocity.y *= 0.95
				else:
					# Se o jogador está caindo (velocity.y > 0), a corda absorve a queda e puxa com mais força
					if velocity.y > 0:
						# Reduz a velocidade de queda atual para a corda "segurar" o peso (como tensão de pêndulo)
						velocity.y = lerp(velocity.y, 0.0, 4.5 * delta)
						
						# Aumenta o puxão para cima proporcionalmente ao quão rápido ele estava caindo
						var bonus_resgate: float = clamp(velocity.y / 300.0, 1.0, 1.8)
						chain_velocity.y *= 1.05 * bonus_resgate
					else:
						# Se já está subindo/plano, mantém a curva suave original que você já gostou
						chain_velocity.y *= 1.05
		else:
			chain_velocity = Vector2.ZERO
			if is_hooking and chain.current_length > CHAIN_MAX_LENGTH:
				soltar_corrente()
		velocity += chain_velocity
		
		if is_dashing:
			if Input.is_action_just_pressed("Dash"):
				is_dashing = false
			dashTimer -= delta
			#velocity.x = DASH_SPEED
			velocity.x = speed_atual + DASH_SPEED
			velocity.y = 0 # Garante que não cai durante o dash
			if dashTimer <= 0:
				is_dashing = false
			
			move_and_slide()
			pontos_deste_frame = velocity.x * delta * 0.1
			pontuacao += pontos_deste_frame

		# Atualiza o texto na tela (arredondando para número inteiro para não mostrar os decimais)
			#atualizar_ui_pontuacao()
			#if is_instance_valid(label_pontuacao):
			#	label_pontuacao.text = str(floor(pontuacao))
			return
		
		if is_sliding:
			slideTimer -= delta
			velocity.x = speed_atual
			if slideTimer <= 0 or !no_chao:
				end_slide()
			
			move_and_slide()
			pontos_deste_frame = velocity.x * delta * 0.1
			pontuacao += pontos_deste_frame
			#atualizar_ui_pontuacao()
			#if is_instance_valid(label_pontuacao):
			#	label_pontuacao.text = str(roundi(pontuacao))
			return
		
		if not no_chao:
			velocity += get_gravity() * delta
			if velocity.y > -1.0 and !is_hooking:    #mudando pra caindo um pouco antes de inverter, talvez?
				sprite.play("Falling")
		else:
			#if dash_cooldown_timer > 0:
				#dash_cooldown_timer = 0.0
			if !is_sliding and !is_hooking:
				jump_count = 0
				sprite.play("Running")
			else:
				pass
		
		# Handle jump.
		if Input.is_action_just_pressed("Jump"):
			if no_chao or jump_count < MAX_JUMPS:
				#if sprite.animation != "Jumping":
				if jump_count == 0:
					sprite.play("Jumping")
				else:
					var whichJump = randi_range(0, 2)
					match whichJump:
						0:
							sprite.play("DJump1")
						1:
							sprite.play("DJump2")
						2:
							sprite.play("DJump3")
				velocity.y = JUMP_VELOCITY
				jump_count += 1
				no_chao = false # Desgruda do chão imediatamente ao pular
				AudioManager.play_sfx_playerJump()
		
		if Input.is_action_just_released("Jump") and velocity.y < 0 and !is_hooking:
			velocity.y *= JUMP_CUT_MULTIPLIER
			
		if Input.is_action_just_pressed("Dash") and dash_cooldown_timer <= 0 and !is_hooking and !is_sliding:
			start_dash()
		
		if Input.is_action_pressed("Slide") and !is_hooking and !is_dashing and slide_cooldown_timer <= 0:
			if no_chao:
				start_slide()
			else:
				if velocity.y < 0:
				# Pulling down isn't as strong
					velocity.y *= 0.95
				else:
				# Pulling up is stronger
					velocity.y *= 1.05
		
		
		speed_atual += aceleracao_por_segundo * delta
		
		if !is_dashing:
			velocity.x = speed_atual
		else:
			velocity.x = speed_atual + DASH_SPEED

		move_and_slide()
		
		# --- SISTEMA DE PONTUAÇÃO ESTILO ROBOT UNICORN ATTACK ---
		# velocity.x * delta dá exatamente quantos pixels o player andou neste frame.
		# Multiplicamos por 0.1 para equilibrar o valor e não deixar os números grandes demais rápido demais.
		pontos_deste_frame = velocity.x * delta * 0.1
		pontuacao += pontos_deste_frame
	else:
		velocity.x = 0.0
		velocity.y = 400.0
		move_and_slide()
		if sprite.animation != "Death":
			sprite.play("Death")
	# Atualiza o texto na tela (arredondando para número inteiro para não mostrar os decimais)
	#atualizar_ui_pontuacao()
	#if is_instance_valid(label_pontuacao):
	#	label_pontuacao.text = str(roundi(pontuacao))


func verificar_chao_com_raycast() -> void:
	# Só checa o chão se o jogador estiver caindo ou parado verticalmente (ajuda no pulo)
	if velocity.y >= 0 and raycast.is_colliding():
		var ponto_colisao_y = raycast.get_collision_point().y
		
		# Calcula a distância atual entre o Player e o ponto de colisão
		var distancia_atual = ponto_colisao_y - global_position.y
		
		var offset_padding_pes: float = 5.0
		# Desconta o espaço vazio para focar no pé real do personagem
		var distancia_real_alvo = distancia_alvo_chao - offset_padding_pes
		
		# Se estiver perto o suficiente do chão, ativa o estado de "no_chao"
		if distancia_atual <= distancia_real_alvo + 5.0: # Margem de erro de 5px
			no_chao = true
			velocity.y = 0
			# Ajusta a posição Y do jogador compensando o espaço vazio para o pé encostar perfeitamente
			global_position.y = ponto_colisao_y - distancia_real_alvo
			return
			
	no_chao = false

func atualizar_rotacao_sprite(delta: float) -> void:
	var angulo_alvo: float = 0.0
	
	# Só inclina se estiver no chão, sem dar dash e sem usar o gancho
	if no_chao and raycast.is_colliding() and !is_dashing and !is_hooking:
		var normal_chao: Vector2 = raycast.get_collision_normal()
		# A normal aponta "para cima" (perpendicular ao chão). 
		# Somamos PI/2 (90 graus) para obter o ângulo paralelo à superfície.
		angulo_alvo = normal_chao.angle() + PI / 2.0
		
		# Opcional: limita o ângulo máximo (ex: 45 graus) para evitar rotações bizarras em quinas
		angulo_alvo = clamp(angulo_alvo, -PI / 4.0, PI / 4.0)
	
	# Interpola suavemente até o ângulo alvo (ou volta para 0.0 no ar)
	sprite.rotation = lerp_angle(sprite.rotation, angulo_alvo, velocidade_rotacao_sprite * delta)


func verificar_colisao_parede() -> void:
	for i in range(get_slide_collision_count()):
		var colisao = get_slide_collision(i)
		var normal = colisao.get_normal()
		
		# Parede frontal reta
		if normal.x < -0.7:
			morrer()
			return
	
	# Só verifica se entalou depois que o personagem já embalou além da velocidade inicial (450.0)
	if speed_atual > (speed_inicial + 5) and get_real_velocity().x < speed_atual * 0.25 and !is_hooking:
		morrer()

			
		# 2. Esmagamento no chão (quando entra em pé num túnel onde deveria usar o Slide)
		#if no_chao and normal.y > 0.3 and normal.x < -0.1:
			#morrer()
			#return


func soltar_corrente() -> void:
	sprite.play("Hooked_Arm")
	if chain.hooked:
		dash_cooldown_timer = 0.0
		hook_cooldown_timer = HOOK_COOLDOWN_MAX
		#start_dash()     #testar se dar dash ou resetar o dash apos soltar o hook
	chain.release()
	if is_hooking:
		is_hooking = false

func atirar_corrente() -> void:
	var mouse_pos = get_global_mouse_position()
	
	if mouse_pos.x <= global_position.x:
		return 
	
	if no_chao:
		sprite.play("Shooting")
	else:
		sprite.play("Hooked")
	
	var target_dir = mouse_pos - chain.global_position
	chain.shoot(target_dir)
	if !is_hooking:
		is_hooking = true
	AudioManager.play_sfx_playerHook()

func morrer() -> void:
	AudioManager.play_sfx_playerHit()
	morreu = true
	particulas_poeira.emitting = false
	sprite.play("Death")
	# 1. Envia a pontuação para o script global
	GameManager.atualizar_pontuacao(roundi(pontuacao))
	
	# 2. Desativa o processamento do Player para ele não se mover nem receber inputs
	#set_physics_process(false)
	#set_process(false)
	
	# Opcional: Se quiseres esconder o boneco ou tocar uma animação de morte:
	# sprite.play("Death") 
	$CollisionShape2D.queue_free() # Desativa colisões para ele não bater em nada enquanto cai
	
	GameManager.jogador_faleceu()


func start_dash():
	sprite.play("Dashing")
	is_dashing = true
	dashTimer = DASH_DURATION
	velocity.y = 0.0
	no_chao = false
	dash_cooldown_timer = DASH_COOLDOWN_MAX
	$PensamentoDash.iniciar_cooldown_visual()
	AudioManager.play_sfx_playerDash()
	#if jump_count > 0:
		#jump_count -= 1

func start_slide():
	sprite.play("Sliding")
	is_sliding = true
	slideTimer = SLIDE_DURATION
	
	if collision_shape.shape is CapsuleShape2D:
		collision_shape.shape.height = ALTURA_SLIDE
	elif collision_shape.shape is RectangleShape2D:
		collision_shape.shape.size.y = ALTURA_SLIDE
		
	# Move a caixa de colisão para baixo para manter os "pés" no chão
	collision_shape.position.y = posicao_y_normal + OFFSET_Y_SLIDE
	AudioManager.play_sfx_playerSlide()

func end_slide():
	raycastTeto.force_raycast_update()
	if !raycastTeto.is_colliding():
		is_sliding = false
		if collision_shape.shape is CapsuleShape2D:
			collision_shape.shape.height = altura_normal
		elif collision_shape.shape is RectangleShape2D:
			collision_shape.shape.size.y = altura_normal
		
	# Restaura a posição original da colisão
		collision_shape.position.y = posicao_y_normal
	else:
		slideTimer = SLIDE_DURATION
	

func getIsDashing() -> bool:
	if is_dashing:
		return true
	else:
		return false

func atualizar_ui_pontuacao() -> void:
	if not is_instance_valid(label_pontuacao):
		return
	
	# Atualiza o texto normalmente
	label_pontuacao.text = str(int(floor(pontuacao)))
	
	# Arredonda a pontuação para baixo em blocos de 200 (ex: 0, 200, 400, 600...)
	var pontos_em_degraus: float = floor(pontuacao / VALORUPDATESCORE) * VALORUPDATESCORE
	
	# Calcula o progresso usando os degraus de 200 pontos
	var progresso: float = clamp(pontos_em_degraus / pontuacao_para_fonte_maxima, 0.0, 1.0)
	var tamanho_atual: int = int(lerp(float(fonte_tamanho_inicial), float(fonte_tamanho_maximo), progresso))
	
	# Só atualiza a fonte na engine se o tamanho realmente mudou desde a última vez!
	if tamanho_atual != ultimo_tamanho_fonte:
		ultimo_tamanho_fonte = tamanho_atual
		if label_pontuacao.label_settings:
			label_pontuacao.label_settings.font_size = tamanho_atual


func addPontosEnemyKilled() -> int:
	comboInimigosKilled += 1
	pontuacao += 100 * comboInimigosKilled
	dash_cooldown_timer = 0.0     #reseta dash
	#GameManager.mostrar_pontos_string(global_position, "\nDash Reset", Color.ORANGE_RED)
	dashTimer = DASH_DURATION
	return 100 * comboInimigosKilled

func addPontosCoinCollected() -> int:
	comboMoedasColetadas += 1
	pontuacao += 1000 * comboMoedasColetadas
	return 1000 * comboMoedasColetadas

func zeraCombo() -> void:
	comboInimigosKilled = 0

func zeraComboCoin() -> void:
	comboMoedasColetadas = 0

func getSpeedIncrease() -> float:
	return speed_atual - 450

func _on_animated_sprite_2d_frame_changed() -> void:
	# Só toca se estiver na animação de corrida e no chão
	if sprite.animation == "Running" and no_chao:
		# Troque [1, 4] pelos números dos frames em que os pés tocam o chão
		if sprite.frame in [1, 3]:
			AudioManager.play_sfx_playerWalk()
