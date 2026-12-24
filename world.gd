extends Node3D
const Art=preload("res://art.gd")
const SAVE="user://camp-v1.json"
var hero:Node3D
var wildlife=preload("res://wildlife.gd").new()
var interact=preload("res://interactions.gd").new()
var encounters=preload("res://encounters.gd").new()
var farm=preload("res://homestead.gd").new()
var life=preload("res://life.gd").new()
var community=preload("res://community.gd").new()
var village=preload("res://village.gd").new()
var worker:Node3D
var base:Node3D
var cam=Camera3D.new()
var hint=Label.new()
var enemies:Array[Node3D]=[]
var forest=preload("res://forest.gd").new()
var treatment=preload("res://treatment.gd").new()
var trees:Array[Node3D]=[]
const Structures=preload("res://structures.gd")
var economy=preload("res://economy.gd").new()
var family=preload("res://family.gd").new()
var net=preload("res://network.gd").new()
var atlas=preload("res://atlas.gd").new()
var talk=preload("res://talk.gd").new()
var frontier=preload("res://frontier.gd").new()
var recruit=preload("res://recruitment.gd").new()
var survivors=preload("res://survivors.gd").new()
var watch=preload("res://watch.gd").new()
var council=preload("res://council.gd").new()
var info=Label.new()
var pause_menu=preload("res://pause_menu.gd").new()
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
var roadside=preload("res://roadside.gd").new()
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
var procedure=0.0
var procedure_cost=""
var record_stats={"kills":0,"shots":0,"distance":0.0,"seconds":0.0}
var dead=false
var cooldown=0.0
var swing=0.0
var flash_time=0.0
var harvest=0.0
var wave=35.0
var axe:Node3D
var writer=preload("res://save_writer.gd").new()
var save_path=SAVE
var showcase=false
var builder=preload("res://builder.gd").new()
var impact=preload("res://impact.gd").new()
var pending=false
var held=false
var buffer=0.0
var district=preload("res://district.gd").new()
var settlement=preload("res://settlement.gd").new()
var orders=preload("res://orders.gd").new()
var arsenal=preload("res://arsenal.gd").new()
var sidearm=false
var reserve=0
var magazine=0
var firing=false
var leg_lost=false
var prosthesis=false
var wound="ręka"
var gun:Node3D
var gun_tpp:Node3D
var sun=DirectionalLight3D.new()
var low=false
var noise_timer=0.0
var safe=35.0
var banner=Label.new()
var debug=false
var perf=Label.new()

