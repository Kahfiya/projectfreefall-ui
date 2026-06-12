# settings_menu.gd
# logika menu pengaturan (Audio & Video)
# dipisah biar main_menu.gd gak kepanjangan

extends VBoxContainer

# konstanta warna dari menu utama (biar serasi)
const EMAS_LOGO = Color("#C8943A")
const MERAH_AKTIF = Color("#DC2626")
const COKLAT_KARAT = Color("#8B4513")

# path node anak
@onready var master_slider = $MasterRow/Slider
@onready var master_label = $MasterRow/ValueLabel
@onready var music_slider = $MusicRow/Slider
@onready var music_label = $MusicRow/ValueLabel
@onready var sfx_slider = $SFXRow/Slider
@onready var sfx_label = $SFXRow/ValueLabel

@onready var res_option = $ResolutionRow/Option
@onready var mode_option = $DisplayModeRow/Option
@onready var vsync_option = $VSyncRow/Option

# daftar resolusi yang didukung
const RESOLUSI_OPSI = ["1920 x 1080", "1600 x 900", "1280 x 720"]

func _ready():
	_siapkan_gaya_ui()
	_siapkan_audio()
	_siapkan_video()

func _set_hover_state(is_hover):
	var main = get_tree().current_scene
	if is_instance_valid(main) and "mouse_on_btn" in main:
		main.mouse_on_btn = is_hover

func _siapkan_gaya_ui():
	var main = get_tree().current_scene
	var sf = main.sf if (is_instance_valid(main) and "sf" in main) else 1.0

	# buat texture lingkaran untuk grabber slider secara dinamis
	var grabber_tex = _buat_tek_lingkaran(int(8 * sf), EMAS_LOGO)
	var grabber_hover_tex = _buat_tek_lingkaran(int(10 * sf), MERAH_AKTIF)

	var style_track = StyleBoxFlat.new()
	style_track.bg_color = Color(0.12, 0.08, 0.05, 0.8)
	style_track.expand_margin_top = int(3 * sf)
	style_track.expand_margin_bottom = int(3 * sf)
	style_track.border_width_left = int(1 * sf)
	style_track.border_width_top = int(1 * sf)
	style_track.border_width_right = int(1 * sf)
	style_track.border_width_bottom = int(1 * sf)
	style_track.border_color = COKLAT_KARAT

	var style_highlight = StyleBoxFlat.new()
	style_highlight.bg_color = EMAS_LOGO
	style_highlight.expand_margin_top = int(3 * sf)
	style_highlight.expand_margin_bottom = int(3 * sf)

	var style_opt = StyleBoxFlat.new()
	style_opt.bg_color = Color(0.08, 0.04, 0.02, 0.9)
	style_opt.border_width_left = int(2 * sf)
	style_opt.border_width_top = int(2 * sf)
	style_opt.border_width_right = int(2 * sf)
	style_opt.border_width_bottom = int(2 * sf)
	style_opt.border_color = COKLAT_KARAT
	style_opt.content_margin_left = int(15 * sf)
	style_opt.content_margin_right = int(15 * sf)

	var style_opt_hover = style_opt.duplicate()
	style_opt_hover.border_color = MERAH_AKTIF

	var font = SystemFont.new()
	font.font_names = ["Segoe UI", "Arial"]

	# terapkan gaya ke semua kontrol audio
	for s_row in [master_slider, music_slider, sfx_slider]:
		s_row.add_theme_icon_override("grabber", grabber_tex)
		s_row.add_theme_icon_override("grabber_highlight", grabber_hover_tex)
		s_row.add_theme_stylebox_override("slider", style_track)
		s_row.add_theme_stylebox_override("grabber_area", style_highlight)
		s_row.add_theme_stylebox_override("grabber_area_highlight", style_highlight)
		s_row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		s_row.mouse_entered.connect(func(): _set_hover_state(true))
		s_row.mouse_exited.connect(func(): _set_hover_state(false))

	# terapkan gaya ke dropdown video
	for opt in [res_option, mode_option, vsync_option]:
		opt.add_theme_font_override("font", font)
		opt.add_theme_font_size_override("font_size", int(18 * sf))
		opt.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
		opt.add_theme_color_override("font_hover_color", Color.WHITE)
		opt.add_theme_stylebox_override("normal", style_opt)
		opt.add_theme_stylebox_override("hover", style_opt_hover)
		opt.add_theme_stylebox_override("pressed", style_opt_hover)
		opt.add_theme_stylebox_override("focus", style_opt_hover)
		opt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		opt.mouse_entered.connect(func(): _set_hover_state(true))
		opt.mouse_exited.connect(func(): _set_hover_state(false))

	# === Perbaikan Skala Layout Dinamis ===
	self.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	self.add_theme_constant_override("separation", int(15 * sf))
	
	var header_font = SystemFont.new()
	header_font.font_names = ["Segoe UI", "Arial"]
	header_font.font_weight = 700

	if has_node("AudioHeader"):
		$AudioHeader.add_theme_font_override("font", header_font)
		$AudioHeader.add_theme_font_size_override("font_size", int(24 * sf))
	if has_node("VideoHeader"):
		$VideoHeader.add_theme_font_override("font", header_font)
		$VideoHeader.add_theme_font_size_override("font_size", int(24 * sf))
	if has_node("Spacer"):
		$Spacer.custom_minimum_size.y = 10 * sf

	for row in [$MasterRow, $MusicRow, $SFXRow, $ResolutionRow, $DisplayModeRow, $VSyncRow]:
		if not is_instance_valid(row): continue
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if row.get_child_count() > 0:
			var lbl = row.get_child(0) as Label
			if lbl:
				lbl.custom_minimum_size.x = 220 * sf
				lbl.add_theme_font_override("font", font)
				lbl.add_theme_font_size_override("font_size", int(18 * sf))
		if row.get_child_count() > 1:
			var ctrl = row.get_child(1) as Control
			if ctrl:
				ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ctrl.custom_minimum_size.x = 350 * sf
				ctrl.custom_minimum_size.y = (30 * sf) if ctrl is HSlider else (40 * sf)
		if row.get_child_count() > 2:
			var val_lbl = row.get_child(2) as Label
			if val_lbl:
				val_lbl.custom_minimum_size.x = 80 * sf
				val_lbl.add_theme_font_override("font", font)
				val_lbl.add_theme_font_size_override("font_size", int(18 * sf))

