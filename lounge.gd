extends "res://studio.gd"
var guests = []
var ships = []
var planet


func saucer(parent, p, s):
	var u = group(parent, p)
	u.scale = Vector3.ONE * s
	orb(u, Vector3.ZERO, Vector3(4, .65, 4), WHITE, .1, .28)
	orb(u, Vector3.UP * .32, Vector3(2.05, 1.27, 2.05), "38afd3", .24, .45)
	ring(u, Vector3.ZERO, 1.98, .058, GOLD)
	disc(u, Vector3.DOWN * .31, .92, .12, NAVY)
	ring(u, Vector3.DOWN * .4, .82, .09, AQUA)
	return u


func venue(c, id):
	var end = c.cup.y
	planet = group(self, Vector3(13, 7, -end - 45))
	planet.rotation.z = .29
	planet.rotation.x = .24
	var radius = 13 if id != 4 else 18
	orb(planet, Vector3.ZERO, Vector3.ONE * radius * 2, "fd886c", .18)
	for i in 6:
		var h = (i - 3) * 1.3
		disc(
			planet,
			Vector3.UP * h,
			sqrt(radius * radius - h * h) + .18,
			.35 + i * .095,
			["f58a78", "ffc287", "fa9565"][i % 3],
			.21
		)
	for r in [1.24, 1.33, 1.39, 1.6, 1.68]:
		disc(planet, Vector3.ZERO, radius * r, .08, "ffd49825", .25)
		ring(planet, Vector3.ZERO, radius * r, .105 if r != 1.33 else .44, "ffdf99", .5)
	for i in 5:
		ships.append(saucer(self, Vector3(-20 + i * 10, i * 1.7 + 1, -end - 12 - i * 4), .58))
	if id == 16:
		return
	var center = Vector3(0, -4, -end * .5)
	disc(self, center, 23, .32, "483465")
	for r in [6, 10, 16, 21]:
		ring(self, center + Vector3.UP * .18, r, .045, "d67598")
	for i in 24:
		var a = TAU * i / 24
		var p = center + Vector3(sin(a), 0, cos(a)) * 22
		bar(self, p, p + Vector3(0, 10, 0), .145, "8278a9")
		bar(self, p, p + Vector3(0, 7, 0), .048, WHITE)
	for h in [.4, 1.15, 7.8, 8.3]:
		ring(self, center + Vector3.UP * h, 22, .14, GOLD if h < 2 else AQUA)
	for side in [-1, 1]:
		for i in 4:
			var p = Vector3(side * (8.8 + 1.25 * cos(i * 3)), 0, -i * 5 + 1)
			var booth = group(self, p)
			disc(booth, Vector3.DOWN * .47, 2.43, .55, NAVY)
			ring(booth, Vector3.DOWN * .25, 2.38, .075, PINK)
			disc(booth, Vector3.DOWN * .16, 2.33, .09, "ba6992")
			disc(booth, Vector3.UP * .4, .13, 1, GOLD)
			disc(booth, Vector3.UP * .89, 1.12, .095, WHITE)
			for s in [-1, 1]:
				var q = Vector3(s * 1.4, .24, 0)
				orb(booth, q, Vector3(1.12, .53, 1.12), PINK)
				orb(booth, q + Vector3(s * .35, .35, 0), Vector3(.55, 1.3, 1.2), PINK)
				var guest = group(booth, q + Vector3.UP * .27)
				guests.append(guest)
				var col = [AQUA, "ff9445", "bd7aff", GOLD][(i + side + s + 4) % 4]
				orb(guest, Vector3.UP * .42, Vector3(.76, .99, .72), col)
				orb(guest, Vector3.UP * .99, Vector3(.81, .78 if i % 2 else .52, .74), col)
				for k in i % 3 + 1:
					var eye = Vector3(-.32 * side, 1.06, (k - i % 3 * .5) * .19)
					orb(guest, eye, Vector3.ONE * .2, WHITE)
					orb(guest, eye + Vector3.LEFT * .086 * side, Vector3.ONE * .09, NAVY)
				bar(guest, Vector3.UP, Vector3(.13, 1.57, 0), .024, GOLD)
				orb(guest, Vector3(.13, 1.57, 0), Vector3.ONE * .16, PINK, .45)
				disc(booth, Vector3(.56 * s, 1.045, 0), .036, .32, GOLD)
				orb(booth, Vector3(.56 * s, 1.22, 0), Vector3(.31, .24, .31), AQUA)
			var roof = Vector3.UP * (4.6 + .48 * sin(i))
			orb(booth, roof, Vector3(5.6, .9, 5.6), WHITE)
			ring(booth, roof, 2.79, .065, PINK)
			disc(booth, roof, .072, 5.5, GOLD)
	var sign = group(self, Vector3(-5, 2.7, -end - 3.5))
	sign.rotation.z = .09
	orb(sign, Vector3.ZERO, Vector3(8.3, 2.66, .48), NAVY)
	var border = ring(sign, Vector3.ZERO, 4.19, .085, PINK, 1.)
	border.rotation.x = PI / 2
	border.scale.z = .33
	var title = Label3D.new()
	title.font = preload("res://art/title.ttf")
	title.text = "Orbit Club"
	title.font_size = 128
	title.pixel_size = .0102
	title.modulate = Color(WHITE)
	sign.add_child(title)
	title.position.z = .35
	for i in 4:
		box(sign, Vector3(3.65, 1, .4), Vector3(.074, 2 if i % 2 == 0 else 1.26, .08), GOLD, 1.).rotation.z = (
			i * PI / 4
		)


