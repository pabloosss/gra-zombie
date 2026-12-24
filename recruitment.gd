extends RefCounted
var g
var joined={}
var identities={}
var choosing=false
var homes={}
var arrivals=preload("res://arrivals.gd").new()
var page=0
var EXTRA=["scout0","scout1","scout2"]
const ROLES=["wood","field","pen","smokehouse","mine","forge","depot","cans","shop","doctor"]
const KEYS=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0]
const NEW=[["Kaja","d39858"],["Witek","4da88a"],["Borys","778fc9"]]

func init(world):
	g=world
	arrivals.init(self)
	for i in 3:
		g.village.JOBS[EXTRA[i]]=[NEW[i][0],NEW[i][1],"Patrol"]
	for id in g.village.JOBS: identities[id]=id

func visitor(id):
	return id in EXTRA and not joined.has(id)

func setup():
	var v=g.village
	for id in ["shop","doctor"]: homes[id]=v.people[id].home
	for i in EXTRA.size():
		var id=EXTRA[i]
		if i>=3:
			var pos=homes[id] if visitor(id) or not g.base else g.base.position+Vector3(i%3-1,0,2)
			v.create(id,pos)
			continue
		var p=g.frontier.sites.get(str(i),g.frontier.START[i])+Vector3(2,0,3.3)
		p=p.clamp(Vector3(-23,0,-23),Vector3(23,0,23))
		if g.district.blocked(p):
			for dx in [-2,0,1,-1]:
				var alternate=Vector3(p.x-2+dx,0,p.z)
				if not g.district.blocked(alternate):
					p=alternate
					break
		homes[id]=p
		if not visitor(id) and g.base: p=g.base.position+Vector3(i-1,0,2)
		v.create(id,p)
		v.people[id].state="Szukam osady" if visitor(id) else "Patrol"

func snapshot():
	return {"arrivals":arrivals.snapshot(),"joined":joined,"ids":identities}

func restore(saved):
	arrivals.restore(saved.get("arrivals",{}))
	joined=saved.get("joined",{})
	identities.merge(saved.get("ids",{}),true)
	var v=g.village
	for id in ["shop","doctor"]: homes[id]=v.people[id].home
	var original=v.JOBS.duplicate(true)
	for id in identities:
		var person=original[identities[id]]
		v.JOBS[id][0]=person[0]
		v.JOBS[id][1]=person[1]
	for id in v.people.keys():
		if identities[id]!=id: remake(id,v.people[id].body.position)

func remake(id,pos):
	var v=g.village
	v.people[id].body.hide()
	v.people[id].body.queue_free()
	var body=v.create(id,pos)
	if id=="wood": g.worker=body
	if homes.has(id): v.people[id].home=homes[id]

func tick(dt):
	arrivals.tick(dt)
	var v=g.village
	for i in EXTRA.size():
		var id=EXTRA[i]
		if g.community.busy(id) or not v.people.has(id) or g.survivors.dead(id) or g.watch.guards.has(id) or v.follower==id: continue
		var n=v.people[id]
		if visitor(id):
			var close=n.body.position.distance_to(g.hero.position)<2.6
			var goal=n.body.position if close else homes[id]+Vector3.RIGHT*sin(v.time*.68+i)*.76
			v.move(id,goal,dt,"Szukam osady",false,false,g.hero.position if close else homes[id]+Vector3.BACK*2)
		elif g.base:
			var a=i*2.39996+floorf(v.time/6)*PI*.5
			var goal=g.base.position+Vector3(cos(a),0,sin(a))*(4.0+(i%4)*.68)
			if g.district.blocked(goal): goal=g.base.position
			var before=n.body.position
			v.move(id,goal,dt,"Patrol",false,false,g.base.position)
			var wallet=g.community.account(id)
			wallet.patrol+=n.body.position.distance_to(before)
			if wallet.patrol>=35:
				wallet.patrol-=35
				g.community.service(id,1)

func invite(id):
	if not visitor(id) or g.survivors.dead(id): return
	if not g.base:
		g.talk.note="Najpierw postaw obóz • B • 6 drewna."
		return
	joined[id]=true
	choosing=true
	g.talk.note="Dołączam! Wybierz zajęcie lub zamknij okno, a ruszę na patrol."
	g.save_game()

