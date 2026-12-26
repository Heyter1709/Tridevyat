# Звуки погоды: дождь, ветер, гром. python tools/gen_sky.py   Синтез, как и в gen_audio2.py.
from gen_audio2 import *
d=33.5; r=np.random.default_rng(77); P=lambda: r.uniform(-.95,.95); W=lambda n: r.uniform(0,d-1,n)
def drops(sd,n):  # тысячи отдельных капель: короткий щелчок со своим тоном
    q=np.random.default_rng(sd); x=np.zeros(int(d*SR)); t=np.arange(int(.012*SR))/SR
    for o,f,g in zip(q.uniform(0,d-.05,n),q.uniform(1800,8200,n),q.pareto(2.4,n)+.25):
        i=int(o*SR); x[i:i+len(t)]+=np.sin(TAU*f*t*(1+t*14))*np.exp(-t*430)*min(g,3.)
    return x
bed=[a*1.5+b*.7+drops(5+i,9000)*.17 for i,(a,b) in enumerate(zip(breeze(d,900,7800,301,.25,5),breeze(d,180,900,311,.4,7)))]
save('amb_rain',loop(wide(d,[(bubble(r.uniform(.1,.3),int(r.integers(2,5)),500,1700,int(o*9)),.18,o,P()) for o in W(70)],bed)),.5,True)
wh=lambda f: res(N(4.),((f,f*.09,1),(f*1.98,f*.2,.35)))*np.sin(np.pi*T(4.)/4.)**2
save('amb_wind',loop(wide(d,[(wh(r.uniform(260,620)),.4,o,P()) for o in r.uniform(0,d-5,13)],[a*2.3+b*1.3 for a,b in zip(breeze(d,70,520,321,.85,4),breeze(d,500,2600,331,.95,3))])),.5,True)
def thunder(i):  # удар, несколько раскатов и долгий гул
    seed(900+i); q=np.random.default_rng(60+i); n=6.; y=np.zeros(int(n*SR)); c=filt(N(.5),300,7000)*env(.5,.001,9)*np.abs(np.interp(T(.5),np.linspace(0,.5,40),q.uniform(.1,1,40)))
    y[:len(c)]+=c*(.9 if i==0 else .35)
    for k in range(int(q.integers(5,8))):
        o=q.uniform(.02,2.6); L=q.uniform(.9,1.9); z=filt(N(L),28,q.uniform(140,420))*env(L,q.uniform(.02,.16),q.uniform(2.2,4.5)); j=int(o*SR); m=min(len(z),len(y)-j); y[j:j+m]+=z[:m]*q.uniform(.9,2.)*np.exp(-o*.45)
    return verb(drive(y/np.abs(y).max(),1.8),3.,.45)
for i in range(3): save('thunder' if i==0 else 'thunder_%d'%i,thunder(i),.9)
import subprocess,imageio_ffmpeg,os
for n in ('amb_rain','amb_wind'):
    p=os.path.join(G.OUT,n); subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-v','error','-y','-i',p+'.wav','-c:a','libvorbis','-q:a','4',p+'.ogg'],check=True); os.remove(p+'.wav')
print('sky')
