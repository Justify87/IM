extends Control
const INK=Color("0a141ef3")
const ICE=Color("8cebdc")
const LIGHT=Color("edf5fb")
const DIM=Color("a7bbc6")
const SUN=Color("ffc17b")
const TABS=["Command","Build","Production"]
var game
var sim
var top
var bottom
var details
var ledger
var radar
var menu_layer
var info
var notice
var sign_=""
var tab=0
var page=0
var factory_id=0
var keys={}
var binding=""
var confirm=false
var settings=ConfigFile.new()
var contrast=false
var scale_ui=1.
var default_keys={"Attack":KEY_A,"Hold":KEY_H,"Stop":KEY_S,"Commander":KEY_SPACE,"Factories":KEY_F,"Pulse":KEY_O,"Scout":KEY_Q,"Vanguard":KEY_W,"Longbow":KEY_E,"Factory":KEY_B,"Reactor":KEY_R,"Bastion":KEY_D,"Extractor":KEY_X,"Auto":KEY_T,"Undo":KEY_Z,"Left":KEY_LEFT,"Right":KEY_RIGHT,"Up":KEY_UP,"Down":KEY_DOWN,"Orbit":KEY_ALT}
var stats=[]
var groups=[]
var status
var queue_title
var meter
var risk
var last_selected=[]
var showing=0
var readout
var last_event=Vector2.ZERO
var warning_until=0.
var previous_hp={}
var previous_selection=[]
var last_click=0
var last_group=-1

func style(col,border=Color.TRANSPARENT):
 var s=StyleBoxFlat.new()
 s.bg_color=col
 s.set_corner_radius_all(5)
 s.border_color=border
 s.set_border_width_all(1)
 s.content_margin_left=11
 s.content_margin_right=11
 s.content_margin_top=7
 s.content_margin_bottom=7
 return s
func panel(parent):
 var p=PanelContainer.new()
 p.add_theme_stylebox_override("panel",style(INK,Color("3c5664")))
 parent.add_child(p)
 return p
func row(parent,vertical=false):
 var a=VBoxContainer.new() if vertical else HBoxContainer.new()
 a.add_theme_constant_override("separation",7)
 parent.add_child(a)
 return a
func label(parent,value,col=LIGHT,sz=16):
 var l=Label.new()
 l.text=value
 l.add_theme_color_override("font_color",col)
 l.add_theme_font_size_override("font_size",sz)
 parent.add_child(l)
 return l
func button(parent,value,callback,tip="",on=false):
 var b=Button.new()
 b.text=value
 b.focus_mode=Control.FOCUS_CLICK
 b.tooltip_text=tip
 b.add_theme_stylebox_override("normal",style(Color("245852") if on else Color("1b2b39"),ICE if on else Color("2c4353")))
 b.add_theme_stylebox_override("hover",style(Color("315165"),ICE))
 b.add_theme_stylebox_override("pressed",style(Color("20675e")))
 b.add_theme_color_override("font_color",ICE if on else LIGHT)
 b.add_theme_font_size_override("font_size",15)
 b.pressed.connect(callback)
 parent.add_child(b)
 return b
func empty(node):
 for c in node.get_children():
  node.remove_child(c)
  c.queue_free()
func anchor_panel(node,x,y,right=false,low=false):
 node.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if low and right else Control.PRESET_BOTTOM_LEFT if low else Control.PRESET_TOP_RIGHT if right else Control.PRESET_TOP_LEFT)
 node.grow_horizontal=Control.GROW_DIRECTION_BEGIN if right else Control.GROW_DIRECTION_END
 node.grow_vertical=Control.GROW_DIRECTION_BEGIN if low else Control.GROW_DIRECTION_END
 node.offset_left=x
 node.offset_right=x
 node.offset_top=y
 node.offset_bottom=y
