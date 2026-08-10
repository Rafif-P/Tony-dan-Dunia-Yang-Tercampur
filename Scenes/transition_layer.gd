extends CanvasLayer

@onready var color_rect = $ColorRect

var sedang_transisi : bool = false

func _ready():
	# ukuran transisi = ukuran layar
	#color_rect.size = get_viewport().get_visible_rect().size
	# Paksa mentok di pojok kiri atas
	color_rect.position = Vector2(0, 0)
	
	# transisi diatas segalanya
	layer = 100
	
	# Memastikan transisi tetap jalan walaupun game tidak sengaja ke-pause
	process_mode = Node.PROCESS_MODE_ALWAYS 
	
	# gelapin layar awal agar bisa fade in
	color_rect.show()
	color_rect.modulate.a = 1.0
	
	#fade in level awal
	#gunakan fungsi tween atau between sebagai pengubah prperti dan transisi
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate:a", 0.0, 1.5) # (objek, "nama_properti", nilai_tujuan, durasi_dalam_detik)
	await tween.finished
	
	# Sembunyikan dan set alpha modulate ke 0
	color_rect.hide()
	color_rect.modulate.a = 0.0 # 0.0 Untuk Transparan, 1.0 Untuk Jelas

func change_scene(target_path: String):
	if sedang_transisi:
		return
	sedang_transisi = true
	
	# Munculkan ColorRect dan pastiin warnanya transparan di awal
	color_rect.show()
	color_rect.modulate.a = 0.0 
	print("fade out")
	# Fade Out / gelap
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate:a", 1.0, 1.0)
	await tween.finished
	
	#Game jalan lagi saat transisi
	get_tree().paused = false
	
	# Ganti level saat transisi
	get_tree().change_scene_to_file(target_path)
	
	# Fade In / transparan
	var tween2 = create_tween()
	tween2.tween_property(color_rect, "modulate:a", 0.0, 1.5) 
	print("fade in")
	await tween2.finished
	
	# Sembunyikan lagi layarnya
	color_rect.hide()
	sedang_transisi = false
