extends RefCounted
const NAMES=["Bartek","Zofia","Łukasz","Anka","Marek","Ewa","Kuba","Jagna","Patryk","Olek","Laura","Kalina","Hubert","Dorota","Hania","Kamil","Sara","Andrzej","Radek","Daria","Mira","Nikodem","Tomek","Iza","Emil","Bruno","Filip","Jacek","Celina","Stefan"]
const COLORS=["d7943c","638dba","a65138","7d924a","8d71b1","4fb09e","c46385","6c8792"]
const SKILLS=["Rolnictwo","Walka","Wyrąb","Rzemiosło","Sprawność"]
const TRAITS=["Rolnik","Wojownik","Drwal","Rzemieślnik","Biegacz"]
const DEFAULT=[1,1,1,1,1]
const MAX_LEVEL=10
const COLORS_XP=["a8d078","f18e6d","e5b572","7bcac6","96b6ee"]
var profiles={}
var xp={}
var notices=[]
var rolled={}
var serial=0
var remaining=0.0
var rng=RandomNumberGenerator.new()
var last=-1
var r
var g

func init(recruit):
	r=recruit
	g=r.g
	rng.randomize()
	remaining=rng.randf_range(90,150)
	profiles.scout0=[5,2,2,3,2]
	profiles.scout1=[2,5,3,1,3]
	profiles.scout2=[1,3,5,2,3]

func snapshot():
	return {"xp":xp,"profiles":profiles,"rolled":rolled,"serial":serial,"remaining":remaining,"last":last}

func restore(saved):
	xp=saved.get("xp",{})
	profiles.merge(saved.get("profiles",{}),true)
	for id in profiles:
		for i in 5: profiles[id][i]=int(profiles[id][i])
	rolled=saved.get("rolled",{})
	serial=int(saved.get("serial",0))
	remaining=float(saved.get("remaining",remaining))
	last=int(saved.get("last",-1))
	for id in rolled: register(id)

func register(id):
	var row=rolled[id]
	r.EXTRA.append(id)
	r.homes[id]=Vector3(row.x,0,row.z)
	g.village.JOBS[id]=[row.title,row.tint,"Patrol"]
	r.identities[id]=id

func stats(id):
	return profiles.get(r.identities.get(id,id),DEFAULT)

func bonus(id,skill):
	var steps=int(stats(id)[skill])-1
	return mini(steps,4)+maxi(0,steps-4)*.4

func needed(level):
	return 40+20*(level-1)

func points(id,skill):
	var uid=r.identities[id]
	return float(xp[uid][skill]) if xp.has(uid) else 0.0

func gain(id,skill,amount):
	if amount<=0 or r.visitor(id) or g.survivors.dead(id): return
	var uid=r.identities[id]
	if not profiles.has(uid): profiles[uid]=DEFAULT.duplicate()
	var levels=profiles[uid]
	if levels[skill]>=MAX_LEVEL: return
	if not xp.has(uid): xp[uid]=[0.0,0.0,0.0,0.0,0.0]
	var progress=xp[uid]
	progress[skill]+=amount
	while levels[skill]<MAX_LEVEL and progress[skill]>=needed(levels[skill]):
		progress[skill]-=needed(levels[skill])
		levels[skill]+=1
		notices.push_front([g.clock,g.village.JOBS[id][0],skill,levels[skill]])
		if notices.size()>3: notices.pop_back()
	if levels[skill]>=MAX_LEVEL: progress[skill]=0.0

func focus(id):
	if g.watch.guards.has(id): return 1
	if id in ["field","pen"]: return 0
	if id=="wood": return 2
	if id in ["mine","forge","smokehouse","cans"]: return 3
	return 4

func fraction(id,skill):
	var level=stats(id)[skill]
	return 1.0 if level==MAX_LEVEL else points(id,skill)/needed(level)

