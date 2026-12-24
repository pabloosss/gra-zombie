extends RefCounted
const A=preload("res://art.gd")
const GOODS={"food":["Kuchnia",8],"bandage":["Apteka",5],"scrap":["Warsztat",5]}
var g
var data={"families":[],"time":0.0}
var models={}
var clock=0.0
var arguments={}

func family(id):
	for f in data.families:
		if g.community.uid(id) in f.parents: return f
	return {}

func adults(f):
	var ids=[]
	for key in f.parents:
		var id=g.recruit.identities.find_key(key)
		if id!=null and g.village.people.has(id) and not g.survivors.dead(id): ids.append(id)
	return ids

func pos(f):
	return Vector3(f.home[0],0,f.home[1])

func private_part(p):
	for f in data.families:
		if f.home and pos(f).distance_to(p)<1.55 and adults(f): return true
	return false

func meeting(a,b):
	var c=g.community
	if c.bond(a,b)<2 or min(c.account(a).mood,c.account(b).mood)<45: return
	if family(a) or family(b): return
	data.families.append({"parents":[c.uid(a),c.uid(b)],"home":[],"child":"","happy":0,"store":"","stock":0,"sales":0})
	c.report(c.title(a)+" i "+c.title(b)+" zakładają rodzinę")

func build(f,p):
	var h=g.builder.home
	f.home=[p.x,p.z]
	h.add("floor",p,0.0)
	for i in 4:
		var rot=i*PI/2
		h.add(["door","panel","window","panel"][i],p+Vector3.FORWARD.rotated(Vector3.UP,rot)*1.5,rot)
	h.add("roof",p,0.0)
	h.add("bed",p+Vector3(.78,0,0),0.0)
	h.rebuild()
	display(f)

func setup():
	for f in data.families:
		if f.home and not models.has(f.parents[0]): display(f)

func display(f):
	var key=f.parents[0]
	if models.has(key): models[key].queue_free()
	var root=A.joint(g,pos(f),"Household")
	models[key]=root
	var ids=adults(f)
	if not ids: return
	var sign=Label3D.new()
	root.add_child(sign)
	sign.position=Vector3(0,3.15,0)
	sign.font_size=42
	sign.text="Dom • "+g.community.title(ids[0])
	if f.store:
		sign.text=GOODS[f.store][0]+" • "+g.community.title(ids[0])
		A.block(root,Vector3(0,.95,1.58),Vector3(1.7,.12,.43),"bf864f")
		for i in 6:
			A.block(root,Vector3(-.75+i*.3,2.2,1.7),Vector3(.3,.1,.56),"e59c39" if i%2 else "fff4d3")
	if f.child:
		var kid=A.person(root,"db7832")
		kid.name="Kid"
		kid.scale=Vector3.ONE*.58
		kid.position=Vector3(-.42,.12,0)
		sign.text+="\nDziecko • "+f.child

func offer(menu):
	for f in data.families:
		if not f.store or not f.stock or not adults(f): continue
		if g.hero.position.distance_to(pos(f)+Vector3.BACK*1.8)<1.65:
			menu.option("family"+f.parents[0],"Kup • %s • %d kapsli"%[g.inv.ITEMS[f.store][0],GOODS[f.store][1]],buy.bind(f))

func buy(f):
	var ids=adults(f)
	if not ids or f.stock<1: return
	var price=GOODS[f.store][1]
	if g.economy.data.caps<price: return g.notify("Za mało kapsli")
	if not g.inv.receive({f.store:1}): return g.notify("Brak miejsca")
	g.economy.data.caps-=price
	sale(f,ids[0])
	g.notify("Kupiono • "+g.inv.ITEMS[f.store][0])
	g.save_game()

func sale(f,id):
	f.stock-=1
	f.sales+=1
	g.community.pay(id,GOODS[f.store][1])

func household(f):
	var ids=adults(f)
	if not f.home or not ids: return
	var c=g.community
	var owner=ids[0]
	var a=c.account(owner)
	if ids.size()==2 and not f.child:
		f.happy=f.happy+1 if min(a.mood,c.account(ids[1]).mood)>=50 else 0
		if f.happy>=4:
			f.child=["Ola","Jan","Mila","Igor","Leon","Ada"][data.families.find(f)%6]
			c.report("Narodziny • "+f.child+" • "+c.title(owner))
			display(f)
	if c.busy(owner): return
	if not f.store and a.cash>=6:
		c.spend(owner,4)
		f.store="bandage" if owner=="doctor" else ("scrap" if owner in ["forge","wood","mine"] else "food")
		c.report(c.title(owner)+" otwiera punkt • "+GOODS[f.store][0])
		display(f)
	if not f.store: return
	if f.stock<3 and a.cash>=2:
		c.spend(owner,2)
		f.stock+=1
	if f.stock>=2 and f.store=="food":
		for buyer in c.members():
			var wallet=c.account(buyer)
			if buyer not in ids and not c.busy(buyer) and wallet.cash>=8 and wallet.mood<50:
				wallet.cash-=8
				wallet.spent+=8
				wallet.mood+=18
				sale(f,owner)
				break

