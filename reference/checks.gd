extends SceneTree
## From reference/: godot --headless --path . --script res://checks.gd
const S=preload("res://simulation.gd")
const Controller=preload("res://pilot.gd")
const Demo=preload("res://demo.gd")
const Scene=preload("res://Main.tscn")
var passed=0
var fails=[]
var proof={}
func check(label,condition):
 if condition:
  passed+=1;print("PASS ",label)
 else:
  fails.append(label)
  print("FAIL ",label)

func _init():
 call_deferred("run")

func tests():
 var g=S.new()
 for sample in [[1,20],[18,10],[32,1],[0,9]]:
  for count in sample[1]:g.step(sample[0])
 check("R02 input sheet sample",g.tick==40 and absf(g.p.x-223.4)<.01 and g.p.y==648 and g.fired==21 and g.casts==1 and absf(g.charge-1.71)<.001 and g.foes.is_empty())
 g=S.new()
 g.step(S.RIGHT|S.UP)
 check("R02 diagonal normalized and auto shot",absf(g.p.distance_to(S.START)-4.95)<.001 and g.fired==3)
 var origin=g.p
 g.step(S.SLOW|S.LEFT)
 check("R02 focus velocity",absf(g.p.distance_to(origin)-2.24)<.001)
 for j in 195:g.step(S.UP|S.LEFT)
 check("R02 north-west clamp",g.p==Vector2(16,23))
 for j in 220:g.step(S.DOWN|S.RIGHT)
 check("R02 south-east clamp",g.p==Vector2(584,741))
 g=S.new()
 g.charge=50
 g.bullet(g.p+Vector2(28,0),Vector2.ZERO,5.0)
 for j in 7:g.step(0)
 check("R03 exact graze limit, once",g.grazing==1 and g.hits==0 and g.score==25 and absf(g.charge-(52.5+7*.19))<.001)
 g.bullet(g.p+Vector2(9,0),Vector2.ZERO,5.0)
 g.bullet(g.p,Vector2.ZERO)
 g.step(0)
 check("R03 hit has precedence, single hit and refill",g.hits==1 and g.lives==4 and g.inv==100 and g.grazing==1 and g.charge==100)
 for i in 99:g.step(0)
 check("R03 shield tick 99",g.hits==1 and g.inv==1)
 g.step(0)
 check("R03 shield expires",g.hits==2 and g.lives==3)
 g=S.new()
 for j in 57:g.step(S.RIGHT)
 var left=g.wakes[2]+Vector2(0,49)
 var outside=left+Vector2(0,.1)
 g.balls.clear()
 g.bullet(left,Vector2.ZERO)
 g.bullet(outside,Vector2.ZERO)
 g.bullet(g.p,Vector2.ZERO)
 g.bullet(Vector2(30,42),Vector2.ZERO)
 var initial_score=g.score
 g.step(S.CAST)
 check("R04 old route and endpoint, far pellets preserved",g.casts==1 and g.woven==2 and g.charge==0 and g.balls.size()==2 and g.score==initial_score+130 and g.inv==35)
 g.charge=100
 g.step(S.CAST)
 check("R04 held key cannot retrigger",g.casts==1)
 g.step(0)
 g.step(S.CAST)
 check("R04 next edge works",g.casts==2)
 g=S.new()
 g.charge=85
 g.step(S.CAST)
 check("R04 low charge",g.casts==0 and g.charge<86)
 g=S.new()
 for j in 125:g.step(S.LEFT if j<60 else S.UP)
 check("R04 two seconds, 121 endpoints",g.wakes.size()==121 and absf(g.wakes[0].x-275.25)<.01)
 g=S.new()
 g.laser(300)
 for j in 71:g.step(0)
 check("R05 warning before beam",g.lasers[0].age==71 and g.hits==0 and g.notices.find("beam")==-1)
 g.step(0)
 check("R05 beam on tick 72",g.hits==1 and g.notices.has("beam"))
 g.step(S.CAST)
 check("R05 cast leaves beam",g.lasers.size()==1)
 for j in 14:g.step(0)
 check("R05 live lasts through tick 87",g.lasers.size()==1)
 g.step(0)
 check("R05 gone on tick 88",g.lasers.is_empty())
 g=S.new()
 g.laser(g.p.x)
 for i in 90:g.step(S.LEFT|S.SLOW)
 check("R05 slow retreat viable",g.hits==0 and g.lasers.is_empty())
 g=S.new()
 g.lives=3;g.charge=60
 g.pearls=17
 g.gems.append({"p":g.p,"v":Vector2.ZERO,"age":4})
 g.step(0)
 check("R06 18th drop restores a light",g.lives==4 and g.pearls==0 and g.score==80 and g.charge>64)
 g.lives=5;g.pearls=17
 g.gems.append({"p":g.p,"v":Vector2.ZERO,"age":1})
 g.step(0)
 check("R06 overflow reward",g.lives==5 and g.score==800)
 g=S.new(true)
 for i in 1320:g.step(0)
 check("R07 first channel transition",g.stage==1 and g.frame==0 and g.lasers.is_empty() and g.balls.is_empty() and g.charge==100)
 for i in 1440:g.step(0)
 check("R07 second channel transition",g.stage==2 and g.frame==0 and g.boss_hp==2580 and g.hits>0 and g.lives==5)
 # Artificial state used solely for boundary testing, not for end-to-end play.
 g.frame=4199
 g.step(0)
 check("R07 timed loss at boss limit",g.state==S.LOST and g.reason=="timeout")
 g=S.new()
 for j in 6960:
  g.step(0)
  if g.state!=0:break
 proof["no_keys"]=g.summary()
 print("NO_KEYS ",JSON.stringify(g.summary()))
 check("R03 idle loses in normal mode",g.state==S.LOST and g.lives==0 and g.reason=="hull")
 var freeze_g=S.new()
 for j in 58:freeze_g.step(0)
 freeze_g.foes.clear()
 freeze_g.balls.clear()
 freeze_g.step(S.CAST)
 check("R04 stationary activation",freeze_g.p==S.START and freeze_g.casts==1 and freeze_g.woven==0 and freeze_g.pulse==23)
 var frozen=g.summary()
 g.step(63)
 check("R08 settled game ignores input",frozen==g.summary())
 g=S.new(true)
 for i in 6960:
  var mask=S.LEFT if i%196<98 else S.RIGHT
  if g.charge>=100 and i>165:mask|=S.CAST
  g.step(mask)
  if g.state!=S.LIVE:break
 print("PRACTICE ",JSON.stringify(g.summary()))
 check("R09 practice counts damage without spending lights",g.hits>5 and g.practice and g.lives==5)

