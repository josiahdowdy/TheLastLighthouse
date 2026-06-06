extends Node2D

const ROOMS: Array[Dictionary] = [
	{"id": "star_chamber", "label": "Star Chamber",  "hint": "tend the star",      "scene": "res://scenes/star_chamber/star_chamber.tscn",   "system": ""},
	{"id": "lens_room",    "label": "Lens Room",     "hint": "route the power",    "scene": "res://scenes/power_routing/power_routing.tscn", "system": "lens"},
	{"id": "radio",        "label": "Radio Desk",    "hint": "listen & transmit",  "scene": "",                                              "system": "radio"},
	{"id": "garden",       "label": "Garden",        "hint": "grow & tend",        "scene": "",                                              "system": "grow_lights"},
	{"id": "quarters",     "label": "Quarters",      "hint": "rest & keep",        "scene": "",                                              "system": "quarters"},
	{"id": "archive",      "label": "Archive",       "hint": "read the walls",     "scene": "",                                              "system": "reading_lamp"},
]

var _screen_size: Vector2
var _room_rects: Array[Rect2] = []
var _stars: Array[Dictionary] = []
var _star_pulse: float = 0.0
var _hover_idx: int = -1

func pre_start(_params: Variant) -> void:
	_screen_size = Game.size

func start() -> void:
	StarEnergy.energy_changed.connect(_redraw)
	PowerGrid.power_changed.connect(_on_power_changed)

func _ready() -> void:
	_screen_size = Game.size
	_build_layout()
	_generate_stars()

func _build_layout() -> void:
	_room_rects.clear()
	var btn_w: float = _screen_size.x * 0.80
	var btn_h: float = 64.0
	var gap: float   = 12.0
	var start_x: float = (_screen_size.x - btn_w) * 0.5
	var start_y: float = _screen_size.y * 0.47
	for i in ROOMS.size():
		_room_rects.append(Rect2(start_x, start_y + i * (btn_h + gap), btn_w, btn_h))

func _generate_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5318
	_stars.clear()
	for i in 42:
		_stars.append({
			"pos": Vector2(rng.randf() * _screen_size.x, rng.randf() * _screen_size.y * 0.42),
			"r":   rng.randf_range(0.4, 1.7),
			"a":   rng.randf_range(0.10, 0.48),
		})

func _process(delta: float) -> void:
	_star_pulse = fmod(_star_pulse + delta * 1.6, TAU)
	queue_redraw()

func _draw() -> void:
	if _screen_size == Vector2.ZERO:
		return
	_draw_bg()
	_draw_star_display()
	_draw_title()
	_draw_energy_bar()
	_draw_rooms()

func _draw_bg() -> void:
	draw_rect(Rect2(Vector2.ZERO, _screen_size), Color(0.098, 0.085, 0.075))
	for s in _stars:
		draw_circle(s["pos"], s["r"], Color(1.0, 1.0, 1.0, s["a"] * StarEnergy.energy))

func _draw_star_display() -> void:
	var e: float = StarEnergy.energy
	var cx: float = _screen_size.x * 0.5
	var cy: float = _screen_size.y * 0.20
	var pulse: float = 1.0 + 0.10 * sinf(_star_pulse)
	var r: float = 36.0 * pulse

	for i in range(5, 0, -1):
		draw_circle(Vector2(cx, cy), r * (1.3 + i * 0.38),
			Color(0.88, 0.22 * e, 0.04, 0.055 * e / i))

	var sc: Color = Color(lerpf(0.28, 0.80, e), lerpf(0.04, 0.18, e), lerpf(0.03, 0.10, e))
	draw_circle(Vector2(cx, cy), r, sc)
	draw_circle(Vector2(cx, cy), r * 0.42, Color(1.0, lerpf(0.45, 0.90, e), 0.28))
	draw_circle(Vector2(cx, cy), r * 0.13, Color(1.0, 0.97, 0.88))

