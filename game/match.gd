extends RefCounted
signal fired(shot)
signal blast(p,r)
const TITLE=["Commander","Scout","Vanguard","Longbow","Factory","Reactor","Bastion","Extractor"]
const HP=[5600,95,440,185,1550,750,920,650]
const SPEED=[8,24,11,8,0,0,0,0]
const REACH=[54,32,40,94,0,0,52,0]
const DMG=[155,11,48,126,0,0,53,0]
const RATE=[1.35,.46,1.15,3.8,0,0,.8,0]
const COST=[0,38,95,145,340,155,205,120]
const POWER=[0,24,65,112,185,0,155,75]
const DELAY=[0,3,6,9,13,7,9,6]
const RAD=[2.6,1.45,1.85,1.9,7,4,3,3]
const SITES=[Vector2(288,32),Vector2(288,-32),Vector2(220,60),Vector2(220,-56),Vector2(136,56),Vector2(136,-56),Vector2(0,68),Vector2(0,-68),Vector2(0,0)]
class Piece:
 var k:int
 var side:int
 var before:Vector2
 var facing=0.
 var turret=0.
 var backlog=[]
 var repeat=false
 var p:Vector2
 var hp:float
 var xp=0.
 var rank=0
 var cd=0.
 var oc=0.
 var auto=true
 var manual=false
 var construct=0.
 var queue=[]
 var left=0.
 var rally:Vector2
 var path=[]
 var goal:Vector2
 var order="hold"
 var focus=-1
 var yaw=0.
 var aim=0.
 var speed=0.
 var retries=0
 var stuck=0.
 var cells=[]
 var id:int
 var enemy=-1
 var scan=0.
 func limit():return HP[k]*(1+rank*.09)
 func load_time():
  var t=0.
  for i in queue.size():t+=left if i==0 and left>0 else DELAY[queue[i]]
  return t
var land
var all={}
var sites=[]
var stock=[Vector2(650,520),Vector2(650,520)]
var income=[Vector2.ZERO,Vector2.ZERO]
var leaders=[]
var shots=[]
var serial=0
var spending=[]
var trained=[0,0]
var losses=[0,0]
var time=0.
var result=""
var thinking=[0.,0.]
var wave=[0,0]
var bins={}
var heat=0.
var pace=1.
func setup(t):
 land=t
 for p in SITES:
  sites.append(p)
  if p.x>0:sites.append(Vector2(-p.x,p.y))
 for s in 2:
  var x=1 if s else -1
  leaders.append(add(0,s,Vector2(x*260,0)))
  add(4,s,Vector2(x*282,0))
  add(5,s,Vector2(x*302,-8))
  add(7,s,Vector2(x*288,32))
  for j in 4:add(1 if j==0 else 2,s,Vector2(x*248,j*6-9))
func footprint(k,p):
 var out=[]
 var n=ceili((RAD[k]+2)/4.)
 for i in range(-n,n+1):
  for j in range(-n,n+1):
   if Vector2(i,j).length()*4<=RAD[k]+2.9:out.append(land.cell(p)+Vector2i(i,j))
 return out
func add(k,s,p):
 var u=Piece.new()
 serial+=1
 u.id=serial
 u.scan=.05*((serial*7)%6) if k!=0 else 0.
 u.p=p
 u.k=k
 u.side=s
 u.goal=p
 u.hp=HP[k]
 u.yaw=PI/2 if s else -PI/2
 u.aim=u.yaw
 u.before=p
 u.facing=u.yaw
 u.turret=u.aim
 u.rally=p+Vector2(-20 if s else 20,0)
 all[u.id]=u
 if k>=4:
  u.cells=footprint(k,p)
  for c in u.cells:land.nav.set_point_solid(c)
 return u
func pay(k,s):
 if stock[s].x<COST[k] or stock[s].y<POWER[k]:return false
 stock[s]-=Vector2(COST[k],POWER[k])
 spending.append([time,s,Vector2(COST[k],POWER[k])])
 return true
