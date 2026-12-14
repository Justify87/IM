extends SceneTree
func _initialize():call_deferred("probe")
func probe():
 var a=load("res://Commander.glb").instantiate()
 root.add_child(a)
 a.scale=Vector3.ONE*1.78
 var anim=a.find_child("AnimationPlayer",true,false)
 anim.play("Walk_Heavy")
 for i in 199:
  anim.seek(i/60.,true)
  for side in ["L","R"]:
   var p=a.find_child(side+"_FootContact",true,false).global_position
   print(side," ",i," ",p.y," ",p.z)
 a.free()
 quit()
