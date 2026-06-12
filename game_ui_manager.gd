# game_ui_manager.gd
# Manajer UI/UX Gameplay Global (Modular & Siap Pakai)
# Programmer tinggal memanggil fungsi-fungsi di bawah ini dari logika game mereka.

extends CanvasLayer

# Warna Aksen (Konsisten dengan tema game)
const EMAS_LOGO = Color("#C8943A")
const MERAH_AKTIF = Color("#DC2626")
const HITAM_SEMI = Color(0.04, 0.02, 0.01, 0.95)

# Referensi Node Anak (Akan otomatis terhubung saat scene siap)
@onready var hud_panel = $HUDPanel
@onready var hp_bar = $HUDPanel/HBox/HPBar
@onready var score_label = $HUDPanel/HBox/ScoreLabel
@onready var ammo_label = $HUDPanel/HBox/AmmoLabel

@onready var pause_panel = $PausePanel
@onready var game_over_panel = $GameOverPanel
@onready var game_over_score = $GameOverPanel/Box/ScoreVal

@onready var victory_panel = $VictoryPanel
@onready var victory_score = $VictoryPanel/Box/ScoreVal
@onready var victory_stars = $VictoryPanel/Box/StarsVal

func _ready():
	# Sembunyikan semua panel overlay saat game dimulai
	pause_panel.visible = false
	game_over_panel.visible = false
	victory_panel.visible = false
	hud_panel.visible = true
	
	# Setup styling awal tombol-tombol overlay
	_setup_button_styles()

func _input(event):
	# Deteksi tombol ESC untuk memicu jeda game (Pause Menu)
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		if not game_over_panel.visible and not victory_panel.visible:
			_toggle_pause()

# ==========================================
# 🟢 API PENGENDALI HUD (UNTUK PROGRAMMER)
# ==========================================

## Fungsi untuk memperbarui bar darah (HP) pemain (nilai 0 - 100)
func update_hp(val: float):
	if is_instance_valid(hp_bar):
		var t = create_tween()
		t.tween_property(hp_bar, "value", clampf(val, 0.0, 100.0), 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

## Fungsi untuk memperbarui jumlah skor permainan
func update_score(score: int):
	if is_instance_valid(score_label):
		score_label.text = "SCORE: " + str(score)

## Fungsi untuk memperbarui jumlah amunisi senjata
func update_ammo(current: int, reserve: int):
	if is_instance_valid(ammo_label):
		ammo_label.text = "AMMO: %d/%d" % [current, reserve]

# ==========================================
# 🟢 API PENGENDALI OVERLAY (UNTUK PROGRAMMER)
# ==========================================

## Menampilkan / Menyembunyikan Pause Menu secara manual
func show_pause_menu(show: bool):
	pause_panel.visible = show
	get_tree().paused = show # Pause seluruh physics/proses game
	if show:
		# Posisikan panel settings agar fresh
		var settings = pause_panel.get_node_or_null("Box/SettingsMenu")
		if settings and settings.has_method("_siapkan_gaya_ui"):
			settings._siapkan_gaya_ui()

## Menampilkan Game Over Screen
func show_game_over(final_score: int):
	get_tree().paused = true
	hud_panel.visible = false
	if is_instance_valid(game_over_score):
		game_over_score.text = str(final_score)
	game_over_panel.modulate.a = 0.0
	game_over_panel.visible = true
	create_tween().tween_property(game_over_panel, "modulate:a", 1.0, 0.35)

## Menampilkan Victory / Stage Clear Screen
func show_victory(final_score: int, stars: int):
	get_tree().paused = true
	hud_panel.visible = false
	if is_instance_valid(victory_score):
		victory_score.text = str(final_score)
	if is_instance_valid(victory_stars):
		var star_str = ""
		for i in range(clamp(stars, 0, 3)): star_str += "★"
		for i in range(3 - clamp(stars, 0, 3)): star_str += "☆"
		victory_stars.text = star_str
		
	victory_panel.modulate.a = 0.0
	victory_panel.visible = true
	create_tween().tween_property(victory_panel, "modulate:a", 1.0, 0.35)

# ==========================================
# 📂 LOGIKA INTERNAL & TOMBOL
# ==========================================

func _toggle_pause():
	show_pause_menu(not pause_panel.visible)

func _setup_button_styles():
	var btn_font = SystemFont.new()
	btn_font.font_names = ["Arial Black", "Segoe UI"]
	btn_font.font_weight = 800

	# Sambungkan aksi tombol pada panel jeda
	var r_btn = pause_panel.get_node_or_null("Box/ResumeBtn") as Button
	if r_btn:
		r_btn.pressed.connect(func(): show_pause_menu(false))
	
	var q_btn = pause_panel.get_node_or_null("Box/QuitBtn") as Button
	if q_btn:
		q_btn.pressed.connect(func():
			get_tree().paused = false
			get_tree().change_scene_to_file("res://main_menu.tscn")
		)

	# Sambungkan aksi tombol pada game over
	var retry_go = game_over_panel.get_node_or_null("Box/RetryBtn") as Button
	if retry_go:
		retry_go.pressed.connect(func():
			get_tree().paused = false
			get_tree().reload_current_scene()
		)
	
	var exit_go = game_over_panel.get_node_or_null("Box/ExitBtn") as Button
	if exit_go:
		exit_go.pressed.connect(func():
			get_tree().paused = false
			get_tree().change_scene_to_file("res://main_menu.tscn")
		)

	# Sambungkan aksi tombol pada kemenangan
	var next_vic = victory_panel.get_node_or_null("Box/NextBtn") as Button
	if next_vic:
		next_vic.pressed.connect(func():
			get_tree().paused = false
			# TODO: Programmer tinggal mengganti scene level berikutnya di sini
			get_tree().reload_current_scene() 
		)
	
	var exit_vic = victory_panel.get_node_or_null("Box/ExitBtn") as Button
	if exit_vic:
		exit_vic.pressed.connect(func():
			get_tree().paused = false
			get_tree().change_scene_to_file("res://main_menu.tscn")
		)