func build(k,s,p,preview=false):
 p=Vector2(land.cell(p))*4
 if k==7 and not sites.has(p):return "Select a deposit"
 var link=false
 for a in all.values():
  var d=a.p.distance_to(p)
  if a.k==4 and (a.p+Vector2(-12 if a.side else 12,0)).distance_to(p)<RAD[k]+3:return "Keep factory exit clear"
  if d<RAD[a.k]+RAD[k]+3:return "Occupied"
  if a.side==s and a.construct<=0 and d<90:link=true
 if k==4:
  var exit_cell=land.cell(p)+Vector2i(-3 if s else 3,0)
  if not land.passable(exit_cell):return "Factory exit obstructed"
 if not link:return "Outside deployment radius (90 m)"
 for c in footprint(k,p):
  if not land.passable(c) or absf(land.height(Vector2(c)*4)-land.height(p))>1.3:return "Uneven or blocked"
 if preview:return ""
 if not pay(k,s):return "Insufficient reserves"
 var u=add(k,s,p)
 u.construct=float(DELAY[k])
 return ""
func produce(k,s,selection):
 var best=null
 for u in all.values():
  if u.side==s and u.k==4 and u.construct<=0 and (selection.is_empty() or u.id in selection):
   if best==null or u.load_time()<best.load_time():best=u
 if best==null:return false
 best.queue.append(k)
 return true
func cancel(u,i):
 if i<0 or i>=u.queue.size():return
 if i==0 and u.left>0:
  var k=u.queue[0]
  stock[u.side]+=Vector2(COST[k],POWER[k])
  u.left=0
 u.queue.remove_at(i)
func nearby(p,r):
 var out=[]
 var lo=Vector2i(((p-Vector2.ONE*r)/16).floor())
 var hi=Vector2i(((p+Vector2.ONE*r)/16).floor())
 for i in range(lo.x,hi.x+1):
  for j in range(lo.y,hi.y+1):
   var c=Vector2i(i,j)
   if bins.has(c):out.append_array(bins[c])
 return out
func factory(u,dt):
 if u.queue.is_empty():return
 var k=u.queue[0]
 if u.left<=0:
  if not pay(k,u.side):return
  u.left=DELAY[k]
 u.left=maxf(.001,u.left-dt)
 if u.left>.001:return
 for i in [0,-1,1]:
  var p=u.p+Vector2(-12 if u.side else 12,3*i)
  if not land.passable(land.cell(p)):continue
  var ok=true
  for a in nearby(p,10):
   if a.p.distance_to(p)<RAD[k]+RAD[a.k]+.6:ok=false;break
  if ok:
   var a=add(k,u.side,p)
   a.before=u.p+Vector2(-7 if u.side else 7,3*i)
   trained[u.side]+=1
   index_unit(a)
   command(a,u.rally,"attack")
   if u.repeat:u.queue.append(k)
   u.queue.pop_front()
   u.left=0.
   return
func corridor(start,end):
 var n=ceili(start.distance_to(end)/1.5)
 var prev=land.cell(start)
 for i in range(1,n+1):
  var cell=land.cell(start.lerp(end,float(i)/n))
  if cell==prev:continue
  if not land.passable(cell):return false
  if prev.x!=cell.x and prev.y!=cell.y:
   if not land.passable(Vector2i(prev.x,cell.y)) or not land.passable(Vector2i(cell.x,prev.y)):return false
  prev=cell
 return true
func route(u):
 u.path.clear()
 var start=land.cell(u.p)
 var end=land.cell(u.goal.clamp(Vector2(-316,-176),Vector2(316,176)))
 if not land.passable(end):
  var near=INF
  for i in range(-5,6):
   for j in range(-5,6):
    var c=land.cell(u.goal)+Vector2i(i,j)
    if land.passable(c):
     var d=(Vector2(c)*4-u.goal).length()+.05*(Vector2(c)*4-u.p).length()
     if d<near:near=d;end=c
 if not land.passable(end) or not land.passable(start):return
 var final=u.goal if land.cell(u.goal)==end else Vector2(end)*4
 if corridor(u.p,final):
  if u.p.distance_to(final)>.2:u.path.append(final)
  return
 var path=land.nav.get_id_path(start,end,false)
 if path.is_empty():
  u.order="blocked"
  return
 var here=0
 var origin=u.p
 while here+1<path.size():
  var limit=mini(path.size()-1,here+16)
  while limit>here+1 and not corridor(origin,Vector2(path[limit])*4):limit-=1
  origin=Vector2(path[limit])*4
  u.path.append(origin)
  here=limit
 if origin.distance_to(final)>.35:u.path.append(final)
