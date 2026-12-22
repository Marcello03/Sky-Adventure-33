extends Node3D

const P=preload("res://island_props.gd")
const KEYS=["6","7"]
const FIRES=[Vector3(240,.5,8),Vector3(244,.5,16)]
const ALTAR=Vector3(246,.5,12)
const HIDDEN=Vector3(247.18,1.25,12)
const BRASS=Color("#f0ae43")
const JADE=Color("#127974")
const BASALT=Color("#24304b")
const TONES=[Color("#ff9531"),Color("#39f6de")]
const TITLES=["Glutpfote","Taublick"]
var game
var grid:=AStarGrid2D.new()
var timer:=0.0
var flames:=[]
var jewels:=[]
var lid:Node3D
var dial:Node3D
var prompt:Label
var elapsed:=0.0
var pick:=-1
var wolves:=[]
var coins:Node3D

static func reserved(p:Vector3i)->bool:
	for at in [FIRES[0],FIRES[1],ALTAR]:
		if p.x==int(at.x) and p.z==int(at.z) and p.y>=0 and p.y<=2:return true
	return false

func box(host,size,pos,color,lit:=false):
	var node=P.box(host,size,pos,color)
	if lit:
		node.material_override.emission_enabled=true
		node.material_override.emission=color
		node.material_override.emission_energy_multiplier=.75
	return node

func mount(at:Vector3,width:float,height:float):
	var body=StaticBody3D.new()
	add_child(body)
	body.position=at
	body.collision_layer=16
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(width,height,width)
	col.position.y=height*.5
	body.add_child(col)
	return body

func spark(host,color):
	var dust=CPUParticles3D.new()
	dust.amount=18
	dust.lifetime=1.18
	dust.direction=Vector3.UP
	dust.spread=22
	dust.gravity=Vector3(0,.25,0)
	dust.initial_velocity_min=.5
	dust.initial_velocity_max=1.6
	dust.scale_amount_min=.4
	dust.scale_amount_max=1.2
	dust.mesh=BoxMesh.new()
	dust.mesh.size=Vector3.ONE*.057
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=color
	dust.material_override=mat
	host.add_child(dust)

func brazier(i):
	var base=mount(FIRES[i],.94,1.18)
	for row in [[1.02,.16,.08,BASALT],[.88,.1,.21,BRASS],[.61,.58,.54,JADE],[.75,.11,.86,BRASS],[.93,.19,1.,BASALT],[1.03,.09,1.14,BRASS]]:
		box(base,Vector3(row[0],row[1],row[0]),Vector3.UP*row[2],row[3])
	for j in 4:
		var arm=Node3D.new()
		base.add_child(arm)
		arm.rotation.y=j*PI*.5
		box(arm,Vector3(.22,.22,.09),Vector3(0,.52,.32),TONES[i],true).rotation.z=PI/4
		box(arm,Vector3(.11,.42,.13),Vector3(.4,1.22,.41),BRASS).rotation.z=-.24
	var fire=Node3D.new()
	base.add_child(fire)
	fire.position.y=1.45
	flames.append(fire)
	for j in [-1,0,1]:
		var shard=MeshInstance3D.new()
		var tip=PrismMesh.new()
		tip.size=Vector3(.31,.84-abs(j)*.29,.26)
		tip.left_to_right=.36+.17*j
		shard.mesh=tip
		shard.position=Vector3(j*.19,-abs(j)*.1,0)
		var mat=StandardMaterial3D.new()
		mat.albedo_color=TONES[i] if j else Color("#fff2aa")
		mat.emission_enabled=true
		mat.emission=mat.albedo_color
		mat.emission_energy_multiplier=.8
		shard.material_override=mat
		fire.add_child(shard)
		shard.rotation=Vector3(.16,j*.68,-j*.38)
	spark(fire,TONES[i])
	var light=OmniLight3D.new()
	fire.add_child(light)
	light.light_color=TONES[i]
	light.light_energy=2
	light.omni_range=4.5

