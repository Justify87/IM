import bpy as b,math as m,os
from mathutils import Vector
D=b.data; O=b.ops
O.wm.read_factory_settings(use_empty=True)
mats=[]
for i,c in enumerate([(.025,.028,.04),(.077,.086,.11),(.49,.48,.46),(.95,.36,.006),(1,.42,.025),(.23,.24,.25)]):
 a=D.materials.new(str(i));a.use_nodes=True
 p=a.node_tree.nodes.get('Principled BSDF')
 p.inputs['Base Color'].default_value=(*c,1);p.inputs['Metallic'].default_value=.58;p.inputs['Roughness'].default_value=.35
 if i==4:
  p.inputs['Emission Color'].default_value=(*c,1);p.inputs['Emission Strength'].default_value=2.3
 mats.append(a)
def finish(a,c,r):
 a.data.materials.append(mats[c])
 if r:
  mod=a.modifiers.new('Chamfer','BEVEL');mod.width=r;mod.segments=2
  a.modifiers.new('Normals','WEIGHTED_NORMAL')
 return a
def panel(x,y,z,w,d,h,c=1,r=.07,t=1,shift=0,rot=0):
 pts=[]
 for top in [0,1]:
  a=w/2*(t if top else 1);l=d/2;f=min(.26,a*.35,l*.35)
  pts.extend([(X,Y+shift*top,h*(top-.5)) for X,Y in [(-a+f,-l),(a-f,-l),(a,-l+f),(a,l-f),(a-f,l),(-a+f,l),(-a,l-f),(-a,-l+f)]])
 mesh=D.meshes.new('Casting');mesh.from_pydata(pts,[],[list(reversed(range(8))),list(range(8,16))]+[(i,(i+1)%8,(i+1)%8+8,i+8) for i in range(8)])
 a=D.objects.new('Panel',mesh);b.context.collection.objects.link(a);a.location=(x,y,z);a.rotation_euler.x=rot
 return finish(a,c,r)
def cyl(x,y,z,r,h,c=1,n=16,rot=0):
 O.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=h,location=(x,y,z),rotation=(0,rot,0))
 return finish(b.context.object,c,min(r*.1,h*.14))
def bar(a,q,w,c):
 a=Vector(a);q=Vector(q);v=q-a
 obj=panel(*((a+q)/2),w,w,v.length,c,.045,.84)
 obj.rotation_euler=v.to_track_quat('Z','Y').to_euler()
def save(name):
 O.object.select_all(action='SELECT')
 b.context.view_layer.objects.active=b.context.selected_objects[0]
 O.object.convert(target='MESH');O.object.join()
 O.object.transform_apply(location=True,rotation=True,scale=True)
 O.export_scene.gltf(filepath=os.path.abspath('game/'+name+'.glb'),export_apply=True)
 O.object.delete()
panel(0,0,.2,13,11,.4,0)
panel(0,-3,2.1,10,5,4,0,.2,.77)
panel(0,-4,4.6,4.2,3.8,3,1,.25,.83)
panel(0,-2.05,5.46,2.7,.1,.15,4)
panel(0,1,3.68,9,8,.95,1,.14,.86)
panel(0,5,3.8,8,.84,.83,2,.1,.92)
for i in [-1,0,1]:
 panel(i*1.3,1,4.39,.94,4,.86,0,.09,.92,-.65)
 panel(i*1.3,2.76,4.32,.19,.12,.5,4,.025,rot=.65)
panel(0,-.8,4.87,5.4,1,.44,5)
panel(0,5.6,.19,7,3.8,.22,5,.06,rot=-.098)
for s in [-1,1]:
 panel(s*4.68,0,1.94,3.6,10,3.82,1,.16,.68)
 panel(s*4.61,.3,3.17,3.52,6,1.8,2,.12,.65)
 panel(s*4.7,3,3.19,3.45,.32,1.85,3,.04,.65)
 bar((s*4.75,5,.2),(s*3.48,5,3.95),.89,2)
 panel(s*3.13,4.94,1.85,.56,.63,3.25,0)
 panel(s*3.12,5.28,1.6,.1,.1,1,4)
 panel(s*1.9,5.45,3.55,1.34,.1,.12,4)
 panel(s*2.35,5.6,.33,.09,3.6,.04,3,.01,rot=-.098)
 for j in range(5):
  panel(s*5.96,j*2.23-4.42,1.1,1.94,1.34,2,1,.09,.55)
  panel(s*6.79,j*2.23-4.42,.63,.1,.62,.15,4)
  panel(s*2.77,4.6+j*.56,.42-j*.053,.45,.28,.035,3,.01).rotation_euler.z=s*.48
