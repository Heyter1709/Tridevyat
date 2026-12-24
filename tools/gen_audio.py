# Синтез всех звуков и музыки. python tools/gen_audio.py [sfx|имя трека ...]
import numpy as np, os, sys, struct
SR=44100; OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','audio'); os.makedirs(OUT,exist_ok=True)
rng=np.random.default_rng(7); TAU=2*np.pi
def T(d): return np.arange(int(d*SR))/SR
def noise(d): return rng.uniform(-1,1,int(d*SR))
def env(d,a=.003,k=5.,hold=0.): t=T(d); return np.minimum(t/max(a,1e-4),1)*np.exp(-np.maximum(t-a-hold,0)*k)
def filt(x,lo=0,hi=22050,order=2):
    f=np.fft.rfftfreq(len(x),1/SR); X=np.fft.rfft(x); g=np.ones_like(f)
    if lo>0: g*=1/np.sqrt(1+(lo/np.maximum(f,1e-3))**(2*order))
    if hi<22050: g*=1/np.sqrt(1+(f/hi)**(2*order))
    return np.fft.irfft(X*g,len(x))
def res(x,fs):  # резонансы: (частота, ширина, усиление)
    f=np.fft.rfftfreq(len(x),1/SR); g=np.zeros_like(f)
    for c,w,a in fs: g+=a*np.exp(-.5*((f-c)/w)**2)
    return np.fft.irfft(np.fft.rfft(x)*g,len(x))
def sweep(x,h0,h1,n=10,lo=0):  # фильтр, частота среза которого едет
    L=len(x); y=np.zeros(L); c=np.linspace(0,L-1,n); t=np.arange(L)
    for i in range(n):
        w=np.clip(1-np.abs(t-c[i])/(L/(n-1)),0,1); y+=filt(x,lo,h0*(h1/h0)**(i/(n-1)))*w
    return y
def sine(d,f0,f1=None,k=1.):  # скольжение тона
    t=T(d); f1=f0 if f1 is None else f1; f=f1+(f0-f1)*np.exp(-t*k*6/d) if f1!=f0 else np.full_like(t,f0); return np.sin(TAU*np.cumsum(f)/SR)
def saw(d,f,det=0.): t=T(d); return 2*((t*f*(1+det)+rng.random())%1)-1
def mix(*a):
    n=max(int(o*SR)+len(x) for x,g,o in a); y=np.zeros(n)
    for x,g,o in a: i=int(o*SR); y[i:i+len(x)]+=x*g
    return y
def drive(x,g): return np.tanh(x*g)/np.tanh(g)
def ks(f,d,bright=.5,damp=.996,seed=0):  # струна
    N=max(int(SR/f),2); r=np.random.default_rng(int(f*10)+seed); b=r.uniform(-1,1,N); b=filt(np.tile(b,3),0,400+bright*9000,1)[N:2*N]; b-=b.mean(); n=int(d*SR); out=np.empty(n+N); i=0
    while i<n:
        out[i:i+N]=b; b=damp*(.5+.5*bright*.6)*b+damp*(.5-.5*bright*.6)*np.roll(b,1); i+=N
    x=out[:n]; m=np.abs(x).max(); return x/(m+1e-9)*np.minimum(1,(n-np.arange(n))/(SR*.03))
def bell(d,f,parts=((1,1,1),(2.0,.6,1.5),(2.76,.45,2),(5.4,.25,3.2),(8.9,.12,5)),k=2.):
    t=T(d); return sum(a*np.sin(TAU*f*r*t+i)*np.exp(-t*k*q) for i,(r,a,q) in enumerate(parts))
def thump(d,f0,f1,k=6.,n=.2): t=T(d); return sine(d,f0,f1,2.)*env(d,.002,k)+filt(noise(d),0,900)*env(d,.001,40)*n*3
def verb(x,d=.9,w=.25,lo=200,hi=6000):
    h=filt(noise(d)*np.exp(-T(d)*5/d),lo,hi); h/=np.sqrt((h**2).sum())+1e-9; n=len(x)+len(h); N=1<<int(np.ceil(np.log2(n))); y=np.fft.irfft(np.fft.rfft(x,N)*np.fft.rfft(h,N),N)[:n]; y[:len(x)]+=0; o=np.zeros(n); o[:len(x)]=x; return o+y*w
