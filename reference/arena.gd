extends "res://paint.gd"
const ROUTES=["回灯港","雾中礁","白夜之翼"]
const ARCS=["回旋潮","交错礁","夜尽潮"]
const FOE_RED=Color("f4433e")
const FLARE=Color("ff8553")
const FIELD=Color("071929")
const INK=Color("05131e")

func base_sea(g,t):
 box(0,0,1280,800,DUSK)
 var tone=[Color("104358"),Color("113949"),Color("283550")][g.stage]
 for i in 95:
  box(340,20+i*8,600,8,tone.lerp(FIELD,smoothstep(0,1,i/94.0)*.90+.05))
 var cx=640+sin(t*.12)*31
 var cy=133+sin(t*.41)*5
 for rad in [151,137,114,108]:
  ring(cx,cy,rad,fade(BRASS,.11))
 coin(cx,cy,104,fade(BRASS,.048))
 for i in 60:
  var u=Vector2.from_angle(TAU*i/60+PI*.5+t*.051)
  var a=137 if i%5==0 else 144
  draw_line(v(cx,cy)+u*a,v(cx,cy)+u*149,fade(BRASS,.19),1.3,true)
 for k in 19:
  var pos=fposmod(k*49+t*20,850)-45
  for s in [-1,1]:
   var x=640+s*(282-absf(sin(.003*pos+.8))*47)
   var width=noise(k+6)*98
   pen(x,pos,x-s*width,pos,fade(FOAM,.084))
 for k in 112:
  var y=fposmod(noise(k+25)*870+t*(24+16*noise(k)),864)-28
  var x=343+noise(k+377)*594+sin(y*.033*.74+k)*7
  var s=.85+noise(k+602)*1.25
  pen(x,y,x-1.3,y+s*4,fade(FOAM,.12 if k%5 else .21),s*.65)
 for i in 3:
  var y=fposmod(i*337+t*33,1011)-75
  for s in [-1,1]:
   var x=640+s*301
   var w=20+29*noise(i+(4 if s>0 else 0))
   for j in [9,5,0]:
    chain([x,y-134-j,x-s*(w+j),y-29-j,x-s*(w-9+j),y+33,x-s*(w+15+j),y+103,x,y+166+j],fade(FOAM,.1 if j>0 else .21),1.1)
   poly([x,y-134,x-s*w,y-29,x-s*(w-9),y+33,x-s*(w+15),y+103,x,y+166],fade(INK,.42))
 for i in 32:
  var x=346+noise(i+236)*586
  var y=fposmod(noise(i+409)*850+t*36,830)-21
  star(x,y,1.1+2*noise(i),fade(BRASS,.16))
 if g.frame<130:
  var a=smoothstep(0,19,g.frame)*(1-smoothstep(67,130,g.frame))
  mid("S E A    "+["I","I I","I I I"][g.stage],640,302,15,fade(BRASS,a),1)
  mid(ROUTES[g.stage],640,355,41,fade(IVORY,a),3)
  for s in [-1,1]:
   pen(640+s*109,340,640+s*151,340,fade(BRASS,a*.63))
   mark(640+s*102,340,4.2,fade(BRASS,a))

func beam_view(l,t):
 var x=A.x+l.x
 if l.age<72:
  var intensity=.19+.21*pow(float(l.age)/72,2)+.09*sin(t*27)
  box(x-28,20,56,760,fade(SCARLET,intensity))
  for s in [-1,1]:
   for i in 33:
    var y=20+fposmod(i*24+t*117,768)
    pen(x+28*s,y,x+28*s,y+12,fade(FLARE,.95),1.5)
  for k in 9:
   var y=20+fposmod(k*95+t*130,855)
   chain([x-11,y-5,x,y+2,x+11,y-5],fade(AMBER,.65),2)
  box(x-13,51,26,29,ASH);mid("!",x,74,23,IVORY,2)
  box(x-28,26,56*float(l.age)/72,5,BRASS)
 else:
  box(x-39,20,78,760,fade(SCARLET,.29))
  box(x-28,20,56,760,FLARE)
  box(x-23,20,46,760,BRASS)
  box(x-18,20,36,760,IVORY)
  for i in 12:
   var y=20+fposmod(i*68+t*260,816)
   pen(x-14,y,x+14,y-33,PEARL,3)

func path_points(source):
 var line=PackedVector2Array()
 for pos in source:
  if line.is_empty() or line[-1]!=A+pos:line.append(A+pos)
 return line