func animate(t, cheer):
	if ferry:
		ferry.position.x = 2.1 * sin(t * .7)
	for pair in moving:
		pair[0].rotation.y = t * pair[1]
	for i in guests.size():
		var g = guests[i]
		g.rotation.z = .09 * sin(t * 2 + i)
		g.position.y = .51 + (.35 * abs(sin(t * 6 + i)) if cheer else .046 * sin(t * 3 + i))
	for i in ships.size():
		ships[i].position.x = 27 * sin(.09 * t + i * 2.)
		ships[i].rotation.z = .16 * cos(.28 * t + i)


var moving = []
var ferry


func effects(c):
	for f in c.fields:
		if f[0] == "ferry":
			ferry = group(self, c.world(Vector2(0, f[2]), -.53))
			orb(ferry, Vector3.UP * .28, Vector3(5.6, .44, 5.6), WHITE)
			ring(ferry, Vector3.UP * .28, 2.78, .075, AQUA)
			box(ferry, Vector3.UP * .55, Vector3(4.6, .04, 3.6), "71e4d2")
			continue
		var n = group(self, c.world(Vector2(f[1], f[2]), .025))
		n.rotation.x = atan(c.grade(f[2]))
		var r = f[3]
		var color = GOLD if f[0] in ["spin", "sand", "pull"] else AQUA
		if f[0] == "warp":
			color = PINK
		ring(n, Vector3.ZERO, r, .032, color)
		disc(n, Vector3.ZERO, r, .008, Color(color + "47"))
		var pivot = group(n)
		moving.append([pivot, f[4] if f[0] == "spin" else .55])
		for i in 12:
			var a = TAU * i / 12
			var q = Vector3(sin(a), 0, cos(a)) * r * .86
			box(pivot, q, Vector3(r * .12, .024, .06), WHITE, .45).rotation.y = a + .44
		if f[0] == "jump":
			for i in 3:
				for side in [-1, 1]:
					bar(
						n,
						Vector3(0, .03, .55 * i - .7),
						Vector3(.62 * side, .03, .55 * i - .23),
						.05,
						AQUA,
						.7
					)
		if f[0] == "warp":
			for i in 5:
				ring(n, Vector3.UP * .12 * i, r * (1. - i * .08), .026, color)
			ring(self, c.world(Vector2(f[4], f[5]), .02), .6, .05, AQUA)


