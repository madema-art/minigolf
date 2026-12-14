extends Node3D
const Stage = preload("res://lounge.gd")
const Golfer = preload("res://golfer.gd")
const Course = preload("res://course.gd")
const Roll = preload("res://roll.gd")
var ui = preload("res://panel.gd").new()
var stand
var model
var player = 0
var roster = [0]
var cards = [[]]
var scene
var golfer
var ball
var props
var c
var b
var radio = preload("res://radio.gd").new()
var cam = Camera3D.new()
var mood = 0
var lost = false
var voice = 0
var pitch = 0
var pan = Vector2.ZERO
var fast = false
var playback
var strike_time
var floor_shadow
var shot_clock = 0.
var planner = preload("res://strategy.gd")
var aim = 0.
var phase = "aim"
var timer = 0.
var power = 0.
var strokes = 0
var survey = false
var yaw = 0.
var zoom = 1.
var index = 0
var target = Vector3.ZERO
var snap = true
var shade
var dots = []


func _ready():
	add_child(cam)
	add_child(radio)
	cam.fov = 54
	cam.far = 350
	var light = DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-46, -30, 0)
	light.light_energy = .86
	var env = Environment.new()
	cam.environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.sky.sky_material = ShaderMaterial.new()
	env.sky.sky_material.shader = preload("res://art/sky.gdshader")
	env.background_color = Color("27204d")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ffedfc")
	env.ambient_light_energy = .52
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	load_hole()
	ui.setup(self)
	if "--benchmark" in OS.get_cmdline_user_args():
		ui.party = [0]
		ui.open("")
		begin()


func preview(d):
	if is_instance_valid(model):
		model.queue_free()
	model = Golfer.new()
	stand.add_child(model)
	model.build(d)


func begin():
	player = 0
	roster = ui.party.duplicate()
	if ui.mode == 1:
		roster.append_array([(roster[0] + 2) % 6, (roster[0] + 4) % 6])
	cards = []
	for i in roster:
		cards.append([])
	index = ui.tee if ui.mode == 3 else 0
	load_hole()


func total(row):
	return row.reduce(func(a, v): return a + v, 0)


func cpu():
	return ui.mode == 1 and player > 0


func finish():
	phase = "cup"
	timer = 0.
	cards[player].append(strokes)
	if not cpu():
		var best = ui.data.best
		best[index] = min(best.get(index, 999), strokes)
		if strokes == 1:
			best.aces = best.get("aces", 0) + 1
		if index == 17 and ui.mode != 3:
			best.round = min(best.get("round", 999), total(cards[player]))
		ui.store()
	radio.tone(88, .82, 1)
	radio.tone(65 + voice * 3 + pitch, .61, 2, 1)
	radio.tone(40, 1.1, 3, 2, .26)


func advance():
	if ui.mode == 3:
		begin()
		return
	if player + 1 < roster.size():
		player += 1
		load_hole()
	else:
		ui.open("between")


func next_hole():
	player = 0
	if index == 17:
		index = 0
		load_hole()
		ui.open("home")
	else:
		index += 1
		load_hole()
		ui.open("")


