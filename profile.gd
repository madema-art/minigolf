extends RefCounted
var custom=[]
var best={}
var settings=[4,7,6,2,5,1,0,0,0]
const FILE="user://club.cfg"
func _init():
 var cfg=ConfigFile.new()
 if cfg.load(FILE)!=OK and cfg.load(FILE+".bak")!=OK: return
 custom=cfg.get_value("club","custom",[])
 settings=cfg.get_value("club","settings",settings)
 best=cfg.get_value("club","best",{})

func save():
 var cfg=ConfigFile.new()
 cfg.set_value("club","custom",custom)
 cfg.set_value("club","settings",settings)
 cfg.set_value("club","best",best)
 if cfg.save(FILE+".tmp")!=OK: return false
 var dir=DirAccess.open("user://")
 if dir.file_exists(FILE) and dir.rename(FILE,FILE+".bak")!=OK: return false
 return dir.rename(FILE+".tmp",FILE)==OK
