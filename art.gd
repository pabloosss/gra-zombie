extends RefCounted

static var shared_meshes={}
static var materials={}
static var batches={}

static func material(color):
	if not materials.has(color):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(color)
		materials[color]=mat
	return materials[color]

static func instance_at(pos:Vector3,size:Vector3,color:String,cone=false):
	if not batches.has(color): batches[color]=[cone,[]]
	batches[color][1].append(Transform3D(Basis.from_scale(size),pos))

static func flush(root):
	for color in batches:
		var list=batches[color]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		if list[0]:
			var cone=CylinderMesh.new()
			cone.radial_segments=7
			cone.top_radius=0
			cone.bottom_radius=.5
			cone.height=1
			mm.mesh=cone
		else: mm.mesh=BoxMesh.new()
		mm.instance_count=list[1].size()
		for i in mm.instance_count: mm.set_instance_transform(i,list[1][i])
		var node=MultiMeshInstance3D.new()
		node.name="Batch_"+color
		if color in ["583c2e","23483c","326048","457558"]: node.set_meta("poses",list[1])
		node.multimesh=mm
		node.material_override=material(color)
		if color in ["c4bc65","536936","aab461","253d37","425555"]:
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(node)
	batches.clear()

static func block(root:Node3D, pos:Vector3, size:Vector3, color:String, cone=false) -> MeshInstance3D:
	var m=MeshInstance3D.new()
	if shared_meshes.has(size) and not cone:
		m.mesh=shared_meshes[size]
	elif cone:
		var shape=CylinderMesh.new()
		shape.top_radius=0
		shape.bottom_radius=size.x/2
		shape.height=size.y
		shape.radial_segments=7
		m.mesh=shape
	else:
		var shape=BoxMesh.new()
		shape.size=size
		m.mesh=shape
		shared_meshes[size]=shape
	m.material_override=material(color)
	root.add_child(m)
	m.position=pos
	return m

static func joint(parent:Node3D,pos:Vector3,id:String)->Node3D:
	var n=Node3D.new()
	n.name=id
	parent.add_child(n)
	n.position=pos
	return n

static func oval(root:Node3D,pos:Vector3,size:Vector3,tint:String):
	var obj=block(root,pos,Vector3.ONE,tint)
	if shared_meshes.has("oval"):
		obj.mesh=shared_meshes.oval
		obj.scale=size
		return obj
	var sphere=SphereMesh.new()
	sphere.radial_segments=9
	sphere.rings=4
	sphere.height=1
	sphere.radius=.5
	shared_meshes.oval=sphere
	obj.mesh=sphere
	obj.scale=size
	return obj

