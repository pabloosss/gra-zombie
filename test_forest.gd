extends SceneTree
const PATH="user://test-forest.json"
func _initialize(): call_deferred("go")
func go():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	var g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.command(KEY_E)
	assert(g.wood==0)
	g.yaw=PI/2
	g.hero.rotation.y=g.yaw
	assert(g.forest.aimed()==0)
	for i in 4: g.melee()
	assert(g.forest.falling.has(0))
	g.command(KEY_E)
	assert(g.wood==0)
	g.forest.tick(1.3)
	g.wood=8
	g.command(KEY_E)
	assert(g.wood==10 and g.forest.changes["0"].logs==6)
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(not g.trees[0].visible and g.forest.nearby()==0)
	g.wood=0
	g.command(KEY_E)
	g.command(KEY_E)
	assert(g.wood==6)
	g.clock+=121
	g.forest.tick(3)
	assert(g.trees[0].visible and g.forest.changes.is_empty())
	var z=g.enemies[0]
	z.position=Vector3.RIGHT*.7
	g.infected(z)
	assert(g.wound=="noga" and g.start_procedure("bandage")!="" and g.procedure==0)
	g.inv.bag.scrap=2
	g.inv.craft("saw")
	g.inv.bag.bandage=0
	g.command(KEY_N)
	g.pack_ui.decide("saw")
	g.command(KEY_E)
	g.treatment_tick(1)
	g.update_view()
	assert(g.treatment.actor.visible and not g.hero.visible and not g.grip.visible)
	var hand=g.treatment.saw.global_position
	g.treatment_tick(.15)
	g.update_view()
	assert(g.treatment.saw.global_position.distance_to(hand)>.01)
	g.treatment_tick(3)
	g.update_view()
	assert(g.inv.bleeding and g.leg_lost and g.inv.count("saw")==1 and not g.treatment.actor.visible and not g.hero.get_node("LegL").visible)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS chop, partial pickup, save, regrow, saw, animation and leg loss")
	quit()
