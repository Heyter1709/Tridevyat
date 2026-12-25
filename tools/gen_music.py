# Фонк для вожаков, боевые темы и темы новых земель. python tools/gen_music.py [имя ...]
# Всё синтезируется здесь же. Голоса в фонке: реплики вожаков из записей LibriVox (общественное достояние), замедленные и рваные.
import sys, os, subprocess, wave; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np, imageio_ffmpeg
import gen_audio as G
from gen_audio import *
VO=os.path.join(OUT,'..','voice')
def ogg(name,x,peak=.9):
    x=np.asarray(x); x=x-x.mean(axis=-1,keepdims=True); x=x/(np.abs(x).max()+1e-9)*peak; q=(np.clip(x,-1,1)*32767).astype('<i2').T.reshape(-1).tobytes()
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-v','error','-y','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','4',os.path.join(OUT,name+'.ogg')],input=q,check=True)
G.save=lambda name,x,peak=.85,loop=False: ogg(name,x,peak)
def nz(x): return x/(np.abs(x).max()+1e-9)
# ---------------- Барабаны и голоса фонка
def kick(d=.42,f=47,g=5.5): t=T(d); p=np.cumsum(f+165*np.exp(-t*36)+900*np.exp(-t*240))/SR; return nz(filt(drive(np.sin(TAU*p)*np.exp(-t*6.5)+noise(d)*np.exp(-t*260)*.5,g),24,7500))*np.minimum((d-t)/.03,1)
def clap(d=.34): t=T(d); e=sum(np.where(t>=o,np.exp(-(t-o)*(95 if o<.03 else 17)),0) for o in (0,.011,.022,.033)); return nz(drive(res(noise(d),((1250,500,1),(2600,900,.8),(5200,1800,.35)))*e,2.4))
def snare(d=.3): t=T(d); return nz(drive(np.sin(TAU*np.cumsum(185+130*np.exp(-t*60))/SR)*np.exp(-t*22)+filt(noise(d),1300,9500)*np.exp(-t*17)*.9,2.6))
def hat(d=.06,k=70): t=T(d); return nz(filt(sum(np.sign(np.sin(TAU*f*t)) for f in (2051,3047,3691,4129,5417,6143))+noise(d)*2,7200,15000)*np.exp(-t*k))
def cow(m,d=.45,g=2.6): # два прямоугольника и быстрый спад: тот самый ковбелл
    def f():
        t=T(d); q=hz(m); x=np.sign(np.sin(TAU*q*t))+.75*np.sign(np.sin(TAU*q*1.4983*t+.4)); return nz(drive(filt(x,q*.85,6800)*(.55*np.exp(-t*8)+.6*np.exp(-t*42)),g))*np.minimum((d-t)/.05,1)
    return cache(('cow',m,round(d,2),g),f)
def b808(m,d,to=None,g=7.): # низ с перегрузом; to: куда съезжает нота
    def f():
        n=d+.12; t=T(n); w=np.full_like(t,hz(m)) if to is None else hz(m)*(hz(to)/hz(m))**np.clip((t-d*.45)/(d*.4),0,1); w=w*(1+.9*np.exp(-t*70)); p=TAU*np.cumsum(w)/SR; x=np.sin(p)+.18*np.sin(2*p)+.1*np.sin(3*p+.5)
        return nz(filt(drive(x*np.exp(-t*.9/max(d,.2)),g),26,2600)+.3*filt(drive(np.sin(p)+.4*np.sin(2*p+.3),12)*np.exp(-t*2.2/max(d,.2)),220,3800))*np.minimum(t/.003,1)*np.clip((n-t)/.09,0,1)
    return cache(('808',m,round(d,3),to,g),f)
def lead(m,d,g=5.): # злой пилообразный голос
    def f():
        n=d+.1; t=T(n); v=1+.007*np.sin(TAU*6*t)*np.minimum(t/.2,1); p=np.cumsum(hz(m)*v)/SR; x=sum(2*((p*(1+q)+k)%1)-1 for q,k in ((0,0),(.006,.3),(-.005,.7))); return nz(filt(drive(filt(x,200,4200),g),260,5200))*np.minimum(t/.006,1)*np.clip((n-t)/.09,0,1)
    return cache(('ld',m,round(d,2)),f)
def pluck(m,d=.3): # балалайка сквозь перегруз
    return cache(('pk',m),lambda:nz(filt(drive(ks(hz(m),d+.25,.8,.993,3),4.),250,6000)))
