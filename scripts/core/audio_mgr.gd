class_name AudioMgr
extends Node

# ==============================================================================
# ORIGINAL PROCEDURAL AUDIO ENGINE v12 (100% ROYALTY-FREE GENERATED WAV)
# Supports SFX, combat impacts, transformations, boss events, NPC interactions,
# footsteps, treasure discovery, and world-specific looping ambience.
# ==============================================================================
var enabled: bool = true
var players: Array = []
var amb_player: AudioStreamPlayer = null
var streams: Dictionary = {}
var ambience_streams: Dictionary = {}
var current_ambience: String = ""

func _ready() -> void:
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		players.append(p)
	amb_player = AudioStreamPlayer.new()
	amb_player.volume_db = -18.0
	add_child(amb_player)

	# Core UI & Exploration SFX
	streams["click"]     = _make_tone(640.0, 920.0, 0.06, 0.35, "sine")
	streams["npc"]       = _make_chord([523.25, 659.25], 0.16)
	streams["treasure"]  = _make_chord([587.33, 739.99, 880.0, 1174.66], 0.52)
	streams["jump"]      = _make_tone(260.0, 560.0, 0.12, 0.35, "sine")
	streams["step"]      = _make_tone(120.0, 70.0,  0.05, 0.22, "noise")
	streams["portal"]    = _make_tone(280.0, 960.0, 0.36, 0.48, "sine")

	# Combat, Transformations & Boss Audio Events
	streams["hit"]       = _make_tone(210.0, 55.0,  0.16, 0.72, "noise")
	streams["slash"]     = _make_tone(1250.0, 300.0, 0.14, 0.52, "saw")
	streams["charge"]    = _make_tone(180.0, 620.0, 0.32, 0.45, "sine")
	streams["beam"]      = _make_tone(320.0, 880.0, 0.46, 0.68, "saw")
	streams["zap"]       = _make_tone(1650.0, 420.0, 0.24, 0.56, "noise")
	streams["transform"] = _make_chord([220.0, 329.63, 440.0, 659.25, 880.0], 0.62)
	streams["boss_roar"] = _make_tone(145.0, 48.0,  0.48, 0.76, "noise")
	streams["victory"]   = _make_chord([523.25, 659.25, 783.99, 1046.5], 0.50)
	streams["levelup"]   = _make_chord([440.0, 554.37, 659.25, 880.0], 0.44)

	# Looping World-Specific Procedural Ambience
	ambience_streams["nexus"]  = _make_ambience(110.0, 165.0, 0.08, 0.14)
	ambience_streams["ocean"]  = _make_ambience(85.0,  120.0, 0.22, 0.12)
	ambience_streams["leaf"]   = _make_ambience(196.0, 293.6, 0.10, 0.10)
	ambience_streams["desert"] = _make_ambience(130.0, 175.0, 0.26, 0.11)
	ambience_streams["alien"]  = _make_ambience(146.8, 233.0, 0.12, 0.12)

func play_sfx(name: String, vol_db := -7.0) -> void:
	if not enabled or not streams.has(name): return
	for p in players:
		if not p.playing:
			p.stream = streams[name]
			p.volume_db = vol_db
			p.play()
			return

func set_world_ambience(loc_id: String) -> void:
	var key := "nexus"
	if loc_id in ["LOC_OP_FOOSHA", "LOC_OP_BARATIE", "LOC_OP_ARLONG", "LOC_OP_SABAODY", "LOC_OP_MARINEFORD", "LOC_DB_KAME", "LOC_NAR_WAVES"]:
		key = "ocean"
	elif loc_id in ["LOC_OP_ALABASTA", "LOC_NAR_SUNA", "LOC_DB_CELL_ARENA"]:
		key = "desert"
	elif loc_id in ["LOC_DB_NAMEK", "LOC_NAR_KAGE"]:
		key = "alien"
	elif loc_id != "LOC_NEXUS":
		key = "leaf"
	current_ambience = key
	if not enabled or amb_player == null or not ambience_streams.has(key):
		return
	if amb_player.stream != ambience_streams[key]:
		amb_player.stream = ambience_streams[key]
	if not amb_player.playing:
		amb_player.play()

func set_enabled(on: bool) -> void:
	enabled = on
	if amb_player:
		if not enabled: amb_player.stop()
		elif current_ambience != "" and ambience_streams.has(current_ambience):
			amb_player.stream = ambience_streams[current_ambience]
			amb_player.play()

func _make_tone(f0: float, f1: float, dur: float, amp: float, wave: String) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := lerpf(f0, f1, t)
		phase += TAU * freq / float(rate)
		var env := (1.0 - t) * minf(1.0, t * 25.0)
		var s := 0.0
		if wave == "sine": s = sin(phase)
		elif wave == "saw": s = fmod(phase / PI, 2.0) - 1.0
		else: s = randf_range(-1.0, 1.0) * 0.6 + sin(phase) * 0.4
		var v := clampi(int(s * env * amp * 32767.0), -32768, 32767)
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _make_chord(freqs: Array, dur: float) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(count)
		var env := (1.0 - t * 0.85) * minf(1.0, t * 18.0)
		var s := 0.0
		for fi in range(freqs.size()):
			var f: float = freqs[fi]
			if t >= float(fi) * 0.11:
				s += sin(TAU * f * (float(i) / float(rate))) / float(freqs.size())
		var v := clampi(int(s * env * 0.65 * 32767.0), -32768, 32767)
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _make_ambience(f0: float, f1: float, noise_amt: float, amp: float) -> AudioStreamWAV:
	var rate := 11025
	var dur := 2.0
	var count := int(rate * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var mod := 0.65 + 0.35 * sin(TAU * t)
		var raw_n := randf_range(-1.0, 1.0)
		lp = lp * 0.92 + raw_n * 0.08
		var s := (sin(TAU * f0 * (float(i) / float(rate))) * 0.45 + sin(TAU * f1 * (float(i) / float(rate))) * 0.30) * mod + lp * noise_amt
		var v := clampi(int(s * amp * 32767.0), -32768, 32767)
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = count
	wav.data = data
	return wav