func switch_job(id,target):
	var v=g.village
	if not g.base or not v.people.has(target) or visitor(target) or visitor(id) or g.survivors.dead(id): return
	if id==target:
		g.talk.note="To już moje stanowisko."
		return
	if g.survivors.dead(target) and id not in EXTRA:
		g.talk.note="Na wolne stanowisko przydziel kogoś z patrolu."
		return
	if g.settlement.data.eta>0 and "depot" in [id,target]:
		g.talk.note="Poczekaj na zakończenie dostawy."
		return
	if g.cargo and "wood" in [id,target]:
		g.talk.note="Najpierw pozwól drwalowi dostarczyć drewno."
		return
	if g.community.busy(id) or g.community.busy(target): g.community.clear_plan()
	var a=v.people[id].body.position
	var b=v.people[target].body.position
	var vacant=g.survivors.dead(target)
	if v.follower in [id,target]: v.follower=""
	for key in [id,target]: g.watch.guards.erase(key)
	var tasks=g.talk.quests
	var old_task=tasks.get(id,0)
	tasks[id]=tasks.get(target,0)
	tasks[target]=old_task
	for table in [identities,g.survivors.data]:
		var tmp=table[id]
		table[id]=table[target]
		table[target]=tmp
	for i in 2:
		var tmp=v.JOBS[id][i]
		v.JOBS[id][i]=v.JOBS[target][i]
		v.JOBS[target][i]=tmp
	remake(id,b)
	remake(target,a)
	if "wood" in [id,target]:
		v.tree_id=-1
		g.harvest=0
	if target in ROLES.slice(0,8) and not v.enabled(target):
		match target:
			"wood": g.job=true
			"field": g.economy.data.farmer=true
			"pen": g.economy.data.keeper=true
			"smokehouse": g.economy.data.auto=true
			"mine": g.settlement.data.miner=true
			"forge": g.settlement.data.smith=true
			"depot": g.settlement.data.contract=true
			"cans": g.settlement.data.packer=true
	g.talk.close()
	g.notify(v.JOBS[target][0]+" • "+v.JOBS[target][2]+("" if vacant else "    /    "+v.JOBS[id][0]+" • "+v.JOBS[id][2]))
	g.save_game()

func patrol_slot():
	for id in EXTRA:
		if not visitor(id) and not g.survivors.dead(id): return id
	return ""

func choose(id,key):
	if visitor(id):
		if key==KEY_1: invite(id)
		return
	if key==KEY_P:
		if id in EXTRA:
			if g.village.follower==id: g.village.follower=""
			g.talk.close()
		elif patrol_slot()!="": switch_job(id,patrol_slot())
		else: g.talk.note="Brakuje osoby na zmianę. Zrekrutuj ocalałego."
	elif key in KEYS: switch_job(id,ROLES[KEYS.find(key)])

func draw(ui,id):
	var v=g.village
	var row=v.JOBS[id]
	ui.draw_rect(Rect2(237,42,806,634),ui.BASE)
	ui.face(298,101,row[1])
	ui.txt(351,108,row[0]+"   /   "+("Ocalały" if visitor(id) else "Przydział pracy"),ui.PAPER,24)
	ui.btn(870,81,140,"Zamknij",KEY_ESCAPE)
	if visitor(id):
		arrivals.draw(ui,id)
		ui.txt(280,451,"Rolnictwo • pole i kurnik     /     Rzemiosło • wędzarnia, kopalnia, huta i konserwy",ui.SUB,16)
		ui.txt(280,487,"Sprawność zwiększa prędkość ruchu. Walka skraca czas między atakami.",ui.SUB,16)
		ui.btn(280,360,338,"Zaproś do osady",KEY_1,true)
		ui.btn(641,360,338,"Zdrowie i sprzęt",KEY_5)
	else:
		arrivals.cards(ui,id,278,149,728)
		for i in ROLES.size():
			var key=ROLES[i]
			var x=278+(i%2)*368
			var y=270+floori(i/2.0)*51
			var name=v.JOBS[key][2]
			if not v.people.has(key): ui.txt(x+15,y+27,name+"   /   brak budynku",ui.SUB)
			else:
				var vacant=g.survivors.dead(key)
				ui.btn(x,y,354,name+"   /   "+("wolne" if vacant else v.JOBS[key][0]),KEYS[i],vacant)
		ui.btn(278,539,354,"Patrol obozu",KEY_P)
		if g.modal!=KEY_R: ui.btn(646,539,354,"Zdrowie i sprzęt",KEY_Z)
	ui.txt(280,629,g.talk.note if g.talk.note!="" or visitor(id) else "Zajęte stanowisko oznacza zamianę obowiązków.",ui.GOLD,16)

