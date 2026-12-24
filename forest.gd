extends RefCounted
const Art=preload("res://art.gd")
const COLORS=["583c2e","23483c","326048","457558"]
var game
var parts=[]
var original=[]
var changes={}
var piles={}
var falling={}
var seed_time=0.0
var chips=[]

func setup(g):
	game=g
	for i in 12:
		var chip=Art.block(g,Vector3.ZERO,Vector3(.041,.032,.093),"e9bb78" if i%2 else "b07a4d")
		chip.hide()
		chips.append(chip)
	for color in COLORS:
		var mesh=g.get_node("Batch_"+color).multimesh
		parts.append(mesh)
		var transforms=g.get_node("Batch_"+color).get_meta("poses")
		original.append(transforms)

func aimed():
	var best=-1
	var score=0.84
	for i in game.trees.size():
		var tree=game.trees[i]
		var offset=tree.position-game.hero.position
		if not tree.visible or offset.length()>2.7: continue
		var alignment=offset.normalized().dot(-game.hero.basis.z) if offset.length()>.24 else 1.0
		if alignment>score and game.clear_path(game.hero.position,tree.position):
			score=alignment
			best=i
	return best

func chop():
	hit(aimed(),game.hero)

func hit(i,actor):
	if i<0 or not game.trees[i].visible: return
	var player=actor==game.hero
	var id=str(i)
	var row=changes.get(id,{"hp":4,"logs":0,"until":0.0})
	row.hp=maxi(0,int(row.hp)-(2 if player and game.inv.equipped.has("blade") else 1))
	changes[id]=row
	if not player and actor==game.worker: game.recruit.arrivals.gain("wood",2,4)
	if player or actor.position.distance_to(game.hero.position)<7: game.impact.sound(4)
	if player: game.impact.freeze=.032
	if player or actor.position.distance_to(game.hero.position)<7:
		for j in chips.size():
			var chip=chips[j]
			chip.position=game.trees[i].position+Vector3.UP*1.04+actor.basis.z*.18
			chip.set_meta("velocity",Vector3(sin(j*2.35)*1.8,.7+(j%5)*.49,cos(j*2.35)*1.8))
			chip.show()
	if row.hp==0:
		row.logs=8
		row.until=game.clock+120.0
		game.trees[i].hide()
		falling[i]=[0.0,-actor.basis.z]
		if player: game.notify("Drzewo pada • zbierz drewno przy pniu")
	elif player:
		game.notify("Sosna   •   %d / 4"%row.hp)
	game.save_game()

func pose(i,rot):
	var origin=game.trees[i].position
	for j in 4:
		var t=original[j][i]
		t.origin=origin+rot*(t.origin-origin)
		t.basis=rot*t.basis
		parts[j].set_instance_transform(i,t)

func settle(i):
	pose(i,Basis.from_scale(Vector3.ONE*.0001))
	if piles.has(i): piles[i].queue_free()
	var pile=Art.joint(game,game.trees[i].position,"Stump")
	piles[i]=pile
	Art.block(pile,Vector3.UP*.18,Vector3(.44,.36,.44),"69432d")
	Art.block(pile,Vector3.UP*.37,Vector3(.43,.025,.43),"d6ab76")
	var count=int(changes[str(i)].logs)
	for n in ceili(count/2.0):
		var log=Art.joint(pile,Vector3(.02,.135+floori(n/2.0)*.24,.55+(n%2)*.28),"Log")
		log.rotation.y=.07*n
		Art.block(log,Vector3.ZERO,Vector3(1.12,.235,.235),"794933")
		for side in [-1,1]:
			Art.block(log,Vector3(side*.566,0,0),Vector3(.02,.2,.2),"deb67f")

func nearby():
	var best=-1
	var distance=2.8
	for i in piles:
		var p=game.trees[i].position
		var d=game.hero.position.distance_to(p)
		if d<distance and changes[str(i)].logs>0 and game.clear_path(game.hero.position,p):
			best=i
			distance=d
	return best

func collect():
	var i=nearby()
	if i<0: return
	var inv=game.inv
	var row=changes[str(i)]
	var amount=mini(int(row.logs),floori((inv.capacity()-inv.mass(inv.bag))/1000.0))
	if amount<=0:
		game.notify("Pełny plecak • zwolnij miejsce")
		return
	if inv.receive({"wood":amount}):
		row.logs-=amount
		settle(i)
		game.notify("+%d drewna   •   na ziemi %d"%[amount,row.logs])
		game.save_game()

func restore(rows):
	changes=rows
	for id in changes.keys():
		var i=int(id)
		if changes[id].hp==0:
			game.trees[i].hide()
			settle(i)
	regrow()

func regrow():
	for i in piles.keys():
		var row=changes[str(i)]
		if row.logs>0 or row.until>game.clock: continue
		var p=game.trees[i].position
		if game.base and game.base.position.distance_to(p)<3.6: continue
		var occupied=false
		for obj in game.walls+game.buildings.values()+game.village.plots.values()+game.builder.home.units:
			if obj.position.distance_to(p)<2.6: occupied=true
		if occupied: continue
		game.trees[i].show()
		pose(i,Basis.IDENTITY)
		piles[i].queue_free()
		piles.erase(i)
		changes.erase(str(i))

func tick(dt):
	for chip in chips:
		if not chip.visible: continue
		var velocity=chip.get_meta("velocity")-Vector3.UP*dt*10
		chip.position+=velocity*dt
		chip.rotation.x+=dt*14
		chip.set_meta("velocity",velocity)
		if chip.position.y<.04: chip.hide()
	for i in falling.keys():
		var f=falling[i]
		f[0]+=dt
		var t=minf(1,f[0]/1.25)
		pose(i,Basis(Vector3.UP.cross(f[1]).normalized(),1.53*t*t))
		if t>=1:
			settle(i)
			falling.erase(i)
			if game.hero.position.distance_to(game.trees[i].position)<12: game.impact.sound(5)
	seed_time+=dt
	if seed_time>2:
		seed_time=0
		regrow()
