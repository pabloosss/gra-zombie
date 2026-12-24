extends RefCounted
const A=preload("res://art.gd")
const PARTS=["floor","panel","window","door","roof","chest","well","lamp","bed"]
const SIDES=["panel","window","door"]
const PROMPT={"door":"Otwórz drzwi","chest":"Schowek rodu","well":"Nabierz wodę","lamp":"Przełącz lampę","bed":"Odpocznij"}
var units=[]
var g
var clock=0.0

static func model(root,id,preview=false):
	var b=A.joint(root,Vector3.ZERO,"Module")
	b.set_meta("part",id)
	b.set_meta("active",id=="lamp")
	b.set_meta("ready",0.0)
	match id:
		"floor","roof":
			var roof=id=="roof"
			var h=2.76 if roof else .055
			for i in 10:
				A.block(b,Vector3(i*.3-1.35,h,0),Vector3(.295,.105,3),("42515a" if i%2 else "53636a") if roof else ("ad7948" if i%2 else "97613b"))
			for z in [-1.34,1.34]:
				A.block(b,Vector3(0,h-.065,z),Vector3(3,.13,.14),"664631")
		"panel","window","door":
			for x in [-1.42,1.42]: A.block(b,Vector3(x,1.37,0),Vector3(.16,2.7,.18),"5b3e2e")
			for i in 10:
				var y=.235+i*.26
				var gap=.64 if id=="door" and i<8 else (.89 if id=="window" and i in [4,5,6,7] else 0.0)
				var tint="95603e" if i%2 else "a37048"
				for side in [-1,1]:
					A.block(b,Vector3(side*(1.34+gap)*.5,y,0),Vector3(1.34-gap,.254,.123),tint)
			if id=="window":
				for h in [1.13,2.18]: A.block(b,Vector3(0,h,0),Vector3(1.94,.09,.25),"5b3e2e")
				A.block(b,Vector3(0,1.65,0),Vector3(.08,1.05,.11),"5b3e2e")
			if id=="door":
				var leaf=A.joint(b,Vector3(-.64,0,0),"Leaf")
				for i in 6: A.block(leaf,Vector3(.106+i*.212,1.13,0),Vector3(.206,2.03,.095),"437673" if i%2 else "38605b")
				for h in [.42,1.82]: A.block(leaf,Vector3(.63,h,0),Vector3(1.25,.12,.13),"2a4341")
				A.block(leaf,Vector3(1.1,1.14,0),Vector3(.13,.1,.24),"e2ae61")
		"chest":
			A.block(b,Vector3(0,.39,0),Vector3(1.25,.72,.72),"8d5734")
			A.block(b,Vector3(0,.79,0),Vector3(1.31,.15,.77),"c2905b")
			for x in [-.44,.44]: A.block(b,Vector3(x,.46,0),Vector3(.075,.84,.8),"353c3a")
			A.block(b,Vector3(0,.65,.405),Vector3(.19,.21,.08),"e4ae52")
		"well":
			for i in 12:
				var angle=TAU*i/12
				A.block(b,Vector3(sin(angle)*.69,.39,cos(angle)*.69),Vector3(.36,.78,.22),"777a73" if i%2 else "969489").rotation.y=angle
			A.block(b,Vector3.UP*.49,Vector3(.94,.06,.94),"458394")
			for side in [-1,1]:
				A.block(b,Vector3(.73*side,1.32,0),Vector3(.13,1.8,.14),"67442c")
				A.block(b,Vector3(0,2.12,.47*side),Vector3(2,.12,1.14),"914938").rotation.x=side*.51
			A.block(b,Vector3.UP*1.52,Vector3(1.85,.13,.13),"b8864b")
			A.block(b,Vector3.UP*1.18,Vector3(.032,.7,.032),"eed69b")
			A.block(b,Vector3.UP*.93,Vector3(.36,.32,.36),"52616a")
		"lamp":
			A.block(b,Vector3.UP*1.14,Vector3(.11,2.28,.11),"574139")
			A.block(b,Vector3(0,2.27,.15),Vector3(.17,.13,.52),"41372f")
			A.block(b,Vector3(0,2,.29),Vector3(.25,.39,.2),"ffcb73").name="Glass"
			if not preview:
				var light=OmniLight3D.new()
				b.add_child(light)
				light.name="Light"
				light.position=Vector3(0,2,.39)
				light.omni_range=6
				light.light_energy=3.0
				light.light_color=Color("ffc17b")
		"bed":
			A.block(b,Vector3.UP*.2,Vector3(1.08,.32,2.08),"63402b")
			A.block(b,Vector3.UP*.43,Vector3(1,.17,2),"ebe1c4")
			A.block(b,Vector3(0,.56,-.72),Vector3(.83,.17,.41),"efebd8")
			A.block(b,Vector3(0,.53,.28),Vector3(1.03,.12,1.43),"587c72")
	return b

