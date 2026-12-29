extends Node2D
## All the art in the game is generated here from original curves and polygons.
const DUSK=Color("071823")
const DEEP=Color("081e2e")
const REEF=Color("113246")
const SLATE=Color("376073")
const FOAM=Color("88b5c1")
const IVORY=Color("fff1d5")
const PEARL=Color("fffaf0")
const BRASS=Color("edc677")
const AMBER=Color("f5a851")
const SCARLET=Color("e95037")
const ASH=Color("a63a2a")
const PLASMA=Color("72ede1")
const LENS=Color("dafffb")
const BONE=Color("e3d2ae")
const A=Vector2(340,20)
const PI2=TAU
var serif
var sans
var small
var title_font

func prepare_type():
 serif=SystemFont.new()
 serif.font_names=PackedStringArray(["Georgia","Times New Roman","Noto Serif CJK SC","Songti SC","SimSun","DejaVu Serif"])
 sans=SystemFont.new()
 sans.font_names=PackedStringArray(["Microsoft YaHei UI","Noto Sans CJK SC","PingFang SC","Microsoft Yahei","Arial","DejaVu Sans"])
 small=SystemFont.new()
 small.font_names=PackedStringArray(["Consolas","Menlo","DejaVu Sans Mono","Liberation Mono"])
 title_font=SystemFont.new()
 title_font.font_names=PackedStringArray(["STKaiti","KaiTi","STSong","Noto Serif CJK SC","Songti SC","SimSun","DengXian"])
 title_font.font_weight=700

func fade(c,t):
 return Color(c.r,c.g,c.b,clampf(t,0,1))
func v(x,y):return Vector2(x,y)
func box(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),c)
func border(x,y,w,h,c,th=1):draw_rect(Rect2(x,y,w,h),c,false,th)
func pen(x,y,r,s,c,th=1.0):draw_line(v(x,y),v(r,s),c,th,true)
func coin(x,y,r,c):draw_circle(v(x,y),float(r),c,true,-1,true)
func halo(x,y,r,c,a=1.0):
 for i in range(6,0,-1):
  coin(x,y,r*i/6.0,fade(c,a*(7-i)*.025))
func ring(x,y,r,c,th=1):draw_arc(v(x,y),float(r),0,TAU,72,c,th,true)
func poly(ps,c):
 var points=PackedVector2Array()
 for i in range(0,ps.size(),2):points.push_back(v(ps[i],ps[i+1]))
 draw_colored_polygon(points,c)
func chain(ps,c,width=1.0):
 var points=PackedVector2Array()
 for i in range(0,ps.size(),2):points.append(v(ps[i],ps[i+1]))
 draw_polyline(points,c,width,true)
