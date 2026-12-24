extends RefCounted
var g
var who=""
var quests={}
var note=""
const TASKS={
	"wood":["water",1,5,"Przyniesiesz wodę? Czeka mnie długa zmiana w lesie."],
	"field":["wood",3,7,"Potrzebuję desek na obrzeża grządek."],
	"pen":["cloth",2,6,"Przyda się tkanina do ocieplenia gniazd."],
	"mine":["bandage",2,8,"Kończą się bandaże w kopalni."],
	"forge":["scrap",3,9,"Zbieram złom na nowe narzędzia."],
	"smokehouse":["wood",4,9,"Dostarcz mi opał do wędzarni."],
	"depot":["food",2,12,"Potrzebuję prowiantu na trasę do Brzegu."],
	"cans":["scrap",2,6,"Przyda mi się blacha na puszki."],
	"doctor":["cloth",3,9,"Zbieram czystą tkaninę na opatrunki."],
	"shop":["can",1,10,"Szukam konserwy na zapas dla karawany."]
}

func open(id):
	who=id
	g.recruit.choosing=false
	g.survivors.panel=g.survivors.dead(id)
	g.survivors.confirm=false
	note=""
	g.modal=KEY_T
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var body=g.village.people[id].body
	if not g.survivors.dead(id) and body.position.distance_to(g.hero.position)>.05: body.look_at(g.hero.position)
	g.council.sync()

func close():
	g.modal=0
	g.council.hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.held=true

func choose(key):
	if g.survivors.panel and key==KEY_ESCAPE and not g.survivors.dead(who):
		g.survivors.panel=false
		note=""
		return
	if key in [KEY_ESCAPE,KEY_E]:
		close()
		return
	if g.dead or g.village.people[who].body.position.distance_to(g.hero.position)>3:
		close()
		return
	if g.survivors.panel:
		note=g.survivors.action(who,key)
		return
	if g.recruit.choosing:
		if key==KEY_Z: g.survivors.panel=true
		else: g.recruit.choose(who,key)
		return
	if key==KEY_7:
		g.life.help(who)
		return
	if key==KEY_5:
		g.survivors.panel=true
		g.survivors.confirm=false
		note=""
		return
	if g.recruit.visitor(who):
		g.recruit.choose(who,key)
		return
	if key==KEY_6 or (key==KEY_1 and who in g.recruit.EXTRA):
		g.recruit.choosing=true
		note=""
		return
	var t=TASKS.get(g.recruit.identities[who],["water",1,5,"Przyniesiesz wodę na patrol?"])
	if key==KEY_4 and who not in ["shop","doctor"]:
		if g.orders.assigned(who): g.orders.issue(who,0)
		g.village.follower="" if g.village.follower==who else who
		close()
		g.notify("Wracam na stanowisko." if g.village.follower=="" else "Idę za tobą. • E i 4, żeby mnie odesłać.")
		return
	if key==KEY_1:
		close()
		if who=="shop": g.command(KEY_K)
		elif who=="doctor": g.command(KEY_N)
		else: g.village.assign(who)
		return
	if key==KEY_2:
		match int(quests.get(who,0)):
			0:
				quests[who]=1
				note="Przyjęto. Wróć z towarem w plecaku."
			1:
				if g.inv.count(t[0])<t[1]:
					note="Brakuje %d szt. w plecaku."%(t[1]-g.inv.count(t[0]))
					return
				g.inv.bag[t[0]]-=t[1]
				g.economy.data.caps+=t[2]
				quests[who]=2
				note="Dzięki za dostawę!   +%d kapsli"%t[2]
		g.save_game()
	if key==KEY_3:
		var trade=who in ["doctor","shop"]
		close()
		if trade: g.command(KEY_M)
		else:
			g.atlas.set_pin((g.buildings[who] if g.buildings.has(who) else g.village.plots.get(who,g.base)).position)
			g.notify("Zaznaczono stanowisko na mapie • M")

