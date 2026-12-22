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
	
	var c=Camera3D.new()
	v.add_child(c)
	c.projection=Camera3D.PROJECTION_ORTHOGONAL
	c.size=1.56
	c.position=Vector3(.7,1,4)
	c.look_at(Vector3.ZERO)
	for i in 2:
		var l=DirectionalLight3D.new()
		v.add_child(l)
		l.rotation_degrees=Vector3(-48,35 if i else -45,0)
		l.light_energy=.73 if i else .47
		l.shadow_enabled=i==1
	for file in DirAccess.get_files_at("res://art/realms"):
		if file.contains("hunter") or not file.ends_with(".glb"): continue
		var holder=Node3D.new()
		v.add_child(holder)
		var item=load("res://art/realms/"+file).instantiate()
		holder.add_child(item)
		var family=file.get_basename().split("_")[1]
		item.position.y=-.22 if family=="blade" else 0
		holder.rotation.z=-.66 if family=="blade" else (.29 if family=="bar" else 0)
		c.size={"ore":.45,"key":.56,"bar":.56,"blade":.89,"vest":1.08}[family]
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var im=v.get_texture().get_image()
		im.resize(160,160,Image.INTERPOLATE_LANCZOS)
		im.fix_alpha_edges()
		print(file,im.save_png("res://art/realms/"+file.get_basename()+".png"))
		holder.free()
	quit()
