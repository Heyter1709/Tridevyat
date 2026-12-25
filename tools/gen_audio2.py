# Второй звуковой набор: новое оружие, варианты выстрелов, голоса врагов, фон земель.
# python tools/gen_audio2.py [sfx|foes|amb]   Синтез, как и в gen_audio.py.
import sys; import numpy as np
from gen_audio import *
import gen_audio as G
def seed(n): G.rng=np.random.default_rng(n)
N=lambda d: G.noise(d)
# Выстрел из слоёв: щелчок курка, хлопок, низ, шлейф пороха и отзвук леса
def shot(body=62,crack=1.,d=.9,air=5200,grit=2.6,tail=1.1,wet=.34,mech=.25,k=8):
    a=mix((res(N(.02),((3800,900,1),(6500,1500,.7)))*env(.02,.0002,160),.9,0),(filt(N(.25),900,11000)*env(.25,.0004,34),1.1*crack,.002),(thump(d,body*3.2,body,k,.5),1.5,.001),(sweep(N(d),air,220)*env(d,.0015,6.5),.85,.004),(filt(N(d),90,700)*env(d,.004,7),.7,.006))
    a=drive(a/np.abs(a).max(),grit); a=mix((a,1,0),(res(N(.08),((1500,200,1),(2900,300,.8)))*env(.08,.0006,55),mech,.13)); e=filt(verb(a,tail,wet,120,3800),0,9500)
    echo=filt(e,150,1500); return mix((e,1,0),(echo,.16,.19),(echo,.08,.37))
def vary(S,name,f,n=3):  # три варианта одного звука
    for i in range(n): seed(1000+hash_(name)+i*17); S[name if i==0 else '%s_%d'%(name,i)]=f(i)
