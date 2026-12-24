from lib import *
import palette
from m_props import lantern
def izba(name,W,D,rows,seed,roofc='cloth_r'):
    def f():
        M=Model(name,seed=seed,ao_dist=1.3); r=random.Random(seed); h=rows*.34; z0=.5
        M.add('root',box((W+.3,D+.3,.6),'stone',(0,0,.25),bevel=.08,cuts=2,noise_amt=.04))
        for i in range(rows):
            z=z0+.17+i*.34; c=['plank','wood_r'][i%2] if roofc=='cloth_r' else ['plank','plank_d'][i%2]
            for s in (-1,1): M.add('root',cyl(.18,.18,W+.7,c,(0,s*D/2,z),(0,90,0),seg=9,bevel=.04),cyl(.18,.18,D+.7,c,(s*W/2,0,z+.17),(90,0,0),seg=9,bevel=.04))
        t=z0+h; rh=W*.62
        M.add('root',prism([(-W/2,0),(W/2,0),(0,rh*.92)],D+.1,'plank_d',(0,0,t+.1),bevel=.03))
        for s in (-1,1):
            ang=math.degrees(math.atan2(rh,W/2)); L=math.hypot(rh,W/2)+.9
            for k in range(6):
                q=(k+.5)/6; M.add('root',box((L/6+.12,D+1.5,.09),['plank','plank_d'][k%2],(s*(q*(W/2+.55)),0,t+.28+rh*(1-q)*1.02-.28*q),(0,s*ang,0),bevel=.025,jit=.012,seed=k))
            M.add('root',prism([(-.1,-.12),(-.1,.12),(L-.1,.12),(L-.1,-.12)],.12,'wood_r',(0,D/2+.8,t+rh+.36),(0,ang if s>0 else 180-ang,0),.03),torus(.17,.05,'gold',(s*(W/2+.62),D/2+.82,t-.22),(90,0,0),seg=16,rseg=6))
        M.add('root',box((.16,D+1.7,.16),'wood_r',(0,0,t+rh+.42),bevel=.04),blob([horn([(0,D/2+.8,t+rh+.4),(0,D/2+1.2,t+rh+.8),(0,D/2+1.5,t+rh+1.1)],.14,.1,'wood_r',8,8),ball(.17,'wood_r',(0,D/2+1.6,t+rh+1.12),scale=(.7,1.5,.8))],.05,2,.5))
        from m_bosses import window
        window(M,'root',-W*.27,D/2+.2,z0+h*.52,0,.7,.75); window(M,'root',W/2+.2,0,z0+h*.52,-90,.8,.75); window(M,'root',-W/2-.2,0,z0+h*.52,90,.8,.75)
        M.add('root',box((1.05,.14,1.9),'plank_d',(W*.2,D/2+.2,z0+1.0),bevel=.03),*[box((.14,.24,2.1),'wood_r',(W*.2+s*.6,D/2+.22,z0+1.05),bevel=.03) for s in (-1,1)],box((1.5,.28,.2),'wood_r',(W*.2,D/2+.22,z0+2.15),bevel=.04),torus(.08,.018,'gold',(W*.2+.32,D/2+.29,z0+1.),(90,0,0),seg=14,rseg=5),*[box((1.7,.42,.2),'plank',(W*.2,D/2+.5+.38*i,.42-.18*i),bevel=.04) for i in range(3)],box((.6,.6,1.7),'stone_w',(-W*.25,-D*.15,t+rh*.8),bevel=.06,cuts=2,noise_amt=.04),box((.78,.78,.18),'stone_w',(-W*.25,-D*.15,t+rh*.8+.9),bevel=.05),*[p.moved(Matrix.Identity(4)) for p in lantern(W*.2+.95,D/2+.5,z0+1.7)],box((.06,.4,.06),'iron',(W*.2+.95,D/2+.35,z0+2.05),bevel=.01))
        return M
    return f
