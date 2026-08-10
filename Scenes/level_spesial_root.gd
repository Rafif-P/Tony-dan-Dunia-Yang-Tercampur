extends Control

# -----------------------
# PENGATURAN VAR
# -----------------------

# paralax
var kecepatan_awan : float = 50.0


# PENGATURAN MINIGAME
@export var level_minigame : int = 1 # 1=Organik, 2=+Anorganik, 3=+B3
@export var target_sampah : int = 5
@export var next_scene : String = "res://Scenes/LevelSelect.tscn"

# Database Gambar Sampah, dan isi di inspector LevelSpesial
@export var gambar_organik : Array[Texture2D]
@export var gambar_anorganik : Array[Texture2D]
@export var gambar_b3 : Array[Texture2D]

# Variabel Sistem Minigame
var sampah_terkumpul : int = 0
var sedang_animasi : bool = false
var jenis_sampah_sekarang : String = ""

# Referensi Node UI
@onready var sampah_aktif = $SampahAktif
@onready var label_score = $LabelScore
@onready var label_target = $LabelTarget

@onready var btn_organik = $HBoxContainer/ButtonOrganik
@onready var btn_anorganik = $HBoxContainer/ButtonAnorganik
@onready var btn_b3 = $HBoxContainer/ButtonB3


# -----------------------
# FUCTION Minigame Pilah Sampah
# -----------------------

func _ready() -> void:
	get_tree().paused = false
	AudioGlobal.play_musik("BGM3")
	# Ubah agar scale down dari tengah
	sampah_aktif.pivot_offset = sampah_aktif.size / 2
	# Sembunyikan sampah di awal
	sampah_aktif.hide()
	
	# Siapkan tombol sesuai level
	_atur_tombol_tersedia()
	_update_ui()
	# Connect tombol dan cek tombol mana yang ditekan
	btn_organik.pressed.connect(cek_jawaban.bind("organik", btn_organik))
	btn_anorganik.pressed.connect(cek_jawaban.bind("anorganik", btn_anorganik))
	btn_b3.pressed.connect(cek_jawaban.bind("b3", btn_b3))
	
	var panel = $PanelEdukasi
	
	if panel:
		# Tunggu sampe edukasi selesai, baru mulai minigame
		panel.edukasi_selesai.connect(mulai_minigame_setelah_edukasi)
		
		# Kirim data level dan gambar ke Panel Edukasi
		panel.mulai_edukasi(level_minigame, gambar_organik, gambar_anorganik, gambar_b3)
	else:
		# Jika panel hilang, mulai minigame
		mulai_minigame_setelah_edukasi()

# Fungsi Edukasi
func mulai_minigame_setelah_edukasi():
	# Beri jeda setengah detik setelah buku ditutup
	await get_tree().create_timer(0.5).timeout
	munculkan_sampah()

# Fungsi Parallax Awan
func _process(delta):
	if has_node("ParallaxBackground"):
		$ParallaxBackground.scroll_offset.x -= kecepatan_awan * delta


func _atur_tombol_tersedia():
	if level_minigame == 1:
		btn_anorganik.disabled = true
		btn_anorganik.modulate.a = 0.3 # redupkan tombol, 0.0 untuk transparan, 1.0 untuk jelas
		btn_b3.disabled = true
		btn_b3.modulate.a = 0.3
	elif level_minigame == 2:
		btn_b3.disabled = true
		btn_b3.modulate.a = 0.3

