extends SceneTree
# Interactive HUD placement study. F8 toggles layout without resetting the match.
var game
var center=false
func _initialize():call_deferred("open")
func open():
 game=load("res://Main.tscn").instantiate()
 root.add_child(game)
 game.action("play")
 game.action("fac")
 for n in 5:game.production(n%3+1)
 game.note("F8  •  Compare left and center layouts")
 var shortcut=Shortcut.new()
 var event=InputEventKey.new()
 event.keycode=KEY_F8
 shortcut.events=[event]
 var button=Button.new()
 button.text="F8   /   Layout"
 button.shortcut=shortcut
 button.position=Vector2(18,134)
 game.ui.add_child(button)
 button.pressed.connect(toggle)
func toggle():
 center=not center
 var dock=game.ui.bottom
 if center:
  dock.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
  dock.grow_horizontal=Control.GROW_DIRECTION_BOTH
  dock.offset_left=0
  dock.offset_right=0
  dock.offset_bottom=-18
  dock.offset_top=-18
 else:game.ui.anchor_panel(dock,18,-18,false,true)
 dock.reset_size()
 game.note("B   /   Center" if center else "A   /   Left")