func playtests():
 var recording=Demo.tape()
 var replayed=S.new()
 for b in recording:replayed.step(b)
 print("DEMO ",JSON.stringify(replayed.summary()))
 check("R09 demo data is valid and finishes",recording.size()==5231 and replayed.state==S.WON and replayed.tick==recording.size() and replayed.score==71300)
 for n in 3:
  var g=S.new()
  var pilot=Controller.new(n)
  var marks=[]
  var tape=PackedByteArray()
  var phases_ok=true
  var max_danger=0
  var seen_types=[]
  var lasers_seen=false
  for i in 6960:
   var mask=pilot.read_input(g)
   tape.append(mask)
   g.step(mask)
   if not g.lasers.is_empty():lasers_seen=true
   max_danger=maxi(max_danger,g.balls.size())
   for f in g.foes:
    if not seen_types.has(f.type):seen_types.append(f.type)
   if g.notices.has("phase"):
    marks.append([g.tick,g.phase,g.boss_hp])
    if not (g.charge==100 and g.balls.is_empty() and g.lasers.is_empty() and g.freeze==77):phases_ok=false
   if g.state!=0:break
  var again=S.new()
  for mask in tape:again.step(mask)
  print("PILOT ",n," ",JSON.stringify(g.summary())," phase=",marks)
  check("R07 three boss sections / "+str(n),phases_ok and marks.size()==2 and marks[0][1]==1 and marks[1][1]==2 and marks[0][2]<=1720 and marks[1][2]<=860)
  check("R07 asset and danger coverage / "+str(n),seen_types.size()==3 and lasers_seen and max_danger>=80 and g.grazing>0 and g.woven>0)
  check("R08 clear from frame zero / "+str(n),g.state==S.WON and g.reason=="clear" and g.boss_hp==0 and g.phase==2 and g.kills>=20 and not g.practice)
  check("R09 input tape reproduces result / "+str(n),g.summary()==again.summary() and g.tick==tape.size())
  if n==0:check("R09 baseline tape / local build",g.summary()==replayed.summary() and tape==recording)
  proof[str(n)]=g.summary()

