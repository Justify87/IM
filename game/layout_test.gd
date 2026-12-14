extends SceneTree
# Exercise layout containers independent of the host monitor resolution.
func _initialize():call_deferred("run")
func run():
 var g=load("res://Main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.action("play")
 var failures=0
 var count=0
 var f=g.m.all[2]
 for i in 12:f.queue.append(3)
 for res in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3440,1440),Vector2i(3840,2160)]:
  var factor=minf(res.x/1600.,res.y/900.)
  for scale_ui in [.85,1.,1.15]:
   g.ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
   g.ui.size=Vector2(res)/(factor*scale_ui)
   g.ui.position=Vector2.ZERO
   for page in [0,1,2,3,4,5,6]:
    g.menu=page>=3
    g.ui.page=maxi(0,page-3)
    g.ui.tab=page if page<3 else 0
    g.ui.sign_=""
    g.ui.refresh()
    for i in 3:await process_frame
    var bounds=Rect2(Vector2.ZERO,g.ui.size).grow(2.)
    for b in g.ui.find_children("*","Button",true,false):
     if b.is_visible_in_tree() and not bounds.encloses(b.get_global_rect()):
      print("FAIL ",res," / ",scale_ui," / ",b.text,b.get_global_rect(),bounds)
      failures+=1
    if not g.menu and g.ui.bottom.get_global_rect().intersects(g.ui.radar.get_global_rect()):
     failures+=1
     print("FAIL collision ",res," ",scale_ui)
    count+=1
 print(count," layouts, ",failures," failures")
 g.v.stop_audio()
 await create_timer(.3).timeout
 quit(int(failures>0))