def save(name,x,peak=.85,loop=False):
    x=np.asarray(x); x=x-x.mean(axis=-1,keepdims=True); 
    if not loop:
        n=x.shape[-1]; f=min(int(.012*SR),n//4); x=x.copy(); x[...,-f:]*=np.linspace(1,0,f)
    x=x/(np.abs(x).max()+1e-9)*peak; ch=1 if x.ndim==1 else 2; q=(np.clip(x,-1,1)*32767).astype('<i2'); q=q if ch==1 else q.T.reshape(-1); b=q.tobytes(); n=len(b)//(2*ch)
    smpl=b''
    if loop: s=struct.pack('<9I',0,0,int(1e9/SR),60,0,0,0,1,0)+struct.pack('<6I',0,0,0,n-1,0,0); smpl=b'smpl'+struct.pack('<I',len(s))+s
    fmt=struct.pack('<HHIIHH',1,ch,SR,SR*2*ch,2*ch,16); body=b'WAVEfmt '+struct.pack('<I',16)+fmt+b'data'+struct.pack('<I',len(b))+b+smpl
    open(os.path.join(OUT,name+'.wav'),'wb').write(b'RIFF'+struct.pack('<I',len(body))+body)
# ---------------- ЗВУКИ
def metal(d,f,n=9,k=6,seed=1): r=np.random.default_rng(seed); t=T(d); return sum(np.sin(TAU*f*q*t+r.random()*6)*np.exp(-t*k*(.6+.5*i))/(1+i*.35) for i,q in enumerate(np.sort(1+r.random(n)*7)))
def gun(body=70,crack=1.,d=.7,hi=7000,tail=.35,k=9): return verb(drive(mix((thump(d,body*2.6,body,k),1.3,0),(filt(noise(d),300,hi)*env(d,.0008,26),1.1*crack,0),(sweep(noise(d),4200,300)*env(d,.002,8),.7,0)),2.2),.9,tail)
def whoosh(d,f0,f1,k=1.,lo=150): x=sweep(noise(d),f0,f1,12,lo); t=T(d)/d; return x*np.sin(np.pi*t**k)**1.5
def arp(fs,step,inst,d=1.2): return mix(*[(inst(f,d),1.,i*step) for i,f in enumerate(fs)])
pl=lambda f,d: ks(f,d,.6,.997)
def growl(d,f,seed=0,rough=30,vow=((420,120,1),(900,200,.6),(2300,400,.2))):
    t=T(d); r=np.random.default_rng(seed); w=np.interp(t,np.linspace(0,d,12),r.uniform(.85,1.18,12)); ph=np.cumsum(f*w*(1-.25*t/d))/SR; x=(2*(ph%1)-1)*(1+.7*np.sin(TAU*rough*t))+filt(noise(d),200,3000)*.35; return res(x,vow)*np.sin(np.pi*np.minimum(t/d*1.05,1)**.6)
def bubble(d,n,lo=300,hi=1300,seed=0):
    r=np.random.default_rng(seed); return mix(*[(sine(.09,q,q*1.9,.8)*env(.09,.004,28),r.uniform(.4,1),r.uniform(0,max(d-.1,.01))) for q in r.uniform(lo,hi,n)])
def crackle(d,n,seed=0,hi=9000): r=np.random.default_rng(seed); x=np.zeros(int(d*SR)); i=r.integers(0,len(x)-200,n); x[i]=r.uniform(-1,1,n)*r.uniform(.2,1,n); return filt(x,500,hi)*6
def zap(d,seed=0): t=T(d); r=np.random.default_rng(seed); g=np.repeat(r.random(int(d*90)+1)>.35,SR//90+1)[:len(t)]; return filt(saw(d,95)*.6+noise(d)*.9,700,9000)*g*np.exp(-t*7/d)
def stepf(lo,hi,k,g=1.): return mix((filt(noise(.16),lo,hi)*env(.16,.003,k),1.,0),(thump(.12,110,60,30,.0),.55*g,0),(filt(noise(.1),lo*2,hi)*env(.1,.004,45),.4,.045))
def sfx():
    S={}
    S['ui_click']=mix((res(noise(.08),((1900,160,1),(3300,250,.6),(850,90,.7)))*env(.08,.0006,75),1,0),(ks(587,.18,.4,.97),.25,0)); S['ui_hover']=res(noise(.05),((2500,220,1),(1200,120,.5)))*env(.05,.0008,95); S['ui_open']=mix((whoosh(.22,900,3500),.5,0),(arp([293.7,440,587],.035,pl,.7),.5,.02))
    # оружие
    S['w_shotgun']=gun(58,1.2,.8,6500,.4,7); S['w_revolver']=gun(95,1.3,.55,9000,.32,11); S['w_sniper']=verb(mix((gun(75,1.5,.8,11000,.3,8),1,0),(bell(.9,1750,k=6),.16,.01),(whoosh(.5,7000,900),.3,.02)),1.4,.35); S['w_mortar']=mix((thump(.4,190,62,10,.5),1,0),(filt(noise(.3),200,1800)*env(.3,.004,14),.6,0),(sine(.3,420,150)*env(.3,.004,12),.35,0))
    S['w_crossbow']=mix((ks(155,.22,.8,.95),.8,0),(res(noise(.09),((1300,200,1),(2600,300,.8),(500,90,1)))*env(.09,.0005,55),1.2,0),(whoosh(.14,5000,1800),.35,.01)); S['w_feather']=mix((whoosh(.3,1800,600),.8,0),(sine(.22,900,330)*env(.22,.002,16),.5,0),(crackle(.3,40,2),.5,0),(bell(.4,1320,k=9),.15,0)); S['w_gusli']=mix((arp([440,659,880],.012,lambda f,d:ks(f,d,.9,.985),.35),.8,0),(zap(.16,3),.5,0)); S['w_flame']=filt(noise(.3),180,1700)*env(.3,.05,9)+crackle(.3,30,5)*.4; S['w_sword']=mix((whoosh(.28,1500,5200,.8,500),1,0),(metal(.35,1900,6,14,4),.08,.05)); S['w_disc']=mix((metal(.5,900,8,9,8),.35,0),(whoosh(.35,3500,1300),.7,0),(sine(.4,240,520)*env(.4,.02,8),.4,0))
    S['disc_hit']=mix((metal(.4,1300,8,14,9),.6,0),(filt(noise(.1),900,8000)*env(.1,.0005,45),.8,0)); S['swap']=mix((filt(noise(.12),500,3500)*env(.12,.02,30),.6,0),(res(noise(.08),((1100,150,1),(2600,200,.6)))*env(.08,.0006,60),1,.08)); S['reload1']=mix((res(noise(.09),((1500,160,1),(3100,250,.8)))*env(.09,.0005,60),1,0),(metal(.15,2100,5,35,2),.15,.0)); S['reload2']=mix((filt(noise(.13),700,4500)*env(.13,.03,32),.5,0),(res(noise(.09),((900,120,1),(2100,200,.8)))*env(.09,.0005,50),1,.1)); S['reload3']=mix((res(noise(.08),((1900,200,1),(4200,300,.7)))*env(.08,.0004,60),1,0),(res(noise(.12),((700,90,1),(1500,150,.9)))*env(.12,.0005,38),1.2,.07),(metal(.25,1700,6,22,6),.18,.07)); S['last']=mix((bell(.35,1560,k=11),.6,0),(res(noise(.06),((2600,200,1),))*env(.06,.0005,70),.6,0))
    # попадания
    S['hit']=mix((res(noise(.09),((1700,350,1),(700,150,.9)))*env(.09,.0005,48),1,0),(thump(.09,210,120,38,0),.7,0)); S['crit']=mix((res(noise(.1),((2400,400,1),(900,200,.8)))*env(.1,.0005,42),1,0),(bell(.4,1174,k=11),.35,0),(thump(.12,240,90,26,0),.7,0)); S['kill']=mix((thump(.22,170,55,14,.4),1,0),(arp([587,880],.05,lambda f,d:bell(d,f,k=11),.35),.32,.01)); S['slash_hit']=mix((sweep(noise(.2),7000,900)*env(.2,.001,20),1,0),(thump(.15,160,70,22,.2),.9,0)); S['clang']=verb(mix((metal(.8,780,9,7,11),.8,0),(filt(noise(.06),1500,9000)*env(.06,.0004,60),.8,0)),.7,.15); S['reflect']=mix((metal(.6,1250,8,8,12),.7,0),(sine(.3,700,1700)*env(.3,.003,12),.4,0)); S['tick']=res(noise(.07),((1500,220,1),(620,90,1)))*env(.07,.0004,58)
    S['hurt']=mix((thump(.3,150,50,11,.8),1,0),(growl(.25,150,3,0),.5,.0),(filt(noise(.12),600,4000)*env(.12,.001,30),.5,0)); S['shield_break']=mix((metal(.7,1500,10,8,14),.5,0),(crackle(.4,90,6,12000),.8,.01),(thump(.3,220,70,10,.4),.7,0)); S['down']=verb(mix((sine(1.2,330,70,.5)*env(1.2,.01,2.6),.7,0),(thump(.8,120,38,5,.5),1,0),(growl(.7,120,8,0),.35,0)),1.2,.4); S['revive']=verb(arp([293.7,440,587.3,880],.09,lambda f,d:mix((ks(f,d,.6,.997),1,0),(bell(d,f*2,k=4),.15,0)),1.3),1.2,.35); S['phoenix']=verb(mix((whoosh(1.1,500,5000,1.6),.9,0),(arp([440,587,740,880,1174],.07,lambda f,d:bell(d,f,k=3.5),1.3),.35,.2),(thump(.9,130,45,5,.5),.9,.35)),1.6,.4)
    # чур
    S['jump']=mix((whoosh(.2,700,2200),.7,0),(thump(.1,130,200,30,0),.5,0)); S['land']=mix((thump(.18,125,52,18,.5),1,0),(filt(noise(.12),200,2200)*env(.12,.002,30),.6,0)); S['dash']=mix((whoosh(.34,900,6000,.7),1,0),(sine(.25,240,520)*env(.25,.02,14),.2,0)); S['step']=stepf(250,2400,38); S['step_water']=mix((filt(noise(.22),500,5200)*env(.22,.02,20),.8,0),(bubble(.16,5,500,1500,3),.4,0)); S['step_snow']=mix((filt(noise(.17),1300,7000)*env(.17,.03,24)*(1+.8*np.sin(TAU*58*T(.17))),1,0),(thump(.1,95,60,30,0),.35,0)); S['splash']=mix((filt(noise(.6),350,5500)*env(.6,.008,8),1,0),(bubble(.5,16,300,1200,5),.6,.05),(thump(.2,120,60,14,.3),.6,0)); S['lava']=mix((filt(noise(.8),250,2600)*env(.8,.01,5),.8,0),(bubble(.7,9,120,320,8),.8,0),(crackle(.8,60,4),.7,0)); S['mount']=mix((whoosh(.7,350,2300,1.4),1,0),(sine(.6,110,260)*env(.6,.1,5),.5,0),(res(noise(.09),((600,80,1),(1300,150,.7)))*env(.09,.001,45),.9,.05)); S['potion']=mix((bubble(.5,14,320,900,9),1,0),(arp([440,554,659],.07,lambda f,d:bell(d,f,k=6),.6),.25,.25)); S['heal']=verb(arp([523,659,784,1046],.06,lambda f,d:bell(d,f,k=4),.9),.9,.3); S['deny']=mix((sine(.13,170,150)*env(.13,.004,14),1,0),(sine(.16,140,120)*env(.16,.004,14),1,.12),(res(noise(.05),((500,90,1),))*env(.05,.001,50),.7,0))
    # враги
    S['spawn']=mix((whoosh(.7,250,1900,1.5),.8,0),(growl(.5,75,5,24),.5,.12)); S['die']=mix((growl(.45,150,11,38),.8,0),(whoosh(.45,1900,350,.6),.6,.04),(thump(.2,140,60,14,.3),.5,.08)); 
    for n,f,sd,d,rg in (('upyr',105,21,.55,26),('zlyden',330,22,.28,44),('strelec',160,23,.4,60),('anchutka',420,24,.3,50),('kikimora',260,25,.6,18),('volkolak',120,26,.6,32),('penek',58,27,.9,14),('rudokop',66,28,.8,16),('zharnik',210,29,.4,52),('mara',340,30,.8,9)): S['die_'+n]=mix((growl(d,f,sd,rg),1,0),((crackle(.5,70,sd,5000) if n in('strelec','rudokop','penek','mara') else whoosh(.4,1600,300,.6)),.55,.05))
    S['growl']=growl(.55,92,31,30); S['wind']=whoosh(.4,500,1500,1.8); S['swing']=whoosh(.26,2400,700,.8); S['slam']=verb(mix((thump(.7,150,36,6,.9),1.2,0),(filt(noise(.5),100,1500)*env(.5,.003,9),.8,0),(crackle(.4,50,33,3000),.4,.03)),.8,.25); S['bow']=mix((ks(190,.2,.7,.94),.8,0),(whoosh(.18,4200,1500),.6,.0)); S['cast_foe']=mix((sine(.5,620,190)*env(.5,.02,6)*(1+.5*np.sin(TAU*23*T(.5))),.6,0),(whoosh(.45,700,2600),.6,0)); S['splat']=mix((filt(noise(.3),250,2600)*env(.3,.002,17),1,0),(bubble(.28,10,180,600,12),.9,.01)); S['ice_foe']=mix((bell(.5,2100,k=8),.4,0),(whoosh(.4,3000,7000),.7,0)); S['blink']=mix((sine(.25,1400,300)*env(.25,.002,13),.6,0),(whoosh(.25,5000,900),.7,0)); S['heart']=mix((thump(.3,85,42,13,.1),1,0),(thump(.3,75,38,13,.1),.8,.17)); S['zap']=zap(.35,7); S['root']=mix((crackle(.7,120,14,3500),.9,0),(growl(.7,48,15,11),.7,0),(thump(.3,110,50,10,.3),.6,0)); S['freeze']=mix((crackle(.45,130,16,14000),.7,0),(bell(.7,1870,k=5),.35,0),(whoosh(.35,2500,8000),.4,0)); S['shatter']=mix((crackle(.55,260,17,14000),1,0),(metal(.6,2300,10,9,18),.4,0),(thump(.2,190,80,16,.3),.5,0)); S['steam']=filt(noise(.7),1700,11000)*env(.7,.02,5.5); S['plague']=mix((bubble(.6,24,160,520,19),1,0),(zap(.4,20),.3,0)); S['boom']=verb(drive(mix((thump(1.1,130,30,4.2,1.),1.4,0),(sweep(noise(1.1),3800,180)*env(1.1,.002,5),1.1,0),(crackle(.8,60,21,4000),.3,.06)),1.8),1.3,.35); S['fuse']=filt(noise(.9),2500,10000)*(.5+.5*T(.9)/.9)*(1+.5*np.sin(TAU*31*T(.9)))+crackle(.9,120,22)*.7
    # заговоры и умения
    crow=mix(*[(res(saw(d,f)*(1+.25*np.sin(TAU*31*T(d))),((900,250,1),(1700,350,.8),(3000,500,.3)))*np.sin(np.pi*T(d)/d)**.5,1,o) for f,d,o in ((520,.13,0),(610,.12,.14),(780,.42,.27))]); S['rooster']=mix((crow,.9,0),(whoosh(.6,700,3800),.5,.1)); S['spell_rooster']=mix((whoosh(.6,500,4200,1.2),1,0),(crow,.5,.02),(crackle(.6,80,23),.4,.05)); S['spell_storm']=verb(mix((zap(.6,24),.9,0),(thump(1.0,110,32,4,.9),1.1,.05),(sweep(noise(.9),6000,250)*env(.9,.002,6),.8,.03)),1.4,.4); S['spell_frost']=mix((S['freeze'],.9,0),(whoosh(.8,1500,6000),.7,0),(arp([1046,1318,1568,2093],.05,lambda f,d:bell(d,f,k=5),.8),.2,.03)); S['spell_whirl']=mix((whoosh(1.2,300,2200,1.),1,0),(whoosh(.8,900,3000,1.),.6,.25)); S['whirl']=whoosh(.9,400,1400,1.); S['spell_chur']=verb(mix((thump(.8,95,60,5,.3),1,0),(arp([146.8,220,293.7,440],.0,lambda f,d:bell(d,f,k=2.5),1.6),.45,.02),(ks(73.4,1.4,.4,.998),.5,0)),1.3,.4); S['spell_bees']=res(sum(saw(1.1,f)*(1+.4*np.sin(TAU*q*T(1.1))) for f,q in ((190,7),(213,9),(241,6),(168,11))),((420,200,1),(1300,500,.6)))*np.sin(np.pi*T(1.1)/1.1)**.6; S['spell_bog']=mix((bubble(1.0,30,90,380,25),1,0),(growl(.9,52,26,9),.6,0)); S['spell_sickle']=mix((whoosh(.6,1600,6500,.9,600),1,0),(bell(.9,1568,k=4),.35,0),(metal(.6,2400,7,8,27),.15,.02))
    S['anvil']=verb(mix((metal(1.3,620,10,3.6,29),.9,0),(thump(.5,150,48,8,.6),1.1,0),(filt(noise(.08),1200,9000)*env(.08,.0004,50),.7,0)),1.2,.3); t=T(.7); S['falcon']=res(saw(.7,1)*0+np.sin(TAU*np.cumsum(2600-900*t/.7+220*np.sin(TAU*28*t))/SR),((2200,700,1),))*np.sin(np.pi*t/.7)**.6; S['falcon']=verb(S['falcon'],.9,.3); S['bells']=verb(mix(*[(bell(.5,f,k=7),.6,o) for f,o in ((1760,0),(2093,.06),(1568,.13),(2349,.19),(1975,.27))]),.7,.2); S['combo']=mix((arp([587,880,1174],.045,lambda f,d:bell(d,f,k=8),.5),.7,0),(whoosh(.3,1500,6000),.3,0)); S['wisp']=mix((sine(.3,900,1900)*env(.3,.03,10),.5,0),(bell(.4,2637,k=9),.25,.04))
    # находки
    S['coin']=mix((bell(.35,2093,k=12),.6,0),(bell(.4,3136,k=11),.5,.055),(res(noise(.04),((4200,400,1),))*env(.04,.0005,80),.4,0)); S['buy']=mix((S['coin'],1,0),(S['coin'],.8,.09),(ks(392,.6,.6,.99),.3,.05)); S['urn']=mix((crackle(.35,110,34,7000),1,0),(res(noise(.2),((800,120,1),(1700,220,.8),(2900,300,.5)))*env(.2,.0006,22),1.1,0)); S['creak']=res(saw(.8,1)*0+(rng.random(int(.8*SR))<np.interp(T(.8),[0,.3,.8],[.002,.006,.0012]))*1.,((620,70,1),(1240,120,.7),(2300,220,.4)))*40; S['chest']=verb(mix((S['creak']/np.abs(S['creak']).max(),.7,0),(res(noise(.12),((420,60,1),(950,120,.7)))*env(.12,.0006,32),1.,.02),(arp([392,494,587,784],.075,lambda f,d:ks(f,d,.7,.996),1.2),.7,.3)),1.,.25); S['curse']=verb(mix((growl(1.1,62,35,13),.9,0),(sine(1.2,233,220)*env(1.2,.1,2.4),.35,0),(sine(1.2,311,293)*env(1.2,.1,2.4),.35,0)),1.4,.5); S['feather_get']=verb(arp([659,784,988,1318],.055,lambda f,d:bell(d,f,k=4),1.),1.,.35)
    for i,ch in enumerate(([392,523],[392,523,659],[392,523,659,880],[293.7,440,587,740,880,1174])): S['item%d'%i]=verb(mix((arp(ch,.075,lambda f,d:mix((ks(f,d,.7,.997),1,0),(bell(d,f*2,k=4),.12+.05*i,0)),1.1+.3*i),1,0),*(((whoosh(.9,800,6000,1.5),.35,0),) if i>1 else ()),*(((thump(.9,110,55,4,.2),.6,.0),) if i>2 else ())),1.1,.3)
    S['boon']=verb(mix((arp([293.7,369.9,440,587.3,739.9],.06,lambda f,d:ks(f,d,.7,.998),1.6),1,0),(whoosh(.7,900,4200),.25,0)),1.3,.35); S['level']=verb(mix((arp([440,587,740,880],.085,lambda f,d:mix((ks(f,d,.8,.997),1,0),(bell(d,f,k=3),.3,0)),1.3),1,0),(whoosh(.6,700,5000,1.4),.3,0)),1.2,.35); S['bigbell']=verb(bell(3.,196,((.5,.7,.5),(1,1,.8),(1.19,.6,1),(1.5,.5,1.2),(2,.7,1.4),(2.7,.35,2),(3.9,.2,3)),k=1.1),2.,.3); S['ping']=mix((bell(.5,1318,k=7),.7,0),(bell(.5,1760,k=7),.6,.08))
    S['objective']=verb(mix((arp([293.7,440,587.3],.12,lambda f,d:mix((ks(f,d,.7,.998),1,0),(bell(d,f*2,k=3),.2,0)),2.),1,0),(thump(1.,90,45,4,.3),.8,0)),1.6,.35); S['portal']=verb(mix((whoosh(1.6,250,3500,1.3),1,0),(sine(1.5,110,220,.4)*env(1.5,.4,1.8),.5,0),(arp([587,880,1174,1760],.1,lambda f,d:bell(d,f,k=2.5),1.2),.2,.3)),1.6,.4); S['win']=verb(mix((arp([293.7,369.9,440,587.3,739.9,880],.13,lambda f,d:mix((ks(f,d,.8,.998),1,0),(bell(d,f,k=2),.3,0)),2.4),1,0),(thump(1.4,85,42,3,.3),1,0),(thump(1.4,85,42,3,.3),.8,.52)),2.,.4); S['lose']=verb(mix((arp([440,415.3,349.2,293.7],.28,lambda f,d:ks(f,d,.4,.998),2.2),1,0),(bell(3,146.8,k=1),.35,1.1)),2.,.45)
    # вожаки
    S['roar']=verb(drive(mix((growl(1.5,64,40,27,((380,150,1),(800,250,.8),(1900,500,.35))),1.6,0),(growl(1.4,97,41,33),.8,.04),(filt(noise(1.4),150,2600)*np.sin(np.pi*T(1.4)/1.4)**.7,.5,0)),2.),1.6,.35); S['boss']=verb(mix((thump(1.6,95,30,2.6,.6),1.3,0),(growl(1.4,55,42,17),.7,.1),(bell(2.4,110,((1,1,1),(1.19,.8,1.2),(1.41,.6,1.3),(2,.5,1.6)),k=1.2),.55,0)),2.2,.45); S['dig']=mix((filt(noise(1.),70,900)*(1+.7*np.sin(TAU*17*T(1.)))*env(1.,.1,3),1.2,0),(crackle(.9,110,43,2600),.6,0)); S['rumble']=filt(noise(1.6),30,240)*np.sin(np.pi*T(1.6)/1.6)**.7+crackle(1.6,50,44,1500)*.2; S['inhale']=whoosh(1.1,350,3200,2.2); S['breath']=mix((filt(noise(1.1),120,1900)*env(1.1,.08,3.2),1.2,0),(crackle(1.1,140,45),.5,0),(growl(1.,58,46,21),.4,0))
    for n,x in S.items(): save(n,x,{'ui_hover':.35,'ui_click':.55,'step':.5,'step_snow':.5,'step_water':.5,'hit':.6,'w_flame':.55}.get(n,.85))
    print('sfx',len(S))
# ---------------- МУЗЫКА
def hz(m): return 440*2**((m-69)/12)
CH={}
def cache(k,f):
    if k not in CH: CH[k]=f()
    return CH[k]
def i_gus(m,d): return cache(('g',m,round(d,2)),lambda:(ks(hz(m),d+1.6,.62,.9975)+.6*ks(hz(m)*1.0025,d+1.6,.45,.997,5))*.6)
def i_bal(m,d):
    def f():
        st=.075; n=max(int(d/st),1); return mix(*[(ks(hz(m),.28,.8,.992,i%3),.55+.25*((i+1)%2)+.2*np.sin(np.pi*i/n),i*st+.004*(i%2)) for i in range(n)])*.55
    return cache(('b',m,round(d,2)),f)
def i_bass(m,d): return cache(('s',m,round(d,2)),lambda:mix((ks(hz(m),d+.5,.25,.996),.9,0),(np.sin(TAU*hz(m)*T(d+.3))*env(d+.3,.008,3.2/max(d,.3)),.8,0)))
def i_drone(m,d):
    def f():
        t=T(d+1.2); x=sum(saw(d+1.2,hz(m),q)*a for q,a in ((0,1),(.004,.8),(-.0035,.8),(.5,.35))); x=filt(x,60,650+4*m); return x*np.minimum(t/.8,1)*np.minimum((d+1.2-t)/1.2,1)*(1+.12*np.sin(TAU*.3*t))*.28
    return cache(('d',m,round(d,2)),f)
def i_choir(m,d,v='a'):
    def f():
        t=T(d+1.); f0=hz(m); x=0
        for q,p in ((1,.1),(1.004,1.3),(.9955,2.2),(1.002,4.)): x=x+(2*((np.cumsum(f0*q*(1+.006*np.sin(TAU*(4.6+p*.2)*t+p)))/SR+p)%1)-1)
        fm={'a':((650,110,1),(1080,140,.7),(2500,250,.25)),'o':((420,90,1),(780,110,.6),(2500,250,.1)),'u':((330,80,1),(650,100,.35))}[v]; x=res(x,fm)+filt(noise(d+1.),2000,6000)*.004; return x*np.minimum(t/.35,1)*np.minimum((d+1.-t)/1.,1)*.5
    return cache(('c',m,round(d,2),v),f)
def i_flute(m,d):
    def f():
        t=T(d+.15); f0=hz(m)*(1+.005*np.sin(TAU*5.2*t)*np.minimum(t/.4,1)); ph=TAU*np.cumsum(f0)/SR; x=np.sin(ph)+.28*np.sin(2*ph)+.12*np.sin(3*ph)+res(noise(d+.15),((hz(m)*2,200,1),(3200,900,.25)))*.35; return x*np.minimum(t/.05,1)*np.minimum((d+.15-t)/.15,1)*.34
    return cache(('f',m,round(d,2)),f)
def i_reed(m,d):
    def f():
        t=T(d+.12); ph=np.cumsum(hz(m)*(1+.006*np.sin(TAU*5.6*t)*np.minimum(t/.3,1)))/SR; x=np.sign(np.sin(TAU*ph))*.6+(2*(ph%1)-1)*.4; return res(x,((900,350,1),(1900,500,.7),(3200,700,.25),(450,200,.7)))*np.minimum(t/.03,1)*np.minimum((d+.12-t)/.12,1)*.4
    return cache(('r',m,round(d,2)),f)
def i_bell(m,d): return cache(('l',m),lambda:bell(2.6,hz(m),k=1.7)*.3)
def i_brass(m,d):
    def f():
        t=T(d+.2); x=sum(saw(d+.2,hz(m),q) for q in (0,.005,-.004)); return sweep(x,2600,500,8)*np.minimum(t/.03,1)*np.minimum((d+.2-t)/.2,1)*.3
    return cache(('h',m,round(d,2)),f)
DR={}
def drums():
    if DR: return DR
    DR.update(T=verb(drive(thump(.9,115,44,5.2,.5),1.5),.8,.2)[:int(1.2*SR)],t=thump(.45,170,82,9,.5),B=mix((thump(.4,140,78,10,.4),1,0),(filt(noise(.3),4500,12000)*env(.3,.002,13)*(1+.6*np.sin(TAU*37*T(.3))),.3,0)),j=filt(noise(.16),5500,13000)*env(.16,.002,24)*.45,s=res(noise(.07),((1750,130,1),(2700,200,.5)))*env(.07,.0004,60)*1.6,S=res(noise(.07),((2250,150,1),(3300,220,.5)))*env(.07,.0004,60)*1.3,h=filt(noise(.05),7000,14000)*env(.05,.001,70)*.4,A=metal(.5,1150,8,9,50)*.16,C=filt(noise(1.6),2500,12000)*env(1.6,.003,2.8)*.4)
    for k in DR: DR[k]=DR[k]/np.abs(DR[k]).max()*{'j':.3,'h':.18,'s':.4,'S':.36,'A':.3,'C':.4,'t':.7,'B':.75,'T':1.}[k]
    return DR
class Song:
    def __init__(s,bpm,bars,beats=4): s.b=60/bpm; s.n=int(round(bars*beats*s.b*SR)); s.bb=beats; s.L=np.zeros((2,s.n+SR*8)); s.bars=bars
    def put(s,x,t,g=1.,pan=0.): i=int(t*s.b*SR); x=x[:s.L.shape[1]-i]; s.L[0,i:i+len(x)]+=x*g*np.cos((pan+1)*np.pi/4)*1.2; s.L[1,i:i+len(x)]+=x*g*np.sin((pan+1)*np.pi/4)*1.2
    def seq(s,inst,notes,start,g=1.,pan=0.,hum=.0):
        t=start
        for m,d in notes:
            if m is not None: s.put(inst(m,d*s.b),t+rng.uniform(0,hum),g*rng.uniform(.88,1.),pan)
            t+=d
    def beat(s,pat,start,g=1.,pan=0.,step=.25):
        D=drums()
        for i,c in enumerate(pat):
            if c in D: s.put(D[c],start+i*step+rng.uniform(0,.008),g*rng.uniform(.85,1.),pan+{'s':.35,'S':-.35,'h':.2,'j':-.2,'A':.3}.get(c,0))
    def done(s,name,wet=.22,rd=2.2,peak=.8):
        h=np.stack([filt(noise(rd)*np.exp(-T(rd)*5.5/rd),180,5200) for _ in (0,1)]); h/=np.sqrt((h**2).sum(1,keepdims=True)); N=1<<int(np.ceil(np.log2(s.L.shape[1]+h.shape[1]))); w=np.fft.irfft(np.fft.rfft(s.L,N)*np.fft.rfft(h,N),N); y=np.zeros((2,s.L.shape[1]+h.shape[1])); y[:,:s.L.shape[1]]=s.L; y+=w[:,:y.shape[1]]*wet
        o=y[:,:s.n].copy(); r=y[:,s.n:]
        while r.shape[1]>0: k=min(s.n,r.shape[1]); o[:,:k]+=r[:,:k]; r=r[:,k:]
        o=np.stack([filt(q,28,16000,1) for q in o]); m=np.sqrt((o**2).mean())*4.2; o=np.tanh(o/m*1.15); save(name,o,peak,True); print(name,round(s.n/SR,1),'с')
def sc(root,mode,deg): S={'dor':[0,2,3,5,7,9,10],'min':[0,2,3,5,7,8,10],'har':[0,2,3,5,7,8,11],'phr':[0,1,3,5,7,8,10],'mix':[0,2,4,5,7,9,10]}[mode]; return root+S[deg%7]+12*(deg//7)
def tri(root,mode,d): return [sc(root,mode,d+k) for k in (0,2,4)]
def mel(root,mode,s): # «ступень:доли», точка — пауза
    o=[]
    for q in s.split():
        a,b=(q.split(':')+['1'])[:2]; o.append((None if a=='.' else sc(root,mode,int(a)),float(b)))
    return o
def song_hub():
    s=Song(88,32); R=50; M='dor'; pr=[0,3,6,0,0,4,3,0]*2+[2,6,3,0,2,6,4,0]*2
    A='4 2 3 4:1 6:1.5 4:.5 2 3 1:2 0:2 | . 0 2 4 3:1.5 2:.5 1 0 2:3 .'.replace('|',''); B='7:1.5 6:.5 4 6 5:1.5 4:.5 2:2 3 4 2 1 0:3 .'; 
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); pat=[0,1,2,0,1,2,1,2] if b%2==0 else [2,1,0,1,2,1,0,1]
        for i,k in enumerate(pat): s.put(i_gus(c[k]+(12 if i in(2,5) else 0),.5*s.b),t+i*.5,.5 if i else .62,-.3+.08*k)
        s.put(i_bass(sc(R-12,M,d),1.8*s.b),t,.75); s.put(i_bass(sc(R-12,M,d+4),.9*s.b),t+2.5,.4)
        if b>=8: s.put(i_choir(c[0]-12,4*s.b,'u'),t,.3,.2); s.put(i_choir(c[2]-12,4*s.b,'u'),t,.24,-.3)
    for st,m,ins,g in ((16*1,A,i_flute,.62),(32,A,i_flute,.6),(64,B,i_reed,.34),(80,B,i_flute,.6),(96,B,i_reed,.34),(112,A,i_flute,.62)): s.seq(ins,mel(R+24,M,m),st,g,.25,.01)
    s.done('mus_hub',.26); d=Song(88,32)
    for b in range(32): d.beat('B..sS.s.B.ssS.sj',b*4,.6)
    d.done('mus_hub_d',.12)
def song_swamp():
    s=Song(100,32); R=45; M='min'; pr=[0,0,5,4,0,0,3,4,0,6,5,4,3,2,1,4]*2
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); s.put(i_drone(R,4*s.b),t,.55); s.put(i_drone(R+7,4*s.b),t,.32,.2)
        for i,k in enumerate((0,None,2,1,None,0,2,None,1,None,0,2,None,1,2,None)):
            if k is not None: s.put(i_gus(c[k]+12,.25*s.b),t+i*.25,.42 if i%4 else .55,.45 if k==2 else -.35)
        for q,o in ((0,0),(1.5,0),(2.5,4),(3,0)): s.put(i_bass(sc(R-12,M,d+o) if o else sc(R-12,M,d),.7*s.b),t+q,.7)
        if b%8>=4: s.put(i_choir(c[0],4*s.b,'o'),t,.34,-.2); s.put(i_choir(c[1],4*s.b,'o'),t,.26,.3)
    A='4:1.5 3:.5 2 0 1:1.5 2:.5 -1:2 0:1.5 2:.5 4 5 4:3 . '; B='7 6:.5 5:.5 4:2 5 4:.5 3:.5 2:2 3 2:.5 1:.5 0 2 1:3 .'
    for st,m,i,g in ((32,A,i_reed,.34),(48,A,i_reed,.34),(64,B,i_flute,.5),(80,B,i_flute,.5),(96,A,i_reed,.34),(112,B,i_reed,.32)): s.seq(i,mel(R+24,M,m),st,g,.15,.012)
    s.done('mus_swamp',.3,2.6); d=Song(100,32)
    for b in range(32): d.beat('T..sB.s.T.TsB.sS' if b%4!=3 else 'T.tsB.t.T.TtBttB',b*4,.72)
    d.done('mus_swamp_d',.15)
def song_mines():
    s=Song(104,32); R=40; M='phr'; pr=[0,0,1,0,0,6,1,0,3,2,1,0,5,1,6,0]*2
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); s.put(i_choir(c[0],4*s.b,'o'),t,.5,-.25); s.put(i_choir(c[2],4*s.b,'o'),t,.36,.25); s.put(i_drone(R-0,4*s.b),t,.5)
        for i in (0,.75,1.5,2,2.75,3.5): s.put(i_bass(sc(R,M,d)-(12 if R>43 else 0),.6*s.b),t+i,.62)
        if b%2==1: s.put(i_bell(c[1]+24,1),t+1,.5,.5); s.put(i_bell(c[2]+24,1),t+2.5,.4,-.5)
        if b>=8:
            for i,k in enumerate((0,1,2,1,3,2,1,2)): s.put(i_gus((c+[c[0]+12])[k]+12,.5*s.b),t+i*.5,.42,.3)
    A='0 1:.5 0:.5 -2:2 0 3:.5 1:.5 0:2 4 3:.5 1:.5 3 1 0:4'; B='7 6:.5 7:.5 4:2 5 4:.5 3:.5 1:2 3 1:.5 0:.5 -2 1 0:4'
    for st,m,i,g in ((32,A,i_brass,.36),(48,A,i_brass,.36),(64,B,i_reed,.34),(80,A,i_brass,.34),(96,B,i_reed,.34),(112,B,i_brass,.34)): s.seq(i,mel(R+24,M,m),st,g,-.1,.01)
    s.done('mus_mines',.36,3.); d=Song(104,32)
    for b in range(32): d.beat('T.A.B..AT.A.B.AA' if b%4!=3 else 'T.A.BtttT.tAtttT',b*4,.72)
    d.done('mus_mines_d',.2)
