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
var view=2
var grip:Node3D
var sights=preload("res://sights.gd").new()
var stride=0.0
var moving=false
var swing_length=.48
var yaw=0.0
var pitch=-.085
var hunger=100.0
var thirst=100.0
var hp=100.0
var clock=0.0
var autosave=0.0
var inv=preload("res://inventory.gd").new()
var pack_ui=preload("res://pack_ui.gd").new()
var stamina=100.0
var winded=false
var walls=[]
var buildings={}
var cars=[Vector3(-10,0,-9),Vector3(14,0,-3)]
var refill=[0.0,0.0]
var stash:int:
	get: return int(economy.data.wood)
	set(value): economy.data.wood=value
var wood:int:
	get: return inv.count("wood")
	set(value): inv.bag.wood=value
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
	cam.fov=71
	cam.near=.025
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("51718b")
	sky.sky_horizon_color=Color("e5c597")
	sky.ground_horizon_color=sky.sky_horizon_color
	env.sky.sky_material=sky
	env.fog_enabled=true
	env.fog_light_color=Color("b8b7a5")
	env.fog_density=.018
	sun.light_color=Color("ffdfab")
	sun.light_energy=1.18
	sun.rotation_degrees=Vector3(-32,-127,0)
	hero=Art.person(self,"ffb43e")
	axe=Art.hatchet(hero.get_node("Right"))
	axe.position=Vector3(0,-.58,-.16)
	axe.rotation.x=-1.24
	grip=Art.hands(cam)
	add_child(sights)
	sights.game=self
	sights.size=Vector2(1280,720)
	sights.mouse_filter=Control.MOUSE_FILTER_IGNORE
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	for i in 95:
		var p=Vector3(randf_range(-24,24),0,randf_range(-24,24))
		if i<3: p=[Vector3(-2,0,0),Vector3(4,0,2),Vector3(3,0,-3)][i]
		elif p.length()<6 or abs(p.z+6)<2: continue
		var tree=Node3D.new()
		add_child(tree)
		trees.append(tree)
		tree.position=p
		Art.block(tree,Vector3.UP*1.35,Vector3(.36,2.7,.36),"583c2e")
		for j in 3:
			Art.block(tree,Vector3.UP*(2.5+j*.9),Vector3(2.45-j*.46,2,1),["23483c","326048","457558"][j],true)
		tree.scale*=randf_range(.83,1.6)
	Art.outskirts(self)
	for label in [hud,hint,info]:
		add_child(label)
		var bg=StyleBoxFlat.new()
		bg.bg_color=Color("122022ed")
		bg.set_content_margin_all(13)
		label.add_theme_stylebox_override("normal",bg)
		label.add_theme_font_size_override("font_size",19)
		label.add_theme_color_override("font_color",Color("fff1cb"))
	hud.position=Vector2(22,20)
	hint.position=Vector2(382,649)
	hint.add_theme_font_size_override("font_size",16)
	info.position=Vector2(230,144)
	info.visible=false
	add_child(pack_ui)
	pack_ui.game=self
	pack_ui.size=Vector2(1280,720)
	pack_ui.visible=false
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
	file.store_string(JSON.stringify({"version":3,"inventory":inv.serialize(),"core":legacy,"economy":economy.data,
		"family":family.data,"time":Time.get_unix_time_from_system(),"walls":positions,
		"stats":[hp,hunger,thirst,inv.count("water"),inv.count("scrap"),inv.count("bandage"),clock,refill]}))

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
	if inside_house(hero.position): hero.position.z+=5
	if record is Dictionary:
		economy.data.merge(record.economy,true)
		family.data.merge(record.family,true)
		var v=record.stats
		hp=v[0]
		hunger=v[1]
		thirst=v[2]
		if record.has("inventory"):
			inv.restore(record.inventory)
		else:
			inv.bag.water=int(v[3])
			inv.bag.scrap=int(v[4])
			inv.bag.bandage=int(v[5])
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
	if not modal and not dead and e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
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
			inv.bag={"water":2,"bandage":1}
			stamina=100
			winded=false
			hero.get_node("Left").visible=true
			hero.position=base.position if base else Vector3.ZERO
			for z in enemies:
				if z.position.distance_to(hero.position)<6: z.position=Vector3(-21,0,-20)
			save_game()
		return
	if key==KEY_ESCAPE:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if modal else Input.MOUSE_MODE_VISIBLE
		modal=0
		pack_ui.hide()
		return
	if key in [KEY_G,KEY_I,KEY_M,KEY_P,KEY_H]:
		if key==KEY_G and not near_base():
			notify("Podejdź do obozu. Budowa obozu wymaga 6 drewna.")
			return
		modal=0 if modal==key else key
		if modal==KEY_I:
			pack_ui.open()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		else:
			pack_ui.hide()
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		return
	if modal in [0,KEY_I] and key>=KEY_1 and key<=KEY_4:
		var id=["water","food","bandage","kit"][key-KEY_1]
		var msg=inv.use(self,id)
		if modal:
			pack_ui.note=msg
			pack_ui.queue_redraw()
		else: notify(msg)
		save_game()
		return
	if modal:
		if key>=KEY_1 and key<=KEY_6:
			match modal:
				KEY_G:
					notify(economy.act(key))
					refresh_buildings()
				KEY_P: notify(family.act(key))
			save_game()
		return
	match key:
		KEY_V:
			view=1 if view==2 else 2
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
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
					var loot={"scrap":3,"cloth":2,"water":1} if i==0 else {"scrap":2,"cloth":3,"food":1}
					if not inv.receive(loot):
						notify("Za ciężko. Odłóż drewno w obozie klawiszem Q.")
						return
					refill[i]=clock+120
					notify("Wrak • 3 złomu, 2 tkaniny, woda" if i==0 else "Wrak • 2 złomu, 3 tkaniny, racja")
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
			notify(inv.transfer(self,"wood",false))
		KEY_X:
			if bite>0:
				bite=0
				hp=maxf(1,hp-20)
				inv.bleeding=true
				hero.get_node("Left").visible=false
		_: return
	save_game()

