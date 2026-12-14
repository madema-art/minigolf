extends Control
const Golfer = preload("res://golfer.gd")
const Course = preload("res://course.gd")
const TITLE = preload("res://art/title.ttf")
const INK = Color("141939")
const CREAM = Color("fff3d5")
const MINT = Color("53f2cf")
const GOLD = Color("ffbe57")
const HOME = [
	"Play round",
	"Tournament",
	"Local multiplayer",
	"Practice",
	"Alien Workshop",
	"Records",
	"Settings",
	"Quit"
]
const OPTIONS = [
	"Music",
	"Effects",
	"Voices",
	"Ambience",
	"Camera speed",
	"Vibration",
	"Reduced motion",
	"Show FPS",
	"Swap A / X"
]
var game
var data = preload("res://profile.gd").new()
var screen = "home"
var selected = 0
var rows = []
var hits = []
var pick = 0
var mode = 0
var party = []
var count = 2
var draft
var category = 0
var undo = []
var redo = []
var angle = 0.
var zoom = 1.
var held = 0
var wait = 0.
var alert = ""
var prev = ""
var tee = 0


func golfer(i):
	return Golfer.template(i) if i < 6 else data.custom[i - 6]


func nickname(i):
	if i < 6:
		return Golfer.NAMES[i]
	var d = golfer(i)
	return Golfer.OPTIONS.Alias[d.Alias] if d.get("Alias", 0) > 0 else "Guest %02d" % (i - 5)


func store():
	if not data.save():
		alert = "Save failed • Check disk space"


func setup(root):
	game = root
	game.radio.levels = levels()
	open("home")


func levels():
	return data.settings.slice(0, 4).map(func(v): return v / 10.)


func open(page):
	screen = page
	selected = 0
	held = 0
	if page in ["home", "choose", "templates", "edit"]:
		angle = .38
		zoom = 1.
		if page == "home":
			pick = 0
		preview()
	rebuild()


func preview():
	game.preview(draft if screen == "edit" else golfer(pick))


func fields():
	return Golfer.CATEGORIES.values()[category]


func rebuild():
	match screen:
		"home":
			rows = HOME
		"choose":
			rows = [
				"Golfer", "Tee off" if mode != 2 or party.size() + 1 == count else "Next player"
			]
			if mode == 3:
				rows.insert(1, "Hole")
			if mode == 2 and party.is_empty():
				rows.insert(1, "Players")
		"templates":
			rows = ["Template", "Customize", "Blank canvas"]
			if pick >= 6:
				rows += ["Duplicate", "Delete"]
		"delete":
			rows = ["Keep golfer", "Delete golfer"]
		"edit":
			rows = ["Category"] + fields() + ["Shuffle page", "Undo", "Redo", "Save golfer"]
		"settings":
			rows = OPTIONS
		"pause":
			rows = ["Resume", "Scorecard", "Settings", "Leave round"]
		"records", "card":
			rows = ["Return"]
		_:
			rows = []
	selected = clampi(selected, 0, max(0, rows.size() - 1))
	queue_redraw()


func value(k):
	match k:
		"Golfer", "Template":
			return nickname(pick)
		"Hole":
			return "%02d   %s" % [tee + 1, Course.HOLES[tee][0]]
		"Players":
			return str(count)
		"Category":
			return Golfer.CATEGORIES.keys()[category]
	if screen == "settings":
		var i = OPTIONS.find(k)
		var v = data.settings[i]
		return str(v) if i < 5 else ("On" if v else "Off")
	if screen == "edit" and draft.has(k):
		return str(Golfer.OPTIONS[k][draft[k]]) if Golfer.OPTIONS.has(k) else str(draft[k])
	return ""


func remember():
	undo.push_back(draft.duplicate())
	if undo.size() > 80:
		undo.pop_front()
	redo.clear()


func maximum(k):
	return Golfer.OPTIONS[k].size() - 1 if Golfer.OPTIONS.has(k) else 10


func shuffle(keys):
	remember()
	for k in keys:
		draft[k] = randi_range(0, maximum(k))
	preview()


