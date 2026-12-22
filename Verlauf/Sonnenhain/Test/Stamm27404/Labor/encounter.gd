extends Node3D

const PROPS := preload("res://island_props.gd")

const REALMS := preload("res://realms.gd")
const HUNTERS := [preload("res://art/motion/wood.glb"),preload("res://art/realms/dune_hunter.glb"),preload("res://art/motion/snow.glb"),preload("res://art/realms/wild_hunter.glb")]
var skeleton:Node3D
var stride:=0.0
var last_at:Vector3
var gait:=0.0
var region := -1
var caption := ""
var runtime: Node3D
var encounter_id := ""
var boss := false
var wild := false
var hp := 5
var full_health := 5
var home := Vector3.ZERO
var rig := Node3D.new()
var nameplate := Label3D.new()
var phase := 0.0
var wait := 0.0
var alert := 0.0
var damage_cooldown := 0.0
var pulse: MeshInstance3D
var heavy_attack := false
var attack_cycle := 0
# Radius, warning time, damage and recovery differ per guardian.
const SPECIALS := [
	["Dornenkreis",2.85,.68,3,1.71],
	["Sandwelle",3.45,.92,4,2.15],
	["Frostbeben",3.15,.84,4,2.05],
	["Prankenhieb",2.36,.46,3,1.34]
]

func _radius() -> float:
	return SPECIALS[region][1] if region>=0 else 2.72


func _ready() -> void:
	add_child(rig)
	if shooter:
		_build_archer()
	elif wild:
		rig.add_child(PROPS.hare())
	elif region>=0:
		var model:Node3D=HUNTERS[region].instantiate()
		rig.add_child(model)
		if region in [0,2]:
			skeleton=model
			last_at=position
		model.rotation.y=PI
		rotation.y=PI # Stand facing the southern landing until alerted.
		for part in model.get_children():
			if part.name.begins_with("Crown"):
				part.visible=boss
		rig.scale=Vector3.ONE*(1.46 if region==1 else 1.85) if boss else Vector3.ONE
	else:
		_build_sentinel()
	if boss:
		pulse=MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius=_radius()-.24
		ring.outer_radius=_radius()
		ring.rings=13
		ring.ring_segments=18
		pulse.mesh=ring
		var signal_light := StandardMaterial3D.new()
		signal_light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		signal_light.albedo_color=Color(REALMS.TINT[region]) if region>=0 else Color("#f6935f")
		pulse.material_override=signal_light
		pulse.scale.y=.035
		pulse.position.y=.035
		pulse.visible=false
		add_child(pulse)
	var name_text := "Kupferwächter" if boss else ("Wilder Hase" if wild else "Ruinenläufer")
	caption=name_text
	if region>=0 and not wild:
		caption=REALMS.BOSSES[region] if boss else REALMS.FOES[region]
	if shooter: caption="Ruinenschütze"
	nameplate.text = caption
	nameplate.position.y = (3.35 if woodland else 2.70) if boss else (1.0 if wild else 1.97)
	nameplate.pixel_size = .0054
	nameplate.font_size = 29
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.outline_size = 8
	nameplate.visible = false
	add_child(nameplate)

func _build_sentinel() -> void:
	var rust := Color("#9b694b") if boss else Color("#596d74")
	var metal := Color("#b59260") if boss else Color("#819995")
	var glint := Color("#fea960") if boss else Color("#75d9c4")
	var scale_factor := 1.32 if boss else 1.0
	rig.scale = Vector3.ONE*scale_factor
	PROPS.box(rig,Vector3(.75,.65,.49),Vector3(0,.99,0),rust).rotation.z=.045
	PROPS.box(rig,Vector3(.58,.37,.46),Vector3(0,1.48,0),metal).rotation.y=.09
	PROPS.box(rig,Vector3(.39,.07,.34),Vector3(0,1.47,-.11),Color("#273540"))
	for side in [-1.0,1.0]:
		var arm := PROPS.box(rig,Vector3(.29,.60,.32),Vector3(side*.48,.92,0),metal)
		arm.rotation.z=side*.22
		arm.name="ArmLeft" if side<0 else "ArmRight"
		PROPS.box(rig,Vector3(.26,.32,.38),Vector3(side*.22,.44,0),rust)
		PROPS.box(rig,Vector3(.115,.052,.069),Vector3(side*.12,1.49,-.296),glint)
	PROPS.box(rig,Vector3(.21,.23,.086),Vector3(0,1.05,-.24),glint).rotation.z=PI*.25