static func person(root:Node3D, coat:String, undead=false) -> Node3D:
	var body=joint(root,Vector3.ZERO,"Walker")
	var fabric="cc6b31" if coat=="ffb43e" else coat
	var skin="91ad72" if undead else ["df9d69","be805b","e7af85","a76a4e"][coat.hex_to_int()%4]
	var dark="242936"
	var hair=["392b2c","633827","402e23","8c5236"][coat.hex_to_int()%4]
	for i in [-1,1]:
		var leg=joint(body,Vector3(.128*i,.86,0),"LegL" if i<0 else "LegR")
		block(leg,Vector3(0,-.34,0),Vector3(.236,.73,.302),"344859" if not undead else "444244")
		block(leg,Vector3(0,-.735,-.045),Vector3(.242,.24,.385),dark)
		block(leg,Vector3(i*.107,-.22,.012),Vector3(.064,.18,.24),"465662")
		var arm=joint(body,Vector3(i*.355,1.39,0),"Left" if i<0 else "Right")
		block(arm,Vector3(0,-.13,0),Vector3(.195,.391,.295),fabric)
		block(arm,Vector3(0,-.396,-.045),Vector3(.171,.28,.21),skin if undead else fabric).rotation.x=.32
		block(arm,Vector3(0,-.59,-.13),Vector3(.176,.185,.205),skin if undead else dark)
		arm.rotation.x=1.28 if undead else .12
		block(arm,Vector3(0,-.254,0),Vector3(.202,.063,.3),"743430" if undead else "e5c694")
	block(body,Vector3(0,1.145,0),Vector3(.506,.625,.368),fabric)
	block(body,Vector3(0,.928,0),Vector3(.535,.095,.396),"392e2d")
	block(body,Vector3(0,.928,-.21),Vector3(.108,.077,.028),"d0ad67")
	var head=joint(body,Vector3(0,1.66,-.106 if undead else 0),"Head")
	block(head,Vector3.ZERO,Vector3(.436,.429,.41),skin)
	block(head,Vector3(0,.188,.012),Vector3(.466,.095,.44),hair)
	block(head,Vector3(0,.067,.182),Vector3(.45,.2,.08),hair)
	for i in [-1,1]:
		block(head,Vector3(i*.21,.086,.02),Vector3(.05,.157,.352),hair)
		block(head,Vector3(i*.095,-.014,-.211),Vector3(.059,.069,.023),"ffdc68" if undead else dark)
		block(head,Vector3(i*.096,.046,-.216),Vector3(.099,.024,.021),hair).rotation.z=i*(.4 if undead else .09)
		if not undead: block(body,Vector3(i*.168,1.21,-.19),Vector3(.066,.466,.044),"38434a")
	block(head,Vector3(0,-.121,-.21),Vector3(.16,.092 if undead else .019,.02),"492827" if undead else "854e3b")
	if undead:
		head.rotation.z=.19
		block(head,Vector3(-.03,-.094,-.226),Vector3(.074,.029,.026),"dddbc0")
		block(body,Vector3(-.065,1.25,-.186),Vector3(.19,.26,.024),"622e32").rotation.z=.22
		body.rotation.z=.09
	else:
		block(body,Vector3(0,1.437,0),Vector3(.49,.111,.419),"323f45")
		if coat=="ffb43e":
			block(head,Vector3(0,.221,0),Vector3(.491,.167,.478),"294547")
			block(head,Vector3(0,.159,-.24),Vector3(.48,.044,.23),"213439")
		var vest=joint(body,Vector3.ZERO,"Vest")
		block(vest,Vector3(0,1.2,0),Vector3(.57,.45,.48),"28312b")
		var bag=joint(body,Vector3.ZERO,"Bag")
		block(bag,Vector3(0,1.23,.26),Vector3(.56,.64,.34),"554739")
		block(bag,Vector3(0,1.17,.423),Vector3(.415,.32,.094),"766147")
		block(bag,Vector3(0,1.5,.34),Vector3(.64,.16,.17),"887554")
		for i in [-1,1]:
			block(bag,Vector3(.151*i,1.36,.452),Vector3(.052,.47,.055),"372e28")
	return body

static func hatchet(root:Node3D)->Node3D:
	var h=joint(root,Vector3.ZERO,"Hatchet")
	block(h,Vector3(0,.135,0),Vector3(.046,.59,.049),"955733")
	block(h,Vector3(0,.355,-.03),Vector3(.073,.113,.185),"41444a")
	block(h,Vector3(0,.343,-.147),Vector3(.054,.153,.102),"707778").rotation.x=-.17
	block(h,Vector3(0,.34,-.204),Vector3(.029,.163,.019),"c3c6b8").rotation.x=-.17
	for i in 5: block(h,Vector3(0,-.115+i*.035,0),Vector3(.054,.028,.056),"322b26")
	return h

static func hands(camera:Node3D)->Node3D:
	var n=joint(camera,Vector3.ZERO,"Grip")
	block(n,Vector3(.06,-.105,.195),Vector3(.176,.184,.48),"bf612c").rotation.x=.46
	block(n,Vector3(.025,-.03,.047),Vector3(.153,.167,.185),"262829")
	for i in 4:
		block(n,Vector3(-.016,.031-i*.026,-.012),Vector3(.079,.033,.077),"433831")
	block(n,Vector3(.044,-.035,.112),Vector3(.183,.192,.072),"202b31").rotation.x=.46
	hatchet(n).rotation.x=-.32
	for m in n.find_children("*","MeshInstance3D",true,false):
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

