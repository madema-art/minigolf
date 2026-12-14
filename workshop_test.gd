extends SceneTree
const Golf = preload("res://golfer.gd")


func _init():
	for i in 6:
		var d = Golf.template(i)
		for extreme in [0, 10, 5]:
			for k in d:
				if not Golf.OPTIONS.has(k):
					d[k] = extreme
			var rig = Golf.new()
			rig.build(d)
			for mood in [-1, 0, 1]:
				rig.pose(1.25, mood)
			assert(rig.eyes.size() == d.Eyes + 1)
			assert(rig.arms.size() == 2)
			rig.free()
	var profile = preload("res://profile.gd").new("user://test.cfg")
	var snapshot = profile.custom.duplicate(true)
	profile.custom.append(Golf.template(4))
	assert(profile.save())
	assert(preload("res://profile.gd").new("user://test.cfg").custom == profile.custom)
	profile.custom = snapshot
	assert(profile.save())
	print("18 rig configurations and profile round trip passed")
	quit()