func prepare(owner_game: Node3D, key: String, origin: Vector3, vitality: int, elite: bool, animal: bool) -> void:
	runtime = owner_game
	encounter_id = key
	shooter=region==0 and key=="5"
	if region>=0:
		full_health=[15,18,20,23][region] if elite else (4 if animal else [5,7,6,8][region])
	home = origin
	position = origin
	hp = vitality
	if region<0: full_health = 15 if elite else (4 if animal else 6)
	boss = elite
	wild = animal

func _physics_process(delta: float) -> void:
	if hp <= 0 or runtime.dead or is_instance_valid(runtime.panel) or runtime.player.position.x < 100:
		return
	alert = maxf(0,alert-delta)
	phase += delta
	damage_cooldown = maxf(0.0,damage_cooldown-delta)
	wait = maxf(0.0,wait-delta)
	var distance := global_position.distance_to(runtime.player.position)
	nameplate.visible=distance<7.7
	if shooter or (woodland and boss): nameplate.pixel_size=.0054
	nameplate.text = "%s   %d/%d" % [caption,hp,full_health]
	if shooter:
		_ranged(delta,distance)
		return
	if woodland and boss and _root_attack(delta,distance): return
	var target: Vector3 = runtime.player.position
	if wild:
		target=home+Vector3(sin(phase*.66)*2.4,0,cos(phase*.7)*1.99)
	elif (distance > (6.8 if boss and region>=0 else 10.0) and alert<=0) or global_position.distance_to(home)>(21.0 if alert>0 else 11.0):
		target=home
	if woodland and not boss and alert<=0:
		var patrol:=home+Vector3(0,0,sin(phase*.81+int(encounter_id)*PI)* (3.4 if home.z>-5 else 1.4))
		if distance>6.3 or _blocked(global_position+Vector3.UP*.9,runtime.player.global_position):
			target=patrol
	if woodland and boss and alert<=0 and runtime.player.position.z>-5:
		target=home
	var gap:=1.5 if boss and region>=0 else 1.18
	if (wild or distance>gap) and wait<=0.0:
		var vector := target-global_position
		vector.y=0.0
		var step:Vector3 = vector.normalized()*delta*(2.55 if wild else ([2.65,1.62,2.44,3.12][region] if region>=0 else (1.95 if boss else 2.21)))
		var landing := global_position+step
		var cell := Vector3i(roundi(landing.x),0,roundi(landing.z))
		if runtime.blocks.has(cell) and not runtime.blocks.has(cell+Vector3i.UP):
			global_position=landing
			if vector.length()>.12:
				rotation.y=atan2(-vector.x,-vector.z)
		rig.position.y=absf(sin(phase*7.8))*(.30 if wild else .12)
	if boss and pulse.visible and region>=0:
		nameplate.text=SPECIALS[region][0]+" !"
	if not wild and distance<1.68 and damage_cooldown<=0.0:
		attack_cycle += 1
		heavy_attack=boss and attack_cycle%3==0
		var preparation := .63 if heavy_attack else .17
		damage_cooldown=1.58 if heavy_attack else (1.1 if boss else 1.35)
		if heavy_attack and region>=0:
			preparation=SPECIALS[region][2]
			damage_cooldown=SPECIALS[region][4]
		wait=preparation+.24
		if heavy_attack:
			pulse.show()
		var attack := create_tween()
		attack.tween_property(rig,"rotation:x",-.25 if heavy_attack else .51,preparation)
		attack.tween_callback(_contact)
		attack.tween_property(rig,"rotation:x",0.0,.24)

