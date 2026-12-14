extends SceneTree
func _initialize():call_deferred("run")
func run():
 var main=load("res://Main.tscn").instantiate()
 root.add_child(main)
 main.set_process(false)
 main.ui.hide();main.markers.hide()
 var u=main.m.leaders[0]
 u.p=Vector2(-260,26)
 u.before=u.p
 main.v.actors[u.id].walker.feet[0].lock=null
 main.m.command(u,Vector2(-172,26),"move")
 main.distance=17
 main.orbit=.18
 for i in 96:
  if i==59:main.m.command(u,u.p,"hold")
  if i==66:main.m.add(2,1,u.p+Vector2(27,8))
  main.timer+=1./24.
  while main.timer>=.05:
   main.m.tick(.05)
   main.timer-=.05
  main.focus=u.before.lerp(u.p,main.timer/.05)
  main.camera()
  main.v.update(1./24.,[],main.timer/.05)
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://")+"../frames/%03d.jpg"%i,.91)
 main.shutdown()
