# proyek free fall main menu - modular controller
# logika utama buat alur booting, navigasi menu, partikel, & parallax
# semua node di-load langsung dari scene tree visual (main_menu.tscn)

extends Control

#warna menu utama
const COKLAT_KARAT = Color("#8B4513")
const KUNING_PASIR = Color("#C4A35A")
const MERAH_UTAMA = Color("#B91C1C")
const MERAH_AKTIF = Color("#DC2626") # pas hover/pencet
const MERAH_GELAP = Color("#7F1D1D")
const HITAM_SEMI = Color("#1A1209") # bayangan tipis
const TEKS_KORAN = Color("#F5E6D0")
const CYAN_AKSEN = Color("#5EEAD4")
const EMAS_LOGO = Color("#C8943A")
const HITAM_TOTAL = Color("#0A0A0A")

# setingan tombol menu
const JUDUL_TOMBOL = ["NEW GAME", "CONTINUE", "SETTINGS", "CREDITS", "EXIT"]
const SIZE_BOX = Vector2(500, 90)
const MIRING_BOX = 55.0
const GAP_TOMBOL = 20.0

# koordinat polygon buat selector
const TITIK_PAKU = [
	Vector2(-62, -12), Vector2(-25, -44), Vector2(19, -19),
	Vector2(81, 0),
	Vector2(12, 25), Vector2(-19, 50), Vector2(-44, 19), Vector2(-31, 0)
]
const TITIK_PISAU = [
	Vector2(-69, -10), Vector2(6, -31), Vector2(19, -12),
	Vector2(94, 0),
	Vector2(12, 19), Vector2(0, 38), Vector2(-50, 12), Vector2(-38, 0)
]
const TITIK_API = [
	Vector2(-75, -31), Vector2(-12, -62), Vector2(25, -25),
	Vector2(106, 0),
	Vector2(19, 38), Vector2(-6, 75), Vector2(-56, 25), Vector2(-44, 0)
]

# setingan trail
const MAX_TRAIL = 3
const JEDA_BAYANGAN = 0.06
const ALPHAS = [0.55, 0.32, 0.14]

# delay ngetik text
const SPEED_KETIK = 0.08
const DELAY_ANTAR_HURUF = 0.015

var sf = 1.0 # faktor skala (diitung pas ready)
var cur_idx = 0
var locked = true
var is_booted = false
var m_offset = Vector2.ZERO
var menu_start_pos = Vector2.ZERO
var t_shader = 0.0
var cur_shape = "nail"
var idle_timer = 0.0
var logo_glitch_timer = 0.0
var logo_glitch_interval = 10.0
var dust_timer = 0.0
var dust_count = 0
var skip_boot = false
var tw_boot = null
var tw_pulse = null
var tw_breath = null
var tw_line = null

# State buat tiap tombol (5 tombol)
var item_scales = [1.0, 1.0, 1.0, 1.0, 1.0]
var item_leans = [0.0, 0.0, 0.0, 0.0, 0.0]
var item_positions = []
var item_active = [false, false, false, false, false]

var line_prog = 0.0
var line_alpha = 0.55
var list_partikel = []
var is_logo_glitching = false
var logo_glitch_offset = Vector2.ZERO
var logo_x_orig = 0.0

var ribbon_time = 0.0
var pulse_val = 0.0

var cur_mouse_pos = Vector2.ZERO
var mouse_on_btn = false

var trail_positions = []
var trail_timers = []

var text_prog = [0.0, 0.0, 0.0, 0.0, 0.0]
var text_active = [false, false, false, false, false]

var ab_dist = 0.0
var ab_dir = Vector2(1.0, 0.0)

# Daftar file audio SFX (Programmer tinggal mengganti path berkas suara di bawah ini)
const SFX_LIST = {
	"boot_rumble": "res://jumping_pad/pad_jump.wav",      # Suara gemuruh booting awal
	"logo_lock": "res://jumping_pad/pad_jump.wav",        # Suara logo mengunci posisi
	"impact_wood": "res://jumping_pad/pad_jump.wav",      # Suara benturan kayu
	"impact_metal": "res://jumping_pad/pad_jump.wav",     # Suara benturan besi
	"click_mechanical": "res://jumping_pad/pad_jump.wav",  # Suara klik mekanis
	"paper_tear": "res://jumping_pad/pad_jump.wav",       # Suara sobekan kertas
	"selector_awaken": "res://jumping_pad/pad_jump.wav",   # Suara bangkitnya selector
	"charge_build": "res://jumping_pad/pad_jump.wav",      # Suara daya menumpuk (charge)
	"heavy_slam": "res://jumping_pad/pad_jump.wav",        # Suara bantingan keras
	"debris_scatter": "res://jumping_pad/pad_jump.wav"     # Suara serpihan kayu/besi berhamburan
}

# Nodes (di-bind langsung dari scene tree visual)
@onready var sfx_player = $sfx_player
@onready var bgm_player = $bgm_player
@onready var bg_img = $bg_img
@onready var v_layer = $v_layer
@onready var n_layer = $n_layer
@onready var s_layer = $s_layer
@onready var red_flash = $red_flash
@onready var logo_box = $logo_box
@onready var logo_node = $logo_box/logo_node
@onready var menu_box = $menu_box
@onready var laser_line = $laser_line
@onready var ghost_sel = $ghost_sel
@onready var main_sel = $main_sel
@onready var ab_layer = $ab_layer
@onready var p_container = $p_container
@onready var o_panel = $o_panel
@onready var custom_pointer = $custom_pointer

var item_nodes = []
var label_nodes = []
var num_nodes = []
var trail_nodes = []

func _ready():
	Engine.max_fps = 60
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	_populate_nodes_from_tree()
	_recalc_scaling()
	
	menu_start_pos = Vector2(100, 480) * sf
	_setup_materials()
	_populate_ui()
	
	get_viewport().size_changed.connect(_on_resize)
	for i in 5:
		item_positions.append(_get_target_pos(i))
		
	_do_boot_anim()
	
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	cur_mouse_pos = get_global_mouse_position()

