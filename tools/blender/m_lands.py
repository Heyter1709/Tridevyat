"""Новые земли: степь, Рифейские горы, Лукоморье, Навь. И святыни, что стоят на всех землях."""
from lib import *
import palette
from m_props import rock, pine, tree_burnt, fern, bush, spire, lantern
R=random.Random
def one(name,seed=1,**k): return Model(name,seed=seed,**k)
def c2(a,d): return math.cos(a)*d,math.sin(a)*d
def birch(name,seed,h,ms):
    def f():
        M=one(name,seed,ao_dist=1.2); r=R(seed); tr=curve([(0,0,-.3),(.12,.05,h*.3),(-.1,.1,h*.62),(.14,-.05,h)],16); M.add('root',tube(tr,lerp_list([.24,.18,.12,.03],16),'birch',9))
        for i in range(15): k=1+i%12; p=tr[k]; a=r.uniform(0,6.28); q=.23-.012*k; M.add('root',box((.16,.03,.035+.03*r.random()),'char',(p.x+math.cos(a)*q*.92,p.y+math.sin(a)*q*.92,p.z+r.uniform(-.2,.2)),(0,0,math.degrees(a)+90),bevel=.006))
        for i in range(9):
            p=tr[7+i%9]; a=i*2.4; L=h*.2*r.uniform(.7,1.1)*(1-.05*(i%9)); q=p+V((math.cos(a)*L,math.sin(a)*L,L*.55)); e=q+V((math.cos(a)*L*.4,math.sin(a)*L*.4,-L*.5)); M.add('root',horn([p,(p+q)/2+V((0,0,.12)),q,e],.05,.012,'birch',8,5)); M.add('root',*tuft(q+V((0,0,-.1)),L*.62,ms,6,seed+i*5,1.15,8,1))
        M.add('root',*tuft(tr[-1]+V((0,0,-.1)),h*.12,ms,8,seed+99,1.35,10,1)); return M
    return f
def broad(name,seed,h,bark,ms,wide=1.,chain=False):
    def f():
        M=one(name,seed,ao_dist=2.); r=R(seed); tr=curve([(0,0,-.4),(.2,.1,h*.18),(-.15,.0,h*.36),(.1,.1,h*.5)],14); ps=[tube(tr,lerp_list([h*.12,h*.08,h*.07,h*.055],14),bark,12)]; tips=[]
        for i in range(7): a=i*.9+r.random()*.3; ps.append(horn([(*c2(a,h*.03),h*.1),(*c2(a,h*.13),h*.03),(*c2(a+.1,h*.23),-.12)],h*.042,h*.01,bark,9,7))
        for i in range(8):
            p=tr[8+i%6]; a=i*.785+r.uniform(-.2,.2); L=h*.34*wide*r.uniform(.8,1.1); q=p+V((math.cos(a)*L*.55,math.sin(a)*L*.55,L*.3)); e=p+V((math.cos(a+.2)*L,math.sin(a+.2)*L,L*r.uniform(.45,.8))); ps.append(horn([p,q,e],h*.036,h*.009,bark,10,7)); tips.append(e)
        M.add('root',blob(ps,h*.012+.03,3,.42,noise_amt=.05,noise_scale=1.4))
        for i,t in enumerate(tips): M.add('root',*tuft(t+V((0,0,.2)),h*.15*wide*r.uniform(.85,1.15),ms,9,seed+i*7,.72,9,2))
        M.add('root',*tuft(V((0,0,h*.9)),h*.2*wide,ms,12,seed+77,.68,12,2))
        if chain:
            for k,z in enumerate((h*.12,h*.17,h*.23)):
                for i in range(22): a=i*TAU/22+k*.2; rr=h*(.098-.012*k)+.12; M.add('root',torus(.17,.045,'gold',(*c2(a,rr),z+math.sin(a*2+k)*.22),(90 if i%2 else 20,0,math.degrees(a)+90),seg=10,rseg=5,scale=(1.35,1,1)))
            M.add('root',ball(.34,'cat',(h*.13,.1,h*.36),scale=(1.5,.9,.85),sub=3),ball(.22,'cat',(h*.13+.48,.14,h*.36+.2),sub=3),*[prism([(-.07,0),(.07,0),(0,.16)],.05,'cat',(h*.13+.48,.14+s*.1,h*.36+.36),(0,0,90),.01) for s in (-1,1)],*[ball(.04,'g_yel',(h*.13+.68,.14+s*.08,h*.36+.24),sub=2) for s in (-1,1)],tube(curve([(h*.13-.45,.1,h*.36),(h*.13-.8,.2,h*.36-.4),(h*.13-.7,.3,h*.36-.9)],8),[.07]*9,'cat',6))
        return M
    return f
