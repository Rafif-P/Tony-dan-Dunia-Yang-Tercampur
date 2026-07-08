extends Node

#variabel game
const TONY_START_POS := Vector2i(150, 485)
const CAM_START_POSITION := Vector2i(576, 324)
var score : int
const SCORE_VARIABLE : int = 10
var speed : float
const START_SPEED : float = 10.0
const MAX_SPEED : int = 20
var screen_size : Vector2i
var game_running : bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_window().size
	new_game() # Replace with function body.

func new_game():
	#reset variabel/score
	score = 0
	show_score()
	game_running = false
	
	#reset node/gameplay
	$tony.position = TONY_START_POS
	$tony.velocity = Vector2i(0, 0)
	$Camera2D.position = CAM_START_POSITION
	$ground.position = Vector2i(0, 0)
	
	#reset label start
	$HUD.get_node("StartLabel").show()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#cek kalau game sedang berjalan atau enggak
	if game_running:
		speed = START_SPEED
		
		#gerakin tony dan kamera
		$tony.position.x += speed
		$Camera2D.position.x += speed
		
		#update score
		score += (speed)
		show_score()
		
		#update posisi platform/ground
		if $Camera2D.position.x - $ground.position.x > screen_size.x * 1.5:
			$ground.position.x += screen_size.x
	#kalau game belum jalan
	else:
		if Input.is_action_pressed("jump") or Input.is_action_just_pressed("jump"):
			game_running = true
			$HUD.get_node("StartLabel").hide()
		
func show_score():
	$HUD.get_node("ScoreLabel").text = "SCORE : " + str(score / SCORE_VARIABLE)
	$HUD.get_node("JarakLabel").text = "JARAK : " + str(score / SCORE_VARIABLE)
