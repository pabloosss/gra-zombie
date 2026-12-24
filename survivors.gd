extends RefCounted
const A=preload("res://art.gd")
var g
var data={}
var panel=false
var confirm=false

func state(id):
	if not data.has(id):
		data[id]={"hp":100,"bite":0.0,"lost":false,"gun":false,"ammo":0,"blade":false,"vest":false,"boots":false}
	return data[id]

func left(id):
	return data.has(id) and data[id].get("left",false)

func dead(id):
	return left(id) or (data.has(id) and data[id].hp<=0)

func equip_model(id):
	var n=g.village.people[id]
	var s=state(id)
	var b=n.body
	if left(id):
		b.hide()
		n.state="Poza osadą"
		return
	if not n.has("pistol"):
		n.pistol=A.pistol(b.get_node("Right"))
		n.pistol.position=Vector3(0,-.58,-.16)
		n.pistol.rotation.x=-1.42
		n.edge=A.hatchet(b.get_node("Right"))
		n.edge.position=n.pistol.position
		n.edge.rotation.x=-1.24
		n.pistol.hide()
		n.edge.hide()
		for leg in ["LegL","LegR"]:
			A.block(b.get_node(leg),Vector3(0,-.71,-.045),Vector3(.255,.285,.4),"95582c").name="Shoe"
	g.arsenal.style(n.pistol,int(s.get("model",0)))
	b.get_node("Vest").visible=s.vest
	b.get_node("Left").visible=not s.lost
	for leg in ["LegL","LegR"]: b.get_node(leg+"/Shoe").visible=s.boots
	if s.has("grave"):
		b.position=Vector3(s.grave[0],0,s.grave[1])
		b.rotation=Vector3(PI*.48,0,0)
		b.position.y=.2
		n.label.position=Vector3(0,.8,-.52)
		n.state="Nie żyje"
		n.label.text=g.village.JOBS[id][0]+" • Nie żyje"
		n.label.modulate=Color("c0bdb4")
		n.tool.hide()
		n.box.hide()
		n.pistol.hide()
		n.edge.hide()

func stop(id):
	if g.village.follower==id: g.village.follower=""
	g.watch.guards.erase(id)
	g.talk.quests.erase(id)
	var e=g.economy.data
	var d=g.settlement.data
	match id:
		"wood":
			g.job=false
			g.cargo=false
		"field": e.farmer=false
		"pen": e.keeper=false
		"smokehouse": e.auto=false
		"mine": d.miner=false
		"forge": d.smith=false
		"cans": d.packer=false
		"depot":
			d.contract=false
			d.eta=0
			d.order=""

func die(id):
	var s=state(id)
	if s.has("grave"): return
	var p=g.village.people[id].body.position
	s.hp=0
	g.community.mourn(id)
	var family=g.life.family(id)
	if family and family.home: g.life.display(family)
	s.bite=0
	s.grave=[p.x,p.z]
	stop(id)
	equip_model(id)
	g.notify(g.village.JOBS[id][0]+" • Nie żyje. Sprzęt znajdziesz przy ciele.")
	g.save_game()

func tick(dt):
	var v=g.village
	for id in v.people:
		if dead(id): continue
		var n=v.people[id]
		var s=state(id)
		n.pistol.hide()
		n.edge.hide()
		if s.bite>0:
			s.bite=maxf(0,s.bite-dt)
			if s.bite<=0: die(id)
	if g.safe>0 or g.net.is_guest(): return
	for z in g.enemies:
		var victim=""
		var reach=minf(1.38,z.position.distance_to(g.hero.position))
		if z.get_meta("stun",0.0)<=0:
			for id in v.people:
				if dead(id): continue
				var p=v.people[id].body.position
				var distance=z.position.distance_to(p)
				if distance<reach and g.clear_path(z.position,p) and not g.encounters.between(z.position,p):
					reach=distance
					victim=id
		var time=z.get_meta("maul",0.0) if z.get_meta("prey","")==victim else 0.0
		z.set_meta("prey",victim)
		time=time+dt if victim!="" else 0.0
		z.set_meta("maul",time)
		if time<.63: continue
		z.set_meta("maul",0.0)
		z.set_meta("stun",.52)
		var s=state(victim)
		s.hp-=12 if s.vest else 32
		if s.hp<=0 or s.lost: die(victim)
		elif s.bite<=0:
			s.bite=45.0
			g.notify(v.JOBS[victim][0]+" • Ugryzienie! E → 5 • Pomoc")
			g.save_game()
		else: g.save_game()

func labels():
	for id in g.village.people:
		if dead(id): continue
		var s=state(id)
		var n=g.village.people[id]
		var info=g.life.speech(id,n.state)
		if s.bite>0: info="UGRYZIENIE • %d s"%ceili(s.bite)
		n.label.modulate=Color("ff8564" if s.bite>0 else "fff1cb")
		n.label.text="%s • %d HP   /   %s"%[g.village.JOBS[id][0],s.hp,info]

