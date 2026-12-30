extends Node

const SAVE_PATH := "user://iron_shadow_story.cfg"
const STORIES := {
	"training_sector": {
		"title": "A QUIET SIGNAL", "chapter": "PROLOGUE", "location": "GREYBRIDGE TRAINING DISTRICT",
		"summary": "A routine readiness exercise is interrupted by an unknown signal across the fictional border region. The team is asked to verify the situation and keep the district calm.",
		"cast": "KAI • NOVA • ROOK • COMMANDER MIRA",
		"dialogue": [
			{"speaker": "COMMANDER MIRA", "line": "The exercise is paused. We have an unusual signal, but no confirmed explanation. Stay focused on the people around you."},
			{"speaker": "NOVA", "line": "I can review the public status feed. We should avoid jumping to conclusions."}
		],
		"choices": [
			{"id": "careful", "label": "Confirm the facts first", "result": "The team agrees to verify every report before drawing conclusions."},
			{"id": "people", "label": "Keep residents informed", "result": "The team makes clear communication and resident support its first priority."}
		]
	},
	"drone_sweep": {
		"title": "SIGNAL IN THE STATIC", "chapter": "CHAPTER 1", "location": "GREYBRIDGE — EAST BLOCK",
		"summary": "Several training units have stopped responding during the district exercise. Their harmless simulation network is being used to test the team's coordination and communication.",
		"cast": "KAI • NOVA • ROOK • ELIAS",
		"dialogue": [
			{"speaker": "ELIAS", "line": "The training network is inconsistent. This is a simulation fault, not proof of hostile activity."},
			{"speaker": "ROOK", "line": "Then let's keep the exercise controlled and make sure nobody is left behind."}
		],
		"choices": [
			{"id": "teamwork", "label": "Prioritize team coordination", "result": "The after-action note highlights clear communication and teamwork."},
			{"id": "review", "label": "Record every anomaly", "result": "The after-action note highlights careful observation and accurate reporting."}
		]
	},
	"evac_route": {
		"title": "THE WAY HOME", "chapter": "CHAPTER 2", "location": "GREYBRIDGE — CENTRAL DISTRICT",
		"summary": "A sudden citywide power interruption has disrupted public transport. The team is assigned to guide the remaining volunteers toward a safe, clearly marked meeting point.",
		"cast": "KAI • NOVA • ROOK • COMMANDER MIRA",
		"dialogue": [
			{"speaker": "COMMANDER MIRA", "line": "Our priority is the volunteers. Keep messages simple, stay together, and report when everyone reaches the meeting point."},
			{"speaker": "KAI", "line": "Understood. We will make sure the group knows where to go."}
		],
		"choices": [
			{"id": "reassure", "label": "Reassure the volunteers", "result": "The team report notes calm communication and support for the volunteers."},
			{"id": "account", "label": "Confirm everyone is accounted for", "result": "The team report notes careful headcounts and clear check-ins."}
		]
	},
	"power_grid": {
		"title": "LIGHTS OF GREYBRIDGE", "chapter": "CHAPTER 3", "location": "GREYBRIDGE — MUNICIPAL POWER DISTRICT",
		"summary": "A routine systems fault has left several public blocks without lighting. The team is sent to check the municipal status board and confirm that the district can safely resume normal service.",
		"cast": "KAI • NOVA • ROOK • ELIAS",
		"dialogue": [
			{"speaker": "ELIAS", "line": "The control network is reporting a harmless service interruption. We need a clear status check, not assumptions."},
			{"speaker": "NOVA", "line": "The illuminated markers lead to the municipal control point. I will keep the public status feed updated."}
		],
		"choices": [
			{"id": "careful", "label": "Verify the system status", "result": "The team records a verified status before reporting the district ready."},
			{"id": "people", "label": "Update local residents", "result": "The team prioritizes clear public updates while the service check is completed."}
		]
	},
	"safe_passage": {
		"title": "A CLEAR WAY FORWARD", "chapter": "CHAPTER 4", "location": "GREYBRIDGE — RIVERSIDE WALK",
		"summary": "A community group needs help reaching a designated safe meeting point while public transport remains paused. The team is assigned to guide the group calmly along a clearly marked pedestrian route.",
		"cast": "KAI • NOVA • ROOK • COMMANDER MIRA",
		"dialogue": [
			{"speaker": "COMMANDER MIRA", "line": "Keep the route simple and stay with the group. Their comfort and clear information come first."},
			{"speaker": "ROOK", "line": "The guide markers are visible. We can make sure everyone knows where the meeting point is."}
		],
		"choices": [
			{"id": "reassure", "label": "Keep everyone informed", "result": "The team report highlights calm guidance and helpful updates."},
			{"id": "account", "label": "Check that nobody is left behind", "result": "The team report highlights group coordination and regular check-ins."}
		]
	}
}

var selected_responses: Dictionary = {}
signal story_choice_changed(mission_id: String, choice_id: String)

func _ready() -> void:
	load_data()

func get_story(mission_id: String) -> Dictionary:
	var data: Dictionary = STORIES.get(mission_id, STORIES["training_sector"])
	return data.duplicate(true)

func get_choice_result(mission_id: String) -> String:
	var data := get_story(mission_id)
	var choice_id := str(selected_responses.get(mission_id, ""))
	for choice in data["choices"]:
		if choice["id"] == choice_id:
			return str(choice["result"])
	return "No briefing decision recorded yet."

func choose_response(mission_id: String, choice_id: String) -> bool:
	var data := get_story(mission_id)
	for choice in data["choices"]:
		if choice["id"] == choice_id:
			selected_responses[mission_id] = choice_id
			save_data()
			story_choice_changed.emit(mission_id, choice_id)
			return true
	return false

func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("story", "selected_responses", selected_responses)
	config.save(SAVE_PATH)

func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		var stored: Variant = config.get_value("story", "selected_responses", {})
		if stored is Dictionary:
			selected_responses = stored
