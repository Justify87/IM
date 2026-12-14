extends SceneTree
func _initialize():
 call_deferred("go")
func go():
 var main=load("res://Main.tscn").instantiate()
 root.add_child(main)
 main.action("play")
 main.action("fac")
 main.production(2)
 main.action("cmd")
 main.order(Vector2(245,0),"attack")
 for j in 1600:
  main._process(.1)
  if j%40==0:await process_frame
  if main.m.result:break
 print("Integration ",main.m.time," ",main.m.result)
 main.shutdown()