def palisade():
    M=Model('h_palisade',seed=3,ao_dist=.8); r=random.Random(8); M.add('root',*[lathe([(.22,-.3),(.21,h*.5),(.2,h-.4),(0,h)],['plank','plank_d'][i%2],(-1.98+.44*i,r.uniform(-.05,.05),0),(r.uniform(-1.5,1.5),r.uniform(-1.5,1.5),i*50),seg=8,sharp=30) for i,h in enumerate([r.uniform(3.1,3.6) for _ in range(10)])],*[box((4.4,.14,.2),'wood_d',(0,-.24,z),bevel=.03) for z in (.9,2.3)]); return M
def tower():
    M=Model('h_tower',seed=4,ao_dist=1.4); M.add('root',*[box((.34,.34,5.6),'plank_d',(x*1.35,y*1.35,2.8),(y*3,-x*3,0),bevel=.05) for x in (-1,1) for y in (-1,1)],box((3.4,3.4,.22),'plank',(0,0,5.4),bevel=.05),*[box(((3.4,.14,.8) if a else (.14,3.4,.8)),'plank_d',((0,s*1.62,5.9) if a else (s*1.62,0,5.9)),bevel=.03) for a in (0,1) for s in (-1,1)],*[box((.2,.2,2.),'wood_r',(x*1.45,y*1.45,6.6),bevel=.03) for x in (-1,1) for y in (-1,1)],lathe([(2.7,0),(2.5,.25),(1.2,1.5),(.2,2.7),(0,2.8)],'cloth_r',(0,0,7.5),(0,0,45),seg=4,sharp=20),ball(.2,'gold',(0,0,10.4),sub=2),*[box((.16,3.6,.16),'plank',(s*1.5,0,3.),(s*0+50,0,0),bevel=.03) for s in (-1,1)],*lantern(0,1.75,5.1)); return M
def forge():
    M=Model('h_forge',seed=5,ao_dist=.9); M.add('root',box((2.2,1.4,1.1),'stone_w',(0,-1.,.5),bevel=.08,cuts=2,noise_amt=.06),box((1.5,.9,.12),'lava',(0,-1.,1.08),bevel=.03),prism([(-1.1,0),(1.1,0),(.45,1.4),(.4,2.6),(-.4,2.6),(-.45,1.4)],1.2,'stone_w',(0,-1.05,1.9),bevel=.07),*[box((.24,.24,1.1),'stone_w',(s*.95,-.5,1.5),bevel=.05) for s in (-1,1)],lathe([(0,0),(.45,0),(.4,.6),(0,.6)],'stump_in',(1.7,.5,0),seg=14),box((.34,.8,.2),'iron',(1.7,.5,.92),bevel=.04),box((.22,.4,.2),'iron_d',(1.7,.5,.72),bevel=.03),horn([(1.7,.85,.95),(1.7,1.1,.97),(1.7,1.35,1.0)],.1,.02,'iron',6,9),cyl(.03,.03,.6,'wood_d',(1.95,.3,1.06),(90,20,0),seg=8),box((.12,.24,.12),'iron',(2.05,.05,1.08),(0,20,0),bevel=.02),cyl(.4,.36,.6,'plank',(-1.6,.4,.3),seg=16),cyl(.34,.34,.02,'water',(-1.6,.4,.56),seg=16),*[box((.05,.02,.9+.2*i),'steel',(-1.5+.25*i,-.35,1.5),(10,0,0),bevel=.006) for i in range(3)]); return M
def board():
    M=Model('h_board',seed=6,ao_dist=.8); r=random.Random(4); M.add('root',*[box((.24,.24,3.2),'plank_d',(s*1.7,0,1.5),bevel=.04) for s in (-1,1)],box((3.5,.14,1.9),'plank',(0,0,1.75),bevel=.04),*[box((3.52,.16,.02),'plank_d',(0,.0,1.2+.38*i),bevel=.003) for i in range(4)],*[box((2.3,.7,.1),'wood_r',(s*1.0,0,3.05),(0,s*22,0),bevel=.03) for s in (-1,1)],*[box((r.uniform(.4,.65),.02,r.uniform(.5,.75)),'linen',(-1.2+.6*i,.09,1.6+r.uniform(-.25,.4)),(0,r.uniform(-9,9),0),bevel=.004) for i in range(5)],*[ball(.035,'g_red',(-1.2+.6*i,.12,1.95),sub=1) for i in range(5)],*lantern(1.7,.35,2.55)); return M
