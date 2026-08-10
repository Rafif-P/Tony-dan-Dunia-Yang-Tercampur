extends Control

# Referensi ke Node Slider
@onready var slider_bgm = $PanelContainer/VBoxContainer/SliderBGM
@onready var slider_sfx = $PanelContainer/VBoxContainer/SliderSfx

# Mengambil index jalur suara dari sistem Godot
var bus_bgm = AudioServer.get_bus_index("BGM")
var bus_sfx = AudioServer.get_bus_index("SFX")

# Kecepatan awan
var kecepatan_awan : float = 50.0

func _ready():
	AudioGlobal.play_musik("BGM1")
	
	# Putar musik menu
	AudioGlobal.play_musik("BGM1")

	
	# Atur posisi slider agar sesuai dengan volume asli saat ini
	# dan ubah desibel menjadi desimal
	slider_bgm.value = db_to_linear(AudioServer.get_bus_volume_db(bus_bgm)) * 100
	slider_sfx.value = db_to_linear(AudioServer.get_bus_volume_db(bus_sfx)) * 100
	
	# Hubungkan aksi geser slider ke fungsi kodingan
	slider_bgm.value_changed.connect(_on_slider_bgm_value_changed)
	slider_sfx.value_changed.connect(_on_slider_sfx_value_changed)
	
# FUNGSI PARALLAX AWAN
func _process(delta):
	# Menggeser ParallaxBackground ke kiri secara terus-menerus
	$ParallaxBackground.scroll_offset.x -= kecepatan_awan * delta
	
# FUNGSI SSLIDER SUARA

func _on_slider_bgm_value_changed(value: float):
	#linear_to_db mengubah angka 1-100 menjadi desibel
	AudioServer.set_bus_volume_db(bus_bgm, linear_to_db(value / 100.0))
	
func _on_slider_sfx_value_changed(value: float):
	AudioServer.set_bus_volume_db(bus_sfx, linear_to_db(value / 100.0))
	# Pemain bisa langsung dengar perubahan Sfx
	AudioGlobal.get_node("SfxKlik").play()

# FUNGSI TOMBOL MULAI
func _on_tombol_mulai_pressed():
	AudioGlobal.get_node("SfxKlik").play()
	# Panggil Transisi
	TransitionLayer.change_scene("res://Scenes/LevelSelect.tscn")
	
func _on_tombol_pencapaian_pressed() -> void:
	AudioGlobal.get_node("SfxKlik").play()
	# Panggil Transisi
	TransitionLayer.change_scene("res://Scenes/Pencapaian.tscn")

# Tutup Game
func _on_tombol_keluar_pressed() -> void:
	get_tree().quit()
