extends SceneTree
const Course = preload("res://course.gd")
const Roll = preload("res://roll.gd")


func _init():
	var c = Course.new(0)
	var b = Roll.new(c)
	b.shoot(0, .2)
	for i in 240:
		b.step()
	assert(b.status == "ready" and b.pos.y < .07)
	b.pos = Vector2.ZERO
	b.shoot(c.cup.angle_to(Vector2.DOWN), .78)
	for i in 900:
		b.step()
	assert(b.status == "cup")
	b.pos = c.cup - Vector2.DOWN * .4
	b.shoot(0, 1.)
	for i in 10:
		b.step()
	assert(b.status == "rolling" and b.near)
	b = Roll.new(Course.new(6))
	b.pos = Vector2(0, 5)
	b.shoot(0, .5)
	b.step()
	assert(b.event == "warp" and b.pos.y > 13)
	b = Roll.new(Course.new(10))
	b.pos = Vector2(0, 5.8)
	b.shoot(0, .5)
	b.step()
	assert(b.lift > 0 and b.vertical > 0)
	b = Roll.new(Course.new(9))
	b.pos = Vector2(0, 9)
	b.shoot(0, .55)
	b.step()
	assert(b.pos.x > 0)
	b.pos = Vector2(2.7, 8.15)
	b.shoot(0, .9)
	for t in 5:
		b.step()
	assert(b.status == "lost" and b.pos == b.start)
	print("Roll checks passed")
	quit()
