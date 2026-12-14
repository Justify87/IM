extends SceneTree
var game
var failures=0
func _initialize():call_deferred("run")
func check(ok,desc):
 print("PASS " if ok else "FAIL ",desc)
 if not ok:failures+=1
func inspect_ui(tag):
 for i in 3:await process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://")+"../QA/"+tag+".jpg",.94)
 if game.menu:return
 var r=game.ui.bottom.get_global_rect()
 check(r.position.x>=0 and r.position.y>=0 and r.end.x<game.ui.radar.global_position.x,tag+" layout")
func run():
 game=load("res://Main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.m.tick(.05)
 game._process(.01)
 await inspect_ui("menu")
 game.action("play")
 game.distance=26
 game.wanted=26
 game._process(.01)
 await inspect_ui("commander")
 game.ui.choose(1)
 game._process(.01)
 await inspect_ui("build")
 var sim=game.m
 var second=sim.add(4,0,Vector2(-288,64))
 game.action("fac")
 for i in 10:game.production(i%3+1)
 game._process(.1)
 var f=sim.all[2]
 check(f.queue.size()+second.queue.size()==10 and absf(f.load_time()-second.load_time())<=9,"work balance")
 await inspect_ui("production")
 var cash=sim.stock[0]
 var k=f.queue[0]
 sim.promote(f,1)
 check(f.queue[0]==k,"in-progress job locked")
 sim.cancel(f,0)
 check(sim.stock[0]==cash+Vector2(sim.COST[k],sim.POWER[k]),"refund exact")
 var site=Vector2(-288,-32)
 var reason=sim.build(7,0,site)
 check(reason=="","extractor on deposit")
 var id=sim.serial
 var credit=sim.abort_build(id)
 check(credit==Vector2(120,75) and not sim.all.has(id) and sim.abort_build(id)==Vector2.ZERO,"construction cancel once")
 game.ui.invoke("Commander")
 game.ui.invoke("Stop")
 check(sim.leaders[0].order=="stop","cease fire")
 game.ui.invoke("Hold")
 check(sim.leaders[0].order=="hold","hold")
 game.ui.invoke("Pulse")
 game.ui.invoke("Pulse")
 check(not sim.leaders[0].manual,"pulse cancellation")
 game.ui.overview()
 game.distance=game.wanted
 game._process(.01)
 await inspect_ui("strategic")
 game.ui.pause_game()
 for page in [1,2,3]:
  game.ui.set_page(page)
  game._process(.01)
  await inspect_ui("settings"+str(page))
 game.v.stop_audio()
 await create_timer(.3).timeout
 quit(failures)
