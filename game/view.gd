extends Node3D
var sim
var finish=preload("res://finish.gd").new()
var land
var actors={}
var effects=[]
var songs=[]
var sounds=[]
var music=.65
var fx=.65
var busy=0.
var ambient_clock=0.
var last_combat=-100.
var combat_mix=0.
var gates={}
var hums={}
var voice_count=0
var colors=[Color("5af4ff"),Color("ff513a")]
var gold=Color("ffb448")
var zoom=85.
func setup(m,t):
 sim=m
 land=t
 sim.fired.connect(fire)
 sim.blast.connect(impact)
 for i in 4:
  var a=AudioStreamPlayer.new()
  var wav=load("res://orbit%d.wav"%i)
  wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
  wav.loop_end=roundi(wav.get_length()*wav.mix_rate)
  a.stream=wav
  a.volume_db=-70
  add_child(a)
  songs.append(a)
 for a in songs:a.play()
 for i in 10:sounds.append(load("res://fx%d.wav"%i))
 for p in sim.sites:
  var ring=TorusMesh.new()
  ring.inner_radius=2.7
  ring.outer_radius=3
  light_mesh(self,ring,land.xyz(p,.25),gold)
func sound(i,p=null):
 if fx<=0 or (voice_count>=28 and i not in [5,7,8]) or voice_count>=34:return
 var a
 if p==null:a=AudioStreamPlayer.new()
 else:
  if get_child_count()>sim.all.size()+110 and i!=7:return
  a=AudioStreamPlayer3D.new()
  a.position=land.xyz(p,3)
  a.unit_size=clampf(zoom*.48,9,180)
  a.max_distance=maxf(zoom*2,110)
 a.stream=sounds[i]
 a.volume_db=linear_to_db(fx)- (3 if i==7 else (24 if i==9 else 12))
 add_child(a)
 voice_count+=1
 a.finished.connect(func():voice_count-=1;a.queue_free())
 a.play()
func light_mesh(parent,mesh,p,col):
 var a=MeshInstance3D.new()
 a.mesh=mesh
 a.position=p
 a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=col*1.35
 a.material_override=mat
 parent.add_child(a)
 return a
func fire(b):
 var camera=get_viewport().get_camera_3d()
 if camera and camera.is_position_in_frustum(land.xyz(b.from,3)):
  last_combat=sim.time
 sound(5 if b.over else b.k,b.from)
 if effects.size()>95:return
 var a=light_mesh(self,SphereMesh.new(),land.xyz(b.from,3),Color("8effff") if b.over else [Color("81c6ff"),gold,Color("53f7cd"),Color("ff5533"),gold,gold,Color("cf8bff")][b.k])
 var actor=actors.get(b.source.id)
 if actor and actor.socket:a.position=actor.socket.global_position
 if actor and not actor.socket:
  var dir=Vector3(sin(b.source.aim),0,cos(b.source.aim))
  a.position=land.xyz(b.from,[6.,2.,2.,4.7,0.,0.,3.8][b.k])-dir*[0.,1.,3.7,4.7,0.,0.,2.8][b.k]
 if zoom<150 and effects.size()<32:
  var power=OmniLight3D.new()
  power.light_color=a.material_override.albedo_color
  power.omni_range=10 if b.over else 4
  power.light_energy=3 if b.over else 1.1
  a.add_child(power)
 var w=.94 if b.over else .36 if b.k!=1 else .16
 if b.over:
  for i in 3:
   var field=TorusMesh.new()
   field.inner_radius=.92+i*.17
   field.outer_radius=field.inner_radius+.055
   var coil=light_mesh(a,field,Vector3(0,0,.28*i),Color("55e4ff"))
   coil.rotation.x=PI*.5
 a.scale=Vector3(w,w,w*4)
 effects.append({node=a,start=a.position,shot=b})
