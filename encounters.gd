extends RefCounted

const WINDUP=.72
var g
var danger=0.0
var cooldown=0.0
var push_motion=0.0

func reset():
	danger=0
	push_motion=0
	cooldown=0
	for z in g.enemies: z.set_meta("windup",0.0)

func shove():
	if cooldown>0 or g.procedure>0 or g.dead or g.modal or g.builder.kind!="": return
	var target=null
	var best=2.2
	for z in g.enemies:
		var offset=z.position-g.hero.position
		var distance=offset.length()
		if distance>=best or not g.clear_path(g.hero.position,z.position): continue
		if distance>.2 and offset.normalized().dot(-g.hero.basis.z)<.35: continue
		target=z
		best=distance
	if not target:
		g.notify("Zwróć się w stronę zombie • zasięg 2,2 m")
		return
	if g.stamina<25:
		g.notify("Odepchnięcie wymaga 25 kondycji")
		return
	g.stamina-=25
	g.safe=0
	cooldown=1.35
	push_motion=.32
	g.pending=false
	g.buffer=0
	g.swing=0
	g.net.strike(target,0)
	target.set_meta("windup",0.0)
	danger=0
	g.impact.sound(1)

func bites(dt):
	danger=0
	for z in g.enemies:
		var t=float(z.get_meta("windup",0.0))
		if g.bite>0 or z.get_meta("stun",0.0)>0 or z.position.distance_to(g.hero.position)>1.12 or not g.clear_path(z.position,g.hero.position) or between(z.position,g.hero.position):
			if t>0: z.set_meta("windup",0.0)
			continue
		t+=dt
		z.set_meta("windup",t)
		danger=maxf(danger,t/WINDUP)
		if t>=WINDUP:
			reset_windup()
			g.infected(z)
			return

func reset_windup():
	danger=0
	for z in g.enemies: z.set_meta("windup",0.0)

func intercept(z,point,dt):
	for wall in g.walls:
		var v=wall.to_local(z.position)
		if absf(v.x)>1.61 or absf(v.z)>1.04: continue
		var end=wall.to_local(point)
		if v.z*end.z>0 and absf(end.z)>=absf(v.z): continue
		if absf(v.x)>1.45 or absf(v.z)>.78: continue
		var beat=float(z.get_meta("bash",0.0))+dt
		z.set_meta("bash",beat)
		z.set_meta("siege",true)
		if beat>=1.2:
			z.set_meta("bash",0.0)
			var hp=int(wall.get_meta("strength",8))-1
			wall.set_meta("strength",hp)
			wall.scale.y=.68+.04*hp
			if wall.position.distance_to(g.hero.position)<8: g.impact.sound(4)
			if hp<=0:
				g.walls.erase(wall)
				wall.queue_free()
				g.notify("Zombie przebiło palisadę")
				g.save_game()
		return true
	return false

func between(start,finish):
	for wall in g.walls:
		var a=wall.to_local(start)
		var b=wall.to_local(finish)
		if a.z*b.z>0 or absf(a.z-b.z)<.001: continue
		if absf(lerpf(a.x,b.x,a.z/(a.z-b.z)))<1.17: return true
	return false

func repair_target():
	var result=null
	var nearest=2.6
	for w in g.walls:
		var distance=w.position.distance_to(g.hero.position)
		if distance<nearest and w.get_meta("strength",8)<8 and g.clear_path(g.hero.position,w.position):
			result=w
			nearest=distance
	return result

func repair(w):
	if not w or w.get_meta("strength",8)>=8: return
	if g.wood>0: g.wood-=1
	elif g.near_storage() and g.stash>0: g.stash-=1
	else:
		g.notify("Naprawa wymaga 1 drewna")
		return
	var hp=mini(8,w.get_meta("strength")+4)
	w.set_meta("strength",hp)
	w.scale.y=.68+.04*hp
	g.notify("Naprawiono palisadę • %d/8"%hp)
	g.save_game()
