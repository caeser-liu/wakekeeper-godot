extends RefCounted
## 60 Hz deterministic combat. No rendering state, wall clock or asset dependencies.
const W=600.0
const H=760.0
const LEFT=1
const RIGHT=2
const UP=4
const DOWN=8
const SLOW=16
const CAST=32
const LIVE=0
const WON=1
const LOST=2
const LEVELS=[1320,1440,4200]
const HP=2580
const HIT=4.0
const GRAZE=23.0
const RIBBON=44.0
const WAKE=120
const START=Vector2(300,648)
const MAX_HP=5
const SHIELD=100
const BEAM_WARN=72
const BEAM_LIVE=16
const BEAM_W=28.0
var tick=0
var stage=0
var frame=0
var state=LIVE
var practice=false
var reason=""
var p=START
var tilt=0.0
var lives=MAX_HP
var inv=0
var charge=100.0
var score=0
var combo=0
var combo_t=0
var kills=0
var grazing=0
var casts=0
var woven=0
var hits=0
var pearls=0
var total_pearls=0
var serial=0
var boss_hp=HP
var boss_p=Vector2(300,-92)
var phase=0
var cycle=0
var freeze=0
var boss_flash=0
var pulse=0
var max_active=0
var fired=0
var generated=0
var last_input=0
var words=[]
var foes=[]
var balls=[]
var arrows=[]
var gems=[]
var wakes=[]
var cast_wake=[]
var lasers=[]
var notices=[]
var last_caught=0
var bursts=[]

func _init(is_practice=false):
 practice=is_practice
 wakes=[p]

func emit(pos,kind=0,count=1):
 bursts.append([pos,kind,count])

func bullet(pos,velocity,r=5.0,style=0,swirl=0.0):
 generated+=1
 balls.append({"p":pos,"v":velocity,"r":float(r),"style":style,"spin":swirl,"near":false,"age":0})

func burst(pos,count,speed,angle,style=0,spin=0.0):
 for i in count:
  bullet(pos,Vector2.from_angle(angle+TAU*float(i)/count)*speed,5.3 if style==0 else 4.4,style,spin)

func fan(pos,n,spread,spd,offset=0.0,style=1):
 var heading=(p-pos).angle()+offset
 for i in n:
  var t=float(i)/maxi(n-1,1)-.5
  bullet(pos,Vector2.from_angle(heading+t*spread)*spd,4.8,style)

func laser(x):
 lasers.append({"x":clampf(float(x),34,W-34),"age":0})
 notices.append("warn")

func spawn(x,kind,d=1):
 serial+=1
 foes.append({"p":Vector2(x,-26),"origin":x,"d":d,"age":0,"type":kind,"hp":[12,32,64][kind],"id":serial,"flash":0})

func schedule():
 var f=frame
 if stage==0:
  if f>=45 and f<1170 and f%216 in [45,65,85,105]:
   var unit=f%216
   var side=1 if (f/216)%2==0 else -1
   spawn(300-side*(257-(unit-45)*1.03),0,side)
  if f in [194,562,922]:
   spawn(135,1,1)
   spawn(465,1,-1)
  if f in [360,772,1086]:spawn(300,2,1 if f!=772 else -1)
 elif stage==1:
  if f in [50,368,720,1100]:
   spawn(208,2,-1)
   spawn(392,2,1)
  if f>92 and f<1270 and f%147 in [8,39]:
   var side=1 if f%147==8 else -1
   spawn(300-side*210,0,side)
   spawn(300+side*180,1,-side)
  if f>100 and f<1300 and f%195==121:
   laser(p.x)
   laser(p.x+(-185 if p.x>300 else 185))
 elif stage==2:
  boss_step()

func boss_step():
 if frame<=96:
  boss_p=Vector2(300,lerpf(-96,141,1-pow(1-float(frame)/96,3)))
  return
 if freeze>0:
  freeze-=1
  return
 cycle+=1
 boss_p.x=300+sin(float(cycle)*.014+phase*PI)*129*minf(1,cycle/100.0)
 boss_p.y=139+23*sin(float(cycle)*.026)
 var b=boss_p
 if phase==0:
  if cycle%11==1:
   for j in 4:
    bullet(b,Vector2.from_angle(cycle*.021+j*PI*.5)*2.15,5.7,0,.002)
  if cycle%92==52:
   fan(b+Vector2(-73,1),5,1.27,3.25)
   fan(b+Vector2(73,1),5,1.27,3.25)
  if cycle%165==90:burst(b,19,1.95,cycle*.11)
 elif phase==1:
  if cycle%136==30:
   var s=p.x-170 if p.x>310 else p.x+170
   laser(p.x)
   laser(s)
  if cycle%77==16:
   burst(b+Vector2(-55,15),13,2.04,.35+cycle*.009,0,.004)
   burst(b+Vector2(55,15),13,2.04,-cycle*.009,0,-.004)
  if cycle%88 in [34,46]:fan(b,5,.72,3.3,0)
 else:
  if cycle%10==0:
   var angle=cycle*.014+sin(cycle*.009)
   for i in 5:bullet(b,Vector2.from_angle(angle+i*TAU/5)*2.3,5.3,0,-.003)
  if cycle%123==20:burst(b,20,2.5,cycle*.002,1,.0046)
  if cycle%105==34:fan(b,7,1.48,3.5)
  if cycle%212==150:laser(p.x)

