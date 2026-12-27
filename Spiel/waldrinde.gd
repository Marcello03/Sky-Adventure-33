extends RefCounted

# All sections use the same radial frame. Only the painted bark rotates.
static var models:Dictionary={}
const WIDTH={"Foot":1.32,"Collar":.94,"Stem":.74,"Knot":.74,"Spire":.66,"Tip":.56}

static func section(part:String,turn:int) -> Mesh:
	var key=part+str(turn)
	if models.has(key):return models[key]
	var source=preload("res://atelier.gd").trunk()
	var data=source.surface_get_arrays(0)
	var verts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var colors=PackedColorArray()
	var angle=turn*PI/4.
	for i in verts.size():
		var p=verts[i].rotated(Vector3.UP,angle)
		var a=atan2(p.z,p.x)
		var y=clampf(.5+p.y/.994,0,1)
		# Both cap and bark vertices share a plane despite glTF quantisation.
		if absf(p.y)>.49:
			y=1. if p.y>0 else 0.
			p.y=y-.5
			# Reconstruct the same 10 samples per octagonal facet for every turn.
			var sector=roundi(a*4./PI)
			var q=roundf(tan(a-sector*PI/4.)/tan(PI/8.)*5.)/5.
			var axis=posmod(sector,8)*PI/4.
			var xz=Vector2(.338*cos(PI/8.),.338*sin(PI/8.)*q).rotated(axis)
			xz*=1.+.009*pow(cos(q*PI*.5),2.)/xz.length()
			p.x=xz.x
			p.z=xz.y
			a=atan2(p.z,p.x)
		var h=y+(1. if part=="Collar" else 0.)
		var foot=part in ["Foot","Collar"]
		var width=1.06
		var light=1.
		if foot:
			# Four squared buttresses on a round core. A quarter turn spans
			# twenty samples. Keep the fronts flat and bevel only their edges.
			var axis=roundi(a/(PI*.5))
			var angle_local=a-axis*PI*.5
			var u=absf(angle_local)
			var j=roundi(u/(PI/40.))
			var side_sign=signf(angle_local)
			var face_angle=posmod(axis,4)*PI*.5
			var offset=.029*sin(3.*face_angle+.5)+.012*sin(4.*angle_local)
			var t=h+offset
			var low=1.-smoothstep(.245,.314,t)
			var middle=1.-smoothstep(.526,.605,t)
			var high=1.-smoothstep(1.20,1.286,t)
			var blend=1.-smoothstep(1.46,2.,h)
			var run=1.-h*.5
			var front=.352+.099*run+.079*high+.077*middle+.073*low
			var span=.105+.073*run+.016*middle+.018*low
			var core=.356+.049*run+.012*middle
			var corner=core*.707107
			var x=front
			var z=0.
			if j<=4:
				z=(span-.024)*j*.25
				x-=.007*pow(j*.25,2.)
			elif j==5:
				x-=.029
				z=span
			elif j<=8:
				var root_x=sqrt(core*core-span*span)
				x=lerpf(front-.029,root_x+.015,(j-5.)/3.)
				z=span+.011*(j-5.)/3.
			elif j==9:
				z=lerpf(span+.011,corner,.5)
				x=sqrt(core*core-z*z)
			else:
				x=corner
				z=corner
			var relief=Vector2(p.x,p.z).length()-.33
			x+=relief*(.17 if j<=5 else .06)*sin(PI*y)
			var shaped=Vector2(x,z*side_sign).rotated(face_angle)
			var round_core=Vector2(p.x,p.z)*1.06
			var point=round_core.lerp(shaped,blend)
			p.x=point.x
			p.z=point.y
			width=1.
			var lip=.55 if j<=5 else (.24 if j<=7 else 0.)
			light+=blend*(.32 if j==4 else (-.24 if j in [8,9] else .0))
			for ledge in [.268,.55,1.225]:
				light+=lip*(1.-smoothstep(.005,.045,absf(t-ledge)))
				light-=lip*.4*(1.-smoothstep(0.,.053,absf(t-ledge-.068)))
		elif part=="Spire":width=lerpf(1.06,.81,smoothstep(.0,1.,y))
		elif part=="Tip":width=.81
		elif part=="Bough":width=lerpf(.62,.33,y)
		var flute=smoothstep(.61,.97,cos(8.*a+.24*sin(a*3.)))
		width+=.036*flute*(smoothstep(1.46,2.,h)/1.06 if foot else 1.)
		p.x*=width
		p.z*=width
		var side=uv[i].y<.5
		if side:p.y=y-.5
		if part=="Bough":
			p=Vector3(1.36*p.y-.11,.015+.14*y+.12*smoothstep(.43,.68,y)-p.x,p.z)
		verts[i]=p
		normals[i]=normals[i].rotated(Vector3.UP,angle)
		if part=="Bough":normals[i]=normals[i].rotated(Vector3.FORWARD,PI*.5)
		var shade=1.0
		if side:
			shade=light*(.99+.085*flute+.06*sin(3.*a+.7*sin(h*PI)))
			if foot:shade*=lerpf(.73,1.,smoothstep(0,.23,h))
		# Albedo vertex channels clamp at 1. Reserve headroom for bright lips.
		colors.append(Color(shade/1.55,shade/1.55,shade/1.55))
	# Average side normals across the UV wrap, keeping the end grain flat.
	var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var sums={}
	for i in range(0,ids.size(),3):
		var j=ids[i]
		if uv[j].y>=.5:continue
		var face=(verts[ids[i+2]]-verts[j]).cross(verts[ids[i+1]]-verts[j])
		for k in range(i,i+3):
			var pos=verts[ids[k]].snapped(Vector3.ONE*.0001)
			sums[pos]=sums.get(pos,Vector3.ZERO)+face
	for i in verts.size():
		if uv[i].y>=.5:continue
		var point=verts[i]
		var normal:Vector3=sums[point.snapped(Vector3.ONE*.0001)].normalized()
		var radial=Vector3(point.x,0,point.z).normalized()
		if part=="Bough":
			normals[i]=normal
			continue
		if part=="Foot" or (part=="Collar" and point.y<.4):
			if absf(point.y)>.49:normal.y=0.
			normals[i]=normal.lerp(radial,.09).normalized()
		else:
			normals[i]=normal.lerp(radial,.22+.78*smoothstep(.44,.5,absf(point.y))).normalized()
	if part!="Bough":
		# The original cap is triangulated for a convex log. A scalloped end
		# needs a radial fan so no triangle bridges across a deep bark groove.
		var rings=[[],[]]
		for i in verts.size():
			if uv[i].y<.5 and absf(verts[i].y)==.5:
				rings[int(verts[i].y>0)].append(i)
		var clean=PackedInt32Array()
		for j in range(0,ids.size(),3):
			if uv[ids[j]].y<.5:
				clean.append(ids[j])
				clean.append(ids[j+1])
				clean.append(ids[j+2])
		for end in 2:
			var sign_y=2*end-1
			var center=verts.size()
			verts.append(Vector3(0,.5*sign_y,0))
			normals.append(Vector3.UP*sign_y)
			uv.append(Vector2(.25,.75))
			colors.append(Color(.645,.645,.645))
			var ring=rings[end]
			ring.sort_custom(func(a,b):return uv[a].x<uv[b].x)
			# Paint the spiral on a circular inner disk. Only stretch the
			# outermost band of sapwood to reach the four projecting shoulders.
			var inner=.32
			for i in ring:
				inner=minf(inner,Vector2(verts[i].x,verts[i].z).length()*.93)
			for j in ring.size():
				var i=ring[j]
				var local=verts[i].rotated(Vector3.UP,-angle)
				var direction=Vector2(local.x,local.z).normalized()
				var core=Vector3(verts[i].x,0,verts[i].z).normalized()*inner
				core.y=.5*sign_y
				for outside in [false,true]:
					verts.append(verts[i] if outside else core)
					normals.append(Vector3.UP*sign_y)
					var radius=direction*(.218 if outside else .176)
					uv.append(Vector2(.25+radius.x*sign_y,.75+radius.y))
					colors.append(Color(.645,.645,.645))
				if j>0:
					var k=verts.size()-2
					for tri in [[center,k-2,k],[k-2,k-1,k],[k,k-1,k+1]]:
						var first=verts[tri[0]]
						var facing=(verts[tri[1]]-first).cross(verts[tri[2]]-first).y*sign_y
						if facing>0:tri.reverse()
						clean.append_array(PackedInt32Array(tri))
		data[Mesh.ARRAY_INDEX]=clean
		data[Mesh.ARRAY_TEX_UV]=uv
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_VERTEX]=verts
	data[Mesh.ARRAY_COLOR]=colors
	data[Mesh.ARRAY_TANGENT]=null
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var mat=source.surface_get_material(0).duplicate()
	mat.vertex_color_use_as_albedo=true
	mat.albedo_color=Color(1.26,1.26,1.26)
	mat.emission_enabled=true
	mat.emission_texture=mat.albedo_texture
	mat.emission=Color.WHITE
	mat.emission_energy_multiplier=.072
	mesh.surface_set_material(0,mat)
	models[key]=mesh
	return mesh

