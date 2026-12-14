extends SceneTree
func _initialize():
 var land=load("res://terrain.gd").new()
 land.setup()
 var failures=0
 for side in [-1,1]:
  for lane in [-1,1]:
   var sim=load("res://match.gd").new()
   sim.land=land
   sim.leaders=[sim.add(0,0,Vector2(-280,0)),sim.add(0,1,Vector2(280,0))]
   var convoy=[]
   for i in 12:
    var p=Vector2(side*(260+(i%4-2)*8),lane*(64+(i/4-1)*8))
    var a=sim.add(2,0,p)
    convoy.append(a)
    sim.command(a,Vector2(-p.x+side*(i%4-2)*16,p.y),"move")
   var done=0
   for tick in 1600:
    sim.tick(.05)
    done=0
    for a in convoy:
     if a.p.distance_to(a.goal)<6:done+=1
    if done==convoy.size():break
   print("side ",side," lane ",lane," reached ",done," / 12 at ",sim.time)
   for a in convoy:
    if a.p.distance_to(a.goal)>6:print(a.id," ",a.p," -> ",a.goal," ",a.order," ",a.path.size())
   if done!=convoy.size():failures+=1
 land.free()
 quit(failures)
