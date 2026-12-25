extends MeshInstance3D

# Local -X points along the flake. The whole assembly pivots at the grip.
const BLADE_YAW := -1.19
const EDGE := Vector3(-.207,.294,0.)
const SIZE := 1.36
const WINDUP := .32
const CONTACT := .49
const LOW := .63
const RESET := .93
const STRIKE := Vector3(-.165,.2,.25)
var stroke := ImmediateMesh.new()
var blade := Basis(Vector3.UP,BLADE_YAW)*EDGE*SIZE

func _init():
	name="AxeSwing"
	mesh=stroke
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light:=StandardMaterial3D.new()
	light.vertex_color_use_as_albedo=true
	light.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	light.cull_mode=BaseMaterial3D.CULL_DISABLED
	light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material_override=light
	hide()

func pose(t:float, pace:float, bob:float, gap:float, left:bool, first_person:bool):
	var hand:=get_parent() as Node3D
	var rim:=clampf(.46*get_viewport().get_visible_rect().size.aspect(),.53,1.18)
	var rest:=Vector3(rim,-.527+bob-.052*pace,-.875)
	var idle:=Vector3(-.043,.045,.432).lerp(Vector3(-.06,0.,.04),pace)
	var wind:=smoothstep(0.,WINDUP,t)
	var swing:=smoothstep(WINDUP,CONTACT,t)
	var follow:=smoothstep(.505,LOW,t)
	var withdraw:=smoothstep(.70,RESET,t)
	var raised:=rest.lerp(Vector3(rim*.97,.052,-.704),wind)
	var cocked:=idle.lerp(Vector3(.46,-.13,-.14),wind)
	# Solve for the grip position at contact. Paired blades straddle the reticle.
	var hit:=Vector3(gap,0.,0.)-Basis.from_euler(STRIKE)*blade
	hit.z=-.925
	var through:=Vector3(.262+gap,-.473,-.98)
	var pos:=_arc(raised,hit,swing).lerp(through,follow).lerp(rest,withdraw)
	pos+=Vector3(.032,-.06,.015)*sin(PI*withdraw)
	var rot:=cocked.lerp(STRIKE,swing).lerp(Vector3(-.92,.04,.35),follow).lerp(idle,withdraw)
	var grip:=Transform3D(Basis.from_euler(rot).scaled(Vector3.ONE*SIZE),pos)
	hand.transform=Transform3D(Basis.FLIP_X,Vector3.ZERO)*grip if left else grip
	visible=first_person and t>WINDUP and t<.565
	if visible:
		_trail(t,grip.affine_inverse(),raised,cocked,hit)

# Lead with the edge, then accelerate down through the block.
func _arc(start:Vector3, end:Vector3, f:float) -> Vector3:
	return start.lerp(end,f)+Vector3(-.158,.056,0.)*sin(f*PI)

# Sample the same downswing independently of frame rate. The glint fades
# across its width and toward the tail, then ends as the blade drops away.
func _trail(t:float, local:Transform3D, raised:Vector3, cocked:Vector3, hit:Vector3):
	stroke.clear_surfaces()
	var fade:=1.-smoothstep(CONTACT,.565,t)
	var span:=minf(.138,t-WINDUP)
	var offset:=Vector3(-.052,.022,0.)
	for edge in [-1.,1.]:
		stroke.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 8:
			var f:=i/7.
			var s:=smoothstep(WINDUP,CONTACT,minf(t,CONTACT)-span*f)
			var point:=_arc(raised,hit,s)+Basis.from_euler(cocked.lerp(STRIKE,s))*blade
			stroke.surface_set_color(Color(.88,.98,1.,.78*fade*(1.-f*f)))
			stroke.surface_add_vertex(local*point)
			stroke.surface_set_color(Color(.59,.85,1.,0.))
			stroke.surface_add_vertex(local*(point+offset*float(edge)*(1.-f*.75)))
		stroke.surface_end()