func setup(g):
 game=g
 sim=g.m
 settings.load("user://meridian.cfg")
 keys=settings.get_value("input","keys",default_keys.duplicate())
 for key in default_keys:
  if not keys.has(key):keys[key]=default_keys[key]
 game.v.fx=settings.get_value("audio","fx",.65)
 game.v.music=settings.get_value("audio","music",.65)
 game.speed=settings.get_value("control","speed",1.)
 game.aggregate=settings.get_value("control","clusters",false)
 game.sun.shadow_enabled=settings.get_value("video","shadows",true)
 scale_ui=settings.get_value("video","scale",1.)
 contrast=settings.get_value("video","contrast",false)
 get_window().content_scale_factor=scale_ui
 if settings.has_section_key("video","size"):get_window().size=settings.get_value("video","size")
 if settings.get_value("video","full",false):get_window().mode=Window.MODE_FULLSCREEN
 get_viewport().msaa_3d=settings.get_value("video","aa",Viewport.MSAA_4X)
 top=panel(self)
 anchor_panel(top,18,16)
 var bar=row(top)
 for i in 2:
  var cell=row(bar,true)
  cell.custom_minimum_size.x=168
  label(cell,["METAL","ENERGY"][i],ICE if not i else SUN,12)
  stats.append(label(cell,"",LIGHT,18))
 var colony=row(bar,true)
 label(colony,"AURORA   /   01",DIM,12)
 stats.append(label(colony,""))
 var tools=panel(self)
 anchor_panel(tools,-18,16,true)
 var shortcuts=row(tools)
 button(shortcuts,"Commander",invoke.bind("Commander"),"Select and locate your Commander")
 button(shortcuts,"Factories",invoke.bind("Factories"),"Select all factories")
 button(shortcuts,"Menu   Esc",pause_game)
 notice=label(self,"",LIGHT,17)
 notice.position=Vector2(23,99)
 notice.add_theme_constant_override("outline_size",6)
 notice.add_theme_color_override("font_outline_color",INK)
 risk=button(self,"",locate,"Jump to the latest damage report")
 risk.visible=false
 bottom=panel(self)
 anchor_panel(bottom,18,-18,false,true)
 details=row(bottom,true)
 var map_box=panel(self)
 anchor_panel(map_box,-18,-18,true,true)
 var cart=row(map_box,true)
 var line=row(cart)
 label(line,"TACTICAL   /   N ↑",ICE,13)
 button(line,"Fit",overview,"Center the battlefield")
 button(line,"Stack",toggle_stack,"Group identical roles by faction")
 radar=Control.new()
 radar.custom_minimum_size=Vector2(256,144)
 radar.clip_contents=true
 cart.add_child(radar)
 radar.draw.connect(draw_map)
 radar.gui_input.connect(map_input)
 menu_layer=ColorRect.new()
 menu_layer.color=Color("04101b8a")
 add_child(menu_layer)
 menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 apply_contrast()
 refresh()
func save():
 settings.set_value("input","keys",keys)
 settings.set_value("audio","music",game.v.music)
 settings.set_value("audio","fx",game.v.fx)
 settings.set_value("video","scale",scale_ui)
 settings.set_value("video","contrast",contrast)
 settings.set_value("video","aa",get_viewport().msaa_3d)
 settings.set_value("video","shadows",game.sun.shadow_enabled)
 settings.set_value("video","full",get_window().mode==Window.MODE_FULLSCREEN)
 settings.set_value("control","speed",game.speed)
 settings.set_value("control","clusters",game.aggregate)
 if settings.save("user://meridian.cfg")!=OK:game.note("Settings could not be saved")
func toggle_stack():
 game.aggregate=not game.aggregate
 game.note("Stacks enabled" if game.aggregate else "Stacks disabled")
 save()
func overview():
 game.focus=Vector2.ZERO
 game.wanted=game.max_zoom()
 game.anchor=null
func pause_game():
 game.menu=true
 game.drag=null
 game.mode=-1
 page=0
func locate():
 game.focus=last_event
 game.anchor=null
 game.wanted=92
func invoke(key):
 var action={"Attack":"attack","Hold":"hold","Stop":"stop","Commander":"cmd","Factories":"fac","Pulse":"over","Auto":"auto","Undo":"undo"}.get(key,str(sim.TITLE.find(key)))
 game.action(action)
 if key=="Factories":tab=2
 if key=="Commander":tab=0
func hotkey(k):
 return OS.get_keycode_string(keys[k])
func command(parent,key,tip,on=false):
 return button(parent,key+"  ·  "+hotkey(key),invoke.bind(key),tip,on)
func choose(i):
 tab=i
 game.mode=-1
func inspect(id):
 game.selected=[id]
 tab=2