func trail_view(g,t):
 var line=path_points(g.wakes)
 if line.size()>1:
  draw_polyline(line,fade(PLASMA,.12),10,true)
  draw_polyline(line,fade(PLASMA,.7),2.0,true)
  for j in range(0,line.size(),12):
   var pt=line[j]
   coin(pt.x,pt.y,2.1,PLASMA)
  var origin=line[0]
  ring(origin.x,origin.y,6,fade(PLASMA,.7))
 if g.pulse>0:
  var u=g.pulse/23.0
  var glow=path_points(g.cast_wake)
  if glow.size()>1:
   draw_polyline(glow,fade(PLASMA,.25*u),88,true)
   draw_polyline(glow,fade(PLASMA,.5*u),27,true)
   draw_polyline(glow,fade(IVORY,.96*u),4,true)
  for j in range(0,glow.size(),15):
   var pt=glow[j]
   ring(pt.x,pt.y,44*(1.3-u*.57),fade(PLASMA,.52*u),1.5)
  var tip=glow[-1]
  coin(tip.x,tip.y,44,fade(PLASMA,.37*u))
  ring(tip.x,tip.y,66-u*21,fade(IVORY,.7*u),2)
  if g.last_caught>0:
   mid("+"+str(g.last_caught*65),clampf(tip.x,385,895),clampf(tip.y-92+26*u,66,768),17,BRASS,2)
 for item in g.gems:
  var q=A+item.p
  var rr=6+.7*sin(t*12+item.age)
  halo(q.x,q.y,16,BRASS,.7)
  mark(q.x,q.y,rr+2,DEEP);mark(q.x,q.y,rr,BRASS);mark(q.x,q.y,3,IVORY)
 for a in g.arrows:
  var p=A+a.p
  var tail=p-a.v*(1.26 if a.guide else 1.9)
  draw_line(p,tail,fade(PLASMA,.16),4.7,true)
  draw_line(p,tail,fade(PLASMA,.72) if a.guide else LENS,1.3 if a.guide else 1.8,true)
  coin(p.x,p.y,1.7,LENS)

func hazard_view(g):
 for b in g.balls:
  var pt=b.p+A
  var x=pt.x
  var y=pt.y
  var r=b.r
  if b.style==1:
   var tangent=b.v.normalized()
   draw_line(pt-tangent*12,pt-tangent*3,fade(FLARE,.55),2.4,true)
   coin(x,y,r+1.22,INK);coin(x,y,r,FLARE)
   coin(x,y,r*.73,FOE_RED);coin(x,y,r*.43,IVORY)
  else:
   coin(x,y,r+1.2,INK)
   coin(x,y,r,FOE_RED)
   coin(x,y,r*.62,Color("ff9c70"))
   coin(x,y,r*.36,PEARL)

func fleet(g,t,fx):
 for e in g.foes:
  skiff(e.p+A,t,[.71,.89,1.07][e.type],e.type,e.flash)
 if g.stage==2 and g.boss_hp>0:
  var boss=A+g.boss_p
  if g.freeze>0:
   ring(boss.x,boss.y,143-g.freeze,fade(IVORY,g.freeze/91.0),1.8)
   ring(boss.x,boss.y,176-g.freeze,fade(BRASS,g.freeze/91.0),1.8)
  manta(boss,t,1.02,.068*sin(t*3),g.phase,g.boss_flash)
 for z in fx:
  var q=A+z[0]
  var d=z[1]
  var color=[PLASMA,IVORY,FLARE,BRASS,SCARLET][z[2]]
  var strength=minf(1,z[3]/13.0)
  draw_line(q,q+d*1.75,fade(color,strength*.91),1.4+strength*.5,true)
 var pos=A+g.p
 var slow=bool(g.last_input&16)
 if g.inv>0:
  var pulse=.53+.34*cos(t*20)
  ring(pos.x,pos.y,31+sin(t*13)*2,fade(PLASMA,pulse),1.6)
  draw_arc(pos,32,-PI*.5,TAU*minf(1,g.inv/100.0)-PI*.5,42,BRASS,2,true)
 ship(pos,1.0,g.tilt*.23,t,slow)
 hazard_view(g)
 if slow or g.inv>0:
  coin(pos.x,pos.y,5.9,DUSK);coin(pos.x,pos.y,4,LENS)
  ring(pos.x,pos.y,6.9,PLASMA,1.2)
 if g.inv>87:
  for s in [-1,1]:
   for k in 12:box(640+s*(300-3*k)-(3 if s>0 else 0),20,3,760,fade(FOE_RED,.49*(1-k/12.0)*(g.inv-87)/13.0))

