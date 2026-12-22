extends SceneTree
func _initialize():
	for value in [1,17,77,438,9999,2147483000]:
		var shapes={}
		var all_cells=preload("res://original.gd").generate(value,shapes)
		var plan=preload("res://grove_plan.gd").new(value)
		var count=0
		for x in range(-2,3):
			for z in range(-2,3):
				var k=Vector2i(x,z)
				var cells=plan.cells(k,false)
				for p in cells:
					assert(all_cells.get(p)==cells[p][0] and shapes.get(p)==cells[p][1],str(value," ",p))
					count+=1
		assert(count==all_cells.size())
		print("MATCH ",value," ",count)
	for value in [1,17,77,438,9999,2147483000]:
		var plan=preload("res://grove_plan.gd").new(value)
		var tiles={}
		for x in range(-2,10):
			for z in range(-2,4):
				var k=Vector2i(x,z)
				var cells=plan.cells(k)
				tiles[k]=cells
				for p in cells:
					assert(Rect2i(plan.OFFSET+k*16,Vector2i(16,16)).has_point(Vector2i(p.x,p.z)))
		var keys=tiles.keys()
		keys.reverse()
		for k in keys:
			assert(tiles[k]==plan.cells(k))
		for x in range(132,249):
			var cells=tiles[Vector2i(floori((x-124)/16.),1)]
			assert(cells.has(Vector3i(x,0,12)))
			for h in [1,2,3]:
				assert(not cells.has(Vector3i(x,h,12)),str(value," blocked ",x))
		print("ORDER AND WALKWAY OK ",value)
	quit()
