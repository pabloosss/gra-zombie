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
var stash=0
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
	for label in [hud,hint]:
		add_child(label)
		var bg=StyleBoxFlat.new()
		bg.bg_color=Color("122022ed")
		bg.set_content_margin_all(13)
		label.add_theme_stylebox_override("normal",bg)
		label.add_theme_font_size_override("font_size",19)
		label.add_theme_color_override("font_color",Color("fff1cb"))
	hud.position=Vector2(22,20)
	hint.position=Vector2(22,627)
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
	file.store_string(JSON.stringify([base!=null,p.x,p.z,stash,job,dead,bite,hero.get_node("Left").visible,wood,hero.position.x,hero.position.z]))

func restore():
	if not FileAccess.file_exists(save_path): return
	var a=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not a is Array or a.size()!=11: return
	if a[0]: build(Vector3(a[1],0,a[2]))
	stash=int(a[3])
	job=a[4]
	dead=a[5]
	bite=a[6]
	hero.get_node("Left").visible=a[7]
	wood=int(a[8])
	hero.position=Vector3(a[9],0,a[10])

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

func command(key):
	if dead:
		if key==KEY_R:
			dead=false
			hero.get_node("Left").visible=true
			hero.position=base.position if base else Vector3.ZERO
			for z in enemies:
				if z.position.distance_to(hero.position)<6: z.position=Vector3(-21,0,-20)
			save_game()
		return
	match key:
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
				hero.get_node("Left").visible=false
		_: return
	save_game()

func die():
	dead=true
	wood=0
	bite=0
	save_game()

func walk(actor:Node3D,target:Vector3,step:float):
	if actor.position.distance_to(target)<.01: return
	actor.look_at(target)
	actor.position=actor.position.move_toward(target,step)

func work(dt):
	if not job: return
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
		if dist>1 and dist<22: walk(z,hero.position,dt*.81)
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

func _physics_process(dt):
	if not dead:
		var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
		walk(hero,(hero.position+dir).clamp(Vector3(-24,0,-24),Vector3(24,0,24)),dt*5)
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
	cam.position=hero.position+Vector3(0,18,13.56)
	for t in trees:
		var d=t.position-hero.position
		t.visible=not(abs(d.x)<1.15 and d.z>.25 and d.z<3)
	hud.text="DORZECZE    /    01     •     Drewno  %d     /     Schowek  %d     /     Lena  %s"%[wood,stash,("drwal" if job else "czeka") if base else "—"]
	var task="Przytrzymaj E przy sośnie  •  Zbierz 6 drewna  •  B  Rozbij obóz"
	if base:
		task="Do obozu  %d m    •    Kierunek  %s"%[hero.position.distance_to(base.position),direction()]
		if near_base(): task="F  Praca Leny wł./wył.     Q  Odłóż drewno     T  Pobierz sztukę"
	if not hero.get_node("Left").visible: task+="    /    Brak ręki"
	if bite>0: task="UGRYZIENIE   %d s     •     X  Amputacja lewej ręki     •     Kolejne ugryzienie jest śmiertelne"%ceili(bite)
	hint.text=task+"\nWASD  Ruch     SPACJA  Atak siekierą     E  Zbieraj"
	if dead: hint.text="ŚMIERĆ    /    Plecak utracony, schowek ocalał.\nR  Rozpocznij jako nowy ocalały"

func direction():
	var d=base.position-hero.position
	return ("W" if d.z< -1 else ("S" if d.z>1 else ""))+("A" if d.x< -1 else ("D" if d.x>1 else ""))
