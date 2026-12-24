extends RefCounted
const Art=preload("res://art.gd")
const S=preload("res://structures.gd")
var g
var people={}
var plots={}
var time=0.0
var tree_id=-1
var follower=""
var stacks=[]
var wheel
var flames=[]
var market
var JOBS={
	"wood":["Lena","399a94","Drwal"],
	"field":["Maja","92ad4e","Uprawa"],
	"pen":["Leon","bc734d","Hodowla"],
	"smokehouse":["Jan","d75b3e","Wędzenie"],
	"mine":["Ola","d8a136","Wydobycie"],
	"forge":["Igor","727ca7","Wytop"],
	"depot":["Roman","76b3ca","Transport"],
	"cans":["Iga","b789b5","Konserwy"],
	"shop":["Nina","3982a4","Kupiec"],
	"doctor":["Ada","e9e9cc","Medyk"]
}

func setup(world):
	g=world
	market=g.district.HOUSES[1]+Vector3(0,0,3.8)
	var stall=Art.joint(g,market,"Market")
	for x in [-1.4,1.4]:
		Art.block(stall,Vector3(x,1.23,0),Vector3(.1,2.46,.1),"684832")
	for i in 9:
		Art.block(stall,Vector3((i-4)*.36,2.35,.2),Vector3(.36,.09,1.65),"be5431" if i%2 else "ead9b1").rotation.x=.15
	Art.block(stall,Vector3(0,.43,.65),Vector3(2.72,.86,.54),"845639")
	for i in 7:
		Art.block(stall,Vector3(i*.33-1,.98,.65),Vector3(.22,.24,.25),"94a75b" if i<4 else "ca8755")
	create("shop",market)
	create("doctor",g.district.HOUSES[0]+Vector3(1.3,0,3.1))

func create(id,p,existing=null):
	var row=JOBS[id]
	var body=existing if existing else Art.person(g,row[1])
	body.position=p
	body.get_node("Bag").hide()
	body.get_node("Vest").visible=id in ["mine","forge"]
	var head=body.get_node("Head")
	if id in ["field","pen"]:
		Art.block(head,Vector3(0,.157,0),Vector3(.76,.048,.7),"e4b760")
		Art.block(head,Vector3(0,.249,0),Vector3(.456,.16,.414),"c98936")
	elif id in ["mine","forge"]:
		Art.block(head,Vector3(0,.215,0),Vector3(.51,.198,.49),"ef9c24")
		Art.block(head,Vector3(0,.136,-.067),Vector3(.56,.05,.54),"ffc443")
		Art.block(head,Vector3(0,.225,-.267),Vector3(.12,.115,.068),"fff6bd")
	elif id in ["smokehouse","cans","shop"]:
		Art.block(body,Vector3(0,1.045,-.208),Vector3(.395,.632,.058),"75472f")
		Art.block(body,Vector3(0,1.08,-.24),Vector3(.28,.136,.024),"995938")
	else:
		Art.block(head,Vector3(0,.201,0),Vector3(.474,.158,.475),row[1])
		Art.block(head,Vector3(0,.139,-.223),Vector3(.487,.041,.217),row[1])
	if id=="doctor":
		Art.block(body,Vector3(0,1.23,-.241),Vector3(.19,.055,.025),"cc4938")
		Art.block(body,Vector3(0,1.23,-.242),Vector3(.055,.19,.025),"cc4938")
	var hand=body.get_node("Right")
	var tool=Art.joint(hand,Vector3(0,-.58,-.13),"Tool")
	if id=="wood":
		Art.hatchet(tool)
	elif id=="field":
		Art.block(tool,Vector3(0,.104,0),Vector3(.045,.918,.046),"975730")
		Art.block(tool,Vector3(0,.533,-.084),Vector3(.217,.055,.216),"919a9b")
	else:
		Art.block(tool,Vector3(0,.09,0),Vector3(.046,.64,.046),"985932")
		Art.block(tool,Vector3(0,.36,0),Vector3(.1,.13,.5 if id=="mine" else .23),"859294")
	tool.rotation.x=-1.24
	tool.hide()
	var load_node=Art.joint(body,Vector3(0,1.06,-.405),"Cargo")
	if id=="wood":
		for i in 3:
			var log_pos=Vector3(0,.16 if i==2 else 0,(i-1)*.17 if i<2 else -.085)
			Art.block(load_node,log_pos,Vector3(.99,.16,.16),"774733")
			for x in [-.5,.5]: Art.block(load_node,log_pos+Vector3.RIGHT*x,Vector3(.012,.14,.14),"e2b378")
	else:
		Art.block(load_node,Vector3.ZERO,Vector3(.64,.36,.38),"bd8350")
		for x in [-.21,.21]: Art.block(load_node,Vector3(x,0,0),Vector3(.058,.39,.41),"534636")
	load_node.hide()
	var label=Label3D.new()
	body.add_child(label)
	label.position.y=2.16
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size=.0028
	label.font_size=42
	label.outline_size=12
	label.modulate=Color("fff1cb")
	label.visibility_range_end=12
	label.text=row[0]+"  /  "+row[2]
	people[id]={"body":body,"label":label,"tool":tool,"box":load_node,"phase":float(people.size()),"state":"","home":p,"worked":0.0,"stuck":0.0,"delivered":0,"row":-1}
	g.survivors.equip_model(id)
	return body

