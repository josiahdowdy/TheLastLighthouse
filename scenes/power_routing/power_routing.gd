extends Node2D

# The Lens Room — route the star's dying light to the systems that need it.
# Tap a system node to toggle its wire.  You cannot exceed the star's capacity.

const NODES: Array[Dictionary] = [
	{"id": "lens",         "label": "Lens",     "angle": -90.0,  "cost": "0.30"},
	{"id": "radio",        "label": "Radio",    "angle": -162.0, "cost": "0.15"},
	{"id": "grow_lights",  "label": "Garden",   "angle": -18.0,  "cost": "0.20"},
	{"id": "reading_lamp", "label": "Archive",  "angle":  162.0, "cost": "0.10"},
	{"id": "quarters",     "label": "Quarters", "angle":   18.0, "cost": "0.15"},
]

const NODE_RADIUS: float = 38.0
const HEADER_H: float    = 76.0

var _screen_size: Vector2
var _center: Vector2
var _orbit_r: float
var _node_positions: Array[Vector2] = []

var _wire_t: float          = 0.0   # animated 0→TAU for the traveling dot
var _tap_flash: Dictionary  = {}    # system_id → float (1→0 on tap)

func pre_start(_params: Variant) -> void:
	_screen_size = Game.size
	_compute_layout()

func start() -> void:
	PowerGrid.power_changed.connect(_on_power_changed)
	StarEnergy.energy_changed.connect(_on_energy_changed)

func _ready() -> void:
	_screen_size = Game.size
	_compute_layout()
	for nd in NODES:
		_tap_flash[nd["id"]] = 0.0

func _compute_layout() -> void:
	_center  = Vector2(_screen_size.x * 0.5, _screen_size.y * 0.52)
	_orbit_r = minf(_screen_size.x, _screen_size.y) * 0.295
	_node_positions.clear()
	for nd in NODES:
		var a: float = deg_to_rad(nd["angle"])
		_node_positions.append(_center + Vector2(cosf(a), sinf(a)) * _orbit_r)

func _process(delta: float) -> void:
	_wire_t = fmod(_wire_t + delta * 1.4, TAU)
	for key in _tap_flash:
		_tap_flash[key] = maxf(0.0, _tap_flash[key] - delta * 3.0)
	queue_redraw()

func _draw() -> void:
	_draw_bg()
	_draw_header()
	_draw_wires()
	_draw_star_node()
	_draw_system_nodes()
	_draw_back_button()

func _draw_bg() -> void:
	draw_rect(Rect2(Vector2.ZERO, _screen_size), Color(0.092, 0.082, 0.072))
	# dot-grid (notebook texture, from the art bible)
	var sp: float = 23.0
	var cols: int = int(_screen_size.x / sp) + 1
	var rows: int = int((_screen_size.y - HEADER_H) / sp) + 1
	for c in cols:
		for r in rows:
			draw_circle(Vector2(c * sp, HEADER_H + r * sp), 0.65,
				Color(0.32, 0.28, 0.23, 0.22))

func _draw_header() -> void:
	var e: float    = StarEnergy.energy
	var draw: float = PowerGrid.get_total_draw()
	var font: Font  = ThemeDB.fallback_font

	draw_rect(Rect2(0, 0, _screen_size.x, HEADER_H), Color(0.068, 0.060, 0.055))
	draw_line(Vector2(0, HEADER_H), Vector2(_screen_size.x, HEADER_H),
		Color(0.30, 0.26, 0.21, 0.42), 1.0)

	draw_string(font, Vector2(20, 26), "LENS ROOM — POWER ROUTING",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.68, 0.58, 0.40, 0.88))

	var pct: String = "%d%% drawn" % roundi(draw / maxf(e, 0.001) * 100)
	draw_string(font, Vector2(20, 52), pct,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 0.50, 0.38, 0.70))

	# capacity bar
	var bx: float = _screen_size.x * 0.42
	var bw: float = _screen_size.x * 0.53
	var by: float = 33.0
	var bh: float = 8.0
	draw_rect(Rect2(bx, by, bw, bh), Color(0.15, 0.13, 0.11))
	draw_rect(Rect2(bx, by, bw * e, bh), Color(lerpf(0.28, 0.82, e), lerpf(0.04, 0.20, e), 0.04))
	if draw > 0.001 and e > 0.001:
		var draw_frac: float = minf(draw / e, 1.0)
		var dx: float = bx + bw * draw_frac
		draw_line(Vector2(dx, by - 2), Vector2(dx, by + bh + 2),
			Color(0.92, 0.72, 0.30, 0.82), 1.5)

	var cap_str: String = "%d%% star" % roundi(e * 100.0)
	draw_string(font, Vector2(_screen_size.x - 80, 26), cap_str,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.50, 0.44, 0.34, 0.72))

