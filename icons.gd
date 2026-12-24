extends RefCounted
# Small layered illustrations in local coordinates, shared by HUD and pack.
static func paint(ui,id,p,scale_factor=1.0,active=true):
	ui.draw_set_transform(p,0,Vector2.ONE*scale_factor)
	var layers=[]
	match id:
		"wood":
			for i in 3:
				var x=-19+i*3
				var y=-13+i*9
				layers.append_array([[x,y,33,8,"88502c"],[x,y,31,3,"d59048"],[x,y,7,8,"f1c985"],[x+2,y+2,3,4,"a36636"]])
		"cloth": layers=[[-17,-10,34,24,"758ab4"],[-18,-14,31,16,"b2c7ee"],[-14,-10,24,3,"d6e4ff"],[8,2,4,12,"50688c"]]
		"scrap": layers=[[-19,-7,34,8,"708994"],[-17,-9,34,3,"ccdbe0"],[-10,4,29,8,"b46837"],[-9,4,28,3,"e19c59"],[7,-16,6,24,"8ba3ae"],[3,-16,14,4,"d1e2ea"]]
		"water": layers=[[-6,-18,12,6,"348cd1"],[-8,-12,16,5,"c0e8ff"],[-11,-8,22,25,"62b6ed"],[-11,-2,22,10,"e3f7ff"],[-8,-7,3,20,"b7eaff"]]
		"filter": layers=[[-14,-11,28,22,"77a094"],[-8,-17,16,6,"c2d5cb"],[-8,11,16,6,"c2d5cb"],[-10,-7,20,14,"334c55"],[-7,-4,14,2,"b8d2cf"],[-7,1,14,2,"b8d2cf"]]
		"food": layers=[[-17,-13,34,28,"b8813e"],[-17,-12,34,5,"ffc769"],[-17,10,34,4,"f3b657"],[-9,-4,18,11,"ffdfa3"],[-4,-1,8,4,"9e5633"]]
		"can": layers=[[-13,-14,26,28,"d34d37"],[-14,-15,28,4,"cedade"],[-14,12,28,4,"a0b0bd"],[-13,-5,26,10,"ffe7ab"],[-4,-4,8,8,"6c964e"]]
		"kit": layers=[[-9,-17,18,6,"a9b5b7"],[-19,-12,38,27,"d64237"],[-19,-12,38,4,"ff7762"],[-3,-7,6,17,"ffffff"],[-9,-2,18,6,"ffffff"]]
		"bandage": layers=[[-18,-9,35,19,"e3d3b9"],[-15,-6,5,13,"af967c"],[4,-9,6,19,"c34234"],[-2,-3,18,6,"c34234"]]
		"pack": layers=[[-8,-18,16,6,"af773b"],[-15,-13,30,30,"cb6026"],[-16,-12,32,9,"ff9e38"],[-10,2,20,11,"f2802c"],[-11,-10,4,11,"532f2a"],[7,-10,4,11,"532f2a"]]
		"vest": layers=[[-14,-17,9,10,"9ca96e"],[5,-17,9,10,"9ca96e"],[-16,-9,32,25,"6e804e"],[-2,-9,4,25,"354036"],[-13,0,10,11,"a3af74"],[3,0,10,11,"a3af74"]]
		"boots":
			for x in [-19,1]: layers.append_array([[x,-14,12,27,"a4673a"],[x,4,18,10,"c38449"],[x,11,18,5,"574033"],[x,-10,12,4,"f5bc77"]])
		"saw": layers=[[-21,-8,14,18,"f28f31"],[-18,-4,7,10,"4a3732"],[-8,-7,29,12,"bbcdd4"]]
		"blade": layers=[[-14,-13,7,30,"ad6936"],[-18,-13,31,11,"8fabb9"],[8,-15,9,18,"dae7eb"],[-15,5,9,12,"e89142"]]
	if id=="saw":
		for x in range(-7,21,5): layers.append([x,5,3,4,"849eaa"])
	for a in layers:
		var color=Color(a[4])
		if not active: color=color.darkened(.52)
		ui.draw_rect(Rect2(a[0],a[1],a[2],a[3]),color)
	ui.draw_set_transform(Vector2.ZERO)