var selected=""
const ROSTER_KEYS=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_A,KEY_B,KEY_C]

func roster_ids():
	var result=ROLES.duplicate()
	for id in EXTRA:
		if id in ["scout0","scout1","scout2"] or (not visitor(id) and not g.survivors.dead(id)): result.append(id)
	return result

func roster_input(key):
	if key==KEY_ESCAPE:
		if selected!="": selected=""
		else: g.modal=KEY_Y
		return
	if selected!="":
		choose(selected,key)
		return
	var ids=roster_ids()
	if key in [KEY_LEFT,KEY_RIGHT]:
		page=clampi(page+(1 if key==KEY_RIGHT else -1),0,floori((ids.size()-1)/13.0))
		return
	if key not in ROSTER_KEYS: return
	var index=page*13+ROSTER_KEYS.find(key)
	if index>=ids.size(): return
	var id=ids[index]
	if g.village.people.has(id) and not visitor(id) and not g.survivors.dead(id):
		selected=id
		g.talk.note=""

func roster(ui):
	if selected!="":
		draw(ui,selected)
		return
	ui.draw_rect(Rect2(130,70,1020,580),ui.BASE)
	ui.txt(170,127,"Mieszkańcy osady",ui.PAPER,26)
	ui.btn(910,98,195,"Wróć do obozu",KEY_ESCAPE)
	ui.txt(170,174,"Wybierz osobę, aby zmienić jej pracę. Wolne stanowiska możesz obsadzić z patrolu.",ui.SUB,17)
	var ids=roster_ids()
	var pages=ceili(ids.size()/13.0)
	page=mini(page,pages-1)
	if pages>1:
		ui.btn(501,96,164,"Wstecz",KEY_LEFT)
		ui.txt(679,124,"%d / %d"%[page+1,pages],ui.GOLD)
		ui.btn(749,96,144,"Dalej",KEY_RIGHT)
	for i in mini(13,ids.size()-page*13):
		var id=ids[page*13+i]
		var row=g.village.JOBS[id]
		var x=170+(i%2)*480
		var y=200+floori(i/2.0)*57
		if visitor(id): continue
		if not g.village.people.has(id) or g.survivors.dead(id):
			ui.txt(x+14,y+28,row[2]+"   /   "+("brak budynku" if not g.village.people.has(id) else "wolne"),ui.SUB)
			continue
		var s=g.survivors.state(id)
		var hp="%d HP"%s.hp if s.bite<=0 else "Zakażenie %d s"%ceili(s.bite)
		var area=Rect2(x,y,453,51)
		var skill=arrivals.focus(id)
		var tint=Color(arrivals.COLORS_XP[skill])
		ui.draw_rect(area,Color("355052") if area.has_point(ui.get_local_mouse_position()) else ui.TILE)
		ui.draw_rect(Rect2(x,y,4,51),tint)
		ui.txt(x+13,y+30,OS.get_keycode_string(ROSTER_KEYS[i]),ui.GOLD,16)
		ui.txt(x+40,y+21,row[0],ui.PAPER,16,100)
		ui.txt(x+40,y+41,hp,ui.SUB if s.bite<=0 else Color("ff8866"),13,112)
		ui.txt(x+156,y+21,row[2],ui.PAPER,15,116)
		ui.txt(x+156,y+41,arrivals.speciality(id),ui.SUB,13,116)
		ui.txt(x+283,y+21,"%s   %d"%[arrivals.SKILLS[skill],arrivals.stats(id)[skill]],tint,14)
		ui.draw_rect(Rect2(x+283,y+33,151,5),ui.BASE)
		ui.draw_rect(Rect2(x+283,y+33,151*arrivals.fraction(id,skill),5),tint)
		ui.hits.append([area,ROSTER_KEYS[i]])
	ui.txt(170,619,"Żółty plus na mapie oznacza ocalałego. Zaproś go osobiście klawiszem E.",ui.GOLD,16)