def hash_(s): return sum(ord(c)*(i+3) for i,c in enumerate(s))%9000
def sfx2():
    S={}; J=lambda i,a: a*(1+(i-1)*.05)
    vary(S,'w_shotgun',lambda i:shot(J(i,54),1.25,1.,6200,3.,1.2,.36)); vary(S,'w_shotgun2',lambda i:mix((shot(J(i,44),1.4,1.2,5600,3.6,1.5,.42,.3,6),1,0),(shot(48,1.2,.9,4800,3,1.,.3),.7,.028)))
    vary(S,'w_revolver',lambda i:shot(J(i,88),1.5,.6,8500,2.4,.9,.3,.35,12)); vary(S,'w_sniper',lambda i:mix((shot(J(i,66),1.7,1.1,9500,2.6,1.7,.4,.3,7),1,0),(bell(1.1,1750,k=5),.12,.01),(whoosh(.55,8000,900),.3,.02)))
    vary(S,'w_mortar',lambda i:mix((thump(.5,J(i,210),52,8,.6),1.3,0),(filt(N(.35),160,1500)*env(.35,.004,11),.8,0),(sine(.3,460,140)*env(.3,.004,12),.4,0),(res(N(.1),((700,90,1),(1500,180,.6)))*env(.1,.001,40),.4,.12)))
    vary(S,'w_gatling',lambda i:mix((shot(J(i,96),1.2,.32,6800,3.2,.35,.2,.0,17),1,0),(metal(.12,2300,5,40,3+i),.12,.02)))
    vary(S,'w_crossbow',lambda i:mix((ks(J(i,150),.24,.8,.95),.8,0),(res(N(.09),((1300,200,1),(2700,300,.8),(500,90,1)))*env(.09,.0004,50),1.3,0),(whoosh(.18,6000,1500),.45,.01),(metal(.2,2100,5,24,5+i),.1,.03)))
    vary(S,'w_bow',lambda i:mix((ks(J(i,98),.5,.55,.975),.9,0),(res(N(.08),((420,80,1),(1100,180,.7)))*env(.08,.0005,45),.9,0),(whoosh(.4,5200,900,.6),.8,.015),(ks(196,.3,.4,.95),.3,.01)))
    vary(S,'w_throw',lambda i:mix((whoosh(.34,J(i,900),4200,.8),1,0),(whoosh(.5,3000,700,.6),.5,.08),(thump(.12,150,70,24,.1),.4,0))); vary(S,'w_sword',lambda i:mix((whoosh(.32,J(i,1300),5600,.75,350),1,0),(filt(whoosh(.36,500,1900,.7),120,1600),.7,.0),(metal(.5,J(i,1850),6,10,4+i),.09,.05)))
    vary(S,'w_disc',lambda i:mix((metal(.55,J(i,900),8,8,8+i),.4,0),(whoosh(.4,3800,1200),.8,0),(sine(.45,230,540)*env(.45,.02,7),.45,0))); vary(S,'w_feather',lambda i:mix((whoosh(.34,2100,560),.9,0),(sine(.24,J(i,940),320)*env(.24,.002,14),.5,0),(crackle(.4,60,2+i),.6,0),(bell(.5,1320,k=8),.15,0)))
    vary(S,'w_staff',lambda i:verb(mix((sine(.35,J(i,520),1240,1.4)*env(.35,.004,9),.6,0),(whoosh(.35,900,4200),.6,0),(bell(.6,784,k=7),.3,0),(growl(.3,88,40+i,20),.3,0)),.8,.3))
    vary(S,'w_rail',lambda i:verb(mix((zap(.45,50+i),1.,0),(shot(J(i,58),1.5,1.,9000,3.4,1.2,.3,.0,8),.9,0),(sine(.7,2400,180,1.6)*env(.7,.001,7),.4,0),(bell(1.2,1244,k=4),.15,.02)),1.6,.4)); vary(S,'w_gusli',lambda i:mix((arp([[440,659,880],[494,740,988],[587,880,1174]][i],.011,lambda f,d:ks(f,d,.9,.988),.5),.9,0),(zap(.2,3+i),.45,0),(thump(.1,180,90,30,0),.4,0)))
    vary(S,'w_frostjet',lambda i:mix((filt(N(.32),1800,9000)*env(.32,.05,8),.9,0),(bell(.3,J(i,2600),k=12),.12,.04),(filt(N(.32),300,900)*env(.32,.05,9),.5,0))); vary(S,'w_flame',lambda i:mix((filt(N(.34),140,1500)*env(.34,.05,8)*(1+.4*np.sin(TAU*23*T(.34))),1,0),(crackle(.34,45,5+i),.5,0)))
    vary(S,'hit',lambda i:mix((res(N(.1),((J(i,1500),350,1),(620,140,1),(3400,500,.35)))*env(.1,.0004,42),1,0),(thump(.11,230,90,30,.15),.9,0))); vary(S,'crit',lambda i:mix((res(N(.12),((2500,400,1),(900,200,.9),(5200,900,.4)))*env(.12,.0004,36),1,0),(bell(.5,[1174,1318,1480][i],k=9),.4,0),(thump(.16,260,70,20,.2),.9,0)))
    vary(S,'kill',lambda i:mix((thump(.3,190,48,11,.5),1.1,0),(filt(N(.25),200,2400)*env(.25,.002,17),.5,0),(arp([[587,880],[659,988],[523,784]][i],.05,lambda f,d:bell(d,f,k=9),.45),.34,.01)))
    vary(S,'slash_hit',lambda i:mix((sweep(N(.24),8000,700)*env(.24,.0008,17),1,0),(thump(.2,J(i,170),58,18,.35),1.1,0),(filt(N(.2),200,1400)*env(.2,.003,20),.6,.01)))
    for n,a in (('step',(230,2300,36)),('step_snow',(1300,7000,24)),('step_water',(450,5200,20))): vary(S,n,lambda i,a=a:mix((stepf(a[0]*(1+.12*i),a[1]*(1-.08*i),a[2]),1,0),*(((bubble(.18,5,500,1500,3+i),.4,0),) if n=='step_water' else ())),4)
    seed(5)
    S['bow_draw']=mix((res((G.rng.random(int(.6*SR))<np.linspace(.004,.02,int(.6*SR)))*1.,((520,90,1),(1100,160,.7),(1900,220,.4)))*34*np.linspace(.4,1,int(.6*SR)),.8,0),(ks(82,.5,.2,.985)*np.linspace(0,1,int(.5*SR)),.25,.05)); S['pop']=mix((sine(.16,300,90)*env(.16,.001,18),1,0),(filt(N(.18),300,5000)*env(.18,.0008,24),.9,0),(bubble(.16,6,400,1600,4),.4,.01)); S['throw']=S['w_throw']
    honk=lambda f,d: res(saw(d,f)*(1+.3*np.sin(TAU*46*T(d))),((600,140,1),(1150,200,1),(2500,400,.45)))*np.sin(np.pi*T(d)/d)**.4
    S['goose']=mix((honk(330,.22),1,0),(honk(290,.3),.9,.24),(whoosh(.7,500,2600),.35,0)); S['spell_geese']=verb(mix((whoosh(.9,400,3600,1.2),.8,0),(honk(330,.2),.8,.05),(honk(370,.18),.6,.22),(honk(300,.34),.9,.4),(honk(350,.2),.5,.68)),1.2,.3)
    hoof=lambda k: mix((res(N(.07),((760,110,1),(1500,220,.5)))*env(.07,.0004,50),1,0),(thump(.12,140,62,26,.1),.8,0)); g=mix(*[(hoof(i),1-.1*(i%3),t) for i,t in enumerate([b*.36+o for b in range(4) for o in (0,.09,.2)])]); S['gallop']=g
    neigh=lambda: (lambda t: res(np.sin(TAU*np.cumsum(900+500*np.sin(np.pi*t/.9)-300*t+90*np.sin(TAU*13*t))/SR)+.5*saw(.9,1)*0+N(.9)*.25,((1100,350,1),(2300,600,.7),(3600,700,.3)))*np.sin(np.pi*t/.9)**.6)(T(.9)); S['spell_sivka']=verb(mix((neigh(),1,0),(g,.7,.25),(whoosh(.9,400,3200),.5,.1),(crackle(.9,70,9),.35,.2)),1.2,.3)
    S['spell_dvoinik']=verb(mix((sine(.7,300,900,.6)*env(.7,.08,5),.4,0),(sine(.7,303,910,.6)*env(.7,.08,5),.4,.03),(arp([659,784,988],.07,lambda f,d:bell(d,f,k=4),.9),.45,.05),(whoosh(.6,2600,700),.6,0)),1.3,.45); S['spell_skatert']=verb(mix((whoosh(.45,600,2200,.7,200),1,0),(filt(N(.25),300,2600)*env(.25,.004,18),.6,.22),(arp([392,494,587,784,988],.07,lambda f,d:ks(f,d,.75,.997),1.3),.7,.25),(metal(.4,1900,6,12,9),.12,.33)),1.,.3)
    S['spell_sapogi']=mix((whoosh(.5,500,7000,.6),1.1,0),(sine(.3,180,760)*env(.3,.01,10),.5,0),(thump(.3,160,50,12,.6),1,.34),(filt(N(.3),200,2500)*env(.3,.002,13),.6,.34)); S['shield']=verb(mix((metal(1.1,420,9,4,19),.7,0),(thump(.7,120,50,6,.5),1.2,0),(arp([146.8,220,293.7],.0,lambda f,d:bell(d,f,k=2.6),1.5),.35,.02),(filt(N(.06),900,8000)*env(.06,.0004,60),.6,0)),1.2,.3)
    S['song']=verb(arp([293.7,440,587.3,659.3,587.3,880],.11,lambda f,d:mix((ks(f,d,.75,.998),1,0),(ks(f*1.003,d,.6,.998),.5,.004)),1.8),1.6,.35)
    S['deed']=verb(mix((arp([392,523,659,784],.1,lambda f,d:mix((ks(f,d,.75,.998),1,0),(bell(d,f*2,k=4),.2,0)),1.5),1,0),(thump(.7,100,48,5,.3),.6,0)),1.3,.35); S['found']=verb(arp([587,784],.09,lambda f,d:mix((ks(f,d,.6,.997),1,0),(bell(d,f*2,k=5),.2,0)),1.1),1.,.3); S['ring']=mix((bell(.6,1174,k=6),.7,0),(bell(.6,1568,k=6),.6,.06),(whoosh(.3,1200,5000),.4,0)); S['target']=mix((res(N(.1),((900,140,1),(1900,250,.7)))*env(.1,.0005,40),1,0),(bell(.5,1568,k=8),.4,.02))
    S['reveal']=verb(mix((whoosh(1.2,250,3600,1.5),.8,0),(arp([293.7,392,440,587],.12,lambda f,d:bell(d,f,k=2.4),1.8),.45,.3),(thump(1.2,85,40,3.4,.3),.9,.6)),1.7,.4); S['firework']=verb(mix((sine(.6,500,2600,.35)*env(.6,.05,2)*.5+whoosh(.6,1500,6000),.5,0),(shot(60,1.2,.7,6000,2.5,1.,.3,0),.8,.62),(crackle(1.1,220,31,11000)*np.exp(-T(1.1)*3),.9,.7)),1.5,.4); S['whoosh_star']=verb(mix((whoosh(1.7,6500,320,.6),1.1,0),(sine(1.6,1900,240,.7)*env(1.6,.2,1.6),.3,0),(thump(1.2,120,30,3.4,1.),1.5,1.45),(crackle(.8,90,33,3000),.6,1.5)),1.8,.4)
    for i,f in enumerate((293.7,370,440,587.3)): S['stone%d'%i]=verb(mix((bell(1.6,f,((1,1,1),(1.5,.4,1.3),(2,.5,1.6),(3.01,.25,2.4)),k=2.),.8,0),(ks(f/2,1.6,.3,.999),.7,0),(thump(.2,140,70,16,.1),.4,0)),1.5,.4)
    S['ignite']=mix((whoosh(.7,220,2600,1.2),1,0),(crackle(.9,130,35),.7,.1),(thump(.4,120,55,9,.4),.8,.05)); S['arrow']=mix((whoosh(.3,5200,1300,.7),1,0),(res(N(.06),((700,120,1),(1700,250,.6)))*env(.06,.0005,50),.5,.0))
    howl=lambda f,d,s: (lambda t: res(np.sin(TAU*np.cumsum(f*(1+.55*np.sin(np.pi*np.minimum(t/d*1.4,1)*.5)-.35*np.maximum(t/d-.6,0)*2)+8*np.sin(TAU*5.5*t))/SR)+.35*np.sin(2*TAU*np.cumsum(f*(1+.55*np.sin(np.pi*np.minimum(t/d*1.4,1)*.5)-.35*np.maximum(t/d-.6,0)*2))/SR)+N(d)*.06,((520,240,1),(1000,350,.7),(2200,500,.2)))*np.sin(np.pi*t/d)**.5)(T(d))
    S['howl']=verb(mix((howl(270,1.6,1),1,0),(howl(330,1.3,2),.4,.3)),1.8,.5); S['wail']=verb(mix((howl(620,1.3,3),1,0),(howl(660,1.2,4),.6,.05),(whoosh(1.2,900,3800),.3,0)),1.8,.6); S['heal']=verb(mix((arp([523,659,784],.07,lambda f,d:bell(d,f,k=4),1.),.6,0),(whoosh(.6,900,3400),.4,0)),1.1,.4)
    S['boom']=mix((shot(38,1.2,1.5,3800,3.6,1.8,.45,0,4.5),1,0),(filt(N(1.4),30,190)*env(1.4,.01,3.4),1.2,0),(crackle(1.2,120,36,3500)*np.exp(-T(1.2)*3),.5,.1)); S['boom_1']=mix((shot(43,1.1,1.4,4200,3.8,1.6,.4,0,5),1,0),(filt(N(1.3),30,200)*env(1.3,.01,3.6),1.1,0),(crackle(1.1,90,37,3000)*np.exp(-T(1.1)*3),.5,.08))
    for n,x in S.items(): save(n,x,{'hit':.6,'w_flame':.5,'w_frostjet':.5,'w_gatling':.7,'found':.6,'bow_draw':.5}.get(n.rsplit('_',1)[0] if n[-1].isdigit() and not n.startswith('stone') else n,.5 if n.startswith('step') else .86))
    print('sfx2',len(S))