func camp():
	create("wood",g.worker.position,g.worker)
	var chest=g.base
	for x in [1.58,2.32]:
		Art.block(chest,Vector3(x,.42,.7),Vector3(.066,.84,.83),"3a3430")
	Art.block(chest,Vector3(1.95,.54,1.1),Vector3(.16,.18,.07),"d8b274")
	for i in [-1,1]:
		Art.block(chest,Vector3(i*1.15,.82,-.22),Vector3(.067,1.62,.067),"825536")
		Art.block(chest,Vector3(i*.75,.78,-.19),Vector3(.062,1.96,.07),"795131").rotation.z=i*.65
	for n in 9:
		var b=Art.block(g.base,Vector3(-1.85,.13+.24*floori(n/3.0),.5+(n%3)*.26),Vector3(1.28,.22,.22),"955e3b")
		stacks.append(b)
		b.hide()
	for i in 4:
		flames.append(Art.block(g.base,Vector3(cos(i*1.6)*.2,.43,2.3+sin(i*1.6)*.2),Vector3(.36,.85,.36),"ffca60" if i%2 else "e45b2a",true))
	if g.settlement._fuel()==0:
		var p=g.base.position
		var axis=Vector3.RIGHT*signf(p.x) if abs(p.x)>abs(p.z) else Vector3.BACK*signf(p.z)
		var dock=Art.joint(g,p+axis*(26.3-maxf(abs(p.x),abs(p.z))),"Mill")
		dock.rotation.y=atan2(-axis.z,axis.x)
		Art.block(dock,Vector3(-.9,.12,0),Vector3(2,.25,3),"825436")
		wheel=Art.joint(dock,Vector3(.3,1,0),"Wheel")
		for i in 12:
			var spoke=Art.joint(wheel,Vector3.ZERO,"Spoke")
			spoke.rotation.x=i*TAU/12
			Art.block(spoke,Vector3.UP*.66,Vector3(.09,1.32,.08),"905631")
			Art.block(spoke,Vector3.UP*1.28,Vector3(.84,.1,.44),"bb814c")

func place_plot(id):
	if plots.has(id): return true
	var saved=g.settlement.data.sites
	var p=Vector3.ZERO
	if saved.has(id):
		p=Vector3(saved[id][0],0,saved[id][1])
	else:
		var found=false
		for radius in [6,9,12,15,19,23,29,34]:
			for n in 40:
				p=(g.base.position+Vector3.RIGHT.rotated(Vector3.UP,n*TAU/40)*radius).snapped(Vector3(.5,1,.5))
				if maxf(absf(p.x),absf(p.z))>22 or g.district.blocked(p) or p.distance_to(market)<4: continue
				var ok=true
				for outpost in g.frontier.sites.values():
					if outpost.distance_to(p)<5: ok=false
				for h in g.district.HOUSES:
					if h.distance_to(p)<6: ok=false
				for other in g.buildings.values()+plots.values()+g.walls+g.builder.home.units:
					if p.distance_to(other.position)<4.4: ok=false
				for t in g.trees:
					if t.visible and p.distance_to(t.position)<2.1: ok=false
				for car in g.cars:
					if car.distance_to(p)<4: ok=false
				if ok:
					found=true
					break
			if found: break
		if not found: return false
		saved[id]=[p.x,p.z]
	plots[id]=S.build(g,id,p)
	return true

