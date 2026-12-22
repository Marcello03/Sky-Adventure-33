extends RefCounted

const FOREST=preload("res://forest.gd")
const PROPS=preload("res://island_props.gd")
const LANDING=Vector3(132,1.36,14)
const GOLD=Color("#ffb842")
const PINE=Color("#126555")

# Local x is measured from the gate. Both routes share the same walkable grade.
static func generate(seed_value:int,shapes:Dictionary) -> Dictionary:
	var t:={}
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var phase:=rng.randf_range(0,TAU)
	var trees:Array[Vector2i]=[]
	for x in range(-24,25):
		for z in range(-23,24):
			var edge:=Vector2(x/21.0,z/21.0).length()
			if edge>1+.065*sin(x*.6+phase)+.04*cos(z*.7): continue
			var flat:=absi(x)<=9 and z>=-15 and z<=16
			var h:=0 if flat else floori((1+sin(.39*x+phase)*cos(.38*z))*minf(2.6,maxi(0,absi(x)-9)*.56))
			if x in range(-13,-5) and z in range(-11,7):
				h=5+roundi(cos(z*.67+phase))-maxi(0,absi(x+9)-2)
			var path:=absi(x)<=1 and z>=-5 and z<15
			var fork:=x<0 and x>=-9 and absi(z-9-roundi(x*.22))<=1
			for y in range(-maxi(2,roundi(6*(1-edge))),h+1):
				t[Vector3i(132+x,y,z)]=(6 if path else (7 if fork else 1)) if y==h else 2
			if (absi(x)>=11 or absi(z)>=17) and rng.randf()<.12:
				trees.append(Vector2i(132+x,z))
	# A gallery with a widening geode chamber, ore pockets and a crosscut under the west tower.
	for z in range(-11,8):
		var width:=2 if absi(z+1)<=2 else 1
		for x in range(-9-width,-8+width):
			t[Vector3i(132+x,0,z)]=7 if x==-9 else 2
			for y in range(1,4): t.erase(Vector3i(132+x,y,z))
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
			t.erase(Vector3i(x,4,z))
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
			for y in range(1,4): t.erase(Vector3i(132+x,y,z))
	for side in [-1,1]:
		for z in [-13,-8]:
			for y in range(1,4):
				t[Vector3i(132+3*side,y,z)]=4 if y==2 else 6
		for x in [1,2]:
			for y in [1,2]: t[Vector3i(132+side*x,y,3)]=7 if y==2 else 6
		for z in range(0,7): t[Vector3i(132+3*side,0,z)]=7
		for z in [10,15]:
			FOREST.tree(t,shapes,Vector2i(132+side*4,z),true)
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
		if planted.any(func(q): return q.distance_squared_to(p)<15): continue
		FOREST.tree(t,shapes,p,true)
		planted.append(p)
	return t

static func dress(blocks:Dictionary) -> void:
	for cell in [Vector3i(123,5,-1),Vector3i(123,3,-12),Vector3i(132,6,-15)]:
		if not blocks.has(cell): continue
		var host:Node3D=blocks[cell]
		var glow:=OmniLight3D.new()
		host.add_child(glow)
		glow.position=Vector3(0,-1.5,1.5)
		glow.light_color=Color("#8cff73")
		glow.omni_range=6
		glow.light_energy=2
		var dust:=CPUParticles3D.new()
		host.add_child(dust)
		dust.amount=34
		dust.lifetime=4
		dust.position=glow.position-Vector3.UP
		dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
		dust.emission_box_extents=Vector3(2,.6,1.5)
		dust.gravity=Vector3(0,.14,0)
		dust.mesh=BoxMesh.new()
		dust.mesh.size=Vector3.ONE*.036
		var mat:=StandardMaterial3D.new()
		mat.emission_enabled=true
		mat.emission=Color("#ceff49")
		dust.material_override=mat
	for z in [6,3,-4,-8]:
		var beam:=Vector3i(123,4,z)
		if not blocks.has(beam): continue
		var parent:Node3D=blocks[beam]
		PROPS.box(parent,Vector3(.065,.38,.065),Vector3(0,-.64,0),PINE)
		for y in [-.87,-1.34]:
			PROPS.box(parent,Vector3(.49,.11,.49),Vector3(0,y,0),PINE)
		var lamp:=PROPS.box(parent,Vector3(.35,.45,.35),Vector3(0,-1.1,0),GOLD)
		lamp.material_override.emission_enabled=true
		lamp.material_override.emission=Color("#ffce55")
		var light:=OmniLight3D.new()
		parent.add_child(light)
		light.position=Vector3(0,-1.3,0)
		light.light_color=Color("#ffd080")
		light.light_energy=2.4
		light.omni_range=5.6
	for cell in [Vector3i(132,5,-6),Vector3i(132,6,-15),Vector3i(127,6,-6),Vector3i(137,6,-6)]:
		if not blocks.has(cell): continue
		var wall:Node3D=blocks[cell]
		PROPS.box(wall,Vector3(1.7,.11,.16),Vector3(0,.42,.65),GOLD)
		PROPS.box(wall,Vector3(1.3,2,.08),Vector3(0,-.6,.59),PINE)
		for i in [0,1,2]:
			var size:float=[.79,.59,.32][i]
			PROPS.box(wall,Vector3(size,size,.08),Vector3(0,-.53,.66+.06*i),PINE if i==1 else GOLD).rotation.z=PI/4
	for data in [[Vector3i(123,4,6),"HAINSTOLLEN"],[Vector3i(123,3,-12),"BURGHOF  →"],[Vector3i(132,4,-6),"WACHTBURG"]]:
		if not blocks.has(data[0]): continue
		var host:Node3D=blocks[data[0]]
		PROPS.box(host,Vector3(2.78,.54,.13),Vector3(0,0,.67),PINE)
		var label:=Label3D.new()
		label.position=Vector3(0,0,.76)
		label.text=data[1]
		label.pixel_size=.008
		label.font_size=42
		label.modulate=Color("#ffdf94")
		host.add_child(label)