func _contact() -> void:
	if is_instance_valid(pulse):
		pulse.hide()
	var reach := _radius() if heavy_attack else 1.94
	if hp>0 and not runtime.dead and not is_instance_valid(runtime.panel) and global_position.distance_to(runtime.player.position)<reach:
		var ray:=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*.76,runtime.player.global_position,1)
		ray.exclude=[runtime.player.get_rid()]
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			var power:int=SPECIALS[region][3] if heavy_attack and region>=0 else (3 if boss else 1)
			runtime._campaign_damage(power,self)

func strike(power: int) -> void:
	if hp<=0:
		return
	if not wild and global_position.distance_to(runtime.player.position)>10:
		alert=7.0
	hp=maxi(0,hp-power)
	runtime.venture_health[encounter_id]=hp
	wait=.23
	if hp==0:
		if shooter: shaft.hide()
		if is_instance_valid(roots): roots.hide()
		if is_instance_valid(pulse):
			pulse.hide()
		runtime._finish_encounter(self)
		var death := create_tween()
		death.tween_property(rig,"rotation:z",1.32,.21)
		death.tween_property(rig,"scale",Vector3.ZERO,.23)
		death.tween_callback(hide)
	else:
		var hit := create_tween()
		hit.tween_property(rig,"rotation:z",.23,.07)
		hit.tween_property(rig,"rotation:z",0.0,.15)

var roots:Node3D
var root_clock:=0.0
var next_roots:=1.0
var woodland:=false
var shooter:=false
var shaft:Node3D
var draw:=0.0
var destination:=Vector3.ZERO
var tip:=Vector3.ZERO
var flight:=Vector3.ZERO
var remaining:=0.0

func _build_archer() -> void:
	_build_sentinel()
	rotation.y=PI
	var pine:=Color("#196956")
	var gold:=Color("#f7b044")
	PROPS.box(rig,Vector3(.72,.18,.66),Vector3(0,1.76,0),pine)
	PROPS.box(rig,Vector3(.61,.13,.54),Vector3(0,1.89,0),pine)
	PROPS.box(rig,Vector3(.14,.14,.08),Vector3(0,1.76,-.34),gold).rotation.z=.78
	PROPS.box(rig,Vector3(.84,.16,.59),Vector3(0,1.28,0),pine)
	for side in [-1,1]:
		PROPS.box(rig,Vector3(.09,.41,.11),Vector3(.44,1.09+.18*side,-.48),gold).rotation.x=.43*side
		PROPS.box(rig,Vector3(.074,.36,.09),Vector3(.44,1.09+.51*side,-.30),pine).rotation.x=.6*side
	PROPS.box(rig,Vector3(.016,1.31,.016),Vector3(.44,1.09,-.20),Color.WHITE)
	shaft=preload("res://art/archery/arrow.glb").instantiate()
	add_child(shaft)
	shaft.top_level=true
	shaft.hide()
	damage_cooldown=1.7

func _blocked(a:Vector3,b:Vector3) -> bool:
	var ray:=PhysicsRayQueryParameters3D.create(a,b,1)
	ray.exclude=[runtime.player.get_rid()]
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func _ranged(delta:float,distance:float) -> void:
	var target:Vector3=runtime.player.global_position
	var origin:=global_position+Vector3.UP*1.1
	if remaining>0:
		var step:=minf(remaining,delta*10.5)
		var end:=tip+flight*step
		var ray:=PhysicsRayQueryParameters3D.create(tip,end,1)
		var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
		remaining-=step
		if not hit.is_empty():
			remaining=0
			if hit.collider==runtime.player:
				runtime._campaign_damage(2,self)
		tip=end
		shaft.global_position=tip-flight*.4
		if remaining<=0: shaft.hide()
		return
	if damage_cooldown>0: return
	if draw<=0:
		if distance>13 or _blocked(origin,target): return
		draw=1.1
		destination=target
		look_at(Vector3(target.x,global_position.y,target.z))
		shaft.show()
	draw=maxf(0,draw-delta)
	nameplate.visible=true
	nameplate.pixel_size=clampf(distance*.0015,.0054,.019)
	nameplate.text="◆  Schuss in %.1f s" % draw
	flight=origin.direction_to(destination)
	preload("res://archery.gd").align_y(shaft,flight)
	shaft.global_position=origin+flight*(.2+draw*.28)
	if draw<=0:
		nameplate.pixel_size=.0054
		nameplate.text=caption
		tip=origin
		remaining=16
		damage_cooldown=2.25