# -----------------------
# Fungsi Spawn Sampah Pilah
# -----------------------
func munculkan_sampah():
	sedang_animasi = true
	
	# Pilih jenis sampah acak
	var daftar_jenis = ["organik"]
	#tambahkan jenis sampah sesuai level
	if level_minigame >= 2: daftar_jenis.append("anorganik")
	if level_minigame >= 3: daftar_jenis.append("b3")
	
	jenis_sampah_sekarang = daftar_jenis[randi() % daftar_jenis.size()]
	
	# Ganti gambar (texture) sampah sesuai database dari Inspector
	if jenis_sampah_sekarang == "organik" and gambar_organik.size() > 0:
		sampah_aktif.texture = gambar_organik[randi() % gambar_organik.size()]
	elif jenis_sampah_sekarang == "anorganik" and gambar_anorganik.size() > 0:
		sampah_aktif.texture = gambar_anorganik[randi() % gambar_anorganik.size()]
	elif jenis_sampah_sekarang == "b3" and gambar_b3.size() > 0:
		sampah_aktif.texture = gambar_b3[randi() % gambar_b3.size()]
		
	# Tentukan posisi
	var ukuran_layar = get_viewport_rect().size
	# Posisi X tepat di tengah layar
	var posisi_tengah = Vector2(ukuran_layar.x / 2 - (sampah_aktif.size.x / 2), ukuran_layar.y / 2 + 0)
	# Posisi Y sembunyi di bawah layar
	var posisi_bawah = Vector2(posisi_tengah.x, ukuran_layar.y + 200)
	
	sampah_aktif.global_position = posisi_bawah
	sampah_aktif.show()
	
	# Animasi muncul sampah pilah
	var tween = create_tween()
	tween.tween_property(sampah_aktif, "global_position", posisi_tengah, 0.8).set_trans(Tween.TRANS_SINE)
	await tween.finished
	
	sedang_animasi = false


func cek_jawaban(jawaban_pemain: String, tombol_ditekan: TextureButton):
	if sedang_animasi: return
	sedang_animasi = true
	
	# Cek Benar / Salah
	if jawaban_pemain == jenis_sampah_sekarang:
		Global.score_bawaan += 500
		sampah_terkumpul += 1
		sampah_aktif.modulate = Color.GREEN
		AudioGlobal.get_node("SfxBenar").play()
	else:
		Global.score_bawaan -= 2000
		if Global.score_bawaan < 0: Global.score_bawaan = 0 
		sampah_aktif.modulate = Color.RED
		AudioGlobal.get_node("SfxSalah").play()
		
	_update_ui()
	
	# -----------------------
	# Animasi Sampah masuk tempat sampah
	# -----------------------
	
	# Munculkan bagian depan tempat sampah
	var penutup_depan = tombol_ditekan.get_node("BagianDepan")
	if penutup_depan:
		penutup_depan.show()
		
	# Teleport sampah ke atas tempat sampah yang di klik
	var x_tengah_tong = tombol_ditekan.global_position.x + (tombol_ditekan.size.x / 2) - (sampah_aktif.size.x / 2)
	var y_atas_tong = tombol_ditekan.global_position.y - 120
	sampah_aktif.global_position = Vector2(x_tengah_tong, y_atas_tong)
	
	await get_tree().create_timer(0.1).timeout
	
	# Animasi jatuh dan mengecil ke dalam tempat sampah
	var tween = create_tween()
	# Jatuh ke arah bawah (masuk tong)
	tween.tween_property(sampah_aktif, "global_position:y", tombol_ditekan.global_position.y + (tombol_ditekan.size.y / 3), 0.4)
	# Mengecil secara bersamaan
	tween.parallel().tween_property(sampah_aktif, "scale", Vector2(0.3, 0.3), 0.4)
	await tween.finished
	
	# Sembunyikan dan Reset sampah
	sampah_aktif.hide()
	sampah_aktif.modulate = Color.WHITE
	sampah_aktif.scale = Vector2(1, 1)
	
	# Sembuyiin lagi bagian depannya
	if penutup_depan:
		penutup_depan.hide()
		
	# Logic Lanjut atau Menang
	if sampah_terkumpul >= target_sampah:
		menang()
	else:
		await get_tree().create_timer(0.5).timeout
		munculkan_sampah()

# Update Skor
func _update_ui():
	label_score.text = "SKOR: " + str(Global.score_bawaan)
	label_target.text = "TARGET: " + str(sampah_terkumpul) + " / " + str(target_sampah)

func menang():
	label_target.text = "SELESAI!"
	
	if level_minigame == 3:
		# Buka achievement Sahabat Tony
		Global.achieve_sahabat_tony = true
		
		# 2. Cek apakah skornya tembus 20.000
		if Global.score_bawaan >= 20000:
			Global.achieve_master_pemilah = true
	
	await get_tree().create_timer(1.5).timeout
	TransitionLayer.change_scene(next_scene)
