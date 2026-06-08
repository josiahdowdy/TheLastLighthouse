extends Node2D

const LINES: Array[String] = [
	"The star has gone out.",
	"",
	"The keeper dissolves into the dark.",
	"",
	"Somewhere, a ship passes by",
	"and sees nothing —",
	"",
	"or perhaps",
	"a different kind of light.",
]

var _screen_size: Vector2
var _timer: float       = 0.0
var _show_restart: bool = false

func _ready() -> void:
	_screen_size = Game.size

func _process(delta: float) -> void:
	_timer += delta
	if _timer > 9.0 and not _show_restart:
		_show_restart = true
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _screen_size), Color.BLACK)
	var font: Font  = ThemeDB.fallback_font
	var base_y: float = _screen_size.y * 0.28
	for i in LINES.size():
		var delay: float = float(i) * 0.55
		var t: float     = clampf((_timer - delay) / 2.2, 0.0, 1.0)
		if t < 0.01 or LINES[i] == "":
			continue
		var lw: float = font.get_string_size(LINES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		draw_string(font, Vector2((_screen_size.x - lw) * 0.5, base_y + i * 30.0),
			LINES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.72, 0.68, 0.60, t * 0.82))
	if _show_restart:
		var alpha: float = 0.50 + 0.40 * sinf(_timer * 1.8)
		var rt: String   = "tap to tend a new star"
		var rw: float    = font.get_string_size(rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_string(font, Vector2((_screen_size.x - rw) * 0.5, _screen_size.y * 0.84),
			rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.58, 0.52, 0.42, alpha))

func _input(event: InputEvent) -> void:
	if not _show_restart:
		return
	var pressed: bool = false
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
	if pressed:
		StarEnergy.reset()
		PowerGrid.reset()
		Keeper.reset()
		Game.change_scene_to_file("res://scenes/lighthouse/lighthouse.tscn", {})