func _draw_title() -> void:
	var font: Font = ThemeDB.fallback_font
	var title: String = "The Last Lighthouse"
	var ts: int = 26
	var tw: float = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x
	draw_string(font, Vector2((_screen_size.x - tw) * 0.5, _screen_size.y * 0.34),
		title, HORIZONTAL_ALIGNMENT_LEFT, -1, ts, Color(0.88, 0.82, 0.70))

	var sub: String = StarEnergy.get_act_name()
	var ss: int = 13
	var sw: float = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss).x
	draw_string(font, Vector2((_screen_size.x - sw) * 0.5, _screen_size.y * 0.34 + 22),
		sub, HORIZONTAL_ALIGNMENT_LEFT, -1, ss, Color(0.62, 0.53, 0.42, 0.8))

func _draw_energy_bar() -> void:
	var e: float    = StarEnergy.energy
	var draw: float = PowerGrid.get_total_draw()
	var bw: float   = _screen_size.x * 0.80
	var bh: float   = 5.0
	var bx: float   = (_screen_size.x - bw) * 0.5
	var by: float   = _screen_size.y * 0.42

	draw_rect(Rect2(bx, by, bw, bh), Color(0.18, 0.16, 0.13))
	draw_rect(Rect2(bx, by, bw * e, bh), Color(lerpf(0.28, 0.85, e), lerpf(0.04, 0.22, e), 0.04))
	if draw > 0.001:
		var dx: float = bx + bw * minf(draw, 1.0)
		draw_line(Vector2(dx, by - 2), Vector2(dx, by + bh + 2), Color(0.9, 0.7, 0.3, 0.75), 1.5)

func _draw_rooms() -> void:
	var font: Font = ThemeDB.fallback_font
	for i in ROOMS.size():
		var room: Dictionary = ROOMS[i]
		var rect: Rect2      = _room_rects[i]
		var hovering: bool   = i == _hover_idx
		var has_scene: bool  = room["scene"] != ""
		var sys: String      = room["system"]
		var powered: bool    = sys == "" or PowerGrid.is_powered(sys)

		# card bg
		var bg_a: float = 0.20 if hovering else 0.11
		draw_rect(rect, Color(0.85, 0.72, 0.48, bg_a if powered else bg_a * 0.5))

		# border
		var bc: Color = Color(0.72, 0.56, 0.30, 0.55 if powered else 0.22)
		draw_rect(rect, bc, false, 1.0)

		# power dot
		if sys != "":
			var dc: Color = Color(0.92, 0.68, 0.22) if powered else Color(0.28, 0.25, 0.22)
			draw_circle(Vector2(rect.position.x + 22, rect.get_center().y), 5.0, dc)

		# room label
		var lx: float = rect.position.x + (44.0 if sys != "" else 20.0)
		var lc: Color = Color(0.88, 0.82, 0.70) if has_scene else Color(0.48, 0.43, 0.36)
		draw_string(font, Vector2(lx, rect.get_center().y + 5),
			room["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, lc)

		# hint / coming-soon
		var hint_str: String = room["hint"] if has_scene else "— soon"
		var hint_col: Color  = Color(0.58, 0.52, 0.40, 0.65) if has_scene else Color(0.40, 0.36, 0.30, 0.55)
		var hint_size: int   = 12
		var hw: float = font.get_string_size(hint_str, HORIZONTAL_ALIGNMENT_LEFT, -1, hint_size).x
		draw_string(font, Vector2(rect.position.x + rect.size.x - hw - 14, rect.get_center().y + 5),
			hint_str, HORIZONTAL_ALIGNMENT_LEFT, -1, hint_size, hint_col)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_handle_tap(event.position)
	elif event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_handle_tap(event.position)
	elif event is InputEventMouseMotion:
		_handle_hover(event.position)

func _handle_tap(pos: Vector2) -> void:
	for i in _room_rects.size():
		if _room_rects[i].has_point(pos):
			var scene: String = ROOMS[i]["scene"]
			if scene != "":
				Game.change_scene_to_file(scene, {})
			return

func _handle_hover(pos: Vector2) -> void:
	_hover_idx = -1
	for i in _room_rects.size():
		if _room_rects[i].has_point(pos):
			_hover_idx = i
			break

func _redraw(_val: float) -> void:
	queue_redraw()

func _on_power_changed(_id: String, _on: bool) -> void:
	queue_redraw()
