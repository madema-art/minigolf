extends RefCounted
var custom = []
var best = {}
var settings = [4, 7, 6, 2, 5, 1, 0, 0, 0]
var file_name = "user://club.cfg"


func _init(path = "user://club.cfg"):
	file_name = path
	var cfg = ConfigFile.new()
	if cfg.load(file_name) != OK and cfg.load(file_name + ".bak") != OK:
		return
	custom = cfg.get_value("club", "custom", [])
	settings = cfg.get_value("club", "settings", settings)
	best = cfg.get_value("club", "best", {})


func save():
	var cfg = ConfigFile.new()
	cfg.set_value("club", "custom", custom)
	cfg.set_value("club", "settings", settings)
	cfg.set_value("club", "best", best)
	if cfg.save(file_name + ".tmp") != OK:
		return false
	var dir = DirAccess.open("user://")
	if dir.file_exists(file_name) and dir.rename(file_name, file_name + ".bak") != OK:
		return false
	return dir.rename(file_name + ".tmp", file_name) == OK