TAU=2*math.pi
def baba():
    M=one('p_baba',5,ao_dist=.6); M.add('root',lathe([(0,-.2),(.5,-.2),(.52,.3),(.46,1.0),(.52,1.4),(.4,1.62),(.22,1.7),(0,1.7)],'stone_w',seg=16,scale=(1,.7,1),noise_amt=.04,noise_scale=2.4),ball(.33,'stone_w',(0,.03,1.95),scale=(.95,.85,1.12),sub=3,noise_amt=.03,noise_scale=3),lathe([(.36,0),(.38,.08),(.26,.24),(0,.32)],'stone_w',(0,0,2.1),seg=14))
    M.add('root',*[ball(.05,'stone_d',(s*.12,.3,2.0),scale=(1.3,.5,.6),sub=2) for s in (-1,1)],box((.07,.1,.18),'stone_w',(0,.31,1.93),bevel=.02),box((.16,.05,.03),'stone_d',(0,.29,1.78),bevel=.01),*[horn([(s*.48,.05,1.35),(s*.52,.25,1.0),(s*.12,.4,.82)],.1,.07,'stone_w',9,7) for s in (-1,1)],lathe([(.1,0),(.15,.02),(.16,.18),(.12,.18)],'stone_w',(0,.42,.76),seg=10),torus(.42,.03,'stone_d',(0,.02,1.32),seg=16,rseg=5,scale=(1,.75,1)))
    M.add('root',*[ball(.2,'moss',(x,y,z),scale=(1.3,1,.4),sub=2,noise_amt=.04,seed=i) for i,(x,y,z) in enumerate(((-.4,.2,0),(.42,-.1,.02),(.1,-.3,1.6)))]); return M
def hay():
    M=one('p_hay',6,ao_dist=.8); r=R(6); M.add('root',lathe([(0,-.05),(1.15,-.05),(1.3,.4),(1.2,1.0),(.75,1.75),(.2,2.25),(0,2.35)],'hay',seg=22,noise_amt=.14,noise_scale=1.8))
    for i in range(70): a=r.uniform(0,6.28); z=r.uniform(.05,1.9); q=1.28-.52*max(0,z-.5); M.add('root',box((.02,.02,r.uniform(.3,.6)),'hay',(*c2(a,q),z),(r.uniform(-50,50),r.uniform(-50,50),0),bevel=0))
    M.add('root',cyl(.04,.03,2.9,'wood_d',(0,0,1.4),(3,2,0),seg=7)); return M
def sunflower():
    M=one('p_sunflower',7); r=R(7)
    for i,(x,y,h) in enumerate(((0,0,1.7),(.4,.25,1.35),(-.35,.3,1.5),(.15,-.4,1.2))):
        M.add('root',tube([(x,y,-.1),(x+.04,y,h*.6),(x+.02,y+.08,h)],[.035,.03,.025],'moss',6),lathe([(0,.04),(.13,.05),(.17,.02),(.1,-.03),(0,-.03)],'bark_d',(x+.02,y+.13,h),(-62,0,0),seg=14),*[prism([(-.045,0),(.045,0),(.05,.1),(0,.2),(-.05,.1)],.012,'g_yel' if 0 else 'gold' if 0 else 'hay',(x+.02+math.cos(a)*.15,y+.13+math.sin(a)*.07,h+math.sin(a)*.13),(28,0,0),.002).moved(Matrix.Identity(4)) for a in [k*TAU/12 for k in range(12)]],*[ball(.17,'leaf',(x+s*.16,y,h*z),(0,s*26,0),(1.2,.6,.12),sub=1) for s,z in ((-1,.35),(1,.5),(-1,.68))])
    return M