func move(id,goal,dt,activity,working=false,carrying=false,face=null):
	var npc=people[id]
	var body=npc.body
	var before=body.position
	if before.distance_to(goal)>.08:
		g.walk(body,g.district.steer(body,goal),dt*g.recruit.arrivals.speed(id)*(3.12 if g.survivors.state(id).boots else 2.35))
	var walking=before.distance_squared_to(body.position)>.000001
	if walking and id not in ["shop","doctor"] and (activity!="F • Przydziel" and activity!="Pełny schowek"):
		g.recruit.arrivals.gain(id,4,before.distance_to(body.position)*.22)
	if not walking and face!=null and body.position.distance_to(face)>.05: body.look_at(face)
	npc.phase+=dt*(10 if walking else (6 if working else 2))
	var cycle=sin(npc.phase)
	var step=cycle*.63 if walking else 0.0
	body.get_node("LegL").rotation.x=step
	body.get_node("LegR").rotation.x=-step
	var action=working and not walking and not carrying
	body.rotation.x=(-.19+.14*cycle if action else .023*cycle)
	body.rotation.z=.035*cycle if walking else 0.0
	body.get_node("Right").rotation.x=1.37 if carrying else (1.35+.95*cycle if action else .24+step*.78+.06*cycle)
	body.get_node("Left").rotation.x=1.37 if carrying else (.72+.36*cycle if action else .24-step*.78-.06*cycle)
	npc.tool.visible=action and id in ["wood","mine","forge","field"]
	npc.box.visible=carrying
	npc.stuck=npc.stuck+dt if not walking and body.position.distance_to(goal)>.18 else 0.0
	if npc.stuck>1: activity="Brak drogi"
	if npc.state!=activity:
		npc.state=activity
		npc.label.text=JOBS[id][0]+"  /  "+activity
	return body.position.distance_to(goal)<.18

func lumber(dt):
	var home=g.base.to_global(Vector3(1.95,0,-.18))
	if not g.job or g.stash>=100:
		var goal=g.base.to_global(Vector3(-1.22 if sin(time*.6)>0 else 1.22,0,1.46))
		move("wood",goal,dt,"F • Przydziel" if not g.job else "Pełny schowek",false,g.cargo,g.base.position)
		return
	if g.cargo:
		if move("wood",home,dt,"Niesie drewno",false,true):
			g.stash+=1
			g.community.service("wood",1)
			g.recruit.arrivals.gain("wood",2,3)
			g.cargo=false
			g.save_game()
		return
	if tree_id>=0 and not g.trees[tree_id].visible and g.forest.changes[str(tree_id)].logs==0:
		tree_id=-1
	if tree_id<0:
		var tree=g.nearest_tree(g.base.position)
		for index in g.forest.piles:
			if g.forest.changes[str(index)].logs>0 and (not tree or g.trees[index].position.distance_to(home)<tree.position.distance_to(home)+3):
				tree=g.trees[index]
		if not tree:
			move("wood",home,dt,"Czeka na odrost")
			return
		tree_id=g.trees.find(tree)
		g.harvest=0
	var p=g.trees[tree_id].position
	var stop=p.move_toward(home,.8)
	if g.district.blocked(stop): stop=p
	var close=g.worker.position.distance_to(stop)<.18
	var standing=g.trees[tree_id].visible
	var name="Ścina" if standing else "Zbiera"
	if move("wood",stop,dt,name if close else "Idzie po drewno",close and standing,false,p):
		g.harvest+=dt*(1.0+.15*g.recruit.arrivals.bonus("wood",2))
		if standing and g.harvest>=.95:
			g.harvest=0
			g.forest.hit(tree_id,g.worker)
		elif not standing and g.forest.piles.has(tree_id):
			var row=g.forest.changes[str(tree_id)]
			if row.logs>0:
				row.logs-=1
				g.forest.settle(tree_id)
				g.cargo=true
				g.save_game()
			tree_id=-1

