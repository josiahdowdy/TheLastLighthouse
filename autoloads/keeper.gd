extends Node

signal dissolution_changed(amount: float)
signal keeper_transcended

const HUNGER_RATE: float = 0.00018

var dissolution: float = 0.0
var hunger: float      = 0.0

func _ready() -> void:
	StarEnergy.energy_changed.connect(_on_star_energy_changed)

func _process(delta: float) -> void:
	var rate: float = HUNGER_RATE * (1.0 - dissolution * 0.75)
	if PowerGrid.is_powered("quarters"):
		rate *= 0.7
	hunger = minf(1.0, hunger + rate * delta)

func eat(nutrition: float) -> void:
	hunger = maxf(0.0, hunger - nutrition)

func get_opacity() -> float:
	return lerpf(1.0, 0.45, dissolution)

func reset() -> void:
	dissolution = 0.0
	hunger      = 0.0
	dissolution_changed.emit(dissolution)

func _on_star_energy_changed(new_energy: float) -> void:
	dissolution = 1.0 - new_energy
	dissolution_changed.emit(dissolution)
	if dissolution >= 1.0:
		keeper_transcended.emit()
