extends Node3D
var t=preload("res://terrain.gd").new()
var m=preload("res://match.gd").new()
var v=preload("res://view.gd").new()
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var ui=preload("res://Console.tscn").instantiate()
var markers=preload("res://overlay.gd").new()
var focus=Vector2(-260,0)
var distance=83.
var wanted=83.
var orbit=0.
var anchor=null
var cursor=Vector2.ZERO
var selected=[]
var groups={}
var drag=null
var mode=-1
var menu=true
var started=false
var timer=0.
var msg=""
var until=0.
var test=OS.has_feature("editor") and OS.get_cmdline_user_args().has("capture")
var frame=0
var speed=1.
var aggregate=false
var closing=false
var finish_time=0.
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST:shutdown()
func shutdown():
 if closing:return
 closing=true
 menu=true
 v.stop_audio()
 await get_tree().create_timer(.25).timeout
 get_tree().quit()
func _ready():
 get_tree().auto_accept_quit=false
 add_child(t)
 t.setup()
 m.setup(t)
 add_child(v)
 v.setup(m,t)
 add_child(cam)
 cam.fov=49
 cam.near=.35
 cam.far=2400
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("de9576")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("abb3cb")
 env.ambient_light_energy=.63
 env.tonemap_exposure=.78
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.glow_enabled=true
 env.glow_intensity=.24
 env.fog_enabled=true
 env.fog_light_color=Color("f1af86")
 cam.environment=env
 sun.rotation_degrees=Vector3(-36,-47,0)
 sun.light_color=Color("ffe1c1")
 sun.light_energy=1.38
 sun.shadow_enabled=true
 add_child(sun)
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(markers)
 markers.setup(self)
 layer.add_child(ui)
 selected=[1]
 if test:menu=false;m.tick(.05)
 camera()
 v.update(0,selected)
 ui.setup(self)
 if OS.get_cmdline_user_args().has("validation"):
  call_deferred("validate_export")
func validate_export():
 set_process(false)
 action("play")
 action("fac")
 production(3)
 action("cmd")
 order(Vector2(-224,60),"attack")
 for j in 12000:
  m.tick(.05)
  if not m.result:m.ai(1)
  if j%10==0 or m.result:
   selected=selected.filter(func(id):return m.all.has(id))
   v.update(.05,selected)
   ui.refresh()
  if j%200==0:await get_tree().process_frame
  if m.result:break
 print("Pack validation | ",m.time," | ",m.result," | actors ",v.actors.size())
 closing=true
 v.stop_audio()
 await get_tree().create_timer(.4).timeout
 get_tree().quit(0 if m.result else 1)
func camera():
 var a=lerpf(.54,PI*.499,smoothstep(18,390,distance))
 var center=t.xyz(focus,3.8*(1-smoothstep(20,65,distance)))
 cam.position=center+Vector3(sin(orbit)*cos(a),sin(a),cos(orbit)*cos(a))*distance
 cam.look_at(center)
 cam.environment.fog_density=.037/distance
 sun.directional_shadow_max_distance=distance*1.72+40
 v.zoom=distance
func screen(u):
 return cam.unproject_position(t.xyz(u.before.lerp(u.p,clampf(timer/.05,0,1)),[5,1.3,1.6,1.6,2,3,2,4][u.k]))
func pick(s,side):
 var best=null
 var near=INF
 for u in m.all.values():
  if u.side!=side or cam.is_position_behind(t.xyz(u.p)):continue
  var d=screen(u).distance_to(s)
  if d<near and d<maxf(15,m.RAD[u.k]*ui.size.y/distance*1.25):best=u;near=d
 return best
func note(s):
 msg=s
 until=m.time+3
 v.sound(8)
func factories():
 return selected.filter(func(id):return m.all.has(id) and m.all[id].k==4)
func production(k):
 for j in (5 if Input.is_key_pressed(KEY_SHIFT) else 1):
  if not m.produce(k,0,factories()):note("No operational factory");return
 note(m.TITLE[k]+" queued")
func order(p,kind,id=-1):
 var movable=selected.filter(func(n):return m.all.has(n) and m.all[n].k<4)
 var factories_=selected.filter(func(n):return m.all.has(n) and m.all[n].k==4)
 var cols=ceili(sqrt(movable.size()))
 var i=0
 var spacing=8.
 movable.sort_custom(func(a,b):return m.all[a].p.y<m.all[b].p.y)
 var ordered=[]
 for row_start in range(0,movable.size(),maxi(cols,1)):
  var line=movable.slice(row_start,row_start+cols)
  line.sort_custom(func(a,b):return m.all[a].p.x<m.all[b].p.x)
  ordered.append_array(line)
 for n in ordered+factories_:
  var u=m.all[n]
  var off=Vector2.ZERO
  if u.k<4:
   off=Vector2(i%cols-(cols-1)*.5,i/cols-(ceili(float(movable.size())/cols)-1)*.5)*spacing
  if u.k==4 and kind in ["stop","hold"]:continue
  var dest=(p+off).clamp(Vector2(-316,-176),Vector2(316,176))
  if u.k<4 and Input.is_key_pressed(KEY_SHIFT) and (u.path or u.focus!=-1) and kind in ["attack","move"]:
   u.backlog.append([dest,kind,id])
  else:
   u.backlog.clear()
   m.command(u,dest,kind,id)
   if u.order=="blocked":continue
  i+=1
 note(kind.to_upper()+"   /   "+str(i) if i else "Select a mobile unit or factory")
 mode=-1
func site(p):
 if mode==7:
  var best=p
  var near=maxf(8,distance*.027)
  for q in m.sites:
   if q.distance_to(p)<near:near=q.distance_to(p);best=q
  return best
 return Vector2(t.cell(p))*4
