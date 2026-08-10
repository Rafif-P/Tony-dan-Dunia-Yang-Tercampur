extends Area2D

func _on_body_entered(body):
	# cek kalau yg nyentuh si Tony
	if body.name == "tony":
		var level_node = get_tree().current_scene
		
		# tambah skor dan cegah penghancuran permanen
		if level_node.has_method("ambil_sampah"):
			level_node.ambil_sampah(self, 500)
			
		# Benda sampahnya menghilang setelah diambil
		queue_free()
