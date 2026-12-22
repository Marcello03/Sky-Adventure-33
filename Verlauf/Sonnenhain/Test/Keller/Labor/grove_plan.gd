extends RefCounted
const FOREST=preload("res://forest.gd")
const SIZE=16
const OFFSET=Vector2i(124,-8)
var noise:=FastNoiseLite.new()
var phase:float
var anchors:Array[Vector2i]=[]
var landmarks:={}
var world_seed:int
var generated:=0

func inside(x:int,z:int)->bool:
	return Vector2(x/21.0,z/21.0).length()<=1+.065*sin(x*.6+phase)+.04*cos(z*.7)

func _init(seed_value:int):
	world_seed=seed_value
	noise.seed=world_seed
	noise.frequency=.061
	noise.fractal_octaves=3

	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	phase=rng.randf_range(0,TAU)
	# Preserve the old random sequence for the keep. No terrain allocated here.
	var trees:Array[Vector2i]=[]
	for x in range(-24,25):
		for z in range(-23,24):
			if (absi(x)>=11 or absi(z)>=17) and inside(x,z) and rng.randf()<.12:
				trees.append(Vector2i(132+x,z))
	var t:=landmarks
	# A gallery with a widening geode chamber, ore pockets and a crosscut under the west tower.
	for z in range(-11,8):
		var width:=2 if absi(z+1)<=2 else 1
		for x in range(-9-width,-8+width):
			t[Vector3i(132+x,0,z)]=7 if x==-9 else 2
			for y in range(1,4): t[Vector3i(132+x,y,z)]=-1
		for side in [-1,1]:
			for y in [1,2,3]:
				if rng.randf()<.32 and z<6:
					t[Vector3i(123+side*(width+1),y,z)]=3
	for z in [6,3,-4,-8]:
		for x in range(-11,-6):
			t[Vector3i(132+x,4,z)]=7
			if absi(x+9)==2:
				for y in range(1,4): t[Vector3i(132+x,y,z)]=4
	for x in [-11,-7]:
		for y in [1,2]: t[Vector3i(132+x,y,7)]=3
	for y in [1,2,3]: t[Vector3i(120,y,-1)]=3
	for x in range(121,126):
		for y in range(1,5):
			t[Vector3i(x,y,-12)]=3 if y==2 and x%2 else 2
	for z in range(-3,2):
		for x in range(121,126):
			t[Vector3i(x,4,z)]=-1
			t[Vector3i(x,5,z)]=3 if (x+z)%3==0 else 2
	for x in [121,125]:
		for z in [-2,0]:
			for y in range(1,rng.randi_range(2,4)): t[Vector3i(x,y,z)]=3
	# Ring court, broken towers, slit windows and a high belfry.
	for x in range(-6,7):
		for z in range(-15,-5):
			var r:=Vector2(x,z+10).length()
			t[Vector3i(132+x,0,z)]=7 if r>=3 and r<4 else (10 if r<1.6 else 6)
			if absi(x)<6 and z not in [-15,-6]: continue
			var tower:=absi(x)>=4 and z in [-15,-6]
			var height:=rng.randi_range(6,9) if tower else 3+posmod(x+z,2)
			if z==-15 and absi(x)<3: height=10-absi(x)*2
			if z==-6 and absi(x)<3: height=6
			for y in range(1,height+1):
				if z==-6 and absi(x)<2 and y<=3: continue
				if tower and absi(x)==5 and y in [4,5]: continue
				t[Vector3i(132+x,y,z)]=7 if y in [1,height] else (4 if absi(x)==4 else 6)
	for z in [-11,-10,-9]:
		for x in range(-9,-4):
			t[Vector3i(132+x,0,z)]=7
			for y in range(1,4): t[Vector3i(132+x,y,z)]=-1
	for side in [-1,1]:
		for z in [-13,-8]:
			for y in range(1,4):
				t[Vector3i(132+3*side,y,z)]=4 if y==2 else 6
		for x in [1,2]:
			for y in [1,2]: t[Vector3i(132+side*x,y,3)]=7 if y==2 else 6
		for z in range(0,7): t[Vector3i(132+3*side,0,z)]=7
		for z in [10,15]:
			anchors.append(Vector2i(132+side*4,z))
	# East-side lookout and supply vein.
	for z in range(-4,6):
		for x in range(6,10):
			if x in [6,9] and z in [-4,5]:
				for y in range(1,5): t[Vector3i(132+x,y,z)]=4
			t[Vector3i(132+x,5,z)]=7
		for y in [1,2]: t[Vector3i(142,y,z)]=3 if z%3 else 8
	for i in 5:
		for y in range(1,i+2): t[Vector3i(139,y,10-i)]=6
	var planted:Array[Vector2i]=[]
	for p in trees:
		if planted.any(func(q):return q.distance_squared_to(p)<15):continue
		anchors.append(p)
		planted.append(p)

