extends SceneTree
func _initialize():
 var t=load("res://terrain.gd").new()
 t.setup()
 var m=load("res://match.gd").new()
 m.setup(t)
 for p in m.SITES:
  if p.y==32:continue
  var best=INF
  var dest=p
  for i in range(-5,6):
   for j in range(-5,6):
    var q=p+Vector2(i,j)*4
    if q.distance_to(p)>=best:continue
    var ok=true
    for side in [-1,1]:
     var r=q*Vector2(side,1)
     for c in m.footprint(7,r):
      if not t.passable(c) or absf(t.height(Vector2(c)*4)-t.height(r))>1.3:ok=false
    if ok:best=q.distance_to(p);dest=q
  print(p," ",dest," ",best)
 t.free()
 quit()