# Голоса врагов: a — рык перед ударом (по три), die — смерть новых
def foes():
    S={}; V=dict(upyr=(98,.4,24,((420,120,1),(900,200,.7),(2300,400,.25))),zlyden=(360,.22,48,((800,180,1),(1900,300,.8),(3300,500,.4))),strelec=(150,.3,64,((600,140,1),(1500,250,.7),(2900,400,.4))),anchutka=(440,.26,52,((1000,220,1),(2300,400,.8),(4000,600,.4))),kikimora=(280,.5,12,((700,170,1),(1500,260,.9),(2800,400,.4))),volkolak=(112,.5,36,((380,120,1),(850,220,.9),(2100,450,.4))),penek=(52,.8,11,((240,80,1),(560,130,.8),(1200,300,.3))),rudokop=(60,.6,15,((280,90,1),(620,140,.8),(1400,300,.3))),zharnik=(200,.35,56,((700,200,1),(1700,350,.8),(3600,700,.5))),mara=(330,.7,8,((600,160,1),(1250,230,.9),(2600,420,.5))),vodyanoy=(74,.7,20,((320,100,1),(700,160,.9),(1500,280,.3))),kamenets=(42,.8,13,((190,70,1),(430,110,.9),(1000,240,.35))),voevoda=(82,.6,26,((360,110,1),(820,180,.9),(1900,350,.35))),zmeenysh=(170,.45,40,((520,150,1),(1300,250,.8),(3900,800,.7))),vorozheya=(250,.6,10,((560,150,1),(1350,240,.9),(3000,450,.4))))
    for n,(f,d,rg,vow) in V.items():
        for i in range(3):
            seed(hash_(n)+i); q=f*(1+(i-1)*.09); x=mix((growl(d*(1+.1*i),q,300+hash_(n)+i,rg,vow),1,0),(growl(d*.8,q*1.5,400+i,rg*1.3,vow),.35,.03))
            if n in('kamenets','rudokop','penek'): x=mix((x,1,0),(crackle(d,50,i,3000),.5,0))
            if n=='zmeenysh': x=mix((x,.8,0),(filt(N(d),3500,10000)*np.sin(np.pi*T(d)/d),.6,0))
            if n in('vodyanoy',): x=mix((x,1,0),(bubble(d,12,150,600,i),.7,0))
            if n in('mara','vorozheya','kikimora'): x=verb(x,1.2,.5)
            S['a_'+n if i==0 else 'a_%s_%d'%(n,i)]=verb(drive(x/np.abs(x).max(),1.6),.5,.15)
        if n in('vodyanoy','kamenets','voevoda','zmeenysh','vorozheya'):
            S['die_'+n]=mix((growl(d*1.3,f*1.15,900,rg,vow),1,0),(growl(d,f*.7,901,rg*.8,vow),.6,.12),((crackle(.9,150,6,3000) if n=='kamenets' else metal(.8,700,8,8,31) if n=='voevoda' else whoosh(.6,1700,250,.6)),.6,.06),(thump(.5,120,45,8,.6),.9,.1))
    for n,x in S.items(): save(n,x,.8)
    print('foes',len(S))
