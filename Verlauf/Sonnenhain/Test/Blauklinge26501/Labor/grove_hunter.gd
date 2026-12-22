extends "res://encounter.gd"

# The hunter locks its heading on the tell. Sidestepping works even at melee range.
var heading:=Vector3.ZERO
var tell:=0.0
var duration:=0.0
var rush:=0.0
var recover:=0.0
var stunned:=0.0
var waypoint:=Vector3.ZERO
var repath:=0.0
var tracking:=0.0
var last_seen:=Vector3.ZERO
var marker:MeshInstance3D
var sprinting:=false
var furious:=false

func _ready() -> void:
	super._ready()
	if shooter: return
	marker=PROPS.box(self,Vector3(.30,.025,2),Vector3(0,.045,-1),Color("#ff8636"))
	marker.material_override.emission_enabled=true
	marker.material_override.emission=Color("#ff6c21")
	marker.hide()
	waypoint=home

func _warn(message:String) -> void:
	nameplate.visible=true
	nameplate.modulate=Color("#ffdf82")
	nameplate.text=message

func parry() -> void:
	if shooter: return
	stunned=1.05 if boss else 1.45
	rush=0
	tell=0
	recover=0
	marker.hide()
	if boss: pulse.hide()

func _physics_process(delta:float) -> void:
	if shooter:
		if runtime.player.position.z< -6 and remaining<=0 and draw<=0: return
		super._physics_process(delta)
		return
	if hp<=0 or runtime.dead or is_instance_valid(runtime.panel) or runtime.player.position.x<100: return
	var target:Vector3=runtime.player.position
	var distance:=position.distance_to(target)
	var visible_target:=distance<14 and not _blocked(position+Vector3.UP*.93,target)
	phase+=delta
	wait=maxf(0,wait-delta)
	alert=maxf(0,alert-delta)
	damage_cooldown=maxf(0,damage_cooldown-delta)
	nameplate.visible=distance<7.7 and visible_target
	nameplate.modulate=Color.WHITE
	nameplate.pixel_size=.0054
	nameplate.text="%s   %d/%d"%[caption,hp,full_health]
	rig.position=Vector3.ZERO
	rig.rotation.x=0
	if boss and hp*2<=full_health and not furious:
		furious=true
		next_roots=minf(next_roots,1)
		runtime._announce("Dornfang wird schneller!")
	if stunned>0:
		stunned-=delta
		rig.rotation.x=.31
		_warn("Benommen")
		return
	if tell>0:
		tell=maxf(0,tell-delta)
		rig.rotation.x=.23
		rig.position.y=-.11
		_warn("Dornenkreis!" if heavy_attack else ("Sprung!" if sprinting else "Biss!"))
		if tell<=0:
			marker.hide()
			rush=.32 if sprinting else .001
		return
	if rush>0:
		if sprinting:
			var step:=heading*minf(rush,delta)*7.5
			if distance>1.26 and _free(position+step) and (target-position).dot(heading)>0:
				position+=step
			rig.position.y=.36*sin(PI*rush/.32)
		rush-=delta
		if rush<=0:
			recover=.56
			if heavy_attack or heading.dot((target-position).slide(Vector3.UP).normalized())>.38:
				_contact()
			elif boss: pulse.hide()
		return
	if recover>0:
		recover-=delta
		rig.rotation.x=-.18*maxf(recover,0)/.56
		return
	if boss and (root_clock>0 or runtime.pack_delay<=0) and _root_attack(delta,distance):
		runtime.pack_delay=.86
		if furious and root_clock>0: next_roots=3.5
		return
	var court:=home.z<-6
	var allowed:=target.z<=-5 if court else target.z>=-6
	# Each guard advances on the intruder from its own side of the courtyard.
	var rally:=court and not boss and target.z<=-6 and target.x>=125.5 and target.x<=138.5
	if rally and (runtime.venture_health.get("0",15)<15 or target.z<=-8):
		tracking=2.4
		last_seen=target
	elif allowed and visible_target and (distance< (8.0 if court else 6.5) or alert>0):
		tracking=2.4
		last_seen=target
	else:
		tracking=maxf(0,tracking-delta)
	var goal:=home
	if tracking>0: goal=last_seen
	elif not boss: goal.z+=sin(phase*.74+int(encounter_id)*PI)*(1.3 if court else 3.4)
	if encounter_id in ["6","7"] and tracking<=0:goal=home
	if wait>0: return
	if tracking>0 and visible_target and allowed:
		var can_jump:=distance>2.25 and distance<3.7 and absf(target.y-position.y)<1.3
		if damage_cooldown<=0 and runtime.pack_delay<=0 and (distance<1.82 or can_jump):
			heading=(target-position).slide(Vector3.UP).normalized()
			rotation.y=atan2(-heading.x,-heading.z)
			attack_cycle+=1
			heavy_attack=boss and attack_cycle%3==0 and not can_jump
			sprinting=can_jump
			duration=.82 if heavy_attack else (.65 if can_jump else .42)
			tell=duration
			damage_cooldown=2.05 if furious else 2.45
			runtime.pack_delay=1.05
			if heavy_attack: pulse.show()
			else:
				marker.scale.z=1.65 if can_jump else .79
				marker.position.z=-marker.scale.z
				marker.show()
			return
		if distance<1.55: return
	_walk(goal,delta)

func _free(at:Vector3) -> bool:
	for dx in [-.31,.31]:
		for dz in [-.31,.31]:
			var cell:=Vector3i(roundi(at.x+dx),0,roundi(at.z+dz))
			if encounter_id in ["6","7"] and runtime.SUN.reserved(cell):return false
			if not runtime.blocks.has(cell) or runtime.blocks.has(cell+Vector3i.UP) or runtime.blocks.has(cell+Vector3i.UP*2) or runtime.stations.has(cell+Vector3i.UP): return false
	return true

func _walk(goal:Vector3,delta:float) -> void:
	repath-=delta
	if (repath<=0 and position.distance_to(waypoint)<.06) or repath<-.95:
		var a:=Vector2i(roundi(position.x),roundi(position.z))
		var b:=Vector2i(roundi(goal.x),roundi(goal.z))
		var grid:AStarGrid2D=runtime.sun_court.grid if encounter_id in ["6","7"] else runtime.hunt_grid
		if not grid.region.has_point(a) or not grid.region.has_point(b): return
		var path:=grid.get_id_path(a,b,true)
		if path.size()<2:
			repath=.22
			waypoint=position
			return
		waypoint=Vector3(path[1].x,.5,path[1].y)
		repath=.08
	var speed:=3.25 if furious else (2.47 if tracking>0 else 1.25)
	var next:=position.move_toward(waypoint,speed*delta)
	if not _free(next):
		next=position.move_toward(Vector3(roundi(position.x),.5,roundi(position.z)),speed*delta)
		if not _free(next): return
	var dir:=next-position
	if dir.length_squared()<.000001: return
	rotation.y=lerp_angle(rotation.y,atan2(-dir.x,-dir.z),minf(delta*14,1))
	position=next
	rig.position.y=.095*absf(sin(phase*speed*3.8))
	rig.rotation.x=.06*sin(phase*speed*3.8)
