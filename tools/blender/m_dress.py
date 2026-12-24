"""Мелкое убранство земель: то, что лежит под ногами и торчит у тропы."""
from lib import *
import palette
R=random.Random
def one(name,seed=1,**k): return Model(name,seed=seed,**k)
def c2(a,d): return math.cos(a)*d,math.sin(a)*d
def lily():
    M=one('p_lily',3); r=R(3)
    for i in range(6):
        x,y=c2(i*1.13,.25+.17*i); q=r.uniform(.2,.4); M.add('root',lathe([(q*.1,.03),(q*.7,.02),(q,.05),(q*.95,.02),(q*.5,-.01),(0,-.01)],'moss_t',(x,y,0),(0,0,r.uniform(0,360)),seg=14,arc=318))
    for x,y,s in ((.3,.1,1.),(-.5,.45,.75)):
        for k in range(9): a=k*.698; M.add('root',ball(.11*s,'mush_c' if k%3==0 else 'cat_w',(x+math.cos(a)*.1*s,y+math.sin(a)*.1*s,.1*s),(0,-52,math.degrees(a)),(1.35,.55,.28),sub=1))
        M.add('root',ball(.05*s,'g_yel',(x,y,.13*s),sub=1))
    return M
def stump(name,b,top,seed,glow=None,cap=None):
    def f():
        M=one(name,seed); r=R(seed); M.add('root',lathe([(0,-.1),(.62,-.1),(.5,.12),(.42,.4),(.44,.62),(.4,.66),(0,.64)],b,seg=14,noise_amt=.09,noise_scale=2.6),lathe([(.36,.655),(.3,.67),(0,.665)],top,seg=14),*[horn([(*c2(a,.32),.3),(*c2(a+.1,.72),.1),(*c2(a+.25,1.15),-.12)],.16,.04,b,7,6) for a in [k*1.05+r.random()*.4 for k in range(6)]],horn([(.3,0,.5),(.42,.05,.85),(.36,.1,1.15)],.1,.02,b,5,5))
        if glow: M.add('root',*[box((.05,.02,.34),glow,(*c2(a,.44),.33),(r.uniform(-12,12),0,math.degrees(a)+90),bevel=.008) for a in [k*.9 for k in range(7)]])
        if cap: M.add('root',*[lathe([(0,s*.6),(s*.6,s*.45),(s,0),(s*.4,.01),(0,.02)],cap,(*c2(a,.45),z),(0,24,math.degrees(a)),seg=10) for a,z,s in ((.4,.42,.14),(.9,.28,.18),(1.3,.5,.11),(3.6,.35,.16),(4.0,.5,.1))])
        return M
    return f
def snag(name,b,seed,moss=None):
    def f():
        M=one(name,seed); r=R(seed); tr=curve([(-1.3,.1,-.15),(-.5,0,.45),(.4,.1,.55),(1.2,-.2,1.05)],14); ps=[tube(tr,lerp_list([.24,.19,.15,.05],14),b,8)]
        for i in range(5): a=(-1)**i*r.uniform(.35,.9); p=tr[4+i*2]; h=.35+r.random()*.5; ps.append(horn([p,p+V((.12,math.sin(a)*.45,h*.45)),p+V((.05,math.sin(a)*.8,h)),p+V((.3,math.sin(a)*1.05,h*1.5))],.085,.012,b,8,6))
        M.add('root',*ps)
        if moss: M.add('root',*[ball(.2,moss,(x,.03,.52),scale=(1.5,1.1,.42),sub=2,noise_amt=.07,noise_scale=5,seed=k) for k,x in enumerate((-.55,.05,.5))])
        return M
    return f
def skullpole():
    M=one('p_skullpole',5); M.add('root',cyl(.075,.055,2.1,'wood_d',(0,0,.95),(4,3,0),seg=7,bevel=.02,noise_amt=.03),cyl(.03,.03,.9,'wood_d',(.02,-.1,1.45),(0,90,14),seg=6),*[tube([(x,-.1,1.45+x*.2),(x*1.08,-.12,1.1),(x*1.02,-.1,.86)],[.014,.014,.014],'rope',4) for x in (-.36,.38)],*[box((.13,.02,.26),'cloth_r',(x*1.03,-.1,.76),(0,r,0),bevel=.008) for x,r in ((-.36,8),(.38,-10))])
    M.add('root',ball(.21,'bone',(.0,-.1,2.12),scale=(.92,1.1,.95),sub=3),box((.2,.17,.13),'bone',(0,-.02-.02+.12,1.93),bevel=.04),*[ball(.062,'g_red',(x,.1,2.12),scale=(1,.5,1.1),sub=2) for x in (-.085,.085)],*[box((.03,.03,.05),'teeth',(x,.13,1.87),bevel=.006) for x in (-.06,-.02,.02,.06)],*[horn([(s*.14,-.12,2.24),(s*.38,-.16,2.36),(s*.42,-.1,2.66)],.06,.008,'bone_d',8,6) for s in (-1,1)]); return M