func enemy_step():
 for j in range(foes.size()-1,-1,-1):
  var e=foes[j]
  e.age+=1
  e.flash=maxi(0,e.flash-1)
  var t=float(e.age)
  if e.type==0:
   e.p=Vector2(e.origin+e.d*(t*1.78+20*sin(t*.029)),-29+t*2.05)
   if e.age in [47,123,211] and e.p.y<p.y-70:
    fan(e.p,3,.54,2.5 if stage==0 else 2.9)
  elif e.type==1:
   e.p.x=e.origin+e.d*55*sin(t*.023)
   e.p.y=-27+190*(1-exp(-t/50))+maxf(t-210,0)*2.44
   if e.age%79==65 and e.p.y<550:burst(e.p,9 if stage==0 else 12,1.75+t*.001,.12+t*.01,0,e.d*.0014)
  else:
   e.p.x=e.origin+e.d*61*sin(t*.018)
   e.p.y=-42+225*(1-exp(-t/57))+maxf(t-290,0)*2.0
   if e.age%66==64 and e.p.y<520:fan(e.p,7,1.7,3.03)
   if e.age%17==0 and e.age>52 and e.p.y<395:burst(e.p,4,1.98,t*.04,0,e.d*.004)
  if e.p.y>H+55 or e.p.x< -55 or e.p.x>W+55:
   foes.remove_at(j)
   continue
  if e.p.distance_squared_to(p)<pow([15.0,18.0,22.0][e.type]+HIT,2):hurt()
 if stage==2 and frame>96 and (p-boss_p).length_squared()<46*46:hurt()

func move_pilot(mask):
 var dx=int(bool(mask&RIGHT))-int(bool(mask&LEFT))
 var dy=int(bool(mask&DOWN))-int(bool(mask&UP))
 var slow=bool(mask&SLOW)
 var dir=Vector2(dx,dy).normalized()
 p=(p+dir*(2.24 if slow else 4.95)).clamp(Vector2(16,23),Vector2(W-16,H-19))
 tilt=lerpf(tilt,float(dx),.22)
 wakes.append(p)
 if wakes.size()>WAKE+1:wakes.pop_front()
 if mask&CAST and not(last_input&CAST) and charge>=100.0:cast_now()
 if tick%6==1:
  for t in [-1,0,1]:
   var width=9 if slow else 18
   arrows.append({"p":p+Vector2(width*t,-10+abs(t)*6),"v":Vector2(.5*t if not slow else .06*t,-12.0),"guide":t!=0,"damage":3 if t else 2,"age":0})
   fired+=1
  notices.append("shot")

func aim(pos):
 if stage==2 and frame>96 and boss_hp>0 and boss_p.y<=pos.y:return boss_p
 var best=1e12
 var target=pos+Vector2(0,-900)
 for f in foes:
  if f.p.y<=pos.y and f.p.y>0:
   var d=pos.distance_squared_to(f.p)
   if d<best:best=d;target=f.p
 return target

func friendly_step():
 for j in range(arrows.size()-1,-1,-1):
  var a=arrows[j]
  a.age+=1
  if a.guide:
   var w=aim(a.p)-a.p
   if w.length_squared()>4:
    a.v=a.v.lerp(w.normalized()*12.0,.18).normalized()*12.0
  a.p+=a.v
  var used=a.p.y< -45 or a.age>84 or a.p.x< -54 or a.p.x>W+54
  if stage==2 and frame>96 and freeze==0:
   var pos=(a.p-boss_p)/Vector2(1.9,1)
   if pos.length_squared()<38*38:
    used=true
    boss_hp=maxi(boss_hp-a.damage,0);boss_flash=3;score+=3
    emit(a.p,1)
    if (phase==0 and boss_hp<=1720) or (phase==1 and boss_hp<=860):
     phase+=1
     freeze=77;cycle=0
     charge=100.0;inv=maxi(inv,60)
     balls.clear();lasers.clear();notices.append("phase");emit(boss_p,3,29)
    elif boss_hp==0:
     state=WON;reason="clear"
     score+=5000+lives*600+maxi(0,LEVELS[2]-frame)
     balls.clear();lasers.clear();notices.append("win");emit(boss_p,3,60)
     return
  if not used:
   for k in range(foes.size()-1,-1,-1):
    var e=foes[k]
    if e.p.y>=0 and e.p.distance_squared_to(a.p)<pow([17.0,21.0,28.0][e.type],2):
     e.hp-=a.damage;e.flash=3;used=true;emit(a.p,1)
     if e.hp<=0:
      kills+=1;combo=mini(combo+1,12);combo_t=120
      score+=int([100,200,400][e.type])*(combo+3)/4
      emit(e.p,2,10+3*e.type);notices.append("sink")
      for t in e.type+1:
       gems.append({"p":e.p,"v":Vector2(1.6*(t-e.type*.5),-1.1),"age":0})
      foes.remove_at(k)
     break
  if used:arrows.remove_at(j)

