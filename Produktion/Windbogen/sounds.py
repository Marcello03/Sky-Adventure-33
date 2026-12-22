"""Short original plucked string, air and wood transients. No samples."""
import math, random, struct, wave
from pathlib import Path
rng=random.Random(73)
rate=44100
for key in ['loose','impact','hit']:
    data=bytearray()
    noise=0
    for i in range(int(rate*.46)):
        t=i/rate
        noise=.76*noise+.24*rng.uniform(-1,1)
        def tone(f,d,slide=0):
            return math.sin(math.tau*(f*t+slide*(1-math.exp(-30*t))))*math.exp(-d*t)
        if key=='loose':
            v=.27*tone(157,12,3)+.14*tone(316,19,5)+.09*tone(622,20,6)+noise*(.83*math.exp(-15*t)+.27*math.exp(-165*(t-.114)**2))
        elif key=='hit':
            v=.42*tone(96,23,1.7)+.19*tone(782,12)+.15*tone(1173,10)+noise*math.exp(-40*t)
        else:
            v=.31*tone(133,35,2.6)+.22*tone(351,26)+noise*math.exp(-24*t)
        data+=struct.pack('<h',int(28000*max(-1,min(1,v))*min(1,i/56)))
    with wave.open(str(Path(__file__).with_name(key+'.wav')),'wb') as w:
        w.setparams((1,2,rate,0,'NONE','not compressed'))
        w.writeframes(data)
