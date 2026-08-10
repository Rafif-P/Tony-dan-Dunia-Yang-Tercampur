extends CharacterBody2D


const GRAVITY : int = 3000
const JUMP_SPEED : int = -1500
const FAST_FALL_SPEED : int = 12000

# DOUBLE JUMP
#var can_double_jump : bool = false

func _physics_process(delta: float) -> void:
	#gravitasi berdasarkan waktu nyata bukan frame
	velocity.y += GRAVITY * delta
	
	# fitur lompat pendek/tinggi
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.5 #kecepatannya turun saat tombol dilepas
	
	#kalau nyentuh lantai, True IF
	if is_on_floor() :
		#DOUBLE JUMP
		#can_double_jump = true
		
		#ambil perintah game_running dari parent node
		#NESTED IF 1
		if not get_parent().game_running:
			$AnimatedSprite2D.play("idle")
		else:
			#NESTED IF 2
			if Input.is_action_just_pressed("jump"):
				velocity.y = JUMP_SPEED
				AudioGlobal.get_node("SfxLompat").play()
			elif Input.is_action_pressed("roll"):
				$AnimatedSprite2D.play("roll")
				$ColRoll.disabled = false
				$ColRun.disabled = true
			else:
				$AnimatedSprite2D.play("lari")
	#True ELSE, sedang diudara
	else:
		$AnimatedSprite2D.play("lompat")
		$ColRun.disabled = false
		$ColRoll.disabled = true
		
		#DOUBLE JUMP
		#if Input.is_action_just_pressed("jump") and can_double_jump:
			#velocity.y = JUMP_SPEED
			#can_double_jump = false
		
		#kalau tekan tombol lompat lagi jatuhnya cepat
		if Input.is_action_just_pressed("jump"):
			AudioGlobal.get_node("SfxTurun").play()
			velocity.y = 1000
			velocity.y += FAST_FALL_SPEED * delta
			
	
	move_and_slide()
