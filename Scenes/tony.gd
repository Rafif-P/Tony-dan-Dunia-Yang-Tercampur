extends CharacterBody2D


const GRAVITY : int = 3000
const JUMP_SPEED : int = -1500
const FAST_FALL_SPEED : int = 12000

func _physics_process(delta: float) -> void:
	#gravitasi berdasarkan waktu nyata bukan frame
	velocity.y += GRAVITY * delta
	
	#kalau nyentuh lantai, True IF
	if is_on_floor() :
		#ambil perintah game_running dari parent node
		#NESTED IF 1
		if not get_parent().game_running:
			$AnimatedSprite2D.play("idle")
		else:
			#NESTED IF 2
			if Input.is_action_pressed("jump"):
				velocity.y = JUMP_SPEED
				#JumpSound.play() tambahkan nanti
			elif Input.is_action_pressed("roll"):
				$AnimatedSprite2D.play("roll")
				$ColRoll.disabled = false
				$ColRun.disabled = true
			else:
				$AnimatedSprite2D.play("lari")
	#True ELSE
	else:
		$AnimatedSprite2D.play("lompat")
		$ColRun.disabled = false
		$ColRoll.disabled = true
		
		#kalau roll jatuhnya cepat
		if Input.is_action_pressed("roll"):
			velocity.y += FAST_FALL_SPEED * delta
			
	
	move_and_slide()
