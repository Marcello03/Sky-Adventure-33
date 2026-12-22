extends RefCounted

const FOREST=preload("res://forest.gd")
const D=preload("res://districts.gd")
const GATE:=Vector3(0,-7.5,-25)
const FORGE:=Vector3(-5,-7.5,-23)
const LANDING:=Vector3(0,-6.64,-23.2)

# Keep the wreck in the south and a clear view north through the central meadow.
static func generate(shapes:Dictionary,supports:Dictionary)->Dictionary:
	var t:={}
	for x in range(-37,34):
		for z in range(-38,32):
			var radius:=Vector2((x+2.)/32.,(z+3.)/32.).length()
			if radius+.044*sin(.37*x+.18*z)+.036*cos(.48*z-.17*x)>1.:continue
			var h:=floori(maxf(0.,4.-Vector2(x-19,z+7).length()*.34))
			h+=floori(maxf(0.,3.6-Vector2(x+21,z+11).length()*.32))
			if absi(x)<12 and z<=-5:h=0
			if Vector2(x+6,z-1).length()<4.25:h=-2 if Vector2(x+6,z-1).length()<3.3 else -1
			if z==4 and x in [-6,-7]:h=-1
			if z>=19 and z<=22 and absi(x+5)<=(1 if z==22 else 2):h=-2
			var bottom:=-maxi(1,roundi(1.+5.*(1.-radius)))
			if absi(x)<=10 and z in range(-28,-10):bottom=-10
			for y in range(bottom,h+1):
				t[Vector3i(x,y,z)]=(1 if h>=0 or z>=19 else 2) if y==h else (0 if y==h-1 else 2)
	D.town(t)
	t[Vector3i(-5,0,18)]=0
	for c in [Vector3i(-6,1,16),Vector3i(-4,1,15)]:t[c]=4
	# A churned scar follows the debris, then gives way to old paving.
	for z in range(-5,14):
		for x in range(-1,2):
			if x==0 or posmod(3*z+x,5)>1:
				t[Vector3i(x,0,z)]=0 if z>6 else 6
	for p in [Vector2i(-3,12),Vector2i(-2,12),Vector2i(-2,11),Vector2i(-1,11),Vector2i(-3,13),Vector2i(-4,13)]:
		t[Vector3i(p.x,0,p.y)]=0
	for p in [Vector2i(-5,8),Vector2i(5,7),Vector2i(-11,5),Vector2i(-11,12),
			Vector2i(-15,8),Vector2i(-15,15),Vector2i(-19,11),Vector2i(-21,5),
			Vector2i(-25,8),Vector2i(-26,1),Vector2i(-18,-2),Vector2i(-23,-7),
			Vector2i(-27,-12),Vector2i(-17,-13),Vector2i(-21,-17),Vector2i(-15,-20),
			Vector2i(-11,19),Vector2i(-16,21),Vector2i(3,20),Vector2i(8,16),
			Vector2i(12,12),Vector2i(17,14),Vector2i(20,7),Vector2i(16,3),
			Vector2i(23,1),Vector2i(12,1),Vector2i(10,8),Vector2i(23,-7),
			Vector2i(18,-12),Vector2i(15,-17),Vector2i(20,-20),Vector2i(11,-25),
			Vector2i(5,-29),Vector2i(-8,-28),Vector2i(-13,-24)]:
		FOREST.tree(t,shapes,p,true,supports)
	_fort(t)
	_vault(t)
	return t

static func _fort(t:Dictionary):
	for x in range(-10,11):
		for z in range(-19,-5):
			var a:=absi(x)
			var rim:=a==10 or z==-19
			t[Vector3i(x,0,z)]=6 if a in [1,6] or z in [-6,-11,-18] else 10
			if rim:
				for y in range(1,2+posmod(x*3+z,3)):t[Vector3i(x,y,z)]=6
			if z < -12 and a<=6:
				if z>=-17 or a<4:t[Vector3i(x,4,z)]=10
				if a==6 or z==-18 or x==0:
					for h in range(1,4):t[Vector3i(x,h,z)]=10
			if z==-12 and a<=6:
				for y in range(1,6):
					if a in [2,3,4] and y<=3:continue
					t[Vector3i(x,y,z)]=6 if a in [1,5] or y==4 else 10
				if a%2==0:t[Vector3i(x,6,z)]=10
			if a in range(7,11) and z in range(-11,-5):
				if a in [7,10] or z in [-11,-6]:
					var crown:= (10 if x<0 else 7) - (maxi(0,z+9) if x>0 else maxi(0,a-8))
					for y in range(1,crown+1+posmod(a+z,2)):
						if z==-6 and a==8 and y in [3,4,7]:continue
						if a==7 and z==-9 and y<=2:continue
						t[Vector3i(x,y,z)]=6 if y in [1,5] else 10
			if z==-6 and a in range(3,7):
				for y in range(1,a-1):t[Vector3i(x,y,z)]=10 if y>1 else 6
	for p in [Vector3i(-6,1,-5),Vector3i(5,1,-8),Vector3i(6,1,-9),Vector3i(-5,1,-10),Vector3i(-6,1,-11)]:
		t[p]=6

static func _vault(t:Dictionary):
	for x in range(-8,9):
		for z in range(-26,-19):
			for y in range(-7,-1):t.erase(Vector3i(x,y,z))
			t[Vector3i(x,-8,z)]=10 if absi(x)==2 or z==-24 else 6
	for side in [-1,1]:
		for lane in range(-1,2):
			var x:int=3*side+lane
			for i in range(9):
				var z:=-12-i
				t[Vector3i(x,-i,z)]=6 if lane==0 else 10
				for y in range(1-i,mini(4,6-i)):t.erase(Vector3i(x,y,z))
				if i==2:
					for y in range(-1,1 if lane==0 else 2):t[Vector3i(x,y,z)]=0
		for z in range(-25,-19):
			for y in range(-7,-4):
				if posmod(z*3+y+side,5)<3:t[Vector3i(side*9,y,z)]=3
		for x in range(3,8):
			for y in range(-7,-4):
				if posmod(x+y,4)!=0:t[Vector3i(side*x,y,-27)]=8
		for pos in [Vector3i(5,-7,-21),Vector3i(5,-6,-21),Vector3i(6,-7,-21),Vector3i(6,-6,-20),Vector3i(4,-7,-21)]:
			t[Vector3i(pos.x*side,pos.y,pos.z)]=3
