extends Node
## Offline, short noise and resonant transients. No external samples.
const RATE=22050
const VOICES=12
var mute=false
var players=[]
var sounds={}
var cursor=0
func _ready():
 for i in VOICES:
  var channel=AudioStreamPlayer.new()
  add_child(channel)
  players.append(channel)
 var spec={
  "shot":[.075,1390,405,.11,.096],
  "graze":[.061,1010,2580,.08,.16],
  "warn":[.22,510,530,.05,.23],
  "beam":[.25,196,60,.61,.34],
  "cast":[.48,136,1140,.22,.34],
  "hit":[.35,315,47,.48,.39],
  "sink":[.16,261,88,.42,.23],
  "life":[.27,767,1431,.015,.26],
  "phase":[.6,79,247,.15,.29],
  "stage":[.47,267,564,.12,.27],
  "win":[.87,227,845,.038,.36],
  "lost":[.79,304,65,.087,.32],
  "tap":[.065,587,322,.027,.26]}
 for kind in spec:sounds[kind]=make_sound(spec[kind])

func make_sound(config):
 var duration=config[0]
 var len_samples=int(duration*RATE)
 var stream=AudioStreamWAV.new()
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate=RATE
 var data=PackedByteArray()
 data.resize(2*len_samples)
 var phase=0.0
 var lp=0.0
 var rand=RandomNumberGenerator.new()
 rand.seed=843109
 for i in len_samples:
  var u=float(i)/len_samples
  var frequency=lerpf(config[1],config[2],u)
  phase+=TAU*frequency/RATE
  var env=minf(1,i/40.0)*pow(1-u,2.5)
  lp=lerpf(lp,rand.randf_range(-1,1),.55)
  var y=lerpf(.7*sin(phase)+.22*sin(phase*1.981),lp,config[3])
  data.encode_s16(i*2,int(clampf(y*env*config[4],-1,1)*32767))
 stream.data=data
 return stream
func silence(turn_off):
 mute=turn_off
 if mute:
  for p in players:p.stop()
func play(key):
 if mute or not sounds.has(key):return
 var c=players[cursor]
 cursor=(cursor+1)%VOICES
 c.stream=sounds[key]
 c.play()

func _exit_tree():
 silence(true)
 for channel in players:
  channel.stream=null
 sounds.clear()