func tick(dt):
	time+=dt
	g.recruit.tick(dt)
	for id in ["shop","doctor"]:
		if g.community.busy(id) or g.survivors.dead(id) or g.watch.guards.has(id): continue
		var home=people[id].home
		move(id,home+Vector3.RIGHT*(.58*sin(time*.78)),dt,"K • Handel" if id=="shop" else "N • Leczenie",false,false,home+Vector3.BACK*3)
	if not g.base: return
	if follower!="" and not g.watch.guards.has(follower):
		var person=people[follower]
		var pos=person.body.position
		var goal=g.hero.position
		if pos.distance_to(goal)<1.42 and g.clear_path(pos,goal): goal=pos
		move(follower,goal,dt,"Idę z tobą",false,g.cargo if follower=="wood" else person.box.visible,g.hero.position)
	if not g.community.busy("wood") and not g.survivors.dead("wood") and follower!="wood" and not g.watch.guards.has("wood"): lumber(dt)
	var e=g.economy.data
	var d=g.settlement.data
	for n in stacks.size(): stacks[n].visible=g.stash>n
	for n in flames.size(): flames[n].scale.y=.84+.3*sin(time*9+n*2.1)
	if wheel: wheel.rotation.x+=dt*.67
	for id in ["mine","forge","depot","cans"]:
		if d[id] and not plots.has(id): place_plot(id)
	for id in g.buildings.keys()+plots.keys():
		var site=g.buildings[id] if g.buildings.has(id) else plots[id]
		var point=site.to_global(Vector3(0,0,1.84))
		if not people.has(id): create(id,point if id=="depot" else g.base.to_global(Vector3((LANES.find(id)-2.5)*.88,0,1.48)))
		if g.community.busy(id) or g.survivors.dead(id) or follower==id or g.watch.guards.has(id):
			if site.has_node("Smoke"): site.get_node("Smoke").hide()
			continue
		var npc=people[id]
		var status=""

		match id:
			"field":
				if not e.farmer: status="G • Przydziel"
				elif e.crops+g.economy.yield_size()>40: status="Pełny spichlerz"
				if npc.row<0:
					npc.row=e.rows.find(4)
					if npc.row<0:
						for j in 5:
							var r=(int(e.next_row)+j)%5
							if e.rows[r]<3:
								npc.row=r
								break
				if npc.row>=0: point=site.to_global(Vector3(npc.row*.55-1.1,0,1.76))
				elif status=="": status="Rośnie zboże"
			"pen":
				if not e.keeper: status="G • Przydziel"
				elif e.crops<1: status="Brak zboża"
				elif e.meat>=40: status="Pełna spiżarnia"
				for i in 2:
					var hen=site.get_node("Bird"+str(i))
					hen.position.z=.74*sin(time+i)
					hen.rotation.y=PI if cos(time+i)>0 else 0.0
					hen.rotation.x=.18*abs(sin(time*4))
			"smokehouse":
				status=g.economy._blocked() if e.auto else "G • Przydziel"
			"mine","forge":
				if not (d.miner if id=="mine" else d.smith): status="O • Przydziel"
				elif d.condition<=0: status="Awaria"
				elif e.caps<1: status="Brak wypłaty"
				elif id=="forge" and d.ore<2: status="Brak rudy"
				elif id=="forge" and e.wood<g.settlement._fuel(): status="Brak opału"
				elif (d.ore if id=="mine" else d.metal)>=20: status="Pełny magazyn"
			"cans":
				status=g.settlement.can_reason() if d.packer else "O • Przydziel"
			"depot":
				if d.eta>0:
					if move(id,market+Vector3.BACK*1.6,dt,"Dostawa • "+d.order,false,true,market):
						g.settlement.complete(e)
						g.recruit.arrivals.gain(id,4,8)
						npc.box.hide()
				elif move(id,point,dt,"Czeka na ładunek" if d.contract else "O • Kontrakt",false,false,site.position):
					g.settlement.dispatch(e)
				continue
		produce(id,site,point,status,dt)
		if site.has_node("Smoke"):
			var smoke=site.get_node("Smoke")
			smoke.visible=status=="" and npc.worked>0 and npc.worked<WORK
			for puff in smoke.get_children():
				var age=fmod(time*.54+puff.get_index()*.23,1.0)
				puff.position=Vector3(age*.52,age*1.65,0)
				puff.scale=Vector3.ONE*(.36+age)

