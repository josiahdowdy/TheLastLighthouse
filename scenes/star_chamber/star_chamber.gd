extends Node2D

# The keeper's daily ritual: breathe with the star.
# Tap near the exhale peak (phase 0.3–0.7) to tend the star.

const TEND_AMOUNT: float       = 0.003
const BREATH_BASE_PERIOD: float = 2.4   # seconds per breath at full energy
const BREATH_SLOW_PERIOD: float = 3.8   # seconds per breath when nearly dark
const TAP_WINDOW_LOW: float    = 0.28
const TAP_WINDOW_HIGH: float   = 0.72

const INSCRIPTIONS: Array[String] = [
	"breathe with it",
	"the light shineth in darkness",
	"you are the pipe, not the source",
	"tend what was given",
	"let it move through you",
	"the keeper and the kept",
	"be still and know",
	"a hollow pipe does not fill itself",
]

var _screen_size: Vector2
var _center: Vector2
var _base_radius: float

var _breath_timer: float  = 0.0
var _breath_period: float = BREATH_BASE_PERIOD
var _phase: float         = 0.0   # 0→1 per breath cycle

var _glow_burst: float    = 0.0   # flash on good tap
var _miss_flash: float    = 0.0   # brief dim on missed tap (no punishment, just feedback)

var _insc_idx: int        = 0
var _insc_timer: float    = 0.0
var _insc_alpha: float    = 0.0
const INSC_INTERVAL: float = 9.0
const INSC_FADE: float     = 1.8

func pre_start(_params: Variant) -> void:
	_screen_size = Game.size
	_center      = _screen_size * 0.5
	_base_radius = minf(_screen_size.x, _screen_size.y) * 0.22

func start() -> void:
	StarEnergy.energy_changed.connect(_on_energy_changed)

func _ready() -> void:
	_screen_size = Game.size
	_center      = _screen_size * 0.5
	_base_radius = minf(_screen_size.x, _screen_size.y) * 0.22
	_center.y    = _screen_size.y * 0.48

func _process(delta: float) -> void:
	_breath_timer += delta
	if _breath_timer >= _breath_period:
		_breath_timer -= _breath_period
	_phase = _breath_timer / _breath_period

	_glow_burst = maxf(0.0, _glow_burst - delta * 2.5)
	_miss_flash = maxf(0.0, _miss_flash - delta * 4.0)

	_insc_timer += delta
	if _insc_timer >= INSC_INTERVAL:
		_insc_timer  = 0.0
		_insc_idx    = (_insc_idx + 1) % INSCRIPTIONS.size()
	var t: float = _insc_timer / INSC_INTERVAL
	var fade_frac: float = INSC_FADE / INSC_INTERVAL
	if t < fade_frac:
		_insc_alpha = t / fade_frac
	elif t > 1.0 - fade_frac:
		_insc_alpha = (1.0 - t) / fade_frac
	else:
		_insc_alpha = 1.0

	_breath_period = lerpf(BREATH_BASE_PERIOD, BREATH_SLOW_PERIOD, 1.0 - StarEnergy.energy)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)

func _handle_tap(pos: Vector2) -> void:
	if Rect2(0, 0, 130, 62).has_point(pos):
		Game.change_scene_to_file("res://scenes/lighthouse/lighthouse.tscn", {})
		return

	var r: float = _current_radius()
	if pos.distance_to(_center) <= r * 2.2:
		if _phase >= TAP_WINDOW_LOW and _phase <= TAP_WINDOW_HIGH:
			StarEnergy.tend(TEND_AMOUNT)
			_glow_burst = 1.0
		else:
			_miss_flash = 0.4

func _current_radius() -> float:
	var pulse: float = sinf(_phase * PI)
	return _base_radius * (1.0 + 0.18 * pulse)

func _draw() -> void:
	_draw_bg()
	_draw_star()
	_draw_inscription()
	_draw_energy_dots()
	_draw_back_button()

func _draw_bg() -> void:
	var e: float = StarEnergy.energy
	draw_rect(Rect2(Vector2.ZERO, _screen_size),
		Color(lerpf(0.055, 0.095, e), lerpf(0.048, 0.082, e), lerpf(0.07, 0.115, e)))

func _draw_star() -> void:
	var e: float = StarEnergy.energy
	var r: float = _current_radius()

	# halos
	for i in range(6, 0, -1):
		var hr: float  = r * (1.15 + i * 0.38)
		var ha: float  = 0.052 * e / i + _glow_burst * 0.10 / i
		draw_circle(_center, hr, Color(0.90, 0.22 * e, 0.04, ha))

	# good-tap expansion ring
	if _glow_burst > 0.01:
		var ring_r: float = r * (1.2 + (1.0 - _glow_burst) * 0.9)
		draw_arc(_center, ring_r, 0.0, TAU, 52,
			Color(0.96, 0.82, 0.32, _glow_burst * 0.70), 2.5)

	# star body
	var sc: Color = Color(lerpf(0.28, 0.80, e), lerpf(0.04, 0.18, e), lerpf(0.03, 0.10, e))
	draw_circle(_center, r, sc)

	# mid glow
	draw_circle(_center, r * 0.52, Color(lerpf(0.50, 0.96, e), lerpf(0.14, 0.55, e), 0.08))

	# inner core
	draw_circle(_center, r * 0.26, Color(1.0, lerpf(0.48, 0.92, e), 0.28))

	# bright pinpoint
	draw_circle(_center, r * 0.08, Color(1.0, 0.97, 0.88))

func _draw_inscription() -> void:
	if _insc_alpha < 0.02:
		return
	var font: Font   = ThemeDB.fallback_font
	var text: String = INSCRIPTIONS[_insc_idx]
	var fs: int      = 17
	var tw: float    = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2((_screen_size.x - tw) * 0.5, _screen_size.y * 0.82),
		text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
		Color(0.76, 0.70, 0.56, _insc_alpha * 0.72))

func _draw_energy_dots() -> void:
	var filled: int = roundi(StarEnergy.energy * 10.0)
	var s: String = ""
	for i in 10:
		s += "●" if i < filled else "○"
	var font: Font = ThemeDB.fallback_font
	var fs: int    = 13
	var tw: float  = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2((_screen_size.x - tw) * 0.5, _screen_size.y * 0.12),
		s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
		Color(0.80, 0.52, 0.18, 0.68))

func _draw_back_button() -> void:
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(22, 40), "← back", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
		Color(0.55, 0.50, 0.42, 0.72))

func _on_energy_changed(_e: float) -> void:
	queue_redraw()
