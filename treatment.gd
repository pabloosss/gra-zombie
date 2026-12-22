extends RefCounted
const Art=preload("res://art.gd")
var actor
var saw

func setup(g):
	actor=Art.person(g,"ffb43e")
	actor.hide()
	saw=Art.joint(actor.get_node("Right"),Vector3(0,-.59,-.13),"Saw")
	Art.block(saw,Vector3.ZERO,Vector3(.095,.17,.08),"db8435")
	Art.block(saw,Vector3(-.25,0,0),Vector3(.45,.095,.03),"c0cccf")
	for i in 10:
		Art.block(saw,Vector3(-.06-.043*i,-.05,0),Vector3(.029,.03,.025),"85989b").rotation.z=.78

func animate(g):
	actor.visible=g.procedure>0
	if not actor.visible: return
	g.hero.hide()
	g.grip.hide()
	Art.outfit(actor,g)
	var t=1.0-g.procedure/(2.0 if g.procedure_cost=="doctor" else 4.0)
	var bend=smoothstep(0,.23,t)
	var stroke=sin(t*TAU*6)*bend*(1-smoothstep(.82,.98,t))
	var leg=g.wound=="noga"
	var tilt=-.42*bend
	actor.rotation=Vector3(tilt,g.yaw,0)
	actor.position=g.hero.position+Vector3.UP*(.86-.48*bend)-actor.basis.y*.86
	for id in ["LegL","LegR"]:
		actor.get_node(id).rotation.x=1.19*bend-tilt
	actor.get_node("Left").rotation.x=(.88 if leg else 1.37)*bend
	var arm=actor.get_node("Right")
	arm.rotation=Vector3((.76 if leg else 1.32)*bend+.15*stroke,0,-.34*bend+.18*stroke)
	saw.global_basis=Basis(Vector3.UP,g.yaw)*Basis(Vector3.BACK,.29-.08*stroke)
	var focus=g.hero.position+Vector3.UP*(1.02-.36*bend)
	for angle in [.55,-.55,1.4,-1.4,2.4,-2.4,0.0]:
		var offset=Vector3(0,.76,-2.12).rotated(Vector3.UP,g.yaw+angle)
		g.cam.position=focus+offset
		if g.clear_path(g.hero.position,g.cam.position) and not g.obstructed(g.cam.position): break
	g.cam.look_at(focus)
