extends SceneTree
const PATH="user://arrival-qa.json"
func _initialize(): call_deferred("go")
func load_game():
	var g=load("res://world.tscn").instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.set_physics_process(false)
	return g

func go():
	DirAccess.remove_absolute(PATH)
	var g=load_game()
	g.build(Vector3(0,0,3))
	var r=g.recruit
	var a=r.arrivals
	assert(a.remaining>=90 and a.remaining<=150)
	g.work(.02)
	assert(a.serial==0)
	a.remaining=.01
	g.work(.02)
	assert(a.serial==1 and r.visitor("arrival1"))
	var scores=a.stats("arrival1").duplicate()
	var name=g.village.JOBS.arrival1[0]
	assert(scores.max()==5 and scores.min()>=1)
	g.hero.position=g.village.people.arrival1.body.position
	g.command(KEY_E)
	assert(g.talk.who=="arrival1")
	await process_frame
	await process_frame
	g.command(KEY_1)
	g.command(KEY_1)
	assert(a.stats("wood")==scores and g.village.JOBS.wood[0]==name)
	for i in 8:
		a.tick(151)
		await process_frame
	assert(a.serial==9 and a.rolled.size()==6)
	assert(not a.rolled.has("arrival2") and a.rolled.has("arrival1"))
	assert(a.speciality("arrival9")!=a.speciality("arrival8"))
	g.hero.position=g.base.position
	g.command(KEY_Y)
	g.command(KEY_R)
	g.command(KEY_RIGHT)
	assert(r.page==1)
	await process_frame
	await process_frame
	g.command(KEY_1)
	assert(r.selected=="arrival1")
	g.command(KEY_ESCAPE)
	g.command(KEY_ESCAPE)
	g.command(KEY_ESCAPE)
	var remaining=a.remaining
	g.save_game()
	g.free()
	g=load_game()
	r=g.recruit
	a=r.arrivals
	assert(a.serial==9 and is_equal_approx(a.remaining,remaining))
	assert(a.stats("wood")==scores and g.village.JOBS.wood[0]==name)
	assert(r.visitor("arrival9") and not r.visitor("arrival1"))
	a.tick(151)
	assert(a.serial==10)
	assert(a.bonus("scout0",0)==4)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS timed arrivals, rotating pool, skills, job swap, pages and reload")
	quit()