# Фон: длинная петля без шва
def loop(x,xf=1.5):
    n=int(xf*SR); y=x[...,:-n].copy(); w=np.linspace(0,1,n); y[...,:n]=y[...,:n]*np.sqrt(w)+x[...,-n:]*np.sqrt(1-w); return y
def wide(d,ev,bed):  # ev: (звук, громкость, время, панорама)
    n=int(d*SR); L=bed[0][:n].copy(); R=bed[1][:n].copy()
    for x,g,o,p in ev:
        i=int(o*SR); m=min(len(x),n-i)
        if m>0: L[i:i+m]+=x[:m]*g*np.sqrt((1-p)/2); R[i:i+m]+=x[:m]*g*np.sqrt((1+p)/2)
    return np.stack([L,R])
def breeze(d,lo,hi,sd,dep=.6,rate=9):
    out=[]
    for c in (0,1):
        seed(sd+c); x=filt(N(d),lo,hi); t=T(d); r=np.random.default_rng(sd); m=np.interp(t,np.linspace(0,d,int(d/rate*4)+2),r.uniform(1-dep,1,int(d/rate*4)+2)); out.append(x*m)
    return out
def amb():
    d=33.5; r=np.random.default_rng(4)
    frog=lambda f: mix(*[(res(saw(.09,f),((f*6,160,1),(f*11,240,.5)))*np.sin(np.pi*T(.09)/.09),1,i*.13) for i in range(int(r.integers(2,5)))]); cr=lambda f: mix(*[(np.sin(TAU*f*T(.03))*np.sin(np.pi*T(.03)/.03),1,i*.042) for i in range(int(r.integers(5,14)))])
    owl=verb(mix((sine(.35,390,360)*np.sin(np.pi*T(.35)/.35),1,0),(sine(.7,370,330)*np.sin(np.pi*T(.7)/.7),1,.55)),2.,.8); drip=lambda f: verb(sine(.07,f,f*2.1,.7)*env(.07,.001,45),2.2,1.1)
    P=lambda: r.uniform(-.9,.9); W=lambda n: r.uniform(0,d-3,n)
    save('amb_swamp',loop(wide(d,[(frog(r.uniform(70,130)),.5,o,P()) for o in W(20)]+[(cr(r.uniform(3800,5200)),.12,o,P()) for o in W(46)]+[(bubble(.7,9,160,700,int(o*9)),.25,o,P()) for o in W(9)]+[(owl,.35,7,-.6),(owl,.22,22,.7)],[x*2.2 for x in breeze(d,120,900,11)])),.6,True)
    save('amb_mines',loop(wide(d,[(drip(r.uniform(700,1900)),.8,o,P()) for o in W(30)]+[(verb(crackle(.7,20,int(o*7),1800),2.4,.8),.35,o,P()) for o in W(5)]+[(verb(metal(.8,r.uniform(500,900),6,7,int(o)),2.6,1.),.07,o,P()) for o in W(4)],[x*3. for x in breeze(d,35,240,21,.4)])),.6,True)
    save('amb_burnt',loop(wide(d,[(crackle(r.uniform(.3,1.2),int(r.integers(8,40)),int(o*31),7000),.35,o,P()) for o in W(44)]+[(verb(res(N(.16),((260,60,1),(620,90,.7)))*env(.16,.001,24),1.6,.5),.5,o,P()) for o in W(6)],[a*1.6+b*.7 for a,b in zip(breeze(d,60,420,31,.6),breeze(d,500,2400,33,.8))])),.6,True)
    wh=[res(x,((420,45,1),(640,60,.7),(960,70,.35)))*9 for x in breeze(d,200,2500,43,.9,6)]
    save('amb_koschei',loop(wide(d,[(verb(crackle(.3,8,int(o*13),4000),2.2,.8),.4,o,P()) for o in W(9)]+[(verb(bell(1.6,r.uniform(1500,2700),k=3),2.6,1.),.045,o,P()) for o in W(9)],[a*1.6+b for a,b in zip(breeze(d,70,700,41,.7),wh)])),.6,True)
    save('amb_hub',loop(wide(d,[(cr(r.uniform(3900,4900)),.13,o,P()) for o in W(52)]+[(crackle(r.uniform(.2,.7),int(r.integers(5,18)),int(o*17),6000),.3,o,P()*.4) for o in W(34)]+[(owl,.22,12,.6)],[x*1.5 for x in breeze(d,100,700,51)])),.6,True)
    P=lambda: r.uniform(-.9,.9); W=lambda n: r.uniform(0,d-3,n)
    lark=lambda: verb(mix(*[(sine(.055,q,q*r.uniform(.8,1.3),1.)*np.sin(np.pi*T(.055)/.055),r.uniform(.4,1),i*.07) for i,q in enumerate(r.uniform(2600,5200,int(r.integers(6,18))))]),.9,.25); hop=lambda f: mix(*[(filt(N(.05),f,f+2600)*np.sin(np.pi*T(.05)/.05),1,i*.075) for i in range(int(r.integers(6,16)))])
    save('amb_steppe',loop(wide(d,[(lark(),.16,o,P()) for o in W(13)]+[(hop(r.uniform(4200,6400)),.07,o,P()) for o in W(34)],[a*2.4+b*1.2 for a,b in zip(breeze(d,140,1100,61,.75,5),breeze(d,1800,6500,63,.9,4))])),.55,True)
    eagle=verb(mix((sine(.5,2300,1500)*np.sin(np.pi*T(.5)/.5)*(1+.5*np.sin(TAU*31*T(.5))),1,0),(sine(.7,2100,1250)*np.sin(np.pi*T(.7)/.7)*(1+.5*np.sin(TAU*29*T(.7))),.8,.65)),3.4,1.3); fall=lambda: verb(mix(*[(res(N(.08),((r.uniform(300,900),120,1),(r.uniform(900,1800),200,.5)))*env(.08,.001,40),r.uniform(.3,1),float(x)) for x in np.cumsum(r.uniform(.05,.28,7))]),2.6,.9)
    save('amb_rifei',loop(wide(d,[(eagle,.12,6,-.6),(eagle,.08,21,.7)]+[(fall(),.5,o,P()) for o in W(5)],[a*2.4+b*.9 for a,b in zip(breeze(d,90,650,71,.8,7),[res(x,((520,60,1),(780,80,.6)))*7 for x in breeze(d,250,2200,73,.95,6)])])),.6,True)
    def surf(sd):  # волны набегают и откатываются
        o=[]
        for c in (0,1): seed(sd+c); t=T(d); w=np.maximum(np.sin(TAU*t/5.58+c*.5),0)**1.6+.6*np.maximum(np.sin(TAU*t/8.375+2+c*.4),0)**2; o.append(filt(N(d),180,3200)*(.12+w)+filt(N(d),2500,9000)*np.roll(w,int(.5*SR))*.4)
        return o
    gull=lambda k: verb(mix(*[(filt(saw(.24,900*k)*.4,700,5000)*0+sine(.24,1500*k,1050*k)*np.sin(np.pi*T(.24)/.24)**.7*(1+.4*np.sin(TAU*46*T(.24))),1-.12*i,i*.33) for i in range(int(r.integers(2,6)))]),1.8,.6)
    save('amb_luko',loop(wide(d,[(gull(r.uniform(.85,1.2)),.12,o,P()) for o in W(8)]+[(cr(r.uniform(3600,4400)),.05,o,P()) for o in W(14)],[x*1.5 for x in surf(81)])),.6,True)
    sigh=lambda: verb(res(N(1.8),((r.uniform(380,620),70,1),(r.uniform(1000,1500),130,.6),(2600,240,.25)))*np.sin(np.pi*T(1.8)/1.8)**2,3.2,1.); toll=verb(bell(3.2,98,k=1.1),3.6,1.)
    save('amb_nav',loop(wide(d,[(sigh(),.5,o,P()) for o in W(11)]+[(toll,.3,4,-.3),(toll,.24,20,.4)]+[(verb(crackle(.25,6,int(o*11),2600),2.4,.9),.3,o,P()) for o in W(8)],[a*1.9+b*.6 for a,b in zip(breeze(d,45,300,91,.5,8),[res(x,((310,40,1),(470,50,.7)))*8 for x in breeze(d,200,1200,93,.95,7)])])),.6,True)
    amb2(); print('amb')
