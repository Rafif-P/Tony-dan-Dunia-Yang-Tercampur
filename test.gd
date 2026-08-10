extends Node2D

@onready var skor_label: Label = $HUD/ScorePanel/ScoreLabel
@onready var fade: ColorRect = $HUD/Fade

var level: int = 1
var skor: int = 0
var current_level_root : Node = null

#this is just test but this is the var on the player.gd
var can_move : bool = true
#theres also if can_move: on the palyer.gd

func _ready() -> void:
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
	await _load_level(level, true, false)
	
	
func _process(delta) -> void:
	pass

#---------
# LEVEL MANAGEMENT
#--------
 

func _load_level(level_number: int, first_load: bool, reset_skor:bool) -> void:
	#fade out
	if not first_load:
		await _fade(1.0)
	
	if reset_skor:
		skor = 0
		skor_label.text = "SKOR = 0"
	
	if current_level_root:
		current_level_root.queue.free()
	
	#change level
	var level_path = "res://Level/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	
	#fade in
	await _fade(0.0)
	
func _setup_level(level_root: Node) -> void:
	#connect exit
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)
		
	var apples = level_root.get_node_or_null("Apples")
	if apples:
		for enemy in apples.get_children():
			enemy.collected.connect(increase_skor)
			
	var enemies= level_root.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.player_died.connect(_on_player_died)

#---------------
# Signal Handler
#---------------
func _on_exit_body_entered (body: Node2D) -> void:
	if body.name == "Player":
		level += 1
		print(level)
		body.can_move = false
		await _load_level(level, false, false)
		
func _on_player_died(body):
	body.die()
	print("player killed")
	await _load_level(level, false, true)

#=-----
# SCORE
#------

func increase_skor() -> void:
	skor += 1
	skor_label.text = "skor : %s" % skor

#-----
# FADE
#-----

func _fade(to_alpha) -> void:
	var tween := create_tween()
	tween.tween_property(fade,"modulate:a", to_alpha, 1.5)
	await tween.finished
