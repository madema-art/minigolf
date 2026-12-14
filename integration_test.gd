extends SceneTree
var g


func _init():
	run.call_deferred()


func press(button):
	var e = InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = true
	g._input(e)


func run():
	g = preload("res://club.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.radio.levels = [0, 0, 0, 0]
	var ui = g.ui
	ui.data = preload("res://profile.gd").new("user://round_test.cfg")
	var saved = ui.data.best.duplicate(true)
	for i in 4:
		press(JOY_BUTTON_DPAD_DOWN)
	press(0)
	press(12)
	press(0)
	assert(ui.screen == "edit")
	press(12)
	press(14)
	assert(ui.draft.Family == 1)
	press(1)
	press(1)
	press(0)
	press(12)
	press(0)
	assert(ui.screen == "")
	press(3)
	assert(g.survey)
	press(1)
	for i in 18:
		assert(g.index == i)
		await process_frame
		var attempt = 0
		while g.phase != "cup" and attempt < 12:
			var shot = g.planner.choose(g.b)
			g.aim = shot[0]
			g.place()
			press(0)
			assert(g.phase == "power")
			for t in roundi(shot[1] * 120 / .72):
				g.tick(1. / 120)
			press(0)
			assert(g.phase == "swing")
			for t in 1800:
				g.tick(1. / 120)
				if g.phase in ["aim", "cup"]:
					break
			attempt += 1
		print(i + 1, " ", attempt, " ", g.phase)
		assert(g.phase == "cup")
		press(2)
		assert(g.phase == "replay")
		for j in 1700:
			g.tick(1. / 120)
			if g.phase == "cup":
				break
		assert(g.phase == "cup" and g.cards[0].size() == i + 1)
		press(0)
		assert(ui.screen == "between")
		await process_frame
		press(0)
	assert(ui.screen == "home" and g.cards[0].size() == 18)
	ui.mode = 2
	ui.party = [1, 3, 4, 5]
	ui.open("")
	g.begin()
	for i in 4:
		assert(g.player == i)
		g.strokes = i + 1
		g.finish()
		g.advance()
		await process_frame
	assert(g.cards == [[1], [2], [3], [4]])
	g.next_hole()
	assert(g.index == 1 and g.player == 0)
	ui.mode = 1
	ui.party = [0]
	g.begin()
	g.strokes = 1
	g.finish()
	g.advance()
	for j in 22000:
		g.tick(1. / 120)
		if ui.screen == "between":
			break
	assert(ui.screen == "between" and g.cards[2].size() == 1)
	ui.data.best = saved
	ui.store()
	print("Round, controller, local and tournament checks passed")
	quit()
