extends RefCounted

const FOREST=preload("res://forest.gd")
const PROPS=preload("res://island_props.gd")
const LANDING=Vector3(132,1.36,14)
const GOLD=Color("#ffb842")
const PINE=Color("#126555")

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