func of(b): return b.get_meta("part")

func floor_at(p):
	for b in units:
		if of(b)=="floor" and b.position.distance_to(p)<.12: return b
	return null

func align(id,p,rot):
	if id=="floor": return p.snapped(Vector3(3,1,3))
	if id in SIDES or id=="roof":
		var best=3.1
		var point=p
		for b in units:
			if of(b)!="floor": continue
			var d=b.position.distance_to(p)
			if d<best:
				best=d
				point=b.position
		if id in SIDES: point+=Vector3.FORWARD.rotated(Vector3.UP,rot)*1.5
		return point
	return p

func owner(id,p,rot):
	return p-Vector3.FORWARD.rotated(Vector3.UP,rot)*1.5 if id in SIDES else p

func check(id,p,rot):
	if id in SIDES or id=="roof":
		var anchor=owner(id,p,rot)
		if not floor_at(anchor): return "Najpierw postaw podłogę"
		var count=0
		for b in units:
			if of(b) in SIDES:
				if b.position.distance_to(p)<.1: return "Tu już stoi ściana"
				if is_equal_approx(b.position.distance_to(anchor),1.5): count+=1
			if id=="roof" and of(b)=="roof" and b.position.distance_to(p)<.1: return "Dach już stoi"
		if id=="roof" and count<2: return "Dach wymaga dwóch ścian"
		if id in SIDES:
			for actor in [g.hero]+g.enemies:
				var v=(actor.position-p).rotated(Vector3.UP,-rot)
				if absf(v.x)<1.76 and absf(v.z)<.43: return "Ktoś stoi na linii ściany"
			for b in units:
				if of(b) not in SIDES+["floor","roof"]:
					var v=(b.position-p).rotated(Vector3.UP,-rot)
					if absf(v.x)<1.6 and absf(v.z)<g.builder.LIST[of(b)][2]+.12: return "Przeszkadza wyposażenie"
		return ""
	var r=g.builder.LIST[id][2]
	for b in units:
		var other=of(b)
		var d=p.distance_to(b.position)
		if id=="floor" and other in SIDES: continue
		if other in ["floor","roof"] and id in ["chest","bed","lamp"]: continue
		if other in SIDES:
			var v=b.to_local(p)
			if absf(v.x)<1.5+r and absf(v.z)<r+.1: return "Przeszkadza ściana"
		elif d<r+g.builder.LIST[other][2]-.01: return "Zajęty teren"
	return ""

func sync(b):
	var active=b.get_meta("active")
	match of(b):
		"door":
			b.get_node("Leaf").position.x=-1.92 if active else -.64
		"lamp":
			b.get_node("Light").visible=active
			b.get_node("Glass").material_override=A.material("ffcb73" if active else "494e55")

