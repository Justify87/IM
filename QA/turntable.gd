extends SceneTree
# Run with godot --path game --resolution 640x360 --script ../QA/turntable.gd
func _initialize():call_deferred("run")
func run():
 var main=load("res://Main.tscn").instantiate()
 root.add_child(main)
 main.set_process(false)
 main.ui.hide()
 main.markers.hide()
 main.t.hide()
 var stage=MeshInstance3D.new()
 stage.mesh=PlaneMesh.new()
 stage.mesh.size=Vector2(500,500)
 stage.material_override=StandardMaterial3D.new()
 stage.material_override.albedo_color=Color("2d343e")
 stage.material_override.roughness=.7
 main.add_child(stage)
 for child in main.v.get_children():
  if child is Node3D:child.visible=false
 main.cam.environment.fog_enabled=false
 main.cam.environment.background_color=Color("2d343e")
 main.sun.light_color=Color.WHITE
 main.sun.rotation_degrees=Vector3(-49,-145,0)
 main.sun.directional_shadow_max_distance=60
 main.cam.environment.ambient_light_color=Color("b8c5d3")
 main.cam.environment.ambient_light_energy=.73
 main.cam.environment.tonemap_exposure=1.
 main.cam.fov=27
 for k in 8:
  var u=main.m.add(k,0,Vector2.ZERO)
  main.v.spawn(u)
  var a=main.v.actors[u.id]
  a.base.rotation.y=0
  a.mark.hide()
  var center=Vector3.UP*[3.7,1.05,1.36,2.,2.8,2.7,2.1,4.7][k]
  for i in 4:
   var orbit=[.58,1.57,3.8,0.][i]
   var rise=[.23,.1,.38,.07][i]
   var d=[24,9.3,12,16,36,21,18,26][k]
   main.cam.position=center+Vector3(sin(orbit)*cos(rise),sin(rise),-cos(orbit)*cos(rise))*d
   main.cam.look_at(center)
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://")+"../renders/%d-%d.jpg"%[k,i],.95)
  a.base.visible=false
 main.shutdown()
