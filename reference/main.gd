extends "res://arena.gd"
## Window-level input is deliberately separate from the deterministic encounter.
const S=preload("res://simulation.gd")
const Demo=preload("res://demo.gd")
const Fx=preload("res://sound.gd")
enum Screen {MENU, GUIDE, RUN, PAUSE, END}
var screen=Screen.MENU
var g=S.new()
var fx=[]
var sfx
var best=0
var sound=true
var menu_time=0.0
var tape=PackedByteArray()
var last=PackedByteArray()
var last_training=false
var replay=false
var rng=RandomNumberGenerator.new()
var tap_cast=false
var show_demo=false

func _ready():
 prepare_type()
 sfx=Fx.new()
 add_child(sfx)
 rng.seed=43749

func tap():
 if sound:sfx.play("tap")
func start(training=false,recording=PackedByteArray()):
 replay=not recording.is_empty()
 tape=recording.duplicate()
 screen=Screen.RUN
 g=S.new(training)
 rng.seed=43749
 fx.clear()
 tap_cast=false
 tap()
 queue_redraw()
func play_last():
 show_demo=last.is_empty()
 if show_demo:start(false,Demo.tape())
 else:start(last_training,last)

func switch_key(key):
 if key==KEY_M:
  sound=not sound
  sfx.silence(not sound)
  tap()
  queue_redraw()
  return
 if screen==Screen.MENU or screen==Screen.GUIDE:
  if key in [KEY_ENTER,KEY_KP_ENTER]:start(false)
  elif key==KEY_T:start(true)
  elif key==KEY_H or (key in [KEY_ESCAPE,KEY_Q] and screen==Screen.GUIDE):
   screen=Screen.GUIDE if screen==Screen.MENU else Screen.MENU
   tap()
  elif key==KEY_V:play_last()
 elif key==KEY_Q or (key==KEY_ESCAPE and screen==Screen.END):
  screen=Screen.MENU;fx.clear();tap_cast=false;tap()
 elif key in [KEY_P,KEY_ESCAPE] and screen in [Screen.RUN,Screen.PAUSE]:
  screen=Screen.PAUSE if screen==Screen.RUN else Screen.RUN
  tap_cast=false
  tap()
 elif key==KEY_R:
  start(g.practice)
 elif screen==Screen.END and key==KEY_V:
  if replay:start(g.practice,tape)
  else:play_last()
 elif screen==Screen.END and key in [KEY_ENTER,KEY_KP_ENTER]:start(g.practice)
 elif screen==Screen.RUN and key in [KEY_SPACE,KEY_X] and not replay:tap_cast=true
 queue_redraw()

func click(pos):
 if screen==Screen.MENU:
  if Rect2(84,458,378,57).has_point(pos):switch_key(KEY_ENTER)
  elif Rect2(84,529,378,57).has_point(pos):switch_key(KEY_T)
  elif Rect2(82,608,185,44).has_point(pos):switch_key(KEY_H)
  elif Rect2(278,608,182,44).has_point(pos):switch_key(KEY_V)
  elif Rect2(1078,701,160,48).has_point(pos):switch_key(KEY_M)
 elif screen==Screen.GUIDE:
  if Rect2(198,636,365,57).has_point(pos):switch_key(KEY_ENTER)
  elif Rect2(713,636,365,57).has_point(pos):switch_key(KEY_T)
  elif Rect2(936,120,168,58).has_point(pos):switch_key(KEY_H)
 elif screen==Screen.PAUSE:
  if Rect2(459,428,362,57).has_point(pos):switch_key(KEY_P)
  elif Rect2(485,513,160,55).has_point(pos):switch_key(KEY_R)
  elif Rect2(650,513,160,55).has_point(pos):switch_key(KEY_Q)
 elif screen==Screen.END:
  if Rect2(462,557,356,57).has_point(pos):switch_key(KEY_R)
  elif Rect2(480,630,160,60).has_point(pos):switch_key(KEY_V)
  elif Rect2(645,630,170,60).has_point(pos):switch_key(KEY_Q)
 elif screen==Screen.RUN:
  if Rect2(990,352,240,45).has_point(pos):switch_key(KEY_SPACE)
  elif Rect2(990,612,230,44).has_point(pos):switch_key(KEY_P)
  elif Rect2(990,661,230,44).has_point(pos):switch_key(KEY_M)

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo:
  switch_key(ev.keycode if ev.keycode!=0 else ev.physical_keycode)
 elif ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT and ev.pressed:
  click(ev.position)
func _notification(what):
 if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT and screen==Screen.RUN:
  screen=Screen.PAUSE
  tap_cast=false
  queue_redraw()

func keys():
 var m=0
 if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):m|=S.LEFT
 if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):m|=S.RIGHT
 if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):m|=S.UP
 if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):m|=S.DOWN
 if Input.is_key_pressed(KEY_SHIFT):m|=S.SLOW
 if tap_cast or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_X):m|=S.CAST
 tap_cast=false
 return m

func tick_fx():
 for j in range(fx.size()-1,-1,-1):
  var z=fx[j]
  z[0]+=z[1]
  z[1]*=.958
  z[3]-=1
  if z[3]<=0:fx.remove_at(j)
 for burst in g.bursts:
  for i in burst[2]:
   var velocity=Vector2.from_angle(rng.randf_range(0,TAU))*rng.randf_range(1.2,4.6)
   fx.append([burst[0],velocity,burst[1],rng.randi_range(8,24)])
 while fx.size()>280:fx.pop_front()

func advance(mask):
 if screen!=Screen.RUN:return
 if replay:
  if g.tick>=tape.size():
   screen=Screen.MENU;return
  mask=tape[g.tick]
 else:tape.append(mask)
 g.step(mask)
 tick_fx()
 if sound:
  var played=[]
  for n in g.notices:
   if played.has(n) or (n=="shot" and g.tick%18!=1):continue
   sfx.play(n);played.append(n)
 if g.state!=S.LIVE:
  screen=Screen.END
  if not replay:
   last=tape.duplicate();last_training=g.practice
   if not g.practice:best=maxi(best,int(g.score))
 queue_redraw()
func _physics_process(_dt):
 if screen==Screen.RUN:advance(0 if replay else keys())
func _process(dt):
 if screen in [Screen.MENU,Screen.GUIDE]:
  menu_time+=dt
  queue_redraw()
func _draw():
 if screen==Screen.MENU:paint_menu(menu_time,not last.is_empty(),best,sound)
 elif screen==Screen.GUIDE:guide_view(menu_time)
 else:
  paint_game(g,g.tick/60.0,fx,replay,sound,best)
  if screen==Screen.PAUSE:pause_view()
  elif screen==Screen.END:debrief(g,replay,best)