func scorecard(records = false):
	ui.pill(Rect2(54, 50, 1172, 620), ui.INK, 36)
	var ending = index == 17 and ui.screen == "between"
	ui.txt(
		96,
		128,
		"Club records" if records else ("Final scores" if ending else "Scorecard"),
		50,
		ui.GOLD
	)
	var best = ui.data.best
	var list = [[]] if records else cards
	for i in 18:
		var x = 310 + i * 44
		ui.txt(x, 202, "%02d" % (i + 1), 18, ui.MINT)
		ui.txt(x, 247, Course.HOLES[i][1], 20)
		for j in list.size():
			var v = best.get(i, "–") if records else (cards[j][i] if cards[j].size() > i else "–")
			ui.txt(x, 316 + j * 60, v, 22, ui.GOLD if str(v) == "1" else ui.CREAM)
	ui.txt(95, 202, "HOLE", 18, ui.MINT)
	ui.txt(95, 247, "Par")
	ui.txt(1110, 202, "TOTAL", 18, ui.MINT)
	ui.txt(1110, 247, total(Course.HOLES.map(func(h): return h[1])))
	for j in list.size():
		ui.txt(
			95, 316 + j * 60, "Best" if records else "%d  %s" % [j + 1, ui.nickname(roster[j])], 20
		)
		if not records:
			ui.txt(1110, 316 + j * 60, total(cards[j]), 23, ui.MINT)
	if records:
		ui.txt(
			95,
			440,
			(
				"Best round   %s          Holes in one   %s"
				% [best.get("round", "–"), best.get("aces", 0)]
			),
			28,
			ui.GOLD
		)
	elif ending and cards.size() > 1:
		var sums = cards.map(total)
		var winners = []
		for i in cards.size():
			if sums[i] == sums.min():
				winners.append("P%d" % (i + 1))
		ui.txt(95, 554, "Club champion    " + ", ".join(winners), 27, ui.GOLD)
	ui.txt(
		95,
		618,
		(
			("A    Finish round" if ending else "A    Next hole")
			if ui.screen == "between"
			else "B    Return"
		),
		24,
		ui.MINT
	)


func load_hole():
	playback = null
	if scene:
		scene.queue_free()
	scene = Stage.new()
	add_child(scene)
	c = Course.new(index)
	b = Roll.new(c)
	props = scene.green(c)
	scene.venue(c, index)
	scene.effects(c)
	scene.theme_hole(c, index, props)
	shade = scene.disc(scene, Vector3.ZERO, .135, .005, "16234c88")
	dots = []
	for i in 12:
		dots.append(scene.orb(scene, Vector3.ZERO, Vector3.ONE * .043, "fffbd9", .5))
	ball = scene.orb(scene, Vector3.ZERO, Vector3.ONE * .21, "ffffff", .58)
	golfer = Golfer.new()
	scene.add_child(golfer)
	var d = ui.golfer(roster[player])
	voice = d.Voice
	pitch = d.Pitch - 5
	golfer.build(d)
	floor_shadow = scene.disc(scene, Vector3.ZERO, .56, .004, "14234244")
	floor_shadow.scale.z *= .72
	ball.material_override = scene.material(Golfer.COLORS[d.Ball], .42)
	stand = scene.group(scene, Vector3(0, 1.6, 3))
	scene.disc(stand, Vector3.DOWN * .19, 1.54, .36, scene.NAVY)
	scene.ring(stand, Vector3.DOWN * .1, 1.54, .046, scene.AQUA)
	scene.disc(stand, Vector3.DOWN * .02, 1.46, .04, scene.PINK)
	scene.ring(stand, Vector3.ZERO, 1.35, .029, scene.GOLD)
	mood = 0
	fast = false
	strokes = 0
	snap = true
	address()


func address():
	phase = "aim"
	timer = 0.
	pan = Vector2.ZERO
	aim = (c.cup - b.pos).angle_to(Vector2.DOWN)
	yaw = 0.
	survey = false
	zoom = 1.
	golfer.position = c.world(b.pos)
	golfer.rotation.y = PI / 2 - aim
	golfer.position -= golfer.transform.basis.z * 1.08
	golfer.club.rotation.z = 0.