func theme_hole(c, id, props):
	for i in props.size():
		var n = props[i]
		var o = c.props[i]
		var r = o[3]
		match o[0]:
			"planet":
				orb(n, Vector3.UP * r, Vector3.ONE * 2 * r, "fa9665", .1)
				ring(n, Vector3.UP * r, r * 1.51, .08, GOLD).rotation.z = .29
			"plant":
				for j in 9:
					var stem = group(n)
					stem.rotation.y = j * TAU / 9
					orb(stem, Vector3(0, 1.2, .52), Vector3(.4, 1.69, .37), AQUA if j % 2 else "9cd126").rotation.x = .62
				orb(n, Vector3.UP * 1.69, Vector3.ONE * .72, GOLD)
			"gate":
				for j in 3:
					ring(n, Vector3.UP * (.94 + .25 * j), r, .053, PINK)
			"bumper":
				disc(n, Vector3.UP * .91, r * .83, .1, GOLD, .45)
				ring(n, Vector3.UP * .93, r * .6, .05, PINK)
		if id == 3:
			bar(n, Vector3.UP * .62, Vector3.UP * 3, .11, WHITE)
			orb(n, Vector3.UP * 3, Vector3.ONE * 1.3, "97b7dc", .1, .62)
			orb(n, Vector3(0, 3, .46), Vector3(1, .65, .43), NAVY)
			for s in [-1, 1]:
				orb(n, Vector3(.2 * s, 3, .67), Vector3.ONE * .16, AQUA, .63)
			disc(n, Vector3.UP * 3.62, .47, .44, NAVY)
			disc(n, Vector3.UP * 3.42, .66, .07, GOLD)
	if id == 7:
		var face = group(self, c.world(Vector2(0, 8)))
		orb(face, Vector3(0, 1.02, -.8), Vector3(4.7, 3.5, 2.5), "ff9575")
		orb(face, Vector3(0, .38, .12), Vector3(3.65, 2, .99), PINK)
		orb(face, Vector3(0, .32, .23), Vector3(3.2, 1.84, 1), NAVY)
		for s in [-1, 1]:
			orb(face, Vector3(s * .94, 2.31, 0), Vector3.ONE * 1.33, WHITE)
			orb(face, Vector3(s * .81, 2.28, .56), Vector3.ONE * .55, NAVY)
	if id in [11, 12]:
		for i in range(2, int(c.cup.y), 2):
			var x = 0.
			for j in c.stations.size() - 1:
				var a = c.stations[j]
				var b = c.stations[j + 1]
				if i >= a[0] and i < b[0]:
					x = lerpf(a[1], b[1], float(i - a[0]) / (b[0] - a[0]))
			ring(self, c.world(Vector2(x, i)), 3.55, .045, AQUA if id == 12 else PINK).rotation.x = (
				PI / 2
			)
			if id == 12:
				var fish = group(
					self, c.world(Vector2(x + 4.4 * (-1 if i % 4 else 1), i), 1 + i % 3)
				)
				fish.rotation.y = .9
				orb(fish, Vector3.ZERO, Vector3(1.7, .88, .69), GOLD)
				orb(fish, Vector3(.45, .13, .27), Vector3.ONE * .26, WHITE)
				orb(fish, Vector3(.48, .13, .38), Vector3.ONE * .12, NAVY)
				orb(fish, Vector3(-.91, 0, 0), Vector3(.52, 1, .21), PINK)
				moving.append([fish, .51])
	if id in [1, 17, 14]:
		var pivot = group(self, c.world(c.cup * .6, 4.76))
		moving.append([pivot, .67])
		orb(pivot, Vector3.ZERO, Vector3.ONE * 1.99, GOLD, .1, .85)
		for i in 6:
			var hoop = group(pivot)
			hoop.rotation = Vector3(.65, i * PI / 3, 0)
			ring(hoop, Vector3.ZERO, 2.73, .052, PINK if i % 2 else AQUA)
			orb(hoop, Vector3(2.73, 0, 0), Vector3.ONE * .51, WHITE)
