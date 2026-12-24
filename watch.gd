extends RefCounted
var g
var guards={}
var countdown=100.0
var kills=0
var alert=false

func raid():
	if not g.base or g.net.is_guest() or alert: return
	countdown=10
	var center=g.base.position
	var count=0
	for i in 24:
		var pos=center+Vector3.FORWARD.rotated(Vector3.UP,i*2.4)*10.8
		if maxf(absf(pos.x),absf(pos.z))>23 or g.district.blocked(pos) or pos.distance_to(g.hero.position)<5: continue
		if g.enemies.size()>=12: break
		g.spawn(pos)
		g.enemies.back().set_meta("raider",true)
		count+=1
		if count>=3: break
	if count:
		g.safe=0
		countdown=120
		g.notify("Alarm • zombie idą na obóz")

func target(z,normal):
	if not g.base or not z.get_meta("raider",false): return normal
	var best=g.base.position
	var dist=6.0
	for id in guards:
		var p=g.village.people[id].body.position
		if z.position.distance_to(p)<dist:
			dist=z.position.distance_to(p)
			best=p
	return normal if z.position.distance_to(normal)<dist else best

func tick(dt):
	if not g.base or g.net.is_guest() or g.safe>0:
		guards.clear()
		alert=false
		return
	countdown-=dt
	if countdown<=0 and not g.showcase and not alert: raid()
	var v=g.village
	var dangers=[]
	for z in g.enemies:
		if z.position.distance_to(g.base.position)<11.5: dangers.append(z)
		if z.get_meta("raider",false) and z.position.distance_to(g.base.position)<1.4 and g.clear_path(z.position,g.base.position) and not g.encounters.between(z.position,g.base.position):
			var raid_time=z.get_meta("raid_time",0.0)+dt
			if raid_time>=5:
				z.set_meta("raider",false)
				if g.economy.data.food>0:
					g.economy.data.food-=1
					g.notify("Zombie zniszczyło jedną rację w obozie")
			z.set_meta("raid_time",raid_time)
		else: z.set_meta("raid_time",0.0)
	alert=not dangers.is_empty()
	guards.clear()
	var assigned={}
	for id in v.people:
		if id in ["doctor","shop"] or not alert: continue
		var npc=v.people[id]
		var at=npc.body.position
		var best=null
		var score=18.0
		for z in dangers:
			var dist=at.distance_to(z.position)
			if assigned.get(z,0)>=2 or dist>=score: continue
			if g.encounters.between(at,z.position): continue
			best=z
			score=dist
		if not best: continue
		assigned[best]=assigned.get(best,0)+1
		guards[id]=true
		var close=score<1.85 and g.clear_path(at,best.position)
		var aim=best.position
		if not close:
			v.move(id,aim,dt,"Do obrony")
			npc.tool.show()
			npc.beat=0.0
			continue
		var old=npc.get("beat",0.0)
		npc.beat=fmod(old+dt,1.22)
		v.move(id,at,dt,"Broni obozu",false,false,aim)
		npc.tool.show()
		npc.body.get_node("Right").rotation.x=1.1+1.15*cos(PI*minf(1,npc.beat/.42))
		if old<.34 and npc.beat>=.34:
			g.net._apply_hit(best,1,at)
			if at.distance_to(g.hero.position)<10: g.impact.sound(1)
			if not g.enemies.has(best):
				dangers.erase(best)
				kills+=1
	for id in v.people:
		if not guards.has(id): v.people[id].beat=0.0