func die():
	dead=true
	inv.bag.clear()
	inv.equipped.clear()
	inv.bleeding=false
	modal=0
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
	axe.rotation.y=sin(PI*swing/swing_length)*1.3
	if (Input.is_key_pressed(KEY_SPACE) or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED)) and swing<=0:
		swing=.48 if hero.get_node("Left").visible else .85
		swing_length=swing
		var victim:Node3D
		var radius=2.55
		for z in enemies:
			var dist=hero.position.distance_to(z.position)
			if dist<radius and (dist<.25 or (-hero.basis.z).dot(hero.position.direction_to(z.position))>.35):
				victim=z
				radius=dist
		if victim:
			victim.set_meta("hp",victim.get_meta("hp")-(2 if inv.equipped.has("blade") else 1))
			victim.position+=(victim.position-hero.position).normalized()*.9
			if victim.get_meta("hp")<=0:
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
				hp=maxf(1,hp-(3 if inv.equipped.has("vest") else 15))
				save_game()
			else:
				die()
				return
	if bite>0:
		bite-=dt
		if bite<=0: die()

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
		if inv.bleeding: hp-=dt*.8
		if hp<=0 or family.expired():
			die()
			return
		autosave+=dt
		if autosave>10:
			save_game()
			autosave=0
		var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
		moving=dir.length_squared()>0
		if stamina>=25: winded=false
		var sprint=moving and Input.is_key_pressed(KEY_SHIFT) and not winded
		stamina=clampf(stamina+dt*((-12 if inv.equipped.has("boots") else -20) if sprint else 13),0,100)
		if stamina<=0: winded=true
		if moving: stride+=dt*(14 if sprint else 10)
		dir=dir.rotated(Vector3.UP,yaw)
		var next=hero.position.move_toward((hero.position+dir).clamp(Vector3(-24,0,-24),Vector3(24,0,24)),dt*(7.5 if sprint else 5.0)*family.speed_bonus())
		if not inside_house(Vector3(next.x,0,hero.position.z)): hero.position.x=next.x
		if not inside_house(Vector3(hero.position.x,0,next.z)): hero.position.z=next.z
		hero.rotation.y=yaw
		cooldown-=dt
		if Input.is_key_pressed(KEY_E) and cooldown<=0 and nearest_tree(hero.position).position.distance_to(hero.position)<2.7:
			if not inv.receive({"wood":1}): notify("Pełny plecak • Q przy obozie odkłada drewno")
			cooldown=.65 if hero.get_node("Left").visible else 1.2
		work(dt)
		fight(dt)
		wave-=dt
		if wave<=0 and enemies.size()<10:
			spawn(hero.position+Vector3.RIGHT.rotated(Vector3.UP,randf()*TAU)*10)
			wave=30
	update_view()