def song_burnt():
    s=Song(120,40); R=50; M='har'; pr=([0,0,5,4]*2+[3,0,4,0]*2+[0,5,3,4]*2+[5,2,3,4]*2)+[0,0,5,4]*2
    for b,d in enumerate(pr):
        t=b*4; c=tri(R,M,d); 
        for i,k in enumerate((0,2,1,2,0,2,1,2,0,2,1,2,3,2,1,2)): s.put(i_gus((c+[c[0]+12])[k]+12,.25*s.b),t+i*.25,.36 if i%4 else .52,-.35)
        for q in (0,.5,1,1.75,2,2.5,3,3.5): s.put(i_bass(sc(R-24,M,d),.4*s.b),t+q,.68)
        if b%8>=4: 
            for k in (0,1,2): s.put(i_brass(c[k],1.6*s.b),t,.2,.3*(k-1)); s.put(i_brass(c[k],.8*s.b),t+2.5,.16,.3*(k-1))
        if b>=16: s.put(i_choir(c[0]+12,4*s.b,'a'),t,.26,.2); s.put(i_choir(c[2],4*s.b,'a'),t,.24,-.2)
    A='4:.5 5:.5 4:.5 3:.5 2 0 6:.5 7:.5 6:.5 4:.5 5:2 4:.5 5:.5 4:.5 3:.5 2 4 3:.5 2:.5 1:.5 2:.5 0:2'; B='7:1.5 8:.5 9 7 8:1.5 7:.5 6 4 5:1.5 7:.5 6 5 4:4'
    for st,m,i,g in ((32,A,i_bal,.52),(48,A,i_bal,.52),(64,B,i_reed,.32),(80,B,i_bal,.5),(96,B,i_reed,.32),(112,B,i_bal,.5),(128,A,i_bal,.52),(144,A,i_bal,.5)): s.seq(i,mel(R+12,M,m),st,g,.2,.006)
    s.done('mus_burnt',.24); d=Song(120,40)
    for b in range(40): d.beat('T.jBj.TjT.jBjTBj' if b%4!=3 else 'T.jBjBTBTttBttBB',b*4,.75)
    d.done('mus_burnt_d',.14)
