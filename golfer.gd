extends "res://studio.gd"
var club
func build():
 orb(self,Vector3(0,.96,0),Vector3(.75,.97,.58),PINK)
 orb(self,Vector3(0,1.68,0),Vector3(.95,.75,.83),AQUA)
 for i in [-1,0,1]:
  orb(self,Vector3(i*.27,1.8,.32),Vector3.ONE*.28,WHITE)
  orb(self,Vector3(i*.27,1.8,.44),Vector3.ONE*.13,NAVY)
 for s in [-1,1]:
  bar(self,Vector3(.15*s,.73,0),Vector3(.23*s,.11,0),.117,NAVY)
  orb(self,Vector3(.23*s,.1,.09),Vector3(.32,.19,.53),WHITE)
  bar(self,Vector3(.32*s,1.23,0),Vector3(0,.86,.57),.1,AQUA)
 club=group(self,Vector3(0,.86,.57))
 bar(club,Vector3.ZERO,Vector3(-.15,-.76,.51),.026,WHITE)
 box(club,Vector3(-.15,-.76,.51),Vector3(.09,.135,.37),NAVY)