def vox(n,semi=-5,a=0.,b=1.6): # обрывок речи вожака: ниже, хриплее, как с кассеты
    def f():
        w=wave.open(os.path.join(VO,'boss_%s.wav'%n)); x=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768; r=w.getframerate(); x=x[::w.getnchannels()] if w.getnchannels()>1 else x
        i=np.nonzero(np.abs(x)>.06*np.abs(x).max())[0][0]; x=x[i:]; r=r*2**(semi/12); y=np.interp(np.arange(int(len(x)/r*SR))*r/SR,np.arange(len(x)),x); y=y[int(a*SR):int(b*SR)]; t=np.arange(len(y))/SR; return nz(drive(filt(y,240,3300),3.))*np.minimum(t/.004,1)*np.minimum((t[-1]-t)/.04,1)
    return cache(('vx',n,semi,a,b),f)
def hey(m=45,d=.3): return cache(('hey',m,round(d,2)),lambda:nz(drive(sum(i_choir(m+k,d,'a')[:int((d+.25)*SR)] for k in (0,.13,-.17,12)),3.)*env(d+.25,.012,7)))
def riser(d): t=T(d)/d; return nz(sweep(noise(d),500,12000,14,300)*t**2.2+.35*sine(d,220,880,-.3)*t**3)
def boom(): return cache('boom',lambda:nz(verb(drive(thump(1.6,130,31,2.4,.8),3.),1.8,.5,40,4000)))
class Ph: # четыре дорожки: барабаны, низ, мелодия, воздух. Низ и мелодия проседают под бочку
    def __init__(s,bpm,bars): s.b=60/bpm/4; s.bars=bars; s.n=int(round(bars*16*s.b*SR)); s.L={k:np.zeros((2,s.n+SR*5)) for k in 'dbma'}; s.k=[]
    def put(s,bus,x,t,g=1.,pan=0.): # t в шестнадцатых
        i=int(round(t*s.b*SR)); L=s.L[bus]; x=x[:L.shape[1]-i]; L[0,i:i+len(x)]+=x*g*np.cos((pan+1)*np.pi/4)*1.414; L[1,i:i+len(x)]+=x*g*np.sin((pan+1)*np.pi/4)*1.414
    def pat(s,bus,f,pat,bar,g=1.,pan=0.,acc=.0):
        for i,c in enumerate(pat.replace(' ','')):
            if c!='.': s.put(bus,f(),bar*16+i,g*(1-.35*(c=='o'))*G.rng.uniform(1-acc,1),pan)
    def kicks(s,pat,bar,g=1.):
        K=cache('kick',kick)
        for i,c in enumerate(pat.replace(' ','')):
            if c!='.': s.put('d',K,bar*16+i,g*(.8 if c=='o' else 1)); s.k.append(bar*16+i)
    def line(s,bus,f,pat,bar,root,mode,g=1.,pan=0.,step=1.): # цифра или буква: ступень лада, «-» тянет ноту
        p=pat.replace(' ',''); i=0
        while i<len(p):
            c=p[i]
            if c in '.-': i+=1; continue
            j=i+1
            while j<len(p) and p[j]=='-': j+=1
            s.put(bus,f(sc(root,mode,int(c,36)),(j-i)*s.b*step),bar*16+i*step,g*G.rng.uniform(.92,1),pan); i=j
    def bass(s,pat,bar,root,mode,g=1.,sl={}): # sl: шаг -> ступень, куда съехать
        p=pat.replace(' ',''); i=0
        while i<len(p):
            c=p[i]
            if c in '.-': i+=1; continue
            j=i+1
            while j<len(p) and p[j]=='-': j+=1
            s.put('b',b808(sc(root,mode,int(c,36)),(j-i)*s.b,sc(root,mode,sl[i]) if i in sl else None),bar*16+i,g); i=j
    def roll(s,t,n,k,g=.2,pan=0.): # дробь тарелочкой: n ударов за k шестнадцатых
        for i in range(n): s.put('d',cache('hat',hat),t+i*k/n,g*(.55+.45*i/n),pan)
    def done(s,name,drv=1.7,duck=.72,air=.3,mix_=(.8,.5,1.15,.95),peak=.86):
        L=s.L; N=s.n+SR*5; du=np.ones(N); e=1-duck*np.exp(-T(.34)*10.5)
        for q in s.k: i=int(round(q*s.b*SR)); m=min(len(e),N-i); du[i:i+m]=np.minimum(du[i:i+m],e[:m])
        h=np.stack([filt(noise(1.7)*np.exp(-T(1.7)*3.4),260,4600) for _ in (0,1)]); h/=np.sqrt((h**2).sum(1,keepdims=True)); w=L['m']*.55+L['a']; F=1<<int(np.ceil(np.log2(N+h.shape[1]))); wet=np.fft.irfft(np.fft.rfft(w,F)*np.fft.rfft(h,F),F)[:,:N]
        y=L['d']*mix_[0]+(L['b']*mix_[1]+(L['m']*mix_[2]+L['a']*mix_[3]+wet*air))*du; o=y[:,:s.n].copy(); r=y[:,s.n:]; o[:,:r.shape[1]]+=r
        o=np.stack([filt(q,36,15800,2)+.7*filt(q,2200,15000,1)-.3*filt(q,30,75,2) for q in o]); lo=filt(o.mean(0),0,130,2); o=o-np.stack([filt(q,0,130,2) for q in o])+lo # низ строго посередине
        o=np.tanh(o/(np.sqrt((o**2).mean())*3.1)*drv)/np.tanh(drv); ogg(name,o,peak); print(name,'%.1f с, громкость %.1f дБ'%(s.n/SR,20*np.log10(np.sqrt((o/np.abs(o).max()*peak)**2).mean()+1e-9)),flush=True)
