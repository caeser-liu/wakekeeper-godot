extends RefCounted
## Reference controller used for automated playtesting. Reads visible state only.
## Emits the same six bits as a keyboard, never writes the simulation.
const S=preload("res://simulation.gd")
var hold=0
var route=0
var bias=0
func _init(strategy=0):
 bias=strategy

func read_input(g):
 if g.tick%3!=0:return hold
 var home_x=300+155*sin(g.tick*.041+bias)
 if g.stage==2:home_x=clampf(g.boss_p.x+120*sin(g.tick*.036),85,515)
 var home=Vector2(home_x,580+61*sin(g.tick*.018))
 var near=[]
 for b in g.balls:
  if b.p.distance_squared_to(g.p)<247*247:near.append(b)
 var goals=[0,1,2,4,8,5,6,9,10,17,18,20,24,21,22,25,26]
 var best=1.0e30
 var best_input=0
 for mask in goals:
  var d=Vector2(int(bool(mask&2))-int(bool(mask&1)),int(bool(mask&8))-int(bool(mask&4))).normalized()
  d*=2.24 if mask&16 else 4.95
  var cost=0.0 if hold==mask else 1.2
  for t in [3,6,10,15,22,29]:
   var raw=g.p+d*t
   var pos=raw.clamp(Vector2(16,23),Vector2(584,741))
   cost+=raw.distance_to(pos)*.065
   if t==15:
    cost+=pos.distance_to(home)*.085
    cost+=maxf(0,50-minf(pos.x,600-pos.x))*.48
    if pos.y<375:cost+=(375-pos.y)*.16
   if g.inv>t:continue
   for l in g.lasers:
    if l.age+t>=S.BEAM_WARN-4 and l.age+t<S.BEAM_WARN+S.BEAM_LIVE:
     var margin=absf(l.x-pos.x)-S.BEAM_W-S.HIT
     if margin<8:cost+=(8-margin)*180/t
   for b in near:
    var future=b.p+b.v.rotated((t+1)*b.spin*.5)*t
    var dist=pos.distance_squared_to(future)
    if dist>39*39:continue
    var gap=sqrt(dist)-b.r-S.HIT
    if gap<3:cost+=95000.0/(t*(maxf(gap,0)+1))
    elif gap<15:cost+=pow(15-gap,2)*2.5/t
    else:cost+=maxf(0,25-gap)*.32/t
   for e in g.foes:
    if e.p.y>330:
     var v=Vector2(1.8*e.d if e.type==0 else 0.0,2.25)
     var gap=pos.distance_to(e.p+v*t)
     if gap<52:cost+=(52-gap)*100/t
  if cost<best:
   best=cost;best_input=mask
 hold=best_input
 if g.charge>=100 and g.inv==0 and g.tick>220:
  var count=0
  for b in g.balls:
   for j in range(0,g.wakes.size(),6):
    if b.p.distance_squared_to(g.wakes[j])<44*44:
     count+=1
     break
  if count>=5 or best>100 or (g.stage==2 and count>=3 and g.tick%51==0):hold|=32
 return hold
