extends RefCounted
## Contact planner in world space. Only the presentation rig owns joint rotations.
var feet=[]
var pelvis
var previous:Vector3
var yaw:float
var swing=-1
var next=0
var phase=0.
var duration=.4
var moving=false
var shift=0.
var elapsed=0.
var contacts=0
var max_error=0.
var peak_depth=0.
var landed=false

func _init(model):
 pelvis=model.find_child("Pelvis",true,false)
 for side in ["L","R"]:
  var chain=[]
  for part in ["Hip","Knee","Hock","Ankle","FootContact"]:
   chain.append(model.find_child(side+"_"+part,true,false))
  feet.append({chain=chain,offset=Vector3(-1.3588 if side=="L" else 1.3588,0,-.56),lock=null,start=null,target=null})

func ground(land,p,angle):
 var xz=Vector2(p.x,p.z)
 var normal=Vector3(land.height(xz-Vector2(.5,0))-land.height(xz+Vector2(.5,0)),1,land.height(xz-Vector2(0,.5))-land.height(xz+Vector2(0,.5))).normalized()
 var basis=Basis(Quaternion(Vector3.UP,normal))*Basis(Vector3.UP,angle)
 var pos=land.xyz(xz)
 for z in [-.55,.55]:
  for x in [-.22,.22]:
   var corner=pos+basis*Vector3(x,0,z)
   pos.y+=maxf(0,land.height(Vector2(corner.x,corner.z))-corner.y)
 return Transform3D(basis,pos)

func pose(root,land,dt):
 elapsed+=dt
 landed=false
 var center=root.global_position
 var angle=root.rotation.y
 if feet[0].lock==null or center.distance_to(previous)>6:
  previous=center
  yaw=angle
  swing=-1
  for f in feet:f.lock=ground(land,root.to_global(f.offset),angle)
 var speed=(center-previous)/maxf(dt,.00001)
 var turn=clampf(angle_difference(yaw,angle)/maxf(dt,.00001),-2,2)
 previous=center
 yaw=angle
 moving=speed.length()>.05 or absf(turn)>.02
 if swing<0:
  var gaps=[]
  for f in feet:
   var delta=root.to_global(f.offset)-f.lock.origin
   gaps.append(Vector2(delta.x,delta.z).length())
  if moving or maxf(gaps[0],gaps[1])>.42:
   swing=next if moving else (0 if gaps[0]>gaps[1] else 1)
   phase=0
   next=1-swing
   var foot=feet[swing]
   foot.start=foot.lock
   duration=clampf(3.0/maxf(1,speed.length()+absf(turn)*2.4),.29,.49)
 var active=Transform3D.IDENTITY
 if swing>=0:
  var f=feet[swing]
  phase=minf(1,phase+dt/duration)
  var advance=duration*(1.46-phase)
  var heading=angle+turn*advance
  var predicted=center+speed.limit_length(8)*advance+Basis(Vector3.UP,heading)*(f.offset*root.scale.x)
  var step=ground(land,predicted,heading)
  if phase<.78 or f.target==null:f.target=step
  active=f.start.interpolate_with(f.target,smoothstep(.04,.98,phase))
  var lift=pow(sin(PI*phase),2)
  active.origin.y+=lift*(.38+.4*minf(1,f.start.origin.distance_to(f.target.origin)/5))
  var surface=land.height(Vector2(active.origin.x,active.origin.z))
  active.origin.y=maxf(active.origin.y,surface)
  active.basis=active.basis*Basis(Vector3.RIGHT,.15*sin(TAU*phase)*lift)
  if phase>=1:
   f.lock=f.target
   f.target=null
   swing=-1
   landed=true
   contacts+=1
 shift=move_toward(shift,0. if swing<0 else (.095 if swing==0 else -.095),dt*.95)
 pelvis.position=Vector3(shift,2.50+.035*sin(2*PI*phase) if swing>=0 else 2.5+.007*sin(elapsed*1.6),0)
 for i in 2:
  var f=feet[i]
  var target=active if i==swing else f.lock
  solve(root,f.chain,target)
  if i!=swing:
   max_error=maxf(max_error,f.chain[4].global_position.distance_to(target.origin))
   var p=f.chain[4].global_position
   peak_depth=maxf(peak_depth,land.height(Vector2(p.x,p.z))-p.y)

func orient(joint,child,goal):
 var local=joint.get_parent().to_local(goal)-joint.position
 joint.quaternion=Quaternion(child.position.normalized(),local.normalized())

func solve(root,c,foot):
 # Aim the shin backwards, solve the two upper links on the forward bending plane.
 var scale=root.scale.x
 var hip=c[0].global_position
 var ankle=foot.origin-foot.basis*c[4].position*scale
 var upper=c[1].position.length()*scale
 var mid=c[2].position.length()*scale
 var shin=c[3].position.length()*scale
 var forward=-root.global_basis.z.normalized()
 var axis=(ankle-hip).normalized()
 var tip=forward.slide(axis).normalized()
 var reach=ankle.distance_to(hip)
 var limit=acos(clampf((reach*reach+shin*shin-pow(upper+mid-.03,2))/(2*reach*shin),-1,1))
 var bend=minf(.63,limit)
 var hock=ankle-shin*(axis*cos(bend)+tip*sin(bend))
 var d=hock-hip
 var length=maxf(.01,d.length())
 var along=(upper*upper-mid*mid+length*length)/(2*length)
 var knee=hip+d.normalized()*along+forward.slide(d.normalized()).normalized()*sqrt(maxf(0,upper*upper-along*along))
 orient(c[0],c[1],knee)
 orient(c[1],c[2],hock)
 orient(c[2],c[3],ankle)
 c[3].global_basis=foot.basis.scaled(Vector3.ONE*scale)
