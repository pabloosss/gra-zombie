extends Node3D
const Art=preload("res://art.gd")
const SAVE="user://camp-v1.json"
var hero:Node3D
var worker:Node3D
var base:Node3D
var cam=Camera3D.new()
var hud=Label.new()
var hint=Label.new()
var enemies:Array[Node3D]=[]
var trees:Array[Node3D]=[]
const Structures=preload("res://structures.gd")
var economy=preload("res://economy.gd").new()
var family=preload("res://family.gd").new()
var net=preload("res://network.gd").new()
var atlas=preload("res://atlas.gd").new()
var info=Label.new()
var modal=0
var toast=""
var ttl=0.0
var view=0
var yaw=0.0
var pitch=-.17
var hunger=100.0
var thirst=100.0
var hp=100.0
var clock=0.0
var autosave=0.0
var bottles=2
var scrap=0
var bandages=1
var walls=[]
var buildings={}
var cars=[Vector3(-10,0,-9),Vector3(14,0,-3)]
var refill=[0.0,0.0]
var stash:int:
	get: return int(economy.data.wood)
	set(value): economy.data.wood=value
var wood=0
var job=false
var cargo=false
var bite=0.0
var dead=false
var cooldown=0.0
var swing=0.0
var harvest=0.0
var wave=35.0
var axe:Node3D
var save_path=SAVE

func _ready():
	net.name="Network"
	add_child(net)
	add_child(atlas)
	atlas.world=self
	atlas.position=Vector2(380,98)
	atlas.visible=false
	seed(1407)
	Art.landscape(self)
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-52,-35,0)
	sun.shadow_enabled=true
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dfecff")
	env.ambient_light_energy=.55
	add_child(cam)
	cam.environment=env
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=17
	cam.rotation_degrees.x=-53
	hero=Art.person(self,"ffb43e")
	axe=Art.block(hero,Vector3(.58,1,-.55),Vector3(.09,.1,1.3),"66422d")
	Art.block(axe,Vector3(0,0,-.55),Vector3(.46,.13,.27),"ccd5cf")
	for i in 95:
		var p=Vector3(randf_range(-24,24),0,randf_range(-24,24))
		if i<3: p=[Vector3(-2,0,0),Vector3(4,0,2),Vector3(1,0,-3)][i]
		elif p.length()<6 or abs(p.z+6)<2: continue
		var tree=Node3D.new()
		add_child(tree)
		trees.append(tree)
		tree.position=p
		Art.block(tree,Vector3.UP*.8,Vector3(.4,1.6,.4),"583c2e")
		for j in 3:
			Art.block(tree,Vector3.UP*(1.55+j*.76),Vector3(2.45-j*.46,2,1),["23483c","326048","457558"][j],true)
	for label in [hud,hint,info]:
		add_child(label)
		var bg=StyleBoxFlat.new()
		bg.bg_color=Color("122022ed")
		bg.set_content_margin_all(13)
		label.add_theme_stylebox_override("normal",bg)
		label.add_theme_font_size_override("font_size",19)
		label.add_theme_color_override("font_color",Color("fff1cb"))
	hud.position=Vector2(22,20)
	hint.position=Vector2(22,603)
	info.position=Vector2(230,144)
	info.visible=false
	restore()
	for p in [Vector3(10,0,-7),Vector3(-14,0,9),Vector3(19,0,15)]:
		spawn(p)
	update_view()

func spawn(p:Vector3):
	var z=Art.person(self,"87373a",true)
	z.position=p
	z.set_meta("hp",2)
	enemies.append(z)

func build(p:Vector3):
	base=Node3D.new()
	add_child(base)
	base.position=p
	Art.camp(base)
	base.get_child(0).position.z=-1.6
	base.get_child(1).position.z=-1.6
	worker=Art.person(self,"419fa4")
	worker.position=p+Vector3.RIGHT*2

func save_game():
	var file=FileAccess.open(save_path,FileAccess.WRITE)
	if not file: return
	var p=base.position if base else Vector3.ZERO
	var legacy=[base!=null,p.x,p.z,stash,job,dead,bite,hero.get_node("Left").visible,wood,hero.position.x,hero.position.z]
	var positions=[]
	for w in walls: positions.append([w.position.x,w.position.z])
	file.store_string(JSON.stringify({"version":2,"core":legacy,"economy":economy.data,
		"family":family.data,"time":Time.get_unix_time_from_system(),"walls":positions,
		"stats":[hp,hunger,thirst,bottles,scrap,bandages,clock,refill]}))

