extends SceneTree
const PATH="user://recruits16.json"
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
	var v=g.village
	g.hero.position=v.people.scout0.body.position
	g.command(KEY_E)
	assert(g.modal==KEY_T and g.talk.who=="scout0")
	g.command(KEY_1)
	assert(g.recruit.visitor("scout0"))
	g.command(KEY_E)
	g.build(Vector3(0,0,3))
	g.survivors.state("wood").vest=true
	g.survivors.die("wood")
	g.survivors.state("scout0").boots=true
	g.command(KEY_E)
	g.command(KEY_1)
	await process_frame
	await process_frame
	assert(g.recruit.choosing and g.council.hits.size()>=6)
	g.command(KEY_1)
	assert(g.job and g.worker==v.people.wood.body and v.JOBS.wood[0]=="Kaja")
	assert(g.survivors.dead("scout0") and g.survivors.state("scout0").vest and g.survivors.state("wood").boots)
	for i in 600: g.work(.05)
	assert(g.stash>0)
	g.hero.position=v.people.scout1.body.position
	g.command(KEY_E)
	g.command(KEY_1)
	g.command(KEY_P)
	assert(not g.recruit.visitor("scout1"))
	var p=v.people.scout1.body.position
	for i in 80: g.work(.05)
	assert(v.people.scout1.body.position.distance_to(p)>1)
	g.save_game()
	g.free()
	g=load_game()
	v=g.village
	assert(v.JOBS.wood[0]=="Kaja" and v.JOBS.scout0[0]=="Lena" and g.survivors.dead("scout0"))
	assert(g.worker==v.people.wood.body and g.job and g.survivors.state("wood").boots)
	assert(not g.recruit.visitor("scout1") and g.recruit.visitor("scout2"))
	g.cargo=false
	g.hero.position=g.base.position
	g.command(KEY_Y)
	g.command(KEY_R)
	assert(g.modal==KEY_R)
	await process_frame
	await process_frame
	g.talk.quests.scout1=1
	g.command(KEY_B)
	assert(g.recruit.selected=="scout1")
	g.command(KEY_1)
	assert(g.talk.quests.wood==1 and g.talk.quests.scout1==0)
	assert(v.JOBS.wood[0]=="Witek" and v.JOBS.scout1[0]=="Kaja")
	assert(g.survivors.state("scout1").boots and not g.survivors.state("wood").boots)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS invitation, replacement, logging, patrol, persistence and job swap")
	quit()
