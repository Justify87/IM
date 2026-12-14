extends SceneTree
func _initialize():call_deferred("run")
func run():
 var terrain=load("res://terrain.gd").new()
 terrain.setup()
 var failures=0
 for fps in [30,60,120]:
  var body=Node3D.new()
  root.add_child(body)
  body.scale=Vector3.ONE*1.78
  var model=load("res://Commander.glb").instantiate()
  body.add_child(model)
  var walker=load("res://gait.gd").new(model)
  var p=Vector2(-260,24)
  for i in 30*fps:
   var sec=float(i)/fps
   var angle=-PI/2+clampf(sec-13.,0.,2.)*PI/2
   if sec>1 and sec<28 and (sec<13 or sec>15):p+=Vector2(-sin(angle),-cos(angle))*8/fps
   body.position=terrain.xyz(p)
   body.rotation.y=angle
   walker.pose(body,terrain,1./fps)
  print(fps," Hz, contacts ",walker.contacts," max support error ",walker.max_error," penetration ",walker.peak_depth)
  if walker.max_error>.05 or walker.peak_depth>.02 or walker.contacts<40:failures+=1
  body.free()
 terrain.free()
 quit(failures)