func filter_type(k):
 game.selected=game.selected.filter(func(id):return sim.all.has(id) and sim.all[id].k==k)
func factory_list():
 var f=game.factories()
 if not f:
  for a in sim.all.values():
   if a.side==0 and a.k==4:f.append(a.id)
 return f
func current():
 return sim.all.get(game.selected[0]) if game.selected else null
func get_factory():
 var list=factory_list()
 if not list:return null
 if factory_id not in list:factory_id=list[0]
 return sim.all.get(factory_id)
func cycle_factory(delta):
 var f=factory_list()
 if not f:return
 factory_id=f[posmod(f.find(factory_id)+delta,f.size())]
 showing=0
func queue_action(id,i,op):
 var f=sim.all.get(id)
 if not f:return
 if op=="loop":f.repeat=not f.repeat
 elif op=="up":sim.promote(f,i)
 elif op=="cancel":sim.cancel(f,i)
 elif op=="more":showing+=4
 elif op=="back":showing=maxi(0,showing-4)
func production_ui():
 var line=row(details)
 for i in range(1,4):article(line,i)
 var f=get_factory()
 if not f:
  label(details,"Build a factory to train units.",SUN)
  return
 var chooser=row(details)
 button(chooser,"‹",cycle_factory.bind(-1))
 button(chooser,"Factory %02d"%f.id,inspect.bind(f.id),"Select this factory only")
 button(chooser,"›",cycle_factory.bind(1))
 button(chooser,"Repeat",queue_action.bind(f.id,0,"loop"),"Requeue completed orders",f.repeat)
 queue_title=label(chooser,"",SUN,14)
 if showing>=f.queue.size():showing=0
 if f.queue:
  var line2=row(details)
  if showing>0:button(line2,"‹",queue_action.bind(f.id,0,"back"))
  for i in range(showing,mini(f.queue.size(),showing+4)):
   var k=f.queue[i]
   var paid=i==0 and f.left>0
   button(line2,"%d  %s ×"%[i+1,sim.TITLE[k].left(4)],queue_action.bind(f.id,i,"cancel"),"Cancel "+sim.TITLE[k]+(" • refund %d M / %d E"%[sim.COST[k],sim.POWER[k]] if paid else " • no cost paid"),paid)
   if i>int(f.left>0):button(line2,"↑",queue_action.bind(f.id,i,"up"),"Move one place earlier")
  if showing+4<f.queue.size():button(line2,"›",queue_action.bind(f.id,0,"more"))
func article(line,i):
 var name_=sim.TITLE[i]
 var tip=["","Fast reconnaissance","Armored assault","Indirect fire","Produce vehicles","Generate 14 energy/s","Defend nearby positions","Extract 8 metal/s on gold rings"][i]
 var b=button(line,"%s   %s\n%d M   %d E"%[name_,hotkey(name_),sim.COST[i],sim.POWER[i]],invoke.bind(name_),tip+" • %d s"%sim.DELAY[i]+("\nShift ×5 • waits for resources" if i<4 else "\nShift to place multiple • right click to cancel"),game.mode==i)
 b.custom_minimum_size.x=144
