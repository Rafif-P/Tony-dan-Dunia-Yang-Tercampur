extends Control

@onready var panel_tony: PanelContainer = $WadahPencapaian/PanelTony
@onready var panel_master: PanelContainer = $WadahPencapaian/PanelMaster
@onready var btn_kembali = $ButtonKembali

func _ready() -> void:
	AudioGlobal.play_musik("BGM1")
	
	# Warna default: Redup (Terkunci)
	panel_tony.modulate = Color(0.3, 0.3, 0.3)
	panel_master.modulate = Color(0.3, 0.3, 0.3)
	
	# Cek status dari Global
	if Global.achieve_sahabat_tony:
		panel_tony.modulate = Color(1, 1, 1)
	if Global.achieve_master_pemilah:
		panel_master.modulate = Color(1, 1, 1)
		
	# Hubungkan tombol kembali
	btn_kembali.pressed.connect(_on_btn_kembali_pressed)

func _on_btn_kembali_pressed() -> void:
	AudioGlobal.get_node("SfxKlik").play()
	TransitionLayer.change_scene("res://Scenes/MainMenu.tscn")
