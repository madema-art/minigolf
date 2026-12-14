extends Node
var levels = [.38, .72, .55, .22]
var notes = {}
var tick = 0
var clock = 0.
var track


func _ready():
	var path = OS.get_executable_path().get_base_dir() + "/lounge.ogg"
	if FileAccess.file_exists(path):
		var music = AudioStreamOggVorbis.load_from_file(path)
		if music:
			music.loop = true
			track = AudioStreamPlayer.new()
			track.stream = music
			add_child(track)
			track.play()


func tone(note, length, channel, style = 0, level = .4):
	if levels[channel] <= 0:
		return
	var key = str(note, "/", length, "/", style)
	if not notes.has(key):
		var wave = AudioStreamWAV.new()
		wave.mix_rate = 22050
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		var data = PackedByteArray()
		data.resize(int(length * 22050) * 2)
		var freq = 440. * pow(2., (note - 69.) / 12.)
		for i in data.size() / 2:
			var t = i / 22050.
			var p = t * freq * TAU
			var v = sin(p) + .24 * sin(3.01 * p)
			if style == 1:
				v = sin(p + 1.8 * sin(31 * t))
			if style == 2:
				v = randf_range(-1., 1.)
			data.encode_s16(i * 2, int(21000 * v * exp(-5 * t / length) * min(1., t * 280)))
		wave.data = data
		notes[key] = wave
	var a = AudioStreamPlayer.new()
	add_child(a)
	a.stream = notes[key]
	a.volume_db = linear_to_db(levels[channel] * level)
	a.finished.connect(a.queue_free)
	a.play()


func _process(dt):
	if track:
		track.volume_db = linear_to_db(levels[0])
		return
	clock -= dt
	if clock > 0:
		return
	clock += .25
	var chord = [[41, 57, 60, 64], [38, 57, 60, 65], [43, 58, 62, 65], [36, 58, 62, 64]][
		(tick / 8) % 4
	]
	if tick % 4 == 0:
		tone(chord[0] + (7 if tick % 8 else 0), .65, 0)
	if tick % 8 in [0, 3, 6]:
		for i in range(1, 4):
			tone(chord[i], .48, 0, 0, .18)
	if tick % 4 == 2:
		tone(65, .12, 0, 2, .13)
	if tick % 16 in [1, 4, 7, 10, 12]:
		tone(chord[1 + tick % 3] + 12, .79, 0, 0, .27)
	if tick % 16 == 0:
		tone(34, 3., 3, 2, .024)
	tick += 1


func _exit_tree():
	for a in get_children():
		a.stop()
