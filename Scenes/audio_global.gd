extends Node


func _ready():
	# Tetap jalan walau gameover
	process_mode = Node.PROCESS_MODE_ALWAYS
	
# Fungsi untuk mengganti atau meneruskan lagu
func play_musik(nama_bgm_baru: String):
	# Daftar semua BGM yang kamu punya
	var semua_bgm = ["BGM1", "BGM2", "BGM3"]
	
	for nama in semua_bgm:
		var node_bgm = get_node(nama)
		
		# Kalau ini lagu yang diputar
		if nama == nama_bgm_baru:
			if not node_bgm.playing:
				node_bgm.play()
		else:
			# Matikan semua lagu lainnya
			node_bgm.stop()
