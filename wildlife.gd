extends RefCounted
const Art=preload("res://art.gd")
var g
var herd=[]
var elapsed=0.0

func setup(world):
	g=world
	for p in [Vector3(-16,0,15),Vector3(-8,0,18),Vector3(14,0,13),Vector3(1,0,38),Vector3(18,0,42),Vector3(-20,0,35)]:
		var animal=Art.joint(g,p,"Deer")
		Art.oval(animal,Vector3.UP*.88,Vector3(.58,.68,1.3),"98613c")
		Art.oval(animal,Vector3(0,1.24,-.56),Vector3(.35,.76,.36),"ab7547").rotation.x=-.48
		var head=Art.joint(animal,Vector3(0,1.48,-.64),"Head")
		Art.oval(head,Vector3(0,.05,-.14),Vector3(.39,.39,.56),"ac7545")
		Art.oval(head,Vector3(0,.02,-.41),Vector3(.18,.14,.12),"252928")
		Art.oval(animal,Vector3(0,.94,.58),Vector3(.24,.23,.19),"ead8af")
		for side in [-1,1]:
			Art.oval(head,Vector3(.2*side,.22,0),Vector3(.13,.33,.13),"c39c73").rotation.z=-side*.76
			Art.oval(head,Vector3(.17*side,.11,-.23),Vector3(.05,.06,.05),"232a24")
		for j in 4:
			var leg=Art.joint(animal,Vector3(-.16 if j%2 else .16,.81,-.37 if j<2 else .37),"Foot"+str(j))
			Art.block(leg,Vector3.DOWN*.39,Vector3(.1,.76,.11),"805336")
			Art.block(leg,Vector3.DOWN*.76,Vector3(.12,.12,.15),"372e29")
		herd.append({"body":animal,"home":p,"wait":0.0,"phase":float(herd.size())*2,"hp":2})

func tick(dt):
	elapsed+=dt
	for row in herd:
		var deer=row.body
		if row.wait>0:
			row.wait-=dt
			if row.wait<=0:
				row.hp=2
				deer.position=row.home
				deer.show()
			continue
		var phase=elapsed*.23+row.phase
		var goal=row.home+Vector3(sin(phase)*5,0,cos(phase)*4)
		var flee=deer.position.distance_to(g.hero.position)<4 or (g.noise_timer>6 and deer.position.distance_to(g.hero.position)<13)
		if flee: goal=(deer.position+g.hero.position.direction_to(deer.position)*6).clamp(Vector3(-49,0,3),Vector3(49,0,49))
		var walk=flee or sin(phase)>-.35
		if walk: g.walk(deer,g.district.steer(deer,goal),dt*(4.4 if flee else 1.15))
		deer.get_node("Head").rotation.x=.12*sin(phase*8) if walk else -.97
		for j in 4:
			deer.get_node("Foot"+str(j)).rotation.x=(1 if j in [0,3] else -1)*sin(elapsed*(16 if flee else 7))*.53 if walk else 0.0

func target(ranged,max_range):
	var chosen=null
	for row in herd:
		var deer=row.body
		if not deer.visible or not g.clear_path(g.hero.position,deer.position): continue
		var offset=deer.position-g.hero.position
		var d=offset.length()
		if ranged:
			var sight=deer.position+Vector3.UP*.94-g.cam.position
			d=sight.dot(-g.cam.basis.z)
			if d<0 or (sight+g.cam.basis.z*d).length()>.66: continue
		elif offset.normalized().dot(-g.hero.basis.z)<.55: continue
		if d<max_range:
			chosen=row
			max_range=d
	if not chosen: return false
	chosen.hp-=2 if ranged or g.inv.equipped.has("blade") else 1
	g.impact.sound(1)
	if chosen.hp<=0:
		chosen.body.hide()
		chosen.wait=120
		var qty=mini(3,40-int(g.economy.data.meat))
		g.economy.data.meat+=qty
		g.notify("Zwierzyna • +%d mięsa w spiżarni"%qty if qty else "Spiżarnia pełna")
		g.save_game()
	else: g.notify("Zwierzyna • 1 / 2")
	return true