func _buat_tek_lingkaran(radius, color):
	var img = Image.create(radius * 2, radius * 2, false, Image.FORMAT_RGBA8)
	for y in radius * 2:
		for x in radius * 2:
			var dist = Vector2(x - radius, y - radius).length()
			if dist <= radius:
				img.set_pixel(x, y, color)
			else:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)

func _siapkan_audio():
	var set_up_slider = func(slider, label, bus_name):
		var bus_idx = AudioServer.get_bus_index(bus_name)
		var val = 80.0
		if bus_idx != -1:
			val = db_to_linear(AudioServer.get_bus_volume_db(bus_idx)) * 100.0
		slider.value = val
		label.text = str(int(val)) + "%"
		
		slider.value_changed.connect(func(v):
			label.text = str(int(v)) + "%"
			if bus_idx != -1:
				AudioServer.set_bus_volume_db(bus_idx, linear_to_db(v / 100.0))
			var main = get_tree().current_scene
			if is_instance_valid(main) and main.has_method("play_click_mech"):
				main.play_click_mech()
		)

	set_up_slider.call(master_slider, master_label, "Master")
	set_up_slider.call(music_slider, music_label, "Music")
	set_up_slider.call(sfx_slider, sfx_label, "SFX")

func _siapkan_video():
	# 1. Resolusi
	for r in RESOLUSI_OPSI:
		res_option.add_item(r)
	
	# Mendeteksi ukuran jendela fisik asli, bukan viewport internal
	var cur_sz = DisplayServer.window_get_size()
	var def_res_idx = 0
	for i in RESOLUSI_OPSI.size():
		var p = RESOLUSI_OPSI[i].split(" x ")
		if int(p[0]) == cur_sz.x and int(p[1]) == cur_sz.y:
			def_res_idx = i
			break
	res_option.selected = def_res_idx
	
	res_option.item_selected.connect(func(idx):
		var p = RESOLUSI_OPSI[idx].split(" x ")
		var w = int(p[0])
		var h = int(p[1])
		
		# Jika sedang Fullscreen, pindahkan otomatis ke Windowed agar perubahan ukuran langsung terlihat
		var cur_m = DisplayServer.window_get_mode()
		if cur_m == DisplayServer.WINDOW_MODE_FULLSCREEN or cur_m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			mode_option.selected = 0 # Update status dropdown ke "Windowed"
			await get_tree().process_frame
			
		DisplayServer.window_set_size(Vector2i(w, h))
		# Tengahkan jendela di monitor
		var screen = DisplayServer.window_get_current_screen()
		var s_rect = DisplayServer.screen_get_usable_rect(screen)
		DisplayServer.window_set_position(s_rect.position + (s_rect.size - Vector2i(w, h)) / 2)
		_play_sfx()
	)

	# 2. Mode Jendela
	mode_option.add_item("Windowed")
	mode_option.add_item("Fullscreen")
	var cur_mode = DisplayServer.window_get_mode()
	mode_option.selected = 1 if (cur_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or cur_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN) else 0
	
	mode_option.item_selected.connect(func(idx):
		if idx == 0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			await get_tree().process_frame
			# Atur ukuran dan posisi jendela setelah berganti ke mode windowed
			var res_idx = res_option.selected
			var p = RESOLUSI_OPSI[res_idx].split(" x ")
			var w = int(p[0])
			var h = int(p[1])
			DisplayServer.window_set_size(Vector2i(w, h))
			var screen = DisplayServer.window_get_current_screen()
			var s_rect = DisplayServer.screen_get_usable_rect(screen)
			DisplayServer.window_set_position(s_rect.position + (s_rect.size - Vector2i(w, h)) / 2)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_play_sfx()
	)

	# 3. VSync
	vsync_option.add_item("Disabled")
	vsync_option.add_item("Enabled")
	vsync_option.selected = 1 if DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED else 0
	vsync_option.item_selected.connect(func(idx):
		if idx == 0:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		else:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		_play_sfx()
	)

func _play_sfx():
	var main = get_tree().current_scene
	if is_instance_valid(main) and main.has_method("play_click_mech"):
		main.play_click_mech()
