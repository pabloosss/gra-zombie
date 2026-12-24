extends SceneTree
const PATH="user://survivors-test15.json"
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
	g.job=true
	g.safe=0
	var n=g.village.people.wood
	var s=g.survivors.state("wood")
	g.inv.bag={"kit":2,"saw":1,"vest":1,"boots":1,"blade":1,"bandage":2}
	g.sidearm=true
	g.magazine=3
	g.reserve=10
	g.hero.position=n.body.position
	g.command(KEY_E)
	assert(g.talk.who=="wood")
	for k in [KEY_5,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8]: g.command(k)
	await process_frame
	await process_frame
	assert(s.ammo==11 and not g.sidearm and g.reserve==2 and g.magazine==0)
	assert(s.vest and s.blade and s.boots and not g.inv.count("vest"))
	g.command(KEY_E)
	g.hero.position=Vector3(0,0,18)
	g.spawn(n.body.position+Vector3.BACK*5)
	var z=g.enemies.back()
	for i in 8: g.watch.tick(.05)
	assert(not g.enemies.has(z) and s.ammo==10 and n.pistol.visible)
	g.spawn(n.body.position+Vector3.BACK)
	g.survivors.tick(.65)
	assert(s.hp==88 and s.bite==45)
	g.hero.position=n.body.position
	g.talk.open("wood")
	g.command(KEY_5)
	g.command(KEY_1)
	assert(s.hp==100 and s.bite>0 and g.inv.count("bandage")==1)
	g.command(KEY_3)
	assert(not s.lost)
	g.command(KEY_3)
	assert(s.lost and s.bite==0 and not n.body.get_node("Left").visible and g.inv.count("kit")==1)
	g.command(KEY_2)
	assert(s.hp==100 and not g.inv.count("kit"))
	g.command(KEY_E)
	g.hero.position=Vector3(0,0,18)
	g.enemies.back().set_meta("stun",0)
	g.survivors.tick(.65)
	assert(s.hp==0 and not g.job)
	g.free()
	g=load_game()
	n=g.village.people.wood
	assert(g.survivors.dead("wood") and not g.job)
	g.hero.position=n.body.position
	g.command(KEY_F)
	assert(not g.job)
	g.command(KEY_E)
	assert(g.survivors.panel)
	for k in [KEY_4,KEY_6,KEY_7,KEY_8,KEY_6]: g.command(k)
	assert(g.sidearm and g.reserve==12 and g.inv.count("vest")==1 and g.inv.count("blade")==1)
	g.command(KEY_E)
	g.survivors.state("shop").bite=.1
	g.survivors.tick(.2)
	assert(g.survivors.dead("shop"))
	g.free()
	g=load_game()
	assert(g.survivors.dead("shop") and not g.survivors.state("wood").gun and g.inv.count("vest")==1)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS NPC gear, ammo, wounds, infection, amputation, death, recovery and reload")
	quit()