for side in [-1,1]:
 for j in range(9):
  panel(side*4.65,-2.8+j*.39,4.105,1.4,.24,.1,0,.025)
  panel(side*4.65,-2.8+j*.39,4.16,1.22,.075,.05,5,.01)
 for j in range(6):
  panel(side*2.85,4.75-j*.86,.52,.33,.13,.06,4,.015)
 for j in range(4):
  panel(side*2.82,-.5+j*1.35,1.8,.29,.34,2.7,5,.05)
 panel(side*2.1,3.8,.91,1,.91,1.1,1,.08)
 panel(side*2.1,4.27,1,.76,.045,.086,3,.01)
 for j in range(3):panel(side*(1.9+j*.21),4.3,.76,.045,.045,.38,0,.01)
for j in range(5):panel(0,4-j*1.02,.428,4.88,.98,.05,1,.02)
# Split side shields, a roof bridge, rear service access and segmented ramp.
for side in [-1,1]:
 for j in range(3):
  y=-1.85+1.98*j
  panel(side*5.87,y,3.15,.42,1.92,1.86,2 if j!=2 else 1,.048,.87).rotation_euler.y=-side*.33
  panel(side*6.04,y,2.24,.27,1.75,.13,0,.026)
  for n in [-1,1]:cyl(side*6.21,y+n*.66,2.51,.068,.07,0,8,m.pi/2)
 bar((side*2.7,-.82,4.0),(side*2.09,-.82,5.08),.44,1)
 panel(side*2.68,-4.41,3.81,1.48,2.54,1.73,5,.095,.8)
 panel(side*2.68,-4.41,4.71,.19,2.06,.08,3,.015)
 for n in range(4):panel(side*3.48,-5.51,1.12+n*.5,1.37,.17,.22,0,.025)
 panel(side*3.55,5.74,.35,.8,1.74,.61,1,.075,.68,-.42)
 panel(side*2.94,5.46,.395,.52,1.55,.09,0,.014,rot=-.098)
 for n in range(4):panel(side*2.94,4.92+n*.39,.51-n*.038,.48,.16,.03,3,.01).rotation_euler.z=side*.51
 panel(side*1.03,6,.305,2.01,2.7,.095,5,.02,rot=-.098)
for n in range(5):panel(0,-5.94,3.02+n*.45,2.76,.14,.31,0,.035)
panel(0,-4,6.12,2.99,2.82,.12,5,.04)
panel(0,-4,6.2,2.02,.16,.07,0,.018)
save('Factory')
for k in range(3):
 a=k*m.tau/3;u=m.cos(a);v=m.sin(a)
 def pt(r,h):return (u*r,v*r,h)
 cyl(*pt(2.94,.18),.47,.36,1,8)
 for x,y,w,c in [((2.94,.33),(2.73,1.88),.48,1),((2.73,1.8),(1.2,5.3),.55,2),((1.2,5.1),(.62,7.44),.5,1),((2.83,1.88),(2.48,2.68),.58,3),((2.61,3),(2,4.4),.15,4),((1,5),(.7,8+k*.66),.48,2)]:
  bar(pt(*x),pt(*y),w,c)
for z,r,h,c in [(.22,1.4,.44,0),(.54,1.22,.28,2),(.85,.21,.6,4),(1.8,.22,1.36,1),(3,.39,1.7,0),(3.1,.42,.14,4),(4.7,.55,2.4,1),(6.1,.84,2,0),(7.13,1.54,.34,1),(7.16,1.57,.09,4),(8,.51,3,1)]:
 cyl(0,0,z,r,h,c)
