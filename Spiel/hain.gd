extends RefCounted

const DIR=[Vector3i.RIGHT, Vector3i.BACK, Vector3i.LEFT, Vector3i.FORWARD]
static func grow(terrain:Dictionary,shapes:Dictionary,base:Vector3i,height:int,supports:Dictionary):
	# Record the original support, including hanging leaves below their branch.
	for y in range(1,height+1):
		var trunk=base+Vector3i.UP*y
		supports[trunk]=trunk-Vector3i.UP
	var foliage:Array[Vector3i]=[]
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
				foliage.append(cell)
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
			foliage.append(side)
	# Reuse harvested cells and their parents. Each slot carries a curved
	# strip of leaves, with local +X pointing out from the trunk.
	foliage.sort_custom(func(a,b):return a.y>b.y)
	var total=foliage.size()
	# Keep growth stable on reload without advancing the world RNG.
	var rng=RandomNumberGenerator.new()
	rng.seed=hash(Vector2i(base.x,base.z))
	var first=0
	for tier in 4:
		var end=roundi(total*[.17,.39,.67,1.][tier])
		var count=end-first
		var phase=posmod(seed_value,17)*.23+tier*.83
		var slots=[]
		var lean=rng.randf_range(0.,TAU)
		var drop=rng.randf_range(-.15,.15)
		var breadth=rng.randf_range(.87,1.04)
		var opening=rng.randi_range(0,count-1) if count>4 else -1
		for i in count:
			var angle=phase+i*TAU/count+rng.randf_range(-.16,.16)*TAU/count
			if opening>=0:
				if i==opening:angle-=.22*TAU/count
				if i==(opening+1)%count:angle+=.22*TAU/count
			var radius=(.69+.17*tier)*breadth+.13*cos(angle-lean)+rng.randf_range(-.08,.08)
			var rise=drop+.25*sin(angle-lean)+rng.randf_range(-.22,.22)
			var centre=Vector3(top)+Vector3(cos(angle)*radius,-1.19-tier*(height-4.0)/3.+rise,sin(angle)*radius)
			var frame=Basis(Vector3.UP,-angle).scaled_local(Vector3(.71+.19*tier,.83+.065*tier,.87+.035*tier))
			frame=frame*Basis(Vector3.FORWARD,rng.randf_range(-.16,.21))
			slots.append(Transform3D(frame,centre))
		for cell in foliage.slice(first,end):
			var nearest=0
			for i in range(1,slots.size()):
				if slots[i].origin.distance_squared_to(Vector3(cell))<slots[nearest].origin.distance_squared_to(Vector3(cell)):nearest=i
			var strip:Transform3D=slots.pop_at(nearest)
			strip.origin-=Vector3(cell)
			shapes[cell]=strip
		first=end

const ART=preload("res://waldrinde.gd")

static func dress(v:MeshInstance3D,cell:Vector3i,shapes:Dictionary):
	var code=shapes[cell]
	var n=posmod(cell.x*7+cell.z*11+cell.y*17,13)
	var part="Stem"
	v.transform=Transform3D.IDENTITY
	if code is Transform3D or code is String:
		var bud=code is String
		if bud:
			v.position=Vector3.DOWN*.14
			v.rotation.y=n*.59
		else:
			v.transform=code
		var bounds=v.get_parent().get_node("Bounds")
		bounds.position=v.position
		bounds.scale=Vector3.ONE*.79
		v.get_parent().set_meta("leaf_cluster",true)
	elif code!=0:
		part="Bough"
		v.rotation.y=-float((code-1)%4)*PI*.5
		v.scale.x=.55
		v.position=-Vector3(DIR[code-1])*.35
	else:
		var up=0
		while is_same(shapes.get(cell+Vector3i.UP*(up+1)),0):up+=1
		if not is_same(shapes.get(cell-Vector3i.UP),0):part="Foot"
		elif not is_same(shapes.get(cell-Vector3i.UP*2),0):part="Collar"
		elif up<3:part="Tip"
		elif up==3:part="Spire"
		elif n%4==0:part="Knot"
	if code is Transform3D or code is String:
		var variant=posmod(hash(cell),12)
		# Loose tips drift down beside the trunk between neighbouring crowns.
		if not (code is String) and code.basis.x.length()<1.22:
			var roll=posmod(hash(cell+Vector3i(13,5,19)),16)
			if roll<11:variant=13+roll
		v.mesh=ART.greenery(false,12 if code is String else variant)
	elif part=="Bough":
		v.mesh=ART.section(part,n%3)
	if is_same(code,0):
		v.mesh=ART.section("Stem" if part=="Knot" else part,posmod(cell.x*5+cell.z*3+cell.y*3,8))
	if part=="Foot" and not v.has_node("Laub"):
		var extra=MeshInstance3D.new()
		extra.name="Laub"
		extra.mesh=ART.greenery(true)
		extra.rotation.y=posmod(cell.x+cell.z,5)*TAU/5.
		v.add_child(extra)
	if code is int:
		var body=v.get_parent() as StaticBody3D
		body.set_meta("timber",part)
		var hitbox=body.get_node("Bounds") as CollisionShape3D
		if not body.has_meta("tree_bounds"):
			var box=BoxShape3D.new()
			var width:float=ART.WIDTH.get(part,.70)
			box.size=Vector3(width,1,width)
			if part=="Bough":
				box.size=Vector3(.64,.41,.36)
				hitbox.rotation.y=v.rotation.y
				hitbox.position=Vector3(-.39,.13,0).rotated(Vector3.UP,v.rotation.y)
			if part in ["Foot","Collar"]:
				var foot=ConvexPolygonShape3D.new()
				var points=PackedVector3Array()
				for i in range(4):
					for h in [0.,1.]:
						var level=h+(1. if part=="Collar" else 0.)
						var reach=lerpf(.66,.34,level*.5)
						for edge in [-1.,1.]:
							points.append(Vector3(reach,h-.5,edge*(.18-.03*level)).rotated(Vector3.UP,i*PI*.5))
				foot.points=points
				hitbox.shape=foot
			else:hitbox.shape=box
			body.set_meta("tree_bounds",box.size)

const RESISTANCE={"Foot":12,"Collar":12,"Stem":12,"Knot":12,"Spire":12,"Tip":12,"Bough":12}

static func cut(body:StaticBody3D, damage:int):
	var part:String=body.get_meta("timber")
	if part=="Bough":return
	var ratio=float(damage)/RESISTANCE[part]
	var v:MeshInstance3D=body.get_node("Visual")
	var stage=clampi(floori(ratio*4.),1,3)
	var width=1.-stage*.17
	v.scale=Vector3(width,1,width)
	var bounds:CollisionShape3D=body.get_node("Bounds")
	bounds.scale=v.scale
	if part=="Foot":v.get_node("Laub").scale=Vector3.ONE/v.scale
