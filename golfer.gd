extends "res://studio.gd"

const NAMES = ["Milo Moon", "Madame Octavia", "B.O.G.E.Y.", "Gloop", "Big Vinnie", "Granny Nova"]
const COLORS = [
	"36e5ce",
	"ec70c1",
	"a3c7e9",
	"96ee67",
	"ff8751",
	"ae9bf7",
	"ffbd45",
	"233359",
	"ff5574",
	"fffae1",
	"36b2f4",
	"8950b9"
]
const CATEGORIES = {
	"Body": ["Family", "Height", "Width", "Belly", "Arms", "Hand size", "Leg width", "Shoes"],
	"Face":
	["Head width", "Head height", "Eyes", "Eye size", "Spacing", "Pupils", "Mouth", "Smile"],
	"Features": ["Ears", "Ear size", "Nose", "Nose size", "Brows", "Lip size", "Cheeks"],
	"Style": ["Skin", "Suit", "Trim", "Crown", "Length", "Glasses", "Polish", "Spots"],
	"Kit": ["Alias", "Club", "Ball", "Voice", "Pitch", "Bounce"]
}
const OPTIONS = {
	"Alias":
	[
		"Automatic",
		"Stella",
		"Pepper",
		"Cosmo",
		"Fizzy",
		"Dottie",
		"Lux",
		"Vega",
		"Marzipan",
		"Zuzu",
		"Moxie",
		"Jellybean",
		"Bubbles",
		"Mortimer",
		"Ziggy"
	],
	"Family": NAMES,
	"Skin": COLORS,
	"Suit": COLORS,
	"Trim": COLORS,
	"Ball": COLORS,
	"Club": COLORS,
	"Eyes": ["1", "2", "3", "4"],
	"Crown": ["Bare", "Aerials", "Tiara", "Beacon", "Quiff", "Bun"],
	"Ears": ["None", "Fins", "Round"],
	"Brows": ["None", "Arched", "Serious"],
	"Nose": ["None", "Button", "Long"],
	"Glasses": ["Off", "On"],
	"Spots": ["Off", "On"],
	"Arms": ["2", "4"],
	"Voice": ["Crooner", "Diva", "Digital", "Bubble", "Bass", "Whistle"]
}


static func template(i):
	var d = {}
	for list in CATEGORIES.values():
		for k in list:
			d[k] = 0 if OPTIONS.has(k) else 5
	d.Family = i
	d.Skin = i
	d.Suit = [8, 11, 7, 3, 10, 8][i]
	d.Trim = [6, 6, 0, 10, 9, 6][i]
	d.Height = [8, 5, 4, 2, 7, 1][i]
	d.Width = [3, 7, 6, 7, 10, 5][i]
	d.Eyes = [2, 1, 1, 0, 1, 1][i]
	d.Crown = [1, 2, 3, 0, 4, 5][i]
	d.Glasses = int(i == 5)
	d.Arms = int(i == 4)
	d.Club = [7, 11, 2, 10, 8, 6][i]
	d.Ball = 9
	d.Voice = i
	return d


var club
var body
var head
var family
var reach
var arms = []
var skin
var hand
var shoulders = []
var base
var bounce
var eyes = []


