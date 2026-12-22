extends SceneTree

const PATH="user://test-camp.json"

func _initialize():
	call_deferred("run")

func run():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	var game=scene.instantiate()
	game.save_path=PATH
	root.add_child(game)
	game.command(KEY_B)
	assert(game.base==null)
	game.wood=8
	game.command(KEY_B)
	game.command(KEY_F)
	game.command(KEY_Q)
	assert(game.stash==2)
	for i in 100: game.work(.1)
	assert(game.stash>2)
	game.command(KEY_T)
	game.stash+=20
	game.command(KEY_G)
	for key in [KEY_1,KEY_2,KEY_3,KEY_5]: game.command(key)
	assert(game.buildings.size()==3)
	game.economy.tick(20)
	assert(game.economy.data.food==1)
	game.command(KEY_6)
	assert(game.economy.data.caps==18)
	game.command(KEY_P)
	game.command(KEY_1)
	game.family.tick(300)
	game.command(KEY_3)
	game.command(KEY_4)
	for key in [KEY_I,KEY_M,KEY_G,KEY_P]:
		game.command(key)
		game.update_view()
	game.command(KEY_ESCAPE)
	for i in 3:
		game.command(KEY_V)
		game.update_view()
	var amount=game.stash
	game.enemies[0].position=game.hero.position
	game.fight(.1)
	assert(game.bite>0)
	game.command(KEY_X)
	assert(game.bite==0 and not game.hero.get_node("Left").visible)
	game.fight(.1)
	assert(game.dead and game.wood==0)
	game.free()
	game=scene.instantiate()
	game.save_path=PATH
	root.add_child(game)
	assert(game.base and game.job and game.dead and game.stash==amount)
	game.command(KEY_R)
	assert(not game.dead and game.hero.get_node("Left").visible)
	assert(game.family.data.generation==2 and game.family.data.points==3)
	assert(game.family.speed_bonus()>1.18)
	assert(game.economy.data.caps==18 and game.buildings.size()==3)
	game.command(KEY_P)
	game.update_view()
	game.command(KEY_ESCAPE)
	game.bite=.05
	game.fight(.1)
	assert(game.dead)
	game.free()
	DirAccess.remove_absolute(PATH)
	print("PASS camp, worker, stash, infection, death, reload, succession")
	quit()
