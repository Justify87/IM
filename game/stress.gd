extends SceneTree
func _initialize():
 var t=load("res://terrain.gd").new()
 t.setup()
 var m=load("res://match.gd").new()
 m.setup(t)
 for s in 2:
  for i in 200:
   var p=Vector2((75+i%20*5)*(1 if s else -1),44+floor(i/20.)*5)
   if t.passable(t.cell(p)):
    var a=m.add(i%3+1,s,p)
    m.command(a,Vector2(-p.x,p.y),"attack")
 var now=Time.get_ticks_msec()
 print(m.all.size())
 for i in 300:m.tick(.05)
 print(m.all.size()," 300 ticks ms ",Time.get_ticks_msec()-now)
 t.free()
 quit()
