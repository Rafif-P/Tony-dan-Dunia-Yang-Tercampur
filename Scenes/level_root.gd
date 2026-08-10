extends Node
#INI VERSI GITHUB

# ------------------------------
# SEMUA VARIABEL DAN CONST
# ------------------------------

#musuh/rintangan
var slime_a_scene = preload("res://Scenes/SlimeA.tscn")
var slime_o_scene = preload("res://Scenes/SlimeO.tscn")
var obstacles_types := [slime_a_scene]
var obstacles : Array

@export var kelonggaran : float = 0.0

#variabel sampah
var sampah_scene = preload("res://Scenes/Sampah.tscn")
var sampahs : Array
var last_sampah_x : float = 0.0

#variabel finish
var level_exit_scene = preload("res://Scenes/LevelExit.tscn")
@export var TARGET_JARAK : float = 20000.0
var is_finishing : bool = false
@export var level_selanjutnya : String = "res://Level/level2.tscn"
@export var buka_level_berapa : int = 2 #atur level mana yang terbuka

#variabel sistem game
const TONY_START_POS := Vector2i(150, 485)
const CAM_START_POSITION := Vector2i(576, 324)
var difficulty
var MAX_DIFFICULTY : int = 2

var jarak : float
var score : int
const SCORE_MODIFIER : int = 10 
var high_score : int
var speed : float
@export var START_SPEED : float = 10.0
@export var MAX_SPEED : int = 20
const SPEED_MODIFIER : float = 10000.0

var screen_size : Vector2i
var ground_height : int
var game_running : bool
var last_obs
@onready var info_label = $HUD.get_node("InfoLabel")
var info_sudah_pudar: bool = false

# ------------------------------
# FUNGSI PROSESS GAME
# ------------------------------

func _ready() -> void:
	AudioGlobal.play_musik("BGM2")
	
	screen_size = get_viewport().get_visible_rect().size
	ground_height = $ground.get_node("Sprite2D").texture.get_height()
	
	# Tombol GameOver
	var tombol_gameover = $GameOver.get_node("VBoxContainer")
	tombol_gameover.get_node("ButtonUlang").pressed.connect(_on_button_ulang_pressed)
	tombol_gameover.get_node("ButtonLevel").pressed.connect(ke_level_selection)
	tombol_gameover.get_node("ButtonMenu").pressed.connect(ke_main_menu)
	new_game() 

func new_game():
	
	#reset variabel
	score = Global.score_bawaan # Skor dibawa dari level sebelumnya
	jarak = 0 # Jarak selalu direset ke 0 setiap mulai level baru
	show_score()
	
	game_running = false
	is_finishing = false
	get_tree().paused = false
	difficulty = 0
	
	# hapus rintangan saat baru mulai
	for obs in obstacles:
		if is_instance_valid(obs):
			obs.queue_free()
	obstacles.clear()
	
	#hapus sampah saat baru mulai
	for s in sampahs:
		if is_instance_valid(s):
			s.queue_free()
	sampahs.clear()
	last_sampah_x = 0.0
	last_obs = null
	
	# reset node/gameplay
	$tony.position = TONY_START_POS
	$tony.velocity = Vector2i(0, 0)
	$Camera2D.position = CAM_START_POSITION
	$ground.position = Vector2i(0, 0)
	
	# reset label start
	$HUD.get_node("StartLabel").show()
	info_sudah_pudar = false
	info_label.modulate.a = 1.0
	info_label.show()
	$GameOver.hide()
	
func _process(_delta):
	#cek kalau game sedang berjalan atau enggak
	if game_running:
		#makin susah seiring JARAK 
		speed = START_SPEED + (jarak / SPEED_MODIFIER)
		if speed > MAX_SPEED:
			speed = MAX_SPEED
		adjust_difficulty()
		
		#gerakin tony dan kamera
		$tony.position.x += speed
		$Camera2D.position.x += speed
		
		#update jarak
		jarak += speed
		show_score()
		
		#buat rintangan
		generate_obs()
		
		#update posisi platform/ground
		if $Camera2D.position.x - $ground.position.x > screen_size.x * 1.5:
			$ground.position.x += screen_size.x
		
		# musuh yang terlewat dihapus
		for obs in obstacles:
			if obs.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obs(obs)
				
		#sampah yang terlewat dihapus
		for s in sampahs:
			if is_instance_valid(s) and s.position.x < ($Camera2D.position.x - screen_size.x):
				remove_sampah(s)
				
	#kalau game belum jalan
	else:
		#kalau game belum selesai game bisa jalan
		if not is_finishing:	
			if Input.is_action_pressed("jump") or Input.is_action_just_pressed("jump"):
				game_running = true
				$HUD.get_node("StartLabel").hide()
				
	# Hide info dengan perlahan
	if jarak > TARGET_JARAK * 0.2 and not info_sudah_pudar:
		info_sudah_pudar = true
		var tween = create_tween()
		tween.tween_property(info_label, "modulate:a", 0.0, 5.0)
		# Beneran di-hide() setelah animasinya selesai
		tween.tween_callback(info_label.hide)
		
# ------------------------------
# FUNGSI SCORE
# ------------------------------

