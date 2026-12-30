extends RefCounted
class_name CharacterRoster

const PROFILES := {
	"vanguard": {
		"display_name": "VANGUARD",
		"callsign": "KAI",
		"description": "Armoured frontline specialist",
		"torso_width": 0.36,
		"torso_height": 0.74,
		"shoulder_width": 0.82,
		"leg_width": 0.19,
		"helmet_width": 0.27,
		"gear_style": "heavy",
		"body_tint": Color(0.16, 0.20, 0.18, 1.0),
		"accent_tint": Color(0.36, 0.42, 0.32, 1.0),
		"helmet_tint": Color(0.10, 0.14, 0.12, 1.0)
	},
	"recon": {
		"display_name": "RECON",
		"callsign": "NOVA",
		"description": "Lightweight scout with visor and comms",
		"torso_width": 0.27,
		"torso_height": 0.62,
		"shoulder_width": 0.64,
		"leg_width": 0.145,
		"helmet_width": 0.22,
		"gear_style": "recon",
		"body_tint": Color(0.20, 0.24, 0.29, 1.0),
		"accent_tint": Color(0.48, 0.55, 0.64, 1.0),
		"helmet_tint": Color(0.12, 0.16, 0.22, 1.0)
	},
	"support": {
		"display_name": "SUPPORT",
		"callsign": "ROOK",
		"description": "Field support specialist with utility kit",
		"torso_width": 0.34,
		"torso_height": 0.70,
		"shoulder_width": 0.76,
		"leg_width": 0.185,
		"helmet_width": 0.25,
		"gear_style": "support",
		"body_tint": Color(0.24, 0.19, 0.15, 1.0),
		"accent_tint": Color(0.62, 0.43, 0.25, 1.0),
		"helmet_tint": Color(0.16, 0.13, 0.10, 1.0)
	}
}

static func get_profile(profile_id: String) -> Dictionary:
	return PROFILES.get(profile_id, PROFILES["vanguard"]).duplicate()