func txt(s,x,y,size=18,c=IVORY,style=0,anchor=0):
 var font=[sans,serif,small,title_font][style]
 var px=x
 if anchor!=0:px-=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*anchor*.5
 draw_string(font,v(roundf(px),roundf(y)),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func mid(s,x,y,size=18,c=IVORY,style=0):txt(s,x,y,size,c,style,1)
func right(s,x,y,size=18,c=IVORY,style=0):txt(s,x,y,size,c,style,2)
func mark(x,y,s,c):
 poly([x,y-s,x+s*.7,y,x,y+s,x-s*.7,y],c)
func noise(i):
 var q=sin(float(i)*31.417+15.07)*41253.714
 return q-floor(q)
func star(x,y,s,c):
 pen(x-s,y,x+s,y,c,maxf(1,s*.27))
 pen(x,y-1.4*s,x,y+1.4*s,c,maxf(1,s*.26))
 coin(x,y,s*.32,c)
func moon(x,y,r,t,bright=true):
 var color=IVORY if bright else SLATE
 for i in range(12,0,-1):
  coin(x,y,r*(1+.075*i),fade(BRASS if bright else FOAM,.013 if bright else .01))
 coin(x,y,r,color)
 if bright:
  for i in 32:
   var yy=y-r+2*r*i/32
   var extent=sqrt(maxf(0,r*r-(y-yy)*(y-yy)))
   pen(x-extent,yy,x+extent,yy,fade(AMBER,.04+i*.003),maxf(1.0,r*.057))
  for i in 89:
   var a=noise(i+345)*TAU
   var pr=pow(noise(i+325),.38)*r*.97
   var pos=v(x,y)+Vector2.from_angle(a)*pr
   coin(pos.x,pos.y,r*(.001+.011*noise(i)),fade(ASH,.05+noise(i+9)*.10))
  ring(x,y,r+2,IVORY,1.7)
  ring(x,y,r+15,fade(BRASS,.45),1.2)
  ring(x,y,r+45,fade(BRASS,.22),1)
  for i in 96:
   var d=Vector2.from_angle(i*TAU/96.0+t*.003)
   var len0=8 if i%8==0 else 2
   draw_line(v(x,y)+d*(r+16),v(x,y)+d*(r+16+len0),fade(BRASS,.68),1.2,true)
  for i in 8:
   var a=TAU*i/8+t*.003
   var pos=v(x,y)+Vector2.from_angle(a)*(r+45)
   mark(pos.x,pos.y,5,BRASS)

func wave(x,y,r,scale_y,c,bright):
 var base=PackedVector2Array([v(x-r,y)])
 for i in 27:
  var a=PI*i/26.0
  base.append(v(x-r*cos(a),y-scale_y*r*sin(a)))
 base.append(v(x+r,y+1))
 base.append(v(x-r,y+1))
 draw_colored_polygon(base,c)
 for i in [1.,.81,.62,.43,.24]:
  var stroke=PackedVector2Array()
  for j in 23:
   var a=PI*j/22.0
   stroke.append(v(x-i*r*cos(a),y-scale_y*i*r*sin(a)))
  draw_polyline(stroke,bright,1.0 if i!=1 else 1.65,true)

func billows(x,y,w,n,sz,t,ink,edge):
 for j in n:
  var a=sz*(1+.09*j)
  var off=fmod(t*3.5,2*a)+(j%2)*a
  for i in range(-2,ceili(w/(a*2))+1):
   var m=x+2*a*i+off
   wave(m,y+sz*.46*j+sz*.075*sin(i*1.42+j+t*.22),a+1,.68,ink.lerp(DUSK,float(j)/n),fade(edge,.62-.37*j/n))
  box(x-2*sz,y+sz*.46*j,w+4*sz,sz*.85,ink.lerp(DUSK,float(j)/n))

func clouds(t,dark):
 for i in 19:
  var y=68+noise(i+64)*444
  var x=fposmod(noise(i+200)*1730+(6+9*noise(i))*t,1780)-410
  var w=80+noise(i+38)*293
  var h=2+noise(i)*7
  var col=fade(dark,.09+noise(i+140)*.21)
  poly([x,y,x+w*.31,y-h*.6,x+w*.38,y-h*.7,x+w*.59,y-h*1.4,x+w*.68,y-h*.7,x+w,y,x+w*.3,y+h*.46],col)
  pen(x+w*.2,y+h,x+w*.75,y+h,col,1.25)
func jetty(x,y,k,t):
 draw_set_transform(v(x,y),0,Vector2.ONE*k)
 poly([-108,30,-77,0,-46,-6,-33,-23,9,-28,36,-19,71,14,85,29],DUSK)
 poly([-71,2,-29,-18,9,-24,41,-9,-8,-12],SLATE)
 poly([-14,-20,-7,-105,8,-105,17,-20],BONE)
 poly([2,-22,3,-105,8,-105,17,-20],SLATE)
 poly([-10,-73,11,-81,13,-62,-13,-53],SCARLET)
 box(-13,-112,26,7,DEEP);box(-7,-129,15,17,BRASS)
 for j in [-9,0,8]:pen(j,-129,j,-112,DEEP,2)
 poly([-15,-129,1,-145,15,-129],SCARLET)
 pen(1,-144,1,-151,BRASS,1.4)
 halo(0,-120,37,AMBER,.9);coin(0,-120,4,PEARL)
 for i in 3:box(-3,-92+i*22,3,7,DEEP)
 draw_set_transform(Vector2.ZERO)
func birds(x,y,s,c,t):
 for i in 7:
  var xx=x+noise(i+71)*190*s
  var yy=y+noise(i+83)*90*s+sin(t*.6+i)*5
  var a=(6+8*noise(i))*s
  var h=a*(.28+.25*sin(t*1.7+i*.8))
  poly([xx-a,yy-h,xx-a*.5,yy-h*.72,xx,yy,xx+a*.5,yy-h*1.45,xx+a,yy-h*1.4,xx,yy+a*.25],c)
func wind(t):
 for i in 108:
  var px=noise(i+120)*1280
  var py=noise(i+470)*680
  var b=.45+.45*sin(i*23.44+t*.9)
  if i%13==0:star(px,py,1.8+noise(i)*2,fade(BRASS,b))
  else:coin(px,py,.5+noise(i)*.7,fade(IVORY,b))
 for i in 43:
  var px=fposmod(noise(i+124)*1320+t*(17+16*noise(i)),1320)-20
  var py=fposmod(noise(i+147)*856-t*(14+5*noise(i+3))+sin(t+i)*9,856)-26
  mark(px,py,1.3+noise(i+70)*3,fade(AMBER,.24+.5*noise(i+39)))

func ship(pos,k,roll,t,slow=false):
 draw_set_transform(pos,roll,Vector2.ONE*k)
 halo(0,14,33,PLASMA,.52)
 for s in [-1,1]:
  var r=22+2*sin(4*t)
  poly([0,-16,s*13,0,s*r,16,s*4,10],IVORY)
  poly([s*6,-3,s*16,6,s*r,16,s*7,9],PLASMA)
  poly([s*6,7,s*16,11,s*17,18,s*4,12],REEF)
  pen(s*5,-6,s*22,16,PEARL,1.1)
  pen(s*7,13,s*9,19+sin(t*13)*3,PLASMA,1.2)
 poly([0,-26,8,5,0,19,-8,5],PEARL)
 poly([0,-24,2,7,0,19,-6,6],Color("7bb5b7"))
 poly([0,-13,5,2,0,14,-5,2],DEEP)
 pen(0,-26,0,-13,BRASS,1.6)
 coin(0,0,6,DUSK);coin(0,0,4,PEARL)
 if slow:
  ring(0,0,7,PLASMA,1.3)
  ring(0,0,23,fade(LENS,.6),1)
  for i in 4:
   var d=Vector2.from_angle(TAU*i/4)
   draw_line(d*7,d*11,IVORY,1.4,true)
 draw_set_transform(Vector2.ZERO)

func skiff(pos,t,k,typ,flash=0):
 draw_set_transform(pos,sin(t*2+pos.x*.01)*.105,Vector2.ONE*k)
 var col=PEARL if flash>0 else SCARLET
 for s in [-1,1]:
  poly([s*3,-7,s*20,-16,s*16,3,s*4,12],ASH)
  poly([s*3,-7,s*20,-16,s*12,-2,s*4,5],col)
  pen(s*3,-7,s*20,-16,BRASS,1.4)
  if typ>0:
   poly([s*13,0,s*24,-8,s*23,7,s*7,12],SCARLET)
   pen(s*22,7,s*13,18,BRASS)
  if typ==2:
   pen(s*22,-12,s*27,-22,BRASS,1.6)
   coin(s*27,-22,2,BRASS)
   draw_arc(Vector2.ZERO,24,0,PI,23,BRASS,1.2,true)
 poly([0,18,9,0,0,-17,-9,0],BRASS)
 poly([0,12,6,0,0,-12,-6,0],DUSK)
 coin(0,1,3.3,PEARL if flash>0 else SCARLET)
 draw_set_transform(Vector2.ZERO)

func manta(pos,t,k,angle,phase,flash=0):
 draw_set_transform(pos,angle,Vector2.ONE*k)
 var beat=9.0*sin(t*1.83)
 var metal=[Color("224761"),Color("4e3444"),Color("813f34")][phase]
 var trim=PEARL if flash>0 else BRASS
 # Three flowing signal cords and articulated blade fins
 for s in [-1,1]:
  for m in 2:
   var points=PackedVector2Array()
   for j in 47:
    var u=j/46.0
    var z=-8-121*u-16*m*u
    var off=s*(11+m*11+u*15+(.8+u)*10*sin(u*6.5+t*1.22+m*3))
    points.append(v(off,z))
   draw_polyline(points,fade(ASH,.95) if m==0 else fade(BRASS,.9),2.4 if m==0 else .83,true)
   var end=points[-1];mark(end.x,end.y,3.9,BRASS)
  var wing=PackedVector2Array()
  var tip=beat-53
  for j in 41:
   var u=j/40.0
   wing.append(v(s*(6+138*u),-24-13*sin(PI*u)+tip*pow(u,2.2)+22*u))
  for j in range(40,-1,-1):
   var u=j/40.0
   wing.append(v(s*(6+138*u),35-39*u+tip*pow(u,2.2)+2*u))
  draw_colored_polygon(wing,DUSK)
  draw_polyline(wing,trim,1,true)
  for r in 8:
   var u=r/8.0
   var w=(r+1)/8.0
   var x0=6+138*u
   var x1=6+138*w
   var top=-24-13*sin(PI*u)+tip*pow(u,2.2)+22*u
   var top1=-24-13*sin(PI*w)+tip*pow(w,2.2)+22*w
   var bot=35-37*u+tip*pow(u,2.2)
   var bot1=35-37*w+tip*pow(w,2.2)
   var tone=metal.lerp(DUSK,.32*u+.25*(r%2))
   poly([s*x0,top+1,s*x1,top1+1,s*x0,bot-2],tone)
   poly([s*x1,top1+1,s*x1,bot1-1,s*x0,bot-2],tone.darkened(.26))
   if r<7:
    pen(s*x0,bot-3,s*x1,bot1-3,SCARLET,2.1)
    pen(s*x0,bot-7,s*x1,bot1-7,trim,.74)
    mark(s*x0,(bot+top)*.5,1.6 if r<5 else 1.05,trim)
   if r<6:pen(s*x0,top,s*x1,bot1,fade(FOAM,.64),.78)
  poly([s*9,26,s*30,20,s*40,48,s*26,37],DUSK)
  chain([s*14,29,s*30,21,s*40,48,s*22,38],trim,.87)
  poly([s*12,8,s*47,14,s*26,23,s*11,21],BRASS)
  poly([s*16,10,s*39,15,s*25,19],DEEP)
  coin(s*25,15,2.4,SCARLET)
  pen(s*27,33,s*24,56,SCARLET,1.7)
  mark(s*24,56,2.5,BRASS)
 poly([0,-61,23,-9,12,32,0,44,-12,32,-23,-9],DUSK)
 chain([0,-61,23,-9,12,32,0,44,-12,32,-23,-9,0,-61],trim,1.05)
 poly([0,-58,6,-14,0,1,-6,-14],SCARLET)
 halo(0,2,31,SCARLET,.95)
 for r in [20.0,16.0,13.0]:
  ring(0,2,r,trim,.82)
 coin(0,2,11,SCARLET);coin(0,2,6,IVORY)
 for j in 9:
  var d=Vector2.from_angle(t*.3+j*TAU/9)
  draw_line(v(0,2)+d*13,v(0,2)+d*16,BRASS,.8,true)
 mark(0,2,6,AMBER)
 draw_set_transform(Vector2.ZERO)

func crest(x,y,s):
 draw_set_transform(v(x,y),0,Vector2.ONE*s)
 ring(0,0,18,BRASS,1.3)
 ring(0,0,22,fade(BRASS,.6),.7)
 for d in [-1,1]:
  poly([d*2,-2,d*16,-11,d*10,2,d*2,6],BRASS)
  pen(d*5,8,d*13,4,BRASS,1)
 mark(0,0,14,SCARLET)
 mark(0,0,7,IVORY)
 draw_set_transform(Vector2.ZERO)
func sea(t):
 for i in 37:
  var y=484+i*9
  var c=REEF.lerp(DUSK,float(i)/37.0)
  box(0,y,1280,10,c)
  for n in 5:
   var x=noise(i*7+n)*1280+20*sin(t*.64+i+n)
   var scale0=noise(i*9+n)
   pen(x,y,x+25+scale0*65,y,fade(FOAM,.12+.18*scale0),1.1)
  var d=54+sin(12*i)*73+i*2
  var center=885+sin(65*i+.82*t)*84
  pen(center-d,y+6,center+d,y+6,fade(BRASS,.2+.38*noise(i)),1+noise(i)*2)
func backdrop(t):
 box(0,0,1280,800,DUSK)
 for j in 72:box(0,j*7,1280,8,DUSK.lerp(Color("235171"),.89*pow(j/72.0,1.8)))
 wind(t)
 moon(885,284,187,t)
 clouds(t,FOAM)
 birds(549,203,1.06,FOAM,t)
 birds(1017,237,.6,DEEP,t)
 for j in 2:
  var pts=PackedVector2Array([v(0,490)])
  for i in 131:
   var h=13+31*sin(i*.14+2*j)+26*noise(i+26*j)+52*pow(absf(i*.01-.8),2)
   pts.append(v(i*10,468-h*(1-.45*j)))
  pts.append(v(1300,490))
  draw_colored_polygon(pts,Color("28516a") if j==0 else REEF)
 sea(t)
 jetty(1178,466,1.42,t)
 poly([1038,511,1119,466,1160,466,1200,456,1232,455,1280,431,1280,533],DEEP)
 pen(1043,499,1126,469,SLATE,2)
 manta(v(897+sin(t*.33)*12,326+8*sin(t*1.1)),t,1.94,-.126,0)
 for i in 13:
  var x=659+noise(i+34)*615
  var y=586-noise(i+3)*133+sin(t+i)*5
  var r=1.8+noise(i)*2.1
  halo(x,y,r*5,AMBER,.72);mark(x,y,r*1.45,AMBER)
 billows(0,660,1280,6,78,t,DUSK,SLATE)
 billows(0,742,1280,4,104,-t*.77,DEEP,SLATE)
 for i in range(190,-1,-1):box(i*4,0,4,800,fade(DUSK,.97*(1-smoothstep(.16,1.,i/190.0))))
 for s in [-1,1]:
  var wake=PackedVector2Array()
  for i in 49:
   var u=i/48.0
   var x=873+s*(24+u*175)+sin(u*4.2+t)*24*u
   var y=602+210*u+sin(u*3+t)*10
   wake.append(v(x,y))
   if i%4==1:coin(x+s*6,y+2,1.8,PLASMA)
  draw_polyline(wake,fade(PLASMA,.19),13,true)
  draw_polyline(wake,PLASMA,2.3,true)
 ship(v(873,581+5*sin(t*1.5)),2.1,sin(t*.8)*.04,t)
 for j in 6:
  var a=t*.59+j*TAU/6.0
  var x=873+sin(a)*113
  var y=590+cos(a)*32
  halo(x,y,21,AMBER,.72);mark(x,y,6.2,BRASS)
  pen(x,y+7,x,y+13,SCARLET,2)
 border(20,20,1240,760,fade(BRASS,.42),1)
 for x in [20,1260]:
  for y in [20,780]:
   mark(x,y,5.3,BRASS)

func keycap(x,y,w,label,light=false):
 var col=IVORY if light else FOAM
 border(x,y,w,26,fade(col,.65),1)
 mid(label,x+w*.5,y+18,13,col,2)
func crest_button(x,y,w,key,label,selected=false):
 if selected:
  box(x,y,w,57,SCARLET)
  box(x+4,y+4,w-8,49,Color("d94730"))
  pen(x+12,y+5,x+w-12,y+5,fade(IVORY,.38))
 else:
  box(x,y,w,57,fade(DEEP,.88));border(x,y,w,57,SLATE,1)
 keycap(x+17,y+15,64,key,selected)
 txt(label,x+103,y+36,20,IVORY,3)
 txt("›",x+w-36,y+37,26,IVORY if selected else FOAM,1)

func paint_menu(t,have_replay,best,sound):
 backdrop(t)
 crest(104,99,1.15)
 txt("W A K E K E E P E R",150,107,21,BRASS,1)
 pen(80,156,469,156,fade(BRASS,.37))
 txt("回潮灯",75,292,113,IVORY,3)
 box(450,200,42,74,SCARLET)
 mid("海",471,230,23,IVORY,3);mid("路",471,262,23,IVORY,3)
 txt("把灯送过三道潮汐，穿过白翼的封锁。",84,363,21,IVORY)
 txt("沿两秒航迹回潮，收走沿线的弹幕。",84,400,19,FOAM)
 crest_button(84,458,378,"ENTER","起航",true)
 crest_button(84,529,378,"T","练习航线")
 keycap(85,615,45,"H");txt("航行指南",146,635,17,FOAM)
 keycap(280,615,45,"V");txt("上局回放" if have_replay else "示范回放",341,635,17,FOAM)
 pen(79,693,466,693,fade(FOAM,.45))
 txt("最高航分",83,733,16,BONE)
 txt("%08d"%best,182,734,23,IVORY,2)
 box(1080,702,143,48,fade(DUSK,.87));keycap(1090,713,35,"M");txt("音效开" if sound else "音效关",1141,733,16,BONE)
