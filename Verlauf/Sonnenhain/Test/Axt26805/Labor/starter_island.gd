extends RefCounted

const DISTRICTS := preload("res://districts.gd")
const FOREST := preload("res://forest.gd")
const POOL := Vector2(-6, 1)

const SHORE_STONE := Vector3i(-5,-2,19)
const LEDGE := Vector3i(-5,0,18)
const BEACH := Vector3(-5,-.64,21)
const TIMBERS := [Vector3i(-6,1,16),Vector3i(-4,1,15)]

static func generate(shapes := {}, expanded := true, supports := {}, beach:=false) -> Dictionary:
	var terrain := {}
	for x in range(-34 if expanded else -25, 31 if expanded else 27):
		for z in range(-28 if expanded else -21, 27 if expanded else 23):
			var coast := Vector2((x - 1.2) / 23.3, (z - 1.1) / 19.0).length()
			if expanded:
				coast=Vector2((x+2.0)/29.2,(z+.5)/24.1).length()
			coast += sin(x * 0.31 + z * 0.49) * 0.039 + cos(z * 0.35) * 0.062
			if coast > 1.0:
				continue
			var bluff := maxf(0.0, 6.1 - Vector2((x - 13.3) * 0.34, (z + 10.0) * 0.36).length())
			var rise := maxf(0.0, 3.8 - Vector2((x + 15.0) * 0.39, (z + 10.0) * 0.37).length())
			var level := floori(maxf(bluff, rise))
			var lagoon := Vector2(x - POOL.x, z - POOL.y).length()
			if lagoon < 4.25:
				level = -2 if lagoon < 3.3 else -1
			if z == 4 and x in [-7,-6]:
				level = -1
			if absi(x) <= 2 and z >= -13 and z <= 13:
				level = 0
			if x >= 6 and x <= 9 and absi(z + 3) <= 1:
				level = mini(level, 0)
			if expanded and absi(x)<=7 and z<=-11:
				level=0
			var depth := -maxi(1, roundi(8.0 * (1.0 - coast) + 2.0))
			if x >= 9 and x <= 22 and absi(z + 3) <= 4:
				depth = mini(depth, -7)
			for y in range(depth, level + 1):
				var material := 2
				if y == level:
					material = 1
					if (absi(x) <= 1 and z >= -10 and z <= 10):
						material = 6
					elif lagoon < 4.25:
						material = 2
				elif y == level - 1:
					material = 0
				terrain[Vector3i(x, y, z)] = material
	DISTRICTS.grottos(terrain)
	DISTRICTS.town(terrain)
	for point in [Vector2i(-5,8), Vector2i(5,7), Vector2i(-11,5),Vector2i(8,1),
			Vector2i(-14,3),Vector2i(14,6),Vector2i(19,4),Vector2i(-9,-6),Vector2i(-15,-9),
			Vector2i(14,-13),Vector2i(18,-10),Vector2i(18,-1),Vector2i(-18,-3),
			Vector2i(-11,12),Vector2i(-9,15),Vector2i(9,12),Vector2i(13,13),
			Vector2i(-6,-12),Vector2i(-3,-13),Vector2i(7,-13),Vector2i(16,-15),
			Vector2i(47,-1),Vector2i(42,-10)]:
		if expanded and point.y<=-11 and absi(point.x)<8: continue
		FOREST.tree(terrain, shapes, point,expanded,supports)
	if expanded:
		for point in [Vector2i(-22,8),Vector2i(-25,1),Vector2i(-26,-6),Vector2i(-19,-14),Vector2i(-12,-17),Vector2i(9,-17),Vector2i(5,17),Vector2i(-14,18),Vector2i(-5,19),Vector2i(18,11),Vector2i(22,6)]:
			if beach and point==Vector2i(-5,19):continue
			FOREST.tree(terrain,shapes,point,true,supports)
		_keep(terrain)
	terrace_ruins(terrain)
	for point in [Vector3i(3, 1, 2), Vector3i(4, 1, 2), Vector3i(-3, 1, 7), Vector3i(69, 0, 6)]:
		terrain[point] = 2
	for point in [Vector3i(4, 1, 3), Vector3i(5, 1, 2), Vector3i(4, 1, 1), Vector3i(5, 1, 1), Vector3i(6, 0, 2)]:
		terrain[point] = 3
	if expanded and beach:
		# A two-block bank, with a single soft seam in the middle.
		for x in range(-8,-1):
			for z in range(18,23):
				var w:=2 if z<22 else 1
				var floor_y:=-2 if z>=19 and absi(x+5)<=w else 0
				for y in range(-4,1):
					var c:=Vector3i(x,y,z)
					if y>floor_y:terrain.erase(c)
					else:terrain[c]=1 if y==floor_y else (0 if y==floor_y-1 else 2)
		terrain[LEDGE]=0
		for c in TIMBERS:terrain[c]=4
		# Broken east gallery. Keep jumping room over each tread for the climb back.
		for x in range(7,19):
			var tread:=-mini(x-7,8)
			for z in range(-4,-1):
				if z==-4 and x>=13:continue
				for y in range(tread+1,8 if x<=11 else tread+5):
					terrain.erase(Vector3i(x,y,z))
				terrain[Vector3i(x,tread,z)]=6
		for z in range(-4,-1):
			for y in range(-1,1 if z==-3 else 2):
				terrain[Vector3i(9,y,z)]=0
		for z in [-3,-2]:
			for y in range(-7,-5):
				terrain[Vector3i(19,y,z)]=3
		for c in [Vector3i(19,-5,-2),Vector3i(18,-7,-2),Vector3i(18,-6,-2)]:
			terrain[c]=3
		for x in range(2,7):
			for z in range(-5,0):
				for y in range(1,7):terrain.erase(Vector3i(x,y,z))
				terrain[Vector3i(x,0,z)]=1
			terrain[Vector3i(x,0,-3)]=6
	return terrain

static func terrace_ruins(terrain: Dictionary) -> void:
	for x in range(-14, -8):
		for z in range(-7, -1):
			if x != -14 and x != -9 and z != -7:
				continue
			var height := 1 + posmod(x * 7 + z, 3)
			if x == -9:
				# Leave a passage from the shore to the chest.
				height = [2, 1, 0, 0, 3, 1][z + 7]
			for y in range(1, height + 1):
				if not terrain.has(Vector3i(x, y, z)):
					terrain[Vector3i(x, y, z)] = 6


static func _keep(terrain:Dictionary) -> void:
	# A broken gatehouse with a clear central approach and two hollow towers.
	for x in range(-7,8):
		for z in range(-19,-9):
			var tower:=absi(x)>=4 and z>=-14
			var height:=0
			if tower and (z in [-14,-10] or absi(x) in [4,7]):
				height=8 if x<0 else 5
				height+=posmod(x+z,2)
				if x>0 and z<=-12: height-=2
			elif z==-10 and absi(x)<=3:
				height=5 if x<3 else 4
			elif z==-19 or absi(x)==7:
				height=posmod(x*3+z,4)+1
			for y in height+1:
				if y>0 and absi(x)<=1 and z==-10 and y<=3: continue
				if y in [3,4] and absi(x)==5 and z==-10: continue
				if y in [1,2] and absi(x)==4 and z==-12: continue
				terrain[Vector3i(x,y,z)]=10 if y==5 and x<=0 else 6
	for i in 5:
		terrain[Vector3i(-3,1+i,-13-i)]=6