def feather_grass():
    M=one('p_kovyl',8); r=R(8)
    for i in range(16): a=r.uniform(0,6.28); d=r.uniform(0,.22); x,y=c2(a,d); h=r.uniform(.7,1.25); b=r.uniform(.25,.6); M.add('root',horn([(x,y,-.05),(x*1.6,y*1.6,h*.6),(x*1.6+b*.7,y*1.6+b*.3,h),(x*1.6+b*1.5,y*1.6+b*.6,h*.92)],.012,.03 if i%2 else .006,'linen' if i%2 else 'hay',7,4,flat=.4))
    return M
def snowy(name,m,sc,seed,flat,n):
    def f():
        M=rock(name,m,sc,seed,flat,n)(); r=R(seed)
        for i in range(5): a=i*1.3; d=sc*.5*(i>0); M.add('root',ball(sc*r.uniform(.5,.72),'snow',(*c2(a,d),sc*flat*(1.12-.1*i*(i>0)*.5)),scale=(1.15,1.05,.3),sub=2,noise_amt=sc*.08,noise_scale=1.6/sc,seed=i))
        return M
    return f
def snowpine(name,seed,h):
    def f():
        M=pine(name,seed,h)(); r=R(seed)
        for i in range(6):
            t=i/6; z=h*(.2+.75*t); w=h*.27*(1-t*.82); hh=h*.24*(1-t*.35)
            for k in range(6-i//2): a=k*TAU/(6-i//2)+i*.7; q=w*r.uniform(.5,.68); M.add('root',ball(w*.3,'snow',(*c2(a,q),z+hh*.27),(math.sin(a)*-34,math.cos(a)*34,0) if 0 else (0,0,0),(1.25,1.25,.42),sub=1,noise_amt=w*.05,noise_scale=2,seed=k))
        M.add('root',ball(h*.035,'snow',(0,.05,h*1.0),scale=(1,1,1.4),sub=2)); return M
    return f
def cairn():
    M=one('p_cairn',9,ao_dist=.5); r=R(9); z=0
    for i in range(7): q=.52-.06*i; M.add('root',ball(q,'stone' if i%2 else 'stone_d',(r.uniform(-.07,.07),r.uniform(-.07,.07),z+q*.36),(0,0,r.uniform(0,90)),(1.2,1,.42),sub=2,noise_amt=q*.12,noise_scale=2/q,seed=i,sharp=26)); z+=q*.62
    M.add('root',cyl(.035,.03,1.6,'wood_d',(.1,-.1,z+.4),(4,8,0),seg=6),*[prism([(0,0),(.5,-.04),(.7,-.2),(.45,-.16),(0,-.2)],.015,m,(.2,-.1,z+1.0-.22*k),(0,8,k*50),.002) for k,m in enumerate(('cloth_r','linen','cloth_b'))]); return M
def boat():
    M=one('p_boat',10,ao_dist=.8)
    for i in range(9):
        y=-1.9+i*.475; w=.72*math.cos((i-4)/4*1.25); M.add('root',*[box((.05,.5,.2),'plank' if (i+k)%2 else 'plank_d',(s*(w+.05*k),y,.2+.17*k),(0,s*16,s*-(i-4)*5.5),bevel=.012) for s in (-1,1) for k in range(3)],box((w*1.9+.1,.48,.05),'plank_d',(0,y,.12),bevel=.01))
    M.add('root',*[horn([(0,s*1.95,.1),(0,s*2.3,.5),(0,s*2.35,1.1 if s>0 else .75)],.09,.05,'plank_d',8,7) for s in (-1,1)],*[box((1.2,.24,.05),'plank',(0,y,.5),bevel=.01) for y in (-.8,.5)],cyl(.03,.03,2.2,'wood',(.4,0,.6),(80,0,14),seg=6),ball(.14,'bone',(0,2.42,1.2),scale=(.8,1.2,1),sub=2)); return M
def shells():
    M=one('p_shells',11); r=R(11)
    for i in range(6): a=i*1.05; x,y=c2(a,.12+.09*i); s=r.uniform(.08,.17); M.add('root',*[ball(s*.36,('cat_w','skin_w','copper' if 0 else 'linen')[i%3],(x+math.cos(b)*s*.7,y+math.sin(b)*s*.7,.03),scale=(1,1,.5),sub=1) for b in [k*.5-1 for k in range(5)]],ball(s*.5,('cat_w','skin_w','linen')[i%3],(x,y,.04),scale=(1,1,.6),sub=1))
    M.add('root',*[ball(.09,'cloth_r',(.4+math.cos(b)*.13*(k+1)/2,-.3+math.sin(b)*.13*(k+1)/2,.03),scale=(1,1,.5),sub=1) for b in [j*TAU/5 for j in range(5)] for k in (0,1,2)]); return M
def bonetree(name,seed,h):
    def f():
        M=one(name,seed,ao_dist=1.2); r=R(seed); ps=[]; tr=curve([(0,0,-.3),(.4,.1,h*.25),(-.4,.2,h*.5),(.35,-.1,h*.75),(1.0,.1,h)],18); ps.append(tube(tr,lerp_list([.42,.3,.22,.12,.03],18),'bone_d',9))
        for i in range(6): a=i*1.05; ps.append(horn([(*c2(a,.15),.45),(*c2(a,.6),.14),(*c2(a+.3,1.15),-.1)],.16,.03,'bone_d',8,6))
        for i in range(11): p=tr[5+i]; a=i*2.3; L=h*r.uniform(.14,.3); ps.append(horn([p,p+V((math.cos(a)*L*.5,math.sin(a)*L*.5,L*.1)),p+V((math.cos(a+.5)*L*.9,math.sin(a+.5)*L*.9,L*.6)),p+V((math.cos(a+1.4)*L*.8,math.sin(a+1.4)*L*.8,L*1.0))],.09,.014,'bone_d',9,6))
        M.add('root',blob(ps,.06,2,.45,noise_amt=.03,noise_scale=2.6)); M.add('root',*[ball(.075,'g_green',tuple(tr[k]+V((*c2(a,.2),0))),scale=(1,1,1.2),sub=1) for k,a in ((6,.5),(8,2.6),(10,4.4))]); return M
    return f
def candles():
    M=one('p_candles',12); r=R(12)
    for i in range(9): a=i*2.4; d=.09*math.sqrt(i)*1.7; h=r.uniform(.14,.5); x,y=c2(a,d); M.add('root',lathe([(0,-.05),(.075,-.05),(.06,.03),(.05,h),(.0,h-.01)],'linen',(x,y,0),seg=8),ball(.032,'g_yel',(x,y,h+.06),scale=(1,1,1.9),sub=1))
    M.add('root',lathe([(0,.02),(.55,.01),(.6,-.05)],'linen',seg=12,noise_amt=.05,noise_scale=4)); return M
def stonehand():
    M=one('p_hand',13,ao_dist=1.); M.add('root',blob([tube([(0,0,-.5),(.1,0,.8),(.05,.05,1.7)],[.55,.42,.4],'stone_b',10),ball(.62,'stone_b',(.05,.08,2.1),scale=(1.05,.55,1.1)),*[horn([(x,.08,2.5),(x*1.35,.2,3.2+q),(x*1.45,.55,3.65+q),(x*1.3,.95,3.8+q)],.19,.1,'stone_b',10,8) for x,q in ((-.42,-.15),(-.12,.12),(.2,.1),(.5,-.1))],horn([(.55,.1,1.9),(1.05,.3,2.3),(1.1,.6,2.8)],.2,.11,'stone_b',9,8)],.09,3,.4,noise_amt=.05,noise_scale=2.2),ball(.2,'g_green',(.05,.36,2.1),scale=(1.3,.5,.85),sub=2)); return M
# ---------- Святыни и места силы ----------
def runes(z,r0,m,n=6): return [box((.06,.02,.2),m,(*c2(k*TAU/n,r0),z),(0,(-14,16)[k%2],math.degrees(k*TAU/n)+90),bevel=.006) for k in range(n)]
def base(m='stone_d',r=1.,h=.24): return lathe([(0,-.1),(r,-.1),(r*.96,h*.6),(r*.8,h),(0,h)],m,seg=9,sharp=20,noise_amt=.04,noise_scale=2)
def luck():
    M=one('p_luck',14,ao_dist=.6); M.add('root',base(),lathe([(.34,.2),(.26,.4),(.22,.8),(.34,1.0),(.36,1.08),(0,1.08)],'stone',seg=8,sharp=20)); 
    for x,y,rx,rz,s in ((-.12,.02,14,20,.34),(.2,-.08,0,50,.26)): 
        M.add('root',box((s,s,s),'bone',(x,y,1.08+s*.5),(rx,0,rz),bevel=.05,segs=3),*[ball(s*.09,'g_red',(x+dx*s*.24,y+dy*s*.24,1.08+s*(1.0+.02)),scale=(1,1,.4),sub=1) for dx,dy in ((-1,-1),(1,1),(0,0),(1,-1),(-1,1))])
    M.add('root',*runes(.62,.25,'g_yel',5),*[ball(.05,'gold',(*c2(a,.5+.1*(i%3)),.27),scale=(1,1,.35),sub=1) for i,a in enumerate([k*.7 for k in range(9)])]); return M
def mount():
    M=one('p_mount',15,ao_dist=.8); M.add('root',base(r=1.3),*[lathe([(q,.1),(q*.85,h*.4),(q*.45,h*.8),(0,h)],'stone_g',(x,y,0),(rx,ry,0),seg=6,sharp=14,noise_amt=.05) for x,y,q,h,rx,ry in ((0,0,.62,2.3,2,0),(-.6,.1,.42,1.4,0,-9),(.55,-.1,.45,1.6,0,8),(.1,.5,.34,.9,-10,0))],*[ball(.24,'snow',(x,y,z),scale=(.8,.8,1),sub=2,noise_amt=.04) for x,y,z in ((.02,-.07,2.12),(-.77,.1,1.28))]); 
    M.add('root',*[prism([(-.03,-.3),(.03,-.1),(-.02,.05),(.035,.3),(-.02,.12),(0,-.08)],.05,'lava',(x,.42,z),(-18,0,0),.002) for x,z in ((-.15,1.0),(.12,1.35),(.02,.7),(.28,.8))],*runes(.17,1.08,'ember',9)); return M
def brand():
    M=one('p_brand',16,ao_dist=.7); M.add('root',base(r=1.15),ball(.62,'stone_d',(0,0,.62),scale=(1.1,.85,1),sub=3,noise_amt=.1,noise_scale=1.8,sharp=26),ball(.24,'bone',(0,.5,.86),scale=(.92,1.,.95),sub=3),box((.2,.15,.13),'bone',(0,.62,.66),bevel=.04),*[ball(.06,'g_red',(x,.7,.88),scale=(1,.5,1.1),sub=2) for x in (-.09,.09)])
    for a,h,rx in ((.6,1.7,-10),(2.5,1.9,12),(4.2,1.6,-6),(5.4,1.8,8)): x,y=c2(a,.42); M.add('root',*[p.moved(xf((x,y,.5),(rx,rx*.8,math.degrees(a)))) for p in (box((.11,.025,h),'steel',(0,0,h*.5-.1),bevel=.008),box((.36,.05,.05),'black_i',(0,0,h-.12),bevel=.012),cyl(.028,.028,.22,'leather',(0,0,h+.02),seg=7),ball(.05,'black_i',(0,0,h+.15),sub=2))])
    M.add('root',*runes(.2,.98,'g_red',7)); return M
def stall():
    M=one('p_stall',17,ao_dist=.8); M.add('root',box((2.6,.9,.12),'plank',(0,0,.86),bevel=.03),*[box((.12,.12,2.5),'wood_d',(x,y,1.2),bevel=.02) for x in (-1.25,1.25) for y in (-.4,.4)],box((2.5,.05,.78),'cloth_r',(0,.44,.46),bevel=.02),*[box((.3,.055,.7),'linen',(x,.45,.44),bevel=.01) for x in (-.9,-.3,.3,.9)])
    for i in range(6): x=-1.35+i*.54; M.add('root',box((.54,1.5,.05),['cloth_r','linen'][i%2],(x,.05,2.52),(18,0,0),bevel=.012),prism([(-.27,0),(.27,0),(0,-.26)],.03,['cloth_r','linen'][i%2],(x,.78,2.72) if 0 else (x,.77,2.3-.0),(0,0,0),.005))
    M.add('root',*lantern(-1.05,.52,1.95),*lantern(1.05,.52,1.95),*[lathe([(.2,0),(.24,.03),(.2,.07),(0,.07)],'gold',(x,.05,.92),seg=16) for x in (-.8,0,.8)]); return M
def mena():
    M=one('p_mena',18,ao_dist=.7); r=R(18); M.add('root',*[ball(.2,'stone_d',(*c2(k*.785,.72),.08),scale=(1.2,1,.8),sub=2,noise_amt=.04,seed=k) for k in range(8)],*[cyl(.07,.06,1.0,'char',(*c2(k*1.25,.3),.16),(80,0,math.degrees(k*1.25)+90),seg=7) for k in range(5)],*[ball(.13,'ember',(*c2(k*2.1,.25),.12),sub=1) for k in range(3)])
    M.add('root',lathe([(0,.3),(.4,.32),(.66,.55),(.72,.85),(.6,1.1),(.66,1.16),(.58,1.2),(.52,1.1),(.5,1.02),(0,1.02)],'black_i',seg=22),lathe([(0,.03),(.5,.02),(.52,0)],'g_vio',(0,0,1.03),seg=20),*[ball(.07+.03*(k%3),'g_vio',(*c2(k*1.4,.28),1.07),sub=1) for k in range(6)],*[torus(.12,.025,'iron',(s*.7,0,.95),(90,0,90),seg=12,rseg=5) for s in (-1,1)])
    M.add('root',*[cyl(.05,.04,2.7,'wood_d',(*c2(a,.62),1.2),(-math.sin(a)*-22,math.cos(a)*-22,0),seg=7) for a in (.5,2.6,4.7)],tube([(0,0,2.3),(0,0,1.75)],.02,'iron',5)); return M
def churok():
    """Чур: добрый межевой столб. Там, где он стоит, нечисть не ходит."""
    M=one('p_churok',19,ao_dist=.7); M.add('root',base('stone_w',1.1,.3),lathe([(.42,.1),(.4,.9),(.34,1.0),(.4,1.1),(.43,2.1),(.3,2.2),(.38,2.32),(.4,2.9),(.24,3.2),(0,3.35)],'wood_l',seg=14,noise_amt=.02,noise_scale=2,sharp=26))
    M.add('root',*[ball(.065,'g_yel',(s*.15,.36,2.68),scale=(1.3,.5,.8),sub=2) for s in (-1,1)],box((.1,.16,.3),'wood_l',(0,.4,2.55),(-8,0,0),bevel=.035),*[box((.26,.1,.07),'wood_d',(s*.16,.37,2.82),(0,s*-12,0),bevel=.025) for s in (-1,1)],prism([(-.32,0),(.32,0),(.24,-.6),(0,-.95),(-.24,-.6)],.16,'wood',(0,.36,2.42),(4,0,0),.05),*[horn([(s*.06,.46,2.42),(s*.22,.48,2.44),(s*.36,.42,2.36)],.05,.015,'wood_d',6,5) for s in (-1,1)])
    M.add('root',torus(.44,.05,'rope',(0,0,1.02),seg=18,rseg=6),*[box((.1,.02,.42),('cloth_r','linen','g_yel')[k%3] if k%3<2 else 'cloth_g',(*c2(k*.63,.47),.8),(0,(-5,5)[k%2],math.degrees(k*.63)+90),bevel=.006) for k in range(10)],*runes(1.55,.43,'g_yel',6),*lantern(.62,.1,1.9),box((.6,.07,.07),'wood_d',(.4,.05,2.24),bevel=.02),tube([(.62,.1,2.24),(.62,.1,2.18)],.014,'rope',5)); return M
def anvil():
    M=one('p_anvil',20,ao_dist=.5); M.add('root',cyl(.42,.38,.6,'bark',(0,0,.3),seg=14,bevel=.03,noise_amt=.03),prism([(-.3,0),(.3,0),(.2,.12),(.17,.24),(.36,.36),(.36,.5),(-.3,.5),(-.62,.44),(-.3,.34),(-.17,.24),(-.2,.12)],.32,'iron',(0,0,.6),(0,0,0),.025),*[p.moved(xf((.05,0,1.13),(0,84,30))) for p in (cyl(.03,.03,.7,'wood',(0,0,0),seg=7),box((.13,.13,.26),'steel',(0,0,.36),(90,0,0),bevel=.02))],*[ball(.03,'ember',(x,y,1.12),sub=1) for x,y in ((.1,.1),(-.12,.05),(.22,-.08))]); return M
def lore():
    """Камень умений: у него меняют очки на древе."""
    M=one('p_lore',21,ao_dist=.7); M.add('root',base(r=1.05),prism([(-.55,0),(.55,0),(.6,1.4),(.4,2.0),(0,2.25),(-.4,2.0),(-.6,1.4)],.36,'stone_b',(0,0,.15),(-6,0,0),.07,3,noise_amt=.03,noise_scale=3),tube([(0,.22,.5),(0,.3,1.1),(0,.36,1.75)],[.035]*3,'g_cyan',5),*[tube([(0,.27,z),(s*.2,.3,z+.2),(s*.34,.33,z+.42)],[.03,.025,.02],'g_cyan',5) for s in (-1,1) for z in (.62,1.0,1.3)],*[ball(.06,'g_white',(s*.34,.25+z*.07,z+.44),sub=1) for s in (-1,1) for z in (.62,1.0,1.3)],ball(.07,'g_white',(0,.36,1.8),sub=1)); return M
def grove():
    """Клеть помощника: дух, что пойдёт за артелью за гроши."""
    M=one('p_spiritcage',22,ao_dist=.6); M.add('root',base(r=.9),*[tube(curve([(*c2(a,.6),.2),(*c2(a,.75),1.0),(*c2(a,.4),1.7),(0,0,1.95)],10),[.03]*11,'black_i',5) for a in [k*TAU/8 for k in range(8)]],torus(.73,.035,'gold',(0,0,.95),seg=24,rseg=6),ball(.28,'g_blue',(0,0,.95),scale=(1,1,1.2),sub=2),torus(.12,.03,'gold',(0,0,2.08),(90,0,0),seg=12,rseg=5)); return M
def all_models(): return {
    'p_birch_a':birch('p_birch_a',31,8.5,['leaf_y','leaf','leaf_y']),'p_birch_b':birch('p_birch_b',32,6.5,['leaf','leaf','leaf_y']),'p_baba':baba,'p_hay':hay,'p_sunflower':sunflower,'p_kovyl':feather_grass,'p_fern_y':fern('p_fern_y','hay',33),'p_bush_y':bush('p_bush_y','leaf_y',34),
    'p_rock_s':snowy('p_rock_s','stone',1.6,41,.8,3),'p_cliff_n':snowy('p_cliff_n','stone_d',4.2,42,1.25,4),'p_pine_n':snowpine('p_pine_n',43,9.),'p_pine_m':snowpine('p_pine_m',44,6.),'p_cairn':cairn,
    'p_oak':broad('p_oak',51,15.,'bark',['leaf','leaf','moss'],1.15,True),'p_tree_l':broad('p_tree_l',52,7.5,'bark',['leaf','moss','leaf']),'p_tree_m':broad('p_tree_m',53,5.5,'bark',['leaf','leaf_y','moss'],1.1),'p_rock_l':rock('p_rock_l','stone_w',1.6,54),'p_cliff_l':rock('p_cliff_l','stone_w',4.2,55,1.15,4),'p_boat':boat,'p_shells':shells,
    'p_bonetree_a':bonetree('p_bonetree_a',61,8.),'p_bonetree_b':bonetree('p_bonetree_b',62,5.5),'p_candles':candles,'p_hand':stonehand,
    'p_luck':luck,'p_mount':mount,'p_brand':brand,'p_stall':stall,'p_mena':mena,'p_churok':churok,'p_anvil':anvil,'p_lore':lore,'p_spiritcage':grove}
