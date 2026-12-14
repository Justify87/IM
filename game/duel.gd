extends SceneTree
func _initialize():
 var t=load("res://terrain.gd").new()
 t.setup()
 var m=load("res://match.gd").new()
 m.setup(t)
 var peak=0
 for i in 12000:
  m.tick(.05)
  peak=maxi(peak,m.all.size())
  if m.result:break
  m.ai(0)
  m.ai(1)
  if i%1200==0:print(m.time," ",m.all.size()," ",m.wave)
 print(m.result," ",m.time," peak ",peak)
 t.free()
 quit(0 if m.result else 1)
