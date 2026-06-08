extends Node2D

const ENTRIES: Array[Dictionary] = [
	{"act": 1, "title": "The Appointment",
		"text": "You were chosen before you knew the word for choice.\nThe lighthouse stood before memory. It will stand after.\nYour task is simple: keep the light alive.\nYou are not the light. You are the keeper."},
	{"act": 1, "title": "On the Star",
		"text": "The star at the top is old — older than the sea.\nIt does not burn like fire. It radiates like truth.\nWithout tending it will cool. Without cooling it cannot be found.\nTend it daily. Breathe with it."},
	{"act": 2, "title": "The Long Vigil",
		"text": "Other keepers came before you.\nTheir names are carved in the lower stones.\nYou will not remember them. This is as it should be.\nThe work outlasts the worker."},
	{"act": 2, "title": "On the Radio",
		"text": "The frequencies shift as the star dims.\nNot all signals are for you.\nSome are from ships that have already passed.\nListen anyway."},
	{"act": 3, "title": "The Thinning",
		"text": "You will notice yourself growing lighter.\nThis is not a sickness. This is completion.\nThe keeper and the kept become the same thing slowly.\nDo not be afraid of the thinning."},
	{"act": 3, "title": "On Hunger",
		"text": "The garden gives what the body needs.\nLess and less as you dissolve.\nA hollow pipe does not need filling.\nYou are becoming a hollow pipe."},
	{"act": 4, "title": "Almost",
		"text": "The star is very dim now. You can feel it.\nYour hands are harder to see in the dark.\nThis is the most important time to tend.\nThe last breath of a flame is still a flame."},
	{"act": 5, "title": "The Final Entry",
		"text": "There is no entry for what comes after.\nThe ink runs out. The page ends.\nThis is not an ending. It is a door.\n— Keeper, last shift"},
]

const ENTRY_H: float  = 130.0
const ENTRY_GAP: float = 18.0
const TOP_PAD: float   = 90.0

var _screen_size: Vector2
var _scroll_y: float        = 0.0
var _max_scroll: float      = 0.0
var _drag_start: float      = 0.0
var _drag_scroll_start: float = 0.0
var _dragging: bool         = false

func pre_start(_p: Variant) -> void:
	_screen_size = Game.size

func _ready() -> void:
	_screen_size = Game.size
	_recompute_scroll()

func _recompute_scroll() -> void:
	_max_scroll = maxf(0.0,
		_visible_count() * (ENTRY_H + ENTRY_GAP) + TOP_PAD - _screen_size.y + 60.0)

func _visible_count() -> int:
	var n: int = 0
	for e in ENTRIES:
		if e["act"] <= StarEnergy.act:
			n += 1
	return n

func _process(_delta: float) -> void:
	_recompute_scroll()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _screen_size), Color(0.05, 0.05, 0.06))
	var powered: bool = PowerGrid.is_powered("reading_lamp")
	var lamp_a: float = 0.72 if powered else 0.30
	var font: Font    = ThemeDB.fallback_font
	draw_string(font, Vector2(22, 42), "Archive", HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
		Color(0.72, 0.68, 0.55, lamp_a))
	var sub: String = "reading lamp: ON" if powered else "reading lamp: OFF"
	draw_string(font, Vector2(22, 64), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 11,
		Color(0.55, 0.52, 0.38, 0.50) if powered else Color(0.35, 0.32, 0.26, 0.40))
	var y: float = TOP_PAD + 20.0 - _scroll_y
	var shown: int = 0
	for entry in ENTRIES:
		if entry["act"] > StarEnergy.act:
			continue
		if y + ENTRY_H > 0 and y < _screen_size.y:
			var ex: float = 24.0
			var ew: float = _screen_size.x - 48.0
			draw_rect(Rect2(ex, y, ew, ENTRY_H), Color(0.09, 0.09, 0.10))
			draw_rect(Rect2(ex, y, ew, ENTRY_H), Color(0.48, 0.44, 0.30, lamp_a * 0.35), false, 1.0)
			draw_string(font, Vector2(ex + 12, y + 20), "Act %d" % entry["act"],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.48, 0.44, 0.30, lamp_a * 0.55))
			draw_string(font, Vector2(ex + 12, y + 42), entry["title"],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.88, 0.82, 0.62, lamp_a))
			var lines: PackedStringArray = entry["text"].split("\n")
			for i in lines.size():
				draw_string(font, Vector2(ex + 12, y + 64 + i * 17), lines[i],
					HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.68, 0.64, 0.52, lamp_a * 0.85))
		shown += 1
		y += ENTRY_H + ENTRY_GAP
	if shown == 0:
		var empty: String = "— the archive is empty —"
		var ew2: float = font.get_string_size(empty, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string(font, Vector2((_screen_size.x - ew2) * 0.5, _screen_size.y * 0.50),
			empty, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.40, 0.38, 0.30, 0.45))
	if _max_scroll > 0:
		var th: float = _screen_size.y * (_screen_size.y / (_max_scroll + _screen_size.y))
		var ty: float = (_scroll_y / _max_scroll) * (_screen_size.y - th)
		draw_rect(Rect2(_screen_size.x - 4, ty, 3, th), Color(0.55, 0.50, 0.38, 0.35))
	for i in range(20, 0, -1):
		draw_rect(Rect2(0, 0, _screen_size.x, float(i) * 3.5),
			Color(0.05, 0.05, 0.06, 0.04 * (21 - i)))
		draw_rect(Rect2(0, _screen_size.y - float(i) * 3.5, _screen_size.x, float(i) * 3.5),
			Color(0.05, 0.05, 0.06, 0.04 * (21 - i)))
	draw_string(font, Vector2(22, 40), "← back", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
		Color(0.60, 0.56, 0.42, 0.72))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if Rect2(0, 0, 130, 62).has_point(event.position):
				Game.change_scene_to_file("res://scenes/lighthouse/lighthouse.tscn", {})
				return
			_drag_start        = event.position.y
			_drag_scroll_start = _scroll_y
			_dragging          = true
		else:
			_dragging = false
	elif event is InputEventScreenDrag:
		if _dragging:
			_scroll_y = clampf(_drag_scroll_start - (event.position.y - _drag_start), 0.0, _max_scroll)
	elif event is InputEventMouseButton:
		if event.pressed:
			if Rect2(0, 0, 130, 62).has_point(event.position):
				Game.change_scene_to_file("res://scenes/lighthouse/lighthouse.tscn", {})
				return
			match event.button_index:
				MOUSE_BUTTON_WHEEL_DOWN:
					_scroll_y = clampf(_scroll_y + 44.0, 0.0, _max_scroll)
				MOUSE_BUTTON_WHEEL_UP:
					_scroll_y = clampf(_scroll_y - 44.0, 0.0, _max_scroll)
				MOUSE_BUTTON_LEFT:
					_drag_start        = event.position.y
					_drag_scroll_start = _scroll_y
					_dragging          = true
		else:
			_dragging = false
	elif event is InputEventMouseMotion:
		if _dragging:
			_scroll_y = clampf(_drag_scroll_start - (event.position.y - _drag_start), 0.0, _max_scroll)