# One batched mesh per spray, with smaller folded leaf tips at its outside edge.
const VOX=preload("res://voxel_mesh.gd")
static func greenery(ground:bool,variant:=0) -> Mesh:
	var key="Grass" if ground else "Leaves"+str(variant)
	if models.has(key):return models[key]
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cube=VOX.build(VOX.SIDES,null,Vector3.ONE,.12 if ground else .185,2 if ground else 3).surface_get_arrays(0)
	var corners:PackedVector3Array=cube[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=cube[Mesh.ARRAY_NORMAL]
	var pieces=[]
	if ground:
		for angle in [.42,1.86,4.15,5.38]:
			for j in [-1,0,1]:
				var rot=Basis(Vector3.UP,angle)*Basis(Vector3.FORWARD,j*.62)*Basis(Vector3.RIGHT,.32)
				var size=Vector3(.115,.245+.087*cos(j*1.6+angle),.083)
				var at=Vector3(.045*j,-.51,.68).rotated(Vector3.UP,angle)+rot.y*size.y*.48
				pieces.append([at,rot,size,Color("97d63a") if j==0 else Color("64b52f")])
	else:
		# One central leaf per harvestable cell. Stagger the satellites
		# around it so adjacent clusters leave windows onto the trunk.
		var rng=RandomNumberGenerator.new()
		rng.seed=9087+variant*131
		var colors=["52b634","77ce33","48ac39","369943","60bc2a","93d839"]
		var side=1. if variant%2==0 else -1.
		# Shallow near the centre, steep at the drooping outer rim.
		var offsets=[Vector3.ZERO,Vector3(-.49,.20,.07*side),Vector3(.38,-.42,-.083*side)]
		var sizes=[.62,.50,.48]
		var count=3
		# Short sprays, a solitary leaf, trailing tips and side shoots.
		if variant in [0,1,2]:
			count=2
			sizes=[.54,.43]
		elif variant==3:
			count=1
			sizes=[.58]
		elif variant in [4,5,6,7]:
			count=4
			if variant<6:
				offsets.append(Vector3(.52,-.88,.14*side))
				sizes.append(.31)
			else:
				offsets.append(Vector3(.17,-.21,.49*side))
				sizes.append(.39)
		elif variant>=13:
			# Keep these leaves on the same harvestable mesh as the spray.
			var reach=rng.randf_range(.79,1.14)
			var drift=rng.randf_range(.14,.46)*side
			offsets=[Vector3.ZERO,Vector3(-.43,.18,-.09*side),
				Vector3(-.16,-reach,drift)]
			sizes=[.6,.47,rng.randf_range(.41,.61)]
			if variant%3!=1:
				offsets.append(Vector3(.24,-.46,.16*side))
				sizes.append(.43)
			if variant%3==0:
				offsets.append(Vector3(-.34,-reach-.47,drift*.45))
				sizes.append(.34)
			count=offsets.size()
		elif variant==12:
			offsets=[Vector3.ZERO,Vector3(.25,-.26,.17),Vector3(-.27,-.22,-.13)]
			sizes=[.68,.48,.49]
		for j in count:
			var rot=Basis.from_euler(Vector3(rng.randf_range(-.18,.18),rng.randf_range(-.36,.36),rng.randf_range(-.22,.22)))
			var at=offsets[j]+Vector3(rng.randf_range(-.05,.05),rng.randf_range(-.06,.06),rng.randf_range(-.05,.05))
			if variant!=12:rot=Basis(Vector3.FORWARD,[.28,.08,.48,.21,.12][j])*rot
			var size=Vector3(rng.randf_range(.91,1.11),rng.randf_range(.82,1.07),1.)*sizes[j]
			pieces.append([at,rot,size,Color(colors[(variant*2+j)%6])])
	for piece in pieces:
		for i in cube[Mesh.ARRAY_INDEX]:
			var p=corners[i]
			var color:Color=piece[3]
			var tint=color.srgb_to_linear()*(.84+.32*p.y)
			tint.a=1.
			surface.set_color(tint)
			surface.set_normal((piece[1]*(normals[i]/piece[2])).normalized())
			surface.add_vertex(piece[0]+piece[1]*(p*piece[2]))
	surface.index()
	var mesh=surface.commit()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://hain.gdshader")
	mat.set_shader_parameter("leaves",true)
	mat.set_shader_parameter("ground",ground)
	mesh.surface_set_material(0,mat)
	models[key]=mesh
	return mesh
