extends RefCounted
var g
var data={"accounts":{},"bonds":{},"news":[],"auto":true,"timer":50.0,"plan":{},"turn":0}
var page=0
var families=false
var preview
const PROJECTS=["well","lamp","chest"]
const A=preload("res://art.gd")

func uid(id):
	return g.recruit.identities[id]

func account(id):
	var key=uid(id)
	if not data.accounts.has(key):
		data.accounts[key]={"cash":0,"earned":0,"spent":0,"mood":55,"patrol":0.0}
	return data.accounts[key]

func pay(id,amount):
	var a=account(id)
	a.cash+=amount
	a.earned+=amount
	a.mood=mini(100,int(a.mood)+2)

# The trader pays for local services out of the existing market budget.
func service(id,amount):
	if g.economy.data.budget<amount or g.survivors.dead("shop"): return
	g.economy.data.budget-=amount
	pay(id,amount)

func report(text):
	data.news.push_front(text)
	if data.news.size()>6: data.news.pop_back()

func bond(a,b):
	return int(data.bonds.get(uid(a),{}).get(uid(b),0))

func befriend(a,b):
	for pair in [[a,b],[b,a]]:
		var key=uid(pair[0])
		if not data.bonds.has(key): data.bonds[key]={}
		data.bonds[key][uid(pair[1])]=mini(10,bond(pair[0],pair[1])+1)
		var wallet=account(pair[0])
		wallet.mood=mini(100,int(wallet.mood)+6)

func title(id):
	return g.village.JOBS[id][0]

func members():
	var result=[]
	for id in g.village.people:
		if not g.recruit.visitor(id) and not g.survivors.dead(id): result.append(id)
	return result

func friend_name(id):
	var best=0
	var who="—"
	for other in members():
		var score=bond(id,other)
		if score>best:
			who=title(other)
			best=score
	return who+("  %d/10"%best if best else "")

func busy(id):
	return g.orders.assigned(id) or (not data.plan.is_empty() and id in data.plan.team)

func eligible(id):
	if not g.village.people.has(id) or g.survivors.dead(id) or g.recruit.visitor(id): return false
	if g.orders.assigned(id) or g.village.follower==id or g.survivors.state(id).bite>0: return false
	if id=="wood" and g.cargo: return false
	if id=="depot" and g.settlement.data.eta>0: return false
	return busy(id) or not g.village.people[id].box.visible

func has_building(kind):
	var count=0
	for obj in g.builder.home.units:
		if g.builder.home.of(obj)==kind: count+=1
	return count>=(2 if kind=="lamp" else 1)

func building_name(kind):
	return "Dom rodzinny" if kind=="house" else g.builder.LIST[kind][0]

func valid(kind,pos):
	if kind=="house":
		for actor in [g.hero]+g.enemies:
			if actor.position.distance_to(pos)<2.5: return false
		for n in g.village.people.values():
			if n.body.position.distance_to(pos)<2.05: return false
		for side in [-1,1]:
			if g.district.blocked(pos+Vector3.BACK*2*side): return false
		kind="floor"
	if g.builder.space_problem(kind,pos,0.0)!="" or g.district.blocked(pos): return false
	for body in [g.hero]+g.enemies:
		if pos.distance_to(body.position)<1.55: return false
	for n in g.village.people.values():
		if pos.distance_to(n.body.position)<1.05: return false
	for p in g.roadside.nodes:
		if p.position.distance_to(pos)<1.4: return false
	if absf(pos.z+6)<2.1: return false
	for side in [-1,1]:
		var goal=pos+Vector3.RIGHT*1.35*side
		if g.district.blocked(goal) or maxf(absf(goal.x),absf(goal.z))>49.9: return false
	return true

func site(kind):
	for radius in ([9,11,13,7] if kind=="house" else [5,7,9]):
		for i in 20:
			var p=g.base.position+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/20)*radius
			if valid(kind,p): return p
	return null

