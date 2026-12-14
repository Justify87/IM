extends SceneTree
func _initialize():
 var t=load("res://terrain.gd").new()
 t.setup()
 var sim=load("res://match.gd").new()
 sim.setup(t)
 var failed=0
 for p in sim.sites:
  if p.y==32 and absf(p.x)==288:continue
  for c in sim.footprint(7,p):
   if not t.passable(c) or absf(t.height(Vector2(c)*4)-t.height(p))>1.3:failed+=1
 for z in [-17,17]:
  var costs=[]
  for side in [-1,1]:
   var path=t.nav.get_id_path(Vector2i(side*65,0),Vector2i(0,z))
   var length=0.
   for i in range(1,path.size()):length+=Vector2(path[i]-path[i-1]).length()*4
   if not path:failed+=1
   costs.append(length)
  print("corridor ",z," metres ",costs)
  if absf(costs[0]-costs[1])>.05*costs.max():failed+=1
 for p in [Vector2(288,-32),Vector2(220,60),Vector2(220,-56),Vector2(136,56),Vector2(136,-56)]:
  var costs=[]
  for side in [-1,1]:
   var path=t.nav.get_id_path(Vector2i(65*side,0),t.cell(p*Vector2(side,1)))
   var length=0.
   for i in range(1,path.size()):length+=Vector2(path[i]-path[i-1]).length()*4
   if not path:failed+=1
   costs.append(length)
  print(p," metres ",costs)
  if absf(costs[0]-costs[1])>.05*costs.max():failed+=1
 print("Failures ",failed)
 t.free()
 quit(failed)