func add(id,p,rot,active=null,ready=0.0):
	var b=model(g,id)
	b.position=p
	b.rotation.y=rot
	if active!=null: b.set_meta("active",active)
	b.set_meta("ready",ready)
	units.append(b)
	sync(b)
	return b

func rebuild():
	var d=g.district
	d.blockers.resize(d.fixed_count)
	for b in units:
		var id=of(b)
		var swapped=absf(b.basis.x.z)>.5
		if id in SIDES:
			if id=="door" and b.get_meta("active"):
				for x in [-1.07,1.07]: d.obstacle(b.to_global(Vector3.RIGHT*x),.16 if swapped else .86,.86 if swapped else .16)
			else: d.obstacle(b.position,.16 if swapped else 3,3 if swapped else .16)
		elif id=="well": d.obstacle(b.position,1.4,1.4)
	d.rebuild()

func nearest(only=""):
	var best=2.35
	var result=null
	for b in units:
		if only!="" and of(b)!=only: continue
		if not PROMPT.has(of(b)): continue
		var d=g.hero.position.distance_to(b.position)
		if d<best and (of(b)=="door" or g.clear_path(g.hero.position,b.position.move_toward(g.hero.position,.84))):
			result=b
			best=d
	return result

func prompt(b):
	var id=of(b)
	if id=="door" and b.get_meta("active"): return "Zamknij drzwi"
	var left=ceili(b.get_meta("ready")-g.clock)
	return PROMPT[id]+("   /   %d s"%left if left>0 else "")

func use(b):
	var id=of(b)
	if b.get_meta("ready")>g.clock:
		g.notify(prompt(b))
		return
	match id:
		"door","lamp":
			if id=="door" and b.get_meta("active"):
				for actor in [g.hero]+g.enemies:
					var v=b.to_local(actor.position)
					if absf(v.z)<.4 and absf(v.x)<.95:
						g.notify("Przejście zajęte")
						return
			b.set_meta("active",not b.get_meta("active"))
			sync(b)
			if id=="door": rebuild()
		"well":
			if not g.inv.receive({"water":1}):
				g.notify("Zwolnij 0,5 kg w plecaku")
				return
			b.set_meta("ready",g.clock+30)
			g.notify("Studnia • +1 woda")
		"bed":
			if g.stamina>=100: return
			g.stamina=100
			g.winded=false
			b.set_meta("ready",g.clock+45)
			g.notify("Odpoczynek • pełna kondycja")
		"chest":
			g.command(KEY_I)
			g.pack_ui.page(2)
	g.save_game()

func snapshot():
	var rows=[]
	for b in units: rows.append([of(b),b.position.x,b.position.z,b.rotation.y,b.get_meta("active"),b.get_meta("ready")])
	return rows

func restore(rows):
	for row in rows:
		if row[0] in PARTS: add(row[0],Vector3(row[1],0,row[2]),row[3],row[4],row[5])
	rebuild()

const KITS=["cabin","storehouse","shelter"]

static func layout(id):
	var parts=[["floor",Vector3.ZERO,0.0],["roof",Vector3.ZERO,0.0]]
	for i in 4:
		if i==0 and id=="shelter": continue
		var r=i*PI/2
		var part="door" if i==0 else ("window" if i==2 and id=="cabin" else "panel")
		parts.append([part,Vector3.FORWARD.rotated(Vector3.UP,r)*1.5,r])
	if id=="cabin": parts.append(["bed",Vector3(.72,0,0),0.0])
	if id=="storehouse": parts.append(["chest",Vector3(0,0,.72),PI])
	return parts

static func kit_preview(parent,id):
	var root=A.joint(parent,Vector3.ZERO,"Kit")
	for part in layout(id):
		var obj=model(root,part[0],true)
		obj.position=part[1]
		obj.rotation.y=part[2]
	return root

func assemble(id,p,rot):
	for part in layout(id):
		add(part[0],p+part[1].rotated(Vector3.UP,rot),part[2]+rot)
	rebuild()