func price(kind):
	if kind=="house": return 8
	return int(g.builder.LIST[kind][1])*2

func start():
	var pool=[]
	for id in members():
		if eligible(id) and (id not in ["doctor","shop"] or int(data.turn)%4==3): pool.append(id)
	if pool.is_empty(): return
	var first=pool[int(data.turn)%pool.size()]
	for household in g.life.data.families:
		if household.home or not data.auto: continue
		var pair=g.life.adults(household)
		if pair.size()==2 and pair[0] in pool and pair[1] in pool and account(pair[0]).cash+account(pair[1]).cash>=price("house"):
			first=pair[0]
			break
	data.turn+=1
	pool.erase(first)
	if pool.is_empty() and eligible("doctor"): pool.append("doctor")
	if pool.is_empty() and eligible("shop"): pool.append("shop")
	if pool.is_empty(): return
	var second=pool[0]
	for id in pool:
		var score=bond(first,id)+(5 if not g.life.family(id) else 0)
		if score>bond(first,second)+(5 if not g.life.family(second) else 0): second=id
	var fam=g.life.family(first)
	if fam:
		for mate in g.life.adults(fam):
			if mate in pool: second=mate
	var team=[first,second]
	for id in members():
		var wallet=account(id)
		wallet.mood=maxi(0,int(wallet.mood)-3)
	var cash=account(first).cash+account(second).cash
	var kind=""
	var p=g.base.to_global(Vector3(0,0,3.8))
	if data.auto and not g.survivors.dead("shop"):
		var projects=PROJECTS.duplicate()
		if fam and not fam.home and uid(second) in fam.parents: projects.push_front("house")
		for item in projects:
			if has_building(item) or cash<price(item): continue
			var target=site(item)
			if target!=null:
				kind=item
				p=target
				break
	if kind=="" and (g.district.blocked(p) or maxf(absf(p.x),absf(p.z))>48): p=g.base.position
	data.plan={"team":team,"kind":kind,"x":p.x,"z":p.z,"phase":0,"work":0.0,"age":0.0}

func clear_plan():
	if is_instance_valid(preview): preview.queue_free()
	preview=null
	data.plan={}
	data.timer=50.0

func spend(id,amount):
	var a=account(id)
	a.cash-=amount
	a.spent+=amount
	g.economy.data.budget=mini(100,int(g.economy.data.budget)+amount)

func finish(pos):
	var plan=data.plan
	var a=plan.team[0]
	var b=plan.team[1]
	var kind=plan.kind
	var text=title(a)+" i "+title(b)
	if kind!="":
		var cost=price(kind)
		if not valid(kind,pos) or has_building(kind) or g.survivors.dead("shop") or account(a).cash+account(b).cash<cost:
			clear_plan()
			return
		var share=clampi(cost/2,maxi(0,cost-int(account(b).cash)),int(account(a).cash))
		spend(a,share)
		spend(b,cost-share)
		service("shop",1)
		if kind=="house": g.life.build(g.life.family(a),pos)
		else: g.builder.home.add(kind,pos,0.0)
		if kind=="well": g.builder.home.rebuild()
		for id in plan.team: g.recruit.arrivals.gain(id,3,18)
		text+=" • ukończono: "+building_name(kind)+" • "+str(cost)+" kapsli"
		g.notify(text)
	else:
		text+=" • rozmowa przy obozie"
		var rich=a if account(a).cash>account(b).cash else b
		var poor=b if rich==a else a
		if bond(a,b)>0 and account(rich).cash>=4 and account(poor).cash<2:
			account(rich).cash-=1
			account(poor).cash+=1
			text=title(rich)+" pomaga • "+title(poor)+" dostaje 1 kapsel"
	befriend(a,b)
	report(text)
	g.life.meeting(a,b)
	personal(a)
	personal(b)
	clear_plan()
	g.save_game()

