extends Node3D
const Stage=preload("res://lounge.gd")
const Golfer=preload("res://golfer.gd")
const Course=preload("res://course.gd")
const Roll=preload("res://roll.gd")
var ui=preload("res://panel.gd").new()
var stand
var model
var player=0
var roster=[0]
var cards=[[]]
var scene
var golfer
var ball
var props
var c
var b
var radio=preload("res://radio.gd").new()
var cam=Camera3D.new()
var hud=Control.new()
var aim=0.
var phase="aim"
var timer=0.
var power=0.
var strokes=0
var survey=false
var yaw=0.
var zoom=1.
var index=0
var target=Vector3.ZERO
var snap=true
var shade
var dots=[]

func _ready():
 add_child(cam)
 add_child(radio)
 cam.fov=54
 cam.far=350
 var light=DirectionalLight3D.new()
 add_child(light)
 light.rotation_degrees=Vector3(-46,-30,0)
 light.light_energy=.86
 var env=Environment.new()
 cam.environment=env
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.radiance_size=Sky.RADIANCE_SIZE_32
 env.sky.sky_material=ShaderMaterial.new()
 env.sky.sky_material.shader=preload("res://art/sky.gdshader")
 env.background_color=Color("27204d")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("ffedfc")
 env.ambient_light_energy=.52
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(hud)
 hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 hud.draw.connect(paint)
 layer.add_child(ui)
 ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 load_hole()
 ui.setup(self)

func preview(d):
 if model: model.queue_free()
 model=Golfer.new()
 stand.add_child(model)
 model.build(d)

func begin():
 player=0
 roster=ui.party.duplicate()
 cards=[]
 for i in roster: cards.append([])
 index=ui.tee if ui.mode==3 else 0
 load_hole()

func scorecard(records=false):
 ui.pill(Rect2(70,50,1140,620),ui.INK,36)
 ui.txt(122,135,"Club records" if records else "Scorecard",56,ui.GOLD)
 ui.txt(122,610,"B   Back")


func load_hole():
 if scene: scene.queue_free()
 scene=Stage.new()
 add_child(scene)
 c=Course.new(index)
 b=Roll.new(c)
 props=scene.green(c)
 scene.venue(c,index)
 scene.effects(c)
 scene.theme_hole(c,index,props)
 shade=scene.disc(scene,Vector3.ZERO,.135,.005,"16234c88")
 dots=[]
 for i in 12: dots.append(scene.orb(scene,Vector3.ZERO,Vector3.ONE*.043,"fffbd9",.5))
 ball=scene.orb(scene,Vector3.ZERO,Vector3.ONE*.21,"ffffff",.58)
 golfer=Golfer.new()
 scene.add_child(golfer)
 var d=ui.golfer(roster[player])
 golfer.build(d)
 ball.material_override=scene.material(Golfer.COLORS[d.Ball],.42)
 stand=scene.group(scene,Vector3(0,1.6,3))
 scene.disc(stand,Vector3.DOWN*.19,1.54,.36,scene.NAVY)
 scene.ring(stand,Vector3.DOWN*.1,1.54,.046,scene.AQUA)
 scene.disc(stand,Vector3.DOWN*.02,1.46,.04,scene.PINK)
 scene.ring(stand,Vector3.ZERO,1.35,.029,scene.GOLD)
 strokes=0
 snap=true
 address()

func address():
 phase="aim"
 aim=(c.cup-b.pos).angle_to(Vector2.DOWN)
 yaw=0.
 survey=false
 zoom=1.
 golfer.position=c.world(b.pos)
 golfer.rotation.y=PI/2+aim
 golfer.position-=golfer.transform.basis.z*1.08
 golfer.club.rotation.z=0.

func _input(e):
 if e.is_echo(): return
 var k=e.keycode if e is InputEventKey and e.pressed else -1
 var j=e.button_index if e is InputEventJoypadButton and e.pressed else -1
 if k==KEY_F11:
  var w=get_window()
  w.mode=0 if w.mode==3 else 3
 if ui.data.settings[8] and j in [0,2]: j=2-j
 if ui.screen!="":
  ui.handle(e,k,j)
  return
 if j==JOY_BUTTON_BACK or k==KEY_TAB:
  ui.open("card")
  return
 if j==JOY_BUTTON_START or (k==KEY_ESCAPE and phase=="aim" and not survey):
  ui.open("pause")
  return
 if k==KEY_ESCAPE or j==1:
  phase="aim" if phase=="power" else phase
  survey=false
 if k==KEY_Y or j==3: survey=!survey
 if k==KEY_N and ui.mode==3:
  index=(index+1)%Course.HOLES.size()
  load_hole()
 if k==KEY_R and ui.mode==3: load_hole()
 if k in [KEY_SPACE,KEY_ENTER] or j==0 or (e is InputEventMouseButton and e.pressed and e.button_index==1):
  if phase=="cup": load_hole()
  elif phase=="aim":
   survey=false
   phase="power"
   timer=0.
  elif phase=="power":
   phase="swing"
   timer=0.