func action(id,key):
	var s=state(id)
	var inv=g.inv
	var corpse=dead(id)
	if key!=KEY_3: confirm=false
	if key in [KEY_1,KEY_2]:
		if corpse or s.hp>=100: return "Nie ma ran do opatrzenia."
		var item="bandage" if key==KEY_1 else "kit"
		if inv.count(item)<1: return "Brak w plecaku • "+inv.ITEMS[item][0]
		inv.bag[item]-=1
		s.hp=mini(100,int(s.hp)+(25 if key==KEY_1 else 70))
	elif key==KEY_3:
		if s.bite<=0: return "Brak zakażenia."
		if not inv.count("saw") or not inv.count("kit"): return "Potrzebujesz piły i apteczki."
		if not confirm:
			confirm=true
			return "Utrata ręki jest trwała. Wciśnij 3 ponownie, żeby potwierdzić."
		inv.bag.kit-=1
		s.bite=0
		s.lost=true
		s.hp=maxi(1,int(s.hp)-10)
		confirm=false
	elif key==KEY_4:
		if s.gun:
			if g.sidearm: return "Masz już pistolet. Najpierw przekaż go komuś innemu."
			if g.arsenal.data.spare.has(str(int(s.get("model",0)))): return "Masz już ten model w plecaku."
			g.arsenal.acquire(int(s.get("model",0)))
			g.reserve+=int(s.ammo)
			s.ammo=0
			s.gun=false
		else:
			if corpse or not g.sidearm: return "Brak pistoletu do przekazania."
			s.model=g.arsenal.index()
			s.gun=true
			s.ammo=g.magazine
			g.magazine=0
			g.firing=false
			g.sidearm=false
	elif key==KEY_5:
		if corpse or not s.gun or g.reserve<=0: return "Potrzebny pistolet u NPC i zapas nabojów u gracza."
		var amount=mini(8,g.reserve)
		g.reserve-=amount
		s.ammo+=amount
	elif key in [KEY_6,KEY_7,KEY_8]:
		var item={KEY_6:"vest",KEY_7:"boots",KEY_8:"blade"}[key]
		if s[item]:
			if not inv.receive({item:1}): return "Zwolnij miejsce w plecaku."
		else:
			if corpse or inv.count(item)<1: return "Brak w plecaku. Zdejmij sprzęt, jeśli go nosisz."
			inv.bag[item]-=1
		s[item]=not s[item]
	else: return ""
	equip_model(id)
	g.save_game()
	return "Opatrzono rany. Zakażenie nadal postępuje!" if s.bite>0 else "Gotowe."

func draw(ui,id,note):
	var s=state(id)
	var corpse=dead(id)
	ui.draw_rect(Rect2(264,93,752,538),ui.BASE)
	ui.txt(302,150,g.village.JOBS[id][0]+"    /    "+("Nie żyje" if corpse else "%d HP"%s.hp),ui.PAPER,25)
	ui.btn(828,118,154,"Powrót",KEY_ESCAPE)
	ui.txt(302,190,"Ugryzienie • %d s • opatrunek nie usuwa zakażenia"%ceili(s.bite) if s.bite>0 else ("Odzyskaj rzeczy" if corpse else ("Po amputacji • wolniejszy atak" if s.lost else "Bez zakażenia")),ui.GOLD,17)
	if not corpse:
		ui.btn(302,215,330,"Bandaż +25 HP   ×%d"%g.inv.count("bandage"),KEY_1)
		ui.btn(648,215,330,"Apteczka +70 HP   ×%d"%g.inv.count("kit"),KEY_2)
		if s.bite>0: ui.btn(302,268,676,"Potwierdź amputację" if confirm else "Amputuj rękę • piła i 1 apteczka • −10 HP",KEY_3,true)
	ui.txt(302,344,"UZBROJENIE     /     Zapas gracza %d szt.     •     NPC %d szt."%[g.reserve,s.ammo],ui.GREEN,16)
	if s.gun or not corpse: ui.btn(302,366,330,"Odbierz pistolet i naboje" if s.gun else "Przekaż pistolet z magazynkiem",KEY_4,s.gun)
	if not corpse: ui.btn(648,366,330,"Daj do 8 nabojów",KEY_5)
	for i in 3:
		var item=["vest","boots","blade"][i]
		if corpse and not s[item]: continue
		ui.btn(302+i*227,426,222,("Odbierz " if s[item] else "Daj ")+["kamizelkę","buty","ostrze"][i],KEY_6+i,s[item])
	ui.txt(302,508,"Kamizelka zmniejsza rany. Buty przyspieszają ruch. Ostrze zadaje 2 obrażenia.",ui.SUB,15)
	ui.txt(302,551,note,ui.GOLD,16)
	ui.txt(302,594,"E   Zamknij",ui.SUB,15)