func impact(p,r):
 if r>=3:sound(7 if r>30 else 4,p)
 if effects.size()>110 and r<20:return
 var a=Node3D.new()
 add_child(a)
 a.position=land.xyz(p,1)
 var tor=TorusMesh.new()
 tor.inner_radius=.91
 tor.outer_radius=1
 light_mesh(a,tor,Vector3.ZERO,Color("84dcff") if r==10 else gold)
 var orb=light_mesh(a,SphereMesh.new(),Vector3.ZERO,Color("ff672a"))
 var life=.38 if r<20 else 2.8
 if zoom<170 or r>20:
  var sparks=CPUParticles3D.new()
  sparks.amount=24 if r<20 else 220
  sparks.one_shot=true
  sparks.lifetime=life
  sparks.direction=Vector3.UP
  sparks.spread=78
  sparks.initial_velocity_min=6
  sparks.initial_velocity_max=23
  sparks.gravity=Vector3.DOWN*18
  sparks.mesh=orb.mesh
  sparks.material_override=orb.material_override
  sparks.scale_amount_min=.05
  sparks.scale_amount_max=.23
  sparks.local_coords=false
  a.add_child(sparks)
  sparks.emitting=true
  if effects.size()<14 or r>20:
   var light=OmniLight3D.new()
   light.light_color=gold
   light.light_energy=7
   light.omni_range=r*3+4
   a.add_child(light)
 effects.append({node=a,r=r,orb=orb,time=life,maxlife=life})
func spawn(u):
 var base=Node3D.new()
 add_child(base)
 var name_=sim.TITLE[u.k]
 var turret=u.k in [2,3,6]
 var body=load("res://"+name_+("Base" if turret else "")+".glb").instantiate()
 base.add_child(body)
 var head=body.find_child("TorsoYaw",true,false)
 if turret:
  head=load("res://"+name_+"Head.glb").instantiate()
  base.add_child(head)
 finish.apply(base)
 if u.k==0:base.scale=Vector3.ONE*1.78
 if u.k==1:head=body.find_child("Sensor_Yaw",true,false)
 var anim=body.find_child("AnimationPlayer",true,false)
 if anim:
  anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
  for key in anim.get_animation_list():anim.get_animation(key).loop_mode=Animation.LOOP_LINEAR
 var ring=TorusMesh.new()
 ring.inner_radius=sim.RAD[u.k]*.94/base.scale.x
 ring.outer_radius=ring.inner_radius+.09
 var mark=light_mesh(base,ring,Vector3.UP*.15,colors[u.side])
 var sleeves=[]
 var lamps=[]
 if u.k==0:
  sleeves=body.find_children("RecoilSleeve*","Node3D",true,false)
  lamps=body.find_children("ChargeSegment*","Node3D",true,false)
 var legs=[]
 if u.k==1:
  for suffix in ["FL","FR","RL","RR"]:
   legs.append([body.find_child("Suspension_"+suffix,true,false),body.find_child("Steer_"+suffix,true,false),body.find_child("Contact_"+suffix,true,false),body.find_child("Wheel_"+suffix,true,false)])
 if u.k==4:
  var gate=MeshInstance3D.new()
  gate.mesh=BoxMesh.new()
  gate.mesh.size=Vector3(5.65,2.88,.18)
  gate.position=Vector3(0,1.94,-4.33)
  var metal=StandardMaterial3D.new()
  metal.albedo_color=Color("343b44")
  metal.metallic=.67
  metal.roughness=.38
  gate.material_override=metal
  base.add_child(gate)
  for i in 5:
   var stripe=BoxMesh.new()
   stripe.size=Vector3(4.95 if i==0 else .19,.045,.02)
   light_mesh(gate,stripe,Vector3(0,.8-i*.33,-.105),colors[u.side] if i==0 else gold)
  gates[u.id]=gate
 if u.k in [5,7]:
  var band=TorusMesh.new()
  band.inner_radius=2.2 if u.k==5 else .46
  band.outer_radius=band.inner_radius+.06
  hums[u.id]=light_mesh(base,band,Vector3.UP*(5.32 if u.k==5 else 3.2),colors[u.side])
 actors[u.id]={walker=preload("res://gait.gd").new(body) if u.k==0 else null,prior=u.p,roll=0.,legs=legs,last=u.yaw,base=base,head=head,anim=anim,mark=mark,sleeves=sleeves,lamps=lamps,socket=body.find_child("MuzzleSocket",true,false)}