func action(s):
 var c=m.leaders[0]
 match s:
  "play":menu=false;started=true;get_viewport().gui_release_focus()
  "restart":ui.restart()
  "quit":shutdown()
  "stop":order(Vector2.ZERO,"stop")
  "undo":
   for id in selected:
    if m.all.has(id) and m.all[id].backlog:m.all[id].backlog.pop_back()
  "menu":menu=true
  "auto":c.auto=not c.auto
  "over":c.manual=not c.manual;note("Pulse armed • requires 150 energy and a target" if c.manual else "Manual request withdrawn")
  "cmd":selected=[1];focus=c.p;anchor=null;wanted=minf(wanted,90)
  "fac":
   selected=[]
   for u in m.all.values():
    if u.side==0 and u.k==4:selected.append(u.id)
  "attack":mode=9
  "hold":order(Vector2.ZERO,"hold")
  _:
   if s.to_int() in [1,2,3]:production(s.to_int())
   elif s.to_int() in [4,5,6,7]:mode=s.to_int()
func max_zoom():
 return maxf(417,740*ui.size.y/ui.size.x)
func _unhandled_input(e):
 if e is InputEventKey:
  ui.key_event(e)
  return
 if menu or m.result:return
 if e is InputEventMouseMotion:
  if Input.is_key_pressed(ui.keys.Orbit):orbit-=e.relative.x*.006;anchor=null
  elif e.button_mask&MOUSE_BUTTON_MASK_MIDDLE:
   focus+=t.pick(cam,e.position-e.relative)-t.pick(cam,e.position)
   anchor=null
 if not e is InputEventMouseButton:return
 var s=e.position
 var p=t.pick(cam,s)
 if e.pressed:
  match e.button_index:
   4,5:
    cursor=s
    anchor=p
    wanted=clampf(wanted*(.81 if e.button_index==4 else 1/.81),16, maxf(417,740*ui.size.y/ui.size.x))
   2:
    if mode!=-1:mode=-1;return
    var u=pick(s,1)
    if u:order(u.p,"attack",u.id)
    else:order(p,"move")
   1:
    if mode==9:order(p,"attack")
    elif mode>=4:
     var reason=m.build(mode,0,site(p))
     if reason:note(reason)
     else:
      note(m.TITLE[mode]+" deployed")
      if not e.shift_pressed:mode=-1
    elif e.double_click:
     var peer=pick(s,0)
     if peer:
      selected=[]
      for a in m.all.values():
       if a.side==0 and a.k==peer.k and cam.is_position_in_frustum(t.xyz(a.p)):selected.append(a.id)
     drag=null
    elif aggregate and distance>155:
     for cluster in markers.clusters.values():
      if cluster.pos.distance_to(s)<15 and cluster.units[0].side==0:
       if not e.shift_pressed:selected=[]
       for a in cluster.units:
        if not a.id in selected:selected.append(a.id)
       return
     drag=s
    else:drag=s
 elif e.button_index==1 and drag!=null:
  var rect=Rect2(drag,s-drag).abs()
  drag=null
  if not e.shift_pressed:selected=[]
  if rect.size.length()<6:
   var a=pick(s,0)
   if a and not a.id in selected:selected.append(a.id)
  else:
   for a in m.all.values():
    if a.side==0 and a.k<4 and rect.has_point(screen(a)) and not a.id in selected:selected.append(a.id)
func _process(dt):
 if closing:return
 if m.result:finish_time+=dt
 if test:
  frame+=1

  if frame in [2,5,8,11,14,17,20,23,26,29,32]:
   var j=frame/3
   focus=[Vector2(-260,0),Vector2(-248,-9),Vector2(-282,0),Vector2(-288,32),Vector2.ZERO,Vector2.ZERO,Vector2(-260,0),Vector2(-248,-9),Vector2(-260,0),Vector2(-260,0),Vector2(-248,0)][j]
   distance=[20,16,29,25,183,420,22,16,82,60,55][j]
   wanted=distance
   orbit=[.83,.77,2.4,.7,0.,0.,-2.,-2.,0.,.35,.8][j]
   if j==9:
    m.add(2,1,Vector2(-226,0))
    for i in 6:m.tick(.05)
   if j==10:
    for i in 6:m.tick(.05)
  if frame%3==1 and frame>2:
   get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+"../shot%d.png"%frame)
   if frame>=34:shutdown()
 if not menu and not m.result and not test:
  timer+=minf(dt,.25)
  while timer>=.05 and not m.result:
   m.tick(.05)
   if not m.result:m.ai(1)
   timer-=.05
  if m.result:v.sound(7)
  selected=selected.filter(func(id):return m.all.has(id))
  var keys=ui.keys
  for key in groups.keys():groups[key]=groups[key].filter(func(id):return m.all.has(id))
  var pan=Vector2(int(Input.is_key_pressed(keys.Right))-int(Input.is_key_pressed(keys.Left)),int(Input.is_key_pressed(keys.Down))-int(Input.is_key_pressed(keys.Up))).limit_length()
  if drag!=null and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):drag=null
  if pan.length():anchor=null;focus+=pan.rotated(-orbit)*dt*distance*.65*speed
  if not Input.is_key_pressed(ui.keys.Orbit):orbit=lerp_angle(orbit,0,1-exp(-dt*9))
  distance=lerpf(distance,wanted,1-exp(-dt*13))
  if anchor!=null:
   camera()
   focus+=anchor-t.pick(cam,cursor)
   if absf(distance-wanted)<.1:anchor=null
  var bound=t.HALF*(1-smoothstep(335,417,distance))
  focus=focus.clamp(-bound,bound)
 camera()
 v.update(dt if not menu else 0.,selected,1. if test or m.result else clampf(timer/.05,0,1))
 ui.refresh()
 markers.queue_redraw()
