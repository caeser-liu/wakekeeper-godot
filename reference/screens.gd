extends SceneTree
## Optional visual proof. Requires a graphics window. Writes only to user://proof.
const Stage=preload("res://Main.tscn")
var view
var destination=ProjectSettings.globalize_path("user://proof")
var error_count=0

func _init():
 call_deferred("run")

func shot(label):
 view.queue_redraw()
 await RenderingServer.frame_post_draw
 var frame=root.get_texture().get_image()
 var path=destination.path_join(label+".jpg")
 var status=frame.save_jpg(path,.945)
 if status!=OK:error_count+=1
 print("SHOT ",label," ",frame.get_size()," tick=",view.g.tick," shots=",view.g.balls.size()," hull=",view.g.lives," score=",view.g.score)

func run():
 DirAccess.make_dir_recursive_absolute(destination)
 view=Stage.instantiate()
 root.add_child(view)
 view.set_process(false)
 view.set_physics_process(false)
 view.menu_time=1.38
 await process_frame
 await shot("01-title")
 view.switch_key(KEY_H)
 await shot("02-guide")
 view.switch_key(KEY_M)
 view.switch_key(KEY_V)
 for row in [[695,"03-port"],[1498,"04-warning"],[1517,"05-column"],[3540,"06-wing"],[4128,"07-crossing"],[5071,"08-night"],[5231,"09-clear"]]:
  while view.g.tick<row[0] and view.screen==view.Screen.RUN:view.advance(0)
  if view.g.tick!=row[0]:error_count+=1;break
  await shot(row[1])
  if row[0]==3540:
   view.switch_key(KEY_P)
   await shot("10-pause")
   view.switch_key(KEY_P)
 view.switch_key(KEY_Q)
 view.switch_key(KEY_ENTER)
 for i in 2300:
  view.advance(0)
  if view.screen==view.Screen.END:break
 await shot("11-loss")
 print("CAPTURE ERRORS ",error_count)
 view.free()
 await create_timer(.2).timeout
 quit(0 if error_count==0 else 1)