def song_koschei():
    s=Song(92,32); R=49; M='min'; pr=[0,0,3,3,5,5,4,4,0,2,3,1,5,3,4,4]*2
    for b,d in enumerate(pr):
        t=b*4; c=tri(R,'har' if d==4 else M,d)
        for k,p in ((0,-.4),(1,0),(2,.4)): s.put(i_choir(c[k],4*s.b,'a' if b%8>=4 else 'u'),t,.36,p)
        s.put(i_drone(R-12,4*s.b),t,.42); s.put(i_bass(sc(R-24,M,d)+12,3*s.b),t,.7)
        for i,k in enumerate((0,1,2,3,2,1,2,1)):
            if b>=4: s.put(i_bell((c+[c[0]+12])[k]+24,1),t+i*.5,.26 if i%2 else .34,.5*np.sin(i))
    A='4:2 5 4 2:3 1 3:2 4 3 1:3 .'; B='7:3 6 5:2 4:2 6:3 5 4:4'
    for st,m,i,g in ((32,A,i_flute,.5),(48,A,i_flute,.5),(64,B,i_choir,.5),(80,B,i_choir,.5),(96,A,i_reed,.3),(112,B,i_flute,.5)): s.seq(i,mel(R+24 if i!=i_choir else R+12,M,m),st,g,0,.01)
    s.done('mus_koschei',.42,3.6); d=Song(92,32)
    for b in range(32): d.beat('T...B..tT.T.B...' if b%2 else 'T..tB...T.T.B.tt',b*4,.78); d.beat('h.hhh.hhh.hhh.hh',b*4,.6)
    d.done('mus_koschei_d',.26,2.6)
