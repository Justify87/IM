extends MeshInstance3D
const W=481
const H=341
const HALF=Vector2(320,180)
var heights=PackedFloat32Array()
var nav=AStarGrid2D.new()
var rock={}
var noise=FastNoiseLite.new()
var mesas=[
 [100,0,45,38,27],[166,104,51,28,21],[14,120,40,19,13],
 [277,138,52,22,32],[50,10,23,15,16],[215,5,21,18,6],
 [6,209,94,23,36],[152,211,45,36,29],[363,45,30,95,42],[322,218,87,29,53]]
func elevation(x,z):
 var sx=x
 var sz=z
 var warp=noise.get_noise_2d(x*.37,z*.37)
 x=absf(x+warp*7+sin(z*.093)*3)
 z=absf(z+noise.get_noise_2d(sx*.31,sz*.31)*7+sin(sx*.045)*5)
 var base=noise.get_noise_2d(x*.19,z*.19)*1.3+noise.get_noise_2d(x*2,z*2)*.12
 var h=0.0
 var a=noise.get_noise_2d(sx,sz)*5+noise.get_noise_2d(x*3,z*3)*1.7
 for m in mesas:
  var u=absf(x-m[0]+(z-m[1])*.32)/m[2]
  var v=absf(z-m[1]+(x-m[0])*.13)/m[3]
  var edge=(1-pow(u*u*u+v*v*v,.333))*m[3]+a
  var rise=.25*smoothstep(-9,2,edge)+.68*smoothstep(-1,3,edge)+.07*smoothstep(3,5,edge)
  if m[4]==6:rise=smoothstep(-10,14,(1-sqrt(u*u+v*v))*18)
  h=maxf(h,rise*m[4])
 return h+base
func height(p:Vector2):
 var q=p*.5+Vector2(240,170)
 var i=clampi(int(q.x),0,W-2)+W*clampi(int(q.y),0,H-2)
 var t=q-q.floor()
 var a=heights[i]
 var b=heights[i+1]
 var c=heights[i+W]
 var d=heights[i+W+1]
 if t.x+t.y<=1:return a+(b-a)*t.x+(c-a)*t.y
 return d+(c-d)*(1-t.x)+(b-d)*(1-t.y)
func xyz(p:Vector2,y=0.0):return Vector3(p.x,height(p)+y,p.y)
func cell(p):return Vector2i((p/4).round())
func passable(c):return nav.is_in_boundsv(c) and not nav.is_point_solid(c)
func setup():
 noise.frequency=.06
 noise.fractal_octaves=4
 var v=PackedVector3Array()
 var idx=PackedInt32Array()
 for j in H:
  for i in W:
   var x=i*2-480
   var z=j*2-340
   var h=elevation(x,z)
   heights.append(h)
   v.append(Vector3(x,h,z))
   var k=i+j*W
   if i<W-1 and j<H-1:idx.append_array([k,k+1,k+W,k+W,k+1,k+W+1])
 var n=PackedVector3Array()
 for i in v.size():
  var dx=v[mini(v.size()-1,i+1)]-v[maxi(0,i-1)]
  var dz=v[mini(v.size()-1,i+W)]-v[maxi(0,i-W)]
  n.append(dz.cross(dx).normalized())
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=v
 arrays[Mesh.ARRAY_NORMAL]=n
 arrays[Mesh.ARRAY_INDEX]=idx
 mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 material_override=ShaderMaterial.new()
 material_override.shader=load("res://dust.gdshader")
 nav.region=Rect2i(-79,-44,159,89)
 nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 nav.update()
 for i in range(-79,80):
  for j in range(-44,45):
   var c=Vector2i(i,j)
   var p=Vector2(c)*4
   for u in range(-2,3):
    for w in range(-2,3):
     if absf(height(p+Vector2(u,w)*2)-height(p))>2.65:
      rock[c]=true
      nav.set_point_solid(c)
      break
    if rock.has(c):break
func pick(camera,s):
 var o=camera.project_ray_origin(s)
 var d=camera.project_ray_normal(s)
 if d.y>=0:return Vector2(o.x,o.z)
 var t=maxf(0,(55-o.y)/d.y)
 for i in 200:
  var r=o+d*t
  var p=Vector2(r.x,r.z)
  if r.y<=height(p):
   var lo=t-1
   for j in 10:
    var mid=(lo+t)*.5
    r=o+d*mid
    if r.y>height(Vector2(r.x,r.z)):lo=mid
    else:t=mid
   return Vector2(r.x,r.z).clamp(-HALF,HALF)
  t+=1
 return Vector2(o.x,o.z)