func _ready():
	community.g=self
	orders.g=self
	arsenal.g=self
	life.g=self
	recruit.init(self)
	survivors.g=self
	interact.g=self
	encounters.g=self
	farm.g=self
	economy.world=self
	builder.g=self
	builder.home.g=self
	add_child(impact)
	net.name="Network"
	add_child(net)
	net.setup(self)
	settlement.setup(self)
	add_child(atlas)
	atlas.world=self
	atlas.size=Vector2(754,520)
	atlas.position=Vector2(263,95)
	atlas.visible=false
	seed(1407)
	Art.landscape(self)
	add_child(sun)
	sun.rotation_degrees=Vector3(-52,-35,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=27
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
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
	sky.sky_top_color=Color("388aca")
	sky.sky_horizon_color=Color("d4e9ec")
	sky.ground_horizon_color=sky.sky_horizon_color
	env.sky.sky_material=sky
	env.fog_enabled=true
	env.fog_light_color=Color("b8b7a5")
	env.fog_density=.009
	sun.light_color=Color("ffdfab")
	sun.light_energy=1.18
	sun.rotation_degrees=Vector3(-32,-127,0)
	hero=Art.person(self,"ffb43e")
	axe=Art.hatchet(hero.get_node("Right"))
	axe.position=Vector3(0,-.58,-.16)
	axe.rotation.x=-1.24
	grip=Art.hands(cam)
	gun=Art.pistol(grip)
	gun_tpp=Art.pistol(hero.get_node("Right"))
	gun_tpp.position=axe.position
	gun_tpp.rotation.x=-1.42
	add_child(sights)
	sights.game=self
	sights.size=Vector2(1280,720)
	sights.mouse_filter=Control.MOUSE_FILTER_IGNORE
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	for i in 405:
		var p=Vector3(randf_range(-24,24),0,randf_range(-24,24))
		if i>=95:
			p=Vector3(randf_range(-49,49),0,randf_range(-49,49))
			if maxf(absf(p.x),absf(p.z))<27 or absf(p.z+6)<2: continue
			var reserved=false
			for site in frontier.START:
				if absf(p.x-site.x)<3.3 and absf(p.z-site.z)<3.4: reserved=true
			if reserved: continue
		if i<3: p=[Vector3(-2,0,0),Vector3(4,0,2),Vector3(3,0,-3)][i]
		elif p.length()<6 or abs(p.z+6)<2: continue
		var indoor=false
		for center in district.HOUSES:
			if p.distance_to(center)<4.4: indoor=true
		if indoor: continue
		var tree=Node3D.new()
		add_child(tree)
		trees.append(tree)
		tree.position=p
		var scale_factor=randf_range(.83,1.6)
		Art.instance_at(p+Vector3.UP*1.35*scale_factor,Vector3(.36,2.7,.36)*scale_factor,"583c2e")
		for j in 3:
			var width=2.45-j*.46
			Art.instance_at(p+Vector3.UP*(2.5+j*.9)*scale_factor,Vector3(width,2,width)*scale_factor,["23483c","326048","457558"][j],true)
	Art.outskirts(self)
	Art.flush(self)
	forest.setup(self)
	treatment.setup(self)
	district.setup(self)
	village.setup(self)
	wildlife.setup(self)
	for label in [hint,info,banner,perf]:
		add_child(label)
		var bg=StyleBoxFlat.new()
		bg.bg_color=Color("122022ed")
		bg.set_content_margin_all(13)
		label.add_theme_stylebox_override("normal",bg)
		label.add_theme_font_size_override("font_size",19)
		label.add_theme_color_override("font_color",Color("fff1cb"))
	banner.position=Vector2(332,232)
	banner.custom_minimum_size=Vector2(616,148)
	banner.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size",22)
	perf.position=Vector2(24,93)
	perf.visible=false
	hint.position=Vector2(382,649)
	hint.add_theme_font_size_override("font_size",16)
	info.position=Vector2(150,106)
	info.add_theme_font_size_override("font_size",17)
	info.visible=false
	add_child(council)
	watch.g=self
	talk.g=self
	council.g=self
	council.size=Vector2(1280,720)
	council.hide()
	add_child(pack_ui)
	pack_ui.game=self
	pack_ui.size=Vector2(1280,720)
	pack_ui.visible=false
	add_child(pause_menu)
	pause_menu.g=self
	pause_menu.size=Vector2(1280,720)
	pause_menu.hide()
	showcase=get_tree().get_meta("village_demo",false)
	if showcase: preload("res://showcase.gd").populate(self)
	else: restore()
	roadside.setup(self)
	frontier.setup(self)
	recruit.setup()
	life.setup()
	if showcase:
		arsenal.acquire(1)
		arsenal.acquire(2)
	arsenal.refresh()
	if bite>0 or inv.bleeding: safe=0
	for p in [Vector3(10,0,-7),Vector3(-14,0,9),Vector3(19,0,15)]:
		spawn(p)
	update_view()

func spawn(p:Vector3):
	var z=Art.person(self,["9b3931","465c77","926341","57716b"][enemies.size()%4],true)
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
	village.camp()

func save_game():
	if showcase: return
	autosave=0
	var p=base.position if base else Vector3.ZERO
	var legacy=[base!=null,p.x,p.z,stash,job,dead,bite,hero.get_node("Left").visible,wood,hero.position.x,hero.position.z]
	var positions=[]
	for w in walls: positions.append([w.position.x,w.position.z,w.rotation.y,w.get_meta("strength",8)])
	writer.submit(save_path,JSON.stringify({"arsenal":arsenal.data,"life":life.data,"community":community.data,"recruitment":recruit.snapshot(),"residents":survivors.data,"frontier":frontier.snapshot(),"quests":talk.quests,"version":10,"roadside":roadside.ready,"camera":[pause_menu.sensitivity,cam.fov,pause_menu.sway],"protection":safe,"pin":[atlas.marker.x,atlas.marker.z] if atlas.marker!=null else [],"modules":builder.home.snapshot(),"cargo":cargo,"forest":forest.changes,"record_stats":record_stats,"layout":builder.snapshot(),"camp_yaw":base.rotation.y if base else 0,"settlement":settlement.data,"ready":district.ready_at,
		"gear":[sidearm,reserve,magazine,firing,leg_lost,prosthesis,wound,low],"inventory":inv.serialize(),"core":legacy,"economy":economy.data,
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
	if district.blocked(hero.position): hero.position.z+=3
	if record is Dictionary:
		var settings=record.get("camera",[100,71,true])
		pause_menu.sensitivity=clampi(settings[0],30,200)
		cam.fov=clampf(settings[1],55,95)
		pause_menu.sway=settings[2]
		safe=clampf(record.get("protection",safe),0,35)
		var pin=record.get("pin",[])
		if pin.size()==2: atlas.set_pin(Vector3(pin[0],0,pin[1]))
		frontier.restore(record.get("frontier",{}))
		talk.quests=record.get("quests",{})
		roadside.ready=record.get("roadside",{})
		cargo=record.get("cargo",false)
		record_stats.merge(record.get("record_stats",{}),true)
		economy.data.merge(record.economy,true)
		if economy.data.field and not record.economy.has("farmer"):
			economy.data.farmer=true
			economy.data.rows=[3,3,3,0,0]
			var progress=economy.data.time
			economy.data.growth=[20.0-progress,40.0-progress,60.0-progress,0.0,0.0]
			economy.data.next_row=3
		settlement.data.merge(record.get("settlement",{}),true)
		district.ready_at=record.get("ready",[0,0,0])
		while district.ready_at.size()<district.HOUSES.size(): district.ready_at.append(0)
		var gear=record.get("gear",[false,0,0,false,false,false,"ręka",true])
		arsenal.data.merge(record.get("arsenal",{}),true)
		sidearm=gear[0]
		reserve=int(gear[1])
		magazine=int(gear[2])
		firing=gear[3]
		leg_lost=gear[4]
		prosthesis=gear[5]
		wound=gear[6]
		low=gear[7]
		sun.shadow_enabled=not low
		family.data.merge(record.family,true)
		var v=record.stats
		hp=v[0]
		hunger=v[1]
		thirst=v[2]
		if record.has("inventory"):
			inv.restore(record.inventory)
			inv.rebuild_drops(self)
		else:
			inv.bag.water=int(v[3])
			inv.bag.scrap=int(v[4])
			inv.bag.bandage=int(v[5])
		clock=v[6]
		refill=v[7]
		if base: base.rotation.y=record.get("camp_yaw",0.0)
		builder.restore(record.get("layout",{}))
		builder.home.restore(record.get("modules",[]))
		for pt in record.walls:
			walls.append(Structures.build(self,"wall",Vector3(pt[0],0,pt[1])))
			if pt.size()>2: walls.back().rotation.y=pt[2]
			if pt.size()>3:
				walls.back().set_meta("strength",int(pt[3]))
				walls.back().scale.y=.68+.04*pt[3]
		survivors.data=record.get("residents",{})
		life.data.merge(record.get("life",{}),true)
		community.data.merge(record.get("community",{}),true)
		recruit.restore(record.get("recruitment",{}))
		for id in survivors.data:
			if survivors.dead(id): survivors.stop(id)
		for id in village.people: survivors.equip_model(id)
		var elapsed=maxf(0,Time.get_unix_time_from_system()-record.time)
		if not dead:
			family.tick(elapsed)
			if family.expired(): die()
		if base:
			if job: stash+=mini(maxi(0,100-stash),int(elapsed/10))
			var remaining=minf(elapsed,86400)
			while remaining>0:
				var portion=minf(remaining,20)
				economy.tick(portion)
				settlement.tick(portion)
				remaining-=portion
		clock+=elapsed
		if elapsed>60: notify("Powrót po %d min  •  Wiek i produkcja zaktualizowane"%int(elapsed/60))
		refresh_buildings()
		for id in ["mine","forge","depot","cans"]:
			if base and settlement.data[id]: village.place_plot(id)
		forest.restore(record.get("forest",{}))
		save_game()

func _exit_tree():
	writer.finish()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and hero: save_game()

func can_trade():
	return near_base() or (not survivors.dead("shop") and (district.site(hero.position)==1 or hero.position.distance_to(village.market)<3))

func near_doctor():
	return not survivors.dead("doctor") and (near_base() or hero.position.distance_to(village.people.doctor.body.position)<3)

func near_storage():
	return near_base() or builder.home.nearest("chest")!=null

func near_base():
	return base and hero.position.distance_to(base.position)<3.8

func nearest_tree(p:Vector3)->Node3D:
	var best:Node3D
	for t in trees:
		if not t.visible or district.blocked(t.position): continue
		if not best or p.distance_squared_to(t.position)<p.distance_squared_to(best.position): best=t
	return best

func _unhandled_key_input(e:InputEvent):
	if not e.is_pressed() or e.is_echo(): return
	command(e.keycode)

func _input(e):
	if procedure>0: return
	if not modal and not dead and e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw-=e.relative.x*.00003*pause_menu.sensitivity
		pitch=clampf(pitch-e.relative.y*.00003*pause_menu.sensitivity,-.9,.45)
	if e is InputEventMouseButton and e.pressed and view and not modal and not dead:
		if builder.kind!="":
			if e.button_index==MOUSE_BUTTON_LEFT:
				builder.place()
				held=true
			elif e.button_index==MOUSE_BUTTON_RIGHT: builder.stop()
			elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				builder.reach=clampf(builder.reach+(.5 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.5),1.5,10)
		elif Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			held=true
		elif e.button_index==MOUSE_BUTTON_LEFT: buffer=.16
		elif e.button_index==MOUSE_BUTTON_RIGHT: encounters.shove()
		elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			interact.cycle(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)

func notify(message):
	toast=message
	ttl=3.0

func refresh_buildings():
	if not base: return
	var offsets={"field":Vector3(-4,0,0),"pen":Vector3(4,0,0),"smokehouse":Vector3(0,0,-5)}
	for k in offsets:
		if economy.data[k] and not buildings.has(k):
			var p=base.position+offsets[k]
			if abs(p.x)>50 or abs(p.z)>50: p=base.position-offsets[k]
			buildings[k]=Structures.build(self,k,p)

func command(key):
	if modal==KEY_S:
		community.command(key)
		return
	if modal==KEY_Y and key==KEY_S:
		community.page=0
		modal=KEY_S
		return
	if modal==KEY_R:
		recruit.roster_input(key)
		return
	if modal==KEY_Y and key==KEY_R:
		recruit.selected=""
		recruit.page=0
		modal=KEY_R
		return
	if modal==KEY_T:
		talk.choose(key)
		return
	var job_id=""
	if key==KEY_F and modal in [0,KEY_G]: job_id="wood"
	if modal==KEY_G: job_id={KEY_5:"smokehouse",KEY_7:"field",KEY_9:"pen"}.get(key,job_id)
	if modal==KEY_X and key==KEY_7: job_id="field"
	if modal==KEY_O: job_id={KEY_4:"mine",KEY_5:"forge",KEY_8:"depot",KEY_C:"cans"}.get(key,"")
	if survivors.dead(job_id):
		notify(village.JOBS[job_id][0]+(" • Poza osadą" if survivors.left(job_id) else " • Nie żyje"))
		return
	if key==KEY_F6 and showcase and not modal and not dead:
		watch.raid()
		return
	if key==KEY_F4:
		if net._peer:
			notify("F9 • Najpierw rozłącz LAN")
			return
		save_game()
		writer.finish()
		get_tree().set_meta("village_demo",not showcase)
		get_tree().reload_current_scene()
		return
	if showcase and key in [KEY_F7,KEY_J]:
		notify("LAN dostępny w zwykłej grze • F4")
		return
	if dead:
		if key==KEY_R:
			dead=false
			notify(family.successor())
			hp=100
			hunger=100
			thirst=100
			inv.bag={"water":2,"bandage":2}
			stamina=100
			winded=false
			heal_successor()
			hero.position=base.position if base else Vector3.ZERO
			for z in enemies:
				if not net.is_guest() and z.position.distance_to(hero.position)<6: z.position=Vector3(-21,0,-20)
			save_game()
		return
	if procedure>0:
		if key==KEY_ESCAPE:
			procedure=0
			notify("Przerwano zabieg • zakażenie nadal postępuje")
		return
	if modal==KEY_ESCAPE and key not in [KEY_ESCAPE,KEY_H]:
		pause_menu.adjust(key)
		return
	if key==KEY_E and modal==KEY_I and pack_ui.tab==5 and pack_ui.confirm!="":
		pack_ui.decide(pack_ui.confirm)
		return
	if key==KEY_N:
		builder.stop()
		if modal==KEY_I and pack_ui.tab==5:
			command(KEY_ESCAPE)
		else:
			if modal!=KEY_I: command(KEY_I)
			pack_ui.page(5)
			pack_ui.queue_redraw()
		return
	if builder.kind!="":
		if key==KEY_R: builder.turn=(builder.turn+1)%4
		if key==KEY_ESCAPE: builder.stop()
		if key==KEY_B:
			builder.stop()
			command(KEY_B)
		if key==KEY_ENTER: builder.place()
		return
	if not modal and key in [KEY_B,KEY_K,KEY_C]:
		if key==KEY_C:
			builder.begin("wall")
			return
		command(KEY_I)
		pack_ui.page(4 if key==KEY_B else 3)
		return
	if key==KEY_ESCAPE:
		modal=KEY_ESCAPE if modal==0 else 0
		held=true
		buffer=0
		pause_menu.result=""
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if modal else Input.MOUSE_MODE_CAPTURED
		pack_ui.hide()
		return
	if modal==KEY_Y and key>=KEY_1 and key<=KEY_9:
		farm.camp_action(key)
		return
	if modal==KEY_G and key==KEY_8:
		if farm.row()>=0: command(KEY_X)
		else: notify("Podejdź do pola, żeby je uprawiać.")
		return
	if modal in [KEY_G,KEY_X] and key==KEY_7:
		notify(farm.toggle())
		return
	if modal==KEY_X and key>=KEY_1 and key<=KEY_5:
		notify(farm.tend(key-KEY_1))
		return
	if modal==KEY_G and key==KEY_F:
		job=not job
		notify(village.JOBS.wood[0]+(" • Ścinanie drzew" if job else " • Odpoczynek"))
		save_game()
		return
	if modal==KEY_O and key in [KEY_C,KEY_R,KEY_M,KEY_H]:
		notify(settlement.act(key))
		save_game()
		return
	if key==KEY_Y and not near_base():
		notify("Podejdź do obozu.")
		return
	if key in [KEY_G,KEY_I,KEY_M,KEY_P,KEY_H,KEY_O,KEY_U,KEY_Y] or (key==KEY_X and (modal==KEY_X or (modal in [0,KEY_G] and farm.row()>=0))):
		if key==KEY_X and farm.row()<0: return
		if key==KEY_G and not near_base() and farm.row()<0 and village.closest() not in ["field","pen","smokehouse"]:
			notify("Podejdź do obozu. Budowa obozu wymaga 6 drewna.")
			return
		modal=0 if modal==key else key
		if modal==KEY_I:
			pack_ui.open()
			buffer=0
			held=true
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		else:
			pack_ui.hide()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if modal in [KEY_G,KEY_P,KEY_O,KEY_U,KEY_X,KEY_Y,KEY_M] else Input.MOUSE_MODE_CAPTURED
		return
	if modal in [0,KEY_I] and key>=KEY_1 and key<=KEY_4:
		var id=inv.shortcuts[key-KEY_1]
		var msg=inv.use(self,id)
		if modal:
			pack_ui.note=msg
			pack_ui.queue_redraw()
		else: notify(msg)
		save_game()
		return
	if modal:
		if key>=KEY_1 and key<=KEY_9:
			match modal:
				KEY_U: notify(net.action(key))
				KEY_G:
					if key<=KEY_3:
						var id=economy.BUILDINGS[key][0]
						command(KEY_ESCAPE)
						builder.begin(id)
					else: notify(economy.act(key))
				KEY_O: notify(settlement.act(key))
				KEY_P:
					if key==KEY_9 and (bite>0 or inv.bleeding):
						notify("Najpierw opanuj obrażenia.")
						return
					var old=family.data.generation
					notify(family.act(key))
					if old!=family.data.generation: heal_successor()
			save_game()
		return
	match key:
		KEY_E: interact.use()
		KEY_V:
			view=1 if view==2 else 2
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		KEY_F7: notify(net.host())
		KEY_F9: net.leave()
		KEY_J:
			var ip=DisplayServer.clipboard_get().strip_edges()
			if ip.is_valid_ip_address(): notify(net.join(ip))
			else: notify("Skopiuj adres IP hosta do schowka.")
		KEY_F2: debug=not debug
		KEY_F3:
			low=not low
			sun.shadow_enabled=not low
			notify("Cienie wyłączone" if low else "Cienie włączone")
		KEY_5: arsenal.cycle()
		KEY_Z:
			if sidearm: firing=not firing
			else: notify("Szukaj pistoletu na posterunku POL")
		KEY_R:
			if sidearm:
				var take=mini(arsenal.CAP[arsenal.index()]-magazine,reserve)
				magazine+=take
				reserve-=take
				notify("Pistolet %d / %d"%[magazine,reserve])
		KEY_L:
			var site=district.site(hero.position)
			if site>=0:
				notify(district.loot(site))
				if site==1: notify(toast+"   •   K   Kup / sprzedaj")
				save_game()
				return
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
		KEY_F:
			if near_base() or (worker and worker.position.distance_to(hero.position)<2.7):
				job=not job
				notify(village.JOBS.wood[0]+(" • Ścinanie drzew" if job else " • Odpoczynek"))
			else: notify("Podejdź do Leny lub obozu")
		KEY_Q:
			if near_storage():
				notify("Odłożono drewno • %d"%wood)
				stash+=wood
				wood=0
		KEY_T:
			notify(inv.transfer(self,"wood",false))
		_: return
	save_game()

func die():
	village.follower=""
	encounters.reset()
	dead=true
	procedure=0
	builder.stop()
	pending=false
	firing=false
	sidearm=false
	arsenal.data={"active":0,"spare":{}}
	arsenal.refresh()
	magazine=0
	reserve=0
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
	forest.tick(dt)
	survivors.tick(dt)
	watch.tick(dt)
	life.tick(dt)
	community.tick(dt)
	orders.tick(dt)
	village.tick(dt)
	survivors.labels()
	farm.refresh(dt)

func heal_successor():
	encounters.reset()
	record_stats={"kills":0,"shots":0,"distance":0.0,"seconds":0.0}
	hp=100
	leg_lost=false
	prosthesis=false
	hero.get_node("Left").visible=true
	wound="ręka"
	safe=12.0

func start_procedure(method):
	if dead or bite<=0 or wound=="tułów" or procedure>0: return "Brak możliwości zabiegu"
	if inv.count("saw")<1: return "Potrzebujesz piły w plecaku"
	var duration=2.0 if method=="doctor" else 4.0
	if bite<=duration: return "Za późno na ten zabieg"
	if method=="doctor":
		if not near_doctor() or economy.data.caps<8: return "Podejdź do Ady lub obozu z 8 kapslami"
	elif method!="saw" and (method not in ["kit","bandage"] or not inv.count(method)):
		return "Brakuje wybranego wyposażenia"
	command(KEY_ESCAPE)
	procedure_cost=method
	procedure=duration
	held=true
	pending=false
	buffer=0
	return ""

func treatment_tick(dt):
	if procedure<=0: return
	if bite<=minf(dt,procedure):
		die()
		return
	procedure=maxf(0,procedure-dt)
	bite-=dt
	if procedure>0: return
	if procedure_cost=="doctor":
		economy.data.caps-=8
		community.pay("doctor",8)
	elif procedure_cost!="saw": inv.bag[procedure_cost]-=1
	bite=0
	inv.bleeding=procedure_cost in ["bandage","saw"]
	hp=maxf(1,hp-{"saw":35,"bandage":20}.get(procedure_cost,10))
	if wound=="noga": leg_lost=true
	else: hero.get_node("Left").visible=false
	notify("Zakażenie zatrzymane • "+("krwawienie" if inv.bleeding else "rana zabezpieczona"))
	save_game()

func medical(key):
	if not near_doctor():
		notify("Podejdź do Ady lub obozu")
		return
	if key==KEY_1:
		if inv.bleeding:
			notify("Najpierw opanuj krwawienie")
			return
		if prosthesis or (not leg_lost and hero.get_node("Left").visible):
			notify("Proteza nie jest potrzebna")
		elif inv.count("scrap")>=3 and wood>=2:
			inv.bag.scrap-=3
			wood-=2
			prosthesis=true
			notify("Założono protezę")
		else: notify("Potrzebujesz 3 złomu i 2 drewna w plecaku")
	if key==KEY_2:
		if economy.data.caps<8 or (hp>=100 and not inv.bleeding):
			notify("Brak kapsli lub brak ran")
			return
		economy.data.caps-=8
		hp=minf(100,hp+45)
		inv.bleeding=false
		notify("Opatrzono rany. Zakażenie pozostaje.")

func clear_path(a:Vector3,b:Vector3)->bool:
	return district.clear_path(a,b)

func shoot():
	if not magazine:
		notify("Pusto • R przeładuj lub Z wyciągnij siekierę")
		return
	safe=0
	record_stats.shots+=1
	impact.sound(3)
	magazine-=1
	flash_time=.055
	noise_timer=8
	var nearest=arsenal.RANGE[arsenal.index()]
	var victim=null
	for z in enemies:
		var offset=z.position+Vector3.UP-cam.position
		var distance=offset.dot(-cam.basis.z)
		if distance<0 or distance>=nearest: continue
		var delta=offset+cam.basis.z*distance
		if Vector2(delta.x,delta.z).length()>.51 or absf(delta.y)>.94: continue
		if clear_path(hero.position,z.position) and clear_path(cam.position,z.position) and not encounters.between(hero.position,z.position):
			victim=z
			nearest=distance
	if wildlife.target(true,nearest): return
	if victim:
		var behind=null
		if arsenal.index()==2:
			var best=nearest+4.0
			for z in enemies:
				var off=z.position+Vector3.UP-cam.position
				var depth=off.dot(-cam.basis.z)
				if depth<=nearest or depth>=best or depth>32: continue
				if (off+cam.basis.z*depth).length()>.56: continue
				if not clear_path(cam.position,z.position) or encounters.between(hero.position,z.position): continue
				best=depth
				behind=z
		strike(victim,2,true)
		if behind: strike(behind,2,true)

func infected(z):
	if not hero.get_node("Left").visible or leg_lost:
		die()
		return
	var angle=hero.position.direction_to(z.position).rotated(Vector3.UP,-yaw)
	wound="tułów" if angle.z>.75 else ("noga" if angle.x>.38 else "ręka")
	bite=45
	hp=maxf(1,hp-(3 if inv.equipped.has("vest") else 15))
	save_game()

func strike(victim,amount,gunshot):
	safe=0
	impact.contact(victim,amount,gunshot)
	net.strike(victim,amount)
	if impact.kill and not net.is_guest(): record_stats.kills+=1

func melee():
	var victim:Node3D
	var radius=2.65
	var best=4.0
	for z in enemies:
		var dist=hero.position.distance_to(z.position)
		var dot=(-hero.basis.z).dot(hero.position.direction_to(z.position))
		var score=dist+(1.0-dot)*1.7
		if dist<radius and score<best and (dist<.25 or dot>.45) and clear_path(hero.position,z.position) and not encounters.between(hero.position,z.position):
			victim=z
			best=score
	if victim: strike(victim,2 if inv.equipped.has("blade") else 1,false)
	elif wildlife.target(false,radius): safe=0
	else: forest.chop()

func fight(dt):
	flash_time=maxf(0,flash_time-dt)
	noise_timer=maxf(0,noise_timer-dt)
	swing=maxf(0,swing-dt)
	axe.rotation.y=sin(PI*swing/swing_length)*1.3
	if pending and swing<=swing_length-.145:
		pending=false
		melee()
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): held=false
	var trigger=buffer>0 or Input.is_key_pressed(KEY_SPACE) or (not held and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED)
	buffer=maxf(0,buffer-dt)
	if trigger and swing<=0 and encounters.push_motion<=0 and builder.kind=="":
		buffer=0
		swing=(arsenal.DELAY[arsenal.index()] if firing else .48) if hero.get_node("Left").visible or prosthesis else .85
		swing_length=swing
		if firing: shoot()
		else:
			impact.sound(0)
			pending=true
	if safe>0:
		if net.hosting(): advance_horde(dt)
		return
	advance_horde(dt)
	encounters.bites(dt)
	if dead: return
	if bite>0:
		bite-=dt
		if bite<=0: die()

func advance_horde(dt):
	for z in enemies:
		if not net.is_guest(): z.set_meta("moving",false)
		if z.has_meta("stun") and z.get_meta("stun")>0:
			z.set_meta("stun",maxf(0,z.get_meta("stun")-dt))
			continue
		if not net.is_guest():
			z.set_meta("siege",false)
			var target=watch.target(z,net.nearest_target(z.position,hero.position))
			var dist=z.position.distance_to(target)
			if dist<(37 if noise_timer>0 else 16):
				var goal=district.steer(z,target)
				if encounters.intercept(z,goal,dt): continue
				z.set_meta("bash",0.0)
				if dist>1:
					z.set_meta("moving",goal.distance_to(z.position)>.01)
					walk(z,goal,dt*.81)

func _physics_process(dt):
	writer.poll()
	if writer.failed: notify("Nie udało się zapisać gry")
	ttl-=dt
	net.sync(hero.position,hero.rotation.y,not dead)
	if modal:
		if net.hosting(): advance_horde(dt)
		update_view()
		return
	impact.timer=maxf(0,impact.timer-dt)
	if impact.freeze>0:
		impact.freeze-=dt
		update_view()
		return
	if not dead:
		record_stats.seconds+=dt
		if procedure>0:
			advance_horde(dt)
			treatment_tick(dt)
			update_view()
			return
		clock+=dt
		roadside.sync()
		frontier.sync()
		family.tick(dt)
		if base:
			economy.tick(dt,true)
			settlement.tick(dt,true)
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
		var previous=hero.position
		var next=hero.position.move_toward((hero.position+dir).clamp(Vector3(-50,0,-50),Vector3(50,0,50)),dt*(7.5 if sprint else 5.0)*family.speed_bonus()*(.52 if leg_lost and not prosthesis else 1.0))
		if not district.blocked(Vector3(next.x,0,hero.position.z)): hero.position.x=next.x
		if not district.blocked(Vector3(hero.position.x,0,next.z)): hero.position.z=next.z
		record_stats.distance+=previous.distance_to(hero.position)
		hero.rotation.y=yaw
		cooldown-=dt
		work(dt)
		wildlife.tick(dt)
		safe=maxf(0,safe-dt)
		encounters.cooldown=maxf(0,encounters.cooldown-dt)
		encounters.push_motion=maxf(0,encounters.push_motion-dt)
		fight(dt)
		wave-=dt if safe<=0 else 0
		if not net.is_guest() and wave<=0 and enemies.size()<10:
			var point=hero.position.move_toward(Vector3.ZERO,10)
			if point.distance_to(hero.position)<8: point=Vector3(12,0,10)
			if district.blocked(point): point=Vector3(0,0,19)
			spawn(point)
			wave=30
	elif net.hosting(): advance_horde(dt)
	update_view()

func update_view():
	var step=sin(stride) if moving else 0.0
	var elapsed=swing_length-swing
	var hit=sin(PI*swing/swing_length)
	var wind=sin(PI*clampf(elapsed/.13,0,1))
	if not firing:
		hit=smoothstep(.072,.18,elapsed)*(1.0-smoothstep(.18,swing_length,elapsed))
	else:
		hit=sin(PI*clampf(elapsed/.17,0,1))*.095
	if farm.gesture>0: hit=sin(PI*farm.gesture/.38)
	var first=view==2
	gun.visible=firing
	gun_tpp.visible=firing
	axe.visible=not firing
	grip.get_node("Hatchet").visible=not firing
	hero.get_node("LegL").visible=not leg_lost
	if firing: hit*=.09
	banner.position.y=232 if dead else (38 if procedure>0 else 96)
	banner.visible=not modal and (dead or bite>0)
	if dead: banner.text="KONIEC ŻYCIA\nPlecak przepadł. Obóz i schowek zostały.\n[ R ]   Przejmij następcę lub zacznij nowy ród"
	elif procedure>0:
		banner.text="AMPUTACJA   /   %s   •   %.1f s\nEsc   Przerwij"%[wound,procedure]
	elif bite>0:
		banner.text="UGRYZIENIE   /   %s   •   %d s\n%s"%[wound,ceili(bite),"Zakażenie tułowia • brak ratunku" if wound=="tułów" else "N   Sprawdź obrażenia i dostępne leczenie"]
	perf.visible=debug
	if debug: perf.text="FPS %d   Obiekty %d   Zapis za %d s   Zombie %d"%[Engine.get_frames_per_second(),get_tree().get_node_count(),ceili(10-autosave),enemies.size()]
	Art.outfit(hero,self)
	axe.scale=Vector3.ONE*(1.16 if inv.equipped.has("blade") else 1.0)
	grip.get_node("Hatchet").scale=axe.scale
	var eye=hero.position+Vector3.UP*1.61
	var kick=maxf(impact.timer-.23,0)
	cam.rotation=Vector3((pitch if first else pitch-.115)+kick*.16,yaw,kick*.18)
	cam.position=eye+Vector3.UP*absf(step)*(.024 if pause_menu.sway else 0.0)
	if not first:
		# Retreat along the shoulder ray until scenery would hide the avatar.
		var offset=cam.basis*Vector3(.78,.28,3.55)
		var nearby=[]
		for tree in trees:
			if tree.visible and tree.position.distance_squared_to(hero.position)<25: nearby.append(tree.position)
		for i in range(1,17):
			var p=eye+offset*i/16.0
			if obstructed(p,nearby): break
			cam.position=p
	hero.visible=not first and cam.position.distance_to(eye)>.62
	grip.visible=not hero.visible
	for weapon in [gun,gun_tpp]:
		weapon.get_node("Flash").visible=flash_time>0 and firing
	grip.position=Vector3(.29+step*.009-hit*.31,-.224+absf(step)*.012+hit*.05,-.51-hit*.16)
	grip.rotation=Vector3(wind*.52-hit*1.04,-hit*.55,-.24+hit*.92-wind*.31)
	grip.position+=Vector3(.085,.062,.047)*wind
	if firing:
		grip.rotation=Vector3(hit,0,0)
		grip.position=Vector3(.155,-.185,-.46+hit)
	hero.get_node("LegL").rotation.x=step*.55
	hero.get_node("LegR").rotation.x=-step*.55
	hero.get_node("Left").rotation.x=.12-step*.34
	hero.get_node("Right").rotation.x=1.42+hit*2 if firing else .32+step*.16+wind*1.71+hit*.8
	if encounters.push_motion>0:
		var push=sin(PI*encounters.push_motion/.32)
		grip.position.z-=push*.38
		hero.get_node("Right").rotation.x=1.62*push
	for z in enemies:
		var reach=maxf(z.get_meta("maul",0.0)/.63,z.get_meta("windup",0.0)/encounters.WINDUP)
		if z.get_meta("siege",false): reach=z.get_meta("bash",0.0)/1.2
		z.rotation.x=minf(.42,float(z.get_meta("stun",0.0))*.8)-reach*.38
		z.get_node("Left").rotation.x=1.28+reach*.67
		z.get_node("Right").rotation.x=1.28+reach*.67
		var shuffle=sin(clock*5+z.get_index())*.27 if z.get_meta("moving",false) else 0.0
		z.rotation.z=.13*shuffle+minf(.21,z.get_meta("stun",0.0))
		z.get_node("Left").rotation.x+=shuffle*.6
		z.get_node("Right").rotation.x-=shuffle*.6
		z.get_node("LegL").rotation.x=shuffle
		z.get_node("LegR").rotation.x=-shuffle
	treatment.animate(self)
	sights.queue_redraw()
	if procedure>0 or modal in [KEY_S,KEY_R,KEY_T,KEY_ESCAPE,KEY_G,KEY_Y,KEY_X,KEY_U,KEY_P,KEY_O,KEY_I]: hint.hide()
	else: hint.show()
	var hour=fmod(8+clock/75,24)
	var daylight=clampf(minf(hour-5,21-hour)/2.0,0,1)
	cam.environment.ambient_light_energy=.27+.28*daylight
	sun.light_energy=.16+daylight*1.04
	sun.rotation_degrees=Vector3(-19-38*sin(PI*clampf((hour-5)/16,0,1)), -127+(hour-8)*9,0)
	cam.environment.fog_light_color=Color("414959").lerp(Color("b8b7a5"),daylight)
	hint.position=Vector2(22,614) if modal or dead else Vector2(359,627)
	hint.custom_minimum_size=Vector2(515,68) if not modal else Vector2.ZERO
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.size=Vector2.ZERO
	var task="Sosna z lewej   •   LPM  Ścinaj   •   E  Zbierz   •   B  Obóz (6)" if wood<6 else "B   Zbuduj obóz   /   6 drewna"
	if base:
		task="Do obozu  %d m    •    %s"%[hero.position.distance_to(base.position),direction()]
	if not survivors.dead("shop") and hero.position.distance_to(village.market)<3: task=village.JOBS.shop[0]+"  •  K  Kup lub sprzedaj"
	if not survivors.dead("doctor") and hero.position.distance_to(village.people.doctor.body.position)<3: task=village.JOBS.doctor[0]+"  •  N  Leczenie i protezy"
	if not hero.get_node("Left").visible: task+="    /    Brak ręki"
	if not firing and forest.aimed()>=0: task="Sosna   •   Przytrzymaj LPM, aby ściąć"
	if not modal and not dead and builder.kind=="":
		var action=interact.hint()
		if action!="": task=action
		elif forest.aimed()<0 and not base and wood<6:
			var tree=nearest_tree(hero.position)
			if tree:
				var vec=(tree.position-hero.position).rotated(Vector3.UP,-yaw)
				var direction_name=["przed tobą","w prawo","za tobą","w lewo"][posmod(roundi(atan2(vec.x,-vec.z)/(PI/2)),4)]
				task="Sosna %s • %.1f m    /    Drewno %d/6"%[direction_name,vec.length(),wood]
		if farm.active>=0 and ttl>0: task=toast
		if inv.bleeding: task="Krwawienie • I  Opatrz ranę"
		atlas.navigate()
	if Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and not modal: task="Esc   Wróć do sterowania"
	hint.text=task+"\nI  Plecak     B  Buduj     M  Mapa     F4  Pokaz     H  Pomoc"
	if not modal and builder.kind=="" and not dead and ThemeDB.fallback_font.get_string_size(task,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x>480:
		hint.position.y=543
	for b in builder.home.units:
		if b.get_meta("part")=="roof": b.visible=builder.kind in ["","remove","roof"]
	if builder.kind!="":
		builder.update()
		var row=builder.LIST[builder.kind]
		var focus=builder.ghost.position
		focus.y=0
		hero.show()
		grip.hide()
		cam.position=focus+Vector3(0,7.8,5.4).rotated(Vector3.UP,yaw)
		cam.look_at(focus)
		var status="Gotowe" if builder.reason=="" else builder.reason
		hint.text="%s   •   %d/%d drewna   •   %s\nLPM  Postaw    Kółko  Zasięg    R  Obrót    Shift  Seria    B  Lista    Esc  Anuluj"%[row[0],builder.available(),row[1],status]
		if builder.kind=="remove": hint.text=builder.removal_text()+"\nKółko  Zasięg     LPM ×2  Rozbierz     Esc  Anuluj"
	if dead: hint.text="ŚMIERĆ    /    Plecak utracony, schowek ocalał.
R  Następca lub nowa postać"
	atlas.visible=modal==KEY_M
	council.sync()
	pause_menu.visible=modal==KEY_ESCAPE
	if pause_menu.visible: pause_menu.queue_redraw()
	info.visible=modal==KEY_H
	match modal:
		KEY_H: info.text="STEROWANIE     /     "+net.status()+"\n\nZ   Zmień broń     R   Przeładuj     N   Zdrowie     O   Działki\nF2   Wydajność     F3   Cienie     F4   Osada pokazowa     L   Przeszukaj dom / wrak\nShift   Sprint     WASD   Ruch       Mysz   Rozglądanie       V   FPP / TPP\nLPM   Atak     PPM   Odepchnięcie     Kółko   Zmień interakcję\nLPM   Ścinaj      E   Zbierz      L   Wrak      B   Budowa      C   Palisada      K   Sklep\nE   Interakcja     Y   Obóz     F   Lena      Q / T   Odłóż / pobierz drewno\nI   Plecak      G   Produkcja      X   Uprawa      P   Ród      M   Mapa\nTab   Widok osady      U   Targ LAN      F7   Host      J   Dołącz      F9   Rozłącz\nEsc   Zamknij panel lub otwórz menu   •   M   Mapa i trasa"
		KEY_M:
			atlas.queue_redraw()
			hint.text="LPM   Wyznacz trasę     PPM   Usuń cel     M   Powrót
MED  Ambulatorium    SKL  Sklep    POL  Posterunek"
	if modal==KEY_H:
		info.text+="\n\nPAUZA LOKALNA    /    Esc  Wróć do gry"
	if modal==KEY_H and ttl>0: hint.text=toast+"\nEsc  Powrót do gry"
	if modal and bite>0: hint.text="N   Zdrowie i leczenie"
	if not modal and not dead and procedure<=0 and builder.kind=="" and Input.is_key_pressed(KEY_TAB):
		var focus=base.position if base else hero.position
		hero.show()
		grip.hide()
		cam.position=focus+Vector3(0,16,10)
		cam.look_at(focus)
		hint.text="Widok osady    /    Puść Tab, aby wrócić"

func direction():
	var d=(base.position-hero.position).rotated(Vector3.UP,-yaw)
	return ["Przed tobą","W prawo","Z tyłu","W lewo"][posmod(roundi(atan2(d.x,-d.z)/(PI/2)),4)]

func inside_house(p:Vector3):
	for house in district.HOUSES:
		if absf(p.x-house.x)<3.3 and absf(p.z-house.z)<2.35: return true
	return false

func obstructed(p:Vector3,nearby=[]):
	if p.y<.24: return true
	for b in builder.home.units:
		var id=builder.home.of(b)
		var local=b.to_local(p)
		if id=="roof" and absf(local.y-2.76)<.25 and absf(local.x)<1.55 and absf(local.z)<1.55: return true
		if id in builder.home.SIDES and local.y<2.8 and absf(local.z)<.22 and absf(local.x)<1.65: return true
	for t in nearby:
		if absf(p.x-t.x)<.42 and absf(p.z-t.z)<.42: return true
	for house in district.HOUSES:
		if absf(p.x-house.x)<3.3 and absf(p.z-house.z)<2.35 and p.y<4: return true
	for site in village.plots.values():
		var local=p-site.position
		if absf(local.x)<1.78 and absf(local.z)<1.72 and local.y<2.66: return true
	if base and p.distance_to(base.to_global(Vector3(0,1,-1.6)))<1.46: return true
	if buildings.has("smokehouse") and p.distance_to(buildings.smokehouse.position+Vector3.UP)<1.76: return true
	return false
