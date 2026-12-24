extends SceneTree
const PATH="user://learning18.json"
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
	g.economy.data.field=true
	g.economy.data.farmer=true
	g.refresh_buildings()
	g.work(.01)
	var v=g.village
	var site=g.buildings.field
	var n=v.people.field
	var p=site.position+Vector3.BACK*1.76
	n.body.position=p
	v.produce("field",site,p,"Brak drogi",30)
	assert(a.points("field",0)==0)
	for i in 4:
		n.row=i
		v.produce("field",site,p,"",9.0)
	assert(a.stats("field")[0]==2 and a.points("field",0)==0)
	assert(is_equal_approx(a.work_rate("field"),1.15))
	assert(a.stats("wood")[0]==1)
	n.row=4
	v.produce("field",site,p,"",9.0)
	assert(a.points("field",0)==10)
	r.invite("scout0")
	r.switch_job("scout0","field")
	assert(a.stats("scout0")[0]==2 and a.points("scout0",0)==10)
	assert(a.stats("field")[0]==5 and a.points("field",0)==0)
	a.gain("field",0,121)
	assert(a.stats("field")[0]==6 and a.points("field",0)==1)
	a.gain("wood",2,10000)
	assert(a.stats("wood")[2]==10 and a.points("wood",2)==0)
	g.forest.hit(0,g.worker)
	assert(a.stats("wood")[2]==10)
	g.save_game()
	g.free()
	g=load_game()
	g.work(.01)
	a=g.recruit.arrivals
	assert(a.stats("scout0")[0]==2 and a.points("scout0",0)==10)
	assert(a.stats("field")[0]==6 and a.points("field",0)==1)
	g.hero.position=g.village.people.field.body.position
	g.talk.open("field")
	await process_frame
	await process_frame
	g.command(KEY_ESCAPE)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS work XP, blocked work, level bonuses, cap, job transfer and reload")
	quit()