for i in range(3):
 a=i*m.tau/3
 u,v=m.cos(a),m.sin(a)
 for z,r,h in [(1.18,.27,.12),(2.28,.41,.13),(3.48,.46,.11),(4.1,.56,.14)]:
  if i==0:cyl(0,0,z,r,h,5)
 for j in range(3):
  panel(u*.86,v*.86,5.56+j*.19,.12,.34,.075,4,.01).rotation_euler.z=a
 bar((u*.42,v*.42,7),(u*.42,v*.42,9.7-i*.59),.34,2 if i else 1)
 bar((u*.6,v*.6,7.53),(u*.6,v*.6,9.52-i*.59),.092,4 if i==0 else 0)
for i in range(3):
 a=i*m.tau/3;u=m.cos(a);v=m.sin(a)
 for r,h in [(2.91,.73),(2.62,1.93),(1.24,5.04)]:
  cyl(u*r,v*r,h,.31,.52,1,12,m.pi/2).rotation_euler.z=a+m.pi/2
  cyl(u*r,v*r,h,.2,.56,5,12,m.pi/2).rotation_euler.z=a+m.pi/2
 for j in [-1,1]:
  bar((2.61*u-j*v*.19,2.61*v+j*u*.19,2.22),(1.47*u-j*v*.19,1.47*v+j*u*.19,4.53),.12,0)
 panel(u*1.23,v*1.23,.51,.23,.5,.12,4,.02).rotation_euler.z=a
save('Extractor')
for z,r,h,c in [(.5,4,1,0),(1.2,3.6,.62,5),(3,2.5,4,1),(5,2.8,.52,0),(5.4,2.2,.12,4),(5.7,1.8,.35,1)]:
 cyl(0,0,z,r,h,c,12)
for i in range(12):
 a=i*m.pi/6
 for r,z,h,w,c in [(2.6,3,4,.82,2),(3.08,2.88,1.16,.11,4),(3.29,1,.98,.89,1)]:
  panel(m.sin(a)*r,m.cos(a)*r,z,w,.73,h,c,.05,.79).rotation_euler.z=-a
 for j in range(4):
  panel(m.sin(a)*3.02,m.cos(a)*3.02,3.76+j*.21,.64,.27,.12,0,.017).rotation_euler.z=-a
 panel(m.sin(a)*3.2,m.cos(a)*3.2,1.92,.49,.8,1.07,5,.05,.79).rotation_euler.z=-a
 panel(m.sin(a)*2.22,m.cos(a)*2.22,5.42,.77,1.05,.47,1,.06,.74).rotation_euler.z=-a
 if i%3==0:bar((m.sin(a)*3.92,m.cos(a)*3.92,.39),(m.sin(a)*3.04,m.cos(a)*3.04,3.83),.54,2)
