extends Node

const SAVE_PATH := "user://iron_shadow_cosmetics.cfg"
const OUTFITS := {
	"vanguard": [
		{"id":"standard","name":"FIELD STANDARD","level":1,"body":Color(0.16,0.20,0.18),"accent":Color(0.36,0.42,0.32),"helmet":Color(0.10,0.14,0.12)},
		{"id":"arctic","name":"ARCTIC PATROL","level":3,"body":Color(0.28,0.38,0.46),"accent":Color(0.66,0.76,0.82),"helmet":Color(0.16,0.24,0.32)},
		{"id":"ember","name":"EMBER SIGNAL","level":6,"body":Color(0.30,0.18,0.14),"accent":Color(0.78,0.42,0.20),"helmet":Color(0.18,0.10,0.08)},
		{"id":"midnight","name":"MIDNIGHT OPS","level":10,"body":Color(0.075,0.09,0.14),"accent":Color(0.30,0.40,0.58),"helmet":Color(0.035,0.045,0.075)}
	],
	"recon": [
		{"id":"standard","name":"FIELD STANDARD","level":1,"body":Color(0.20,0.24,0.29),"accent":Color(0.48,0.55,0.64),"helmet":Color(0.12,0.16,0.22)},
		{"id":"arctic","name":"ARCTIC PATROL","level":3,"body":Color(0.30,0.42,0.50),"accent":Color(0.72,0.82,0.88),"helmet":Color(0.17,0.27,0.35)},
		{"id":"ember","name":"EMBER SIGNAL","level":6,"body":Color(0.34,0.20,0.17),"accent":Color(0.86,0.48,0.26),"helmet":Color(0.20,0.12,0.10)},
		{"id":"midnight","name":"MIDNIGHT OPS","level":10,"body":Color(0.08,0.10,0.17),"accent":Color(0.36,0.48,0.68),"helmet":Color(0.04,0.05,0.09)}
	],
	"support": [
		{"id":"standard","name":"FIELD STANDARD","level":1,"body":Color(0.24,0.19,0.15),"accent":Color(0.62,0.43,0.25),"helmet":Color(0.16,0.13,0.10)},
		{"id":"arctic","name":"ARCTIC PATROL","level":3,"body":Color(0.29,0.39,0.44),"accent":Color(0.70,0.78,0.80),"helmet":Color(0.15,0.23,0.29)},
		{"id":"ember","name":"EMBER SIGNAL","level":6,"body":Color(0.34,0.20,0.14),"accent":Color(0.84,0.46,0.19),"helmet":Color(0.19,0.10,0.07)},
		{"id":"midnight","name":"MIDNIGHT OPS","level":10,"body":Color(0.09,0.10,0.14),"accent":Color(0.36,0.42,0.60),"helmet":Color(0.04,0.045,0.07)}
	]
}

var selected_outfits := {"vanguard":"standard","recon":"standard","support":"standard"}

func _ready() -> void:
	load_data()

func get_outfits(profile_id: String) -> Array:
	return OUTFITS.get(profile_id, OUTFITS["vanguard"]).duplicate(true)

func is_unlocked(profile_id: String, outfit_id: String) -> bool:
	for outfit in get_outfits(profile_id):
		if str(outfit["id"]) == outfit_id:
			return Progression.level >= int(outfit["level"])
	return false

func get_selected_id(profile_id: String) -> String:
	return str(selected_outfits.get(profile_id, "standard"))

func select_outfit(profile_id: String, outfit_id: String) -> bool:
	if not is_unlocked(profile_id, outfit_id):
		return false
	selected_outfits[profile_id] = outfit_id
	save_data()
	return true

func get_palette(profile_id: String) -> Dictionary:
	var selected_id := get_selected_id(profile_id)
	for outfit in get_outfits(profile_id):
		if str(outfit["id"]) == selected_id and Progression.level >= int(outfit["level"]):
			return {"body":outfit["body"],"accent":outfit["accent"],"helmet":outfit["helmet"]}
	var base := CharacterRoster.get_profile(profile_id)
	return {"body":base["body_tint"],"accent":base["accent_tint"],"helmet":base["helmet_tint"]}

func save_data() -> void:
	var config := ConfigFile.new()
	for profile_id in selected_outfits:
		config.set_value("outfits", profile_id, selected_outfits[profile_id])
	config.save(SAVE_PATH)

func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	for profile_id in selected_outfits:
		var candidate := str(config.get_value("outfits", profile_id, "standard"))
		selected_outfits[profile_id] = candidate if is_unlocked(profile_id, candidate) else "standard"