static func camp(root:Node3D):
	for side in [-1,1]:
		block(root,Vector3(side*.63,.86,0),Vector3(.1,2.2,2.8),"cf954f").rotation.z=side*.65
	block(root,Vector3(1.95,.36,.7),Vector3(1.1,.72,.76),"74442b")
	block(root,Vector3(1.95,.76,.7),Vector3(1.17,.12,.8),"dea75f")
	for i in range(8):
		block(root,Vector3(cos(i)*.56,.14,2.3+sin(i)*.56),Vector3(.35,.25,.35),"635c59")
	block(root,Vector3(0,.51,2.3),Vector3(.8,1,1),"ff892e",true)
	var fire=OmniLight3D.new()
	root.add_child(fire)
	fire.position=Vector3(0,1,2.3)
	fire.light_color=Color("ff9238")
	fire.light_energy=3

static func landscape(root:Node3D):
	var ground=block(root,Vector3.DOWN*.22,Vector3(104,.4,104),"696f46")
	var tex=NoiseTexture2D.new()
	tex.width=128
	tex.height=128
	var noise=FastNoiseLite.new()
	noise.frequency=.104
	tex.noise=noise
	tex.color_ramp=Gradient.new()
	tex.color_ramp.add_point(.33,Color("96b656"))
	tex.color_ramp.add_point(.51,Color("7eaa51"))
	tex.color_ramp.set_color(0,Color("b4bd69"))
	tex.color_ramp.set_color(3,Color("518949"))
	tex.color_ramp.offsets=PackedFloat32Array([0,.33,.51,1])
	ground.material_override=ground.material_override.duplicate()
	ground.material_override.albedo_color=Color.WHITE
	ground.material_override.albedo_texture=tex
	block(root,Vector3(0,0,-6),Vector3(104,.025,3),"525863")
	for i in range(-17,18):
		block(root,Vector3(i*3,.02,-6),Vector3(1.45,.02,.1),"edcf91")
	block(root,Vector3(0,-.52,0),Vector3(260,.5,260),"398ba1")
	for i in 550:
		var p=Vector3(randf_range(-25,25),.06,randf_range(-25,25))
		if abs(p.z+6)<1.6: continue
		instance_at(p,Vector3(.13,randf_range(.12,.38),.12),["c4bc65","536936","aab461"].pick_random())
	for side in [-1,1]:
		instance_at(Vector3(0,.015,-6+side*1.38),Vector3(104,.015,.05),"f4ead1")
		instance_at(Vector3(0,-.008,-6+side*1.69),Vector3(104,.015,.39),"b4a57b")
		for i in range(-5,6):
			var p=Vector3(i*5,0,-6+side*1.89)
			instance_at(p+Vector3.UP*.26,Vector3(.095,.52,.1),"edebd6")
			instance_at(p+Vector3.UP*.443,Vector3(.1,.09,.11),"c85636")
	for p in [Vector3(-10,0,-9),Vector3(14,0,-3)]:
		var paint="be4830" if p.x<0 else "387c91"
		block(root,p+Vector3.UP*.51,Vector3(3.6,.59,1.55),paint)
		block(root,p+Vector3(-.12,1.07,0),Vector3(2.12,.54,1.46),"274452")
		block(root,p+Vector3(-.12,1.37,0),Vector3(2.21,.096,1.51),paint)
		for j in [-1,0,1]:
			block(root,p+Vector3(j*1.03-.12,1.062,0),Vector3(.092,.56,1.495),paint)
		for x in [-1,1]:
			block(root,p+Vector3(x*1.81,.35,0),Vector3(.13,.15,1.59),"303540")
			block(root,p+Vector3(x*1.81,.58,0),Vector3(.04,.18,.76),"363e44")
			for z in [-1,1]:
				block(root,p+Vector3(x*1.81,.62,z*.572),Vector3(.06,.172,.31),"ffe8a3" if x>0 else "7e2824")
				block(root,p+Vector3(x*1.13,.3,z*.79),Vector3(.62,.6,.16),"252626")
				block(root,p+Vector3(x*1.13,.3,z*.885),Vector3(.329,.309,.053),"98a2a3")