func press_key(play,k):
 var ev=InputEventKey.new()
 ev.keycode=k;ev.pressed=true
 play._unhandled_input(ev)

func interface_tests():
 var view=Scene.instantiate()
 root.add_child(view)
 view.set_process(false)
 view.set_physics_process(false)
 await process_frame
 press_key(view,KEY_H)
 check("R01 guide",view.screen==view.Screen.GUIDE)
 press_key(view,KEY_ESCAPE)
 view.click(Vector2(157,554))
 check("R01 click training",view.g.practice and view.screen==view.Screen.RUN)
 await create_timer(.15).timeout
 press_key(view,KEY_M)
 check("R10 mute",not view.sound and view.sfx.mute)
 for i in 60:view.advance(S.LEFT)
 var point=view.g.p
 press_key(view,KEY_P)
 for j in 50:view.advance(S.DOWN)
 check("R08 pause freezes replay clock",view.g.tick==60 and view.g.p==point and view.tape.size()==60)
 press_key(view,KEY_ESCAPE)
 view.advance(S.RIGHT)
 check("R08 resume",view.g.tick==61 and view.g.p!=point)
 view._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
 check("R08 loss of window focus",view.screen==view.Screen.PAUSE)
 press_key(view,KEY_R)
 check("R08 restart clean",view.g.practice and view.g.tick==0 and view.tape.is_empty() and view.g.p==S.START and view.g.charge==100 and view.g.balls.is_empty())
 press_key(view,KEY_Q)
 press_key(view,KEY_V)
 check("R09 empty last tape starts demonstration",view.replay and view.tape.size()==5231)
 press_key(view,KEY_Q)
 press_key(view,KEY_ENTER)
 for i in 3000:
  view.advance(0)
  if view.screen==view.Screen.END:break
 var summary=view.g.summary()
 var high=view.best
 check("R08 settled best",summary==proof["no_keys"] and high==summary.score and not view.last.is_empty())
 press_key(view,KEY_V)
 for i in 3000:
  view.advance(S.RIGHT|S.CAST)
  if view.screen==view.Screen.END:break
 check("R09 last run replay ignores live keys",summary==view.g.summary() and view.replay and high==view.best)
 press_key(view,KEY_Q)
 press_key(view,KEY_T)
 for mask in Demo.tape():view.advance(mask)
 check("R09 practice excluded from best",view.screen==view.Screen.END and view.g.state==S.WON and view.g.score>high and view.best==high and view.last_training)
 press_key(view,KEY_Q)
 press_key(view,KEY_M)
 check("R10 audio transients",view.sound and view.sfx.sounds.size()==13 and view.sfx.sounds.hit.data.size()>2000)
 await create_timer(.15).timeout
 view.sfx.silence(true)
 check("R10 no active voices after mute",view.sfx.players.all(func(channel):return not channel.playing))
 view.free()
func run():
 tests()
 playtests()
 await interface_tests()
 await create_timer(.18).timeout
 print("RESULT ",passed," pass / ",fails.size()," fail")
 if not fails.is_empty():print("Failed checks: ",fails)
 quit(0 if fails.is_empty() else 1)