def fence(name,w,cap,seed):
    def f():
        M=one(name,seed); r=R(seed)
        for i in range(7):
            x=-1.5+i*.5; h=r.uniform(.8,1.25)*(1 if i not in (2,5) else .55); M.add('root',cyl(.05,.035,h,w,(x,0,h/2-.08),(r.uniform(-9,9),r.uniform(-9,9),0),seg=6,bevel=.012))
            if cap and i in (1,4): M.add('root',ball(.13,cap,(x,0,h),scale=(1,1,1.1),sub=2))
        for k in range(5): z=.16+k*.15; M.add('root',tube([(-1.62+j*.25,(.06 if (j+k)%2 else -.06),z+r.uniform(-.02,.02)) for j in range(13 if k<3 else 8)],[.03]*(13 if k<3 else 8),w,5))
        return M
    return f
def gemrock():
    M=one('p_gemrock',8); r=R(8); M.add('root',ball(.62,'stone_g',(0,0,.22),scale=(1.2,1,.75),sub=3,noise_amt=.16,noise_scale=1.8,sharp=30))
    for i in range(9): a=i*.72; t=r.uniform(15,60); d=.3+.3*t/60; x,y=c2(a,d); h=r.uniform(.2,.46); M.add('root',lathe([(.05,0),(.075,.1),(.06,h*.75),(0,h)],('malach','malach_l','g_yel')[i%3 if i%4 else 0],(x,y,.52-t*.005),(-math.sin(a)*t,math.cos(a)*t,0),seg=6,sharp=12))
    return M
def tools():
    M=one('p_tools',9); M.add('root',box((.9,.55,.5),'plank',(0,0,.25),(0,0,8),bevel=.03),box((.96,.6,.06),'plank_d',(.0,.02,.53),(0,3,8),bevel=.015),*[box((.05,.6,.54),'iron_d',(x,0,.26),(0,0,8),bevel=.01) for x in (-.36,.36)],cyl(.03,.03,1.15,'wood',(.62,-.05,.55),(0,-18,10),seg=7),horn([(.42,-.05,1.0),(.8,-.05,1.18),(1.2,-.05,1.0)],.045,.012,'iron',9,6),cyl(.16,.13,.24,'iron',(-.72,.25,.12),seg=12),lathe([(.0,.62),(.12,.6),(.12,.86),(.05,.92),(0,.92)],'g_yel',(-.1,.05,-.03),seg=8),torus(.1,.012,'iron_d',(-.1,.05,.96),(90,0,0),seg=12,rseg=5)); return M
def lavarock():
    M=one('p_lavarock',10); r=R(10); M.add('root',ball(.6,'ember',(0,0,.12),scale=(1.1,1,.7),sub=2))
    for i in range(26): a=i*2.4; e=.02+1.4*(i/26)**.8; x,y=c2(a,math.cos(e)*.58); q=r.uniform(.2,.32); M.add('root',ball(q,'coal',(x*1.1,y,.14+math.sin(e)*.4),(r.uniform(0,360),r.uniform(0,360),0),(1.1,.9,.7),sub=1,jit=.03,seed=i,sharp=20))
    return M
def swords():
    M=one('p_swords',11); r=R(11)
    for x,y,rx,ry,h in ((0,0,6,-8,1.5),(.75,.3,-12,14,1.25),(-.6,.5,10,18,1.35),(.2,-.65,-20,-6,1.1)):
        X=xf((x,y,0),(rx,ry,r.uniform(0,90))); M.add('root',*[p.moved(X) for p in (box((.1,.025,h),'steel',(0,0,h/2-.2),bevel=.008),box((.34,.05,.05),'gold',(0,0,h-.2),bevel=.015),cyl(.025,.025,.2,'leather',(0,0,h-.07),seg=7),ball(.045,'gold',(0,0,h+.05),sub=2))])
    M.add('root',lathe([(0,.03),(.34,.03),(.36,.0),(.3,-.02),(0,-.02)],'cloth_b',(-.1,-.35,.42),(62,0,20),seg=20),lathe([(0,.06),(.09,.045),(.11,.02),(0,.02)],'iron',(-.1,-.37,.44),(62,0,20),seg=12),ball(.8,'snow',(0,0,-.35),scale=(1.5,1.3,.62),sub=2,noise_amt=.08,noise_scale=2)); return M