func command(u,p,mode,id=-1):
 if u.k==4:u.rally=p;return
 if u.k>=4:return
 u.goal=p
 u.order=mode
 u.retries=0
 u.focus=id
 if id!=-1:u.scan=0.
 u.stuck=0
 u.path.clear()
 if mode not in ["hold","stop"]:route(u)
func clear_line(a,b):

 var start=land.height(a.p)+[6.,2.,2.,3.,0.,0.,4.5][a.k]
 var end=land.height(b.p)+2.
 var n=ceili(a.p.distance_to(b.p))
 for i in range(1,n):
  var f=float(i)/n
  var arc=sin(PI*f)*32 if a.k==3 else 0.
  if land.height(a.p.lerp(b.p,f))>lerpf(start,end,f)+arc:return false
 return true
func target(u,dt):
 u.scan-=dt
 if u.scan>0:
  var old=all.get(u.enemy)
  if old and old.p.distance_to(u.p)<=REACH[u.k]:return old
  return null
 u.scan=.24+(u.id%6)*.02
 var best=null
 var score=INF
 var candidates=[]
 for a in nearby(u.p,REACH[u.k]):
  if a.side==u.side or a.hp<=0:continue
  var d=u.p.distance_to(a.p)
  if d>REACH[u.k]:continue
  var v=d-(200 if a.id==u.focus else 0)-(10 if a.k==0 else 0)
  candidates.append([v,a])
  if v<score:best=a;score=v
 # Most lines are clear. Trace the winning candidate first.
 if best and not clear_line(u,best):
  var occluded=best
  best=null
  score=INF
  for candidate in candidates:
   if candidate[1]!=occluded and candidate[0]<score and clear_line(u,candidate[1]):
    best=candidate[1]
    score=candidate[0]
 u.enemy=best.id if best else -1
 return best
func move(u,dt):
 u.speed=0
 if u.path.is_empty():return
 var dest=u.path[0]
 if not land.passable(land.cell(dest)):route(u);return
 var dir=u.p.direction_to(dest)
 # Retain forward progress when possible, and steer around settled neighbours.
 var near=nearby(u.p,8)
 var step=Vector2.ZERO
 var radius=RAD[u.k]
 var length=minf(SPEED[u.k]*dt,u.p.distance_to(dest))
 var preference=1 if u.id%2 else -1
 for angle in [0.,.42,-.42,.84,-.84,1.3,-1.3,1.64,-1.64]:
  var trial=dir.rotated(angle*preference)*length
  if not land.passable(land.cell(u.p+trial)):continue
  var ok=true
  for a in near:
   if a==u or a.k>=4:continue
   var delta=u.p-a.p
   var safe=radius+RAD[a.k]
   if (delta+trial).length_squared()<minf(safe*safe,delta.length_squared()-.00001):
    ok=false
    break
  if ok:
   step=trial
   break
 var heading=atan2(-step.x,-step.y) if step else u.yaw
 if u.k==0:
  u.yaw=rotate_toward(u.yaw,heading,dt*1.65)
  if absf(angle_difference(u.yaw,heading))>.42:step=Vector2.ZERO
 if land.passable(land.cell(u.p+step)):
  u.p+=step
  u.speed=step.length()/dt
  if u.k!=0 and step:u.yaw=lerp_angle(u.yaw,atan2(-step.x,-step.y),minf(1,dt*(10 if u.k else 4)))
 if step.dot(dir)>dt*SPEED[u.k]*.35:u.stuck=0.
 else:u.stuck+=dt
 if u.p.distance_to(dest)<(.46 if u.path.size()==1 else 1.45):
  u.path.pop_front()
  u.stuck=0
  u.retries=0
 elif u.stuck>1.3+u.id%5*.08:
  u.stuck=0
  u.retries+=1
  if u.retries>=4:
   u.path.clear()
   u.focus=-1
   u.order="blocked"
  else:
   var occupied=[]
   var here=land.cell(u.p)
   for a in near:
    if a==u or a.k>=4 or a.speed>.01:continue
    for cell in [land.cell(a.p)]:
     if cell!=here and land.passable(cell):
      occupied.append(cell)
      land.nav.set_point_solid(cell)
   route(u)
   for cell in occupied:land.nav.set_point_solid(cell,false)
   if not u.path and u.goal.distance_to(u.p)>5:
    u.order="move" if u.order=="blocked" else u.order
    route(u)
 if u.path.is_empty() and u.order=="move":u.order="hold"
