"""Short resonant wood fracture, deterministic mono PCM."""
import math,random,wave,struct,pathlib
rng=random.Random(58)
samples=[0.]*17640
for start,freq,gain in [(0,174,.42),(.014,570,.25),(.039,270,.32),(.065,1060,.2),(.113,424,.17),(.17,705,.08)]:
    for n in range(9000):
        t=n/44100
        samples[int(start*44100)+n]+=gain*(rng.uniform(-1,1)*math.exp(-150*t)+math.sin(math.tau*freq*t)*math.exp(-34*t))
with wave.open(str(pathlib.Path(__file__).resolve().parents[1]/'Spiel/art/timber_snap.wav'),'wb') as f:
    f.setparams((1,2,44100,0,'NONE',''))
    f.writeframes(b''.join(struct.pack('<h',int(27000*math.tanh(s))) for s in samples))