func update(dt,selected,alpha=1.):
 ambient_clock-=dt
 if dt>0 and ambient_clock<=0 and dt>0 and zoom<120:
  ambient_clock=.72
  var nearest=null
  var best=zoom*1.35
  for unit in sim.all.values():
   if unit.k!=4 and unit.speed==0:continue
   var d=get_viewport().get_camera_3d().position.distance_to(land.xyz(unit.p))
   if d<best:nearest=unit;best=d
  if nearest:sound(9,nearest.p)
 busy=maxf(sim.heat,busy-dt*.42)
 var local=sim.time-last_combat<4
 combat_mix=move_toward(combat_mix,1. if local else .0,dt*(.6 if local else .16))
 var level=[.62,.65 if sim.income[0].x>12 else .12,.68 if sim.all.size()>38 or busy>2 else .05,.82 if busy>5 or sim.leaders[0].hp<1450 else .46*combat_mix]
 if sim.result:level=[.3,1.,.5,0.] if sim.result=="VICTORY" else [.65,0.,0.,0.]
 for i in 4:
  var a=songs[i]
  a.volume_db=move_toward(a.volume_db,linear_to_db(maxf(.0001,music*level[i]))-8,dt*22)
 for id in actors.keys():
  if not sim.all.has(id):
   actors[id].base.queue_free()
   actors.erase(id)
   gates.erase(id)
   hums.erase(id)
 for u in sim.all.values():
  if not actors.has(u.id):spawn(u)
  var a=actors[u.id]
  var b=a.base
  b.visible=zoom<300 or u.k>=4
  var p=u.before.lerp(u.p,alpha)
  var angle=lerp_angle(u.facing,u.yaw,alpha)
  b.position=land.xyz(p)
  b.rotation.y=angle
  if u.k==4:
   var gate=gates[u.id]
   var open=u.left>0 and u.left<1.6
   gate.scale.y=move_toward(gate.scale.y,.05 if open else 1.,dt*(1.3 if open else .68))
   gate.position.y=3.38-1.44*gate.scale.y
  if hums.has(u.id):
   var band=hums[u.id]
   band.visible=u.construct<=0
   band.position.y=(5.32 if u.k==5 else 3.2)+sin(sim.time*3)*(.08 if u.k==5 else .42)
  if u.construct>0:b.position.y-=u.construct/sim.DELAY[u.k]*3
  a.mark.visible=u.id in selected
  if a.head:a.head.rotation.y=lerp_angle(u.turret,u.aim,alpha)-angle
  if u.k in [2,3,6]:
   var elapsed=sim.RATE[u.k]-u.cd
   var kick=smoothstep(0,.06,elapsed)*(1-smoothstep(.08,.38,elapsed))
   a.head.position=Vector3(sin(a.head.rotation.y),0,cos(a.head.rotation.y))*kick*.23
  if u.k==0:
   if dt>0 or a.walker.feet[0].lock==null:a.walker.pose(b,land,dt)
   if dt>0 and a.walker.landed and zoom<105:sound(9,p)
   var since=sim.RATE[0]-u.cd+alpha*.05
   var recoil=smoothstep(0,.07,since)*(1-smoothstep(.12,.63,since))
   for part in a.sleeves:part.position.z=recoil*.57
   for i in a.lamps.size():a.lamps[i].visible=i<a.lamps.size()*smoothstep(.65,1.35,since)
  if u.k in [1,2,3]:
   var f=Vector2(-sin(angle),-cos(angle))
   b.rotation.x=atan((land.height(p+f*2)-land.height(p-f*2))*.25)
   var right=-f.orthogonal()
   b.rotation.z=atan((land.height(p+right)-land.height(p-right))*.5)
   if u.k==1 and dt>0:
    a.roll-=a.prior.distance_to(p)/.445
    a.prior=p
    var turn=clampf(angle_difference(a.last,angle)/maxf(dt,.001)*.068,-.47,.47)
    a.last=angle
    for leg in a.legs:
     leg[3].rotation.x=a.roll
     var point=leg[2].global_position
     var error=land.height(Vector2(point.x,point.z))-point.y
     var front=leg[0].position.z<0
     leg[0].rotation.x=clampf(leg[0].rotation.x+error*(.46 if front else -.46),-.24,.24)
     leg[1].rotation.y=lerp_angle(leg[1].rotation.y,turn if front else -.35*turn,minf(1,dt*12))
 for e in effects.duplicate():
  var a=e.node
  if e.has("shot"):
   var s=e.shot
   if s.life>0:
    var t=1-s.life/s.duration
    var p=e.start.lerp(land.xyz(s.to,1.8),t)
    if s.k==3:p.y+=sin(t*PI)*32
    if a.position.distance_to(p)>.01:a.look_at(p)
    a.position=p
    continue
  else:
   e.time-=dt
   if e.time>0:
    var f=1-e.time/e.maxlife
    a.scale=Vector3.ONE*maxf(.01,e.r*sqrt(f))
    e.orb.scale=Vector3.ONE*(1-f)*1.5
    continue
  a.queue_free()
  effects.erase(e)

func stop_audio():
 for child in get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
   child.stop()
   child.stream=null