def song_boss():
    s=Song(138,40); R=45; M='har'; pr=[0,0,0,0,5,5,4,4]+[0,0,3,3,1,1,4,4]+[5,5,3,3,0,0,4,4]+[0,3,5,4]*2+[0,0,0,0,5,5,4,4]
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d)
        for i,o in enumerate((0,0,12,0,0,12,0,7)): s.put(i_brass(sc(R-12,M,d)+o,.3*s.b),t+i*.5,.42); s.put(i_bass(sc(R-12,M,d)+(o if o!=12 else 0),.35*s.b),t+i*.5,.6)
        for q in (0,1.5,3): 
            for k in range(3): s.put(i_choir(c[k],1.0*s.b,'a'),t+q,.32,.35*(k-1))
        for i,k in enumerate((0,1,2,0,1,2,3,2,0,1,2,0,3,2,1,2)): s.put(i_bal((c+[c[0]+12])[k]+12,.12),t+i*.25,.32 if i%4 else .46,.4)
    A='0 0:.5 1:.5 2 1 0:2 -1:2 0 0:.5 1:.5 2 4 3:2 2:2'; B='7:3 6:.5 7:.5 5:2 4:2 6:3 5:.5 6:.5 4:4'
    for st,m,i,g in ((0,A,i_brass,.34),(16,A,i_brass,.34),(32,B,i_choir,.55),(48,B,i_choir,.55),(64,B,i_reed,.34),(80,B,i_reed,.34),(96,A,i_bal,.5),(112,A,i_brass,.36),(128,A,i_brass,.36),(144,B,i_choir,.55)): s.seq(i,mel(R+24 if i in(i_reed,i_bal) else R+12,M,m),st,g,-.1,.005)
    for b in range(40): s.beat('T.hBh.TTT.hBhTBh' if b%4!=3 else 'T.hBhBTBTtTBttBB',b*4,.62); 
    for b in range(0,40,8): s.beat('C',b*4,.6)
    s.done('mus_boss',.2); d=Song(138,40)
    for b in range(40): d.beat('TsjsBsjsTsTsBsjS' if b%2 else 'TsjsBsjsTsjTBjTB',b*4,.7)
    d.done('mus_boss_d',.12)
