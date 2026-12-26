extends RefCounted

const LIBRARY=preload("res://hain.glb")
const PAINT=preload("res://hain.gdshader")
const DIR=[Vector3i.RIGHT, Vector3i.BACK, Vector3i.LEFT, Vector3i.FORWARD]
static var parts:Dictionary={}

static func load_parts():
	var lib=LIBRARY.instantiate()
	for node in lib.find_children("*","MeshInstance3D",true,false):
		var mat=ShaderMaterial.new()
		mat.shader=PAINT
		mat.set_shader_parameter("leaves",String(node.name) in ["Bud","Spray","Pendant"])
		var model:Mesh=node.mesh
		model.surface_set_material(0,mat)
		parts[String(node.name)]=model
	lib.free()
	assert(parts.size()==22)

static func grow(terrain:Dictionary,shapes:Dictionary,base:Vector3i,height:int,supports:Dictionary):
	# Record the original support, including hanging leaves below their branch.
	for y in range(1,height+1):
		var trunk=base+Vector3i.UP*y
		supports[trunk]=trunk-Vector3i.UP
	var seed_value=base.x*19+base.z*7
	for level in range(4+posmod(seed_value,2),height):
		if level==height-3 and height>10:continue
		var origin=base+Vector3i.UP*level
		var side=posmod(seed_value+level*3,4)
		for i in range(2 if (level+seed_value)%3==1 or level==height-2 else 1):
			var index=posmod(side+i*2,4)
			var out:Vector3i=DIR[index]
			var b=origin+out
			if terrain.has(b):continue
			supports[b]=origin
			shapes[b]=index+1
			terrain[b]=4
			var leaves=[b+out,b+Vector3i.UP]
			if (level+seed_value)%2==0:leaves.append(b+out+DIR[(index+1)%4])
			if level<=height-2 and (level+seed_value)%3!=0:leaves.append(b+out-Vector3i.UP)
			for cell in leaves:
				if terrain.has(cell):continue
				terrain[cell]=5
				supports[cell]=b
				shapes[cell]="H"+str(index)
	var top=base+Vector3i.UP*(height+1)
	terrain[top]=5
	supports[top]=top-Vector3i.UP
	shapes[top]="H4"
	for j in range(3):
		var k=posmod(seed_value+j,4)
		var side=top+DIR[k]-Vector3i.UP
		if not terrain.has(side):
			terrain[side]=5
			supports[side]=top-Vector3i.UP
			shapes[side]="H"+str(k)
	for i in range(4):
		var root=base+Vector3i.UP+DIR[i]
		if not terrain.has(root) and terrain.get(root-Vector3i.UP)==1:
			terrain[root]=4
			supports[root]=base+Vector3i.UP
			shapes[root]=i+5

static func dress(v:MeshInstance3D,cell:Vector3i,shapes:Dictionary):
	if parts.is_empty():load_parts()
	var code=shapes[cell]
	var n=posmod(cell.x*7+cell.z*11+cell.y*17,13)
	var part="Stem"
	v.transform=Transform3D.IDENTITY
	if code is String:
		var axis=int(code.substr(1))
		part="Bud" if axis==4 else ("Pendant" if n%2==0 else "Spray")
		v.rotation=Vector3(.055*(n%5-2),-axis*PI*.5+.048*(n-6),.04*(n%4-2))
		v.scale=Vector3(1.10,1.05,1.08)*(1.+.036*(n-6))
		if axis!=4:
			var d:Vector3i=DIR[axis]
			if shapes.get(cell-Vector3i.UP) is int:
				v.position=Vector3.DOWN*.19
			elif shapes.has(cell+Vector3i.UP) and not shapes.has(cell-d):
				v.position=Vector3.UP*.26
				v.scale*=.81
				v.rotation.z-=.27
			else:
				v.position=-Vector3(d)*.13
		else:
			v.scale=Vector3(1.36,1.23,1.36)
			v.position.y=-.13
	elif code!=0:
		part="Root" if code>=5 else "Bough"
		v.rotation.y=-float((code-1)%4)*PI*.5
	else:
		var up=0
		while is_same(shapes.get(cell+Vector3i.UP*(up+1)),0):up+=1
		if not is_same(shapes.get(cell-Vector3i.UP),0):part="Foot"
		elif up<3:part="Tip"
		elif up==3:part="Spire"
		elif n%4==0:part="Knot"
	v.mesh=parts[part]
	if is_same(code,0):
		v.mesh=preload("res://atelier.gd").trunk()
		var width:float={"Foot":1.29,"Stem":1.1,"Knot":1.1,"Tip":.79,"Spire":.97}[part]
		v.scale=Vector3(width,1,width)
	if code is int:
		var body=v.get_parent() as StaticBody3D
		body.set_meta("timber",part)
		var hitbox=body.get_node("Bounds") as CollisionShape3D
		if not body.has_meta("tree_bounds"):
			var box=BoxShape3D.new()
			var width=.84 if part in ["Stem","Knot","Spire"] else (.60 if part=="Tip" else 1.)
			box.size=Vector3(width,1,width)
			if part in ["Root","Bough"]:
				var root=part=="Root"
				box.size=Vector3(.95,.46 if root else .42,.43)
				hitbox.rotation.y=v.rotation.y
				hitbox.position.y=-.27 if root else .06
			if part=="Root":
				# Ridge follows the grain. Both flanks are below the walking slope limit.
				var ridge=ConvexPolygonShape3D.new()
				var points=PackedVector3Array()
				for x in [-.475,-.29,.22]:
					var h=.33 if x<-.3 else (.27 if x<0 else .105)
					for z in [-.38,.38]:
						points.append(Vector3(x,-.19,z))
						points.append(Vector3(x,h-.19,z*.12))
				ridge.points=points
				hitbox.shape=ridge
				hitbox.position.y=-.335
				body.set_meta("tree_bounds",Vector3(.695,.33,.44))
			else:
				hitbox.shape=box
				body.set_meta("tree_bounds",box.size)

const RESISTANCE={"Foot":12,"Stem":12,"Knot":12,"Spire":12,"Tip":12,"Root":12,"Bough":12}

static func cut(body:StaticBody3D, damage:int):
	var part:String=body.get_meta("timber")
	var ratio=float(damage)/RESISTANCE[part]
	var v:MeshInstance3D=body.get_node("Visual")
	if part=="Root":
		v.scale=Vector3(1,1-ratio*.6,1-ratio*.65)
		v.position.y=-ratio*.18
	elif part!="Bough":
		var stage=clampi(floori(ratio*4.),1,3)
		var width:float={"Foot":1.29,"Stem":1.1,"Knot":1.1,"Tip":.79,"Spire":.97}[part]
		width*=1.-stage*.17
		v.scale=Vector3(width,1,width)
