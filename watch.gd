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
		if maxf(absf(pos.x),absf(pos.z))>49 or g.district.blocked(pos) or pos.distance_to(g.hero.position)<5: continue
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
	if g.net.is_guest() or g.safe>0:
		guards.clear()
		alert=false
		return
	if g.base:
		countdown-=dt
		if countdown<=0 and not g.showcase and not alert: raid()
	var v=g.village
	var dangers=[]
	for z in g.enemies:
		if not g.base: continue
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
	var order=v.people.keys()
	if alert:
		var scores={}
		for id in order:
			var distance=INF
			var pos=v.people[id].body.position
			for z in dangers:
				if not g.encounters.between(pos,z.position):
					distance=minf(distance,pos.distance_to(z.position))
			scores[id]=distance*(.6 if g.orders.assigned(id) else 1.0)/(1.0+.12*g.recruit.arrivals.bonus(id,1))
		order.sort_custom(func(a,b): return scores[a]<scores[b])
	for id in order:
		if g.survivors.dead(id): continue
		var npc=v.people[id]
		var at=npc.body.position
		var policy=g.survivors.state(id).get("rule",0)
		var best=null
		var score=18.0
		for z in g.enemies:
			var dist=at.distance_to(z.position)
			if policy==1 or g.recruit.visitor(id) or id in ["doctor","shop"] or z not in dangers:
				var gear=g.survivors.state(id)
				if dist>(6.0 if gear.gun and gear.ammo>0 else 1.8) or not g.clear_path(at,z.position): continue
			if assigned.get(z,0)>=2 or dist>=score: continue
			if g.encounters.between(at,z.position): continue
			best=z
			score=dist
		if not best: continue
		assigned[best]=assigned.get(best,0)+1
		guards[id]=true
		var s=g.survivors.state(id)
		var ranged=s.gun and s.ammo>0 and (policy!=2 or score<3.5)
		var close=score<([10.0,8.0,14.0][int(s.get("model",0))] if ranged else 1.85) and g.clear_path(at,best.position)
		var aim=best.position
		if not close:
			v.move(id,aim,dt,"Do obrony")
			npc.tool.show()
			npc.beat=0.0
			continue
		var old=npc.get("beat",0.0)
		npc.beat=fmod(old+dt*(1.0+.12*g.recruit.arrivals.bonus(id,1)),1.85 if s.lost else 1.22)
		v.move(id,at,dt,"Broni obozu",false,false,aim)
		npc.tool.visible=not ranged and not s.blade
		npc.pistol.visible=ranged
		npc.edge.visible=not ranged and s.blade
		npc.pistol.get_node("Flash").visible=ranged and npc.beat>=.34 and npc.beat<.42
		npc.body.get_node("Right").rotation.x=1.42 if ranged else 1.1+1.15*cos(PI*minf(1,npc.beat/.42))
		if old<.34 and npc.beat>=.34:
			if ranged: s.ammo-=1
			g.net._apply_hit(best,2 if ranged or s.blade else 1,at)
			g.recruit.arrivals.gain(id,1,12 if g.enemies.has(best) else 20)
			if at.distance_to(g.hero.position)<10: g.impact.sound(3 if ranged else 1)
			if not g.enemies.has(best):
				dangers.erase(best)
				kills+=1
				if not g.recruit.visitor(id): g.community.service(id,2)
	for id in v.people:
		if not guards.has(id): v.people[id].beat=0.0