func axis(id,l,r):
 var a=Input.get_joy_axis(0,id)
 return (a*abs(a) if abs(a)>.16 else 0.)+float(Input.is_key_pressed(r))-float(Input.is_key_pressed(l))

func _physics_process(dt):
 if ui.screen!="": return
 timer+=dt
 b.step()
 if b.event!="": radio.tone(76 if b.event=="bank" else 89,.14 if b.event=="bank" else .6,1,1)
 if phase=="aim":
  var turn=axis(0,KEY_LEFT,KEY_RIGHT)
  if turn:
   aim-=dt*turn*(.13 if Input.is_key_pressed(KEY_SHIFT) else 1.25)
   golfer.rotation.y=PI/2+aim
   golfer.position=c.world(b.pos)-golfer.transform.basis.z*1.08
 elif phase=="power": power=pingpong(timer*.72,1.)
 elif phase=="swing":
  golfer.club.rotation.z=-sin(timer*PI/.36)*(.13+power*.62)
  if timer>=.36:
   b.shoot(aim,max(.045,power))
   radio.tone(67,.16,1)
   radio.tone(52,.06,1,2)
   if ui.data.settings[5]: Input.start_joy_vibration(0,.32,power*.5,.09)
   phase="roll"
   strokes+=1
 elif phase=="roll":
  golfer.club.rotation.z=sin(clamp((timer-.36)*6.,0.,PI))*.45*power
  if b.status=="cup":
   phase="cup"
   radio.tone(88,.82,1)
   radio.tone(76,.61,2,1)
  elif b.status!="rolling": address()

func _process(dt):
 var dressing=ui.screen in ["home","choose","templates","edit","delete","settings","records"] and is_instance_valid(model)
 stand.visible=dressing
 golfer.visible=not dressing
 hud.visible=ui.screen==""
 if dressing:
  var t=Time.get_ticks_msec()*.001
  scene.animate(t,false)
  model.rotation.y=ui.angle+.15*sin(t)
  model.pose(t,0)
  var center=stand.position+Vector3(-1.36,1.29,0)*ui.zoom
  cam.position=center+Vector3(0,.57,4.64)*ui.zoom
  cam.look_at(center)
  snap=true
  return
 if ui.screen!="": return
 yaw+=dt*axis(2,KEY_A,KEY_D)*(.5+.1*ui.data.settings[4])
 zoom=clamp(zoom+dt*(axis(5,KEY_W,KEY_S)-Input.get_joy_axis(0,4)),.5,2.)
 for i in props.size():
  var o=c.props[i]
  var p=c.world(c.center(o,b.time))
  if not c.active(o,b.time): p.y-=2.
  props[i].position=p
 ball.position=c.world(b.pos,.105+b.lift)
 ball.visible=phase!="cup"
 var dir=Vector3(sin(aim),0,-cos(aim))
 var focus=ball.position
 scene.animate(b.time,phase=="cup")
 golfer.pose(b.time,1 if phase=="cup" else 0)
 shade.position=c.world(b.pos,.012)
 for i in dots.size():
  var p=b.pos+Vector2(dir.x,-dir.z)*(.33+i*.154)
  dots[i].position=c.world(p,.045)
  dots[i].visible=phase in ["aim","power"]
 var eye=focus-dir.rotated(Vector3.UP,yaw)*4.8*zoom+Vector3.UP*2.65*zoom
 var look=focus+dir*2.45+Vector3.UP*.11
 if survey:
  look=c.world(c.cup*.5)
  eye=look+Vector3(0,c.cup.y,5).rotated(Vector3.UP,yaw)*zoom
 elif phase=="roll":
  eye+=Vector3.UP*1.35
  look=focus+dir
 var f=1. if snap or ui.data.settings[6] else 1-exp(-dt*9)
 cam.position=cam.position.lerp(eye,f)
 target=target.lerp(look,f)
 cam.look_at(target)
 snap=false
 hud.queue_redraw()

func label(p,t,size=26):
 hud.draw_string(ThemeDB.fallback_font,p,t,0,-1,size)

func paint():
 label(Vector2(46,55),"%02d    %s    /    PAR %d" % [index+1,c.name,c.par])
 label(Vector2(990,55),"PUTTS  %d    %d FPS"%[strokes,Engine.get_frames_per_second()])
 if phase=="power":
  hud.draw_rect(Rect2(385,625,510,34),Color("17234b"))
  hud.draw_rect(Rect2(390,630,500*power,24),Color("ffbd45"))
 elif phase=="cup": label(Vector2(490,350),"In the cup!    A   Play again")
 else: label(Vector2(415,664),"← →   Aim       A / Space   Putt       Y   Survey",20)