func build_context():
 empty(details)
 queue_title=null
 var a=current()
 var tabs=row(details)
 for i in 3:button(tabs,TABS[i],choose.bind(i),"",i==tab)
 label(tabs,"%d SELECTED"%game.selected.size(),DIM,13)
 var summary=row(details)
 info=label(summary,"",ICE,16)
 meter=ProgressBar.new()
 meter.custom_minimum_size=Vector2(110,8)
 meter.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 meter.show_percentage=false
 meter.add_theme_stylebox_override("fill",style(ICE))
 summary.add_child(meter)
 if tab==2:production_ui()
 elif tab==1:
  var line=row(details)
  for i in range(4,8):article(line,i)
  label(details,"Deploy within 90 m of an ally. Extractors snap to gold deposits.",DIM,14)
 elif a:
  var kinds={}
  for id in game.selected:
   if not sim.all.has(id):continue
   var k=sim.all[id].k
   kinds[k]=kinds.get(k,0)+1
  if kinds.size()>1:
   var types=row(details)
   for k in kinds:button(types,sim.TITLE[k]+" ×"+str(kinds[k]),filter_type.bind(k),"Keep only this type")
  var line=row(details)
  if a.k<4:
   command(line,"Attack","Attack move • click destination",game.mode==9)
   command(line,"Hold","Defend here and engage enemies",a.order=="hold")
   command(line,"Stop","Clear orders and cease fire",a.order=="stop")
   command(line,"Undo","Remove last pending waypoint")
   if a.k==0:
    var pulse=row(details)
    command(pulse,"Auto","Automatic pulse when charged",a.auto)
    command(pulse,"Pulse","Arm or cancel next pulse • 150 E",a.manual)
    readout=label(pulse,"",SUN,14)
  elif a.construct>0:button(line,"Cancel construction",abort.bind(a.id),"Partial refund for unfinished work")
  elif a.k==4:button(line,"Manage queue",choose.bind(2))
  else:label(line,["Generator online","Automatic defense","Mining active"][a.k-5],DIM)
 else:label(details,"Drag to select  •  Right click to order  •  Shift chains orders",DIM)
 var strip=row(details)
 label(strip,"GROUPS",DIM,12)
 for i in range(1,10):
  var ids=game.groups.get(i,[])
  button(strip,str(i)+(" · "+str(ids.size()) if ids else ""),group.bind(i),"Ctrl + digit to assign • select twice to center",not ids.is_empty())
func abort(id):
 var value=sim.abort_build(id)
 game.note("Returned %d M / %d E"%[value.x,value.y])
 game.selected.erase(id)
func group(i):
 if Input.is_key_pressed(KEY_CTRL):game.groups[i]=game.selected.duplicate()
 else:
  game.selected=game.groups.get(i,[]).filter(func(id):return sim.all.has(id))
  if current() and last_group==i and Time.get_ticks_msec()-last_click<400:game.focus=current().p;game.anchor=null
  last_click=Time.get_ticks_msec()
  last_group=i
func refresh():
 var modal=game.menu or (sim.result!="" and game.finish_time>1.6)
 menu_layer.visible=modal
 for child in get_children():
  if child!=menu_layer and child!=risk:child.visible=not modal
 if modal:
  risk.hide()
  var token=str([page,confirm,binding,sim.result,game.started,keys,game.speed,game.v.fx,game.v.music,contrast,game.sun.shadow_enabled,sim.pace,scale_ui,get_window().mode,get_viewport().msaa_3d])
  if sign_!=token:
   sign_=token
   draw_menu()
  return
 if last_selected!=game.selected:
  last_selected=game.selected.duplicate()
  tab=2 if current() and current().k==4 and current().construct<=0 else 0
  factory_id=0
  showing=0
 var a=current()
 var f=get_factory() if tab==2 else null
 var signature=str([game.selected,game.mode,tab,game.groups,showing,a.order if a else "",a.construct>0 if a else false,sim.leaders[0].auto,sim.leaders[0].manual,[f.id,f.repeat,f.queue,f.left>0] if f else []])
 if signature!=sign_:
  sign_=signature
  build_context()
 bottom.reset_size()
 for i in 2:
  stats[i].text="%d   +%d  −%.1f/s"%[sim.stock[0][i],sim.income[0][i],sim.expense(0)[i]*.1]
  stats[i].mouse_filter=Control.MOUSE_FILTER_STOP
  stats[i].tooltip_text="Gross income per second and average spend. Paid over 10s: %d"%sim.expense(0)[i]
 stats[2].text="%02d:%02d"%[int(sim.time)/60,int(sim.time)%60]
 info.text="No selection"
 meter.visible=a!=null
 if a:
  meter.value=100*a.hp/a.limit()
  info.text="%s   %d / %d   •   %s"%[sim.TITLE[a.k],ceil(a.hp),a.limit(),sim.describe(a)]
  if a.k==0 and tab==0:readout.text="Ready" if a.oc<=0 and sim.stock[0].y>=150 else ("%.1f s"%a.oc if a.oc>0 else "Needs 150 E")
 if queue_title and is_instance_valid(queue_title) and f:
  var total=0.
  var list=factory_list()
  for id in list:total+=sim.all[id].load_time()
  queue_title.text="%s   •   %d lines / %.0fs"%[sim.state_of(f),list.size(),total]
 notice.text=game.msg if game.until>sim.time else ""
 if game.mode==9:notice.text="Attack move   /   Choose destination"
 if game.mode in [4,5,6,7]:
  var reason=sim.build(game.mode,0,game.site(game.t.pick(game.cam,get_local_mouse_position())),true)
  notice.text=sim.TITLE[game.mode]+"   /   "+("Click to deploy" if reason=="" else reason)
 for unit in sim.all.values():
  if unit.side:continue
  if previous_hp.get(unit.id,unit.hp)>unit.hp and (sim.time>warning_until or unit.k==0):
   if sim.time>=warning_until:game.v.sound(6)
   warning_until=sim.time+4.
   last_event=unit.p
   risk.text=sim.TITLE[unit.k]+" under attack   ›"
  previous_hp[unit.id]=unit.hp
 if previous_hp.size()>sim.all.size()+32:
  for id in previous_hp.keys():
   if not sim.all.has(id):previous_hp.erase(id)
 risk.visible=warning_until>sim.time
 risk.position=Vector2(size.x*.5-100,90)
 radar.queue_redraw()
