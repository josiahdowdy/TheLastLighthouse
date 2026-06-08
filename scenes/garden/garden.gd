extends Node2D

const PLANT_SLOTS: int   = 4
const GROW_RATE: float   = 0.014
const HUNGER_FEED: float = 0.35
const PLANT_NAMES: Array[String] = ["Sage", "Lichen", "Bloom", "Root"]

var _screen_size: Vector2
var _plant_rects: Array[Rect2] = []
var _growth: Array[float]       = []
var _flash: Array[float]        = []

func pre_start(_p: Variant) -> void:
	_screen_size = Game.size

func _ready() -> void:
	_screen_size = Game.size
	_build_layout()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in PLANT_SLOTS:
		_growth.append(rng.randf_range(0.08, 0.42))
		_flash.append(0.0)

func _build_layout() -> void:
	_plant_rects.clear()
	var total_w: float = _screen_size.x * 0.84
	var slot_w: float  = (total_w - 24.0) / PLANT_SLOTS
	var slot_h: float  = _screen_size.y * 0.38
	var sx: float      = (_screen_size.x - total_w) * 0.5
	var sy: float      = _screen_size.y * 0.38
	for i in PLANT_SLOTS:
		_plant_rects.append(Rect2(sx + i * (slot_w + 8.0), sy, slot_w, slot_h))

func _process(delta: float) -> void:
	var powered: bool = PowerGrid.is_powered("grow_lights")
	for i in PLANT_SLOTS:
		if powered:
			_growth[i] = minf(1.0, _growth[i] + GROW_RATE * delta)
		_flash[i] = maxf(0.0, _flash[i] - delta * 3.0)
	queue_redraw()

func _draw() -> void:
	_draw_bg()
	_draw_plants()
	_draw_keeper_status()
	_draw_back_button()

func _draw_bg() -> void:
	draw_rect(Rect2(Vector2.ZERO, _screen_size), Color(0.04, 0.07, 0.03))
	var font: Font = ThemeDB.fallback_font
	var title: String = "Garden"
	var tw: float = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	draw_string(font, Vector2((_screen_size.x - tw) * 0.5, _screen_size.y * 0.12),
		title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.42, 0.72, 0.28, 0.80))
	var powered: bool = PowerGrid.is_powered("grow_lights")
	if powered:
		for i in range(6, 0, -1):
			draw_rect(Rect2(0, _screen_size.y * 0.88, _screen_size.x, float(i) * 7.0),
				Color(0.18, 0.60, 0.08, 0.016 * (7 - i)))
	var sub: String = "grow lights: ON" if powered else "grow lights: OFF — plants slow"
	var sc: Color = Color(0.38, 0.72, 0.22) if powered else Color(0.50, 0.45, 0.30)
	var sw: float = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(font, Vector2((_screen_size.x - sw) * 0.5, _screen_size.y * 0.12 + 28),
		sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, sc)

func _draw_plants() -> void:
	var font: Font = ThemeDB.fallback_font
	for i in PLANT_SLOTS:
		var r: Rect2  = _plant_rects[i]
		var g: float  = _growth[i]
		var fl: float = _flash[i]
		draw_rect(r, Color(0.10, 0.09, 0.04, 0.90))
		draw_rect(r, Color(0.28, 0.52, 0.12, 0.30), false, 1.0)
		var stem_bot: float = r.position.y + r.size.y * 0.82
		var stem_h: float   = r.size.y * 0.70 * g
		var stem_top: float = stem_bot - stem_h
		var cx: float       = r.get_center().x
		if g > 0.05:
			draw_line(Vector2(cx, stem_bot), Vector2(cx, stem_top),
				Color(0.22, 0.58, 0.12, 0.90), 2.5)
		if g > 0.22:
			var lr: float = 6.0 + g * 10.0
			draw_circle(Vector2(cx - lr * 0.7, stem_top + stem_h * 0.35), lr * 0.7,
				Color(0.22, 0.65, 0.14, 0.75))
			draw_circle(Vector2(cx + lr * 0.7, stem_top + stem_h * 0.55), lr * 0.65,
				Color(0.18, 0.58, 0.12, 0.70))
		if g > 0.62:
			var br: float = 5.0 + g * 8.0
			var bc: Color
			match i:
				0: bc = Color(0.82, 0.42, 0.22, 0.88)
				1: bc = Color(0.52, 0.82, 0.72, 0.78)
				2: bc = Color(0.92, 0.72, 0.22, 0.88)
				_: bc = Color(0.72, 0.52, 0.88, 0.78)
			draw_circle(Vector2(cx, stem_top), br, bc)
		if fl > 0.01:
			draw_rect(r, Color(0.88, 0.92, 0.52, fl * 0.35))
		var nw: float = font.get_string_size(PLANT_NAMES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		draw_string(font, Vector2(cx - nw * 0.5, r.position.y + r.size.y + 14),
			PLANT_NAMES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.52, 0.68, 0.38, 0.65))
		var bw: float = r.size.x * 0.85
		var bx: float = cx - bw * 0.5
		var by: float = r.position.y + r.size.y + 26
		draw_rect(Rect2(bx, by, bw, 3.0), Color(0.12, 0.16, 0.08))
		draw_rect(Rect2(bx, by, bw * g, 3.0), Color(0.30, 0.72, 0.18))
		if g >= 1.0:
			var ht: String = "tap to harvest"
			var hw: float = font.get_string_size(ht, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var pulse: float = 0.5 + 0.4 * sinf(Time.get_ticks_msec() * 0.003)
			draw_string(font, Vector2(cx - hw * 0.5, by + 14),
				ht, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.72, 0.88, 0.42, pulse))

func _draw_keeper_status() -> void:
	var font: Font  = ThemeDB.fallback_font
	var hunger: float = Keeper.hunger
	var diss: float   = Keeper.dissolution
	var y: float      = _screen_size.y * 0.88
	var hstr: String  = "hunger  "
	for i in 10:
		hstr += "▓" if float(i) / 10.0 < hunger else "░"
	draw_string(font, Vector2(22, y), hstr, HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
		Color(lerpf(0.48, 0.88, hunger), lerpf(0.72, 0.22, hunger), 0.22, 0.72))
	var dstr: String = "dissolution  %.0f%%" % (diss * 100.0)
	draw_string(font, Vector2(22, y + 18), dstr, HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
		Color(0.52, 0.62, 0.72, 0.55))

func _draw_back_button() -> void:
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(22, 40), "← back", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
		Color(0.40, 0.60, 0.36, 0.72))

func _input(event: InputEvent) -> void:
	var pressed: bool = false
	var pos: Vector2  = Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		pressed = true; pos = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true; pos = event.position
	if not pressed:
		return
	if Rect2(0, 0, 130, 62).has_point(pos):
		Game.change_scene_to_file("res://scenes/lighthouse/lighthouse.tscn", {})
		return
	for i in PLANT_SLOTS:
		if _plant_rects[i].has_point(pos) and _growth[i] >= 1.0:
			_growth[i] = 0.0
			_flash[i]  = 1.0
			Keeper.eat(HUNGER_FEED)
			return