# Mark the ground once. Movement and newly placed cover still work during the warning.
func _root_attack(delta:float,distance:float) -> bool:
	var target:Vector3=runtime.player.global_position
	if root_clock<=0:
		next_roots=maxf(0,next_roots-delta)
		if next_roots>0 or wait>0 or distance>7.5 or target.z>-6 or _blocked(global_position+Vector3.UP,target):
			return false
		if not is_instance_valid(roots):
			roots=Node3D.new()
			add_child(roots)
			roots.top_level=true
			for i in 20:
				var thorn:=PROPS.box(roots,Vector3(.14,1,.23),Vector3.RIGHT.rotated(Vector3.UP,i*TAU/20)*1.72,Color("#d9ff49"))
				thorn.rotation.y=i*TAU/20
				thorn.position.y=.5
		roots.global_position=Vector3(target.x,.53,target.z)
		roots.show()
		root_clock=1.45
		next_roots=5
		wait=1.65
	var previous:=root_clock
	root_clock=maxf(0,root_clock-delta)
	nameplate.visible=true
	nameplate.pixel_size=.009
	nameplate.text="Wurzeln! Aus dem Kreis!"
	if previous==1.45:
		runtime._announce("Wurzeln! Weiche seitlich aus!")
	roots.scale.y=.12 if root_clock>.35 else 1.15
	if previous>.35 and root_clock<=.35:
		if target.distance_to(roots.global_position+Vector3.UP*.83)<1.76 and not _blocked(global_position+Vector3.UP,target):
			runtime._campaign_damage(3,self)
	if root_clock<=0: roots.hide()
	return true


# Blender parts share the animal's origin. Rotate each about its joint in model space.
func _joint(part:Node3D,pivot:Vector3,angles:Vector3,shift:=Vector3.ZERO) -> void:
	var basis3:=Basis.from_euler(angles)
	part.transform=Transform3D(basis3,pivot-basis3*pivot+shift)

func _process(delta:float) -> void:
	if skeleton==null or hp<=0 or runtime.dead or is_instance_valid(runtime.panel): return
	var moved:=position.distance_to(last_at)
	last_at=position
	stride+=moved*5.3
	gait=move_toward(gait,clampf(moved/maxf(.001,delta)*.46,0,1),delta*7)
	var prep:=clampf(wait*2,0,1)
	var bite:=maxf(0,sin(rig.rotation.x*3))
	if woodland:
		prep=clampf(get("tell")*3,0,1)
		bite=1.0 if get("rush")>0 else clampf(get("recover")*3-1,0,1)
	for limb in skeleton.get_children():
		var label:=String(limb.name)
		if label.begins_with("Leg"):
			var front:=label.begins_with("LegF")
			var swing:=sin(stride)*(1 if front==label.ends_with("L") else -1)*gait
			_joint(limb,Vector3(0,.5,.37 if front else -.37),Vector3(swing*.56,0,0),Vector3.UP*maxf(0,swing)*.07)
		elif label.begins_with("Tail"):
			_joint(limb,Vector3(0,.58,-.5),Vector3(.12*sin(phase*4),.31*sin(phase*4.8),0))
		elif label.begins_with("Skull") or label.begins_with("Crown") or label.begins_with("Jaw"):
			_joint(limb,Vector3(0,.72,.42),Vector3(.05*sin(phase*3)+prep*.14-bite*.13,.07*sin(phase*2),0),Vector3(0,-.04*prep,.085*bite))
			if label.begins_with("Jaw"):
				var hinge:=Vector3(0,.71,.64)
				var open:=Basis(Vector3.RIGHT,.06+prep*.49+sin(phase*4)*.043)
				limb.transform*=Transform3D(open,hinge-open*hinge)
