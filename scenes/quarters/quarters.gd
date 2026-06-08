extends Node2D

const REST_HUNGER_REDUCTION: float = 0.28
const REST_DURATION: float         = 3.0

var _screen_size: Vector2
var _center: Vector2
var _resting: bool     = false
var _rest_timer: float = 0.0
var _rest_flash: float = 0.0
var _breath: float     = 0.0
var _btn_rect: Rect2

func pre_start(_p: Variant) -> void:
	_screen_size = Game.size
	_center      = _screen_size * 0.5

func _ready() -> void:
	_screen_size = Game.size
	_center      = _screen_size * 0.5
	var bw: float = _screen_size.x * 0.52
	var bh: float = 52.0
	_btn_rect     = Rect2((_screen_size.x - bw) * 0.5, _screen_size.y * 0.80, bw, bh)

func _process(delta: float) -> void:
	_breath = fmod(_breath + delta * 0.65, TAU)
	if _resting:
		_rest_timer += delta
		if _rest_timer >= REST_DURATION:
			_resting    = false
			_rest_timer = 0.0
			_rest_flash = 1.0
			Keeper.eat(REST_HUNGER_REDUCTION)
	_rest_flash = maxf(0.0, _rest_flash - delta * 1.5)
	queue_redraw()

func _draw() -> void:
	_draw_bg()
	_draw_keeper_figure()
	_draw_status()
	_draw_rest_button()
	_draw_back_button()

func _draw_bg() -> void:
	var e: float = StarEnergy.energy
	draw_rect(Rect2(Vector2.ZERO, _screen_size),
		Color(lerpf(0.06, 0.09, e), lerpf(0.05, 0.07, e), lerpf(0.08, 0.11, e)))
	var font: Font = ThemeDB.fallback_font
	var title: String = "Quarters"
	var tw: float = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	draw_string(font, Vector2((_screen_size.x - tw) * 0.5, _screen_size.y * 0.10),
		title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.62, 0.58, 0.72, 0.75))
	var powered: bool = PowerGrid.is_powered("quarters")
	var sub: String = "quarters: lit" if powered else "quarters: dim — hunger rises faster"
	var sc: Color = Color(0.55, 0.52, 0.70) if powered else Color(0.45, 0.40, 0.35)
	var sw: float = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_string(font, Vector2((_screen_size.x - sw) * 0.5, _screen_size.y * 0.10 + 28),
		sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, sc)

func _draw_keeper_figure() -> void:
	var opacity: float = Keeper.get_opacity()
	var d: float       = Keeper.dissolution
	var cx: float      = _center.x
	var cy: float      = _screen_size.y * 0.40
	var pulse: float   = 1.0 + 0.05 * sinf(_breath)
	if d > 0.08:
		for i in range(5, 0, -1):
			draw_circle(Vector2(cx, cy),
				52.0 * pulse * (1.0 + d * 0.9) * (1.2 + i * 0.28),
				Color(0.52, 0.42, 0.72, d * 0.038 / i))
	var bc: Color = Color(0.78, 0.72, 0.68, opacity)
	draw_circle(Vector2(cx, cy - 30.0 * pulse), 17.0 * pulse, bc)
	draw_rect(Rect2(cx - 11.0 * pulse, cy - 16.0 * pulse, 22.0 * pulse, 48.0 * pulse), bc)
	if _resting:
		var p: float = _rest_timer / REST_DURATION
		draw_circle(Vector2(cx, cy), 72.0 * pulse, Color(0.72, 0.62, 0.88, p * 0.18))
	if _rest_flash > 0.01:
		draw_circle(Vector2(cx, cy), 95.0, Color(0.82, 0.72, 0.98, _rest_flash * 0.30))

func _draw_status() -> void:
	var font: Font  = ThemeDB.fallback_font
	var d: float    = Keeper.dissolution
	var h: float    = Keeper.hunger
	var y: float    = _screen_size.y * 0.66
	var dlabel: String = "dissolution  "
	for i in 10:
		dlabel += "▓" if float(i) / 10.0 < d else "░"
	draw_string(font, Vector2(22, y), dlabel, HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
		Color(lerpf(0.62, 0.88, d), lerpf(0.58, 0.42, d), lerpf(0.72, 0.82, d), 0.72))
	var hlabel: String = "hunger       "
	for i in 10:
		hlabel += "▓" if float(i) / 10.0 < h else "░"
	draw_string(font, Vector2(22, y + 22), hlabel, HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
		Color(lerpf(0.48, 0.88, h), lerpf(0.72, 0.22, h), 0.22, 0.72))
	var act_str: String = "Act %d  —  %s" % [StarEnergy.act, StarEnergy.get_act_name()]
	var aw: float = font.get_string_size(act_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(font, Vector2((_screen_size.x - aw) * 0.5, y + 50),
		act_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.58, 0.52, 0.42, 0.55))

func _draw_rest_button() -> void:
	var r: Rect2 = _btn_rect
	var col: Color
	if _resting:
		var p: float = _rest_timer / REST_DURATION
		col = Color(0.42, 0.36, 0.62, 0.50 + p * 0.30)
	else:
		col = Color(0.28, 0.24, 0.42, 0.40)
	draw_rect(r, col)
	draw_rect(r, Color(0.58, 0.52, 0.72, 0.45), false, 1.0)
	var font: Font = ThemeDB.fallback_font
	var label: String
	if _resting:
		label = "resting" + ".".repeat(roundi(_rest_timer) % 4)
	else:
		label = "rest"
	var lw: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	draw_string(font, Vector2(r.position.x + (r.size.x - lw) * 0.5, r.position.y + r.size.y * 0.5 + 6),
		label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.78, 0.72, 0.88, 0.85))

func _draw_back_button() -> void:
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(22, 40), "← back", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
		Color(0.55, 0.50, 0.68, 0.72))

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
	if _btn_rect.has_point(pos) and not _resting:
		_resting    = true
		_rest_timer = 0.0
