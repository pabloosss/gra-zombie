extends SceneTree
func _initialize(): call_deferred("go")
func go():
	set_meta("village_demo",true)
	var g=load("res://world.tscn").instantiate()
	g.save_path="user://demo-check.json"
	DirAccess.remove_absolute(g.save_path)
	root.add_child(g)
	assert(g.showcase and g.near_base() and g.buildings.size()==3 and g.village.people.size()==13)
	assert(g.village.plots.size()==4 and g.job)
	assert(g.builder.home.units.size()==10)
	assert(g.life.family("field").store=="food")
	assert(g.life.models.size()==1)
	g.command(KEY_E)
	assert(g.modal==KEY_Y)
	g.command(KEY_ESCAPE)
	var start=g.worker.position
	for i in 240:
		g._physics_process(.05)
	assert(g.worker.position.distance_to(start)>.2)
	assert(not FileAccess.file_exists(g.save_path))
	var animal=g.wildlife.herd[0]
	g.hero.position=animal.body.position+Vector3.BACK*1.5
	g.inv.equipped.blade=true
	assert(g.wildlife.target(false,2.65) and not animal.body.visible)
	g.wildlife.tick(121)
	assert(animal.body.visible)
	g.set_physics_process(false)
	await create_timer(.55).timeout
	g.free()
	await create_timer(.18).timeout
	print("PASS demo, separate save, workers, hunting and wildlife renewal")
	quit()