func restore():
	if not FileAccess.file_exists(save_path): return
	var record=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	var a=record.get("core") if record is Dictionary else record
	if not a is Array or a.size()!=11: return
	if a[0]: build(Vector3(a[1],0,a[2]))
	stash=int(a[3])
	job=a[4]
	dead=a[5]
	bite=a[6]
	hero.get_node("Left").visible=a[7]
	wood=int(a[8])
	hero.position=Vector3(a[9],0,a[10])
	if record is Dictionary:
		economy.data.merge(record.economy,true)
		family.data.merge(record.family,true)
		var v=record.stats
		hp=v[0]
		hunger=v[1]
		thirst=v[2]
		bottles=int(v[3])
		scrap=int(v[4])
		bandages=int(v[5])
		clock=v[6]
		refill=v[7]
		for pt in record.walls:
			walls.append(Structures.build(self,"wall",Vector3(pt[0],0,pt[1])))
		var elapsed=maxf(0,Time.get_unix_time_from_system()-record.time)
		if not dead:
			family.tick(elapsed)
			if family.expired(): die()
		if base:
			if job: stash+=mini(maxi(0,100-stash),int(elapsed/10))
			economy.tick(minf(elapsed,86400))
		clock+=elapsed
		if elapsed>60: notify("Powrót po %d min  •  Wiek i produkcja zaktualizowane"%int(elapsed/60))
		refresh_buildings()
		save_game()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and hero: save_game()

func near_base():
	return base and hero.position.distance_to(base.position)<3.8

func nearest_tree(p:Vector3)->Node3D:
	var best=trees[0]
	for t in trees:
		if p.distance_squared_to(t.position)<p.distance_squared_to(best.position): best=t
	return best

func _unhandled_key_input(e:InputEvent):
	if not e.is_pressed() or e.is_echo(): return
	command(e.keycode)

func _input(e):
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw-=e.relative.x*.003
		pitch=clampf(pitch-e.relative.y*.003,-.9,.45)
	if e is InputEventMouseButton and e.pressed and view and not modal:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func notify(message):
	toast=message
	ttl=3.0

func refresh_buildings():
	if not base: return
	var offsets={"field":Vector3(-4,0,0),"pen":Vector3(4,0,0),"smokehouse":Vector3(0,0,-5)}
	for k in offsets:
		if economy.data[k] and not buildings.has(k):
			var p=base.position+offsets[k]
			if abs(p.x)>24 or abs(p.z)>24: p=base.position-offsets[k]
			buildings[k]=Structures.build(self,k,p)

func command(key):
	if dead:
		if key==KEY_R:
			dead=false
			notify(family.successor())
			hp=100
			hunger=100
			thirst=100
			bottles=2
			bandages=1
			hero.get_node("Left").visible=true
			hero.position=base.position if base else Vector3.ZERO
			for z in enemies:
				if z.position.distance_to(hero.position)<6: z.position=Vector3(-21,0,-20)
			save_game()
		return
	if key==KEY_ESCAPE:
		modal=0
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		return
	if key in [KEY_G,KEY_I,KEY_M,KEY_P]:
		if key==KEY_G and not near_base():
			notify("Podejdź do obozu. Budowa obozu wymaga 6 drewna.")
			return
		modal=0 if modal==key else key
		return
	if modal:
		if key>=KEY_1 and key<=KEY_6:
			match modal:
				KEY_G:
					notify(economy.act(key))
					refresh_buildings()
				KEY_P: notify(family.act(key))
				KEY_I: supplies(key)
			save_game()
		return
	match key:
		KEY_V:
			view=(view+1)%3
			if not view: yaw=0
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if view else Input.MOUSE_MODE_VISIBLE
		KEY_F7: notify(net.host())
		KEY_F9: net.leave()
		KEY_J:
			var ip=DisplayServer.clipboard_get().strip_edges()
			if ip.is_valid_ip_address(): notify(net.join(ip))
			else: notify("Skopiuj adres IP hosta do schowka.")
		KEY_C:
			if wood>=3:
				wood-=3
				walls.append(Structures.build(self,"wall",hero.position-hero.basis.z*1.6))
			else: notify("Palisada wymaga 3 drewna")
		KEY_L:
			for i in cars.size():
				if hero.position.distance_to(cars[i])<3 and clock>=refill[i]:
					refill[i]=clock+120
					scrap+=2
					bottles+=1
					notify("Z wraku  +2 złomu   +1 woda")
					save_game()
					return
			notify("Podejdź do wraku. Zapasy odnawiają się co 120 s.")
		KEY_B:
			if not base and wood>=6:
				wood-=6
				build(hero.position)
		KEY_F:
			if near_base(): job=not job
		KEY_Q:
			if near_base():
				stash+=wood
				wood=0
		KEY_T:
			if near_base() and stash>0:
				stash-=1
				wood+=1
		KEY_X:
			if bite>0:
				bite=0
				hp=maxf(1,hp-35)
				hero.get_node("Left").visible=false
		_: return
	save_game()

