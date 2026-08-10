extends PanelContainer

signal edukasi_selesai 

@onready var judul_edukasi = $VBoxContainer/JudulEdukasi
@onready var teks_edukasi = $VBoxContainer/TabContainer/Halaman1/TeksEdukasi
@onready var teks_scroll = $VBoxContainer/TabContainer/Halaman2/TeksScroll
@onready var grid_gambar = $VBoxContainer/TabContainer/Halaman2/ScrollContainer/GridGambar
@onready var tab_edukasi = $VBoxContainer/TabContainer
@onready var tombol_sebelumnya = $VBoxContainer/WadahTombol/TombolSebelumnya
@onready var tombol_selanjutnya = $VBoxContainer/WadahTombol/TombolSelanjutnya
@onready var tombol_paham = $VBoxContainer/WadahTombol/TombolPaham

func _ready():
	# Sambungkan tombol
	tombol_sebelumnya.pressed.connect(_on_tombol_sebelumnya_pressed)
	tombol_selanjutnya.pressed.connect(_on_tombol_selanjutnya_pressed)
	tombol_paham.pressed.connect(_on_tombol_paham_pressed)

# Panggil di LevelSpesialRoot
func mulai_edukasi(level_berapa: int, arr_organik: Array, arr_anorganik: Array, arr_b3: Array):
	var judul = ""
	var teks = ""
	var teks_halaman2 = ""
	var database_gambar = []
	
	if level_berapa == 1:
		judul = "MENGENAL SAMPAH ORGANIK"
		teks = "Sampah organik adalah material buangan yang sangat mudah mengalami proses pembusukan dan penguraian secara alami. \n\nBiasanya tong sampah yang dikhususkan untuk menampung sampah organik berwarna hijau.\n\nContoh: Sisa tumbuhan, daun kering, bangkai hewan."
		teks_halaman2 = "Berikut adalah beberapa contoh gambar dari Sampah Organik:"
		database_gambar = arr_organik
	elif level_berapa == 2:
		judul = "MENGENAL SAMPAH ANORGANIK"
		teks = "Sampah anorganik adalah kelompok material buangan yang sangat sulit atau bahkan tidak bisa terurai melalui proses alamiah. \n\nBiasanya tong sampah yang dikhususkan untuk menampung sampah organik berwarna kuning.\n\nContoh: Plastik, kaleng, botol kaca."
		teks_halaman2 = "Berikut adalah beberapa contoh gambar dari Sampah Anorganik:"
		database_gambar = arr_anorganik
	elif level_berapa == 3:
		judul = "MENGENAL SAMPAH B3"
		teks = "Sampah B3 adalah kategori sampah yang memiliki potensi paling tinggi untuk merusak lingkugan maupun kesehatan, bila dicampur dengan sampah biasa.\n\nBiasanya tong sampah yang dikhususkan untuk menampung sampah organik berwarna merah.\n\nContoh: Baterai, lampu, Wadah Pembasmi Serangga, Wadah Pembersih Pakaian."
		teks_halaman2 = "Berikut adalah beberapa contoh gambar dari Sampah B3 (Bahan Berbahaya dan Beracun):"
		database_gambar = arr_b3
	
	# Tempel teks sesuai levelnya
	judul_edukasi.text = judul
	teks_edukasi.bbcode_enabled = true
	teks_edukasi.text = "[fill]" + teks + "[/fill]"
	teks_scroll.text = teks_halaman2
	
	# Hapus gambar lama lalu masukkan gambar baru
	for child in grid_gambar.get_children():
		child.queue_free()
		
	for gambar in database_gambar:
		var rect = TextureRect.new()
		rect.texture = gambar
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.custom_minimum_size = Vector2(400, 400) 
		grid_gambar.add_child(rect)

	# Buka Halaman 1 dan Munculkan Panel
	tab_edukasi.current_tab = 0
	_update_tombol_halaman()
	show()

func _update_tombol_halaman():
	var max_hal = tab_edukasi.get_tab_count() - 1
	var hal_sekarang = tab_edukasi.current_tab
	
	tombol_sebelumnya.visible = (hal_sekarang > 0)
	tombol_selanjutnya.visible = (hal_sekarang < max_hal)
	tombol_paham.visible = (hal_sekarang == max_hal)

func _on_tombol_sebelumnya_pressed():
	AudioGlobal.get_node("SfxKlik").play()
	tab_edukasi.current_tab -= 1
	_update_tombol_halaman()

func _on_tombol_selanjutnya_pressed():
	AudioGlobal.get_node("SfxKlik").play()
	tab_edukasi.current_tab += 1
	_update_tombol_halaman()

func _on_tombol_paham_pressed():
	AudioGlobal.get_node("SfxKlik").play()
	hide()
	# Beri sinyal edukasi selesai
	edukasi_selesai.emit()