def amb2():
    d=33.5; r=np.random.default_rng(14); P=lambda: r.uniform(-.9,.9); W=lambda n: r.uniform(0,d-4,n)
    # дно: глухой гул, пузыри, далёкий китовый голос
    whale=lambda f: verb(sine(2.6,f,f*r.uniform(.6,1.5),1.)*np.sin(np.pi*T(2.6)/2.6)**1.5*(1+.25*np.sin(TAU*5*T(2.6))),3.6,1.2)
    save('amb_dno',loop(wide(d,[(bubble(r.uniform(.5,1.4),int(r.integers(6,18)),300,1500,int(o*7)),.22,o,P()) for o in W(22)]+[(whale(r.uniform(150,330)),.2,o,P()) for o in W(5)],[a*3+b*1.1 for a,b in zip(breeze(d,30,190,111,.45,7),breeze(d,180,620,113,.8,9))])),.6,True)
    # сад: птицы, листва, хрустальный звон
    trill=lambda: verb(mix(*[(sine(.07,q,q*r.uniform(.85,1.2),1.)*np.sin(np.pi*T(.07)/.07),r.uniform(.4,1),i*.1) for i,q in enumerate(r.uniform(1800,3900,int(r.integers(4,12))))]),1.6,.5)
    save('amb_iriy',loop(wide(d,[(trill(),.17,o,P()) for o in W(20)]+[(verb(bell(1.8,r.choice([1174,1318,1568,1760,2093]),k=2.6),2.8,1.),.05,o,P()) for o in W(13)],[a*1.7+b*.9 for a,b in zip(breeze(d,160,1200,121,.7,5),breeze(d,1500,5200,123,.85,5))])),.55,True)
    # капище: далёкий бубен, треск костров, шёпот
    drum=verb(res(N(.5)*env(.5,.002,9),((62,18,1),(118,30,.5)))*env(.5,.002,6),2.6,.9); hush=lambda: verb(res(N(1.4),((r.uniform(500,900),90,1),(r.uniform(1500,2300),160,.7)))*np.abs(np.sin(np.pi*T(1.4)*r.uniform(2.5,4.5)))*np.sin(np.pi*T(1.4)/1.4),2.6,.8)
    beats=[b*8.375+x for b in range(4) for x in (0,.55,1.1,2.2)]
    save('amb_kapishche',loop(wide(d,[(drum,.5 if i%4 else .8,o,-.25 if i%2 else .25) for i,o in enumerate(beats)]+[(crackle(r.uniform(.3,1.),int(r.integers(8,30)),int(o*19),6500),.3,o,P()) for o in W(30)]+[(hush(),.4,o,P()) for o in W(9)],[x*1.9 for x in breeze(d,45,360,131,.6,7)])),.6,True)
if __name__=='__main__':
    a=sys.argv[1:]
    for k,f in (('sfx',sfx2),('foes',foes),('amb',amb),('amb2',amb2)):
        if not a or k in a: f()
