extends RefCounted

# Each station is [forward, center, half width, elevation].
const HOLES = [
 ["The Welcome Lounge",2,"19b597", [[-2,0,3,0],[3,0,3,0],[6,-1,3.6,0],[10,1,3.5,0],[14,1,3,0]], [["post",-1.6,5,0.87],["post",2,9,0.68]]]
]
var name
var par
var tint
var stations
var props
var cup
var walls=[]
func _init(index):
 var data=HOLES[index]
 name=data[0]
 par=data[1]
 tint=Color(data[2])
 stations=data[3]
 props=data[4]
 var end=stations.back()
 cup=Vector2(end[1],end[0]-2)
 for i in stations.size()-1:
  for s in [-1,1]:
   walls.append([edge(i,s),edge(i+1,s)])
 for i in [0,stations.size()-1]:
  walls.append([edge(i,-1),edge(i,1)])

func edge(i,s):
 var a=stations[i]
 return Vector2(a[1]+s*a[2],a[0])

func grade(y):
 for i in stations.size()-1:
  var a=stations[i]
  var b=stations[i+1]
  if y<=b[0]:
   return float(b[3]-a[3])/(b[0]-a[0])
 return 0.

func height(y):
 for a in stations:
  if y<=a[0]:
   return a[3]+(y-a[0])*grade(y)
 return stations.back()[3]

func world(p,h=0.):
 return Vector3(p.x,height(p.y)+h,-p.y)

func center(o,t):
 var p=Vector2(o[1],o[2])
 if o[0]=="slide":
  p.x+=o[4]*sin(t*o[5])
 return p