func die():
	dead=true
	scrap=0
	modal=0
	wood=0
	bite=0
	save_game()

func walk(actor:Node3D,target:Vector3,step:float):
	if actor.position.distance_to(target)<.01: return
	actor.look_at(target)
	actor.position=actor.position.move_toward(target,step)

func work(dt):
	if not job or stash>=100: return
	var goal=base.position+Vector3.RIGHT*2 if cargo else nearest_tree(base.position).position
	walk(worker,goal,dt*2.6)
	if worker.position.distance_to(goal)<.3:
		harvest+=dt
		if harvest>=1.8:
			harvest=0
			if cargo:
				stash+=1
				save_game()
			cargo=not cargo

func fight(dt):
	swing=maxf(0,swing-dt)
	axe.rotation.y=sin(swing*7)*1.3
	if Input.is_key_pressed(KEY_SPACE) and swing<=0:
		swing=.48 if hero.get_node("Left").visible else .85
		var victim:Node3D
		var radius=2.55
		for z in enemies:
			var dist=hero.position.distance_to(z.position)
			if dist<radius:
				victim=z
				radius=dist
		if victim:
			walk(hero,victim.position,0)
			victim.set_meta("hp",victim.get_meta("hp")-1)
			victim.position+=(victim.position-hero.position).normalized()*.9
			if victim.get_meta("hp")==0:
				enemies.erase(victim)
				victim.queue_free()
	for z in enemies:
		var dist=z.position.distance_to(hero.position)
		if dist>1 and dist<22:
			var speed=.81
			for wall in walls:
				var delta=z.position-wall.position
				if abs(delta.x)<1.4 and abs(delta.z)<.65: speed=.09
			walk(z,hero.position,dt*speed)
		if dist<=1 and bite==0:
			if hero.get_node("Left").visible:
				bite=18
				save_game()
			else:
				die()
				return
	if bite>0:
		bite-=dt
		if bite<=0: die()

func supplies(key):
	match key:
		KEY_1:
			if bottles>0 and thirst<100:
				bottles-=1
				thirst=minf(100,thirst+60)
			else: notify("Brak wody lub pragnienie zaspokojone")
		KEY_2:
			if near_base() and economy.data.food>=1 and hunger<100:
				economy.data.food-=1
				hunger=minf(100,hunger+65)
			else: notify("Podejdź do obozu z zapasem racji. Możesz jeść, gdy sytość spadnie.")
		KEY_3:
			if bandages>0 and hp<100:
				bandages-=1
				hp=minf(100,hp+25)
			else: notify("Brak bandaży lub pełne zdrowie")
		KEY_4:
			if scrap>=2 and wood>=1:
				scrap-=2
				wood-=1
				bandages+=1
			else: notify("Potrzebujesz 2 złomu i 1 drewna")