func lamp(x,y,s,on):
 var ink=SCARLET if on else SLATE
 if on:halo(x,y,s*2.1,AMBER,.62)
 pen(x,y-s*1.32,x,y-s*.7,BRASS if on else SLATE,1)
 poly([x,y-s,x+s*.65,y-s*.42,x+s*.58,y+s*.45,x,y+s,x-s*.58,y+s*.45,x-s*.65,y-s*.42],ink)
 if on:mark(x,y,s*.68,BRASS);mark(x,y,s*.4,PEARL)
 pen(x,y+s,x,y+s*1.32,ink,1)

func pair_row(x,y,w,name,val,col=IVORY):
 txt(name,x,y,16,FOAM);right(str(val),x+w,y+1,20,col,2)
func rule_line(x,y,w):
 pen(x,y,x+w,y,fade(SLATE,.68))
func plate(index,x,y):
 box(x-11,y-11,22,22,ASH)
 mid(str(index),x,y+5,13,IVORY,2)

func panels(g,t,replay,sound,best):
 for x in [0,940]:
  box(x,0,340,800,DUSK)
  for i in 24:
   var px=x+26+283*noise(i+59)
   var py=16+noise(i+142)*760
   coin(px,py,1,fade(BRASS,.14))
 box(340,0,600,20,DUSK);box(340,780,600,20,DUSK)
 border(339,19,602,762,SLATE,1.5)
 for x in [339,941]:
  for y in [19,781]:mark(x,y,4.5,BRASS)
  for k in 11:
   var l=8 if k%5==0 else 3
   pen(x,50+k*70,x+l*(-1 if x<640 else 1),50+k*70,SLATE)
 crest(70,77,1.0)
 txt("回潮灯",108,85,32,IVORY,3)
 txt("W A K E K E E P E R",48,129,18,BRASS,1)
 rule_line(49,160,240)
 txt("当前航分",49,201,17,FOAM)
 right("SCORE",289,201,14,SLATE,2)
 txt("%08d"%g.score,48,255,43,IVORY,2)
 pair_row(50,294,237,"最高航分","%08d"%best,BRASS)
 rule_line(49,327,240)
 txt("船 灯",49,370,17,FOAM)
 if g.practice:right("练习 · 无损",287,370,17,PLASMA)
 else:right("%d / 5"%g.lives,287,370,19,IVORY,2)
 for i in 5:lamp(67+50.5*i,412,16.8,i<g.lives)
 pair_row(50,481,237,"灯珠","%02d / 18"%g.pearls,BRASS)
 for i in 18:
  box(50+i*13.3,497,10.6,6,BRASS if i<g.pearls else REEF)
 pair_row(50,554,237,"击破","%03d"%g.kills)
 pair_row(50,592,237,"擦弹","%03d"%g.grazing)
 pair_row(50,630,237,"回收","%03d"%g.woven)
 if g.combo>0:
  txt("连续击破",50,691,16,FOAM)
  right("x %02d"%g.combo,287,692,24,AMBER,2)
  box(50,708,237,3,REEF);box(50,708,237*g.combo_t/120.0,3,AMBER)
 else:
  pen(50,692,287,692,fade(SLATE,.65))
 if replay:txt("回放中   ·   Q 退出",50,751,17,PLASMA)
 elif g.practice:txt("练习受击   %d"%g.hits,50,751,17,PLASMA)
 else:txt("正式航线   /   困难",50,751,16,BRASS)

 var x=990
 var end=1230
 var left=(g.LEVELS[g.stage]-g.frame)/60.0
 txt("航 程   /   0"+str(g.stage+1),x,58,17,BRASS)
 right("%02d:%02d"%[int(ceil(left)/60),int(ceil(left))%60],end,58,17,FOAM,2)
 txt(ROUTES[g.stage],x,111,34,IVORY,3)
 for j in 3:
  var u=1.0 if j<g.stage else (float(g.frame)/g.LEVELS[j] if j==g.stage else 0)
  box(x+j*82,137,75,4,REEF);box(x+j*82,137,75*u,4,BRASS)
  if g.stage==j:mark(x+j*82+75*u,139,4.7,BRASS)
 if g.stage==2:
  txt("0%d   %s"%[g.phase+1,ARCS[g.phase]],x,188,18,IVORY)
  right("%d"%g.boss_hp,end,188,20,FLARE,2)
  for j in 3:
   box(x+j*82,206,75,8,REEF)
   box(x+j*82,206,75*clampf((g.boss_hp-860*j)/860.0,0,1),8,SCARLET)
 else:
  txt("驶离港口，收集灯珠。" if g.stage==0 else "离开橙色预警带。",x,186,17,BONE)
  txt("集满 18 颗，补一盏船灯。" if g.stage==0 else "雷柱不能被回潮收走。",x,215,16,FOAM)
 rule_line(x,252,240)
 var ready=g.charge>=100
 txt("回 潮",x,296,21,IVORY,3)
 right("%03d%%"%int(g.charge),end,297,23,PLASMA if ready else FOAM,2)
 var bar=x+2.5
 border(x,316,240,15,SLATE,1)
 box(bar,319,235*g.charge/100.0,9,PLASMA if ready else SLATE)
 for j in range(1,10):pen(x+24*j,319,x+24*j,328,DUSK,1)
 if ready:
  box(x,352,240,45,fade(PLASMA,.08+sin(t*4)*.02))
  border(x,352,240,45,fade(PLASMA,.51))
  mid("空格   ·   收回航迹",1110,381,18,PLASMA)
 else:
  txt("擦弹或拾取灯珠可蓄能",x,380,16,FOAM)
 rule_line(x,432,240)
 for i in 5:
  var y=470+i*49
  keycap(x,y,81,["WASD","SHIFT","SPACE","P / ESC","M"][i])
  txt(["航行","低速精瞄","回潮","暂停","音效开" if sound else "音效关"][i],x+105,y+20,17,IVORY)
 rule_line(x,723,240)
 mid("船炮自动发射",1110,755,16,FOAM)

