extends SceneTree
func _initialize():
 for s in ["Commander","Scout"]:
  var a=load("res://"+s+".glb").instantiate()
  root.add_child(a)
  var anim=a.find_child("AnimationPlayer",true,false)
  for key in anim.get_animation_list():print(key," ",anim.get_animation(key).length)
  a.free()
 quit()