func map_input(e):
 if game.menu or sim.result:return
 if not e is InputEventMouse:return
 var p=(e.position/radar.size-Vector2.ONE*.5)*game.t.HALF*2
 if e is InputEventMouseMotion:
  if e.button_mask&MOUSE_BUTTON_MASK_LEFT:game.focus=p;game.anchor=null
 elif e is InputEventMouseButton and e.pressed:
  if e.button_index==2:game.order(p,"move")
  elif e.button_index==1:
   if game.mode==9:game.order(p,"attack")
   else:game.focus=p;game.anchor=null
func draw_map():
 var c=radar.size*.5
 var s=radar.size.x/640.
 radar.draw_rect(Rect2(Vector2.ZERO,radar.size),Color("152330"))
 for p in game.t.rock:radar.draw_rect(Rect2(c+Vector2(p)*4*s,Vector2.ONE*1.95),Color("714734"))
 for p in sim.sites:radar.draw_circle(c+p*s,2.4,SUN)
 for u in sim.all.values():radar.draw_circle(c+u.p*s,3.8 if not u.k else 1.8,game.v.colors[u.side])
 var vertices=PackedVector2Array()
 for q in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN,Vector2.ZERO]:
  vertices.append(c+game.t.pick(game.cam,size*q)*s)
 radar.draw_polyline(vertices,LIGHT,1.3,true)
func set_page(n):
 page=n
 binding=""
 confirm=false
func restart():
 if not confirm and game.started and not sim.result:confirm=true;return
 game.v.stop_audio()
 get_tree().reload_current_scene()
func option(k):
 match k:
  "music":game.v.music=fposmod(round(game.v.music*4)+1,5)/4.
  "fx":game.v.fx=fposmod(round(game.v.fx*4)+1,5)/4.;game.v.sound(8)
  "volume":game.speed=1.5 if game.speed==1 else 1.
  "pace":sim.pace=2.5 if sim.pace==1 else 1.
  "shadow":game.sun.shadow_enabled=not game.sun.shadow_enabled
  "contrast":contrast=not contrast;apply_contrast()
  "aa":get_viewport().msaa_3d=Viewport.MSAA_DISABLED if get_viewport().msaa_3d else Viewport.MSAA_4X
  "scale":
   scale_ui=1.15 if scale_ui==1. else (.85 if scale_ui>1. else 1.)
   get_window().content_scale_factor=scale_ui
  "window":get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
  "resolution":
   get_window().mode=Window.MODE_WINDOWED
   var sizes=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]
   get_window().size=sizes[(sizes.find(get_window().size)+1)%sizes.size()]
   settings.set_value("video","size",get_window().size)
  "reset":keys=default_keys.duplicate()
 save()
 sign_=""
func rebind(k):binding=k
func key_event(e):
 if not e.pressed or e.echo:return
 var key=e.keycode
 if binding:
  if key!=KEY_ESCAPE and key!=KEY_ENTER and not (key>=KEY_0 and key<=KEY_9) and key not in [KEY_SHIFT,KEY_CTRL]:
   var old=keys.find_key(key)
   if old:keys[old]=keys[binding]
   keys[binding]=key
   save()
  binding=""
  return
 if key==KEY_ESCAPE:
  if confirm:confirm=false
  elif page:set_page(0)
  elif game.mode!=-1:game.mode=-1
  elif game.menu and game.started:game.menu=false;get_viewport().gui_release_focus()
  else:pause_game()
  return
 if game.menu or sim.result:
  if key==KEY_ENTER:
   if sim.result:restart()
   elif page==0:game.action("play")
  return
 if key>=KEY_0 and key<=KEY_9:group(key-KEY_0)
 elif key in keys.values():
  var k=keys.find_key(key)
  if k not in ["Left","Right","Up","Down","Orbit"]:invoke(k)
