extends Node

const SAMPLE_RATE := 22050

var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer

var _wav_zapp: AudioStreamWAV
var _wav_hit: AudioStreamWAV
var _wav_lose_life: AudioStreamWAV
var _wav_star: AudioStreamWAV
var _wav_win: AudioStreamWAV
var _wav_game_over: AudioStreamWAV
var _wav_click: AudioStreamWAV
var _wav_bgm: AudioStreamWAV

func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_players.append(p)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -14.0
	add_child(_bgm_player)

	_wav_zapp = _make_sweep(420.0, 1180.0, 0.16, 0.35)
	_wav_hit = _make_sweep(210.0, 90.0, 0.14, 0.45)
	_wav_lose_life = _make_notes([330.0, 220.0], 0.12, 0.4)
	_wav_star = _make_sweep(660.0, 1320.0, 0.12, 0.35)
	_wav_win = _make_notes([523.25, 659.25, 783.99, 1046.5], 0.11, 0.38)
	_wav_game_over = _make_notes([392.0, 349.23, 311.13, 261.63], 0.18, 0.4)
	_wav_click = _make_sweep(700.0, 900.0, 0.045, 0.25)
	_wav_bgm = _make_bgm_loop()

	_bgm_player.stream = _wav_bgm
	update_music_state()

func _exit_tree() -> void:
	if _bgm_player:
		_bgm_player.stop()
		_bgm_player.stream = null
	for p in _sfx_players:
		p.stop()
		p.stream = null
	_wav_zapp = null
	_wav_hit = null
	_wav_lose_life = null
	_wav_star = null
	_wav_win = null
	_wav_game_over = null
	_wav_click = null
	_wav_bgm = null

func update_music_state() -> void:
	if GameData.music_enabled:
		if not _bgm_player.playing:
			_bgm_player.play()
	else:
		_bgm_player.stop()

func _play_sfx(stream: AudioStreamWAV, pitch: float = 1.0) -> void:
	if not GameData.sound_enabled or stream == null:
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = pitch
			p.play()
			return
	_sfx_players[0].stream = stream
	_sfx_players[0].pitch_scale = pitch
	_sfx_players[0].play()

func play_zapp() -> void:
	_play_sfx(_wav_zapp)

func play_hit() -> void:
	_play_sfx(_wav_hit)

func play_lose_life() -> void:
	_play_sfx(_wav_lose_life)

func play_star_pop(idx: int = 0) -> void:
	_play_sfx(_wav_star, 1.0 + idx * 0.12)

func play_win() -> void:
	_play_sfx(_wav_win)

func play_game_over() -> void:
	_play_sfx(_wav_game_over)

func play_click() -> void:
	_play_sfx(_wav_click)

func _make_sweep(f0: float, f1: float, dur: float, amp: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := lerpf(f0, f1, t)
		var env := (1.0 - t) * minf(1.0, t * 15.0)
		phase += TAU * freq / float(SAMPLE_RATE)
		var sample := int(clampf(sin(phase) * env * amp, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _build_wav(data, false)

func _make_notes(freqs: Array, note_dur: float, amp: float) -> AudioStreamWAV:
	var note_samples := int(SAMPLE_RATE * note_dur)
	var total := note_samples * freqs.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	var idx := 0
	for f in freqs:
		var phase := 0.0
		for i in range(note_samples):
			var t := float(i) / float(note_samples)
			var env := (1.0 - t * 0.8) * minf(1.0, t * 20.0)
			phase += TAU * float(f) / float(SAMPLE_RATE)
			var sample := int(clampf(sin(phase) * env * amp, -1.0, 1.0) * 32767.0)
			data.encode_s16(idx * 2, sample)
			idx += 1
	return _build_wav(data, false)

func _make_bgm_loop() -> AudioStreamWAV:
	# Calm 8-note pentatonic puzzle loop (~4 seconds)
	var notes := [261.63, 329.63, 392.0, 523.25, 392.0, 329.63, 293.66, 392.0]
	var note_dur := 0.5
	var note_samples := int(SAMPLE_RATE * note_dur)
	var total := note_samples * notes.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	var idx := 0
	for f in notes:
		var phase := 0.0
		for i in range(note_samples):
			var t := float(i) / float(note_samples)
			var env := sin(PI * t) * 0.25
			phase += TAU * float(f) / float(SAMPLE_RATE)
			var val := (sin(phase) + 0.2 * sin(phase * 2.0)) * env
			var sample := int(clampf(val, -1.0, 1.0) * 32767.0)
			data.encode_s16(idx * 2, sample)
			idx += 1
	return _build_wav(data, true)

func _build_wav(data: PackedByteArray, looping: bool) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	if looping:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = data.size() >> 1
	return wav