# Untuk skor pengambilan sampah dan minigame
func ambil_sampah(node_sampah, jumlah : int):
	AudioGlobal.get_node("SfxSampah").play()
	
	score += jumlah
	show_score()
	print("Dapat Sampah! +500 Skor. Total: ", score)
	
	# hapus arraynya dulu baru sampahnya
	if node_sampah in sampahs:
		sampahs.erase(node_sampah)
	node_sampah.queue_free()

func show_score():
	# Skor ditampilkan utuh
	$HUD.get_node("ScoreLabel").text = "SCORE : " + str(score)
	$HUD.get_node("JarakLabel").text = "JARAK : " + str(int(jarak / SCORE_MODIFIER)) + " M"
	$HUD.get_node("FinishLabel").text = "TARGET : " + str(int(TARGET_JARAK / SCORE_MODIFIER)) + " M"

func cek_high_score():
	if score > high_score:
		high_score = score
		$HUD.get_node("HighScoreLabel").text = "HIGH SCORE : " + str(high_score)
		
# ------------------------------
# FUNGSI SPAWN/INSTANTIATE DAN VARIABELNYA
# ------------------------------

func generate_obs():
	# stop semuanya saat selesai
	if is_finishing:
		return
		
	# cek apakah sudah mencapai target JARAK 
	if jarak >= TARGET_JARAK - 2000:
		munculkan_garis_finish()
		return

	#buat rintangan darat
	if obstacles.is_empty() or last_obs.position.x < jarak + randi_range(300, 500):
		var obs_type = obstacles_types[randi() % obstacles_types.size()]
		var obs
		var max_obs = difficulty + 1
		for i in range(randi() % max_obs + 1):
			obs = obs_type.instantiate()
			var obs_height = obs.get_node("Sprite2D").texture.get_height()
			var obs_scale = obs.get_node("Sprite2D").scale
			# taruh berdasarkan JARAK (bukan skor)
			var obs_x : float = screen_size.x + jarak + 200 + kelonggaran + (i * randi_range(120, 150))
			var obs_y : float = screen_size.y - ground_height - (obs_height * obs_scale.y / 2) - 15
			last_obs = obs
			add_obs(obs, obs_x, obs_y)
			
		#rintangan udara
		if jarak > TARGET_JARAK * 0.3:
			if randi() % 2 == 0:
				obs = slime_o_scene.instantiate()
				var slime_o_heights = [270, 320]
				var obs_X : float = screen_size.x + jarak + 50 + kelonggaran
				var obs_y : float = slime_o_heights[randi() % slime_o_heights.size()]
				add_obs(obs, obs_X, obs_y)
		
		# munculkan sampah dengan jarak 400 atau 800 secara acak
		if sampahs.is_empty() or last_sampah_x < jarak + randi_range(400, 800):
			var s = sampah_scene.instantiate()
			var s_x : float = screen_size.x + jarak + 600 + kelonggaran
			var s_y : float = screen_size.y - ground_height - 140
			
			s.position = Vector2(s_x, s_y)
			add_child(s)
			sampahs.append(s)
			last_sampah_x = s_x

# ------------------------------
# FUNGSI PEMANGGILAN
# ------------------------------

func add_obs(obs, x, y):
	obs.position = Vector2(x, y)
	obs.body_entered.connect(hit_obs)
	add_child(obs)
	obstacles.append(obs)

func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)

func remove_sampah(s):
	s.queue_free()
	sampahs.erase(s)
	
func hit_obs(body):
	if body.name == "tony":
		game_over()
		print("kena musuh")

func game_over():
	#bgm.stop()
	AudioGlobal.get_node("SfxSalah").play()
	
	cek_high_score()
	Global.score_bawaan = 0 # mati = reset score
	get_tree().paused = true
	game_running = false 
	$GameOver.show()
	
func munculkan_garis_finish():
	is_finishing = true 
	
	var exit_node = level_exit_scene.instantiate()
	
	# spawn garis finish
	var exit_x = $Camera2D.position.x + screen_size.x + 420
	
	# tinggi garis finish
	var exit_height = exit_node.get_node("Sprite2D").texture.get_height()
	var exit_scale = exit_node.get_node("Sprite2D").scale
	var exit_y = screen_size.y - ground_height - (exit_height * exit_scale.y / 2) - 90
	
	# path ke level lain/selanjutnya
	exit_node.next_level_path = level_selanjutnya
	
	# kasih tau garis finish buat buka gembok level berapa
	exit_node.target_buka_level = buka_level_berapa
	
	exit_node.position = Vector2(exit_x, exit_y)
	add_child(exit_node)
	
	print("finish berada di depan sana!")

#tingkat kesulitan diatur berdasarkan Jarak
func adjust_difficulty():
	difficulty = int(jarak / SPEED_MODIFIER)
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY

	
func _on_button_ulang_pressed():
	AudioGlobal.get_node("SfxKlik").play()
	new_game()
# ------------------------------
# FUNGSI PINDAH SCENE
# ------------------------------
func ke_level_selection():
	AudioGlobal.get_node("SfxKlik").play()
	#Transisi ke pilih level
	TransitionLayer.change_scene("res://Scenes/LevelSelect.tscn")
	
func ke_main_menu():
	AudioGlobal.get_node("SfxKlik").play()
	#Transisi ke main menu
	TransitionLayer.change_scene("res://Scenes/MainMenu.tscn")