func cast_now():
 charge=0.0;casts+=1
 inv=maxi(inv,35)
 pulse=23;cast_wake=wakes.duplicate()
 last_caught=0
 for i in range(balls.size()-1,-1,-1):
  var b=balls[i]
  var rr=pow(RIBBON+b.r,2)
  var touch=cast_wake[-1].distance_squared_to(b.p)<=rr
  if not touch:
   for k in range(1,cast_wake.size()):
    if cast_wake[k]==cast_wake[k-1]:continue
    var pt=Geometry2D.get_closest_point_to_segment(b.p,cast_wake[k-1],cast_wake[k])
    if b.p.distance_squared_to(pt)<=rr:
     touch=true
     break
  if touch:
   emit(b.p,3,3);balls.remove_at(i)
   last_caught+=1
 woven+=last_caught;score+=last_caught*65
 notices.append("cast")
 emit(p,3,16)

func hurt():
 if inv>0 or state!=LIVE:return
 hits+=1
 if not practice:lives-=1
 inv=SHIELD;combo=0;combo_t=0;charge=100.0
 notices.append("hit");emit(p,4,16)
 if lives<=0:
  lives=0;state=LOST;reason="hull";notices.append("lost")

func hazards_step():
 for i in range(lasers.size()-1,-1,-1):
  var l=lasers[i]
  l.age+=1
  if l.age>=BEAM_WARN+BEAM_LIVE:
   lasers.remove_at(i);continue
  if l.age==BEAM_WARN:notices.append("beam")
  if l.age>=BEAM_WARN and absf(l.x-p.x)<BEAM_W+HIT:hurt()
 for i in range(balls.size()-1,-1,-1):
  var b=balls[i]
  b.age+=1
  if b.spin!=0:b.v=b.v.rotated(b.spin)
  b.p+=b.v
  if b.age>465 or b.p.y>H+25 or b.p.y< -60 or b.p.x< -34 or b.p.x>W+34:
   balls.remove_at(i);continue
  var d=b.p.distance_squared_to(p)
  if d<=pow(HIT+b.r,2):
   if inv==0:
    hurt();balls.remove_at(i)
  elif not b.near and d<=pow(GRAZE+b.r,2) and inv==0:
   b.near=true;grazing+=1;score+=25
   charge=minf(100,charge+2.5)
   emit(b.p,0,2);notices.append("graze")
 max_active=maxi(max_active,balls.size())

func pickup_step():
 for i in range(gems.size()-1,-1,-1):
  var g=gems[i]
  g.age+=1
  var d=p.distance_squared_to(g.p)
  if d<145*145 or g.age>80:
   g.v=g.v.lerp((p-g.p).normalized()*8.4,.25)
  else:g.v.y=minf(g.v.y+.055,2.1)
  g.p+=g.v
  if p.distance_squared_to(g.p)<22*22:
   score+=80;pearls+=1;total_pearls+=1
   if pearls>=18:
    pearls-=18
    if lives<MAX_HP and not practice:lives+=1
    else:score+=640
    notices.append("life")
   charge=minf(100,charge+4.0)
   emit(g.p,3,3);gems.remove_at(i)
  elif g.p.y>H+90:gems.remove_at(i)

func advance_stage():
 if stage==2:
  reason="timeout";state=LOST;notices.append("lost")
  return
 stage+=1;frame=0;combo_t=0;combo=0
 charge=100.0;inv=maxi(inv,45)
 foes.clear();balls.clear();lasers.clear();arrows.clear()
 cast_wake.clear();pulse=0
 wakes=[p];notices.append("stage")
 score+=1000

func step(mask):
 if state!=LIVE:return
 notices.clear();bursts.clear()
 tick+=1;frame+=1
 charge=minf(100.0,charge+.19)
 if inv>0:inv-=1
 if pulse>0:pulse-=1
 if boss_flash>0:boss_flash-=1
 if combo_t>0:
  combo_t-=1
  if combo_t==0:combo=0
 move_pilot(mask)
 schedule()
 enemy_step()
 if state==LIVE:friendly_step()
 if state==LIVE:hazards_step()
 if state==LIVE:pickup_step()
 if state==LIVE and frame>=LEVELS[stage]:advance_stage()
 last_input=mask

func summary():
 return {"status":state,"reason":reason,"score":int(score),"frames":tick,"point_x":roundi(p.x*100),"point_y":roundi(p.y*100),"sector":stage,"sector_frame":frame,"phase":phase,"boss":boss_hp,"life":lives,"hits":hits,"defeated":kills,"grazes":grazing,"casts":casts,"caught":woven,"lanterns":total_pearls,"shots":fired,"spawned":generated,"peak":max_active,"practice":practice}
