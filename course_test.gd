extends SceneTree
const Course = preload("res://course.gd")
const Roll = preload("res://roll.gd")
const Strategy = preload("res://strategy.gd")


func _init():
	var trials = 0
	var completed = 0
	for i in Course.HOLES.size():
		var c = Course.new(i)
		var b = Roll.new(c)
		for power in [.14, .57, .82, 1.]:
			for angle in [-.37, 0., .37]:
				for t in [0., 1.25, 3.]:
					b.pos = Vector2.ZERO
					b.time = t
					b.shoot(angle, power)
					for j in 1685:
						b.step()
						if b.status != "rolling":
							break
					assert(b.status != "rolling" and b.pos.is_finite())
					trials += 1
		b = Roll.new(c)
		var strokes = 0
		while strokes < 10 and b.status != "cup":
			var shot = Strategy.choose(b)
			b.time += .36
			b.shoot(shot[0], shot[1])
			while b.status == "rolling":
				b.step()
			strokes += 1
		print(c.name, " ", strokes, " ", b.status)
		if b.status == "cup":
			completed += 1
	print(trials, " trajectories; ", completed, " holes cleared")
	quit(0 if completed == Course.HOLES.size() else 1)