func change(dir):
	if rows.is_empty():
		return
	var key = rows[selected]
	if key in ["Golfer", "Template"]:
		pick = wrapi(pick + dir, 0, 6 + data.custom.size())
		preview()
	elif key == "Hole":
		tee = wrapi(tee + dir, 0, Course.HOLES.size())
	elif key == "Players":
		count = wrapi(count + dir, 2, 5)
	elif key == "Category":
		category = wrapi(category + dir, 0, Golfer.CATEGORIES.size())
	elif screen == "settings":
		data.settings[selected] = wrapi(data.settings[selected] + dir, 0, 11 if selected < 5 else 2)
		game.radio.levels = levels()
	elif screen == "edit" and draft.has(key):
		remember()
		draft[key] = wrapi(draft[key] + dir, 0, maximum(key) + 1)
		preview()
	rebuild()


func back():
	match screen:
		"home":
			return
		"settings":
			store()
			open(prev)
		"delete", "edit":
			open("templates")
		"pause":
			open("")
		"card":
			open("pause")
		_:
			open("home")


func activate():
	if rows.is_empty():
		return
	var key = rows[selected]
	match key:
		"Quit":
			get_tree().quit()
		"Return", "Keep golfer", "Resume":
			back()
		"Leave round":
			game.roster = [0]
			game.player = 0
			game.index = 0
			game.load_hole()
			open("home")
		"Scorecard":
			open("card")
		"Settings":
			prev = screen
			open("settings")
		"Records":
			open("records")
		"Alien Workshop":
			open("templates")
		"Customize", "Blank canvas":
			if key == "Blank canvas":
				pick = 0
				draft = Golfer.template(0)
				draft.Crown = 0
				draft.Skin = 9
				draft.Suit = 7
				draft.Eyes = 1
			else:
				draft = golfer(pick).duplicate()
			undo.clear()
			redo.clear()
			category = 0
			open("edit")
		"Duplicate":
			data.custom.append(golfer(pick).duplicate())
			pick = data.custom.size() + 5
			store()
			open("templates")
		"Delete":
			open("delete")
		"Delete golfer":
			data.custom.remove_at(pick - 6)
			pick = 0
			store()
			open("templates")
		"Shuffle page":
			shuffle(fields())
		"Undo", "Redo":
			var src = undo if key == "Undo" else redo
			if src.size():
				var dest = redo if key == "Undo" else undo
				dest.push_back(draft)
				draft = src.pop_back()
				preview()
		"Save golfer":
			if pick >= 6:
				data.custom[pick - 6] = draft.duplicate()
			else:
				data.custom.append(draft.duplicate())
				pick = data.custom.size() + 5
			store()
			open("templates")
		"Next player", "Tee off":
			party.append(pick)
			if key == "Next player":
				pick = (pick + 1) % (6 + data.custom.size())
				open("choose")
			else:
				open("")
				game.begin()
		_:
			if screen == "home":
				mode = selected
				party = []
				open("choose")
			else:
				change(1)


func handle(e, k, j):
	if screen in ["records", "card"] and e is InputEventMouseButton and e.pressed:
		back()
		return
	if screen == "between":
		if k in [KEY_ENTER, KEY_SPACE] or j == 0 or (e is InputEventMouseButton and e.pressed):
			game.next_hole()
		return
	if (
		screen == "edit"
		and e is InputEventMouseMotion
		and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		and not rows.is_empty()
	):
		var field = rows[selected]
		if (
			draft.has(field)
			and not Golfer.OPTIONS.has(field)
			and e.position.x >= 235
			and e.position.x <= 400
		):
			draft[field] = clampi(roundi((e.position.x - 251) / 13.1), 0, 10)
			preview()
			return
	if e is InputEventMouseMotion:
		for i in hits.size():
			if hits[i].has_point(e.position):
				selected = i
	if e is InputEventMouseButton and e.pressed:
		for i in hits.size():
			if hits[i].has_point(e.position):
				selected = i
				if e.button_index == 1:
					var field = rows[i]
					if (
						screen == "edit"
						and draft.has(field)
						and not Golfer.OPTIONS.has(field)
						and e.position.x >= 235
						and e.position.x <= 400
					):
						remember()
						draft[field] = clampi(roundi((e.position.x - 251) / 13.1), 0, 10)
						preview()
					elif value(rows[i]) != "":
						change(-1 if e.position.x < hits[i].get_center().x else 1)
					else:
						activate()
				return
	if k in [KEY_ESCAPE, KEY_BACKSPACE] or j == 1:
		back()
	elif k in [KEY_ENTER, KEY_SPACE] or j == 0:
		activate()
	elif k == KEY_UP or j == 11:
		move(-1)
	elif k == KEY_DOWN or j == 12:
		move(1)
	elif k == KEY_LEFT or j == 13:
		change(-1)
	elif k == KEY_RIGHT or j == 14:
		change(1)
	elif screen == "edit":
		var key = rows[selected]
		if k == KEY_Y or j == 3:
			shuffle(draft.keys())
		if k == KEY_X or j == 2:
			shuffle([key] if draft.has(key) else fields())
		if k == KEY_R or j == JOY_BUTTON_BACK:
			remember()
			for field in [key] if draft.has(key) else fields():
				draft[field] = Golfer.template(draft.Family)[field]
			preview()
		if j in [9, 10] or k in [KEY_Q, KEY_E]:
			selected = 0
			change(1 if j == 10 or k == KEY_E else -1)
	queue_redraw()


