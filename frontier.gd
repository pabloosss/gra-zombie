extends RefCounted
const A=preload("res://art.gd")
const NAMES=["Tartak","Szklarnia","Radiostacja","Arsenał","Strażnica","Przystań","Kopalnia"]
const TINT=["c87b43","63ac87","ce483a","556751","984839","327e94","c78037"]
const GOODS=[{"wood":4,"scrap":1},{"food":2,"water":2},{"kit":1,"scrap":2},{},{},{"food":3,"water":3},{"scrap":5}]
const START=[Vector3(-19,0,6),Vector3(10,0,18),Vector3(21,0,4),Vector3(-37,0,-33),Vector3(37,0,-36),Vector3(-39,0,44),Vector3(35,0,34)]
var sites={}
var ready={}
var paths=[]
var chests={}
var g

func free_site(p):
	if maxf(absf(p.x),absf(p.z))>21 or p.z<1 or p.distance_to(g.hero.position)<3: return false
	if g.base and p.distance_to(g.base.position)<5: return false
	for b in g.buildings.values()+g.walls+g.builder.home.units+g.village.plots.values():
		if b.position.distance_to(p)<5: return false
	for t in g.trees:
		if absf(t.position.x-p.x)<2.9 and absf(t.position.z-p.z)<2.65: return false
	for other in sites.values():
		if other.distance_to(p)<7: return false
	return true

func setup(world):
	g=world
	var d=g.district
	d.blockers.resize(d.fixed_count)
	for i in START.size():
		var p=START[i]
		if i>=3: sites[str(i)]=p
		if not sites.has(str(i)):
			for r in range(1,10):
				if free_site(p): break
				for n in 16:
					p=(START[i]+Vector3.RIGHT.rotated(Vector3.UP,n*TAU/16)*r).round()
					if free_site(p): break
			if not free_site(p): continue
			sites[str(i)]=p
		else: p=sites[str(i)]
		d.obstacle(p,4.6,2.4)
		build(i,p)
	d.fixed_count=d.blockers.size()
	g.builder.home.rebuild()
	for key in sites:
		var p=sites[key]+Vector3.BACK*2
		var route=d.grid.get_point_path(d.cell(Vector3(p.x,0,-6)),d.cell(p))
		paths.append(route)
		for v in route:
			if absf(v.y+6)<1.9: continue
			A.instance_at(Vector3(v.x,-.012,v.y),Vector3(1.35,.012,1.35),"ac925d")
	A.flush(g)
	sync()

func build(i,p):
	var b=A.joint(g,p,"Outpost")
	A.block(b,Vector3.UP*.11,Vector3(4.65,.22,2.42),"68635b")
	for x in [-2.18,2.18]:
		for z in [-1,1]: A.block(b,Vector3(x,1.41,z),Vector3(.16,2.72,.16),"533f34")
	A.block(b,Vector3(0,2.78,0),Vector3(5,.18,2.94),TINT[i])
	A.block(b,Vector3(0,2.52,1.33),Vector3(3.1,.48,.12),"223333")
	var label=Label3D.new()
	b.add_child(label)
	label.position=Vector3(0,2.52,1.41)
	label.text=NAMES[i].to_upper()
	label.font_size=42
	label.pixel_size=.008
	label.outline_size=0
	match i:
		3,4:
			for n in 3:
				A.block(b,Vector3(-1.3+n*1.3,.65,-.4),Vector3(1.19,.9,1.05),"474f3b")
				A.block(b,Vector3(-1.3+n*1.3,1.1,-.4),Vector3(1.22,.1,1.1),"858963")
			if i==4:
				for x in [-1,1]:
					A.block(b,Vector3(x,4,0),Vector3(.18,3,.18),"53453c")
				A.block(b,Vector3(0,5.5,0),Vector3(3,.25,2),"863b2e")
		5:
			for n in 4:
				A.block(b,Vector3(-1.5+n,.6,-.4),Vector3(.84,.9,.86),"377d94")
				A.block(b,Vector3(-1.5+n,.6,-.4),Vector3(.87,.16,.89),"f1d393")
		6:
			for n in 7:
				A.block(b,Vector3(-1.6+n*.52,.6,-.4),Vector3(.67,1+sin(n)*.54,.9),"514d4b").rotation.z=n*.6
		0:
			for n in 10:
				A.block(b,Vector3(0,.39+floori(n/3.0)*.35,-.84+(n%3)*.4),Vector3(4,.33,.33),"985731" if n%2 else "c5874d")
			for x in [-1.4,1.4]: A.block(b,Vector3(x,.99,-.43),Vector3(.1,1.58,1.27),"463939")
		1:
			for x in [-1.4,-.7,0,.7,1.4]:
				A.block(b,Vector3(x,.43,0),Vector3(.6,.44,1.74),"85452e")
				for z in [-.5,0,.5]:
					A.block(b,Vector3(x,.92,z),Vector3(.49,.59,.46),"619e3c")
					A.block(b,Vector3(x,1.26,z),Vector3(.23,.18,.21),"e2ab35")
			for z in [-.74,.74]: A.block(b,Vector3(0,3.04,z),Vector3(5,.12,1.62),"92cfc9").rotation.x=signf(z)*.36
		2:
			A.block(b,Vector3(0,1.31,-.23),Vector3(4.3,2.28,1.66),"47576b")
			for n in 7:
				A.block(b,Vector3(0,3.2+n*.78,0),Vector3(.34,.8,.34),"e85443" if n%2 else "ebeada")
			for n in 3: A.block(b,Vector3(0,6+n*.81,0),Vector3(2.44-n*.48,.09,.11),"303844")
			A.block(b,Vector3.UP*8.46,Vector3(.35,.34,.35),"ff3d24")
	A.block(b,Vector3(0,.42,1.03),Vector3(1.12,.64,.59),"39423e")
	chests[i]=A.block(b,Vector3(0,.79,1.03),Vector3(1.2,.14,.67),"ffd574")

func sync():
	for i in chests: chests[i].visible=g.clock>=ready.get(str(i),0)

func near(i):
	var p=sites[str(i)]+Vector3.BACK*1.6
	return g.hero.position.distance_to(p)<2 and g.clear_path(g.hero.position,p)

func take(i):
	if not near(i) or not chests[i].visible: return
	if not g.inv.receive(GOODS[i]):
		g.notify("Zwolnij miejsce w plecaku")
		return
	ready[str(i)]=g.clock+180
	sync()
	if i in [3,4]:
		g.arsenal.acquire(i-2)
		g.reserve+=18
	g.notify(["Tartak • 4 drewna i złom","Szklarnia • 2 racje i 2 wody","Radiostacja • apteczka i 2 złomu","Ryś 15 • 18 nabojów • 5 zmiana","Kruk 6 • 18 nabojów • 5 zmiana","Przystań • 3 racje i 3 wody","Kopalnia • 5 złomu"][i])
	g.save_game()

func snapshot():
	var saved={}
	for key in sites: saved[key]=[sites[key].x,sites[key].z]
	return {"sites":saved,"ready":ready}

func restore(data):
	ready=data.get("ready",{})
	for key in data.get("sites",{}):
		var a=data.sites[key]
		sites[key]=Vector3(a[0],0,a[1])
