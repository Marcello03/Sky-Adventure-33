extends SceneTree
const Isles=preload("res://realms.gd")
func _initialize():
	for i in 4:
		for seed_value in range(1,26):
			var t=Isles.generate(seed_value,i,{})
			assert(t==Isles.generate(seed_value,i,{}))
			assert(t.values().count(3)>=10)
			for z in range(-10,10):
				assert(t.has(Vector3i(132,0,z)))
				for y in [1,2]:
					assert(not t.has(Vector3i(132,y,z)))
		print(Isles.TITLES[i]," 25 seeds OK")
	quit()
