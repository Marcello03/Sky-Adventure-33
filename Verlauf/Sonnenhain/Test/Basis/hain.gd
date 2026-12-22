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
	assert(parts.size()==10)

static func grow(terrain:Dictionary,shapes:Dictionary,base:Vector3i,height:int):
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
			shapes[b]=index+1
			terrain[b]=4
			var leaves=[b+out,b+Vector3i.UP]
			if (level+seed_value)%2==0:leaves.append(b+out+DIR[(index+1)%4])
			if level<=height-2 and (level+seed_value)%3!=0:leaves.append(b+out-Vector3i.UP)
			for cell in leaves:
				if terrain.has(cell):continue
				terrain[cell]=5
				shapes[cell]="H"+str(index)
	var top=base+Vector3i.UP*(height+1)
	terrain[top]=5
	shapes[top]="H4"
	for j in range(3):
		var k=posmod(seed_value+j,4)
		var side=top+DIR[k]-Vector3i.UP
		if not terrain.has(side):
			terrain[side]=5
			shapes[side]="H"+str(k)
	for i in range(4):
		var root=base+Vector3i.UP+DIR[i]
		if not terrain.has(root) and terrain.get(root-Vector3i.UP)==1:
			terrain[root]=4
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