def song_steppe(): # скачка по ковылю: гусли галопом, жалейка и простор
    s=Song(116,32); R=48; M='mix'; pr=[0,0,6,3,0,4,6,0,3,0,6,4,3,6,0,0]*2
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d)
        for q in range(4):
            for o,k,g in ((0,0,.5),(.5,1,.34),(.75,2,.4)): s.put(i_gus((c+[c[0]+12])[(k+q)%4],.4*s.b),t+q+o,g,-.35+.1*k)
            s.put(i_bass(sc(R-12,M,d+(4 if q==2 else 0)),.7*s.b),t+q,.66 if q%2==0 else .42)
        if b%8>=4 or b>=16: s.put(i_choir(c[0],4*s.b,'a'),t,.26,-.3); s.put(i_choir(c[2]-12,4*s.b,'o'),t,.24,.3)
        if b>=8 and b%2==0: s.put(i_brass(sc(R,M,d),2*s.b),t,.16,.2)
    A='4:1.5 5:.5 7 6 4:1.5 3:.5 2 1 2:1.5 3:.5 4 5 6:3 .'; B='7 7:.5 8:.5 9 7 6:1.5 5:.5 4:2 3 4:.5 5:.5 6 4 2:1.5 1:.5 0:2'
    for st,m,i,g in ((16,A,i_reed,.32),(32,A,i_reed,.32),(48,B,i_flute,.52),(64,B,i_flute,.52),(80,A,i_reed,.32),(96,B,i_bal,.46),(112,B,i_flute,.52)): s.seq(i,mel(R+24,M,m),st,g,.2,.01)
    s.done('mus_steppe',.24); d=Song(116,32)
    for b in range(32): d.beat('T.tsB.tsT.tsB.tS' if b%4!=3 else 'T.tsB.tsTttBtBTB',b*4,.72); d.beat('j..jj..jj..jj..j',b*4,.55)
    d.done('mus_steppe_d',.14)
