extends RefCounted
var g
var opened=false
var page=0
var row=0
var note=""
const MODES=["Praca","Warta","Patrol","Odpoczynek"]
const RULES=["Broń osady","Samoobrona","Oszczędzaj naboje"]

func assigned(id):
	return g.survivors.data.get(id,{}).get("order",0)!=0

func issue(id,mode):
	var s=g.survivors.state(id)
	if mode in [1,2]:
		var pin=g.atlas.marker
		if pin==null: return "Otwórz M i zaznacz cel lewym przyciskiem."
		if g.district.blocked(pin) or g.district.grid.is_point_solid(g.district.cell(pin)): return "Wybierz wolne miejsce."
		var point=g.district.cell(pin)
		if g.district.grid.get_id_path(g.district.cell(g.village.people[id].body.position),point).is_empty(): return "Brak drogi do celu."
		s.destination=[pin.x,pin.z]
		s.returning=false
	if g.village.follower==id: g.village.follower=""
	if id in g.community.data.plan.get("team",[]): g.community.clear_plan()
	s.order=mode
	s.rest=0.0
	return "Rozkaz przyjęty • "+MODES[mode]

func tick(dt):
	if not g.base: return
	for id in g.village.people:
		if not assigned(id) or g.survivors.dead(id) or g.watch.guards.has(id): continue
		var s=g.survivors.state(id)
		var mode=int(s.order)
		var goal=g.base.to_global(Vector3(0,0,2.4))
		if mode==3:
			var family=g.life.family(id)
			if family and family.home: goal=g.life.pos(family)+Vector3.FORWARD*2
		elif not s.returning: goal=Vector3(s.destination[0],0,s.destination[1])
		if g.district.blocked(goal): goal=g.base.position
		var arrived=g.village.move(id,goal,dt,MODES[mode],false,g.cargo if id=="wood" else g.village.people[id].box.visible)
		if not arrived: continue
		if mode==2: s.returning=not s.returning
		if mode==3:
			s.rest+=dt
			if s.rest>=30:
				var a=g.community.account(id)
				a.mood=mini(100,a.mood+12)
				s.order=0
				g.community.report(g.community.title(id)+" wraca po odpoczynku")

func input(key):
	var ids=g.community.members()
	if key==KEY_ESCAPE:
		opened=false
		return
	if not ids: return
	if key in [KEY_LEFT,KEY_RIGHT]:
		page=clampi(page+(-1 if key==KEY_LEFT else 1),0,(ids.size()-1)/8)
		row=0
		note=""
		return
	if key>=KEY_1 and key<=KEY_8:
		var n=key-KEY_1
		if page*8+n<ids.size():
			row=n
			note=""
		return
	var id=ids[mini(page*8+row,ids.size()-1)]
	var s=g.survivors.state(id)
	if key==KEY_F:
		s.rule=(int(s.get("rule",0))+1)%3
		note=RULES[s.rule]
	elif key==KEY_C:
		for other in ids:
			if assigned(other): issue(other,0)
		note="Odwołano wszystkie rozkazy."
	elif key in [KEY_Z,KEY_W,KEY_P,KEY_O]:
		note=issue(id,[KEY_Z,KEY_W,KEY_P,KEY_O].find(key))
	else: return
	g.save_game()

func draw(ui):
	var ids=g.community.members()
	ui.draw_rect(Rect2(54,44,1172,632),ui.BASE)
	ui.txt(90,99,"Rozkazy osady",ui.PAPER,27)
	ui.btn(938,66,242,"Życie osady",KEY_ESCAPE)
	if not ids: return
	page=mini(page,(ids.size()-1)/8)
	row=mini(row,ids.size()-1-page*8)
	ui.txt(90,141,"MIESZKANIEC     /     ZDROWIE     /     ROZKAZ",ui.SUB,15)
	for i in mini(8,ids.size()-page*8):
		var id=ids[page*8+i]
		var s=g.survivors.state(id)
		ui.btn(90,158+i*50,466,"%s   •   %d HP   •   %s"%[g.community.title(id),s.hp,MODES[int(s.get("order",0))]],KEY_1+i,i==row)
	ui.btn(90,573,205,"Wstecz",KEY_LEFT)
	ui.btn(320,573,236,"Dalej",KEY_RIGHT)
	var who=ids[page*8+row]
	var state=g.survivors.state(who)
	ui.txt(603,173,g.community.title(who)+"   /   "+g.village.JOBS[who][2],ui.GREEN,23)
	var gear=g.arsenal.NAMES[int(state.get("model",0))]+" • %d nabojów"%state.ammo if state.gun else ("Siekiera" if state.blade else "Bez broni")
	ui.txt(603,208,gear+"    /    Nastrój %d%%"%g.community.account(who).mood,ui.PAPER,17)
	for i in 4:
		ui.btn(603+(i%2)*284,238+floori(i/2.0)*55,272,["Wróć do pracy","Warta przy celu","Patrol obóz ↔ cel","Odpocznij 30 s"][i],[KEY_Z,KEY_W,KEY_P,KEY_O][i],state.get("order",0)==i)
	ui.btn(603,355,556,"Zasady walki • "+RULES[int(state.get("rule",0))],KEY_F)
	ui.btn(603,413,556,"Odwołaj rozkazy całej osady",KEY_C)
	ui.txt(603,499,"Wybierz cel na mapie M przed wydaniem rozkazu.",ui.SUB,16)
	if state.get("order",0) in [1,2]: ui.txt(603,532,"Cel rozkazu  %.1f / %.1f"%state.destination,ui.GREEN,16)
	ui.txt(603,591,note,ui.GOLD,16,560)
