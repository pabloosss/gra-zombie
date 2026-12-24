extends Control
var game
func _draw():
	if game.modal or game.dead: return
	if game.procedure>0:
		var progress=1.0-game.procedure/(2.0 if game.procedure_cost=="doctor" else 4.0)
		draw_rect(Rect2(480,153,320,5),Color("142023"))
		draw_rect(Rect2(480,153,320*progress,5),Color("e6bd69"))
		return
	status_strip()
	var center=Vector2(640,360)
	if game.builder.kind=="" and not Input.is_key_pressed(KEY_TAB):
		draw_circle(center,3.8,Color("141a1a"))
		draw_circle(center,2.4,Color("fff3db"))
		belt()
		game.talk.tracker(self)
		warnings()
		target_meter()
		guide()
		farm_progress()
	draw_rect(Rect2(19,635,339,63),Color("112125df"))
	if game.stamina<99:
		draw_rect(Rect2(30,687,314,4),Color("142023"))
		draw_rect(Rect2(30,687,game.stamina*3.14,4),Color("acd891"))
	var bars=[game.hp,game.hunger,game.thirst]
	var colors=["e47659","e6bd69","7fcbce"]
	for i in 3:
		var pos=Vector2(30+i*108,673)
		draw_rect(Rect2(pos,Vector2(98,6)),Color("192727"))
		draw_rect(Rect2(pos,Vector2(clampf(bars[i],0,100)*.98,6)),Color(colors[i]))
		draw_string(ThemeDB.fallback_font,pos+Vector2(0,-8),["HP","Sytość","Woda"][i]+"  %d"%ceili(bars[i]),HORIZONTAL_ALIGNMENT_LEFT,-1,14)
	for z in game.enemies:
		var d=z.position-game.hero.position
		if d.length()<5:
			var a=Vector2(d.x,d.z).rotated(game.yaw).angle()
			draw_arc(center,68,a-.13,a+.13,10,Color("f06046"),4,true)
	if game.impact.timer>0:
		var c=Color("f6724f") if game.impact.kill else Color("fff3db")
		c.a=minf(1,game.impact.timer*6)
		for i in 4:
			var unit=Vector2.RIGHT.rotated(PI*.25+i*PI*.5)
			draw_line(center+unit*8,center+unit*18,c,3,true)
		var message="POKONANY" if game.impact.kill else "−%d HP"%game.impact.damage
		draw_string(ThemeDB.fallback_font,center+Vector2(-80,-47+game.impact.timer*50),message,HORIZONTAL_ALIGNMENT_CENTER,160,17,c)

func readout(p,t,width,color,size=14):
	draw_string(ThemeDB.fallback_font,p,t,HORIZONTAL_ALIGNMENT_CENTER,width,size,color)

func belt():
	var inv=game.inv
	for i in 4:
		var id=inv.shortcuts[i]
		var pos=Vector2(891+i*90,633)
		var count=inv.count(id)
		draw_rect(Rect2(pos,Vector2(84,62)),Color("112125ed"))
		draw_rect(Rect2(pos,Vector2(84,3)),Color("7bd0ad") if count else Color("4b5c5b"))
		preload("res://icons.gd").paint(self,id,pos+Vector2(39,23),.78,count>0)
		readout(pos+Vector2(1,21),str(i+1),17,Color("f1c282"),13)
		readout(pos+Vector2(56,24),"×%d"%count,28,Color("eee7d4"),12)
		readout(pos+Vector2(0,55),inv.ITEMS[id][0],84,Color("eee7d4") if count else Color("849795"),13)

func farm_progress():
	var f=game.farm
	if f.active<0: return
	var e=game.economy.data
	var colors=["917156","c19353","e4bf70","82c6c3","9ed672"]
	draw_rect(Rect2(519,549,242,58),Color("112125ed"))
	for i in 5:
		var phase=int(e.rows[i])
		var p=Vector2(532+i*44,594)
		draw_rect(Rect2(p,Vector2(39,5)),Color("3a5054"))
		var fraction=1.0-e.growth[i]/60.0 if phase==3 else 1.0
		draw_rect(Rect2(p,Vector2(39*fraction,5)),Color(colors[phase]))
		if i==f.active: draw_rect(Rect2(p-Vector2(2,2),Vector2(43,9)),Color.WHITE,false,1)
	readout(Vector2(519,576),"Rząd %d   /   "%(f.active+1)+f.STAGE[int(e.rows[f.active])],242,Color("eae8d8"),16)

func guide():
	var atlas=game.atlas
	if atlas.marker==null: return
	var delta=atlas.marker-game.hero.position
	var next=delta
	if atlas.route.size()>2:
		var aim=atlas.route[mini(3,atlas.route.size()-1)]
		next=Vector3(aim.x,0,aim.y)-game.hero.position
	var dir=next.rotated(Vector3.UP,-game.yaw)
	var angle=atan2(dir.x,-dir.z)
	var center=Vector2(1072,100)
	var ink=Color("f8c779")
	draw_rect(Rect2(1045,77,211,46),Color("102123ed"))
	var a=Vector2.UP.rotated(angle)
	draw_colored_polygon(PackedVector2Array([center+a*14,center-a*10+a.orthogonal()*9,center-a*5,center-a*10-a.orthogonal()*9]),ink)
	readout(Vector2(1096,106),("Cel  %d m"%ceili(delta.length()) if not atlas.route.is_empty() else "Brak przejścia"),150,ink,16)