def song_rifei(): # высокие горы: рога перекликаются через ущелье
    s=Song(84,24); R=47; M='min'; pr=[0,0,5,6,0,3,4,4,5,6,0,2,3,6,4,0]+[5,6,0,0,3,4,0,0]
    for b,d in enumerate(pr):
        t=b*4; c=tri(R,M,d); s.put(i_drone(R-12,4*s.b),t,.46)
        for k,p in ((0,-.5),(1,.1),(2,.5)): s.put(i_choir(c[k],4*s.b,'o' if b%8<4 else 'a'),t,.3,p)
        s.put(i_bass(sc(R-12,M,d),2.6*s.b),t,.72); s.put(i_bass(sc(R-12,M,d+4),1.*s.b),t+3,.4)
        if b>=4:
            for i,k in enumerate((0,2,3,2,1,2,3,1)): s.put(i_gus((c+[c[0]+12])[k]+12,.6*s.b),t+i*.5,.34 if i%2 else .46,.35)
    A='0:1.5 2:.5 4:4 . 5:.5 4:.5 2:4 3 . '; B='7:2 6 4 5:3 4 3:2 2 1 0:4'
    for st,m in ((16,A),(48,A)): # рог и его отзвук за горой
        s.seq(i_brass,mel(R+12,M,m),st,.42,-.5,.01); s.seq(i_brass,mel(R+12,M,m),st+1.5,.13,.7,.02)
    for st,i,g in ((32,i_flute,.5),(64,i_reed,.3),(80,i_flute,.5)): s.seq(i,mel(R+24,M,B),st,g,.15,.01)
    s.done('mus_rifei',.44,3.8); d=Song(84,24)
    for b in range(24): d.beat('T.....t.B...t.t.' if b%4!=3 else 'T...t.t.B.tTttBB',b*4,.82); d.beat('..h...h...h...h.',b*4,.6)
    d.done('mus_rifei_d',.3,3.)