func _input(e):
	if e.is_echo():
		return
	var k = e.keycode if e is InputEventKey and e.pressed else -1
	var j = e.button_index if e is InputEventJoypadButton and e.pressed else -1
	if k == KEY_F11:
		var w = get_window()
		w.mode = 0 if w.mode == 3 else 3
	if ui.data.settings[8] and j in [0, 2]:
		j = 2 - j
	if ui.screen != "":
		ui.handle(e, k, j)
		return
	if j == JOY_BUTTON_BACK or k == KEY_TAB:
		ui.open("card")
		return
	if j == JOY_BUTTON_START or (k == KEY_ESCAPE and phase == "aim" and not survey):
		ui.open("pause")
		return
	if phase == "replay":
		if k in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER] or j in [0, 1]:
			end_replay()
		return
	if phase == "cup" and (k == KEY_X or j == 2):
		playback = b
		b = Roll.new(c)
		b.time = strike_time
		b.pos = playback.start
		b.shoot(aim, max(.045, power))
		phase = "replay"
		snap = true
		return
	if k == KEY_ESCAPE or j == 1:
		phase = "aim" if phase == "power" else phase
		survey = false
	if (k == KEY_Y or j == 3) and phase == "aim":
		survey = !survey
	if (
		e is InputEventMouseMotion
		and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		and phase == "aim"
	):
		aim += e.relative.x * .003
		place()
	if cpu() and phase != "cup":
		if k in [KEY_SPACE, KEY_ENTER] or j == 0:
			fast = true
		return
	if (k == KEY_N or j == 10) and ui.mode == 3:
		index = (index + 1) % Course.HOLES.size()
		load_hole()
	if (k == KEY_R or j == 9) and ui.mode == 3:
		load_hole()
	if (
		k in [KEY_SPACE, KEY_ENTER]
		or j == 0
		or (e is InputEventMouseButton and e.pressed and e.button_index == 1)
	):
		if phase == "cup":
			advance()
		elif phase == "aim":
			survey = false
			phase = "power"
			timer = 0.
		elif phase == "power":
			phase = "swing"
			timer = 0.


func end_replay():
	b = playback
	playback = null
	phase = "cup"
	snap = true


func axis(id, l, r):
	var a = Input.get_joy_axis(0, id)
	return (
		(a * abs(a) if abs(a) > .16 else 0.)
		+ float(Input.is_key_pressed(r))
		- float(Input.is_key_pressed(l))
	)


func _physics_process(dt):
	if ui.screen != "":
		return
	for i in 8 if fast and cpu() else 1:
		tick(dt)
		if ui.screen != "" or not fast:
			break


func place():
	golfer.rotation.y = PI / 2 - aim
	golfer.position = c.world(b.pos) - golfer.transform.basis.z * 1.08


func tick(dt):
	timer += dt
	b.step()
	if b.event != "":
		radio.tone(76 if b.event == "bank" else 89, .14 if b.event == "bank" else .6, 1, 1)
	if phase == "replay":
		if b.status != "rolling":
			end_replay()
		return
	if phase == "aim":
		if cpu():
			if timer > .45:
				var shot = planner.choose(b, .43 * player, .035 * sin(strokes * 3 + index + player))
				aim = shot[0]
				power = shot[1] * (.96 + .018 * player)
				place()
				timer = 0.
				phase = "swing"
			return
		if timer > 1.2:
			mood = 0
		var turn = axis(0, KEY_LEFT, KEY_RIGHT)
		if survey:
			pan += Vector2(turn, -axis(1, KEY_UP, KEY_DOWN)) * dt * 7.
			pan = pan.limit_length(c.cup.y * .6)
			return
		if turn:
			aim += dt * turn * (.13 if Input.is_key_pressed(KEY_SHIFT) else 1.25)
			place()
	elif phase == "power":
		power = pingpong(timer * .72, 1.)
	elif phase == "swing":
		golfer.club.rotation.z = -sin(timer * PI / .36) * (.13 + power * .62)
		if timer >= .36:
			shot_clock = 0.
			strike_time = b.time
			b.shoot(aim, max(.045, power))
			radio.tone(67, .16, 1)
			radio.tone(52, .06, 1, 2)
			if not cpu() and ui.data.settings[5]:
				Input.start_joy_vibration(0, .32, power * .5, .09)
			phase = "roll"
			strokes += 1
	elif phase == "roll":
		if b.vel.length() > 1. and b.lift <= 0. and timer > shot_clock:
			radio.tone(59, .11, 1, 2, .006 * b.vel.length())
			shot_clock = timer + .083
		golfer.club.rotation.z = sin(clamp((timer - .36) * 6., 0., PI)) * .45 * power
		if b.status == "cup":
			finish()
		elif b.status != "rolling":
			lost = b.status == "lost"
			mood = -1 if lost or b.near else 0
			if mood:
				radio.tone(48 + voice * 3 + pitch, .45, 2, 1)
			address()
	elif phase == "cup" and cpu() and timer > .9:
		advance()