func shrine():
	var base=mount(ALTAR,1.35,1.23)
	for row in [[1.7,.17,.08,BASALT],[1.47,.08,.2,BRASS],[1.25,.28,.38,JADE],[1.46,.11,.57,BRASS]]:
		box(base,Vector3(row[0],row[1],row[0]),Vector3.UP*row[2],row[3])
	var chest=P.chest()
	base.add_child(chest)
	chest.rotation.y=-PI/2
	chest.position.y=.63
	chest.scale=Vector3.ONE*1.46
	lid=chest.get_node("Lid")
	dial=Node3D.new()
	base.add_child(dial)
	dial.position=Vector3(.42,3.02,0)
	for j in 16:
		var arm=Node3D.new()
		dial.add_child(arm)
		arm.rotation.x=j*PI/8
		box(arm,Vector3(.22,.23,.47),Vector3.UP*1.1,BRASS if j%2==0 else JADE)
		if j%2==0:
			box(arm,Vector3(.16,.37,.17),Vector3.UP*1.36,BRASS)
		if j==4 or j==12:
			jewels.append(box(arm,Vector3(.23,.32,.32),Vector3(-.1,1.11,0),TONES[1 if j==4 else 0],true))
	box(dial,Vector3(.33,1.02,1.02),Vector3.ZERO,BASALT).rotation.x=PI*.25
	box(dial,Vector3(.4,.79,.79),Vector3.ZERO,BRASS).rotation.x=PI*.25
	box(dial,Vector3(.45,.48,.48),Vector3.ZERO,Color("#fff1a0"),true).rotation.x=PI*.25
	coins=Node3D.new()
	base.add_child(coins)
	coins.position.y=1.28
	spark(coins,Color("#ffda59"))
	# A second, small seal can be found behind the treasure.
	var seal=box(self,Vector3(.12,.26,.26),HIDDEN,TONES[1],true)
	seal.name="Seal"
	seal.rotation.x=PI*.25

func _ready():
	grid.region=Rect2i(238,8,9,9)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	refresh_grid()
	for i in 2:
		brazier(i)
		if game.venture_health.get(KEYS[i],0)>0:spawn_guard(i)
	shrine()
	prompt=Label.new()
	add_child(prompt)
	prompt.set_anchors_preset(Control.PRESET_CENTER)
	prompt.offset_left=-176
	prompt.offset_top=52
	prompt.size=Vector2(352,34)
	prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size",19)
	prompt.add_theme_color_override("font_color",Color("#fff2b9"))
	prompt.add_theme_constant_override("outline_size",6)
	prompt.add_theme_color_override("font_outline_color",BASALT)
	prompt.hide()
	refresh()

func refresh_grid():
	for x in range(238,247):
		for z in range(8,17):
			var p=Vector3i(x,0,z)
			grid.set_point_solid(Vector2i(x,z),reserved(p) or not game.blocks.has(p) or game.blocks.has(p+Vector3i.UP) or game.blocks.has(p+2*Vector3i.UP) or game.stations.has(p+Vector3i.UP))

func spawn_guard(i):
	refresh_grid()
	var at=Vector3(244 if i==0 else 240,.5,10 if i==0 else 14)
	var free=false
	for j in 82:
		var p=Vector2i(at.x,at.z) if j==0 else Vector2i(238+(j-1)%9,8+(j-1)/9)
		if grid.is_point_solid(p):continue
		var candidate=Vector3(p.x,.5,p.y)
		if candidate.distance_to(game.player.position)<1.5:continue
		if wolves.any(func(w):return w.hp>0 and w.position.distance_to(candidate)<1):continue
		at=candidate
		free=true
		break
	if not free:return false
	var beast=game.HUNTER.new()
	beast.region=0
	beast.woodland=true
	beast.prepare(game,KEYS[i],at,game.venture_health.get(KEYS[i],8),false,false)
	beast.full_health=8
	game.venture_actors.add_child(beast)
	beast.caption=TITLES[i]
	beast.alert=8
	beast.wait=.8
	for side in [-1,1]:
		box(beast.rig,Vector3(.16,.34,.16),Vector3(.26*side,1.27,-.29),TONES[i],true).rotation.z=-side*.39
	game.venture_health[KEYS[i]]=beast.hp
	wolves.append(beast)
	return true

func unlocked():
	return game.venture_health.get("6",-1)==0 and game.venture_health.get("7",-1)==0

