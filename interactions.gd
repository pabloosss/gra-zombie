extends RefCounted
var g
var actions=[]
var selected=""
var index=0

func option(id,label,callable):
	actions.append([id,label,callable])

func refresh():
	actions.clear()
	g.life.offer(self)
	var loot=g.inv.near_drop(g)
	if loot>=0:
		var row=g.inv.drops[loot]
		option("drop","Podnieś %s ×%d"%[g.inv.ITEMS[row[0]][0],row[1]],pickup)
	for i in g.frontier.chests:
		if g.frontier.near(i) and g.frontier.chests[i].visible:
			option("outpost","Przeszukaj • "+g.frontier.NAMES[i],g.frontier.take.bind(i))
	var spot=g.roadside.nearby()
	if spot>=0:
		var item=g.roadside.SPOTS[spot][0]
		option("road","Podnieś • "+g.inv.ITEMS[item][0],g.roadside.take.bind(spot))
	var station=g.builder.home.nearest()
	var i=g.farm.row()
	var use_station=station and (i<0 or station.position.distance_to(g.hero.position)<1.55)
	if use_station: station_option(station)
	if i>=0:
		var e=g.economy.data
		var text="Rząd %d • "%(i+1)
		var stage=int(e.rows[i])
		text+=g.farm.TASK[stage] if stage!=3 else "Zbiór za %d s"%ceili(e.growth[i])
		option("farm","Pole • zarządzaj" if e.farmer else text,tend.bind(i))
	if station and not use_station: station_option(station)
	var logs=g.forest.nearby()
	if logs>=0: option("logs","Zbierz drewno ×%d"%g.forest.changes[str(logs)].logs,g.forest.collect)
	var wall=g.encounters.repair_target()
	if wall: option("repair","Palisada %d/8 • napraw za 1 drewno"%wall.get_meta("strength"),g.encounters.repair.bind(wall))
	if g.near_base():
		if g.farm.place()=="Skrzynia rodu": option("chest","Schowek rodu",open_chest)
		option("camp","Obóz • "+g.farm.place(),g.command.bind(KEY_Y))
	var person=g.village.closest()
	if person!="":
		var key={"shop":KEY_K,"doctor":KEY_N,"wood":KEY_F,"field":KEY_G,"pen":KEY_G,"smokehouse":KEY_G}.get(person,KEY_O)
		var title={"shop":"Handel","doctor":"Leczenie","wood":"Zmień pracę"}.get(person,g.village.JOBS[person][2])
		if g.survivors.dead(person):
			option(person,"Odzyskaj sprzęt • "+g.village.JOBS[person][0],g.talk.open.bind(person))
			actions.push_front(actions.pop_back())
		elif g.survivors.state(person).bite>0:
			option(person,"Pomoc • "+g.village.JOBS[person][0],g.talk.open.bind(person))
			actions.push_front(actions.pop_back())
		elif g.recruit.visitor(person):
			option(person,"Porozmawiaj • "+g.village.JOBS[person][0],g.talk.open.bind(person))
			if g.hero.position.distance_to(g.village.people[person].body.position)<1.5: actions.push_front(actions.pop_back())
		elif person in ["shop","doctor"]:
			option(person,g.village.JOBS[person][0]+" • "+title,g.command.bind(key))
			option("talk"+person,"Rozmawiaj • "+g.village.JOBS[person][0],g.talk.open.bind(person))
		else:
			option(person,"Rozmawiaj • "+g.village.JOBS[person][0],g.talk.open.bind(person))
			if g.village.people[person].body.position.distance_to(g.hero.position)<1.3:
				actions.push_front(actions.pop_back())
	var site=g.district.site(g.hero.position)
	if site>=0:
		if g.clock>=g.district.ready_at[site]: option("loot","Przeszukaj • "+g.district.NAMES[site],g.command.bind(KEY_L))
		if site==1 and person!="shop" and not g.survivors.dead("shop"): option("shop","Sklep • handel",g.command.bind(KEY_K))
	for n in g.cars.size():
		if g.hero.position.distance_to(g.cars[n])<3 and g.clock>=g.refill[n]:
			option("car","Przeszukaj wrak",g.command.bind(KEY_L))
	index=0
	if selected!="":
		for n in actions.size():
			if actions[n][0]==selected:
				index=n
				return
		selected=""

func station_option(b):
	option("station"+str(b.get_instance_id()),g.builder.home.prompt(b),g.builder.home.use.bind(b))

func pickup():
	g.notify(g.inv.pickup(g))

func open_chest():
	g.command(KEY_I)
	g.pack_ui.page(2)

func tend(i):
	if g.economy.data.farmer:
		g.command(KEY_X)
		return
	var msg=g.farm.tend(i)
	if msg!="":
		g.notify(msg)
		g.ttl=.55 if g.farm.gesture>0 else 2

func cycle(step):
	refresh()
	if actions.size()<2: return
	index=posmod(index+step,actions.size())
	selected=actions[index][0]
	g.ttl=0

func use():
	refresh()
	if actions.is_empty():
		g.notify("Podejdź do przedmiotu, mieszkańca lub obozu")
		return
	actions[index][2].call()

func hint():
	refresh()
	if actions.is_empty(): return ""
	var text="E   "+actions[index][1]
	if actions.size()>1: text+="    •    Kółko  %d/%d"%[index+1,actions.size()]
	return text
