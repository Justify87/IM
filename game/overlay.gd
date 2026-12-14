extends Control
var g
var sim
var clusters={}
func setup(game):
 g=game
 sim=g.m
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func text_at(p,s,col):
 draw_string_outline(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,14,4,Color("071220"))
 draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,14,col)
func _draw():
 clusters.clear()
 if g.menu:return
 var strategic=g.distance>155
 var selected=g.selected
 for a in sim.all.values():
  if g.cam.is_position_behind(g.t.xyz(a.p)):continue
  var s=g.screen(a)
  if not Rect2(-40,-40,size.x+80,size.y+80).has_point(s):continue
  var key=str(Vector4i(a.side,a.k,int(s.x/40),int(s.y/40))) if strategic and g.aggregate else str(a.id)
  if not clusters.has(key):clusters[key]={pos=s,units=[],hp=0.,full=0.,chosen=false}
  var icon=clusters[key]
  icon.units.append(a)
  icon.hp+=a.hp
  icon.full+=a.limit()
  icon.chosen=icon.chosen or a.id in selected
  if a.id in selected:
   var p=s
   var points=[]
   if a.k==4:points.append(a.rally)
   elif a.path:points.append(a.path.back())
   for order in a.backlog:points.append(order[0])
   for dest in points:
    var end=g.cam.unproject_position(g.t.xyz(dest,.25))
    draw_dashed_line(p,end,Color("a1fbee"),1.4,6)
    draw_circle(end,4,Color.WHITE,false,1.5)
    p=end
   if selected.size()==1 and sim.REACH[a.k] and Input.is_key_pressed(KEY_SHIFT):ring(a.p,sim.REACH[a.k],Color("83ffe2"))
 for item in clusters.values():
  var a=item.units[0]
  var s=item.pos
  var col=g.v.colors[a.side]
  var width=32 if strategic else 42
  var y=20. if strategic else clampf([3.,1.5,2.,2.,3.,4.,3.,6.][a.k]*size.y/g.distance,18,180)
  if strategic:
   draw_circle(s,14,Color("101d2b"))
   draw_circle(s,14,Color.WHITE if item.chosen else col,false,2,true)
   text_at(s+Vector2(-5,5),["◆","S","V","L","F","R","B","X"][a.k],col)
   if item.units.size()>1:text_at(s+Vector2(12,13),"×"+str(item.units.size()),Color.WHITE)
  var start=s-Vector2(width*.5,y)
  draw_rect(Rect2(start-Vector2.ONE,Vector2(width+2,6)),Color("08101b"))
  draw_rect(Rect2(start,Vector2(width*item.hp/item.full,4)),col)
  if a.rank:text_at(start+Vector2(width+3,6),str(a.rank),Color("ffcc83"))
  if a.construct>0:draw_rect(Rect2(start+Vector2(0,6),Vector2(width*(1-a.construct/sim.DELAY[a.k]),3)),Color.WHITE)
 if g.drag!=null:draw_rect(Rect2(g.drag,get_local_mouse_position()-g.drag).abs(),Color("99ffe2"),false,2)
 if g.mode in [4,5,6,7]:
  var pos=g.site(g.t.pick(g.cam,get_local_mouse_position()))
  var col=Color("f6975e") if sim.build(g.mode,0,pos,true) else Color("83ffdf")
  ring(pos,sim.RAD[g.mode],col)
  for cell in sim.footprint(g.mode,pos):
   var verts=PackedVector2Array()
   for v in [Vector2(-2,-2),Vector2(2,-2),Vector2(2,2),Vector2(-2,2)]:
    verts.append(g.cam.unproject_position(g.t.xyz(Vector2(cell)*4+v,.2)))
   draw_colored_polygon(verts,Color(col,.24))
func ring(p,r,color):
 var arc=PackedVector2Array()
 for i in 65:arc.append(g.cam.unproject_position(g.t.xyz(p+Vector2.from_angle(i*TAU/64)*r,.22)))
 draw_polyline(arc,color,1.5,true)