func refresh():
	for i in 2:
		flames[i].visible=game.venture_health.has(KEYS[i])
		jewels[1-i].visible=game.venture_health.get(KEYS[i],-1)==0
	coins.visible=unlocked() and not game.venture_health.has("sun_loot")
	$Seal.visible=game.venture_health.has("sun_loot") and not game.venture_health.has("sun_secret")
	if game.venture_health.has("sun_loot") and not lid.has_meta("opening"):
		lid.position=Vector3(0,.69,-.27)
		lid.rotation.x=-1.19
	game._update_beacon()

func goal():
	if game.venture_health.has("sun_loot"):
		return "Hinter der Truhe glimmt ein Siegel." if $Seal.visible else "Sonnenhof befreit. Der Westweg führt zur Burg."
	if unlocked():return "Beide Siegel leuchten! Öffne die Truhe mit E."
	if game.venture_health.get("6",0)>0 or game.venture_health.get("7",0)>0:return "Besiege die erwachten Wächter. Weiche dem Sprung aus!"
	if game.venture_health.has("6"):return "Entzünde die türkise Schale mit E."
	if game.venture_health.has("7"):return "Entzünde die goldene Schale mit E."
	return "Entzünde die beiden Feuerschalen an den Seiten mit E."

func focus():
	if game.dead or is_instance_valid(game.panel):return -1
	for i in [3,0,1,2]:
		if i==3 and not $Seal.visible:continue
		var point=[FIRES[0]+Vector3.UP,FIRES[1]+Vector3.UP,ALTAR+Vector3.UP,HIDDEN][i]
		if i==3 and game.player.position.x<246.8:continue
		var eye=game.camera.global_position
		var ray=point-eye
		if ray.length()>3 or ray.normalized().dot(-game.camera.global_basis.z)<.88:continue
		var query=PhysicsRayQueryParameters3D.create(eye,point,1)
		query.exclude=[game.player.get_rid()]
		if get_world_3d().direct_space_state.intersect_ray(query).is_empty():return i
	return -1

func interact():
	var i=focus()
	if i<0:return false
	if i<2:
		if game.venture_health.has(KEYS[i]):
			if game.venture_health[KEYS[i]]>0 and not wolves.any(func(w):return w.encounter_id==KEYS[i]):
				if not spawn_guard(i):game._announce("Schaffe Platz im Innenhof.")
				return true
			game._announce("Diese Flamme brennt bereits.")
			return true
		if not spawn_guard(i):
			game._announce("Schaffe Platz im Innenhof.")
			return true
		game._announce(TITLES[i]+" erwacht!")
	elif i==2:
		if not unlocked() or game.venture_health.has("sun_loot"):
			game._announce("Die Truhe ist leer." if unlocked() else "Zwei Wächter halten die Truhe verschlossen.")
			return true
		game.venture_health["sun_loot"]=1
		var opening=lid.create_tween().set_parallel(true)
		opening.tween_property(lid,"position",Vector3(0,.69,-.27),.34).set_trans(Tween.TRANS_SINE)
		opening.tween_property(lid,"rotation:x",-1.19,.34)
		lid.set_meta("opening",true)
		for item in ["grove_bar","plank"]:
			game._gain(item,2 if item=="grove_bar" else 1)
		game._announce("2 Hainstahl und 1 Brett für die Hainstahlklinge am Amboss.")
	else:
		game.venture_health["sun_secret"]=1
		game._gain("fragment",2)
		game._announce("Verstecktes Siegel gefunden! +2 Fragmente")
	refresh()
	game._play_confirmation()
	game._commit_inventory()
	return true

func _process(delta):
	if game.dead or is_instance_valid(game.panel):
		prompt.hide()
		return
	elapsed+=delta
	dial.rotation.x=sin(elapsed*.72)*.09
	for i in 2:flames[i].scale.y=1+.13*sin(elapsed*6+i)
	timer-=delta
	if timer>0:return
	timer=.14
	refresh_grid()
	pick=focus()
	prompt.visible=pick>=0
	if pick in [0,1]:prompt.text="Flamme entzündet" if game.venture_health.has(KEYS[pick]) else "E   ·   Feuerschale entzünden"
	if pick==2:prompt.text="Truhe geleert" if game.venture_health.has("sun_loot") else ("E   ·   Truhe öffnen" if unlocked() else "Truhe versiegelt")
	if pick==3:prompt.text="E   ·   Siegel untersuchen"

func release():
	for wolf in wolves:
		if is_instance_valid(wolf):wolf.free()
	set_process(false)
	queue_free()