def kintree():
    M=Model('h_tree',seed=7,ao_dist=2.4); r=random.Random(12); ps=[]; tr=curve([(0,0,-.4),(.3,.1,2.5),(-.3,-.1,5.),(.1,0,7.5)],18); ps.append(tube(tr,lerp_list([1.5,.95,.8,.45],18),'birch',14)); tips=[]
    for i in range(9): a=i*.7; ps.append(horn([(math.cos(a)*.6,math.sin(a)*.6,1.3),(math.cos(a)*1.7,math.sin(a)*1.7,.5),(math.cos(a)*3.1,math.sin(a)*3.1,-.15)],.5,.1,'birch',12,9))
    for i in range(9):
        p=tr[9+i]; a=i*2.4; L=r.uniform(2.6,3.8); q=[p,p+V((math.cos(a)*L*.5,math.sin(a)*L*.5,L*.15)),p+V((math.cos(a+.35)*L,math.sin(a+.35)*L,L*.55))]; ps.append(horn(q,.38,.07,'birch',12,9)); tips+=[q[1]+V((0,0,.5)),q[2]]
    M.add('root',blob(ps,.14,3,.42,noise_amt=.06,noise_scale=1.3))
    mat('gleaf','ffb43c',.7,0,1.1,0,.25); mat('gleaf2','ff7e2e',.7,0,.9,0,.25)
    mat('gleaf3','d8901e',.75,0,.5,0,.25)
    for i,t in enumerate(tips+[tr[-1]+V((0,0,.8)),tr[-1]+V((1.2,.6,.2)),tr[-1]+V((-1.1,-.7,.3))]): 
        for k in range(4):
            w=k*1.57+i; q=t+V((math.cos(w)*r.uniform(.7,1.2),math.sin(w)*r.uniform(.7,1.2),r.uniform(-.25,.75))); M.add('root',*tuft(q,r.uniform(.6,.95),['gleaf','gleaf','gleaf2','gleaf3'],9,i*13+k*7,.72,34,1))
    M.add('root',*[ball(.13,'g_yel',tuple(t+V((r.uniform(-1,1),r.uniform(-1,1),-1.1-r.random()))),sub=2) for t in tips],ball(.36,'char',(0,1.02,2.3),scale=(1,.5,1.35),sub=3),ball(.26,'fire',(0,1.12,2.25),scale=(1,.5,1.25),sub=2)); return M
def face(M,j,c,r,m,m2,eye,ears='cat',sn=.55):
    x,y,z=c; P=[ball(r,m,c,scale=(1.12,1,.95),sub=3),ball(r*.5,m2,(x,y+r*.8,z-r*.25),scale=(1.2,.9*sn*1.8,.75),sub=2)]
    for s in (-1,1):
        if ears=='cat' or ears=='fox': P.append(horn([(x+s*r*.6,y,z+r*.6),(x+s*r*.78,y-r*.05,z+r*1.1),(x+s*r*.8,y-r*.05,z+r*(1.55 if ears=='cat' else 1.8))],r*.42,r*.03,m,8,8,flat=.5))
        else: P.append(ball(r*.33,m,(x+s*r*.8,y-r*.05,z+r*.75),scale=(1,.6,1),sub=2))
    M.add(j,blob(P,r*.09,3,.5),ball(r*.13,'char',(x,y+r*(1.0+sn*.52),z-r*.08),scale=(1.3,.7,.9),sub=2))
    for s in (-1,1): M.add(j,ball(r*.2,eye,(x+s*r*.42,y+r*.83,z+r*.2),(0,0,-s*20),(1.05,.5,.95),sub=2),ball(r*.075,'char',(x+s*r*.4,y+r*.94,z+r*.2),scale=(.55,.5,1.9),sub=1),*[tube([(x+s*r*.35,y+r*1.05,z-r*.25+.0),(x+s*r*1.3,y+r*.95,z-r*(.1+.18*k))],[r*.018,r*.006],'linen',4) for k in range(3)] if ears!='bear' else [])