func hurt(a,d,attacker):
 if a.hp<=0:return
 var actual=minf(a.hp,d)
 a.hp-=actual
 if attacker and attacker.side!=a.side and attacker.hp>0:
  attacker.xp+=actual+(HP[a.k]*.3 if a.hp<=0 else 0.)
  if attacker.rank<4 and attacker.xp>=[180,550,1350,2900][attacker.rank]*(4 if attacker.k==0 else 1):
   attacker.rank+=1
   attacker.hp=minf(attacker.limit(),attacker.hp+attacker.limit()*(.18 if attacker.k==0 else .7))
func tick(dt):
 if result:return
 time+=dt
 while spending and time-spending[0][0]>10:spending.pop_front()
 heat=maxf(0,heat-dt*.8)
 bins.clear()
 income=[Vector2(4,6),Vector2(4,6)]
 for u in all.values():
  u.before=u.p
  u.facing=u.yaw
  u.turret=u.aim
  index_unit(u)
  if u.construct>0:continue
  if u.k==7:income[u.side].x+=8
  if u.k==5:income[u.side].y+=14
 for s in 2:stock[s]+=income[s]*dt
 for u in all.values():
  if u.construct>0:u.construct-=dt;continue
  if u.k==4:factory(u,dt)
  if not REACH[u.k]:continue
  u.hp=minf(u.limit(),u.hp+dt*((19 if u.k==0 else 0)+u.rank*u.rank*.45))
  u.cd=maxf(0,u.cd-dt)
  u.oc=maxf(0,u.oc-dt)
  var a=target(u,dt) if u.order!="stop" else null
  u.speed=0
  if a:
   var dir=a.p-u.p
   var angle=atan2(-dir.x,-dir.y)
   u.aim=lerp_angle(u.aim,angle,minf(1,dt*7))
   if u.cd<=0 and absf(angle_difference(u.aim,angle))<.15 and clear_line(u,a):
    var over=u.k==0 and u.oc<=0 and (u.auto or u.manual) and stock[u.side].y>=150
    if over:
     stock[u.side].y-=150
     spending.append([time,u.side,Vector2(0,150)])
     u.oc=5
     u.manual=false
    u.cd=RATE[u.k]
    var t=maxf(.1,dir.length()/(55 if u.k==3 else 138.))
    var shot={from=u.p,to=a.p,k=u.k,source=u,id=a.id,over=over,life=t,duration=t,dmg=(665 if over else DMG[u.k])*(1+u.rank*.085)}
    shots.append(shot)
    fired.emit(shot)
    heat=minf(15,heat+1)
  if u.k>=4:continue
  if all.has(u.focus):
   var p=all[u.focus].p
   if not a and (u.goal.distance_to(p)>8 or u.path.is_empty()) and u.scan>=.24:
    u.goal=p
    route(u)
  if not a or u.order=="move" or (all.has(u.focus) and a.id!=u.focus):move(u,dt)
  if u.path.is_empty() and not all.has(u.focus) and u.backlog and u.order!="blocked":
   var next=u.backlog.pop_front()
   command(u,next[0],next[1],next[2])
  if not a:u.aim=lerp_angle(u.aim,u.yaw,dt*4)
 for b in shots.duplicate():
  if b.k!=3 and all.has(b.id):
   var tracked=all[b.id]
   b.to=tracked.p
  b.life-=dt
  if b.life>0:continue
  shots.erase(b)
  var r=10 if b.over else (7 if b.k==3 else 0)
  blast.emit(b.to,r if r else 1.6)
  if r:
   for a in nearby(b.to,r):
    if a.side!=b.source.side and a.p.distance_to(b.to)<=r:hurt(a,b.dmg,b.source)
  elif all.has(b.id):hurt(all[b.id],b.dmg,b.source)
 resolve()
func index_unit(u):
 var c=Vector2i((u.p/16).floor())
 if not bins.has(c):bins[c]=[]
 bins[c].append(u)