func tick(dt):
	if not g.base or g.watch.alert: return
	if data.plan.is_empty():
		data.timer-=dt
		if data.timer<=0:
			data.timer=5.0
			start()
		return
	var plan=data.plan
	var v=g.village
	for id in plan.team:
		if not v.people.has(id) and (g.buildings.has(id) or v.plots.has(id)): return
		if not eligible(id):
			clear_plan()
			return
		if g.watch.guards.has(id): return
	plan.age+=dt
	if plan.age>40:
		clear_plan()
		return
	var p=Vector3(plan.x,0,plan.z)
	var building=plan.kind!=""
	var meeting=plan.phase==0
	var center=g.base.to_global(Vector3(0,0,2.9)) if building and meeting else p
	if maxf(absf(center.x),absf(center.z))>48 or g.district.blocked(center): center=g.base.position
	if building and not meeting and not is_instance_valid(preview):
		preview=A.joint(g,p,"Construction")
		for dx in [-.64,.64]:
			A.block(preview,Vector3(dx,.43,0),Vector3(.1,.86,.1),"edba51")
		for i in 4:
			A.block(preview,Vector3(0,.1+.17*i,0),Vector3(1.34,.14,.35),"a57747")
	var together=true
	for i in 2:
		var id=plan.team[i]
		var goal=center+Vector3.RIGHT*(1 if i else -1)*((2.35 if plan.kind=="house" else 1.35) if not meeting else .73)
		var n=v.people[id]
		var close=n.body.position.distance_to(goal)<.18
		var label="Rozmowa • "+title(plan.team[1-i]) if close else "Idę na spotkanie"
		if not meeting: label=("Buduję • " if close else "Niosę materiały • ")+building_name(plan.kind)
		if not v.move(id,goal,dt,label,close and not meeting,not close and not meeting,center): together=false
		if close and not meeting: n.tool.show()
	if not together: return
	plan.work+=dt
	if meeting and plan.work>=3 and building:
		plan.phase=1
		plan.work=0
	elif plan.work>=(4 if meeting else 8.0/(1+bond(plan.team[0],plan.team[1])*.05)):
		finish(p)

func personal(id):
	var a=account(id)
	if g.survivors.dead("shop") or id=="shop": return
	var health=g.survivors.state(id)
	if a.cash>=10 and a.mood<55:
		spend(id,4)
		a.mood=mini(100,int(a.mood)+20)
		report(title(id)+" kupuje posiłek na targu • 4 kapsle")
	elif a.cash>=18 and not health.boots:
		spend(id,12)
		health.boots=true
		g.survivors.equip_model(id)
		report(title(id)+" kupuje buty • 12 kapsli")
	elif a.cash>=26 and not health.vest:
		spend(id,20)
		health.vest=true
		g.survivors.equip_model(id)
		report(title(id)+" kupuje kamizelkę • 20 kapsli")

func mourn(id):
	for other in members():
		if bond(id,other)>0:
			var a=account(other)
			a.mood=maxi(0,int(a.mood)-20)
			report(title(other)+" opłakuje śmierć • "+title(id))

func command(key):
	if g.orders.opened:
		g.orders.input(key)
		return
	if key==KEY_3:
		g.orders.opened=true
		return
	if key in [KEY_ESCAPE,KEY_S]:
		g.modal=KEY_Y
	elif key==KEY_2:
		families=not families
	elif key==KEY_1:
		data.auto=not data.auto
		if not data.auto and not data.plan.is_empty() and data.plan.kind!="": clear_plan()
		g.save_game()
	elif key in [KEY_LEFT,KEY_RIGHT]:
		page=clampi(page+(1 if key==KEY_RIGHT else -1),0,maxi(0,ceili(members().size()/8.0)-1))