func _populate_nodes_from_tree():
	for i in 5:
		var btn = menu_box.get_node("Button_%d" % i)
		item_nodes.append(btn)
		label_nodes.append(btn.get_node("TextLabel"))
		num_nodes.append(btn.get_node("NumLabel"))

	for i in MAX_TRAIL:
		trail_nodes.append(get_node("Trail_%d" % i))

func _setup_materials():
	# inisialisasi parameter shader material di scene tree
	bg_img.material.set_shader_parameter("res_layar", get_viewport().size)
	bg_img.material.set_shader_parameter("arah_mouse", Vector2.ZERO)
	bg_img.material.set_shader_parameter("waktu_aktif", 0.0)

	v_layer.material.set_shader_parameter("intensity", 0.65)
	n_layer.material.set_shader_parameter("intensity", 0.12)
	s_layer.material.set_shader_parameter("intensity", 0.08)
	ab_layer.material.set_shader_parameter("aberasi_jarak", 0.0)
	logo_node.material.set_shader_parameter("speed_kilat", 1.25)

func _populate_ui():
	# Keterangan: Pemuatan audio statis dihapus agar programmer bisa memasukkan berkas audio
	# secara dinamis melalui konstanta SFX_LIST di atas. sfx_player diisi saat play_sfx dipanggil.
	
	# setup teks tombol awal
	var btn_font = SystemFont.new()
	btn_font.font_names = ["Arial Black", "Impact", "Arial"]
	btn_font.font_weight = 900
	
	var num_font = SystemFont.new()
	num_font.font_names = ["Arial Black", "Impact", "Arial"]
	num_font.font_weight = 900

	for i in 5:
		var lbl = label_nodes[i]
		if is_instance_valid(lbl):
			lbl.text = ""
			lbl.add_theme_font_override("normal_font", btn_font)
			lbl.add_theme_font_size_override("normal_font_size", int(48 * sf))
			lbl.add_theme_constant_override("outline_size", int(4 * sf))
			lbl.add_theme_color_override("font_outline_color", Color(HITAM_TOTAL, 0.8))
			lbl.size = Vector2(SIZE_BOX.x, SIZE_BOX.y) * sf
			# Teks diposisikan agak ke kanan karena nomor ada di kirinya
			lbl.position = Vector2(140 * sf, 15 * sf)
		
		var num_lbl = num_nodes[i]
		if is_instance_valid(num_lbl):
			num_lbl.text = "0%d" % (i + 1)
			num_lbl.add_theme_font_override("font", num_font)
			num_lbl.add_theme_font_size_override("font_size", int(56 * sf))
			num_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 1))
			num_lbl.modulate = Color(1, 1, 1, 0.2) # Sedikit transparan saat idle
			# Posisi angka di kiri layaknya bullet/prefix
			num_lbl.position = Vector2(30 * sf, 6 * sf)

	# setup node selector awal
	if is_instance_valid(main_sel):
		main_sel.color = MERAH_AKTIF
		var nail_pts = _get_shape_points("nail")
		main_sel.polygon = nail_pts
		var ot = main_sel.get_node_or_null("Outline") as Line2D
		if ot:
			ot.width = 2.0 * sf
			ot.default_color = Color(TEKS_KORAN, 0.8)
			ot.antialiased = true
			ot.closed = true
			ot.points = nail_pts

	if is_instance_valid(ghost_sel):
		ghost_sel.color = MERAH_GELAP
		ghost_sel.polygon = _get_shape_points("nail")

	for i in trail_nodes.size():
		if is_instance_valid(trail_nodes[i]):
			trail_nodes[i].color = MERAH_GELAP
			trail_nodes[i].polygon = _get_shape_points("nail")

	# setup custom pointer visual
	if is_instance_valid(custom_pointer):
		var r = custom_pointer.get_node_or_null("Ring") as Line2D
		if r:
			r.width = 2.0 * sf
			r.default_color = EMAS_LOGO
			r.closed = true
			r.antialiased = true
			var or_size = 12.0
			r.points = PackedVector2Array([
				Vector2(-or_size, 0) * sf,
				Vector2(0, -or_size) * sf,
				Vector2(or_size, 0) * sf,
				Vector2(0, or_size) * sf
			])
		var d = custom_pointer.get_node_or_null("Dot") as Polygon2D
		if d:
			d.color = Color.WHITE
			var dot_size = 2.0
			d.polygon = PackedVector2Array([
				Vector2(-dot_size, -dot_size) * sf,
				Vector2(dot_size, -dot_size) * sf,
				Vector2(dot_size, dot_size) * sf,
				Vector2(-dot_size, dot_size) * sf
			])
		for i in range(4):
			var tk = custom_pointer.get_node_or_null("Tick_%d" % i) as Line2D
			if tk:
				tk.width = 2.0 * sf
				tk.default_color = EMAS_LOGO
				tk.antialiased = true

func _on_resize():
	_recalc_scaling()
	queue_redraw()

