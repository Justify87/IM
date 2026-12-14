extends RefCounted
var materials={}
func apply(root):
 for node in root.find_children("*","MeshInstance3D",true,false):
  if not node.mesh:continue
  for i in node.mesh.get_surface_count():
   var source=node.mesh.surface_get_material(i)
   if not source is StandardMaterial3D or source.emission_enabled:continue
   if not materials.has(source):
    var m=ORMMaterial3D.new()
    m.albedo_color=source.albedo_color
    m.orm_texture=preload("res://alloy_orm.png")
    m.normal_enabled=true
    m.normal_texture=preload("res://alloy_normal.png")
    m.normal_scale=.46
    m.uv1_triplanar=true
    m.uv1_scale=Vector3.ONE*.63
    m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    m.metallic=source.metallic
    m.roughness=clampf(source.roughness*1.6,.47,1)
    materials[source]=m
   node.set_surface_override_material(i,materials[source])
