extends SceneTree
const PATH="user://housing-test.json"
func _initialize(): call_deferred("go")
func go():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	var g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.wood=6
	g.builder.begin("camp")
	g.builder.place()
	g.stash=55
	g.hero.position=g.base.position
	var b=g.builder
	var h=b.home
	b.begin("floor")
	for n in 48:
		g.yaw=n*TAU/48
		b.update()
		if b.reason=="": break
	print("floor ",b.reason,b.ghost.position)
	b.place()
	assert(h.units.size()==1)
	var p=h.units[0].position
	for kind in ["door","panel","window","panel","roof"]:
		b.begin(kind)
		b.turn=h.units.size()-1
		b.update()
		assert(b.reason=="")
		b.place()
	assert(h.units.size()==6)
	var door=h.units[1]
	var outside=door.position+Vector3.FORWARD*.8
	assert(not g.clear_path(p,outside))
	g.hero.position=p
	g.command(KEY_E)
	assert(g.clear_path(p,outside))
	g.save_game()
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	b=g.builder
	h=b.home
	assert(h.units.size()==6 and g.clear_path(p,outside))
	g.command(KEY_E)
	assert(not g.clear_path(p,outside))
	g.hero.position=g.base.position
	for id in ["chest","bed","lamp","well"]:
		b.begin(id)
		for n in 48:
			g.yaw=n*TAU/48
			b.update()
			if b.reason=="": break
		b.place()
		assert(b.kind=="")
	var well=h.units.back()
	g.hero.position=well.position+Vector3.BACK*1.1
	h.use(well)
	h.use(well)
	assert(g.inv.count("water")==3)
	g.hero.position=g.base.position
	var before=g.stash
	b.begin("remove")
	b.place()
	assert(h.units.size()==10)
	b.place()
	assert(h.units.size()==9 and g.stash==before+2)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS modular housing, collision, door, persistence, utilities, cooldown and dismantling")
	quit()