func warnings():
	var battle=game.encounters
	var center=Vector2(640,360)
	if battle.danger>0:
		draw_arc(center,45,-PI*.5,TAU*battle.danger-PI*.5,44,Color("ff745c"),5,true)
		draw_rect(Rect2(474,414,332,36),Color("351b1aee"))
		var can_push=battle.cooldown<=0 and game.stamina>=25
		readout(Vector2(474,438),"PPM   Odepchnij lub wycofaj się" if can_push else "Wycofaj się!",332,Color("fff0d9"),16)
	if battle.cooldown>0:
		draw_rect(Rect2(575,468,130,4),Color("202e2e"))
		draw_rect(Rect2(575,468,130*(1-battle.cooldown/1.35),4),Color("f8c779"))
	if game.ttl>0 and game.toast!="" and game.farm.active<0:
		var w=clampf(ThemeDB.fallback_font.get_string_size(game.toast,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+32,135,800)
		draw_rect(Rect2(640-w*.5,572,w,36),Color("102123ea"))
		readout(Vector2(640-w*.5,596),game.toast,w,Color("f1d198"),15)

func target_meter():
	var target=null
	var best=.85
	for z in game.enemies:
		var offset=z.position-game.hero.position
		if offset.length()>4.5: continue
		var dot=offset.normalized().dot(-game.hero.basis.z)
		if dot>best and game.clear_path(game.hero.position,z.position):
			target=z
			best=dot
	if target:
		var pos=target.position+Vector3.UP*2.08
		if game.cam.is_position_behind(pos): return
		var screen=game.cam.unproject_position(pos)
		if screen.y<90 or screen.y>545: return
		var origin=screen-Vector2(39,0)
		draw_rect(Rect2(origin,Vector2(78,7)),Color("11181c"))
		draw_rect(Rect2(origin+Vector2.ONE,Vector2(38*clampi(target.get_meta("hp"),0,2),5)),Color("ed835d"))
	elif not game.firing:
		var id=game.forest.aimed()
		if id<0: return
		var hp=game.forest.changes.get(str(id),{"hp":4}).hp
		for i in 4:
			draw_rect(Rect2(588+27*i,389,24,5),Color("eac173" if i<hp else "344342"))

func status_strip():
	var ink=Color("102023ed")
	var pale=Color("f7f1df")
	var green=Color("93dfb5")
	var gold=Color("f5c27b")
	var hour=fmod(8+game.clock/75,24)
	draw_rect(Rect2(20,18,134,48),ink)
	readout(Vector2(24,49),"%02d:%02d"%[int(hour),int(fmod(hour,1)*60)],76,pale,20)
	readout(Vector2(98,48),"FPP" if game.view==2 else "TPP",52,green,14)
	var stock=[game.wood,game.stash,game.economy.data.caps]
	for i in 3:
		var x=159+i*100
		draw_rect(Rect2(x,18,96,48),ink)
		readout(Vector2(x,35),["DREWNO","SCHOWEK","KAPSLE"][i],96,Color("abc2bb"),11)
		readout(Vector2(x,58),str(stock[i]),96,gold if i==2 else pale,18)
	if game.sidearm:
		draw_rect(Rect2(462,18,179,48),ink)
		readout(Vector2(462,48),(game.arsenal.NAMES[game.arsenal.index()] if game.firing else "Siekiera")+"   %d / %d"%[game.magazine,game.reserve],179,pale,16)
	var message=""
	if game.watch.alert:
		message="OBRONA    •    Straż %d    /    Zabici %d"%[game.watch.guards.size(),game.watch.kills]
	elif game.showcase: message="F6   Najazd      /      F4   Powrót"
	elif game.safe>0: message="Osłona startowa   %d s"%ceili(game.safe)
	if message!="":
		draw_rect(Rect2(946,18,310,48),Color("702d27ed") if game.watch.alert else ink)
		readout(Vector2(946,48),message,310,pale if game.watch.alert else green,16)
	var a=game.recruit.arrivals
	var y=138 if game.debug else 82
	for msg in a.notices:
		var age=game.clock-msg[0]
		if age>=4: continue
		var tint=Color(a.COLORS_XP[msg[2]])
		draw_rect(Rect2(20,y,314,44),ink)
		draw_rect(Rect2(20,y,4,44),tint)
		readout(Vector2(28,y+27),"%s   •   %s   ↑ %d"%[msg[1],a.SKILLS[msg[2]],msg[3]],298,tint,16)
		draw_rect(Rect2(24,y+42,310*(1.0-age/4.0),2),tint)
		y+=49
