extends Node2D

const SIGNALS: Array[Dictionary] = [
	{"freq": 0.12, "width": 0.038, "text": "...still here...\nstill listening...",             "color": Color(0.30, 0.80, 0.40)},
	{"freq": 0.31, "width": 0.032, "text": "the light never really went out",               "color": Color(0.20, 0.60, 0.90)},
	{"freq": 0.55, "width": 0.042, "text": "KEEPER: maintain your post\nuntil the last breath", "color": Color(0.90, 0.72, 0.22)},
	{"freq": 0.74, "width": 0.028, "text": "...we received your signal...\n...we are coming...",  "color": Color(0.80, 0.30, 0.90)},
	{"freq": 0.90, "width": 0.044, "text": "Genesis 1:3 —\nAnd there was light",               "color": Color(1.00, 0.90, 0.50)},
]

var _screen_size: Vector2
var _dial_freq: float = 0.5
var _dragging: bool   = false
var _noise_seed: int  = 0
var _signal_alpha: float = 0.0
var _current_signal: int = -1
var _dial_rect: Rect2
var _tick: float = 0.0

func pre_start(_p: Variant) -> void:
	_screen_size = Game.size

func _ready() -> void:
	_screen_size = Game.size
	_build_dial_rect()

func _build_dial_rect() -> void:
	var w: float = _screen_size.x * 0.80
	var x: float = (_screen_size.x - w) * 0.5
	_dial_rect = Rect2(x, _screen_size.y * 0.62, w, 48.0)

func _process(delta: float) -> void:
	_tick += delta
	if _tick > 0.06:
		_tick = 0.0
		_noise_seed = randi()
	var nearest: int = _nearest_signal()
	if nearest >= 0:
		var d: float = absf(_dial_freq - SIGNALS[nearest]["freq"]) / SIGNALS[nearest]["width"]
		_signal_alpha = lerpf(_signal_alpha, 1.0 - d, delta * 5.0)
		_current_signal = nearest
	else:
		_signal_alpha = lerpf(_signal_alpha, 0.0, delta * 7.0)
		if _signal_alpha < 0.01:
			_current_signal = -1
	queue_redraw()

func _nearest_signal() -> int:
	var best: int = -1
	var best_d: float = 1.0
	for i in SIGNALS.size():
		var d: float = absf(_dial_freq - SIGNALS[i]["freq"]) / SIGNALS[i]["width"]
		if d < 1.0 and d < best_d:
			best_d = d; best = i
	return best

func _draw() -> void:
	_draw_bg()
	_draw_display()
	_draw_dial()
	_draw_signal()
	_draw_back_button()

func _draw_bg() -> void:
	draw_rect(Rect2(Vector2.ZERO, _screen_size), Color(0.04, 0.06, 0.04))
	var font: Font = ThemeDB.fallback_font
	var title: String = "Radio Desk"
	var tw: float = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	draw_string(font, Vector2((_screen_size.x - tw) * 0.5, _screen_size.y * 0.12),
		title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.48, 0.72, 0.40, 0.80))
	var powered: bool = PowerGrid.is_powered("radio")
	var status: String = "POWERED" if powered else "NO POWER"
	var sc: Color = Color(0.30, 0.80, 0.30) if powered else Color(0.60, 0.20, 0.20)
	var sw: float = font.get_string_size(status, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_string(font, Vector2((_screen_size.x - sw) * 0.5, _screen_size.y * 0.12 + 28),
		status, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, sc)

func _draw_display() -> void:
	var dw: float = _screen_size.x * 0.72
	var dh: float = _screen_size.y * 0.28
	var dx: float = (_screen_size.x - dw) * 0.5
	var dy: float = _screen_size.y * 0.22
	var dr: Rect2 = Rect2(dx, dy, dw, dh)
	draw_rect(dr, Color(0.02, 0.08, 0.02))
	draw_rect(dr, Color(0.20, 0.42, 0.16, 0.70), false, 1.5)
	var font: Font = ThemeDB.fallback_font
	if not PowerGrid.is_powered("radio"):
		var t: String = "— no signal —"
		var tw: float = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_string(font, Vector2(dx + (dw - tw) * 0.5, dy + dh * 0.5 + 5),
			t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.28, 0.42, 0.24, 0.50))
		return
	# Static scanlines when weak signal
	var static_a: float = (1.0 - _signal_alpha) * 0.55
	if static_a > 0.02:
		var rng := RandomNumberGenerator.new()
		rng.seed = _noise_seed
		for i in 18:
			var lh: float = rng.randf_range(1.0, 5.0)
			var ly: float = dy + rng.randf() * dh
			draw_rect(Rect2(dx, ly, dw * rng.randf_range(0.3, 1.0), lh),
				Color(0.24, 0.52, 0.20, static_a * rng.randf()))
	# Frequency readout
	var freq_str: String = "%.3f MHz" % (88.0 + _dial_freq * 20.0)
	var fw: float = font.get_string_size(freq_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_string(font, Vector2(dx + (dw - fw) * 0.5, dy + 22),
		freq_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.40, 0.72, 0.32, 0.65))