func _draw_wires() -> void:
	for i in NODES.size():
		var nd: Dictionary = NODES[i]
		if not PowerGrid.is_powered(nd["id"]):
			continue
		var npos: Vector2 = _node_positions[i]
		var glow_a: float = (sinf(_wire_t + i * 0.78) * 0.5 + 0.5) * 0.22 + 0.06

		# soft glow halo around wire
		draw_line(_center, npos, Color(0.92, 0.62, 0.16, glow_a), 7.0)
		# core wire
		draw_line(_center, npos, Color(0.96, 0.74, 0.28, 0.72), 2.2)

		# traveling energy dot
		var t: float      = fmod((_wire_t + i * 0.9) / TAU, 1.0)
		var dot_pos: Vector2 = _center.lerp(npos, t)
		draw_circle(dot_pos, 4.5, Color(1.0, 0.90, 0.50, 0.85))

func _draw_star_node() -> void:
	var e: float = StarEnergy.energy
	var r: float = NODE_RADIUS * 0.82

	draw_circle(_center, r * 1.7, Color(0.88, 0.22 * e, 0.04, 0.14))
	var sc: Color = Color(lerpf(0.28, 0.80, e), lerpf(0.04, 0.18, e), 0.04)
	draw_circle(_center, r, sc)
	draw_circle(_center, r * 0.44, Color(1.0, lerpf(0.45, 0.90, e), 0.28))
	draw_circle(_center, r * 0.14, Color(1.0, 0.97, 0.86))

	var font: Font = ThemeDB.fallback_font
	var label: String = "STAR"
	var lw: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_string(font, Vector2(_center.x - lw * 0.5, _center.y + r + 16),
		label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.80, 0.65, 0.40, 0.72))

func _draw_system_nodes() -> void:
	var font: Font = ThemeDB.fallback_font
	for i in NODES.size():
		var nd: Dictionary = NODES[i]
		var pos: Vector2   = _node_positions[i]
		var powered: bool  = PowerGrid.is_powered(nd["id"])
		var affordable: bool = PowerGrid.can_afford(nd["id"])
		var flash: float   = _tap_flash.get(nd["id"], 0.0)
		var r: float       = NODE_RADIUS

		# shadow
		draw_circle(pos + Vector2(2, 3), r, Color(0, 0, 0, 0.28))

		# body
		var body: Color
		if powered:
			body = Color(0.20 + flash * 0.10, 0.17 + flash * 0.08, 0.11)
		elif affordable:
			body = Color(0.12, 0.11, 0.10)
		else:
			body = Color(0.09, 0.08, 0.08)
		draw_circle(pos, r, body)

		# ring
		var ring: Color
		if powered:
			ring = Color(0.90, 0.68, 0.26, 0.88 + flash * 0.12)
		elif affordable:
			ring = Color(0.42, 0.37, 0.28, 0.52)
		else:
			ring = Color(0.22, 0.19, 0.17, 0.38)
		draw_arc(pos, r, 0.0, TAU, 38, ring, 2.2)

		# power dot
		var dc: Color = Color(0.92, 0.68, 0.22) if powered else (Color(0.38, 0.33, 0.26) if affordable else Color(0.20, 0.18, 0.16))
		draw_circle(pos + Vector2(0, -r * 0.44), 4.8, dc)

		# label
		var lc: Color = Color(0.90, 0.84, 0.68) if powered else (Color(0.56, 0.50, 0.40) if affordable else Color(0.30, 0.27, 0.22))
		var lw: float = font.get_string_size(nd["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string(font, Vector2(pos.x - lw * 0.5, pos.y + 6),
			nd["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, lc)

		# cost
		var cw: float = font.get_string_size(nd["cost"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(font, Vector2(pos.x - cw * 0.5, pos.y + 20),
			nd["cost"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.55, 0.50, 0.38, 0.62))

func _draw_back_button() -> void:
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(22, _screen_size.y - 30),
		"← Lighthouse", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.55, 0.50, 0.42, 0.72))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)

func _handle_tap(pos: Vector2) -> void:
	# back button
	if pos.y > _screen_size.y - 72 and pos.x < 170:
		Game.change_scene_to_file("res://scenes/lighthouse/lighthouse.tscn", {})
		return

	# system nodes
	for i in NODES.size():
		if pos.distance_to(_node_positions[i]) <= NODE_RADIUS * 1.25:
			var sys_id: String = NODES[i]["id"]
			if PowerGrid.toggle(sys_id):
				_tap_flash[sys_id] = 1.0
			return

func _on_power_changed(_id: String, _on: bool) -> void:
	queue_redraw()

func _on_energy_changed(_e: float) -> void:
	queue_redraw()