func _process(dt):
	if "--benchmark" in OS.get_cmdline_user_args():
		benchmark()
	var dressing = (
		ui.screen in ["home", "choose", "templates", "edit", "delete", "settings", "records"]
		and is_instance_valid(model)
	)
	stand.visible = dressing
	golfer.visible = not dressing

	if dressing:
		var t = Time.get_ticks_msec() * .001
		scene.animate(t, false)
		model.rotation.y = ui.angle + .15 * sin(t)
		model.pose(t, 0)
		var center = stand.position + Vector3(-1.36, 1.29, 0) * ui.zoom
		cam.position = center + Vector3(0, .57, 4.64) * ui.zoom
		cam.look_at(center)
		snap = true
		return
	if ui.screen != "":
		return
	yaw += dt * axis(2, KEY_A, KEY_D) * (.5 + .1 * ui.data.settings[4])
	zoom = clamp(zoom + dt * (axis(5, KEY_W, KEY_S) - Input.get_joy_axis(0, 4)), .5, 2.)
	for i in props.size():
		var o = c.props[i]
		var p = c.world(c.center(o, b.time))
		if not c.active(o, b.time):
			p.y -= 2.
		props[i].position = p
	ball.position = c.world(b.pos, .105 + b.lift)
	ball.visible = phase != "cup"
	var dir = Vector3(sin(aim), 0, -cos(aim))
	var focus = ball.position
	scene.animate(b.time, phase == "cup")
	golfer.pose(
		b.time, 1 if phase == "cup" and strokes <= c.par else (-1 if phase == "cup" else mood)
	)
	floor_shadow.position = golfer.position + Vector3.UP * .012
	floor_shadow.rotation.x = atan(c.grade(-golfer.position.z))
	shade.position = c.world(b.pos, .012)
	shade.rotation.x = atan(c.grade(b.pos.y))
	for i in dots.size():
		var p = b.pos + Vector2(dir.x, -dir.z) * (.33 + i * .154)
		dots[i].position = c.world(p, .045)
		dots[i].visible = phase in ["aim", "power"]
	var eye = focus - dir.rotated(Vector3.UP, yaw) * 4.8 * zoom + Vector3.UP * 2.65 * zoom
	var look = focus + dir * 2.45 + Vector3.UP * .11
	if survey:
		look = c.world(c.cup * .5 + pan)
		eye = look + Vector3(0, 1.37 * c.cup.y + 4, 4).rotated(Vector3.UP, yaw) * zoom
	elif phase == "cup" and not ui.data.settings[6]:
		look = golfer.position + Vector3.UP * 1.25
		eye = look + golfer.transform.basis.z * 3.7 + Vector3.UP * .35
	elif phase == "replay":
		eye = focus + Vector3(2.4, 3.6, 3.8)
		look = focus
	elif phase == "roll":
		eye += Vector3.UP * 1.35
		look = focus + dir
	var f = 1. if snap or ui.data.settings[6] else 1 - exp(-dt * 9)
	if not survey and phase != "cup":
		for i in props.size():
			var p = props[i].position
			var closest = Geometry3D.get_closest_point_to_segment(p, focus, eye)
			if (
				p.distance_to(closest) < c.props[i][3] + .54
				and p.distance_to(focus) < eye.distance_to(focus)
			):
				eye = focus + (eye - focus) * .55 + Vector3.UP * 2.8
				break
	cam.position = cam.position.lerp(eye, f)
	target = target.lerp(look, f)
	cam.look_at(target)
	snap = false
	ui.queue_redraw()