func draw(ui):
	if g.orders.opened:
		g.orders.draw(ui)
		return
	var ids=members()
	page=mini(page,maxi(0,ceili(ids.size()/8.0)-1))
	ui.draw_rect(Rect2(54,44,1172,632),ui.BASE)
	ui.txt(90,98,"Życie osady",ui.PAPER,27)
	ui.btn(543,68,166,"Rozkazy",KEY_3)
	ui.btn(720,68,295,"Budowa NPC • "+("włączona" if data.auto else "wyłączona"),KEY_1,data.auto)
	ui.btn(1030,68,155,"Obóz",KEY_ESCAPE)
	ui.btn(293,68,238,"Finanse" if families else "Rodziny i relacje",KEY_2)
	if families: ui.txt(104,140,"MIESZKANIEC                 DOM I RODZINA                             NASTAWIENIE DO GRACZA",ui.SUB,13)
	else:
		for col in [[104,"MIESZKANIEC"],[245,"PORTFEL"],[332,"ZAROBKI"],[417,"ZAKUPY"],[499,"NASTRÓJ"],[597,"BLISKA OSOBA"]]: ui.txt(col[0],140,col[1],ui.SUB,13)
	for i in 8:
		if i+page*8>=ids.size(): break
		var id=ids[i+page*8]
		var y=156+i*49
		var a=account(id)
		ui.draw_rect(Rect2(88,y,675,44),ui.TILE)
		ui.draw_rect(Rect2(88,y,4,44),Color(g.village.JOBS[id][1]))
		ui.txt(104,y+28,title(id),ui.PAPER,16,130)
		if families:
			var f=g.life.family(id)
			var line="Bez rodziny"
			var shop=""
			if f:
				line="Dom" if f.home else "Planuje dom"
				for mate in g.life.adults(f):
					if mate!=id: line+=" • "+title(mate)
				if f.child: line+=" + "+f.child
				if f.store: shop="%s • zapas %d • sprzedano %d"%[g.life.GOODS[f.store][0],f.stock,f.sales]
			ui.txt(240,y+18,line,ui.PAPER,14,219)
			ui.txt(240,y+36,shop,ui.SUB,12,219)
			ui.txt(465,y+18,g.life.status(a),ui.GOLD,13,290)
			ui.txt(465,y+36,"Nastrój %d%%"%a.mood,ui.SUB,13)
			continue
		ui.txt(245,y+28,str(int(a.cash)),ui.GOLD,16)
		ui.txt(332,y+28,str(int(a.earned)),ui.PAPER,16)
		ui.txt(417,y+28,str(int(a.spent)),ui.SUB,16)
		ui.txt(499,y+28,"%d%%"%a.mood,ui.GREEN if a.mood>=50 else ui.GOLD,15)
		ui.txt(597,y+28,friend_name(id),ui.PAPER,15,155)
	ui.txt(798,141,"WSPÓLNE PLANY",ui.GREEN,15)
	var project=data.plan
	if project.is_empty():
		ui.txt(798,185,"Spotkanie za %d s"%ceili(data.timer),ui.PAPER,20)
	else:
		ui.txt(798,181,title(project.team[0])+" i "+title(project.team[1]),ui.PAPER,19)
		ui.txt(798,213,"Rozmowa" if project.kind=="" else "%s • %d kapsli"%[building_name(project.kind),price(project.kind)],ui.GOLD,17)
		ui.txt(798,241,"Alarm • przerwa" if g.watch.alert else ("Spotkanie" if project.phase==0 else "Budowa w toku"),ui.SUB)
	ui.txt(798,288,"OSTATNIE WYDARZENIA",ui.GREEN,15)
	for i in data.news.size():
		ui.txt(798,322+i*37,data.news[i],ui.PAPER,14,396)
	if ids.size()>8:
		ui.btn(90,556,180,"Wstecz",KEY_LEFT)
		ui.txt(290,584,"%d / %d"%[page+1,ceili(ids.size()/8.0)],ui.PAPER)
		ui.btn(376,556,180,"Dalej",KEY_RIGHT)
	ui.txt(90,642,"Kwoty w kapslach. Mieszkańcy płacą za budowę z własnych portfeli. Zakupy nie obejmują darowizn.",ui.SUB,15)
