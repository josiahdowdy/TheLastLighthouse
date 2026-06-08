extends Node

signal energy_changed(new_energy: float)
signal act_changed(new_act: int)
signal star_died

const BASE_DRAIN_RATE: float = 0.0006
const ACT_THRESHOLDS: Array[float] = [0.80, 0.60, 0.35, 0.15]

var energy: float       = 1.0
var act: int            = 1
var drain_paused: bool  = false

func _process(delta: float) -> void:
	if drain_paused:
		return
	var draw: float = PowerGrid.get_total_draw()
	var rate: float = BASE_DRAIN_RATE * (1.0 + draw * 0.4)
	_set_energy(energy - rate * delta)

func _set_energy(val: float) -> void:
	var clamped: float = clampf(val, 0.0, 1.0)
	if absf(clamped - energy) < 0.000001:
		return
	energy = clamped
	energy_changed.emit(energy)
	PowerGrid.set_capacity(energy)
	_check_act()
	if energy <= 0.0:
		star_died.emit()
		call_deferred("_navigate_to_ending")

func _navigate_to_ending() -> void:
	Game.change_scene_to_file("res://scenes/ending/ending.tscn", {})

func _check_act() -> void:
	var new_act: int = 5
	if   energy > ACT_THRESHOLDS[0]: new_act = 1
	elif energy > ACT_THRESHOLDS[1]: new_act = 2
	elif energy > ACT_THRESHOLDS[2]: new_act = 3
	elif energy > ACT_THRESHOLDS[3]: new_act = 4
	if new_act != act:
		act = new_act
		act_changed.emit(act)

func tend(amount: float) -> void:
	_set_energy(energy + amount)

func reset() -> void:
	act           = 1
	drain_paused  = false
	_set_energy(1.0)

func get_act_name() -> String:
	match act:
		1: return "The Star Is Bright"
		2: return "The Star Dims"
		3: return "The Long Cooling"
		4: return "Near Darkness"
		_: return "The Dark"