static func outskirts(root:Node3D):
	for i in 38:
		var angle=TAU*i/38
		var p=Vector3(cos(angle),0,sin(angle))*randf_range(99,125)
		instance_at(p,Vector3(38,randf_range(9,24),38),"425555",true)
	for i in 110:
		var angle=TAU*i/110
		var p=Vector3(cos(angle),0,sin(angle))*randf_range(81,88)
		instance_at(p,Vector3(5,randf_range(7,15),5),"253d37",true)
	for x in [-19,-6,9,20]:
		block(root,Vector3(x,3,-8),Vector3(.18,6,.18),"53453c")
		block(root,Vector3(x,5.63,-8),Vector3(.2,.18,2.4),"483d34")
		for z in [-9,-7]:
			block(root,Vector3(x,5.8,z),Vector3(.15,.25,.15),"889697")
	for p in [Vector3(-11,0,-15),Vector3(5,0,-14),Vector3(17,0,-18)]:
		for side in [-1,1]:
			block(root,p+Vector3(0,3.54,side*1.17),Vector3(6.6,.24,2.86),"533f37").rotation.x=side*.51
			block(root,p+Vector3(1.86*side,1.69,2.02),Vector3(1.26,1.22,.11),"243439")
			block(root,p+Vector3(1.86*side,1.69,2.11),Vector3(1.54,.18,.06),"73533e").rotation.z=.34*side
		block(root,p+Vector3(1.7,4.2,-.63),Vector3(.48,2,.56),"79483a")

static func pistol(parent:Node3D):
	var gun=joint(parent,Vector3.ZERO,"Sidearm")
	block(gun,Vector3(0,.068,-.077),Vector3(.066,.082,.268),"33393c")
	block(gun,Vector3(0,.1,-.077),Vector3(.065,.037,.27),"66717a")
	block(gun,Vector3(0,-.013,0),Vector3(.055,.175,.08),"242628").rotation.x=-.22
	block(gun,Vector3(0,.126,-.17),Vector3(.011,.013,.024),"e3b571")
	var flash=joint(gun,Vector3(0,.083,-.264),"Flash")
	flash.hide()
	for i in 2:
		var ray=block(flash,Vector3.ZERO,Vector3(.158,.033,.138),"ffda71")
		ray.rotation.z=.78+PI*.5*i
		ray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return gun

static func outfit(body,g):
	if not body.has_node("ArtificialArm"):
		var arm=joint(body,Vector3(-.32,1.39,0),"ArtificialArm")
		block(arm,Vector3(0,-.28,0),Vector3(.1,.57,.13),"899a97")
		oval(arm,Vector3(0,-.32,0),Vector3(.17,.14,.18),"413d36")
		block(arm,Vector3(0,-.61,0),Vector3(.12,.14,.13),"343d40")
		var leg=joint(body,Vector3(-.128,.86,0),"ArtificialLeg")
		block(leg,Vector3(0,-.39,0),Vector3(.12,.73,.12),"9ba8a3")
		oval(leg,Vector3(0,-.4,0),Vector3(.17,.18,.19),"463a33")
		block(leg,Vector3(0,-.78,-.04),Vector3(.19,.14,.31),"303735")
		for id in ["LegL","LegR"]:
			var boot=block(body.get_node(id),Vector3(0,-.71,-.045),Vector3(.216,.28,.346),"805336")
			boot.name="Boot"
	body.get_node("Bag").visible=g.inv.equipped.has("pack")
	body.get_node("Vest").visible=g.inv.equipped.has("vest")
	body.get_node("ArtificialArm").visible=g.prosthesis and not g.hero.get_node("Left").visible
	body.get_node("ArtificialLeg").visible=g.prosthesis and g.leg_lost
	for id in ["LegL","LegR"]:
		body.get_node(id+"/Boot").visible=g.inv.equipped.has("boots")
