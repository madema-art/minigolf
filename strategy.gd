extends RefCounted
const Roll = preload("res://roll.gd")


# Simulate exactly the same shots as the player. Compare final positions.
static func choose(b, skill = 1., seed_angle = 0.):
	var course = b.course
	var delta = course.cup - b.pos
	var direction = delta.angle_to(Vector2.DOWN)
	var best = INF
	var shot = []
	var sim = Roll.new(course)
	var offsets = [0., -.1, .1, -.24, .24, -.45, .45, -.72, .72, -1.13, 1.13, -1.65, 1.65, 2.6]
	for offset in offsets:
		for strength in [1., .84, 1.14, .65, .49, 1.37]:
			var speed = sqrt(delta.length() * 3.3 + .23) * strength
			var power = min(1., sqrt(speed / 10.5))
			var angle = direction + offset + seed_angle
			sim.pos = b.pos
			sim.time = b.time + .36
			sim.shoot(angle, power)
			for tick in 1685:
				sim.step()
				if sim.status != "rolling":
					break
			var dist = sim.pos.distance_to(course.cup)
			if sim.status == "cup":
				return [angle, power]
			var score = dist + (.8 if sim.status == "lost" else 0.)
			if score < best:
				best = score
				shot = [angle, power]
		if abs(offset) > skill * 1.7:
			break
	return shot