H=lambda: cache('hat',hat); O=lambda: cache('ohat',lambda:hat(.24,13)); C=lambda: cache('clap',clap); S=lambda: cache('snr',snare)
def hats(s,bars,g=.17,busy=False,sw=(1,.45,.7,.45)):
    for b in bars:
        for i in range(16): 
            if busy or i%2==0: s.put('d',H(),b*16+i,g*sw[i%4]*G.rng.uniform(.85,1),.25)
        for i in (2,6,10,14): s.put('d',O(),b*16+i,g*.8,-.2)
def layer(s,name,bars,claps='....x.......x...',hot=()): # слой ярости: включается со ступенями вожака
    for b in range(bars):
        for i in range(16): s.put('d',H(),b*16+i,.3*(1,.5,.75,.5)[i%4],.35)
        if b%2==1: s.roll(b*16+12,8 if b%4==3 else 6,4,.34,-.3)
        if b%4==3: s.roll(b*16+4,6,2,.3,.3)
        s.pat('d',C,claps,b,.55,.1)
    s.done(name,1.25,.55,.22)
# ---------------- Фонк
def ph_drift(): # Избушка, Соловей: быстрый дрифт, ковбелл ведёт
    def base(bpm=142,bars=40): return Ph(bpm,bars)
    s=base(); R=30; M='min'; Q=66
    A='0..0..2.0..3..2. 0..0..5.4..2..1.'; A2='0..0..2.0..3..2. 7..5..4.2..1..0.'; B='7..7..5.4..5..4. 2..2..4.2..1..0.'; B2='7..7..9.7..5..4. 5..4..2.1..2..0.'
    b1='0--0..0---0.0--- 0--0..0---2.1---'; b2='5--5..5---4.4--- 2--2..1---0.0---'
    for b in range(0,40,2):
        brk=16<=b<20; two=8<=b<16 or 32<=b<40
        s.bass(b2 if two else b1,b,R,M,.95,{6:7,22:7} if b%4==2 else {28:0}); s.line('m',cow,(B2 if b%4==2 else B) if two else (A2 if b%4==2 else A),b,Q,M,.8 if not brk else .5,-.08)
        if two: s.line('m',cow,(B2 if b%4==2 else B),b,Q+12,M,.34,.3)
        if brk: s.put('a',vox('izbushka_%d'%(b//2%2),-6,0,1.9),b*16,.95); s.put('d',boom(),b*16,.7); continue
        for q in (0,1): s.kicks('x...x...x...x.o.' if q or b%4==0 else 'x...x...x..ox...',b+q); s.pat('d',C,'....x.......x...',b+q,.62)
        hats(s,(b,b+1),.15)
        if 20<=b<32: s.line('m',lead,'0-------2---1--- 0-------5---4---' if b%4==0 else '7-------5---4--- 2---4---1---0---',b,Q-12,M,.4,.2)
        if b%8==0: s.put('a',vox('solovey_%d'%(b//8%3),-4,0,1.1),b*16+(0 if b else 4),.55); s.put('d',boom(),b*16,.55)
    s.put('a',riser(4*16*s.b*.5),18*16,.55); s.roll(19*16,24,16,.3); s.pat('d',S,'x.x.x.x.xxxxxxxx',19,.5)
    s.done('mus_ph_drift'); d=base()
    for b in range(0,40,2):
        if not 16<=b<20: d.line('m',cow,'..7..7...7..7... ..9..7...5..4...',b,Q+12,M,.42,.45)
    layer(d,'mus_ph_drift_d',40)
def ph_podzem(): # Полоз, Лихо, Морской царь: тяжёлый медленный кач, низ ползёт
    s=Ph(132,36); R=26; M='phr'; Q=62
    A='0--.0.1.0--.3-1. 0--.0.1.5-4.3.1.'; B='7--.7.8.7--.5-4. 3--.4.3.1---0---'
    for b in range(0,36,2):
        brk=16<=b<20; two=8<=b<16 or b>=28
        s.bass('0-----0-..1--... 0-----0-..3-1-..' if not two else '5-----5-..4--... 3-----1-..0-0-..',b,R,M,1.,{0:7,6:1} if b%4==2 else {16:7,26:0}); s.line('m',cow,B if two else A,b,Q,M,.75,.1)
        for k,p in ((0,-.5),(2,0),(4,.5)): s.put('a',i_choir(sc(R+24,M,k+(0 if b%4==0 else 1)),2*16*s.b*.9,'o'),b*16,.4,p)
        if brk: s.put('a',vox('liho_%d'%(b//2%3),-7,0,2.2),b*16,1.); s.put('d',boom(),b*16,.8); continue
        for q in (0,1): s.kicks('x.....x...x.....' if q==0 else 'x..x..x...x..o..',b+q); s.pat('d',S,'........x.......',b+q,.75); s.pat('d',C,'........x.......',b+q,.6)
        for q in (0,1):
            for i in range(0,16,2): s.put('d',H(),(b+q)*16+i,.17*(1 if i%4==0 else .65),.25)
            s.roll((b+q)*16+(12 if q else 6),6 if q else 3,4 if q else 2,.2,-.25)
        if b>=20: s.line('m',pluck,'0.0.1.0.3.3.1.1. 0.0.1.0.5.4.3.1.',b,Q+12,M,.45,-.35)
        if b%8==4: s.put('a',vox('liho_1',-5,0,.9),b*16+8,.6,.3)
    s.put('a',riser(32*s.b),18*16,.5); s.pat('d',S,'x...x...x.x.xxxx',19,.5); s.done('mus_ph_podzem',1.8,.66); d=Ph(132,36)
    for b in range(0,36,2): d.kicks('..x...........x.',b,.8); d.line('m',lead,'0---1---0------- 3---1---0-------',b,Q,M,.36,.3)
    layer(d,'mus_ph_podzem_d',36,'........x.......')
def ph_montag(): # Горыныч, Жар-птица, Чудо-Юдо: рваный бит, балалайка и ковбелл спорят
    s=Ph(136,40); R=31; M='har'; Q=67
    A='0.0.2.0.0.3.2.0. 0.0.4.3.2.1.0...'; B='7.7.6.7.9.7.6.4. 5.5.4.5.7.5.4.2.'
    for b in range(0,40,2):
        brk=16<=b<20 or 34<=b<36; two=8<=b<16 or 28<=b<34
        s.bass('0--0--0---0--0-- 0--0--0---4--4--' if not two else '5--5--5---4--4-- 3--3--3---4--4--',b,R,M,.95,{13:7,29:0} if b%4==2 else {}); s.line('m',cow if two or b<8 else pluck,B if two else A,b,Q+(0 if two or b<8 else 12),M,.72,-.15)
        if two or b>=20: s.line('m',pluck,'0000222200003333 4444333322220000',b,Q+12,M,.36,.4)
        if brk: s.put('a',vox('gorynych_%d'%(b//2%3),-5,0,1.8),b*16,1.); s.put('d',boom(),b*16,.8); s.pat('d',C,'....x.......x...',b,.4); continue
        for q in (0,1): s.kicks('x..x..x...x..x..',b+q); s.pat('d',C,'....x..x....x..o',b+q,.6); s.pat('d',S,'......x.......x.',b+q,.3,.3)
        hats(s,(b,b+1),.13,True)
        for q in (0,16): s.put('a',vox('chudo_%d'%(b//4%2),-3,0,.26),b*16+q+6,.62,.25); s.put('a',vox('chudo_%d'%(b//4%2),-5,0,.26),b*16+q+13,.55,-.25)
        if b%8==0: s.put('d',boom(),b*16,.6)
    s.put('a',riser(32*s.b),18*16,.55); s.roll(19*16,32,16,.3); s.pat('d',S,'x..x..x.x.x.xxxx',19,.55); s.done('mus_ph_montag',1.85,.7); d=Ph(136,40)
    for b in range(0,40,2):
        if not 16<=b<20: d.line('m',lead,'0-----2-----3--- 4-----3---2-1---' if b%4==0 else '7-----6-----4--- 5-----4---2-1---',b,Q,M,.4,.25)
    layer(d,'mus_ph_montag_d',40,'....x..x....x...')
def ph_idol(): # Вий, Идолище: хор, рога и топот, будто капище пляшет
    s=Ph(150,44); R=28; M='phr'; Q=64
    A='0...0...1...0... 3...1...0...0.1.'; B='7..7..8.7..5..4. 3..3..5.4..3..1.'
    for b in range(0,44,2):
        brk=16<=b<20; two=8<=b<16 or b>=36; d_=(0,1) if b%4==0 else (0,3)
        s.bass('0.000.000.000.00 1.111.110.000.00' if not two else '5.555.554.444.44 3.333.331.110.00',b,R,M,.85); s.line('m',cow,B if two or b>=20 else A,b,Q,M,.72,.12)
        for q in (0,1):
            for i in (0,6,12): s.put('a',hey(sc(R+17,M,d_[q]),.22),(b+q)*16+i,.6 if i==0 else .42,(-.3,.3,0)[i//6])
        for k,p in ((0,-.4),(4,.4)): s.put('m',i_brass(sc(R+12,M,d_[0]+k),16*s.b),b*16,.7,p); s.put('m',i_brass(sc(R+12,M,d_[1]+k),16*s.b),b*16+16,.7,p)
        if brk: s.put('a',vox('viy_%d'%(b//2%3),-6,0,2.),b*16,1.05); s.put('d',boom(),b*16,.85); s.pat('d',S,'x...........x...',b,.4); continue
        for q in (0,1): s.kicks('x...x...x...x...' if not two else 'x..ox...x..ox.o.',b+q); s.pat('d',C,'....x.......x...',b+q,.6)
        hats(s,(b,b+1),.14,two)
        if b>=20 and b%4==0: s.line('m',lead,'0---------------  1-------3-------',b,Q-12,M,.42,.2)
        if b%8==0: s.put('d',boom(),b*16,.6)
    s.put('a',riser(32*s.b),18*16,.55); s.pat('d',S,'x.x.x.x.xxxxxxxx',19,.55); s.done('mus_ph_idol',1.75,.7); d=Ph(150,44)
    for b in range(0,44,2):
        if not 16<=b<20: d.line('m',cow,'..0..0..1...0... ..3..1..0...0...',b,Q+12,M,.42,-.4); d.pat('d',lambda:cache('tom',lambda:nz(drive(thump(.4,170,70,8,.4),3))),'..x...x...x.x...',b+1,.6,-.2)
    layer(d,'mus_ph_idol_d',44)
def ph_koschei(): # Кощей: самый быстрый, колокол и два ковбелла наперегонки
    s=Ph(160,48); R=24; M='har'; Q=60
    A='0.0.2.0.3.2.0.6. 7.7.6.4.5.4.2.0.'; B='7.7.9.7.a.9.7.6. 7.5.4.5.4.2.1.0.'; pr=(0,0,5,4,3,0,1,4)
    for b in range(0,48,2):
        brk=20<=b<24; two=8<=b<20 and b%8<4 or b>=40; dg=pr[b//2%8]
        s.bass(('%d--%d..%d---%d.%d-- '%((dg,)*5))+('%d--%d..%d---%d.%d--'%((dg,)*5)),b,R+12 if dg<3 else R,M,.95,{6:dg+7} if b%4==2 else {}); s.line('m',cow,B if two else A,b,Q+12,M,.7,-.2); s.line('m',cow,A if two else '..0...0...0...0. ..0...0...4...4.',b,Q,M,.4,.3)
        s.put('a',i_bell(sc(Q,M,dg),1),b*16,1.5,.3); s.put('a',i_bell(sc(Q-12,M,dg),1),b*16+16,1.1,-.3)
        for k,p in ((0,-.4),(2,0),(4,.4)): s.put('a',i_choir(sc(R+24,M,dg+k),32*s.b*.92,'a' if b>=24 else 'o'),b*16,.42,p)
        if brk: s.put('a',vox('koschei_%d'%(b//2%4),-6,0,2.1),b*16,1.1); s.put('d',boom(),b*16,.9); continue
        for q in (0,1): s.kicks('x...x...x...x...' if b<8 else ('x...x..ox...x.o.' if q else 'x..ox...x..ox...'),b+q); s.pat('d',C,'....x.......x...',b+q,.62)
        hats(s,(b,b+1),.14,b>=24)
        if b>=24: s.line('m',lead,'0-----2---3---2- 0---4-3-2---1---' if b%4==0 else '7-----6---4---5- 4---2-1-0-------',b,Q,M,.44,.15)
        if b%8==0: s.put('d',boom(),b*16,.6); s.put('a',vox('koschei_%d'%(b//8%4),-4,0,1.),b*16+4,.5)
    s.put('a',riser(32*s.b),22*16,.6); s.roll(23*16,32,16,.32); s.pat('d',S,'x.x.x.x.xxxxxxxx',23,.6); s.done('mus_ph_koschei',1.9,.72); d=Ph(160,48)
    for b in range(0,48,2):
        if not 20<=b<24: d.line('m',pluck,'0.2.4.7.4.2.0.2. 0.2.5.7.6.4.2.1.',b,Q+12,M,.5,.35)
    layer(d,'mus_ph_koschei_d',48)
# ---------------- Темы новых земель, бой и привал
def song_dno(): # Морское Дно: всё плывёт, колокольцы и далёкий хор
    s=Song(80,24); R=45; M='dor'; pr=[0,0,3,3,6,6,0,4]*3
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); s.put(i_drone(R,4*s.b),t,.36)
        for k,p in ((0,-.6),(1,0),(2,.6)): s.put(i_choir(c[k],4*s.b,'u'),t+.25*k,.36,p)
        for i,k in enumerate((0,2,1,3,2,4,3,1)): s.put(i_bell((c+[x+12 for x in c])[k]+12,1),t+i*.5,.26 if i%2 else .4,.6*np.sin(b+i*.9))
        s.put(i_bass(sc(R-12,M,d),3*s.b),t,.7)
        if b>=8: 
            for i in (0,1.5,3): s.put(i_gus(c[int(i)%3]+12,s.b),t+i,.42,-.3)
    A='4:3 5 4:2 2:2 3:3 4 2:4'; B='7:2 6:2 5:3 4 6:2 5 4 2:4'
    for st,m in ((32,A),(48,B),(64,A),(80,B)): s.seq(i_flute,mel(R+24,M,m),st,.5,.15,.02)
    s.done('mus_dno',.6,4.5); d=Song(80,24)
    for b in range(24): d.beat('T.....t...T.t...' if b%2 else 'T.....T...B...t.',b*4,.85); d.beat('..h..h....h..h..',b*4,.6)
    d.done('mus_dno_d',.35,3.)
def song_iriy(): # Ирийский Сад: светло и празднично, гусли бегут, жалейка поёт
    s=Song(112,32); R=50; M='mix'; pr=[0,4,3,0,5,3,6,4]*4
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); s.put(i_bass(sc(R-12,M,d),1.4*s.b),t,.66); s.put(i_bass(sc(R-12,M,d+4),1.2*s.b),t+2,.5)
        for i,k in enumerate((0,1,2,3,4,3,2,1)): s.put(i_gus((c+[x+12 for x in c])[k],.6*s.b),t+i*.5,.5 if i%4==0 else .36,-.4+.1*k)
        if b%2==0: s.put(i_bell(c[2]+24,1),t+1.5,.26,.5); s.put(i_bell(c[0]+24,1),t+3.5,.22,-.5)
        if b>=16: s.put(i_choir(c[0],4*s.b,'a'),t,.24,-.3); s.put(i_choir(c[2],4*s.b,'a'),t,.2,.3)
    A='4 5:.5 4:.5 2 4 5:1.5 6:.5 7:2 6 5:.5 4:.5 5 3 4:4'; B='7:1.5 8:.5 9 7 8 6 7:2 5 6:.5 5:.5 4 2 0:4'
    for st,m,i,g in ((16,A,i_flute,.52),(32,A,i_reed,.3),(48,B,i_flute,.52),(64,B,i_reed,.3),(80,A,i_bal,.44),(96,B,i_flute,.52),(112,A,i_reed,.3)): s.seq(i,mel(R+24,M,m),st,g,.2,.012)
    s.done('mus_iriy',.3,2.6); d=Song(112,32)
    for b in range(32): d.beat('T..sB..sT.TsB..s' if b%4!=3 else 'T..sB..sTttBtBTB',b*4,.68); d.beat('j.jjj.jjj.jjj.jj',b*4,.5)
    d.done('mus_iriy_d',.15)
def song_kapishche(): # Поганое Капище: гулкий обряд, бубны и низкие голоса
    s=Song(98,28); R=40; M='phr'; pr=[0,0,1,0,0,3,1,0,5,4,1,1,0,0]*2
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); s.put(i_drone(R,4*s.b),t,.5); s.put(i_choir(c[0],1.5*s.b,'o'),t,.5,-.2); s.put(i_choir(c[0]+1 if b%4==2 else c[0],1.*s.b,'a'),t+2.5,.42,.2)
        for i,o in enumerate((0,0,12,0,1,0,12,0)): s.put(i_bass(sc(R-12+12,M,d)+(o if o!=1 else 1),.4*s.b),t+i*.5,.55 if i%3==0 else .36)
        if b%2==1: s.put(i_brass(sc(R,M,d),2.5*s.b),t+1,.3,.3)
        s.beat('T..tT..tB...T.t.' if b%4!=3 else 'T.tTB.tTT.TBttTB',t,.55)
    A='0:2 1 0 3:2 1:2 0:3 1:.5 0:.5 0:4'; B='4 4:.5 5:.5 4 3 1:2 3 1 0:2 1 3 0:4'
    for st,m,i,g in ((16,A,i_reed,.3),(32,B,i_bal,.46),(48,A,i_brass,.34),(64,B,i_reed,.3),(80,B,i_choir,.5),(96,A,i_reed,.3)): s.seq(i,mel(R+24,M,m),st,g,-.1,.01)
    s.done('mus_kapishche',.42,3.4); d=Song(98,28)
    for b in range(28): d.beat('T.t.B.tTT.t.B.tt',b*4,.75); d.beat('jAj.jhjhj.jAjhjh',b*4,.5)
    d.done('mus_kapishche_d',.24,2.4)
def song_bat1(): # бой: балалайка галопом
    s=Song(152,48); R=45; M='min'; pr=[0,0,5,6,0,0,3,4]*6
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d)
        for i in range(8): s.put(i_bass(sc(R-12,M,d)+(12 if i%4==3 else 0),.3*s.b),t+i*.5,.6)
        for i,k in enumerate((0,1,2,1,3,2,1,2,0,1,2,3,2,1,2,1)): s.put(i_bal((c+[c[0]+12])[k]+12,.12),t+i*.25,.42 if i%4==0 else .28,.35)
        if b>=16: s.put(i_brass(c[0],3.5*s.b),t,.26,-.3); s.put(i_brass(c[2],3.5*s.b),t,.22,.3)
        s.beat('T.hTB.hTT.hTB.TT' if b%4!=3 else 'T.hTB.hTTTtTBtBB',t,.72); s.beat('j.j.j.j.j.j.j.j.',t,.5)
    A='0 0:.5 2:.5 4 2 3:.5 4:.5 3:.5 2:.5 1 0 0 0:.5 2:.5 4 7 6:2 4:2'; B='7 7:.5 6:.5 4:2 5 5:.5 4:.5 2:2 3 4 5 4 2:2 0:2'
    for st,m,i,g in ((16,A,i_reed,.34),(32,A,i_bal,.5),(48,B,i_reed,.34),(64,B,i_choir,.5),(96,A,i_reed,.34),(112,B,i_brass,.4),(128,A,i_reed,.34),(160,B,i_choir,.5),(176,A,i_bal,.5)): s.seq(i,mel(R+24,M,m),st,g,-.15,.005)
    s.done('mus_bat1',.18)
def song_bat2(): # бой: гусли поверх тяжёлого ломаного бита
    s=Ph(140,40); R=28; M='dor'; Q=64
    for b in range(0,40,2):
        two=8<=b<16 or 24<=b<32; s.bass('0--...0-..0-3-.. 0--...0-..4-2-..' if not two else '3--...3-..5-4-.. 6--...6-..4-2-..',b,R,M,.85)
        s.line('m',lambda m,d:i_gus(m,max(d,.2)),'0.2.4.2.7.4.2.4. 0.2.5.2.7.5.4.2.' if not two else '3.5.7.5.a.7.5.7. 6.4.8.6.b.8.6.4.',b,Q,M,1.1,-.2)
        for k in (0,4): s.put('a',i_choir(sc(R+24,M,(3 if two else 0)+k),32*s.b*.9,'o'),b*16,.5,.4-.2*k)
        if b>=8: s.line('m',lambda m,d:i_reed(m,d),'7---5---4------- 5---4---2-------' if not two else '9---7---5------- 7---6---4-------',b,Q,M,.75,.2)
        for q in (0,1): s.kicks('x.....x...x.....' if q==0 else 'x..x..x.....x...',b+q,.85); s.pat('d',S,'....x.......x...',b+q,.55); s.pat('d',C,'....x.......x...',b+q,.35)
        hats(s,(b,b+1),.13,True)
    s.done('mus_bat2',1.35,.5,.35)
def song_bat3(): # бой: военный марш на три счёта, рога и хор
    s=Song(168,64,3); R=43; M='har'; pr=[0,0,3,3,5,5,4,4]*8
    for b,d in enumerate(pr):
        t=b*3; c=tri(R+12,M,d)
        for i in (0,1,1.5,2): s.put(i_bass(sc(R-12,M,d),.5*s.b),t+i,.62 if i==0 else .42)
        for k in range(3): s.put(i_brass(c[k],.5*s.b),t,.32,.4*(k-1)); s.put(i_brass(c[k],.3*s.b),t+2,.2,.4*(k-1))
        if b%2==0 and b>=16: s.put(i_choir(c[0],6*s.b,'a'),t,.4,-.3); s.put(i_choir(c[2],6*s.b,'a'),t,.34,.3)
        s.beat('T..tB.tTB.tt' if b%4!=3 else 'T.tTB.TtBTBB',t,.75); s.beat('j.jjj.jjj.jj',t,.45)
    A='4:2 5 4:2 2 3:1.5 4:.5 5 4:3 7:2 6 4:2 2 3:1.5 2:.5 1 0:3'
    for st,i,g in ((24,i_brass,.4),(48,i_reed,.32),(72,i_choir,.55),(96,i_brass,.4),(120,i_reed,.32),(144,i_choir,.55),(168,i_brass,.4)): s.seq(i,mel(R+24 if i is i_reed else R+12,M,A),st,g,.1,.008)
    s.done('mus_bat3',.26,2.4)
def song_prival(): # перекрёсток: костёр, гусли вполголоса
    s=Song(76,24); R=48; M='mix'; pr=[0,3,0,4,5,3,0,0]*3
    for b,d in enumerate(pr):
        t=b*4; c=tri(R+12,M,d); s.put(i_bass(sc(R-12,M,d),2.5*s.b),t,.55)
        for i,k in enumerate((0,2,1,2,3,2,1,2)): s.put(i_gus((c+[c[0]+12])[k],1.*s.b),t+i*.5,.44 if i%4==0 else .28,-.25)
        if b%4==3: s.put(i_bell(c[2]+24,1),t+2,.2,.5)
        if b>=8: s.put(i_choir(c[1],4*s.b,'u'),t,.2,.3)
    A='4:2 5 4 2:3 1 3:2 2 1 0:4'; B='7:2 6 5 4:3 2 3:2 4 5 4:4'
    for st,m,i,g in ((16,A,i_flute,.46),(32,B,i_flute,.46),(48,A,i_reed,.2),(64,B,i_flute,.46),(80,A,i_flute,.46)): s.seq(i,mel(R+24,M,m),st,g,.2,.02)
    s.done('mus_prival',.4,3.2)
if __name__=='__main__':
    fs={k:v for k,v in list(globals().items()) if (k.startswith('ph_') or k.startswith('song_') and v.__module__=='__main__')}
    for k in sys.argv[1:] or fs: G.rng=np.random.default_rng(abs(sum(map(ord,k)))); (fs.get(k) or fs['song_'+k])()
