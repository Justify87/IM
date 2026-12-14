extends SceneTree
func _initialize():call_deferred("run")
func run():
 var main=load("res://Main.tscn").instantiate()
 root.add_child(main)
 main.set_process(false)
 main.ui.hide();main.markers.hide()
 var u=main.m.leaders[0]
 main.m.command(u,Vector2(-172,0),"move")
 main.distance=19
 main.orbit=-.36
 for i in 74:
  main.timer+=1./24.
  while main.timer>=.05:
   main.m.tick(.05)
   main.timer-=.05
  main.focus=u.before.lerp(u.p,main.timer/.05)
  main.camera()
  main.v.update(1./24.,[u.id],main.timer/.05)
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://")+"../frames/%03d.jpg"%i,.91)
 main.shutdown()