func draw_menu():
 empty(menu_layer)
 var center=CenterContainer.new()
 menu_layer.add_child(center)
 center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var stack=row(panel(center),true)
 stack.custom_minimum_size.x=585
 label(stack,"A U R O R A    R I F T     /     M A R S                                   01    •    WEST",SUN,13)
 label(stack,"IRON MERIDIAN",LIGHT,44)
 var nav=row(stack)
 for i in 4:button(nav,["Skirmish","Settings","Keys","Field guide"][i],set_page.bind(i),"",page==i)
 if page==0:
  if sim.result:
   label(stack,sim.result,ICE,30)
   label(stack,"Command lost on both sides" if sim.result=="DRAW" else ("Eastern Commander destroyed" if sim.result=="VICTORY" else "Western Commander destroyed"))
   label(stack,"%02d:%02d   /   %d units produced   /   %d enemies destroyed"%[int(sim.time)/60,int(sim.time)%60,sim.trained[0],sim.losses[1]])
  else:
   label(stack,"LOCAL SKIRMISH     /     CYAN  vs  RED",ICE,15)
   label(stack,"Defend your Commander. Destroy the eastern Commander.",DIM)
   button(stack,"AI orders   •   "+("Standard" if sim.pace==1 else "Relaxed"),option.bind("pace"))
   button(stack,"Resume" if game.started else "Deploy to western base     ↵",invoke_play,"",true)
  if game.started or sim.result:button(stack,"Confirm restart — current progress will be lost" if confirm else "Restart match",restart)
  button(stack,"Exit to desktop",game.shutdown)
 elif page==1:
  var options={"music":"Music  %d%%"%roundi(game.v.music*100),"fx":"Effects  %d%%"%roundi(game.v.fx*100),"window":"Fullscreen  "+str(get_window().mode==Window.MODE_FULLSCREEN),"resolution":"Window  "+str(get_window().size),"shadow":"Shadows  "+str(game.sun.shadow_enabled),"aa":"MSAA  "+("4×" if get_viewport().msaa_3d else "Off"),"scale":"Interface  %d%%"%roundi(scale_ui*100),"contrast":"High contrast  "+str(contrast),"volume":"Pan speed  %.1f×"%game.speed}
  for k in options:button(stack,options[k],option.bind(k))
  label(stack,"Click to cycle. Changes save automatically.",DIM,14)
 elif page==2:
  var grid=GridContainer.new()
  grid.columns=3
  stack.add_child(grid)
  for key in keys:button(grid,key+"   "+("…" if binding==key else hotkey(key)),rebind.bind(key))
  label(stack,"Press a new key. Conflicts swap. Esc cancels. Digits are reserved.",DIM,14)
  button(stack,"Reset keyboard",option.bind("reset"))
 else:
  for line in ["Select with a click or drag. Double click selects visible peers.","Right click to move, attack an enemy or assign a rally point.","Hold Shift to queue orders or produce five vehicles.","Assign groups with Ctrl + digit. Press twice to center.","Scouts extend your build radius. Gold rings mark metal.","Use the Build tab for extractors, reactors and factories.","Production distributes new jobs by remaining time.","Pulse spends 150 energy. Keep clear of a fallen Commander.","Wheel zooms. Middle drag pans. Hold "+hotkey("Orbit")+" and drag to orbit."]:
   label(stack,line,DIM)
func apply_contrast():
 game.v.colors=[Color("88ffff"),Color("ffcc3b")] if contrast else [Color("5af4ff"),Color("ff513a")]
 for node in get_children():
  if node is PanelContainer:node.add_theme_stylebox_override("panel",style(Color("040809") if contrast else INK,Color.WHITE if contrast else Color("3c5664")))
func invoke_play():
 game.action("play")
 get_viewport().gui_release_focus()