const WORK=9.0
const LANES=["field","pen","smokehouse","mine","forge","cans"]

func produce(id,site,point,status,dt):
	var npc=people[id]
	var e=g.economy.data
	if status!="":
		npc.worked=0
		npc.row=-1
		move(id,point,dt,status,false,false,site.position)
		return
	var rate=g.recruit.arrivals.work_rate(id)
	if npc.worked<WORK:
		var close=npc.body.position.distance_to(point)<.18
		var text=JOBS[id][2]
		if id=="field": text="Zbiera" if e.rows[npc.row]==4 else "Sieje"
		if move(id,point,dt,text+" • %d s"%ceili((WORK-npc.worked)/rate) if close else "Idzie do pracy",close,false,site.position):
			npc.worked+=dt*rate
		if npc.worked>=WORK and id=="field" and e.rows[npc.row]<3:
			g.recruit.arrivals.gain(id,0,10)
			e.rows[npc.row]=3
			e.growth[npc.row]=g.economy.GROW
			e.next_row=(npc.row+1)%5
			npc.row=-1
			npc.worked=0
		return
	var home=g.base.to_global(Vector3((LANES.find(id)-2.5)*.88,0,1.48))
	if not move(id,home,dt,"Do magazynu",false,true,g.base.position): return
	# Status was checked this frame, including any previous worker's transaction.
	match id:
		"field":
			if e.rows[npc.row]==4:
				e.rows[npc.row]=0
				e.crops+=g.economy.yield_size()
				g.community.service(id,2)
				g.recruit.arrivals.gain(id,0,15)
			npc.row=-1
		"pen":
			e.crops-=1
			e.meat+=1
			g.community.service(id,1)
		"smokehouse":
			e.caps-=g.economy.WAGE
			g.community.pay(id,g.economy.WAGE)
			g.economy._smoke()
		_: g.settlement.perform(id,e)
	if id=="pen": g.recruit.arrivals.gain(id,0,12)
	elif id!="field": g.recruit.arrivals.gain(id,3,12)
	npc.delivered+=1
	npc.worked=0
	npc.box.hide()

func enabled(id):
	var d=g.settlement.data
	var e=g.economy.data
	return {"pen":e.keeper,"field":e.farmer,"wood":g.job,"smokehouse":e.auto,"mine":d.miner,"forge":d.smith,"depot":d.contract,"cans":d.packer}.get(id,false)

func assign(id):
	if follower==id: follower=""
	match id:
		"wood": g.command(KEY_F)
		"field": g.notify(g.farm.toggle())
		"pen": g.notify(g.economy.act(KEY_9))
		"smokehouse": g.notify(g.economy.act(KEY_5))
		_: g.notify(g.settlement.act({"mine":KEY_4,"forge":KEY_5,"depot":KEY_8,"cans":KEY_C}[id]))
	g.save_game()

func closest():
	var id=""
	var best=4.0
	for key in people:
		if g.survivors.left(key): continue
		var p=people[key].body.position
		var distance=p.distance_to(g.hero.position)
		var forward=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
		var score=distance+.72*(1.0-forward.dot(g.hero.position.direction_to(p)))
		if distance<2.5 and score<best and g.clear_path(g.hero.position,p):
			id=key
			best=score
	return id
