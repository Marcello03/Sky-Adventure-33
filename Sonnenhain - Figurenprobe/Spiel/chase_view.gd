extends Camera3D

const Avatar = preload("res://adventurer_preview.gd")
var requested := false
var body: Node3D
var rest := {}
var gear := []
var attachments := {}
var phase := 0.
var sweep := PhysicsShapeQueryParameters3D.new()
var distance := 0.

func _ready() -> void:
	fov=63
	near=.055
	var ball:=SphereShape3D.new()
	ball.radius=.19
	sweep.shape=ball
	sweep.exclude=[get_parent().get_rid()]
	sweep.collision_mask=1|16

func _dress(game) -> void:
	if body:body.free()
	rest.clear()
	attachments.clear()
	gear=game.worn.duplicate()
	body=Avatar.build_body(Avatar.model_index(game.profile))
	game.player.add_child(body)
	body.position.y=-.85
	body.rotation.y=PI
	for part in body.get_children():
		rest[part.name]=part.transform
		if part.name in ["HandL","HandR"]:part.hide()
	Avatar.tint_body(body,game.profile,gear)
	for key in gear:
		var slot:String="armor" if key in Avatar.CRAFT.CHEST else key
		for anchor in Avatar.FIT[slot]:
			var mesh:Node3D=Avatar.CRAFT.MODELS[key].instantiate()
			body.add_child(mesh)
			mesh.position=anchor
			var joint:String={"armor":"Coat","helm":"Face"+str(game.profile.get("kind",0)),"boots":"Foot","guards":"Hand"}[slot]
			if slot in ["boots","guards"]:joint+="R" if anchor.x>0 else "L"
			attachments[mesh]=[joint,anchor]

func update_view(game,delta:float) -> void:
	# The eye remains authoritative for interaction distance and aiming.
	var eye:Camera3D=game.camera
	var show_body:bool=requested and not game._paired()
	if show_body:
		var back:=eye.global_basis*Vector3(1.68,.06,4.86)
		# At the crash site a raised bank sits just behind the player.
		# Leave it smoothly, retaining the normal camera collision test.
		if game.shore_start:
			var beach:=preload("res://starter_island.gd").BEACH
			var bank:=1.0-smoothstep(.75,3.75,beach.distance_to(game.player.global_position))
			var lift:=bank * smoothstep(-.45,.0,eye.global_basis.z.y)
			back=(back + Vector3.UP * (4.35*lift)).normalized()*back.length()
		sweep.transform=Transform3D(Basis.IDENTITY,eye.global_position)
		sweep.motion=back
		var space:=get_world_3d().direct_space_state
		var clear:=space.cast_motion(sweep)[0]*back.length()
		show_body=clear>(2.35 if current else 2.65)
		if show_body:
			distance=minf(clear,distance+delta*6.) if current else clear
			global_position=eye.global_position+back.normalized()*distance
			var origin:=eye.global_position
			var end:=origin-eye.global_basis.z*8.
			var ray:=PhysicsRayQueryParameters3D.create(origin,end,3,[game.player.get_rid()])
			var hit:=space.intersect_ray(ray)
			var target:Vector3=hit.get("position",end)
			# At touching distance the head would cover the interaction point.
			show_body=origin.distance_to(target)>(1.65 if current else 1.90)
			if show_body:look_at(target,eye.global_basis.y)
	if not show_body:
		if current:eye.make_current()
		if body:body.hide()
		return
	if not current:make_current()
	if not body or gear!=game.worn:_dress(game)
	body.show()
	var speed:=Vector2(game.player.velocity.x,game.player.velocity.z).length()
	var moving:bool=speed>.12 and game.player.is_on_floor()
	phase+=delta*(clampf(speed*.25,.7,1.6) if moving else 1.)
	Avatar.pose_human(body,rest,phase,moving,PI)
	if not game.player.is_on_floor():
		body.get_node("FootL").position+=Vector3(0,.14,.12)
		body.get_node("FootR").position.z-=.12
	# Reuse the equipped objects including the real flame and mirrored gloves.
	for side in 2:
		var hand=game.hands[side]
		var sign_x:=float(side*2-1)
		var t:float=hand.progress
		var lift:=smoothstep(0,.29,t)*(1.-smoothstep(.29,.49,t))
		var hit:=smoothstep(.29,.49,t)*(1.-smoothstep(.53,1.,t))
		var swing:=sign_x*sin(phase*7.2+.18) if moving else 0.
		var pos:=Vector3(.605,.79+.05*absf(swing)+.018*sin(phase*3.),-.23-.21*swing)
		pos+=Vector3(.07,.69,.08)*lift+Vector3(-.31,.47,-.63)*hit
		if hand.use_time>0:pos+=Vector3(-.24,.42,-.18)*sin(PI*hand.use_time/.28)
		if game.guard_time>0 and game.guard_side==side:pos+=Vector3(-.22,.54,-.25)
		var angle:=Vector3(-.22+.21*swing+.84*lift-1.04*hit,.24,-.12)
		if hand.shown=="sharp":
			pos+=Vector3(-.025,.48,.16)*lift+Vector3(0,-.16,0)*hit
			angle.x=.24-.69*lift+1.02*hit
		if hand.shown=="":angle.z=-.41
		var mirror:=Basis.FLIP_X if side==0 else Basis.IDENTITY
		hand.model.global_transform=game.player.global_transform*Transform3D(Basis.IDENTITY,Vector3.DOWN*.85)*Transform3D(mirror,Vector3.ZERO)*Transform3D(Basis.from_euler(angle).scaled(Vector3.ONE*1.46),pos)
	for mesh in attachments:
		var joint:String=attachments[mesh][0]
		var anchor:Vector3=attachments[mesh][1]
		if joint.begins_with("Hand"):
			var grip:Node3D=game.hands[0 if anchor.x>0 else 1].model
			mesh.global_position=grip.to_global(Vector3(.13,0,0))
		elif rest.has(joint):
			mesh.position=anchor+body.get_node(joint).position-rest[joint].origin
