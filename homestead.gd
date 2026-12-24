extends RefCounted
const A=preload("res://art.gd")
const TASK=["Spulchnij ziemię","Zasiej zboże","Podlej • 1 woda","Wzrost","Zbierz plon"]
const STAGE=["Ugór","Przygotowany","Zasiany","Rośnie","Dojrzały"]
var g
var gesture=0.0
var active=-1

func row():
	if not g.buildings.has("field"): return -1
	var field=g.buildings.field
	var local=field.to_local(g.hero.position)
	if maxf(absf(local.x),absf(local.z))>2.45 or not g.clear_path(g.hero.position,field.position): return -1
	var aim=field.to_local(g.hero.position-g.hero.basis.z*.95)
	return clampi(roundi(aim.x/.55)+2,0,4)

func prompt(i):
	var e=g.economy.data
	var phase=int(e.rows[i])
	if e.farmer: return g.village.JOBS.field[0]+" pracuje   •   E  Zarządzaj polem"
	return "Rząd %d   /   "%(i+1)+("Zbiór za %d s"%ceili(e.growth[i]) if phase==3 else "E  "+TASK[phase])+"    •    X  Pole"

func refresh(dt):
	gesture=maxf(0,gesture-dt)
	if not g.buildings.has("field"): return
	var site=g.buildings.field
	var e=g.economy.data
	active=row() if not e.farmer and not g.modal and g.builder.kind=="" else -1
	for i in 5:
		var phase=int(e.rows[i])
		var plant=site.get_node("Plants").get_child(i)
		plant.visible=phase>=2
		plant.scale.y=(.12 if phase==2 else .2+.8*(1.0-e.growth[i]/g.economy.GROW)) if phase!=4 else 1.0
		site.get_node("Soil"+str(i)).material_override=A.material("c79f58" if active==i else ["816445","61422f","674635","46332a","513b2b"][phase])

func tend(i):
	var e=g.economy.data
	if not e.field or i<0 or i>4 or row()<0: return "Podejdź do pola."
	if e.farmer: return "Najpierw wyłącz pracę Mai."
	if gesture>0 and not g.modal: return ""
	var message=""
	match int(e.rows[i]):
		0:
			e.rows[i]=1
			message="Ziemia przygotowana"
		1:
			e.rows[i]=2
			message="Zasiano zboże"
		2:
			if g.inv.count("water")>0: g.inv.bag.water-=1
			elif g.inv.stored(g,"water")>0: g.inv.chest.water-=1
			else: return "Brak wody • skorzystaj ze studni lub filtra."
			e.rows[i]=3
			e.growth[i]=g.economy.GROW
			message="Podlano"
		3: return "Zbiór za %d s"%ceili(e.growth[i])
		4:
			var n=g.economy.yield_size()
			if e.crops+n>40: return "Brakuje miejsca w spichlerzu."
			e.crops+=n
			e.rows[i]=0
			message="+%d zboża w spichlerzu"%n
	if not g.modal: gesture=.38
	refresh(0)
	g.save_game()
	return "Rząd %d • "%(i+1)+message

func toggle():
	var e=g.economy.data
	if not e.field: return "Najpierw postaw pole."
	e.farmer=not e.farmer
	g.save_game()
	return g.village.JOBS.field[0]+" zajmie się polem." if e.farmer else "Możesz samodzielnie uprawiać pole."

func place():
	if not g.near_base(): return ""
	var local=g.base.to_local(g.hero.position)
	if local.distance_to(Vector3(1.95,0,.7))<1.24: return "Skrzynia rodu"
	if local.distance_to(Vector3(0,0,2.3))<1.52: return "Ognisko"
	return "Namiot"

func camp_action(key):
	if not g.near_base(): return
	var e=g.economy.data
	match key:
		KEY_1,KEY_2,KEY_3:
			g.command(KEY_ESCAPE)
			g.command(KEY_I)
			g.pack_ui.page([2,1,3][key-KEY_1])
			return
		KEY_4:
			if e.meat<1 or e.wood<1: g.notify("Potrzebujesz mięsa i drewna w schowku.")
			elif e.food>=40: g.notify("Spiżarnia pełna.")
			elif g.clock<e.fire_ready: g.notify("Ognisko • poczekaj %d s"%ceili(e.fire_ready-g.clock))
			else:
				g.economy._smoke()
				e.fire_ready=g.clock+45
				g.notify("Na ognisku przygotowano 1 rację.")
		KEY_5:
			if e.food<1: g.notify("Brak racji w spiżarni.")
			elif g.hunger>=100: g.notify("Postać jest najedzona.")
			else:
				e.food-=1
				g.hunger=minf(100,g.hunger+65)
				g.notify("Zjedzono rację.")
		KEY_6:
			if g.bite>0 or g.inv.bleeding: g.notify("Najpierw zajmij się ranami.")
			elif g.clock<e.rest_ready: g.notify("Odpoczynek za %d s"%ceili(e.rest_ready-g.clock))
			elif g.stamina>=100 and g.hp>=100: g.notify("Postać jest wypoczęta.")
			elif e.food<1: g.notify("Odpoczynek wymaga 1 racji.")
			else:
				e.food-=1
				g.stamina=100
				g.winded=false
				g.hp=minf(100,g.hp+15)
				e.rest_ready=g.clock+90
				g.notify("Odpoczynek • +15 HP i pełna kondycja.")
		KEY_7:
			if e.crops<2: g.notify("Brak 2 zboża w spichlerzu.")
			elif e.food>=40: g.notify("Spiżarnia pełna.")
			else:
				e.crops-=2
				e.food+=1
				g.notify("Z dwóch porcji zboża ugotowano kaszę.")
		KEY_8:
			g.command(KEY_ESCAPE)
			g.command(KEY_B)
			return
		KEY_9:
			g.command(KEY_G)
			return
	g.save_game()