func update_view():
	var step=sin(stride) if moving else 0.0
	var hit=sin(PI*swing/swing_length)
	var first=view==2
	hero.get_node("Bag").visible=inv.equipped.has("pack")
	hero.get_node("Vest").visible=inv.equipped.has("vest")
	axe.scale=Vector3.ONE*(1.16 if inv.equipped.has("blade") else 1.0)
	grip.get_node("Hatchet").scale=axe.scale
	var eye=hero.position+Vector3.UP*1.61
	cam.rotation=Vector3(pitch if first else pitch-.115,yaw,0)
	cam.position=eye+Vector3.UP*absf(step)*.024
	if not first:
		# Retreat along the shoulder ray until scenery would hide the avatar.
		var offset=cam.basis*Vector3(.78,.28,3.55)
		for i in range(1,17):
			var p=eye+offset*i/16.0
			if obstructed(p): break
			cam.position=p
	hero.visible=not first and cam.position.distance_to(eye)>.62
	grip.visible=not hero.visible
	grip.position=Vector3(.29+step*.009-hit*.31,-.224+absf(step)*.012+hit*.05,-.51-hit*.16)
	grip.rotation=Vector3(-hit*.89,-hit*.34,-.24+hit*.75)
	hero.get_node("LegL").rotation.x=step*.55
	hero.get_node("LegR").rotation.x=-step*.55
	hero.get_node("Left").rotation.x=.12-step*.34
	hero.get_node("Right").rotation.x=.32+step*.16+hit*1.25
	for z in enemies:
		var shuffle=sin(clock*5+z.get_index())*.27
		z.get_node("LegL").rotation.x=shuffle
		z.get_node("LegR").rotation.x=-shuffle
	sights.queue_redraw()
	var hour=fmod(8+clock/75,24)
	cam.environment.ambient_light_energy=.55 if hour>=6 and hour<21 else .28
	hud.text=" %02d:%02d    /    %s     •     Drewno %d     Obóz %d     Kapsle %d "%[int(hour),int(fmod(hour,1)*60),"FPP" if first else "TPP",wood,stash,economy.data.caps]
	hint.position=Vector2(22,614) if modal or dead else Vector2(382,649)
	var task="Przytrzymaj E przy sośnie  •  Zbierz 6 drewna  •  B  Rozbij obóz"
	if base:
		task="Do obozu  %d m    •    %s"%[hero.position.distance_to(base.position),direction()]
		if near_base(): task="F  Lena (%s)     Q  Odłóż drewno     T  Pobierz     G  Produkcja"%("drwal" if job else "czeka")
	if not hero.get_node("Left").visible: task+="    /    Brak ręki"
	if ttl>0: task=toast
	for i in cars.size():
		if ttl<=0 and hero.position.distance_to(cars[i])<3:
			task="L   Przeszukaj wrak" if clock>=refill[i] else "Wrak • kolejne zapasy za %d s"%ceili(refill[i]-clock)
	if inv.bleeding: task="KRWAWIENIE    •    3  Bandaż     4  Apteczka"
	if bite>0: task="UGRYZIENIE   %d s     •     X  Amputacja lewej ręki     •     Kolejne ugryzienie jest śmiertelne"%ceili(bite)
	hint.text=task+"\nLPM  Atak    V  Kamera    I  Plecak    M  Mapa    P  Ród    H  Pomoc"
	if dead: hint.text="ŚMIERĆ    /    Plecak utracony, schowek ocalał.
R  Następca lub nowa postać"
	atlas.visible=modal==KEY_M
	info.visible=modal!=0 and not atlas.visible and modal!=KEY_I
	match modal:
		KEY_H: info.text="STEROWANIE     /     "+net.status()+"\n\nShift   Sprint     WASD   Ruch       Mysz   Rozglądanie       V   FPP / TPP\nLPM lub spacja   Atak przed siebie      X   Amputacja\nE   Drewno      L   Wrak      B   Obóz      C   Palisada\nF   Praca Leny      Q / T   Odłóż / pobierz drewno\nI   Plecak      G   Produkcja      P   Ród      M   Mapa\nF7   Host      J   Dołącz      F9   Rozłącz\nEsc   Powrót   •   Kliknij okno, aby przejąć mysz"
		KEY_M:
			atlas.queue_redraw()
			hint.text="MAPA    •    Żółty punkt to Ty, turkusowy okrąg to obóz, czerwone punkty to zombie.
Brązowe prostokąty oznaczają wraki.     M  Powrót"
		KEY_G: info.text=economy.panel()
		KEY_P: info.text=family.panel()
	if modal and ttl>0: hint.text=toast+"\nEsc  Powrót do gry"
	if modal and bite>0: hint.text="Pauza. Zamknij panel i naciśnij X, aby zatrzymać zakażenie."

func direction():
	var d=(base.position-hero.position).rotated(Vector3.UP,-yaw)
	return ["Przed tobą","W prawo","Z tyłu","W lewo"][posmod(roundi(atan2(d.x,-d.z)/(PI/2)),4)]

func inside_house(p:Vector3):
	for house in [Vector3(-11,0,-15),Vector3(5,0,-14),Vector3(17,0,-18)]:
		if absf(p.x-house.x)<3.3 and absf(p.z-house.z)<2.35: return true
	return false

func obstructed(p:Vector3):
	if p.y<.24: return true
	for t in trees:
		if absf(p.x-t.position.x)<.42 and absf(p.z-t.position.z)<.42: return true
	for house in [Vector3(-11,0,-15),Vector3(5,0,-14),Vector3(17,0,-18)]:
		if absf(p.x-house.x)<3.3 and absf(p.z-house.z)<2.35 and p.y<4: return true
	if base and p.distance_to(base.position+Vector3(0,1,-1.6))<1.46: return true
	if buildings.has("smokehouse") and p.distance_to(buildings.smokehouse.position+Vector3.UP)<1.76: return true
	return false
