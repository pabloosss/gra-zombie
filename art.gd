extends RefCounted

static func block(root:Node3D, pos:Vector3, size:Vector3, color:String, cone=false) -> MeshInstance3D:
	var m=MeshInstance3D.new()
	if cone:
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
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	m.material_override=mat
	root.add_child(m)
	m.position=pos
	return m

static func person(root:Node3D, coat:String, undead=false) -> Node3D:
	var body=Node3D.new()
	root.add_child(body)
	for i in [-1,1]:
		block(body,Vector3(i*.16,.32,0),Vector3(.24,.64,.31),"242b35")
		var arm=block(body,Vector3(i*.39,1,-.28 if undead else 0),Vector3(.18,.67,.22),coat)
		arm.name="Left" if i==-1 else "Right"
		if undead: arm.rotation.x=PI/2
	block(body,Vector3(0,.96,0),Vector3(.6,.79,.42),coat)
	block(body,Vector3(0,1.58,0),Vector3(.48,.47,.47),"afc68b" if undead else "e5b28a")
	block(body,Vector3(0,1.83,0),Vector3(.54,.16,.53),"443737" if undead else coat)
	if not undead: block(body,Vector3(0,1,.29),Vector3(.46,.59,.22),"564634")
	return body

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
	block(root,Vector3.DOWN*.22,Vector3(52,.4,52),"889755")
	block(root,Vector3(0,0,-6),Vector3(52,.025,3),"656260")
	for i in range(-8,9):
		block(root,Vector3(i*3,.02,-6),Vector3(1.45,.02,.1),"edcf91")
	block(root,Vector3(0,-.52,0),Vector3(140,.5,140),"387d89")
	for i in 550:
		var p=Vector3(randf_range(-25,25),.06,randf_range(-25,25))
		if abs(p.z+6)<1.6: continue
		block(root,p,Vector3(.13,randf_range(.12,.38),.12),["c4bc65","536936","aab461"].pick_random())
	for p in [Vector3(-10,0,-9),Vector3(14,0,-3)]:
		block(root,p+Vector3.UP*.43,Vector3(3.6,.68,1.55),"923e32")
		block(root,p+Vector3.UP*.98,Vector3(1.95,.65,1.44),"394d51")
		for x in [-1,1]:
			for z in [-1,1]:
				block(root,p+Vector3(x,.3,z*.79),Vector3(.62,.6,.16),"252626")