def song_luko(): # морской берег: хоровод на три счёта
    s=Song(126,48,3); R=50; M='dor'; pr=([0,0,3,3,6,6,0,0]+[2,2,6,6,3,4,0,0])*3
    for b,d in enumerate(pr):
        t=b*3; c=tri(R+12,M,d); s.put(i_bass(sc(R-12,M,d),1.2*s.b),t,.72)
        for i,k in enumerate((0,1,2,3,2,1)): s.put(i_gus((c+[c[0]+12])[k],.5*s.b),t+i*.5,.48 if i==0 else .33,-.3+.1*k)
        if b%4==0: s.put(i_bell(c[2]+24,1),t+1,.3,.5); s.put(i_bell(c[1]+24,1),t+4,.24,-.5)
        if b>=16 and b%2==0: s.put(i_choir(c[0],6*s.b,'u'),t,.3,.3); s.put(i_choir(c[1],6*s.b,'u'),t,.24,-.3)
    A='4:2 5 4:2 2 3:1.5 4:.5 3 1:3 6:2 5 4:2 3 2:1.5 1:.5 2 0:3'; B='7:2 8 9:2 7 8:1.5 7:.5 6 4:3 5:2 6 7:1.5 6:.5 5 4:3 4:3'
    for st,m,i,g in ((24,A,i_flute,.55),(48,B,i_flute,.55),(72,A,i_reed,.3),(96,B,i_reed,.3),(120,A,i_flute,.55)): s.seq(i,mel(R+24,M,m),st,g,.2,.012)
    s.done('mus_luko',.32,2.8); d=Song(126,48,3)
    for b in range(48): d.beat('T..sB.sSB.s.' if b%4!=3 else 'T..sB.tTB.tB',b*3,.68); d.beat('..j...j...j.',b*3,.55)
    d.done('mus_luko_d',.16)
def song_nav(): # Навь: почти без лада, колокол и шёпот хора
    s=Song(72,20); R=43; M='phr'; pr=[0,0,1,0,3,1,0,0,5,4,1,0,0,6,1,0,3,1,1,0]
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); s.put(i_drone(R-12+12,4*s.b),t,.5); s.put(i_drone(R+13 if b%4==2 else R+7,4*s.b),t,.24,.3)
        s.put(i_choir(c[0],4*s.b,'u'),t,.38,-.5); s.put(i_choir(c[1] if b%2 else c[2],4*s.b,'o'),t+1,.28,.5); s.put(i_bass(sc(R,M,d),3*s.b),t,.7)
        s.put(i_bell(sc(R+24,M,d+(2 if b%3 else 4)),1),t+2,.42,.6*np.sin(b*1.7))
        if b>=6:
            for i,k in enumerate((0,None,1,None,2,1,None,None)):
                if k is not None: s.put(i_gus(c[k]+12,1.*s.b),t+i*.5,.34,.4*np.cos(b+i))
    A='4:3 3 1:2 0:2 . 3:2 1 0:4'; B='0:2 1 3:3 4:2 3 1:3 0:1'
    for st,m,i,g in ((16,A,i_flute,.44),(32,B,i_choir,.5),(48,A,i_reed,.26),(64,B,i_flute,.44)): s.seq(i,mel(R+24,M,m),st,g,-.2,.02)
    s.done('mus_nav',.55,4.5); d=Song(72,20)
    for b in range(20): d.beat('T.....T.......t.' if b%2 else 'T.....T...B.t.tt',b*4,.9); d.beat('...A.......A....',b*4,.5)
    d.done('mus_nav_d',.42,3.6)
if __name__=='__main__':
    a=sys.argv[1:]
    if not a or 'sfx' in a: sfx()
    for k,v in list(globals().items()):
        if k.startswith('song_') and (not a or k[5:] in a): v()