def icetree():
    M=one('p_icetree',12); r=R(12); ps=[]; tr=curve([(0,0,-.2),(.1,.1,1.2),(-.15,0,2.4),(.1,-.1,3.6)],14); ps.append(tube(tr,lerp_list([.3,.2,.13,.04],14),'stone_b',8)); tips=[]
    for i in range(10): p=tr[4+i]; a=i*2.2; L=1.5-.08*i; q=p+V((math.cos(a)*L*.5,math.sin(a)*L*.5,.12)); e=p+V((math.cos(a+.5)*L,math.sin(a+.5)*L,.62)); ps.append(horn([p,q,e,e+V((math.cos(a+1.3)*.35,math.sin(a+1.3)*.35,.35))],.075,.01,'stone_b',10,7)); tips+=[(p+q)/2,q,e]
    M.add('root',*ps); M.add('root',*[lathe([(.0,.0),(.035,-.03),(.02,-h*.6),(0,-h)],'ice',(t.x,t.y,t.z),seg=5,sharp=20) for t in tips for h in (r.uniform(.2,.55),)]); return M
def totem(name,w,glow,seed):
    def f():
        M=one(name,seed); r=R(seed); M.add('root',lathe([(0,-.3),(.3,-.3),(.29,.5),(.25,.56),(.29,.64),(.3,1.35),(.24,1.42),(.3,1.5),(.31,2.05),(.2,2.3),(0,2.42)],w,seg=9,noise_amt=.03,noise_scale=3,sharp=28))
        for z,s in ((1.82,1.),(1.05,.8)): M.add('root',*[ball(.055*s,glow,(x*s,.28,z),scale=(1.25,.5,.8),sub=2) for x in (-.12,.12)],box((.08*s,.14,.26*s),w,(0,.31,z-.1*s),(-10,0,0),bevel=.03),box((.42*s,.09,.07*s),w,(0,.29,z+.12*s),(0,0,0),bevel=.025),box((.24*s,.04,.05*s),'char',(0,.29,z-.29*s),bevel=.012))
        M.add('root',torus(.31,.035,'rope',(0,0,.6),seg=16,rseg=5),*[box((.09,.02,.3),('cloth_r','linen')[k%2],(*c2(k*.8,.33),.42),(r.uniform(-6,6),0,math.degrees(k*.8)+90),bevel=.006) for k in range(6)]); return M
    return f
def pumpkins():
    M=one('p_pumpkins',14)
    for x,y,s in ((0,0,.34),(.55,.2,.24),(.15,.55,.2)): M.add('root',*[ball(s*.62,'copper' if 0 else 'hay',(x+math.cos(a)*s*.45,y+math.sin(a)*s*.45,s*.6),scale=(1,1,1.05),sub=2) for a in [k*.785 for k in range(8)]],horn([(x,y,s*1.1),(x+.03,y,s*1.4),(x+.12,y+.03,s*1.5)],.04,.018,'moss',5,5))
    M.add('root',tube(curve([(0,0,.35),(-.3,.3,.06),(-.1,.8,.04),(.5,.8,.05)],10),[.018]*11,'moss',4),*[ball(.14,'leaf',(x,y,.1),(20,10,a),(1,.8,.16),sub=1) for x,y,a in ((-.35,.3,0),(-.1,.85,50),(.45,.75,120))]); return M
def all_models(): return {'p_lily':lily,'p_stump_t':stump('p_stump_t','bark_t','stump_in',21,cap='mush_c'),'p_stump_c':stump('p_stump_c','char','char',22,glow='ember'),'p_stump_g':stump('p_stump_g','bark','stump_in',23,cap='cloth_r'),'p_snag_t':snag('p_snag_t','bark_t',24,'moss_t'),'p_snag_c':snag('p_snag_c','char',25),'p_skullpole':skullpole,'p_fence':fence('p_fence','wood_d','bone',26),'p_gemrock':gemrock,'p_tools':tools,'p_lavarock':lavarock,'p_swords':swords,'p_icetree':icetree,'p_totem_t':totem('p_totem_t','bark_t','g_cyan',27),'p_totem_c':totem('p_totem_c','char','ember',28),'p_totem_k':totem('p_totem_k','stone_b','g_vio',29),'p_pumpkins':pumpkins}
