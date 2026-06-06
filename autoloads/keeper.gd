extends Node

signal dissolution_changed(amount: float)
signal keeper_transcended

# As the star dims the keeper dissolves — becomes thinner, needs less food,
# and eventually ascends entirely.
const HUNGER_RATE: float = 0.00018

var dissolution: float = 0.0   # 0 = solid self, 1 = fully ascended
var hunger: float = 0.0

func _ready() -> void:
	StarEnergy.energy_changed.connect(_on_star_energy_changed)

func _process(delta: float) -> void:
	# Dissolving keepers need less and less food
	var rate: float = HUNGER_RATE * (1.0 - dissolution * 0.75)
	if PowerGrid.is_powered("quarters"):
		rate *= 0.7
	hunger = minf(1.0, hunger + rate * delta)

func eat(nutrition: float) -> void:
	hunger = maxf(0.0, hunger - nutrition)

# How visible/solid the keeper appears (1.0 = fully present, 0.45 = almost gone)
func get_opacity() -> float:
	return lerpf(1.0, 0.45, dissolution)

func _on_star_energy_changed(new_energy: float) -> void:
	dissolution = 1.0 - new_energy
	dissolution_changed.emit(dissolution)
	if dissolution >= 1.0:
		keeper_transcended.emit()
