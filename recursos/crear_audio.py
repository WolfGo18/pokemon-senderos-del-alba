import math, struct, wave
from pathlib import Path
out = Path(__file__).parent / 'audio'
out.mkdir(exist_ok=True)
def render(name, notes, beat):
    frames = bytearray()
    rate = 22050
    for pitch in notes:
        freq = 440 * 2 ** ((pitch-69)/12)
        count = int(rate*beat)
        for j in range(count):
            t=j/rate
            envelope=min(1,t/.015)*max(0,1-j/count)**1.3
            v=(math.sin(2*math.pi*freq*t)+.2*math.sin(4*math.pi*freq*t))*.14*envelope
            frames += struct.pack('<h',int(v*32767))
    with wave.open(str(out/name),'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(rate); f.writeframes(frames)
render('senderos.wav',[60,64,67,72,71,67,64,62,65,69,72,74,72,69,65,62]*4,.3)
render('accion.wav',[72,76,79],.06)