func resolve():
 var pending=leaders.filter(func(a):return a.hp<=0 and all.has(a.id))
 var fired_ids=[]
 while pending:
  var u=pending.pop_front()
  if u.id not in fired_ids:
   fired_ids.append(u.id)
   blast.emit(u.p,53)
   for a in all.values():
    var d=u.p.distance_to(a.p)
    if d<53:
     hurt(a,7200*(1-d/53),null)
     if a.k==0 and a.hp<=0 and a.id not in fired_ids:pending.append(a)
 for u in all.values():
  if u.hp>0:continue
  for c in u.cells:land.nav.set_point_solid(c,false)
  losses[u.side]+=1
  all.erase(u.id)
  if u.k:blast.emit(u.p,RAD[u.k]*1.8)
 if leaders[0].hp<=0:result="DRAW" if leaders[1].hp<=0 else "DEFEAT"
 elif leaders[1].hp<=0:result="VICTORY"
func ai(s):
 if time<thinking[s]:return
 thinking[s]=time+pace
 var army=[]
 var count=[0,0,0,0,0,0,0,0]
 var danger=null
 var lead=leaders[s]
 var signx=1 if s else -1
 for a in all.values():
  if a.side!=s:
   if lead.p.distance_to(a.p)<75:danger=a
   continue
  count[a.k]+=1
  if a.k==4 and a.queue.size()<2:a.queue.append([2,2,3,1,2,3][(a.id+int(time))%6])
  if a.k in [1,2,3] and a.path.is_empty():army.append(a)
 if stock[s].x>160:
  for p in sites:
   if build(7,s,p)=="":break
 var need=4 if count[4]<minf(4,1+floor(time/40)) else (5 if count[5]<count[4] else 6)
 if count[need]<5 and stock[s].x>COST[need]+80:
  for i in 35:
   var pos=lead.p+Vector2.from_angle(i*2.4)*(16+i*.9)
   if build(need,s,pos)=="":break
 if danger or army.size()>=8+wave[s]%4:
  var goal=danger.p if danger else leaders[1-s].p
  for i in army.size():
   var a=army[i]
   command(a,goal+Vector2(i%5-2,i/5-1)*5,"attack")
   if not danger and absf(a.p.x)>180:
    var via=Vector2(signx*100,68 if wave[s]%2 else -68)
    var path=land.nav.get_id_path(land.cell(a.p),land.cell(via))
    var rest=land.nav.get_id_path(land.cell(via),land.cell(a.goal))
    if path.size() and rest.size():
     a.path.clear()
     for c in path+rest:a.path.append(Vector2(c)*4)
  if not danger:wave[s]+=1
func promote(f,i):
 if i<=int(f.left>0) or i>=f.queue.size():return
 var k=f.queue[i]
 f.queue[i]=f.queue[i-1]
 f.queue[i-1]=k
func expense(s):
 var total=Vector2.ZERO
 for job in spending:
  if job[1]==s:total+=job[2]
 return total
func abort_build(id):
 var u=all.get(id)
 if not u or u.construct<=0:return Vector2.ZERO
 var amount=(Vector2(COST[u.k],POWER[u.k])*u.construct/DELAY[u.k]).floor()
 stock[u.side]+=amount
 for c in u.cells:land.nav.set_point_solid(c,false)
 all.erase(id)
 return amount
func state_of(u):
 if u.construct>0:return "Building %.1fs"%u.construct
 if not u.queue:return "Idle"
 var k=u.queue[0]
 if u.left<=0:
  var diff=(Vector2(COST[k],POWER[k])-stock[u.side]).max(Vector2.ZERO).ceil()
  return "Need %d M + %d E"%[diff.x,diff.y] if diff!=Vector2.ZERO else "Starting"
 return "Exit blocked" if u.left<=.001 else "%.1fs"%u.left
func describe(u):
 if u.construct>0 or u.k==4:return state_of(u)
 if u.k>=4:return "Operational"
 var threshold=[180,550,1350,2900][u.rank]*(4 if u.k==0 else 1) if u.rank<4 else 0
 return "Rank %d   XP %d%s   /   %s"%[u.rank,u.xp," / "+str(threshold) if threshold else " MAX",u.order.to_upper()]