func help(id):
	var a=g.community.account(id)
	if g.economy.data.caps<3: return g.notify("Potrzebujesz 3 kapsli")
	g.economy.data.caps-=3
	g.community.pay(id,3)
	a.mood=mini(100,a.mood+23)
	a.trust=mini(100,a.get("trust",55)+15)
	a.risk=0
	a.reason="Wsparcie od gracza"
	g.save_game()

func status(a):
	var trust=a.get("trust",55)
	var label="Przyjazny" if trust>=70 else ("Nieufny" if trust<40 else "Neutralny")
	if a.get("risk",0)>0: label="Chce odejść"
	return "%s %d%% • %s"%[label,trust,a.get("reason","Poznaje osadę")]

func social(id):
	var c=g.community
	var a=c.account(id)
	var f=family(id)
	var housed=f and f.home.size()>0
	var hurt=g.survivors.state(id).hp<50
	var unpaid=a.cash<2 and a.earned==a.get("last",0)
	if unpaid and not hurt:
		var gap=false
		for other in c.members():
			if c.account(other).cash>=a.cash+6:
				gap=true
				break
		if not gap:
			a.reason="Wspólne trudności"
			a.mood=mini(55,a.mood+2) if a.mood<55 else a.mood
			a.risk=0
			return
	a.last=a.earned
	a.reason="Rany" if hurt else ("Brak dochodu" if unpaid else ("Własny dom" if housed else "Dochód"))
	a.mood=clampi(a.mood+(-9 if hurt else (-5 if unpaid else 4))+(2 if housed else 0),0,100)
	a.trust=clampi(a.get("trust",55)+(-5 if a.mood<35 else (3 if a.mood>=60 else 0)),0,100)
	if a.mood<35 and not c.busy(id):
		for other in c.members():
			if other==id or c.busy(other) or c.account(other).cash<a.cash+6: continue
			for pair in [[id,other],[other,id]]:
				var k=c.uid(pair[0])
				if not c.data.bonds.has(k): c.data.bonds[k]={}
				c.data.bonds[k][c.uid(pair[1])]=maxi(0,c.bond(pair[0],pair[1])-1)
			c.account(other).mood=maxi(0,c.account(other).mood-4)
			a.reason="Spór o zarobki z "+c.title(other)
			arguments[c.uid(id)]=[clock+7,"Dlaczego zarabiasz więcej?"]
			arguments[c.uid(other)]=[clock+7,"Pracuję na swoje!"]
			c.report("Kłótnia • "+c.title(id)+" i "+c.title(other))
			break
	a.risk=a.get("risk",0)+1 if a.mood<25 and a.trust<40 else 0
	if a.risk==1:
		c.report(c.title(id)+" rozważa odejście")
		g.notify(c.title(id)+" chce odejść • porozmawiaj i udziel wsparcia")
	if a.risk>=4 and c.eligible(id) and not c.busy(id) and not g.watch.guards.has(id):
		g.survivors.stop(id)
		g.survivors.state(id).left=true
		g.survivors.equip_model(id)
		c.report(c.title(id)+" opuszcza osadę")
		if housed: display(f)
		g.save_game()

func speech(id,activity):
	var key=g.community.uid(id)
	var a=g.community.data.accounts.get(key,{})
	if a.get("risk",0)>0: return "Rozważam odejście • E"
	if arguments.has(key) and arguments[key][0]>clock: return arguments[key][1]
	return activity

func tick(dt):
	if not g.base or g.watch.alert: return
	clock+=dt
	for root in models.values():
		var kid=root.get_node_or_null("Kid")
		if kid:
			kid.position.z=.68*sin(clock*1.6)
			kid.rotation.y=PI if cos(clock*1.6)>0 else 0
			kid.get_node("LegL").rotation.x=.4*sin(clock*8)
			kid.get_node("LegR").rotation.x=-.4*sin(clock*8)
	data.time+=dt
	if data.time<30: return
	data.time-=30
	for id in g.community.members(): social(id)
	for f in data.families: household(f)
