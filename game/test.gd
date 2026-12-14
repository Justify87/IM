extends SceneTree
func _initialize():
 var t=load("res://terrain.gd").new()
 t.setup()
 var m=load("res://match.gd").new()
 m.setup(t)
 for p in m.sites:print(p," ",t.passable(t.cell(p)))
 for i in 12000:
  m.tick(.05)
  if m.result:break
  m.ai(1)
  if i%600==0:print(m.time," ",m.all.size()," ",m.leaders[0].hp," ",m.wave)
 print(m.result," ",m.time)
 t.free()
 quit()
