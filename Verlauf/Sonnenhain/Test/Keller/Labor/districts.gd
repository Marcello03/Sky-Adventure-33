extends RefCounted

const FOREST := preload("res://forest.gd")
const DOCK := Vector3(-5, 0.5, 12)
const CITY_DOCK := Vector3(68, 0.5, 12)
const GUILD_POINTS := [Vector3(59, 0.5, -4), Vector3(68, 0.5, -8), Vector3(77, 0.5, -4)]
const FORGE := Vector3(17, -7.5, -6)
const PORTAL := Vector3(19, -7.5, -12)
const START := Vector3(132, 1.36, 8)
const BOSS := Vector3(132, 0.5, -9)
const CHEST := Vector3(128, 0.5, -7)
const HOME_CHEST := Vector3(-11, 0.5, -3)

static func grottos(terrain: Dictionary) -> void:
	for x in range(6, 24):
		for z in range(-14, -1):
			if x <= 8 and absi(z + 3) > 1:
				continue
			var hall := x >= 13 and z <= -4 and z >= -12 and x <= 22
			var tunnel := absi(z + 3) <= 1
			var stepped := -clampi(x - 7, 0, 8)
			var floor_height := -8 if hall else stepped
			if hall and z <= -12:
				floor_height = -8
			var roof := -1 if hall else (floor_height + 3)
			if x <= 11 and tunnel:
				roof = 7
			for y in range(-11, 1):
				var cell := Vector3i(x,y,z)
				if (hall or tunnel) and y > floor_height and y < roof:
					terrain.erase(cell)
				elif y <= floor_height or y == roof or (y <= 0 and x >= 13):
					if not terrain.has(cell):
						terrain[cell] = 2
			if hall or tunnel:
				terrain[Vector3i(x,floor_height,z)] = 6 if hall else 2
	for x in range(13, 24):
		for y in range(-8,-1):
			terrain[Vector3i(x,y,-13)] = 6 if x>=18 else 2
	for x in range(13,21):
		for z in range(-19,-13):
			var border := x in [13,20] or z in [-19,-14]
			var door := x in [15,16,17] and z == -14
			for y in range(-12,-3):
				var alcove := Vector3i(x,y,z)
				if y<=-10 or y>=-5 or (border and not door):
					terrain[alcove] = 2
				else:
					terrain.erase(alcove)
	for x in range(15,18):
		for z in [-13,-14]:
			var step := -9 if z == -13 else -10
			terrain[Vector3i(x,step,z)] = 6
			for y in range(step+1,-5):
				terrain.erase(Vector3i(x,y,z))
	for x in range(18,20):
		for z in range(-17,-15):
			for y in range(-9,-7):
				terrain[Vector3i(x,y,z)] = 9
	for x in range(13, 18):
		for y in range(-7, -3):
			for z in [-13,-12]:
				if (x+y+z)%4 != 0 and Vector3(x,y,z).distance_to(PORTAL) > 2.1:
					terrain[Vector3i(x,y,z)] = 8
	for x in range(21, 24):
		for z in range(-11, -5):
			for y in range(-7, -3):
				if posmod(x + z*3 + y, 6) > 1:
					terrain[Vector3i(x,y,z)] = 3
	for x in range(14,17):
		for z in [-10,-8]:
			terrain[Vector3i(x,-7,z)] = 8
	for z in [-11,-10,-8,-7]:
		terrain[Vector3i(22,-7,z)] = 3

static func town(terrain: Dictionary) -> void:
	for x in range(48,89):
		for z in range(-19,19):
			var edge := Vector2((x - 68) / 20.0,(z + 0.5) / 18.7).length()
			if edge > 1.0 + 0.033 * sin(x * 0.7 + z):
				continue
			for y in range(-maxi(2, roundi(7.5 * (1.0 - edge))),1):
				terrain[Vector3i(x,y,z)] = (6 if absi(x - 68) <= 2 or absi(z) <= 6 else 1) if y == 0 else 2
	for index in range(GUILD_POINTS.size()):
		var point: Vector3 = GUILD_POINTS[index]
		var width := 4 if index == 1 else 3
		for x in range(-width,width+1):
			for z in range(-5,1):
				for y in range(1,7 if index==1 else 5):
					var wall := absi(x) == width or z == 0 or z == -5
					var door := z == 0 and absi(x) <= 1 and y <= 3
					var window := y == 3 and z in [-2,-3] and absi(x) == width
					if wall and not door and not window:
						terrain[Vector3i(int(point.x)+x,y,int(point.z)+z)] = 6 if y < 3 else 7
	for base in [Vector3i(54,0,2),Vector3i(55,0,9),Vector3i(81,0,2),Vector3i(82,0,9),Vector3i(63,0,-9),Vector3i(73,0,-9)]:
		for x in range(-2,3):
			for z in range(-2,3):
				for y in range(1,4):
					if (absi(x)==2 or absi(z)==2) and not (x==0 and z==2 and y<=2):
						terrain[base+Vector3i(x,y,z)] = 6 if y==1 else 7
	for x in range(-4,5):
		for z in range(-3,4):
			terrain[Vector3i(68+x,0,13+z)] = 7
	for x in range(-2,3):
		for z in range(-2,3):
			terrain[Vector3i(68+x,0,3+z)] = 10

static func venture(seed_value: int, shapes: Dictionary) -> Dictionary:
	var terrain := {}
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var phase := random.randf_range(0.0,TAU)
	var radius := random.randf_range(16.0,20.0)
	for x in range(-22,23):
		for z in range(-19,20):
			var edge := Vector2(x/radius,z/16.5).length()
			if edge > 1.0 + 0.16*sin(x*.37+z*.24+phase):
				continue
			var top := clampi(floori(sin(x*.25+phase)*2.2 + cos(z*.34-phase)*1.5),0,3)
			if absi(x)<=4 or (z >= -11 and z <= -5 and absi(x)<=8):
				top = 0
			for y in range(-maxi(2,roundi(6.0*(1.0-edge))),top+1):
				terrain[Vector3i(132+x,y,z)] = (6 if absi(x)<=1 and z<=9 else 1) if y==top else 2
	for local in [Vector2i(-10,-5),Vector2i(9,-6),Vector2i(-8,5),Vector2i(8,7),Vector2i(13,1),Vector2i(-11,1)]:
		FOREST.tree(terrain,shapes, Vector2i(132,0)+local)
	var vein := 137 + random.randi_range(0,3)
	for x in range(vein,vein+3):
		for z in range(-3,1):
			for y in range(0,2):
				terrain[Vector3i(x,y,z)] = 3 if z < -1 else (8 if y == 1 else 9)
	for x in range(125,139):
		for z in range(-12,-5):
			if x in [125,138] or z == -12 or (z == -6 and absi(x-132)>1):
				for y in range(1,3+posmod(x+z+int(phase),3)):
					terrain[Vector3i(x,y,z)] = 6 if y<3 else 7
	return terrain