func move(dir):
	if not rows.is_empty():
		selected = wrapi(selected + dir, 0, rows.size())
		game.radio.tone(79, .08, 1, 0, .18)


func _process(dt):
	if screen == "":
		return
	angle += dt * game.axis(2, KEY_A, KEY_D) * 2
	zoom = clamp(zoom + dt * (game.axis(5, KEY_W, KEY_S) - Input.get_joy_axis(0, 4)), .75, 1.5)
	var x = Input.get_joy_axis(0, 0)
	var y = Input.get_joy_axis(0, 1)
	var d = signi(roundi(y)) if abs(y) > abs(x) else 2 * signi(roundi(x))
	wait -= dt
	if d and (d != held or wait <= 0):
		if abs(d) == 1:
			move(d)
		else:
			change(signi(d))
		wait = .32 if held != d else .12
	held = d
	queue_redraw()


func pill(rect, color, r = 16):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(r)
	draw_style_box(style, rect)


func txt(x, y, t, size = 23, col = CREAM, width = -1, align = 0):
	draw_string(TITLE, Vector2(x, y), str(t), align, width, size, col)


func _draw():
	hits = []
	if screen == "":
		game.paint()
		return
	if screen in ["records", "card", "between"]:
		game.scorecard(screen == "records")
		return
	var editor = screen == "edit"
	var home = screen == "home"
	var w = 580 if screen == "choose" else 480
	pill(Rect2(36, 29, w, 658), Color("141939f5"), 35)
	txt(72, 82, "✦   SATURDAY    /    2265".replace("✦", "★"), 19, MINT)
	var titles = {
		"home": "Orbit Club",
		"choose": "Player %02d" % (party.size() + 1),
		"templates": "Alien Workshop",
		"edit": "Alien Workshop",
		"settings": "Settings",
		"pause": "Intermission",
		"delete": "Retire guest?"
	}
	txt(68, 158 if home else 137, titles[screen], 77 if home else 43, GOLD)
	if home:
		txt(74, 196, "INTERGALACTIC   MINI   GOLF", 21, CREAM)
	var step = 35 if editor else 49
	var top = 154 if editor else (225 if home else 176)
	for i in rows.size():
		var rect = Rect2(60, top + i * step, w - 48, step - 4)
		hits.append(rect)
		var active = i == selected
		if active:
			pill(rect, MINT, 12)
		var col = INK if active else CREAM
		var y = rect.position.y + step * .64
		txt(78, y, rows[i], 19 if editor else 23, col)
		var v = value(rows[i])
		if editor and draft.has(rows[i]) and not Golfer.OPTIONS.has(rows[i]):
			pill(Rect2(251, y - 10, 131, 5), Color("394962"), 2)
			draw_circle(Vector2(251 + 13.1 * draft[rows[i]], y - 8), 6, GOLD)
		if editor and Golfer.OPTIONS.get(rows[i]) == Golfer.COLORS:
			draw_circle(Vector2(305, y - 7), 10, Color(v))
		if v != "":
			txt(
				66,
				y,
				"‹  " + v + "  ›",
				18 if editor or v.length() > 16 else 21,
				col if active else MINT,
				w - 74,
				HORIZONTAL_ALIGNMENT_RIGHT
			)
		elif active:
			txt(w - 30, y, "›", 25, INK)
	txt(
		74,
		658,
		"X   Shuffle     Y   All     R   Reset" if editor else "A   Select      •      B   Back",
		18,
		GOLD
	)
	if screen in ["home", "choose", "templates", "edit"]:
		pill(Rect2(720, 605, 410, 58), INK, 29)
		txt(
			720,
			642,
			"A / D   Rotate     W / S   Zoom" if editor else nickname(pick),
			24,
			CREAM,
			410,
			HORIZONTAL_ALIGNMENT_CENTER
		)
	if alert:
		txt(600, 700, alert, 22)