func draw(ui):
	if g.survivors.panel:
		g.survivors.draw(ui,who,note)
		return
	if g.recruit.choosing or g.recruit.visitor(who):
		g.recruit.draw(ui,who)
		return
	var row=g.village.JOBS[who]
	var t=TASKS.get(g.recruit.identities[who],["water",1,5,"Przyniesiesz wodę na patrol?"])
	var state=int(quests.get(who,0))
	var trade=who in ["doctor","shop"]
	ui.draw_rect(Rect2(252,74,776,610),ui.BASE)
	ui.draw_rect(Rect2(252,74,776,5),Color(row[1]))
	ui.face(313,130,row[1])
	ui.txt(363,124,row[0]+"   /   "+row[2],ui.PAPER,24)
	ui.txt(363,151,g.village.people[who].state,ui.GREEN,16,294)
	g.recruit.arrivals.cards(ui,who,277,172,731)
	ui.txt(331,305,t[3] if state<2 else "Dzięki, mam już wszystko.",ui.PAPER,19)
	preload("res://icons.gd").paint(ui,t[0],Vector2(352,349),.87)
	ui.txt(390,356,"%s    %d / %d    •    %d kapsli"%[g.inv.ITEMS[t[0]][0],g.inv.count(t[0]),t[1],t[2]],ui.GOLD,18)
	var action="Wstrzymaj pracę" if g.village.enabled(who) else "Zacznij pracę"
	if who in g.recruit.EXTRA: action="Przydziel pracę"
	ui.btn(330,393,300,{"shop":"Handluj","doctor":"Leczenie"}.get(who,action),KEY_1,true)
	if state<2: ui.btn(644,393,300,"Przyjmij zlecenie" if state==0 else "Oddaj towar",KEY_2)
	else: ui.txt(663,421,"Zlecenie wykonane",ui.GREEN)
	ui.btn(330,446,300,"Mapa" if trade else "Zaznacz stanowisko",KEY_3)
	if trade: ui.btn(644,446,300,"Do zobaczenia",KEY_ESCAPE)
	else: ui.btn(644,446,300,"Wróć na stanowisko" if g.village.follower==who else "Chodź za mną",KEY_4)
	ui.btn(670,108,190,"Zdrowie i sprzęt",KEY_5,true)
	ui.btn(875,108,122,"Wyjdź",KEY_ESCAPE)
	if g.base and who not in g.recruit.EXTRA:
		ui.btn(644,501,300,"Zmień stanowisko",KEY_6)
	ui.txt(330,530,note,ui.GOLD,14,310)
	var a=g.community.account(who)
	ui.txt(330,595,"Portfel  %d kapsli      •      Nastrój  %d%%      •      Bliska osoba  %s"%[a.cash,a.mood,g.community.friend_name(who)],ui.GREEN,16)
	ui.txt(330,648,g.life.status(a),ui.GOLD,15,407)
	ui.btn(746,620,242,"7  Wesprzyj • 3 kapsle",KEY_7)

func tracker(ui):
	var quest_top=129 if g.atlas.marker!=null else 75
	var y=quest_top+65
	for id in g.survivors.data:
		var s=g.survivors.data[id]
		if s.bite<=0: continue
		ui.draw_rect(Rect2(946,y,310,30),Color("702d27ed"))
		ui.readout(Vector2(946,y+20),"%s • zakażenie %d s • E → 5"%[g.village.JOBS[id][0],ceili(s.bite)],310,Color.WHITE,15)
		y+=32
	for id in quests:
		if quests[id]!=1: continue
		var t=TASKS.get(g.recruit.identities[id],["water",1,5])
		var count=g.inv.count(t[0])
		ui.draw_rect(Rect2(946,quest_top,310,52),Color("112125df"))
		preload("res://icons.gd").paint(ui,t[0],Vector2(973,quest_top+26),.8)
		ui.readout(Vector2(997,quest_top+32),"%s • %s  %d/%d"%[g.village.JOBS[id][0],g.inv.ITEMS[t[0]][0],count,t[1]],248,Color("98e5bd" if count>=t[1] else "f4ddba"),15)
		break