func build(d):
	family = d.Family
	var robot = family == 2
	var slime = family == 3
	var granny = family == 5
	skin = COLORS[d.Skin]
	var suit = COLORS[d.Suit]
	var trim = COLORS[d.Trim]
	var w = .54 + .053 * d.Width
	var h = .7 + .054 * d.Height
	var bulk = .75 + d.Belly * .05
	var gloss = .055 * d.Polish
	hand = .13 + .014 * d["Hand size"]
	base = .63 if granny else .49
	body = group(self, Vector3.UP * base)
	var chest = Vector3.UP * h * .45
	var shell = skin if robot or slime else suit
	orb(
		body,
		chest,
		Vector3(w * bulk, h, w * .86),
		shell + "d0" if slime else shell,
		0.,
		.78 if robot else gloss
	)
	if family == 1:
		for i in 8:
			var a = i * PI / 4
			var tail = group(self)
			tail.rotation.y = a
			for j in 8:
				orb(
					tail,
					Vector3(0, .57 - .12 * j + .009 * j * j, .2 + j * .085),
					Vector3.ONE * (.33 - j * .023),
					skin
				)
	elif granny or robot:
		orb(self, Vector3.UP * .47, Vector3(1.27, .36, 1.27), suit, .07, .52)
		ring(self, Vector3.UP * .45, .61, .05, trim)
		ring(self, Vector3.UP * .31, .34, .04, AQUA)
	else:
		for s in [-1, 1]:
			var x = s * w * .27
			bar(
				self,
				Vector3(x, .73, 0),
				Vector3(x, .11, 0),
				.077 + .01 * d["Leg width"],
				skin if slime else NAVY
			)
			orb(self, Vector3(x, .116, .082), Vector3(.34, .23, .35 + d.Shoes * .033), trim)
	if not robot and not slime:
		for s in [-1, 1]:
			var lapel = orb(
				body, chest + Vector3(.12 * s, .19, w * .385), Vector3(.134, .49, .09), trim
			)
			lapel.rotation.z = -s * .48
		for i in 3:
			orb(body, chest + Vector3(0, -.13 * i, w * .427), Vector3.ONE * .049, WHITE)
		ring(body, Vector3.UP * h * .78, w * .35, .041, trim)
	if d.Spots:
		for i in 10:
			var a = i * TAU / 10
			orb(
				body,
				chest + Vector3(w * bulk * .49 * sin(a), .05, w * .42 * cos(a)),
				Vector3.ONE * .099,
				trim
			)
	head = group(body, Vector3.UP * h * (.59 if robot or slime else 1.08))
	head.scale = Vector3(.77 + d["Head width"] * .052, .74 + d["Head height"] * .052, 1)
	orb(head, Vector3.ZERO, Vector3(.97, .81, .82), skin, .035, .86 if robot else gloss)
	if robot:
		orb(head, Vector3(0, .046, .21), Vector3(.97, .57, .58), NAVY)
	for i in d.Eyes + 1:
		var a = (i - .5 * d.Eyes) * (.26 + .048 * d.Spacing)
		var eye = group(head, Vector3(sin(a) * .43, .074, cos(a) * (.47 if robot else .365)))
		eyes.append(eye)
		eye.rotation.y = a
		var r = (.21 + .017 * d["Eye size"]) / (1. + .2 * (d.Eyes - 1))
		orb(eye, Vector3.ZERO, Vector3(r, r * 1.12, r), AQUA if robot else WHITE, .24)
		orb(
			eye,
			Vector3(0, .003, r * .43),
			Vector3(r * .47, r * (.36 + .05 * d.Pupils), r * .23),
			NAVY
		)
		orb(eye, Vector3(.035, .04, r * .54), Vector3.ONE * .043, WHITE, .4)
		if d.Glasses:
			ring(eye, Vector3.FORWARD * (-r * .28), r * .59, .023, trim).rotation.x = PI / 2
	for side in [-1, 1]:
		if d.Ears:
			var height = .38 if d.Ears == 1 else .25
			orb(head, Vector3(.47 * side, 0, 0), Vector3(.26, height, .16) * (.6 + d["Ear size"] * .09), trim).rotation.z = (
				-.58 * side
			)
		if d.Brows:
			orb(head, Vector3(.17 * side, .25, .33), Vector3(.27, .054, .078), NAVY).rotation.z = (
				side * (.4 if d.Brows == 2 else -.38)
			)
		if d.Cheeks > 5:
			orb(
				head,
				Vector3(.27 * side, -.111, .313),
				Vector3(.13, .084, .04) * (d.Cheeks - 4) * .29,
				trim
			)
	if d.Nose:
		orb(
			head,
			Vector3(0, -.069, .43),
			Vector3(.19, .13, .19 * d.Nose) * (.55 + d["Nose size"] * .1),
			trim
		)
	for i in 8:
		var x = (i - 3.5) * (.02 + d.Mouth * .004)
		orb(
			head,
			Vector3(x, -.176 + x * x * d.Smile * .51, .377 - x * x),
			Vector3(.06, .014 + .004 * d["Lip size"], .04),
			NAVY
		)
	var length = .65 + .07 * d.Length
	match int(d.Crown):
		1, 3:
			for s in [0] if d.Crown == 3 else [-1, 1]:
				var p = Vector3(.33 * s, .68 * length, 0)
				bar(head, Vector3(.16 * s, .24, 0), p, .025, trim)
				orb(head, p, Vector3.ONE * .147, trim, .42)
		2:
			ring(head, Vector3.UP * .31, .31, .043, trim)
			for i in 5:
				orb(
					head,
					Vector3(.125 * (i - 2), .388, .2),
					Vector3(.12, (.36 - abs(i - 2) * .1) * length, .12),
					trim
				)
		4:
			for i in 5:
				orb(
					head,
					Vector3(0, .28 + .036 * i, -.22 + .14 * i),
					Vector3(.94, .29 + .077 * i, .47 * length),
					NAVY
				)
		5:
			orb(head, Vector3(0, .32, -.09), Vector3(.95, .42, .86), WHITE)
			orb(head, Vector3(0, .58, -.2), Vector3(.56, .49 * length, .55), WHITE)
	for s in [-1, 1]:
		shoulders.append(Vector3(w * .41 * s, base + h * .64, 0))
		arms.append(
			[
				disc(self, Vector3.ZERO, 1, 1, skin),
				disc(self, Vector3.ZERO, 1, 1, skin),
				orb(self, Vector3.ZERO, Vector3.ONE * hand, trim),
				orb(self, Vector3.ZERO, Vector3.ONE * hand, skin)
			]
		)
		if d.Arms:
			bar(
				body,
				chest + Vector3(s * w * .39, 0, 0),
				chest + Vector3(s * w * .7, -.27, 0),
				.11,
				skin
			)
			orb(body, chest + Vector3(s * w * .7, -.27, 0), Vector3.ONE * hand, trim)
	reach = .54 + h * .32
	club = group(self, Vector3(0, reach, .59))
	bar(club, Vector3.ZERO, Vector3(-.15, .105 - reach, .49), .029, WHITE)
	box(club, Vector3(-.15, .105 - reach, .49), Vector3(.09, .139, .37), COLORS[d.Club])
	bounce = d.Bounce
	pose(0, 0)


func link(n, a, b):
	n.position = (a + b) * .5
	n.scale = Vector3(hand * .47, a.distance_to(b), hand * .47)
	n.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


func pose(t, mood):
	var wave = sin(t * (2. + .23 * family))
	var jump = max(0., mood) * abs(sin(t * (5. + family))) * (.14 + bounce * .041)
	body.position.y = base + .023 * wave + jump
	body.rotation.z = .028 * wave + mood * .17 * sin(t * 7)
	head.rotation.x = .06 * wave - .24 * mood
	if family == 3:
		body.scale.y = 1. + .09 * wave
	for eye in eyes:
		eye.scale.y = .1 if fmod(t, 3.8) < .12 else 1.
	for i in 2:
		var a = shoulders[i] + Vector3.UP * (body.position.y - base)
		var grip = club.position + club.transform.basis * Vector3(0, -i * .088, i * .053)
		var elbow = (a + grip) * .5 + Vector3((2 * i - 1) * .13, -.094, .04)
		link(arms[i][0], a, elbow)
		link(arms[i][1], elbow, grip)
		arms[i][2].position = grip
		arms[i][3].position = elbow
