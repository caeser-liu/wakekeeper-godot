extends Node2D
## Source brief R02. Coordinates below describe the playing field, not the window.
const A=Vector2(340,20)
const BOUNDS=Vector2(600,760)
const START=Vector2(300,648)
const EVENTS=["LEFT","RIGHT","UP","DOWN","FOCUS","CAST"]
var p=START
var frame=0
var input_mask=0
var route=PackedByteArray()

func read_mask():
 var r=0
 for i in 6:
  if Input.is_key_pressed([KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SHIFT,KEY_SPACE][i]):r|=1<<i
 return r

func _physics_process(_dt):
 frame+=1
 input_mask=read_mask()
 # TODO: implement movement, firing, opponents, damage, wake, scoring and scene flow.
 # Keep one six-bit sample per simulation tick, never per draw call.
 queue_redraw()

func _draw():
 draw_rect(Rect2(A,BOUNDS),Color("102c3d"))
 draw_rect(Rect2(A,BOUNDS),Color("6594a4"),false,1)
 draw_circle(A+p,4,Color("fff1d5"))
 draw_string(ThemeDB.fallback_font,Vector2(50,90),"STARTER    /    06031",0,-1,20)
 draw_string(ThemeDB.fallback_font,Vector2(50,135),"TICK    %d"%frame,0,-1,17)
 draw_string(ThemeDB.fallback_font,Vector2(50,172),"INPUT   %02d"%input_mask,0,-1,17)
 draw_string(ThemeDB.fallback_font,Vector2(994,90),"600 x 760    /    60 Hz",0,-1,17)