func cells(k:Vector2i,expanded:=true)->Dictionary:
	generated+=1
	var area:=Rect2i(OFFSET+k*SIZE,Vector2i(SIZE,SIZE))
	var halo:=area.grow(3)
	var shapes:={}
	var t:={}
	for x in range(maxi(-24,halo.position.x-132),mini(25,halo.end.x-132)):
		for z in range(maxi(-23,halo.position.y),mini(24,halo.end.y)):
			if not inside(x,z):continue
			var edge:=Vector2(x/21.0,z/21.0).length()
			var flat:=absi(x)<=9 and z>=-15 and z<=16
			var h:=0 if flat else floori((1+sin(.39*x+phase)*cos(.38*z))*minf(2.6,maxi(0,absi(x)-9)*.56))
			if x in range(-13,-5) and z in range(-11,7):
				h=5+roundi(cos(z*.67+phase))-maxi(0,absi(x+9)-2)
			var path:=absi(x)<=1 and z>=-5 and z<15
			var fork:=x<0 and x>=-9 and absi(z-9-roundi(x*.22))<=1
			for y in range(-maxi(2,roundi(6*(1-edge))),h+1):
				t[Vector3i(132+x,y,z)]=(6 if path else (7 if fork else 1)) if y==h else 2
	for p:Vector3i in landmarks:
		if not halo.has_point(Vector2i(p.x,p.z)):continue
		if landmarks[p]==-1:t.erase(p)
		else:t[p]=landmarks[p]
	for root in anchors:
		if halo.has_point(root):FOREST.tree(t,shapes,root,true)
	if expanded:extend_east(t,shapes,halo)
	var result:={}
	for p:Vector3i in t:
		if area.has_point(Vector2i(p.x,p.z)):
			result[p]=[t[p],shapes.get(p),false,""]
	return result

func extend_east(t:Dictionary,shapes:Dictionary,halo:Rect2i):
	if halo.end.x<=139 or halo.position.x>275:return
	for x in range(maxi(140,halo.position.x),mini(272,halo.end.x)):
		for z in range(halo.position.y,halo.end.y):
			var wave:=noise.get_noise_2d(x,z)
			var radius:=island_radius(x,z,wave)
			var road:=absi(z-12)<=1 and x<=248
			if radius<1:
				var h:=clampi(roundi((wave+.52)*5),0,6)
				h=mini(h,maxi(0,absi(z-12)-3))
				if absi(x-242)<=7 and absi(z-12)<=7:h=0
				var depth:=2+floori((1-radius)*10)
				for y in range(-depth,h+1):
					var cell:=Vector3i(x,y,z)
					var ore:=y<0 and posmod(hash([world_seed,cell]),41)==0
					t[cell]=1 if y==h else (3 if ore else 2)
			if road:
				for y in range(1,7):
					var cell:=Vector3i(x,y,z)
					t.erase(cell)
					shapes.erase(cell)
				var bridge:=radius>=1 and x>=151
				t[Vector3i(x,0,z)]=7 if bridge else 6
				if bridge and z!=12 and x%4==0:
					t[Vector3i(x,-1,z)]=4
					t[Vector3i(x,1,z)]=4
					if x%8==0:t[Vector3i(x,2,z)]=10
			if absi(x-242)<=6 and absi(z-12)<=6:
				var dx:=absi(x-242)
				var dz:=absi(z-12)
				t[Vector3i(x,0,z)]=10 if dx+dz<=1 else 6
				if dx==5 and dz==5:
					for y in range(1,8):t[Vector3i(x,y,z)]=7 if y in [3,6] else 6
				if (dx==5 or dz==5) and maxi(dx,dz)<=5 and dz>1:
					for y in range(1,3):t[Vector3i(x,y,z)]=6
				if dx==5 and dz<=5:
					t[Vector3i(x,6,z)]=7
					if dz==2:
						for y in range(1,6):t[Vector3i(x,y,z)]=4
	# One candidate per world-space grid square. Include roots beyond the seam.
	for x in range(162,269,5):
		for z in range(-16,41,5):
			var code:=hash(Vector3i(x,world_seed,z))
			var p:=Vector2i(x+posmod(code,3),z+posmod(code/11,3))
			if not halo.has_point(p) or absi(p.y-12)<5:continue
			if absi(p.x-242)<10 and absi(p.y-12)<10:continue
			if code%4!=0:FOREST.tree(t,shapes,p,true)

