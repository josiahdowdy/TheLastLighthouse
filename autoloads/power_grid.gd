extends Node

signal power_changed(system_id: String, is_powered: bool)

const SYSTEM_COSTS: Dictionary = {
	"lens":         0.30,
	"radio":        0.15,
	"grow_lights":  0.20,
	"reading_lamp": 0.10,
	"quarters":     0.15,
}

var _state: Dictionary = {}
var _capacity: float = 1.0

func _ready() -> void:
	for key in SYSTEM_COSTS:
		_state[key] = false

func get_total_draw() -> float:
	var total: float = 0.0
	for sys_id in _state:
		if _state[sys_id]:
			total += SYSTEM_COSTS[sys_id]
	return total

func get_capacity() -> float:
	return _capacity

func set_capacity(cap: float) -> void:
	_capacity = maxf(0.0, cap)
	_trim_to_capacity()

func can_afford(system_id: String) -> bool:
	if _state.get(system_id, false):
		return true
	return get_total_draw() + SYSTEM_COSTS.get(system_id, 0.0) <= _capacity

func set_powered(system_id: String, powered: bool) -> bool:
	if powered and not can_afford(system_id):
		return false
	if _state.get(system_id, false) == powered:
		return true
	_state[system_id] = powered
	power_changed.emit(system_id, powered)
	return true

func toggle(system_id: String) -> bool:
	return set_powered(system_id, not _state.get(system_id, false))

func is_powered(system_id: String) -> bool:
	return _state.get(system_id, false)

func get_all_states() -> Dictionary:
	return _state.duplicate()

func reset() -> void:
	for key in _state:
		_state[key] = false
	power_changed.emit("", false)

func _trim_to_capacity() -> void:
	var powered: Array[String] = []
	for sys_id in _state:
		if _state[sys_id]:
			powered.append(sys_id)
	for sys_id in powered:
		if get_total_draw() <= _capacity:
			break
		_state[sys_id] = false
		power_changed.emit(sys_id, false)
