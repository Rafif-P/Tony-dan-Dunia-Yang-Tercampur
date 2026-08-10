extends Control

# -----------------------------------
# FUNGSI TOMBOL/BUTTON
# -----------------------------------

func _ready():
	get_tree().paused = false
	_cek_status_level()
	# Sambung Tombol ke Level
	$CenterContainer/GridContainer/ButtonLevel1.pressed.connect(ke_level_1)
	$CenterContainer/GridContainer/ButtonLevel2.pressed.connect(ke_level_2)
	$CenterContainer/GridContainer/ButtonLevel3.pressed.connect(ke_level_3)

	# Tombol kembali ke menu utama
	$ButtonKembali.pressed.connect(ke_main_menu)

	AudioGlobal.play_musik("BGM1")

# -----------------------------------
# FUNGSI KUNCI LEVEL
# -----------------------------------
func _cek_status_level():
	# Level 1 (Selalu Terbuka)
	$CenterContainer/GridContainer/ButtonLevel1.disabled = false
	$CenterContainer/GridContainer/ButtonLevel1.text = "1"

	# Level 2
	if Global.max_level_unlocked >= 2:
		$CenterContainer/GridContainer/ButtonLevel2.disabled = false
		$CenterContainer/GridContainer/ButtonLevel2.text = "2"
	else:
		$CenterContainer/GridContainer/ButtonLevel2.disabled = true
		$CenterContainer/GridContainer/ButtonLevel2.text = "X"

	# Level 3
	if Global.max_level_unlocked >= 3:
		$CenterContainer/GridContainer/ButtonLevel3.disabled = false
		$CenterContainer/GridContainer/ButtonLevel3.text = "3"
	else:
		$CenterContainer/GridContainer/ButtonLevel3.disabled = true
		$CenterContainer/GridContainer/ButtonLevel3.text = "X"


# -----------------------------------
# FUNGSI PINDAH SCENE DENGAN KUNCI
# -----------------------------------
func ke_level_1():
	AudioGlobal.get_node("SfxKlik").play()
	TransitionLayer.change_scene("res://Level/Level1.tscn")

func ke_level_2():
	# Tolak jika belum mencapai persyaratan level
	if Global.max_level_unlocked >= 2:
		AudioGlobal.get_node("SfxKlik").play()
		TransitionLayer.change_scene("res://Level/Level2.tscn")
	else:
		AudioGlobal.get_node("SfxError").play()
		print("Level 2 belum terbuka!")

func ke_level_3():
	if Global.max_level_unlocked >= 3:
		AudioGlobal.get_node("SfxKlik").play()
		TransitionLayer.change_scene("res://Level/Level3.tscn")
	else:
		AudioGlobal.get_node("SfxError").play()
		print("Level 3 belum terbuka!")

func ke_main_menu():
	AudioGlobal.get_node("SfxKlik").play()
	TransitionLayer.change_scene("res://Scenes/MainMenu.tscn")
