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
	game.bite=.05
	game.fight(.1)
	assert(game.dead)
	game.free()
	DirAccess.remove_absolute(PATH)
	print("PASS camp, worker, stash, infection, death, reload, succession")
	quit()