func _draw_dial() -> void:
	var r: Rect2 = _dial_rect
	draw_rect(r, Color(0.06, 0.10, 0.06))
	draw_rect(r, Color(0.22, 0.42, 0.18, 0.60), false, 1.0)
	for sig in SIGNALS:
		var px: float = r.position.x + sig["freq"] * r.size.x
		draw_line(Vector2(px, r.position.y + 2), Vector2(px, r.position.y + 10),
			Color(sig["color"].r, sig["color"].g, sig["color"].b, 0.45), 1.5)
	var nx: float = r.position.x + _dial_freq * r.size.x
	draw_line(Vector2(nx, r.position.y - 4), Vector2(nx, r.position.y + r.size.y + 4),
		Color(0.88, 0.72, 0.22), 2.5)
	draw_circle(Vector2(nx, r.get_center().y), 5.0, Color(0.88, 0.72, 0.22))
	var font: Font = ThemeDB.fallback_font
	var hint: String = "drag to tune"
	var hw: float = font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_string(font, Vector2((_screen_size.x - hw) * 0.5, r.position.y + r.size.y + 18),
		hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.40, 0.55, 0.36, 0.45))

func _draw_signal() -> void:
	if _current_signal < 0 or _signal_alpha < 0.02:
		return
	var sig: Dictionary = SIGNALS[_current_signal]
	var font: Font = ThemeDB.fallback_font
	var lines: PackedStringArray = sig["text"].split("\n")
	var base_y: float = _screen_size.y * 0.38
	var col: Color = Color(sig["color"].r, sig["color"].g, sig["color"].b, _signal_alpha)
	for i in lines.size():
		var lw: float = font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_string(font, Vector2((_screen_size.x - lw) * 0.5, base_y + i * 26),
			lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)

func _draw_back_button() -> void:
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(22, 40), "← back", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
		Color(0.40, 0.60, 0.36, 0.72))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_handle_press(event.position)
		else:
			_dragging = false
	elif event is InputEventScreenDrag:
		if _dragging:
			_update_dial(event.position.x)
	elif event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_handle_press(event.position)
		elif not event.pressed:
			_dragging = false
	elif event is InputEventMouseMotion:
		if _dragging:
			_update_dial(event.position.x)

func _handle_press(pos: Vector2) -> void:
	if Rect2(0, 0, 130, 62).has_point(pos):
		Game.change_scene_to_file("res://scenes/lighthouse/lighthouse.tscn", {})
		return
	if _dial_rect.grow(20.0).has_point(pos):
		_dragging = true
		_update_dial(pos.x)

func _update_dial(x: float) -> void:
	_dial_freq = clampf((x - _dial_rect.position.x) / _dial_rect.size.x, 0.0, 1.0)