cyl(0,0,5.91,1.42,.16,0,24)
cyl(0,0,6.02,1.08,.14,5,12)
cyl(0,0,6.13,.37,.11,3,12)
save('Reactor')
for name in ['Vanguard','Longbow','Bastion']:
 if name=='Bastion':
  for z,r,h,c in [(.42,3,.84,1),(1,2.35,.45,2),(1.7,1.5,1.4,0),(2,1.58,.2,4),(2.5,2,.6,5)]:cyl(0,0,z,r,h,c,8)
  z=3.4
 else:
  z=1.77
  panel(0,0,.93,3,4.6,1.13,1,.1,.8,-.4)
  for s in [-1,1]:
   panel(1.46*s,0,.59,1.02,4.97,1.14,0,.16)
   for i in range(7):
    cyl(s*1.95,i*.65-2,.55,.31,.16,5,12,m.pi/2)
    panel(1.52*s,i*.72-2.16,1.2,1.13,.68,.44,2 if i!=4 else 3,.06,.87)
   panel(1.49*s,2.48,1.1,.5,.15,.13,4)
 if name=='Longbow':
  for side in [-1,1]:
   panel(side*1.26,-2.57,.96,1.37,2.26,1.45,1,.07,.85)
   for j in range(6):panel(side*1.26,-3.39+j*.28,1.71,1.08,.14,.12,5,.02)
   bar((side*1.42,-3.33,1.2),(side*2.22,-3.76,.18),.32,2)
 elif name=='Vanguard':
  for side in [-1,1]:
   panel(side*1.15,2.24,1.1,1.95,.49,.93,2,.07,.92,-.43)
   for j in range(5):panel(side*2.,-1.89+.83*j,1.01,.31,.76,.65,1,.05,.79)
 else:
  for i in range(6):
   a=i*m.pi/3
   bar((2.64*m.cos(a),2.64*m.sin(a),.3),(1.54*m.cos(a),1.54*m.sin(a),2.43),.68,2)
 if name!='Bastion':
  for side in [-1,1]:
   for i in range(7):
    y=-2.03+i*.67
    cyl(side*2.01,y,.54,.243,.12,1,12,m.pi/2)
    cyl(side*2.09,y,.54,.128,.07,5,8,m.pi/2)
    panel(side*1.55,y,1.445,.75,.106,.064,0,.011)
   for y in [-2.49,2.49]:
    for j in range(4):panel(side*1.48,y,.29+j*.21,.83,.09,.11,1,.014)
   panel(side*1.45,-2.56,1.1,.55,.09,.086,4,.015)
 else:
  for i in range(12):
   a=i*m.pi/6
   panel(2.58*m.cos(a),2.58*m.sin(a),.92,.9,.72,.44,1,.028,.8).rotation_euler.z=a
   if i%2:panel(2.9*m.cos(a),2.9*m.sin(a),.96,.28,.53,.09,4,.015).rotation_euler.z=a
 save(name+'Base')
 panel(0,0,z,2.64,2.84,1.17,1,.1,.7,-.32)
 for s in [-1,1]:
  panel(s*.97,0,z+.18,.89,2.98,.93,2,.08,.72,-.3)
  panel(s*.97,1.39,z+.06,.57,.16,.12,4)
  panel(s*.97,-.79,z+.66,.71,.29,.04,3)
 for j in range(6):
  panel(0,-1.38+j*.15,z+.62,1.03,.095,.07,0,.018)
 cyl(0,.15,z+.62,.45,.15,5,12)
 for x in ([0] if name=='Vanguard' else [-.43,.43]):
  pitch={'Longbow':.55,'Bastion':.14,'Vanguard':.06}[name]
  def rail(start,end,w,c):
   mid=(start+end)/2
   panel(x,mid*m.cos(pitch),z+mid*m.sin(pitch),w,end-start,w,c,.035,rot=pitch)
  rail(.45,1.65,.71,0)
  rail(1.6,2.1,.55,3)
  length={'Longbow':5.6,'Bastion':2.8,'Vanguard':3.7}[name]
  rail(2,length,.4,1)
  rail(length-.58,length,.51,5)
  rail(length,length+.04,.29,0)
  rail(length+.04,length+.06,.17,4)
  if name=='Longbow':
   for j in range(5):rail(2.2+j*.45,2.36+j*.45,.49,0)
 for side in [-1,1]:
  for j in range(3):
   y=-1.04+j*.88
   panel(side*1.4,y,z+.13,.19,.84,.59,1,.032,.76,-.06).rotation_euler.y=-side*.24
   panel(side*1.46,y,z+.17,.115,.61,.32,5 if j!=1 else 3,.018).rotation_euler.y=-side*.24
  panel(side*1.,.51,z+.665,.41,.81,.065,5,.016)
  for j in range(3):panel(side*1.,.34+j*.19,z+.71,.33,.06,.05,0,.009)
  cyl(side*.78,-1.34,z+.73,.1,.23,0,8)
  cyl(side*.78,-1.34,z+1.06,.027,.52,5,8)
 panel(0,.35,z+.84,.67,.67,.25,0,.04,.79)
 panel(0,.69,z+.85,.39,.066,.075,4,.015)
 save(name+'Head')
