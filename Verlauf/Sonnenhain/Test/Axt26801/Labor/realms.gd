extends RefCounted
const FOREST := preload("res://forest.gd")
const IDS := ["grove","dune","ice","wild"]
const TITLES := ["Lichtwald","Sonnenwüste","Frosttundra","Jadedschungel"]
const KEYS := ["keystone","dune_key","ice_key","wild_key"]
const METALS := ["Hainstahl","Sonnengold","Frosteisen","Jadestahl"]
const FOES := ["Waldwolf","Grabmumie","Schneewolf","Tiger"]
const BOSSES := ["Dornfang","König der Dünen","Eismähne","Jadepranke"]
const SITES := ["Wachtburg","Sonnengrab","Eiszitadelle","Stufentempel"]
const TINT := ["#9cef54","#ff9637","#68deff","#21ffc0"]
const ACCESS := ["3 Fragmente","2 Fragmente + Hainstahl","2 Fragmente + Eisenbarren","2 Fragmente + Sonnengold + Frosteisen"]
const GROUND := [1,0,0,1]
const MASONRY := [6,11,10,10]
const ACCENT := [7,12,6,11]

static func generate(seed_value:int,id:int,shapes:Dictionary) -> Dictionary:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value+id*5017
	var phase:=rng.randf_range(0,TAU)
	var terrain:={}
	var surface:={}
	var radius:=rng.randf_range(17,20)
	for x in range(-23,24):
		for z in range(-20,19):
			var edge:=Vector2(x/radius,z/17.0).length()
			if edge>1.0+.11*sin(x*.37+phase+z*.3)+.046*cos(z*.71+phase):
				continue
			var noise:=sin(x*.33+phase)*cos(z*.3-phase)
			var top:=floori((noise+1)*[1.65,2.22,3.3,2.45][id])
			if id==3 and absi(x)>9 and noise<-.32:
				top=-2
			if absi(x)<=5 or (z<=-5 and z>=-12 and absi(x)<=8):
				top=0
			if absi(x) in [6,7,8] and z>=-4 and z<=7:
				top=mini(top,absi(x)-6)
			var p:=Vector2i(132+x,z)
			surface[p]=top
			for y in range(-maxi(3,roundi(7.0*(1-edge))),top+1):
				var bend:=roundi(sin(z*.44+phase)*1.65) if z>0 else 0
				var path:=absi(x-bend)<=1 and z<=9 and z>=-11
				if id==1: path=path and (x+z)%3==0
				if id==2: path=path and z<0
				if id==3: path=path and rng.randf()<.53
				terrain[Vector3i(p.x,y,z)]=(MASONRY[id] if path else GROUND[id]) if y==top else 2
	# Scenery occupies the wings. The five-cell approach, vault and arrival remain clear.
	for side in [-1,1]:
		for z in [-12,-6,0,6,11]:
			var p:=Vector2i(132+side*rng.randi_range(9,12),z+rng.randi_range(-1,1))
			if not surface.has(p):
				continue
			var base:=Vector3i(p.x,surface[p],p.y)
			if id==1:
				for k in range(1,rng.randi_range(3,5)):
					terrain[base+Vector3i.UP*k]=11
				terrain[base+Vector3i.UP*2+Vector3i.LEFT]=12
				terrain[base+Vector3i.UP*3+Vector3i.LEFT]=11
			else:
				terrain[base]=1
				FOREST.tree(terrain,shapes,p)
				if id==2:
					terrain[base]=0
		for z in range(-4,8,3):
			var p:=Vector2i(132+side*rng.randi_range(5,8),z+rng.randi_range(0,1))
			if not surface.has(p): continue
			var base:=Vector3i(p.x,surface[p],p.y)
			terrain[base]=3
			terrain[base+Vector3i.UP]=3
			terrain[base+Vector3i.UP*2]=8 if z==-4 else 3
		# Roadside watch posts, obelisks, ice spires or vine pillars.
		for z in [-3,rng.randi_range(2,5)]:
			var x:int=132+side*(4 if z<0 else 5)
			var h:=rng.randi_range(2,4)+(2 if id==2 else 0)
			if id==1 and z>0: continue
			for y in range(1,h+1):
				terrain[Vector3i(x,y,z)]=ACCENT[id] if y==1 or y==h-1 else MASONRY[id]
			terrain[Vector3i(x,h+1,z)]=[7,11,10,5][id]
			if id==3:
				terrain[Vector3i(x+side,h,z)]=5
				terrain[Vector3i(x+side,h-1,z)]=5
	# Inner court is open from z=-10 to -7. Chest is at x=-4, z=-7.
	for x in range(-7,8):
		for z in range(-12,-5):
			if absi(x)<7 and z not in [-12,-6]: continue
			var tower:=absi(x)>=5 and z in [-12,-6]
			var height:=3
			match id:
				0: height=rng.randi_range(5,7) if tower else 2+posmod(x+z,2)
				1: height=8-absi(x) if z==-12 else (5 if tower else 3)
				2: height=(8 if absi(x)==6 else 5) if tower else 3+posmod(x,2)
				3: height=6-floori(absi(x)/2.0) if z==-12 else (6 if tower else 4)
			for y in range(1,height+1):
				if z==-6 and absi(x)<=1 and y<=3: continue
				if tower and y==3 and absi(x)==6 and id==0: continue
				terrain[Vector3i(132+x,y,z)]=ACCENT[id] if y==height or y==1 else MASONRY[id]
	for x in range(-3,4):
		terrain[Vector3i(132+x,4,-6)]=ACCENT[id]
		if absi(x)<=1 or id==3:
			terrain[Vector3i(132+x,5,-6)]=MASONRY[id]
	if id==1:
		for tier in range(4):
			for x in range(-5+tier,6-tier):
				terrain[Vector3i(132+x,5+tier,-7-tier)]=11
		for x in [-4,4]:
			for y in range(1,8):
				terrain[Vector3i(132+x,y,-4)]=12 if y in [1,6] else 11
	elif id==3:
		for x in [-6,-4,3,5,7]:
			for y in range(2+posmod(x,3),7):
				terrain[Vector3i(132+x,y,-5)]=5
		for x in range(-7,8):
			terrain[Vector3i(132+x,7,-7)]=5
			terrain[Vector3i(132+x,6,-7)]=4
	terrain[Vector3i(132,5,-6)]=8
	for side in [-1,1]:
		for y in range(1,5):
			terrain[Vector3i(132+side*2,y,-5)]=ACCENT[id] if y in [1,4] else MASONRY[id]
		if id in [1,3]:
			for level in range(1,4):
				for x in range(3,8-level):
					terrain[Vector3i(132+side*x,level,-2-level)]=MASONRY[id]
		if id==2:
			for i in range(3):
				for y in range(1,7-2*i):
					terrain[Vector3i(132+side*(5+i),y,-4)]=10
	if id==0:
		# Broken parapets leave the centre and both outer lanes open.
		for side in [-1,1]:
			for offset in [1,2]:
				var base:=Vector3i(132+side*offset,0,3)
				terrain[base+Vector3i.UP]=6
				terrain[base+Vector3i.UP*2]=7 if offset==1 else 6
			for z in range(0,7):
				terrain[Vector3i(132+side*3,0,z)]=7
	for cell in shapes:
		if cell.x>100 and shapes[cell] is String:
			shapes[cell]=["lime","amber","cedar","lime"][id]
	return terrain
