extends RefCounted

const DT=1./120
const R=.105
var course
var pos=Vector2.ZERO
var vel=Vector2.ZERO
var start
var time=0.
var elapsed=0.
var status="ready"
var event=""
var near=false
var lift=0.
var vertical=0.

func _init(c):
 course=c

static func speed(power):
 return 10.5*power*power+.18*power

func shoot(angle,power):
 start=pos
 vel=Vector2(sin(angle),cos(angle))*speed(power)
 elapsed=0.
 near=false
 status="rolling"

func bounce(n,penetration,elasticity=.81,motion=Vector2.ZERO):
 pos+=n*(penetration+.00001)
 var v=(vel-motion).dot(n)
 if v<0:
  vel-=n*(1+elasticity)*v
  if v<-.6: event="bank"

func step():
 time+=DT
 event=""
 if status!="rolling": return
 elapsed+=DT
 var old=pos
 var grade=course.grade(pos.y)
 vel.y-=7*grade*DT
 vel=vel.move_toward(Vector2.ZERO,1.65*DT)
 pos+=vel*DT
 for wall in course.walls:
  var diff=pos-Geometry2D.get_closest_point_to_segment(pos,wall[0],wall[1])
  if diff.length_squared()<R*R:
   bounce(diff.normalized(),R-diff.length())
 for o in course.props:
  var at=course.center(o,time)
  var d=pos-at
  if d.length()<R+o[3]:
   bounce(d.normalized(),R+o[3]-d.length(),.9,(at-course.center(o,time-DT))/DT)
 vel=vel.limit_length(11.)
 var delta=course.cup-pos
 if delta.length()<.42: near=true
 if delta.length()<.194 and lift<=0.:
  var offset=abs(delta.cross(vel.normalized()))
  if vel.length()<3.25-9*offset:
   status="cup"
   pos=course.cup
   vel=Vector2.ZERO
   return
  if old.distance_to(course.cup)>=.194:
   vel=vel.rotated(.6*delta.cross(vel.normalized()))*.84
 if elapsed>14 or abs(pos.x)>24 or pos.y< -3 or pos.y>course.cup.y+3:
  pos=start
  status="lost"
  vel=Vector2.ZERO
 elif vel.length()<.025 and abs(grade)<.2 and lift<=0:
  status="ready"
  vel=Vector2.ZERO
