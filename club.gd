extends Node3D
const Stage=preload("res://lounge.gd")
const Golfer=preload("res://golfer.gd")
const Course=preload("res://course.gd")
const Roll=preload("res://roll.gd")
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
 load_hole()

func load_hole():
 if scene: scene.queue_free()
 scene=Stage.new()
 add_child(scene)
 c=Course.new(index)
 b=Roll.new(c)
 props=scene.green(c)
 scene.venue(c,index)
 scene.effects(c)
 shade=scene.disc(scene,Vector3.ZERO,.135,.005,"16234c88")
 dots=[]
 for i in 12: dots.append(scene.orb(scene,Vector3.ZERO,Vector3.ONE*.043,"fffbd9",.5))
 ball=scene.orb(scene,Vector3.ZERO,Vector3.ONE*.21,"ffffff",.58)
 golfer=Golfer.new()
 scene.add_child(golfer)
 golfer.build()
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
 if k==KEY_ESCAPE or j==1:
  phase="aim" if phase=="power" else phase
  survey=false
 if k==KEY_Y or j==3: survey=!survey
 if k==KEY_N:
  index=(index+1)%Course.HOLES.size()
  load_hole()
 if k==KEY_R: load_hole()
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
   Input.start_joy_vibration(0,.32,power*.5,.09)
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
 yaw+=dt*axis(2,KEY_A,KEY_D)
 zoom=clamp(zoom+dt*(axis(5,KEY_W,KEY_S)-Input.get_joy_axis(0,4)),.5,2.)
 for i in props.size(): props[i].position=c.world(c.center(c.props[i],b.time))
 ball.position=c.world(b.pos,.105+b.lift)
 ball.visible=phase!="cup"
 var dir=Vector3(sin(aim),0,-cos(aim))
 var focus=ball.position
 scene.animate(b.time,phase=="cup")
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
 var f=1. if snap else 1-exp(-dt*9)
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
