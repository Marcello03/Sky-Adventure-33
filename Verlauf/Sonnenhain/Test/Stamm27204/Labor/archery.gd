extends RefCounted

const CRAFT := preload("res://crafting.gd")
const GRIP := preload("res://art/voyage/voyage_grip.glb")
const DRAW_TIME := .88
const COST := 14.0
var ammo := "arrow"
var drawing := false
var sound: AudioStreamPlayer
var impact: AudioStreamPlayer
var flash := 0.0

func audio(host: Node) -> void:
	sound = AudioStreamPlayer.new()
	sound.stream = preload("res://art/archery/loose.wav")
	sound.volume_db = -6
	host.add_child(sound)
	impact = AudioStreamPlayer.new()
	impact.volume_db = -8
	host.add_child(impact)

var power := 0.0
var reload_time := 0.0
var shots: Array[Flight] = []
var bow: Node3D
var fingers: Node3D
var strings: Array[MeshInstance3D] = []
var nocked := {}

class Flight:
	var tip: Vector3
	var velocity: Vector3
	var damage: int
	var model: Node3D
	var remaining := 46.0

func cancel() -> void:
	drawing = false
	power = 0

func clear() -> void:
	cancel()
	for flight in shots:
		flight.model.queue_free()
	shots.clear()

func build(held: Node3D) -> void:
	bow = CRAFT.MODELS.bow.instantiate()
	held.add_child(bow)
	var palm: Node3D = GRIP.instantiate()
	bow.add_child(palm)
	palm.scale.x = -1
	fingers = GRIP.instantiate()
	held.add_child(fingers)
	strings.clear()
	for i in 2:
		var cord := MeshInstance3D.new()
		cord.mesh = BoxMesh.new()
		var silk := StandardMaterial3D.new()
		silk.albedo_color = Color("#ffdb8e")
		cord.material_override = silk
		held.add_child(cord)
		strings.append(cord)
	nocked.clear()
	for key in CRAFT.AMMO:
		var shaft: Node3D = CRAFT.MODELS[key].instantiate()
		held.add_child(shaft)
		nocked[key] = shaft

# Local +Y points towards the arrowhead. The same nock joins the shaft and both strings.
static func align_y(node: Node3D, direction: Vector3) -> void:
	node.basis = Basis(Quaternion(Vector3.UP,direction.normalized()))

func pose(loaded: bool) -> void:
	var pull := smoothstep(0,1,power)
	var kick := sin(PI * reload_time/.36)
	bow.position = Vector3(-.39,-.175,-1.05).lerp(Vector3(-.226,-.125,-1.06),pull)
	bow.position.y += kick*.047
	bow.basis = Basis(Vector3.BACK,.38-.18*pull) * Basis(Vector3.UP,-.56-.12*pull)
	var rest := bow.transform * Vector3(.18,.05,0)
	var nock := rest + Vector3(.221,-.084,.49)*power
	for i in 2:
		var tip := bow.transform * Vector3(.18,.59 if i else -.59,0)
		var cord := strings[i]
		cord.position = (tip+nock)*.5
		align_y(cord,tip-nock)
		cord.scale = Vector3(.006,tip.distance_to(nock),.006)
	var direction := (bow.position+Vector3(.078,.076,0)-nock).normalized()
	fingers.position = nock + Vector3(.048,-.002,.006)
	fingers.rotation = Vector3(-.15,-.28,-.6)
	fingers.visible = loaded and reload_time<.12
	for key in nocked:
		var shaft: Node3D = nocked[key]
		shaft.visible = key==ammo and fingers.visible
		if shaft.visible:
			shaft.position = nock+direction*.38
			align_y(shaft,direction)

func begin(game) -> void:
	if drawing or reload_time>0:
		return
	if game._count(ammo)<1:
		game._announce("Keine Pfeile dieser Sorte · V zum Wechseln")
	elif game.energy<COST:
		game._announce("Ein Schuss braucht 14 Energie.")
	else:
		drawing = true

func release(game) -> void:
	if not drawing:
		return
	var charge := power
	cancel()
	if game.energy<COST or game._count(ammo)<1:
		return
	var spec: Array = CRAFT.AMMO[ammo]
	var flight := Flight.new()
	flight.tip = game.camera.global_position
	flight.velocity = -game.camera.global_basis.z * lerpf(12.0,spec[0],charge)
	flight.damage = roundi(lerpf(2.0,spec[1],charge))
	flight.model = CRAFT.MODELS[ammo].instantiate()
	game.add_child(flight.model)
	flight.model.hide()
	if ammo=="tempest":
		var glow := MeshInstance3D.new()
		var trail := CylinderMesh.new()
		trail.top_radius=.019
		trail.bottom_radius=.002
		trail.height=.94
		trail.radial_segments=6
		var blue := StandardMaterial3D.new()
		blue.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		blue.albedo_color=Color("#70fffa")
		glow.material_override=blue
		glow.mesh=trail
		glow.position.y=-.83
		flight.model.add_child(glow)
	shots.append(flight)
	sound.pitch_scale = .92+.19*charge
	sound.play()
	reload_time = .36
	game.energy -= COST
	game.energy_lock = .53
	game._gain(ammo,-1)
	game._commit_inventory()

func tick(game, delta: float) -> void:
	flash = maxf(0,flash-delta)
	reload_time = maxf(0,reload_time-delta)
	if drawing:
		power = minf(1,power+delta/DRAW_TIME)
	for i in range(shots.size()-1,-1,-1):
		var flight := shots[i]
		if advance(game,flight,delta):
			flight.model.queue_free()
			shots.remove_at(i)

# Sweep each physics segment, clipped to the first solid surface before testing actors.
func advance(game, flight: Flight, delta: float) -> bool:
	var start := flight.tip
	var step := (flight.velocity + Vector3.DOWN*4.9*delta)*delta
	step = step.limit_length(flight.remaining)
	flight.velocity.y -= 9.8*delta
	var query := PhysicsRayQueryParameters3D.create(start,start+step,3,[game.player.get_rid()])
	query.hit_from_inside = true
	var wall: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
	var stop: Vector3 = wall.get("position",start+step)
	if not stop.is_equal_approx(start) and game._arrow_hit(start,stop,flight.damage):
		flash = .21
		impact.stream = preload("res://art/archery/hit.wav")
		impact.play()
		return true
	flight.remaining -= step.length()
	if not wall.is_empty():
		if game.camera.global_position.distance_to(stop)<18:
			impact.stream = preload("res://art/archery/impact.wav")
			impact.play()
		return true
	if flight.remaining<.001 or stop.y < -24:
		return true
	flight.tip = stop
	flight.model.global_position = stop - flight.velocity.normalized()*.4
	align_y(flight.model,flight.velocity)
	flight.model.visible = game.camera.global_position.distance_squared_to(stop) > 2.9
	return false

# Distance along the swept segment, including shots that start inside the target.
static func contact(start: Vector3, stop: Vector3, center: Vector3, radius: float) -> float:
	var axis := stop-start
	var length := axis.length()
	var offset := center-start
	var along := offset.dot(axis/length)
	var disc := radius*radius - (offset.length_squared()-along*along)
	if disc<0:
		return INF
	var half := sqrt(disc)
	if along+half<0 or along-half>length:
		return INF
	return maxf(0,along-half)
