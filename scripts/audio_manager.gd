extends Node

const SAMPLE_RATE := 22050
const MUSIC_DB := -13.0
const AMBIENCE_DB := -18.0
const EFFECT_DB := -7.0

var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var rain_player: AudioStreamPlayer
var footstep_elapsed := 0.0
var last_footstep_speed := 0.0
var current_weather := "clear"
var gameplay_audio := false

func _ready() -> void:
	music_player = _make_player("MusicPlayer", MUSIC_DB)
	ambience_player = _make_player("CityAmbiencePlayer", AMBIENCE_DB)
	rain_player = _make_player("RainAudioPlayer", AMBIENCE_DB - 2.0)
	music_player.stream = _make_music_loop()
	ambience_player.stream = _make_ambience_loop()
	rain_player.stream = _make_rain_loop()
	music_player.play()
	ambience_player.play()

func _make_player(player_name: String, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	player.volume_db = volume_db
	add_child(player)
	return player

func play_menu_music() -> void:
	gameplay_audio = false
	if not music_player.playing:
		music_player.play()
	ambience_player.volume_db = -25.0
	rain_player.volume_db = -80.0

func play_gameplay_audio() -> void:
	gameplay_audio = true
	if not music_player.playing:
		music_player.play()
	ambience_player.volume_db = AMBIENCE_DB
	_set_rain_mix(current_weather == "rain")

func set_weather(phase: String) -> void:
	current_weather = phase
	if gameplay_audio:
		_set_rain_mix(phase == "rain")

func _set_rain_mix(enabled: bool) -> void:
	var target_db := AMBIENCE_DB - 1.0 if enabled else -80.0
	rain_player.volume_db = target_db

func update_footsteps(speed: float, grounded: bool, delta: float) -> void:
	if not gameplay_audio or not grounded or speed < 1.0:
		footstep_elapsed = 0.0
		last_footstep_speed = speed
		return
	footstep_elapsed += delta
	var interval := 0.48 if speed < 5.8 else 0.32
	if footstep_elapsed >= interval:
		footstep_elapsed = 0.0
		play_effect("footstep")

func play_ui() -> void:
	_play_one_shot(_make_tone(620.0, 0.055, 0.22, true), EFFECT_DB - 5.0)

func play_interaction() -> void:
	_play_one_shot(_make_tone(880.0, 0.10, 0.28, true), EFFECT_DB - 2.0)

func play_pulse() -> void:
	_play_one_shot(_make_tone(190.0, 0.24, 0.45, false), EFFECT_DB)

func play_effect(effect_id: String) -> void:
	match effect_id:
		"footstep":
			_play_one_shot(_make_noise(0.075, 0.18), EFFECT_DB - 4.0)
		"success":
			_play_one_shot(_make_tone(740.0, 0.16, 0.3, true), EFFECT_DB - 1.0)
		"vehicle":
			_play_one_shot(_make_tone(120.0, 0.18, 0.28, false), EFFECT_DB - 3.0)
		_:
			play_ui()

func _play_one_shot(stream: AudioStreamWAV, volume_db: float) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _make_tone(frequency: float, duration: float, amplitude: float, descending: bool) -> AudioStreamWAV:
	var frames := maxi(1, int(SAMPLE_RATE * duration))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for index in range(frames):
		var t := float(index) / SAMPLE_RATE
		var envelope := 1.0 - float(index) / frames
		var pitch := frequency * (1.0 - 0.32 * float(index) / frames) if descending else frequency
		var sample := sin(TAU * pitch * t) * amplitude * envelope
		bytes.encode_s16(index * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream

func _make_noise(duration: float, amplitude: float) -> AudioStreamWAV:
	var frames := maxi(1, int(SAMPLE_RATE * duration))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for index in range(frames):
		var fade := 1.0 - float(index) / frames
		var sample := randf_range(-1.0, 1.0) * amplitude * fade
		bytes.encode_s16(index * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream

func _make_music_loop() -> AudioStreamWAV:
	var duration := 8.0
	var frames := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var notes := [110.0, 146.83, 174.61, 146.83]
	for index in range(frames):
		var t := float(index) / SAMPLE_RATE
		var chord_index := int(t / 2.0) % notes.size()
		var base: float = notes[chord_index]
		var pad := sin(TAU * base * t) * 0.12
		pad += sin(TAU * base * 1.5 * t) * 0.055
		pad += sin(TAU * base * 2.0 * t) * 0.025
		var pulse := 0.88 + 0.12 * sin(TAU * 0.125 * t)
		var sample := pad * pulse
		bytes.encode_s16(index * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	return stream

func _make_ambience_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 4
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for index in range(frames):
		var t := float(index) / SAMPLE_RATE
		var hum := sin(TAU * 54.0 * t) * 0.018 + sin(TAU * 81.0 * t) * 0.012
		var air := sin(TAU * 0.22 * t) * 0.012
		var sample := hum + air
		bytes.encode_s16(index * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	return stream

func _make_rain_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 3
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var previous := 0.0
	for index in range(frames):
		var noise := randf_range(-1.0, 1.0)
		previous = lerpf(previous, noise, 0.16)
		var sample := previous * 0.16
		bytes.encode_s16(index * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	return stream