func cards(ui,id,x,y,width):
	var levels=stats(id)
	var w=floori(width/5.0)
	for i in 5:
		var left=x+w*i
		var tint=Color(COLORS_XP[i])
		var level=levels[i]
		ui.draw_rect(Rect2(left,y,w-6,99),Color("20363a"))
		ui.txt(left+9,y+22,SKILLS[i],ui.PAPER,15)
		ui.txt(left+9,y+50,"Poz. %d"%level,tint,18)
		ui.txt(left+w-61,y+49,"+%d%%"%roundi(bonus(id,i)*[15,12,15,15,6][i]),ui.SUB,13)
		ui.draw_rect(Rect2(left+10,y+61,w-26,5),Color("101e21"))
		ui.draw_rect(Rect2(left+10,y+61,(w-26)*fraction(id,i),5),tint)
		var text="MAKS." if level==MAX_LEVEL else "%d / %d PD"%[floori(points(id,i)),needed(level)]
		ui.txt(left+9,y+87,text,ui.SUB,13)

func speciality(id):
	var scores=stats(id)
	return TRAITS[scores.find(scores.max())] if scores.max()>1 else "Bez specjalizacji"

func work_rate(id):
	return 1.0+.15*bonus(id,0 if id in ["field","pen"] else 3)

func speed(id):
	return 1.0+.06*bonus(id,4)

func spawn_point():
	for attempt in 60:
		var p=Vector3(rng.randi_range(-22,22),0,rng.randi_range(-20,21))
		if g.hero.position.distance_to(p)<7 or (g.base and g.base.position.distance_to(p)<6): continue
		var ok=true
		for offset in [-1,0,1]:
			if g.district.blocked(p+Vector3.RIGHT*offset): ok=false
		for n in g.village.people.values():
			if n.body.position.distance_to(p)<3: ok=false
		for z in g.enemies:
			if z.position.distance_to(p)<5: ok=false
		for tree in g.trees:
			if tree.visible and tree.position.distance_to(p)<1.9: ok=false
		for site in g.village.plots.values()+g.buildings.values()+g.walls+g.builder.home.units:
			if site.position.distance_to(p)<2.7: ok=false
		if not ok: continue
		var d=g.district
		if d.grid.get_point_path(d.cell(p),d.cell(g.hero.position)).is_empty(): continue
		return p
	return null

func retire(id):
	g.village.people[id].body.queue_free()
	for table in [g.village.people,g.village.JOBS,g.survivors.data,r.homes,r.identities,profiles,xp,rolled,g.watch.guards,g.talk.quests]:
		table.erase(id)
	r.EXTRA.erase(id)

func tick(dt):
	remaining-=dt
	if remaining>0: return
	remaining=10.0
	var p=spawn_point()
	if p==null: return
	var waiting=0
	var candidate=""
	var oldest=INF
	var expired=[]
	for id in rolled:
		if not r.visitor(id): continue
		var s=g.survivors.state(id)
		if s.hp<=0:
			if not (s.gun or s.vest or s.blade or s.boots) and g.village.people[id].body.position.distance_to(g.hero.position)>8:
				expired.append(id)
			continue
		waiting+=1
		var n=g.village.people[id]
		if s.gun or s.vest or s.blade or s.boots or s.bite>0 or s.lost or s.hp<100 or g.watch.guards.has(id): continue
		if n.body.position.distance_to(g.hero.position)<6: continue
		if rolled[id].order<oldest:
			candidate=id
			oldest=rolled[id].order
	for id in expired: retire(id)
	if waiting>=5 and candidate!="": retire(candidate)
	elif waiting>=5: return
	serial+=1
	var id="arrival"+str(serial)
	var scores=[]
	for i in 5: scores.append(rng.randi_range(1,4))
	var focus=rng.randi_range(0,4)
	if focus==last: focus=(focus+rng.randi_range(1,4))%5
	last=focus
	scores[focus]=5
	profiles[id]=scores
	var title=NAMES[rng.randi_range(0,NAMES.size()-1)]
	for other in rolled.values():
		if other.title==title:
			title+=" "+str(serial)
			break
	rolled[id]={"title":title,"tint":COLORS[rng.randi_range(0,COLORS.size()-1)],"x":p.x,"z":p.z,"order":serial}
	register(id)
	g.village.create(id,p)
	remaining=rng.randf_range(90,150)
	g.notify("Nowa osoba • "+title+" • "+speciality(id)+"    /    M • żółty plus")
	g.save_game()

func draw(ui,id):
	ui.txt(280,221,"Specjalizacja • "+speciality(id),ui.GREEN,19)
	cards(ui,id,280,237,724)
