extends Node

const SAVE_PATH := "user://iron_shadow_progression.cfg"
const UPGRADE_COST := 1
const MAX_UPGRADE_LEVEL := 5

var experience := 0
var level := 1
var upgrade_points := 0
var upgrades := {"mobility": 0, "shield": 0, "pulse": 0}
signal progression_changed

func _ready() -> void:
	load_data()

func xp_to_next_level() -> int:
	return 100 + (level - 1) * 50

func add_experience(amount: int) -> void:
	if amount <= 0:
		return
	experience += amount
	while experience >= xp_to_next_level():
		experience -= xp_to_next_level()
		level += 1
		upgrade_points += 1
	save_data()
	progression_changed.emit()

func purchase_upgrade(upgrade_id: String) -> bool:
	if not upgrades.has(upgrade_id) or upgrade_points < UPGRADE_COST:
		return false
	if int(upgrades[upgrade_id]) >= MAX_UPGRADE_LEVEL:
		return false
	upgrades[upgrade_id] = int(upgrades[upgrade_id]) + 1
	upgrade_points -= UPGRADE_COST
	save_data()
	progression_changed.emit()
	return true

func get_upgrade_level(upgrade_id: String) -> int:
	return int(upgrades.get(upgrade_id, 0))

func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("career", "experience", experience)
	config.set_value("career", "level", level)
	config.set_value("career", "upgrade_points", upgrade_points)
	for key in upgrades:
		config.set_value("upgrades", key, upgrades[key])
	config.save(SAVE_PATH)

func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	experience = int(config.get_value("career", "experience", 0))
	level = maxi(1, int(config.get_value("career", "level", 1)))
	upgrade_points = int(config.get_value("career", "upgrade_points", 0))
	for key in upgrades:
		upgrades[key] = clampi(int(config.get_value("upgrades", key, 0)), 0, MAX_UPGRADE_LEVEL)

func reset_data() -> void:
	experience = 0
	level = 1
	upgrade_points = 0
	upgrades = {"mobility": 0, "shield": 0, "pulse": 0}
	save_data()
	progression_changed.emit()