func _process(delta):
	t_shader += delta

	# update parameter material shader tiap frame
	if bg_img.material:
		bg_img.material.set_shader_parameter("waktu_aktif", t_shader)
		bg_img.material.set_shader_parameter("arah_mouse", get_global_mouse_position())
	if n_layer.material:
		n_layer.material.set_shader_parameter("waktu_aktif", t_shader)
	if s_layer.material:
		s_layer.material.set_shader_parameter("waktu_aktif", t_shader)
	if logo_node.material:
		logo_node.material.set_shader_parameter("waktu_aktif", t_shader)
	
	if ab_dist > 0.0:
		if is_instance_valid(ab_layer) and not ab_layer.visible:
			ab_layer.visible = true
		ab_dist = max(0.0, ab_dist - delta * 12.0)
		if ab_layer.material:
			ab_layer.material.set_shader_parameter("aberasi_jarak", ab_dist)
	else:
		if is_instance_valid(ab_layer) and ab_layer.visible:
			ab_layer.visible = false

	# animasi
	ribbon_time += delta * 1.5
	pulse_val = (sin(t_shader * 4.0) + 1.0) * 0.5

	_update_parallax_eff(delta)
	_move_particles(delta)
	_run_typewriter(delta)
	_update_selector_trail(delta)
	_refresh_button_boards(delta)

	cur_mouse_pos = cur_mouse_pos.lerp(get_global_mouse_position(), clampf(delta / 0.02, 0.0, 1.0))

	# logic idle & glitch
	if is_booted and not locked:
		idle_timer += delta
		dust_timer += delta
		var sp_int = randf_range(1.5, 2.5)
		if dust_timer >= sp_int:
			dust_timer = 0.0
			if dust_count < 15:
				_spawn_ambient_dust()

		logo_glitch_timer += delta
		if logo_glitch_timer >= logo_glitch_interval:
			logo_glitch_timer = 0.0
			logo_glitch_interval = randf_range(8.0, 14.0)
			_trigger_logo_glitch()

	queue_redraw()
	
	# update kursor kustom
	if is_instance_valid(custom_pointer):
		custom_pointer.position = cur_mouse_pos
		var r = custom_pointer.get_node_or_null("Ring") as Line2D
		if r:
			r.rotation += delta * 2.0
			var c = MERAH_AKTIF if mouse_on_btn else EMAS_LOGO
			c.a = 0.8 + 0.2 * sin(t_shader * 8.0)
			r.default_color = c
			r.width = 2.0 * sf
			
			var d = custom_pointer.get_node_or_null("Dot") as Polygon2D
			if d: d.color = Color(1.0, 1.0, 1.0, c.a)
				
			var arm = (18.0 if mouse_on_btn else 12.0) * sf
			var gap = (6.0 if mouse_on_btn else 4.0) * sf
			var t_len = 4.0 * sf
			
			r.scale = Vector2.ONE * (arm / 12.0)
			
			for i in range(4):
				var tk = custom_pointer.get_node_or_null("Tick_%d" % i) as Line2D
				if tk:
					tk.default_color = c
					tk.width = 2.0 * sf
					var a = r.rotation + i * PI / 2.0 + PI / 4.0
					var p1 = Vector2(cos(a), sin(a)) * gap
					var p2 = Vector2(cos(a), sin(a)) * (gap + t_len)
					tk.points = PackedVector2Array([p1, p2])

func _update_parallax_eff(delta):
	var vps = get_viewport().size
	var ctr = vps / 2.0
	var m = get_global_mouse_position()
	var tgt = (m - ctr) / ctr
	m_offset = lerp(m_offset, tgt, 5.0 * delta)

	if is_instance_valid(bg_img):
		bg_img.position = m_offset * 30.0 * sf

	if is_instance_valid(menu_box):
		menu_box.position = menu_start_pos - m_offset * 12.0 * sf

func _draw():
	_render_particles()

func _refresh_button_boards(_delta):
	if item_nodes.is_empty(): return
	for i in 5:
		if not item_active[i] and not is_booted: continue
		var n = item_nodes[i]
		if not is_instance_valid(n): continue

		var is_sel = (i == cur_idx) and is_booted
		var sk = (MIRING_BOX + item_leans[i]) * sf
		var sz = SIZE_BOX * sf * item_scales[i]
		
		var c = sz * 0.5
		var p = _get_board_pts(c, sz, sk, i)
		var sh_o = Vector2(16, 16) * sf if is_sel else Vector2(10, 10) * sf

		var sh = n.get_node_or_null("Shadow") as Polygon2D
		if sh: sh.polygon = _get_board_pts(c + sh_o, sz * 1.03, sk, i)
		
		var bd = n.get_node_or_null("Board") as Polygon2D
		if bd:
			bd.polygon = p
			var b_c = MERAH_AKTIF if is_sel else Color(MERAH_GELAP, 0.9)
			var d_c = MERAH_GELAP if is_sel else Color(HITAM_TOTAL, 0.8)
			bd.vertex_colors = PackedColorArray([b_c, b_c, b_c, d_c, d_c, d_c])

func _render_particles():
	for p in list_partikel:
		var a = p.color.a * clampf(p.life / p.max_life, 0.0, 1.0)
		if p.has("rot"):
			var s = p.size * sf
			var ang = p.rot
			var pts = PackedVector2Array([
				p.pos + Vector2(cos(ang) * s, sin(ang) * s),
				p.pos + Vector2(cos(ang + 1.8) * s * 0.7, sin(ang + 1.8) * s * 0.7),
				p.pos + Vector2(cos(ang + 3.5) * s * 1.1, sin(ang + 3.5) * s * 1.1),
				p.pos + Vector2(cos(ang + 5.0) * s * 0.85, sin(ang + 5.0) * s * 0.85)
			])
			draw_colored_polygon(pts, Color(p.color, a))
		else:
			draw_circle(p.pos, p.size * sf, Color(p.color, a))