func paint():
	if ui.screen != "":
		return
	ui.pill(Rect2(32, 28, 467, 68), ui.INK, 22)
	ui.txt(54, 71, "%02d" % [index + 1], 30, ui.GOLD)
	ui.txt(114, 70, c.name, 24)
	ui.txt(405, 69, "PAR %d" % c.par, 18, ui.MINT)
	ui.pill(Rect2(897, 28, 350, 68), ui.INK, 22)
	ui.txt(921, 69, ("CPU " if cpu() else "P%d  " % (player + 1)) + ui.nickname(roster[player]), 20)
	ui.txt(1130, 69, "PUTTS  %d" % strokes, 20, ui.GOLD)
	if ui.data.settings[7]:
		ui.txt(
			943,
			128,
			(
				"%d FPS   •   %.1f ms"
				% [Engine.get_frames_per_second(), 1000. / max(1, Engine.get_frames_per_second())]
			),
			20
		)
	if phase in ["power", "aim"]:
		ui.pill(Rect2(32, 107, 202, 42), ui.INK, 14)
		ui.txt(51, 135, "Cup    %.1f m" % b.pos.distance_to(c.cup), 20, ui.MINT)
	if phase == "power":
		ui.pill(Rect2(286, 585, 708, 98), ui.INK, 27)
		ui.txt(315, 621, "A    Lock power", 20, ui.MINT)
		ui.txt(543, 621, "Flat roll   %.1f m" % (Roll.speed(power) ** 2 / 3.3), 19)
		ui.txt(888, 621, "%d%%" % roundi(power * 100), 23, ui.GOLD)
		ui.pill(Rect2(314, 636, 650, 21), Color("404366"), 10)
		if power > .01:
			ui.pill(Rect2(314, 636, 650 * power, 21), ui.GOLD, 7)
		for i in range(1, 10):
			ui.draw_line(
				Vector2(314 + 65 * i, 636), Vector2(314 + 65 * i, 657 if i == 5 else 645), ui.INK, 3
			)
	elif phase == "cup":
		ui.pill(Rect2(345, 526, 590, 155), ui.INK, 36)
		var result = (
			"Hole in one!"
			if strokes == 1
			else {-2: "Eagle!", -1: "Birdie!", 0: "Par", 1: "Bogey"}.get(
				strokes - c.par, "%+d to par" % (strokes - c.par)
			)
		)
		ui.txt(345, 601, result, 55, ui.GOLD, 590, 1)
		ui.txt(
			345,
			649,
			("A    Play again" if ui.mode == 3 else "A    Continue") + "      /      X    Replay",
			22,
			ui.MINT,
			590,
			1
		)
	else:
		ui.pill(Rect2(311, 617, 658, 61), ui.INK, 26)
		var hint = "Aim    /    A or Space   Putt    /    Y   Survey"
		if survey:
			hint = "Right stick   Orbit    /    Triggers   Zoom    /    Y   Back"
		if phase == "replay":
			hint = "Replay    /    A   Skip"
		if phase == "roll":
			hint = "In motion"
		if cpu():
			hint = "Computer turn    /    A   Fast forward"
		if mood < 0 and phase == "aim":
			hint = "Back on the tee   /   A   Putt" if lost else "So close!    /    A   Putt"
		ui.txt(311, 656, hint, 21, ui.CREAM, 658, 1)


# Opt-in frame-time capture, including in release exports.
var sample = []
var stamp = 0


func benchmark():
	var now = Time.get_ticks_usec()
	if stamp > 0:
		sample.append((now - stamp) / 1000.)
	stamp = now
	if sample.size() >= 40:
		sample = sample.slice(10)
		sample.sort()
		print("Frames ", get_viewport().size, "  p50 ", sample[15], " ms  p95 ", sample[28], " ms")
		get_tree().quit()