func paint_game(g,t,fx,replay,sound,best):
 base_sea(g,t)
 for l in g.lasers:beam_view(l,t)
 trail_view(g,t)
 fleet(g,t,fx)
 panels(g,t,replay,sound,best)

func pause_view():
 box(0,0,1280,800,fade(INK,.66))
 box(405,205,470,390,DEEP);border(405,205,470,390,BRASS,1)
 crest(640,264,1.05)
 mid("暂泊",640,337,42,IVORY,3)
 mid("航线、弹幕和倒计时已暂停",640,385,18,FOAM)
 crest_button(459,428,362,"P / ESC","继续航行",true)
 mid("R   重新起航       Q   返回港口",640,545,17,BONE)

func guide_view(t):
 backdrop(t)
 box(0,0,1280,800,fade(INK,.78))
 box(144,78,992,644,DEEP);border(144,78,992,644,fade(BRASS,.75))
 crest(215,147,1.08)
 txt("航行指南",261,159,35,IVORY,3)
 right("H / ESC    返回",1080,157,17,FOAM)
 rule_line(195,196,890)
 for k in 4:
  var y=269+k*97
  plate(k+1,208,y-15)
  txt(["认准灯心","先铺后收","绕开雷柱","送灯出海"][k],247,y-7,22,BRASS,3)
  txt(["方向键或 WASD 移动，船炮自动开火。按住 Shift 低速航行。","满能时按空格，收走刚才两秒轨迹附近的敌弹，短暂无敌。","橙色虚线带先预告，再亮起。提前横移，回潮不能清除雷柱。","撑过前两段，在第三段的 70 秒内击败白翼。P 可暂停。"][k],403,y-23,17,IVORY)
  txt(["只有中心白点会受击。敌弹贴近而不命中，算一次擦弹。","擦弹与捡灯珠都能加快蓄能。船身两侧的细青光是友军炮火。","每次受击损失一盏船灯。捡满 18 颗金色灯珠可补回一盏。","练习航线记录受击次数，不扣船灯。回放时按 Q 可直接结束。"][k],403,y+9,16,FOAM)
 rule_line(195,607,890)
 crest_button(198,636,365,"ENTER","正式起航",true)
 crest_button(713,636,365,"T","练习航线")

func debrief(g,replay,best):
 box(0,0,1280,800,fade(INK,.74))
 box(406,93,468,614,DEEP);border(406,93,468,614,fade(BRASS,.8))
 crest(640,160,1.3)
 var success=g.state==1
 var heading="灯火长明" if success else ("潮时已尽" if g.reason=="timeout" else "船灯熄灭")
 mid(heading,640,241,45,IVORY,3)
 mid(("回放结束" if replay else ("练习结束" if g.practice else "航行结算"))+"   /   "+ROUTES[g.stage],640,283,17,FOAM)
 mid("%08d"%g.score,640,346,40,BRASS,2)
 rule_line(462,375,356)
 pair_row(462,411,356,"航行时间","%02d:%05.2f"%[g.tick/3600,fmod(g.tick/60.0,60.0)])
 pair_row(462,447,356,"击破   /   受击","%d  /  %d"%[g.kills,g.hits])
 pair_row(462,483,356,"擦弹   /   回收","%d  /  %d"%[g.grazing,g.woven])
 pair_row(462,519,356,"正式最高航分","%08d"%best)
 crest_button(462,557,356,"R","再次出航",true)
 mid("V   回放本局          Q   返回港口",640,662,17,FOAM)