func _input(event):
	if overlay_visible:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			_close_overlay()
		return

	if not is_booted and not skip_boot:
		if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
			_skip_boot_anim()
			return

	if locked: return

	if event.is_action_pressed("ui_up"):
		_move_sel(-1)
	elif event.is_action_pressed("ui_down"):
		_move_sel(1)
	elif event.is_action_pressed("ui_accept"):
		_select_current()
	elif event is InputEventMouseMotion:
		_on_mouse_move(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_mouse_click(event.position)

func _on_mouse_move(m_pos):
	if not is_booted or locked: return
	mouse_on_btn = false
	for i in 5:
		if not is_instance_valid(item_nodes[i]): continue
		if _get_btn_rect(i).has_point(m_pos):
			mouse_on_btn = true
			if cur_idx != i:
				cur_idx = i
				_change_sel_shape("knife")
				_update_menu_visuals(false)
			return

func _on_mouse_click(m_pos):
	if not is_booted or locked: return
	for i in 5:
		if not is_instance_valid(item_nodes[i]): continue
		if _get_btn_rect(i).has_point(m_pos):
			cur_idx = i
			_update_menu_visuals(true)
			_select_current()
			return

func _get_btn_rect(i):
	var pos = menu_box.position + item_nodes[i].position
	return Rect2(pos - Vector2(MIRING_BOX * sf, 0),
		SIZE_BOX * sf + Vector2(MIRING_BOX * sf * 2, 0))

func _skip_boot_anim():
	skip_boot = true
	if tw_boot and tw_boot.is_valid(): tw_boot.kill()
	for i in 5:
		if is_instance_valid(item_nodes[i]):
			item_nodes[i].position = _get_target_pos(i)
			item_nodes[i].modulate.a = 1.0
			item_active[i] = true
	red_flash.modulate.a = 0.0
	if is_instance_valid(red_flash): red_flash.visible = false
	v_layer.modulate.a = 0.65
	n_layer.modulate.a = 0.12
	logo_box.modulate.a = 1.0
	logo_box.position.y = 10.0 * sf
	line_prog = 1.0
	_finalize_boot()

func _do_boot_anim():
	locked = true
	red_flash.color = HITAM_TOTAL
	red_flash.modulate.a = 1.0
	red_flash.visible = true

	for i in item_nodes.size():
		var n = item_nodes[i]
		if is_instance_valid(n):
			n.position = Vector2(-400 * sf, _get_target_pos(i).y)
			n.modulate.a = 0.0

	main_sel.modulate.a = 0.0
	ghost_sel.modulate.a = 0.0
	logo_box.modulate.a = 0.0
	logo_box.position.y = (10 - 30) * sf
	v_layer.modulate.a = 0.0
	n_layer.modulate.a = 0.0
	line_prog = 0.0
	if is_instance_valid(custom_pointer): custom_pointer.visible = false

	play_boot_sfx()

	tw_boot = create_tween().set_parallel(false)
	tw_boot.tween_property(red_flash, "modulate:a", 0.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_boot.tween_callback(play_bgm)

	var t_post = create_tween().set_parallel(true)
	t_post.tween_property(v_layer, "modulate:a", 0.65, 0.6).set_delay(0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t_post.tween_property(n_layer, "modulate:a", 0.12, 0.4).set_delay(0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tw_boot.tween_property(logo_box, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw_boot.tween_property(logo_box, "position:y", 10.0 * sf, 0.4).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw_boot.tween_callback(play_logo_lock)
	tw_boot.tween_callback(_on_logo_lock)
	tw_boot.tween_callback(_start_glitch_loop)
	tw_boot.tween_interval(0.35)

	tw_boot.tween_callback(func(): _spawn_item(0))
	tw_boot.tween_interval(0.12)
	tw_boot.tween_callback(func(): _spawn_item(1))
	tw_boot.tween_interval(0.12)
	tw_boot.tween_callback(func(): _spawn_item(2))
	tw_boot.tween_interval(0.12)
	tw_boot.tween_callback(func(): _spawn_item(3))
	tw_boot.tween_interval(0.12)
	tw_boot.tween_callback(func(): _spawn_item(4))
	tw_boot.tween_interval(0.6)

	tw_boot.tween_callback(_show_selector)
	tw_boot.tween_interval(0.6)

	tw_boot.tween_property(self, "line_prog", 1.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_boot.tween_callback(_finalize_boot)

func _spawn_item(i):
	if not is_instance_valid(item_nodes[i]): return
	var n = item_nodes[i]
	var target_pos = _get_target_pos(i)
	n.position = Vector2(-360 * sf, target_pos.y)
	n.modulate.a = 0.0
	item_active[i] = true

	var t = create_tween().set_parallel(true)
	t.tween_property(n, "position:x", target_pos.x, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): _start_typewriter(i)).set_delay(0.42)
	t.tween_callback(func(): _on_item_impact(i)).set_delay(0.4)

	match i:
		0: play_impact_wood()
		1: play_impact_metal()
		2: play_click_mech()
		3: play_paper_tear()
		4: play_click_mech()

func _on_item_impact(i):
	if not is_instance_valid(item_nodes[i]): return
	var pos = menu_box.position + item_nodes[i].position + SIZE_BOX * sf * 0.5
	_spawn_impact_dust(pos, 10)

func _on_logo_lock():
	if not is_instance_valid(logo_box): return
	logo_box.scale = Vector2(1.12, 1.12)
	var t = create_tween()
	t.tween_property(logo_box, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ab_dist = 5.0
	ab_dir = Vector2(1.0, 0.0)

func _start_glitch_loop():
	is_logo_glitching = true
	var t = create_tween()
	for _i in 3:
		t.tween_callback(_on_glitch)
		t.tween_interval(0.04)
		t.tween_callback(_off_glitch)
		t.tween_interval(0.06)
	t.tween_callback(_off_glitch)

func _on_glitch():
	is_logo_glitching = true
	logo_glitch_offset = Vector2(randf_range(-4, 4) * sf, 0)
	logo_box.position.x = logo_x_orig + logo_glitch_offset.x

func _off_glitch():
	is_logo_glitching = false
	logo_glitch_offset = Vector2.ZERO
	logo_box.position.x = logo_x_orig

func _trigger_logo_glitch():
	_start_glitch_loop()

func _show_selector():
	play_sel_active()
	_update_sel_pos(true)

	var t = create_tween().set_parallel(true)
	t.tween_property(main_sel, "modulate:a", 1.0, 0.3)
	t.tween_property(ghost_sel, "modulate:a", 0.85, 0.3)
	
	for i in MAX_TRAIL:
		if i < trail_nodes.size() and is_instance_valid(trail_nodes[i]):
			t.tween_property(trail_nodes[i], "modulate:a", ALPHAS[i], 0.3)

	main_sel.scale = Vector2.ZERO
	ghost_sel.scale = Vector2.ZERO
	t.tween_property(main_sel, "scale", Vector2(1.2, 1.2), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(ghost_sel, "scale", Vector2(1.2, 1.2), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var t2 = create_tween().set_parallel(true)
	t2.tween_property(main_sel, "scale", Vector2(1.0, 1.0), 0.2).set_delay(0.25).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	t2.tween_property(ghost_sel, "scale", Vector2(1.0, 1.0), 0.2).set_delay(0.25).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func _finalize_boot():
	is_booted = true
	locked = false
	logo_x_orig = logo_box.position.x
	_update_menu_visuals(true)
	_start_idle_loops()
	if is_instance_valid(custom_pointer): custom_pointer.visible = true
	if is_instance_valid(red_flash): red_flash.visible = false

func _move_sel(dir):
	idle_timer = 0.0
	cur_idx = (cur_idx + dir + 5) % 5
	_change_sel_shape("knife")
	_update_menu_visuals(false)
	play_click_mech()

func _update_menu_visuals(inst):
	for i in 5:
		if not is_instance_valid(item_nodes[i]): continue
		var n = item_nodes[i]
		var num_lbl = num_nodes[i] if i < num_nodes.size() else null
		var active = (i == cur_idx)
		var t_scale = 1.08 if active else 1.0
		var t_mod = Color(1.15, 1.15, 1.15, 1.0) if active else Color(0.85, 0.85, 0.85, 0.85)
		var t_num_mod = Color(1.0, 1.0, 1.0, 1.0) if active else Color(1.0, 1.0, 1.0, 0.15)
		var t_lean = 22.0 if active else 0.0
		var base_x = _get_target_pos(i).x
		var t_x = base_x + (14.0 * sf if active else 0.0)

		if inst:
			item_scales[i] = t_scale
			item_leans[i] = t_lean
			n.modulate = t_mod
			n.position.x = t_x
			if is_instance_valid(num_lbl): num_lbl.modulate = t_num_mod
		else:
			var d = 0.14
			var t = create_tween().set_parallel(true)
			t.tween_method(func(v): item_scales[i] = v, item_scales[i], t_scale, d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_method(func(v): item_leans[i] = v, item_leans[i], t_lean, d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(n, "modulate", t_mod, d)
			t.tween_property(n, "position:x", t_x, d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if is_instance_valid(num_lbl): t.tween_property(num_lbl, "modulate", t_num_mod, d)

	_update_sel_pos(inst)
	queue_redraw()

func _select_current():
	if locked: return
	locked = true
	idle_timer = 0.0
	_do_select_anim()

func _update_sel_pos(inst):
	if not is_instance_valid(main_sel) or item_nodes.is_empty(): return
	if not item_active[cur_idx]: return

	var n = item_nodes[cur_idx]
	if not is_instance_valid(n): return

	var tgt = menu_box.position + n.position + Vector2(-90 * sf, SIZE_BOX.y * sf * 0.5)
	var sh_tgt = tgt + Vector2(5, 5) * sf

	if inst:
		main_sel.position = tgt
		ghost_sel.position = sh_tgt
	else:
		create_tween().tween_property(main_sel, "position", tgt, 0.10).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		create_tween().tween_property(ghost_sel, "position", sh_tgt, 0.14).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func _change_sel_shape(s_name):
	if cur_shape == s_name: return
	cur_shape = s_name
	var tgt = _get_shape_points(s_name)
	_tween_poly_pts(main_sel, tgt, 0.18)
	_tween_poly_pts(ghost_sel, tgt, 0.18)

	if s_name == "flame":
		ghost_sel.position = main_sel.position + Vector2(1, 1) * sf

	var o = Vector2(5, 5) * sf if s_name == "knife" else Vector2(3, 3) * sf
	var t = create_tween()
	t.tween_property(ghost_sel, "position", main_sel.position + o, 0.1)
	t.tween_property(ghost_sel, "position", main_sel.position + Vector2(3, 3) * sf, 0.1)

func _get_shape_points(s_name):
	var r
	match s_name:
		"nail":  r = TITIK_PAKU
		"knife": r = TITIK_PISAU
		"flame": r = TITIK_API
		_:       r = TITIK_PAKU
	var p = PackedVector2Array()
	for v in r: p.append(v * sf)
	return p

func _tween_poly_pts(node, tgt, dur):
	if not is_instance_valid(node): return
	var src = node.polygon
	while src.size() < tgt.size(): src.append(src[-1] if src.size() > 0 else Vector2.ZERO)
	while tgt.size() < src.size(): tgt.append(tgt[-1] if tgt.size() > 0 else Vector2.ZERO)
	var t = create_tween()
	for i in tgt.size():
		var ii = i
		var update_pts = func(v):
			if is_instance_valid(node):
				var pl = node.polygon
				if ii < pl.size():
					pl[ii] = v
					node.polygon = pl
					if node == main_sel:
						var ot = node.get_node_or_null("Outline") as Line2D
						if ot:
							ot.points = pl
		t.parallel().tween_method(update_pts, src[i], tgt[i], dur).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func _do_select_anim():
	if not is_instance_valid(item_nodes[cur_idx]):
		locked = false
		return

	play_charge_up()
	var n = item_nodes[cur_idx]
	var i = cur_idx
	var o_rot = n.rotation if is_instance_valid(n) else 0.0
	
	var t = create_tween().set_parallel(false)
	var t1 = create_tween().set_parallel(true)
	t1.tween_method(func(v): item_scales[i] = v; queue_redraw(), item_scales[i], 0.93, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if is_instance_valid(n): t1.tween_property(n, "rotation", -0.035, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.10)
	
	t.tween_callback(play_heavy_slam)
	t.tween_callback(func():
		_change_sel_shape("flame")
		ghost_sel.position = main_sel.position + Vector2(1, 1) * sf
		if is_instance_valid(red_flash): red_flash.visible = true
	)
	
	var t2 = create_tween().set_parallel(true)
	t2.tween_method(func(v): item_scales[i] = v; queue_redraw(), 0.93, 1.18, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(n): t2.tween_property(n, "rotation", 0.05, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	t2.tween_property(red_flash, "modulate:a", 0.5, 0.06)
	t2.tween_property(red_flash, "modulate:a", 0.0, 0.08).set_delay(0.06)
	t2.tween_callback(func():
		if is_instance_valid(red_flash): red_flash.visible = false
		ab_dist = 6.0
		ab_dir = Vector2(randf_range(-1, 1), randf_range(-0.5, 0.5)).normalized()
	)
	
	t.tween_interval(0.15)
	t.tween_callback(_shake_screen)
	t.tween_callback(_spawn_select_particles)
	t.tween_callback(play_debris_scatter)

	t.tween_interval(0.05)
	var t3 = create_tween().set_parallel(true)
	t3.tween_method(func(v): item_scales[i] = v; queue_redraw(), 1.18, 1.08, 0.30).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	if is_instance_valid(n): t3.tween_property(n, "rotation", o_rot, 0.30).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.30)
	
	t.tween_callback(func(): _change_sel_shape("knife"))
	t.tween_interval(0.15)
	t.tween_callback(_after_select_logic)

func _spawn_select_particles():
	if item_nodes.is_empty() or not is_instance_valid(item_nodes[cur_idx]): return
	var n = item_nodes[cur_idx]
	var pos = menu_box.position + n.position + SIZE_BOX * sf * 0.5
	_spawn_burst(pos, 50)
	var corners = [
		pos + Vector2(-SIZE_BOX.x * sf * 0.4, 0),
		pos + Vector2(SIZE_BOX.x * sf * 0.4, 0),
	]
	create_tween().tween_callback(func():
		for c in corners: _spawn_burst(c, 15)
	).set_delay(0.12)

func _shake_screen():
	_do_shake(14.0, 0.35)

func _do_shake(pwr, dur):
	var t = create_tween()
	var st = int(dur / 0.03)
	for _i in st:
		var o = Vector2(randf_range(-pwr, pwr), randf_range(-pwr, pwr))
		t.tween_property(self, "position", o, 0.03)
	t.tween_property(self, "position", Vector2.ZERO, 0.05)

func _after_select_logic():
	locked = false
	match cur_idx:
		0:
			locked = true
			create_tween().tween_callback(_start_wipe_out).set_delay(0.5)
		1: _show_sub_menu(1)
		2: _show_sub_menu(2)
		3: _show_sub_menu(3)
		4: 
			# Keluar game
			get_tree().quit()

func _start_wipe_out():
	red_flash.color = MERAH_UTAMA
	if is_instance_valid(red_flash): red_flash.visible = true
	var t = create_tween().set_parallel(true)
	t.tween_property(red_flash, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	t.tween_property(menu_box, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	t.tween_property(bg_img, "position", Vector2(-60, -30) * sf, 0.4).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	create_tween().tween_callback(_on_wipe_done).set_delay(0.4)

func _on_wipe_done():
	red_flash.modulate.a = 0.0
	red_flash.color = HITAM_TOTAL
	if is_instance_valid(red_flash): red_flash.visible = false
	menu_box.modulate.a = 1.0
	menu_box.position.x = menu_start_pos.x
	bg_img.position = Vector2.ZERO
	locked = false

func _start_idle_loops():
	if tw_pulse and tw_pulse.is_valid(): tw_pulse.kill()
	tw_pulse = create_tween().set_loops()
	tw_pulse.tween_property(v_layer, "modulate:a", 0.72, 2.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_pulse.tween_property(v_layer, "modulate:a", 0.55, 2.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if tw_line and tw_line.is_valid(): tw_line.kill()
	tw_line = create_tween().set_loops()
	tw_line.tween_property(self, "line_alpha", 0.65, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_line.tween_property(self, "line_alpha", 0.45, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if tw_breath and tw_breath.is_valid(): tw_breath.kill()
	tw_breath = create_tween().set_loops().set_parallel(true)
	tw_breath.tween_property(main_sel, "scale", Vector2(1.04, 1.04), 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_breath.tween_property(main_sel, "scale", Vector2(1.0, 1.0), 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(1.25)

	for i in 5:
		var n = num_nodes[i] if i < num_nodes.size() else null
		if not is_instance_valid(n): continue
		n.pivot_offset = n.size * 0.5
		var nt = create_tween().set_loops()
		nt.tween_interval(i * 0.35)
		nt.tween_property(n, "scale", Vector2(1.06, 1.06), 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		nt.tween_property(n, "scale", Vector2(1.0, 1.0), 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if is_instance_valid(logo_box):
		var b_y = logo_box.position.y
		var lt = create_tween().set_loops()
		lt.tween_property(logo_box, "position:y", b_y - 3.0 * sf, 1.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		lt.tween_property(logo_box, "position:y", b_y + 3.0 * sf, 1.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		
		if is_instance_valid(logo_node):
			var bt = create_tween().set_loops()
			bt.tween_property(logo_node, "modulate", Color(1.1, 1.1, 1.1, 1.0), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			bt.tween_property(logo_node, "modulate", Color(1.8, 1.8, 1.8, 1.0), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _spawn_burst(pos, count):
	var cols = [MERAH_UTAMA, MERAH_AKTIF, CYAN_AKSEN, COKLAT_KARAT]
	for _i in count:
		if list_partikel.size() >= 60: break
		var a = randf() * TAU
		var s = randf_range(80, 250)
		var l = randf_range(0.5, 1.0)
		list_partikel.append({
			"pos": pos, "vel": Vector2(cos(a), sin(a)) * s, "gravity": 180.0, "life": l, "max_life": l,
			"color": cols[randi() % cols.size()], "size": randf_range(3, 6), "rot": randf() * TAU,
			"ang_vel": randf_range(-8.0, 8.0), "type": "burst"
		})

func _spawn_impact_dust(pos, count):
	for _i in count:
		if list_partikel.size() >= 60: break
		var l = randf_range(0.3, 0.6)
		list_partikel.append({
			"pos": pos + Vector2(randf_range(-40, 40), 0), "vel": Vector2(randf_range(-40, 40), randf_range(-80, -30)),
			"gravity": 60.0, "life": l, "max_life": l, "color": KUNING_PASIR, "size": randf_range(2, 4), "type": "dust"
		})

func _spawn_ambient_dust():
	if dust_count >= 15: return
	dust_count += 1
	var vps = get_viewport().size
	var l = randf_range(3.0, 5.0)
	list_partikel.append({
		"pos": Vector2(randf_range(0, vps.x), vps.y + 10), "vel": Vector2(sin(t_shader) * 20, -15),
		"gravity": 0.0, "life": l, "max_life": l, "color": Color(KUNING_PASIR, 0.35), "size": randf_range(2, 3), "type": "ambient"
	})

func _move_particles(delta):
	var i = list_partikel.size() - 1
	while i >= 0:
		var p = list_partikel[i]
		p.vel.y += p.gravity * delta
		p.pos += p.vel * delta
		if p.has("ang_vel"): p.rot += p.ang_vel * delta
		p.life -= delta
		if p.life <= 0.0:
			if p.type == "ambient": dust_count = max(0, dust_count - 1)
			list_partikel.remove_at(i)
		else:
			if p.type == "ambient": p.vel.x = sin(t_shader * 1.5 + p.pos.y * 0.01) * 20
		i -= 1

# Audio Wrappers
func play_boot_sfx(): play_sfx("boot_rumble", 0.8)
func play_logo_lock(): play_sfx("logo_lock", 1.2)
func play_impact_wood(): play_sfx("impact_wood", 1.0)
func play_impact_metal(): play_sfx("impact_metal", 1.0)
func play_click_mech(): play_sfx("click_mechanical", 1.1)
func play_paper_tear(): play_sfx("paper_tear", 1.0)
func play_sel_active(): play_sfx("selector_awaken", 1.0)
func play_charge_up(): play_sfx("charge_build", 1.0)
func play_heavy_slam(): play_sfx("heavy_slam", 0.75)
func play_debris_scatter(): play_sfx("debris_scatter", 1.0)

func play_bgm():
	if is_instance_valid(bgm_player) and bgm_player.stream: bgm_player.play()

func play_sfx(sfx_name: String, p: float):
	if not is_instance_valid(sfx_player): return
	
	# Memuat suara secara dinamis dari tabel SFX_LIST sesuai nama efek yang dipanggil
	if SFX_LIST.has(sfx_name):
		var sfx_path = SFX_LIST[sfx_name]
		var sfx_stream = load(sfx_path)
		if sfx_stream:
			sfx_player.stream = sfx_stream
			sfx_player.pitch_scale = p * randf_range(0.95, 1.05)
			sfx_player.play()

func _run_typewriter(delta):
	for i in 5:
		if not text_active[i]: continue
		text_prog[i] += delta
		var s = JUDUL_TOMBOL[i]
		var vis = int(text_prog[i] / SPEED_KETIK)
		vis = mini(vis, s.length())
		
		if vis >= s.length():
			text_active[i] = false
			if is_instance_valid(label_nodes[i]): (label_nodes[i] as RichTextLabel).text = "[left]" + s + "[/left]"
		else:
			var v_part = s.substr(0, vis)
			var i_part = s.substr(vis)
			if is_instance_valid(label_nodes[i]): (label_nodes[i] as RichTextLabel).text = "[left]" + v_part + "[color=#00000000]" + i_part + "[/color][/left]"

func _start_typewriter(i):
	text_prog[i] = 0.0
	text_active[i] = true

func _update_selector_trail(delta):
	if not is_instance_valid(main_sel): return
	for i in MAX_TRAIL:
		if trail_timers.size() <= i:
			trail_timers.append(0.0)
			trail_positions.append(main_sel.position)
		trail_timers[i] += delta
		if trail_timers[i] >= JEDA_BAYANGAN * (i + 1):
			trail_positions[i] = main_sel.position
			if trail_nodes.size() > i and is_instance_valid(trail_nodes[i]):
				trail_nodes[i].position = trail_positions[i]
				trail_nodes[i].polygon = main_sel.polygon

func _get_board_pts(ctr, sz, sk, i):
	var w = sz.x * 0.5
	var h = sz.y * 0.5
	var ty_l = -h; var ty_r = -h - 15
	var tx_mr = w + sk + 45; var tx_br = w + sk
	var tx_bl = -w + sk - 30; var tx_ml = -w - sk - 45
	if i == 0: tx_mr += 30; ty_l -= 10
	elif i == 1: ty_r -= 25; tx_ml -= 30
	elif i == 2: tx_bl -= 35; tx_mr += 15
	elif i == 3: tx_ml += 25; ty_l += 15; tx_br -= 20
	elif i == 4: tx_mr -= 15; ty_r += 10; tx_ml += 25
	return PackedVector2Array([
		ctr + Vector2(-w - sk + 30, ty_l), ctr + Vector2( w - sk, ty_r),
		ctr + Vector2( tx_mr, 0), ctr + Vector2( tx_br, h),
		ctr + Vector2( tx_bl, h + 15), ctr + Vector2( tx_ml, 0)
	])

func _recalc_scaling():
	var v = get_viewport().size
	sf = min(v.x / 1920.0, v.y / 1080.0)

	if is_instance_valid(logo_box):
		logo_box.position = Vector2(10, 10) * sf
		# Memperbesar ukuran logo agar terlihat megah namun tetap di dalam layar
		var logo_s = Vector2(950, 530) * sf
		logo_box.size = logo_s
		var shadow = logo_box.get_node_or_null("LogoShadow") as Control
		if shadow:
			shadow.position = Vector2(5, 5) * sf
			shadow.size = logo_s
		if is_instance_valid(logo_node):
			logo_node.position = Vector2.ZERO
			logo_node.size = logo_s

	for i in item_nodes.size():
		var n = item_nodes[i]
		if is_instance_valid(n):
			var target_pos = _get_target_pos(i)
			n.position.y = target_pos.y
			var active = (i == cur_idx) and is_booted
			var t_x = target_pos.x + (14.0 * sf if active else 0.0)
			n.position.x = t_x
			n.size = SIZE_BOX * sf

func _get_target_pos(idx):
	return Vector2(idx * 35.0 * sf, idx * (SIZE_BOX.y + GAP_TOMBOL) * sf)

# --- Overlay & Content ---

const CONT_TXT := """[color=#E63946][b]SYSTEM ALERT // NO SAVE DATA DETECTED[/b][/color]
[color=#A8DADC]Diagnostic:[/color] No compatible save files found.
[color=#A8DADC]Action Required:[/color] Initialize session via [b]NEW GAME[/b].
[color=#457B9D]---------------------------------------------------------[/color]
[color=#777777]Auto-save protocols engage on start. link stable?[/color]"""

var overlay_visible = false

func _show_sub_menu(idx):
	if overlay_visible: return
	overlay_visible = true
	locked = true

	for c in o_panel.get_children(): c.queue_free()

	var vps = get_viewport().size
	var m_blur = ShaderMaterial.new()
	m_blur.shader = load("res://shaders/menu_blur.gdshader")
	m_blur.set_shader_parameter("kadar_blur", 5.0)
	
	var b_rect = ColorRect.new()
	b_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b_rect.material = m_blur
	o_panel.add_child(b_rect)
	
	var ctr = vps * 0.5
	var sz = Vector2(1000 * sf, 600 * sf)
	var sk = 40.0 * sf

	var sh = Polygon2D.new()
	sh.color = Color(0, 0, 0, 0.6)
	sh.polygon = _get_skew_pts(ctr + Vector2(20 * sf, 20 * sf), sz, sk)
	o_panel.add_child(sh)

	var p = Polygon2D.new()
	p.color = Color(0.04, 0.02, 0.01, 0.95)
	p.polygon = _get_skew_pts(ctr, sz, sk)
	o_panel.add_child(p)

	var titles = ["", "CONTINUE", "SETTINGS", "CREDITS"]
	var tl = Label.new()
	tl.text = titles[idx]
	tl.position = ctr - sz * 0.5 + Vector2(80 * sf, 40 * sf)
	var tf = SystemFont.new()
	tf.font_names = ["Trebuchet MS", "Segoe UI", "Arial"]
	tf.font_weight = 800
	tf.font_italic = true
	tl.add_theme_font_override("font", tf)
	tl.add_theme_font_size_override("font_size", int(60 * sf))
	tl.add_theme_color_override("font_color", Color.WHITE)
	o_panel.add_child(tl)

	var sc = ScrollContainer.new()
	sc.position = tl.position + Vector2(0, 110 * sf)
	sc.size = Vector2(sz.x - 140 * sf, sz.y - 180 * sf)
	o_panel.add_child(sc)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", int(18 * sf))
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(vbox)

	if idx == 1:
		var lbl = RichTextLabel.new()
		lbl.bbcode_enabled = true
		lbl.fit_content = true
		lbl.custom_minimum_size = Vector2(sz.x - 160 * sf, 0)
		var fn = SystemFont.new()
		fn.font_names = ["Segoe UI", "Arial"]
		var fb = SystemFont.new()
		fb.font_names = ["Segoe UI", "Arial"]
		fb.font_weight = 700
		lbl.add_theme_font_override("normal_font", fn)
		lbl.add_theme_font_override("bold_font", fb)
		lbl.add_theme_font_size_override("normal_font_size", int(24 * sf))
		lbl.add_theme_color_override("default_color", Color(0.9, 0.9, 0.9))
		lbl.text = CONT_TXT
		vbox.add_child(lbl)
	elif idx == 2:
		var settings_scene = load("res://settings_menu.tscn").instantiate()
		vbox.add_child(settings_scene)
	elif idx == 3:
		var credits_scene = load("res://credits_menu.tscn").instantiate()
		var fn = SystemFont.new()
		fn.font_names = ["Segoe UI", "Arial"]
		var fb = SystemFont.new()
		fb.font_names = ["Segoe UI", "Arial"]
		fb.font_weight = 700
		credits_scene.add_theme_font_override("normal_font", fn)
		credits_scene.add_theme_font_override("bold_font", fb)
		credits_scene.add_theme_font_size_override("normal_font_size", int(22 * sf))
		vbox.add_child(credits_scene)

	var cb = Button.new()
	cb.text = "X"
	cb.size = Vector2(44 * sf, 44 * sf)
	cb.position = p.polygon[1] - Vector2(64 * sf, -18 * sf)

	var radius_val = int(22 * sf)
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = HITAM_TOTAL
	style_normal.border_width_left = int(2 * sf)
	style_normal.border_width_top = int(2 * sf)
	style_normal.border_width_right = int(2 * sf)
	style_normal.border_width_bottom = int(2 * sf)
	style_normal.border_color = EMAS_LOGO
	style_normal.corner_radius_top_left = radius_val
	style_normal.corner_radius_top_right = radius_val
	style_normal.corner_radius_bottom_left = radius_val
	style_normal.corner_radius_bottom_right = radius_val

	var style_hover = style_normal.duplicate()
	style_hover.bg_color = MERAH_AKTIF
	style_hover.border_color = Color.WHITE

	cb.add_theme_stylebox_override("normal", style_normal)
	cb.add_theme_stylebox_override("hover", style_hover)
	cb.add_theme_stylebox_override("pressed", style_hover)
	cb.add_theme_stylebox_override("focus", style_hover)

	var btn_font = SystemFont.new()
	btn_font.font_names = ["Arial Black", "Impact"]
	btn_font.font_weight = 900
	cb.add_theme_font_override("font", btn_font)
	cb.add_theme_font_size_override("font_size", int(20 * sf))
	cb.add_theme_color_override("font_color", Color.WHITE)
	cb.add_theme_color_override("font_hover_color", Color.WHITE)
	cb.add_theme_color_override("font_pressed_color", Color.WHITE)
	cb.add_theme_color_override("font_focus_color", Color.WHITE)

	cb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	cb.mouse_entered.connect(func(): mouse_on_btn = true)
	cb.mouse_exited.connect(func(): mouse_on_btn = false)
	cb.pressed.connect(_close_overlay)
	o_panel.add_child(cb)

	o_panel.pivot_offset = vps * 0.5
	o_panel.scale = Vector2(1.06, 1.06)
	o_panel.modulate.a = 0.0
	o_panel.visible = true

	var t = create_tween().set_parallel(true)
	t.tween_property(o_panel, "modulate:a", 1.0, 0.18)
	t.tween_property(o_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK)

func _close_overlay():
	if not overlay_visible: return
	overlay_visible = false
	mouse_on_btn = false
	o_panel.pivot_offset = get_viewport().size * 0.5
	var t = create_tween().set_parallel(true)
	t.tween_property(o_panel, "modulate:a", 0.0, 0.14)
	t.tween_property(o_panel, "scale", Vector2(0.96, 0.96), 0.14)
	t.chain().tween_callback(func():
		o_panel.visible = false
		locked = false
	)

func _get_skew_pts(c, s, sk):
	var w = s.x * 0.5; var h = s.y * 0.5
	return PackedVector2Array([
		c + Vector2(-w - sk, -h), c + Vector2( w - sk, -h),
		c + Vector2( w + sk,  h), c + Vector2(-w + sk,  h)
	])
