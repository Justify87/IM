extends SceneTree
# This benchmark times only the authoritative simulation, never the renderer.
func _initialize():
 var terrain=load("res://terrain.gd").new()
 terrain.setup()
 print("active_start,scenario,run,active_end,p50_ms,p95_ms,p99_ms")
 for count in [50,150,300]:
  for scene in ["idle","march","battle"]:
   for trial in 3:
    var sim=load("res://match.gd").new()
    sim.land=terrain
    for side in 2:
     var sign_x=1 if side else -1
     sim.leaders.append(sim.add(0,side,Vector2(sign_x*270,0)))
     var added=1
     for i in range(600):
      if added>=count/2:break
      var x=(10 if scene=="battle" else 164)+floori(i/10.)*5
      var p=Vector2(sign_x*x,43+i%10*5)
      if not terrain.passable(terrain.cell(p)):continue
      var a=sim.add(i%3+1,side,p)
      if scene!="idle":sim.command(a,Vector2(-p.x,p.y),"attack" if scene=="battle" else "move")
      added+=1
    var times=[]
    var start=sim.all.size()
    for i in 100:
     var now=Time.get_ticks_usec()
     sim.tick(.05)
     times.append((Time.get_ticks_usec()-now)*.001)
    times.sort()
    print("%d,%s,%d,%d,%.3f,%.3f,%.3f"%[start,scene,trial+1,sim.all.size(),times[49],times[94],times[98]])
 terrain.free()
 quit()