def npc(name,kind):
    def f():
        M=Model(name,seed=9,ao_dist=.7); J=M.joint; J('torso',(0,0,.0)); 
        if kind=='cat':
            J('head',(0,.05,1.65),'torso'); J('tail',(0,-.5,.3),'torso'); M.add('torso',blob([ball(.62,'cat',(0,0,.6),scale=(1.05,.95,1)),ball(.46,'cat',(0,.04,1.2),scale=(1,.85,1)),ball(.36,'cat_w',(0,.33,.85),scale=(1,.75,1.35)),*[ball(.2,'cat_w',(s*.33,.5,.12),scale=(1,1.5,.75)) for s in (-1,1)],*[horn([(s*.4,.1,1.3),(s*.58,.35,1.0),(s*.36,.58,.95)],.17,.13,'cat',9,9) for s in (-1,1)]],.05,4,.5),lathe([(.42,1.45),(.52,1.25),(.6,.95),(.62,.7),(.6,.7),(.5,1.2)],'cloth_r',seg=24,arc=250,rot=(0,0,145),scale=(1,.92,1)),*[ball(.045,'gold',(s*.36,.47,1.0),sub=2) for s in (-1,1)],torus(.33,.06,'linen',(0,.05,1.5),seg=20,rseg=7),ball(.075,'gold',(0,.42,1.45),sub=2)); face(M,'head',(0,.08,1.95),.42,'cat','cat_w','g_green')
            M.add('head',lathe([(.36,0),(.4,.05),(.37,.14),(.34,.15)],'fur_l',(0,.02,2.27),(-6,0,0),seg=20,noise_amt=.02),lathe([(.34,.1),(.36,.3),(.2,.5),(0,.55)],'cloth_r',(0,.02,2.27),(-6,0,0),seg=18)); M.add('tail',blob([horn([(0,-.45,.25),(.5,-.8,.2),(.9,-.6,.5),(.85,-.5,1.0)],.15,.11,'cat',16,9)],.045,2,.5))
        if kind=='bear':
            J('head',(0,.12,1.95),'torso'); M.add('torso',blob([ball(.62,'leather',(0,0,1.0),scale=(1.1,.9,1.05)),ball(.6,'leather',(0,.03,1.5),scale=(1.15,.9,.9)),*[horn([(s*.5,0,1.65),(s*.82,.1,1.25),(s*.72,.4,.95)],.25,.19,'leather',9,10) for s in (-1,1)],*[tube([(s*.3,0,.7),(s*.32,.03,.12)],[.29,.24],'leather',10) for s in (-1,1)],*[ball(.24,'leather',(s*.32,.14,.12),scale=(1,1.35,.6)) for s in (-1,1)]],.06,4,.5),prism([(-.4,.75),(.4,.75),(.55,-.2),(.5,-.75),(-.5,-.75),(-.55,-.2)],.05,'wood_d',(0,.58,1.15),(5,0,0),.02),torus(.68,.05,'leather',(0,.0,1.0),seg=26,rseg=6,scale=(1.02,.86,1.2)),box((.2,.04,.16),'gold',(0,.63,1.0),bevel=.02),cyl(.045,.045,1.0,'wood',(.72,.52,.95),(68,0,0),seg=9),box((.24,.24,.46),'iron',(.72,.98,1.13),(68,0,0),bevel=.05)); face(M,'head',(0,.2,2.2),.4,'leather','hay','g_yel','bear',.75)
            M.add('head',torus(.42,.045,'cloth_r',(0,.17,2.42),(8,0,0),seg=24,rseg=7))
        if kind=='yaga':
            J('head',(0,.2,1.75),'torso'); from m_props import stupa
            M.add('torso',*[p.moved(xf((0,0,0),(0,0,0),1.05)) for p in stupa().j['root']['parts']],blob([lathe([(.0,.7),(.4,.75),(.42,1.0),(.36,1.35),(.24,1.6),(0,1.65)],'cloth_g',(0,.05,0),seg=18),ball(.22,'cloth_g',(-.2,-.06,1.52)),ball(.22,'cloth_g',(.2,-.06,1.52)),*[horn([(s*.3,.05,1.45),(s*.5,.3,1.25),(s*.4,.55,1.2)],.12,.1,'cloth_g',8,8) for s in (-1,1)]],.045,3,.5),*[ball(.07,'skin_w',(s*.4,.6,1.2),sub=2) for s in (-1,1)],cyl(.03,.035,2.2,'wood_d',(.42,.62,1.3),(8,0,0),seg=8),*[horn([(.42,.75,2.35),(.42+math.cos(a)*.08,.77+math.sin(a)*.08,2.6),(.42+math.cos(a)*.16,.8+math.sin(a)*.14,2.95)],.05,.01,'hay',6,5) for a in [k*.8 for k in range(8)]],lathe([(.3,1.66),(.42,1.5),(.5,1.25),(.46,1.25),(.34,1.5)],'cloth_r',seg=20,scale=(1,.85,1),noise_amt=.02))
            M.add('head',blob([ball(.24,'skin_w',(0,.25,1.92),scale=(.9,1,1.05)),horn([(0,.45,1.92),(0,.66,1.86),(0,.72,1.72)],.075,.02,'skin_w',10,8),horn([(0,.4,1.75),(0,.52,1.7),(0,.56,1.75)],.08,.025,'skin_w',7,7)],.03,3,.6),*[ball(.045,'g_yel',(s*.1,.455,1.98),scale=(1.1,.5,.8),sub=2) for s in (-1,1)],ball(.03,'moss',(.05,.7,1.86),sub=1),blob([ball(.29,'cloth_r',(0,.16,2.0),scale=(1,.95,1.05)),ball(.09,'cloth_r',(0,-.12,1.85))],.04,3,.5),*[horn([(s*.1,.36,2.16),(s*.24,.38,2.0),(s*.26,.36,1.8)],.045,.01,'linen',7,6) for s in (-1,1)])
        if kind=='fox':
            mat('foxf','d9702c',.9,0,0,5,.12); J('head',(0,.08,1.45),'torso'); J('tail',(0,-.3,.6),'torso'); M.add('torso',blob([ball(.3,'foxf',(0,0,.8),scale=(1,.85,1.2)),ball(.27,'foxf',(0,.03,1.18),scale=(1.05,.85,1)),*[tube([(s*.14,0,.6),(s*.15,.02,.08)],[.13,.08],'foxf',8) for s in (-1,1)],*[ball(.1,'char',(s*.15,.08,.06),scale=(1,1.6,.7)) for s in (-1,1)],*[horn([(s*.24,.04,1.25),(s*.42,.2,1.0),(s*.3,.42,1.02)],.09,.06,'foxf',8,8) for s in (-1,1)]],.035,3,.5),lathe([(.2,1.4),(.32,1.25),(.34,.9),(.42,.6),(.4,.6),(.31,.9)],'cloth_b',seg=24,scale=(1,.88,1),noise_amt=.015),torus(.33,.035,'gold',(0,0,.92),seg=24,rseg=6,scale=(1,.88,1)),*[ball(.03,'gold',(0,.3-.01*i,1.2-.12*i),sub=1) for i in range(3)],*[tube([(.3,.42,1.02),(.3+.1*s,.62,1.12)],[.012,.008],'steel',6) for s in (-1,1)],tube(curve([(-.2,.2,1.35),(0,.33,1.22),(.2,.2,1.35)],10),.016,'g_yel',6)); face(M,'head',(0,.12,1.66),.26,'foxf','cat_w','g_green','fox',1.0); M.add('tail',blob([horn([(0,-.28,.62),(.1,-.7,.5),(.2,-.95,.85),(.2,-.85,1.3)],.1,.17,'foxf',12,9),horn([(.2,-.88,1.22),(.2,-.85,1.45),(.2,-.75,1.65)],.16,.01,'cat_w',7,9)],.04,3,.5))
        return M
    return f
def all_models():
    return dict(h_izba_a=izba('h_izba_a',5.2,5.,8,1),h_izba_b=izba('h_izba_b',4.2,4.4,7,2,'plank'),h_palisade=palisade,h_tower=tower,h_forge=forge,h_board=board,h_tree=kintree,npc_bayun=npc('npc_bayun','cat'),npc_bear=npc('npc_bear','bear'),npc_yaga=npc('npc_yaga','yaga'),npc_fox=npc('npc_fox','fox'))