func _physics_process(dt):
	ttl-=dt
	net.sync(hero.position,hero.rotation.y,not dead)
	if modal:
		update_view()
		return
	if not dead:
		clock+=dt
		family.tick(dt)
		if base: economy.tick(dt)
		hunger=maxf(0,hunger-dt*.17)
		thirst=maxf(0,thirst-dt*.23)
		if hunger<=0 or thirst<=0: hp-=dt*1.5
		if hp<=0 or family.expired():
			die()
			return
		autosave+=dt
		if autosave>10:
			save_game()
			autosave=0
		var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
		if view: dir=dir.rotated(Vector3.UP,yaw)
		walk(hero,(hero.position+dir).clamp(Vector3(-24,0,-24),Vector3(24,0,24)),dt*5*family.speed_bonus())
		if view: hero.rotation.y=yaw
		cooldown-=dt
		if Input.is_key_pressed(KEY_E) and cooldown<=0 and nearest_tree(hero.position).position.distance_to(hero.position)<2.7:
			wood+=1
			cooldown=.65 if hero.get_node("Left").visible else 1.2
		work(dt)
		fight(dt)
		wave-=dt
		if wave<=0 and enemies.size()<10:
			spawn(hero.position+Vector3.RIGHT.rotated(Vector3.UP,randf()*TAU)*10)
			wave=30
	update_view()

func update_view():
	hero.visible=view!=2
	if view:
		cam.projection=Camera3D.PROJECTION_PERSPECTIVE
		cam.rotation=Vector3(pitch if view==2 else pitch-.22,yaw,0)
		cam.position=hero.position+Vector3.UP*1.62
		if view==1: cam.position+=cam.basis.z*4.2
	else:
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		cam.rotation_degrees=Vector3(-53,0,0)
		cam.position=hero.position+Vector3(0,18,13.56)
	for t in trees:
		var d=t.position-hero.position
		t.visible=view!=0 or not(abs(d.x)<1.15 and d.z>.25 and d.z<3)
	var hour=fmod(8+clock/75,24)
	cam.environment.ambient_light_energy=.55 if hour>=6 and hour<21 else .28
	hud.text="DORZECZE    /    %02d:%02d     HP %d     Sytość %d     Woda %d     Drewno %d     Obóz %d     Kapsle %d"%[int(hour),int(fmod(hour,1)*60),ceili(hp),ceili(hunger),ceili(thirst),wood,stash,economy.data.caps]
	var task="Przytrzymaj E przy sośnie  •  Zbierz 6 drewna  •  B  Rozbij obóz"
	if base:
		task="Do obozu  %d m    •    Kierunek  %s (widok z góry)"%[hero.position.distance_to(base.position),direction()]
		if near_base(): task="F  Lena (%s)     Q  Odłóż drewno     T  Pobierz     G  Produkcja"%("drwal" if job else "czeka")
	if not hero.get_node("Left").visible: task+="    /    Brak ręki"
	if ttl>0: task=toast
	if bite>0: task="UGRYZIENIE   %d s     •     X  Amputacja lewej ręki     •     Kolejne ugryzienie jest śmiertelne"%ceili(bite)
	hint.text=task+"
WASD  Ruch     SPACJA  Atak     E  Drewno     C  Palisada     L  Wrak     V  Kamera
I  Plecak     P  Ród     M  Mapa     G  Osada     Esc  Zamknij panel     "+net.status()
	if dead: hint.text="ŚMIERĆ    /    Plecak utracony, schowek ocalał.
R  Następca lub nowa postać"
	atlas.visible=modal==KEY_M
	info.visible=modal!=0 and not atlas.visible
	match modal:
		KEY_M:
			atlas.queue_redraw()
			hint.text="MAPA    •    Żółty punkt to Ty, turkusowy okrąg to obóz, czerwone punkty to zombie.
Brązowe prostokąty oznaczają wraki.     M  Powrót"
		KEY_G: info.text=economy.panel()
		KEY_P: info.text=family.panel()
		KEY_I: info.text="PLECAK     /     Zapasy i leczenie

1   Pij wodę  ×%d
2   Zjedz rację w obozie  ×%d
3   Bandaż  ×%d    +25 HP
4   Wykonaj opatrunek   (2 złomu i 1 drewna)

Złom %d    Drewno %d    Wiek %d lat
Zamknij panel. F7  Host LAN     J  IP ze schowka     F9  Rozłącz"%[bottles,economy.data.food,bandages,scrap,wood,family.data.age]
	if modal and ttl>0: hint.text=toast+"\nEsc  Powrót do gry"
	if modal and bite>0: hint.text="Pauza. Zamknij panel i naciśnij X, aby zatrzymać zakażenie."

func direction():
	var d=base.position-hero.position
	return ("W" if d.z< -1 else ("S" if d.z>1 else ""))+("A" if d.x< -1 else ("D" if d.x>1 else ""))
