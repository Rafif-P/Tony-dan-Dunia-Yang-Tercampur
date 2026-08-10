extends Area2D

var next_level_path : String
var sudah_disentuh : bool = false
var target_buka_level : int = 0

func _on_body_entered(body):
	if body.name == "tony" and not sudah_disentuh:
		sudah_disentuh = true
		
		var main_node = get_tree().current_scene
		
		# game berhenti saat tony telah menyentuh garis finish
		main_node.game_running = false 
		
		# tony berhenti
		if body.has_node("AnimatedSprite2D"):
			body.get_node("AnimatedSprite2D").stop() # Tony langsung diam/nge-freeze
		
		print("Nyentuh garis finish! Berhenti!")
		
		# simpan skor
		Global.score_bawaan = main_node.score
		
		# Buka level
		if target_buka_level > Global.max_level_unlocked:
			Global.max_level_unlocked = target_buka_level
			print("Berhasil Membuka Kunci Level ", target_buka_level)
		
		# jeda setelah berhenti
		await get_tree().create_timer(1.0).timeout
		
		#pindah level
		TransitionLayer.change_scene(next_level_path)
