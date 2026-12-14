extends SceneTree
func _initialize():
 var t=load("res://terrain.gd").new()
 t.setup()
 var m=load("res://match.gd").new()
 m.setup(t)
 var u=m.all[2]
 var cash=m.stock[0]
 m.produce(2,0,[])
 m.factory(u,.1)
 assert(m.stock[0]==cash-Vector2(95,65))
 m.cancel(u,0)
 assert(m.stock[0]==cash)
 m.cancel(u,0)
 assert(m.stock[0]==cash)
 for j in [-17,17]:
  var path=t.nav.get_id_path(Vector2i(-65,0),Vector2i(0,j))
  print("Route leg ",j," ",path.size())
  assert(path.size()>0)
 m.leaders[0].hp=0
 m.leaders[1].hp=0
 m.resolve()
 assert(m.result=="DRAW")
 print("Refund / routes / draw OK")
 t.free()
 quit()
