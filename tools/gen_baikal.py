# Звук берега Байкала: прибой по гальке, чайки, ветер в лиственницах, дальний стон льда. python tools/gen_baikal.py   Синтез, как в gen_audio2.py.
from gen_audio2 import *
d=33.5; r=np.random.default_rng(140); P=lambda: r.uniform(-.95,.95); W=lambda n: r.uniform(0,d-1,n)
def surf(sd):
    o=[]
    for c in (0,1): seed(sd+c); t=T(d); w=np.maximum(np.sin(TAU*t/6.7+c*.4),0)**1.8+.5*np.maximum(np.sin(TAU*t/11.17+2+c*.3),0)**2; o.append(filt(N(d),140,2600)*(.1+w)+filt(N(d),3000,9500)*np.roll(w,int(.6*SR))*.55)
    return o
gull=lambda k: verb(mix(*[(sine(.24,1500*k,1050*k)*np.sin(np.pi*T(.24)/.24)**.7*(1+.4*np.sin(TAU*46*T(.24))),1-.12*i,i*.33) for i in range(int(r.integers(2,5)))]),2.2,.8)
moan=lambda f: verb(sine(2.6,f,f*.62)*np.sin(np.pi*T(2.6)/2.6)**2,3.2,1.2)
save('amb_baikal',loop(wide(d,[(gull(r.uniform(.8,1.1)),.09,o,P()) for o in W(6)]+[(moan(r.uniform(70,130)),.16,o,P()) for o in r.uniform(0,d-4,3)],[a*1.4+b*.8 for a,b in zip(surf(91),breeze(d,300,2600,331,.6,6))])),.6,True)
import subprocess,imageio_ffmpeg,os
p=os.path.join(G.OUT,'amb_baikal'); subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-v','error','-y','-i',p+'.wav','-c:a','libvorbis','-q:a','4',p+'.ogg'],check=True); os.remove(p+'.wav'); print('baikal')