func dress(local:Dictionary):
	var variants:=["grass","bloom","grass","fern","mushroom"]
	for p:Vector3i in local:
		if p.x<147:continue
		var node:Node3D=local[p]
		var kind:int=node.get_meta("kind")
		if kind==1 and not local.has(p+Vector3i.UP):
			var roll:=posmod(hash([world_seed,p]),101)
			if roll>28:continue
			var tuft:=MeshInstance3D.new()
			tuft.mesh=FOREST.model(variants[roll%5])
			tuft.position.y=.49
			tuft.rotation.y=roll*.7
			tuft.scale=Vector3.ONE*(.68+.033*roll)
			node.add_child(tuft)
		if kind==10 and p.y==2 and p.z in [11,13]:
			var lantern=preload("res://island_props.gd").box(node,Vector3(.38,.54,.38),Vector3.UP*.74,Color("#ffc859"))
			lantern.material_override.emission_enabled=true
			lantern.material_override.emission=Color("#ffb134")
			preload("res://island_props.gd").box(node,Vector3(.56,.1,.56),Vector3.UP*1.04,Color("#593e33"))
		if kind==7 and p.y==6 and p.z==12 and p.x in [237,247]:
			var props=preload("res://island_props.gd")
			props.box(node,Vector3(.15,1.8,1.24),Vector3(-.6,-.52,0),Color("#147870"))
			props.box(node,Vector3(.12,.62,.62),Vector3(-.7,-.54,0),Color("#ffbc46")).rotation.x=PI*.25

func island_radius(x:int,z:int,wave:float)->float:
	var first:=Vector2((x-185)/24.0,(z-12)/25.0).length()
	var second:=Vector2((x-242)/26.0,(z-12)/28.0).length()
	return minf(first,second)+wave*.17

func proxy(k:Vector2i):
	var origin:=OFFSET+k*SIZE
	var pieces:=[]
	for x in range(origin.x,origin.x+SIZE,4):
		for z in range(origin.y,origin.y+SIZE,4):
			var wave:=noise.get_noise_2d(x+2,z+2)
			var r:=island_radius(x+2,z+2,wave)
			if r>=1:continue
			var h:=clampi(roundi((wave+.52)*5),0,6)
			h=mini(h,maxi(0,absi(z+2-12)-5))
			if absi(x+2-242)<=9 and absi(z+2-12)<=9:h=0
			var depth:=2+floori((1-r)*10)
			var center:=Vector3(x+1.5,0,z+1.5)
			pieces.append([center+Vector3.UP*(h-depth)*.5,Vector3(4,h+depth,4),Color("#6990a4")])
			pieces.append([center+Vector3.UP*(h+.19),Vector3(4,.38,4),Color("#80ad58")])
	if k.y==1 and origin.x<=248:
		var length:=mini(16,249-origin.x)
		pieces.append([Vector3(origin.x+(length-1)*.5,-.07,12),Vector3(length,.96,3),Color("#a58865")])
	if pieces.is_empty():return null
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=BoxMesh.new()
	mm.instance_count=pieces.size()
	for i in pieces.size():
		mm.set_instance_transform(i,Transform3D(Basis.from_scale(pieces[i][1]),pieces[i][0]))
		mm.set_instance_color(i,pieces[i][2])
	var node:=MultiMeshInstance3D.new()
	node.multimesh=mm
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
