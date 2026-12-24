extends SceneTree
func _initialize(): call_deferred("go")
func go():
	set_meta("village_demo",true)
	var g=load("res://world.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var r=g.recruit
	var v=g.village
	r.invite("scout0")
	r.switch_job("scout0","field")
	var point=g.buildings.field.position+Vector3.BACK*1.76
	var n=v.people.field
	n.row=0
	n.body.position=point
	v.produce("field",g.buildings.field,point,"",1.0)
	assert(is_equal_approx(n.worked,1.6))
	assert(r.arrivals.bonus("field",0)==4)
	r.invite("scout1")
	g.safe=0
	for z in g.enemies: z.free()
	g.enemies.clear()
	var guard=v.people.scout1
	guard.body.position=Vector3(0,0,-6)
	g.spawn(Vector3(0,0,-7))
	for i in 5: g.watch.tick(.05)
	assert(g.enemies[0].get_meta("hp")==1)
	assert(r.arrivals.points("scout1",1)==12)
	assert(r.arrivals.bonus("scout1",1)==4)
	g.free()
	print("PASS actual farming progress and accelerated attack")
	quit()
