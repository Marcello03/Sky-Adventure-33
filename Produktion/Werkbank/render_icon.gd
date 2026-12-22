extends SceneTree
func _initialize():
	call_deferred("render")
func render():
	var v=SubViewport.new()
	v.size=Vector2i(512,512)
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	v.own_world_3d=true
	v.msaa_3d=Viewport.MSAA_4X
	root.add_child(v)
	v.add_child(load("res://art/soft/Windwerft_03.glb").instantiate())
	var c=Camera3D.new()
	v.add_child(c)
	c.projection=Camera3D.PROJECTION_ORTHOGONAL
	c.size=1.56
	c.position=Vector3(1.5,2.15,3.1)
	c.look_at(Vector3(0,.5,0))
	for i in 2:
		var l=DirectionalLight3D.new()
		v.add_child(l)
		l.rotation_degrees=Vector3(-48,35 if i else -45,0)
		l.light_energy=.73 if i else .47
		l.shadow_enabled=i==1
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	var im=v.get_texture().get_image()
	im.resize(192,192,Image.INTERPOLATE_LANCZOS)
	im.fix_alpha_edges()
	print(im.save_png("res://art/items/werft.png"))
	quit()
