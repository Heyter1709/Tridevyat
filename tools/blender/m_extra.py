# Предметы второй волны: станы, погосты, чудеса, вещи для новых дел.
from lib import *
import palette
from m_props import one, small
S=math.sin; C=math.cos; R=random.Random
def ring(n,r,a0=0): return [(C(a0+i*2*PI/n)*r,S(a0+i*2*PI/n)*r,a0+i*2*PI/n) for i in range(n)]
def rune(at,rot,k,s=.1,m='g_cyan'):
    seg={0:[((0,-1),(0,1)),((0,1),(.6,.4)),((0,.2),(.6,-.4))],1:[((-.5,-1),(0,1)),((0,1),(.5,-1)),((-.3,-.2),(.3,-.2))],2:[((0,-1),(0,1)),((-.6,.5),(.6,.5)),((-.5,-.4),(.5,.1))],3:[((-.5,-.8),(.5,.8)),((.5,-.8),(-.5,.8)),((0,-1),(0,-.2))]}[k%4]
    out=[]
    for a,b in seg:
        L=math.hypot(b[0]-a[0],b[1]-a[1])*s; an=math.degrees(math.atan2(b[0]-a[0],b[1]-a[1])); p=box((s*.22,s*.28,L),m,((a[0]+b[0])*.5*s,0,(a[1]+b[1])*.5*s),(0,an,0),bevel=.004,segs=1); out.append(p.moved(xf(at,rot)))
    return out
def tent():
    M=one('p_tent',5,ao_dist=1.2); r=R(4); ps=[]
    M.add('root',lathe([(1.95,0),(1.9,.35),(1.62,1.0),(1.1,1.9),(.55,2.55),(.12,2.95),(.0,3.0)],'linen',(0,0,0),(0,0,112),seg=26,arc=316,noise_amt=.07,noise_scale=1.4,sharp=70))
    M.add('root',lathe([(1.86,.02),(1.56,1.0),(1.05,1.88),(.5,2.5),(.1,2.86)],'cloth_k',(0,0,0),(0,0,112),seg=20,arc=316,sharp=70))
    for i in range(7):
        a=PI*.5+.62+i*(2*PI-1.24)/6; M.add('root',tube([(C(a)*2.02,S(a)*2.02,0),(C(a)*1.68,S(a)*1.68,.98),(C(a)*1.13,S(a)*1.13,1.92),(C(a)*.55,S(a)*.55,2.62),(C(a)*.0,S(a)*.0,3.1)],.035,'cloth_r',6))
        M.add('root',tube([(C(a)*1.8,S(a)*1.8,.6),(C(a)*2.5,S(a)*2.5,.02)],.012,'rope',5),cyl(.03,.045,.28,'wood_d',(C(a)*2.5,S(a)*2.5,.06),(S(a)*22,-C(a)*22,0),seg=7))
    for s in (-1,1): M.add('root',prism([(0,0),(s*.62,0),(s*.5,.9),(s*.12,2.0)],.03,'cloth_r',(s*.42,1.72,.02),(-28,0,s*-34),.006,noise_amt=.05,noise_scale=2))
    for i in range(4): a=i*PI/2+.3; M.add('root',tube([(C(a)*.1,S(a)*.1,2.7),(-C(a)*.28,-S(a)*.28,3.45)],[.05,.03],'wood_d',7))
    M.add('root',torus(.13,.035,'rope',(0,0,2.98),seg=12,rseg=6),blob([ball(.8,'hay',(0,-.3,.05),scale=(1.3,1.1,.22))],.09,2,.4),lathe([(0,0),(.2,.02),(.22,.3),(.14,.34)],'copper',(-.9,.9,0),seg=14)); return M
def banner():
    M=one('p_banner',3,ao_dist=.6); M.add('root',cyl(.07,.045,4.3,'wood_d',(0,0,2.15),seg=9,rings=6,noise_amt=.012),cyl(.035,.03,1.3,'wood_d',(0,.05,3.95),(0,90,0),seg=8),lathe([(0,0),(.05,.05),(.09,.16),(.03,.36),(0,.46)],'iron',(0,0,4.25),seg=6,sharp=12))
    for i in range(5): a=i*1.26; M.add('root',ball(.2,'stone_w',(C(a)*.22,S(a)*.22,.02),sub=1,noise_amt=.05,seed=i))
    n=9
    for k,(m,w,o) in enumerate((('cloth_r',.56,0),('linen',.3,.022))):
        poly=[(-w,0),(w,0)]+[(w*(1-.04*i),-2.2*i/n) for i in range(1,n+1)]+[(w*.45,-2.0),(0,-2.55 if k==0 else -1.9),(-w*.45,-2.0)]+[(-w*(1-.04*i),-2.2*i/n) for i in range(n,0,-1)]
        M.add('root',prism(poly if k==0 else [(x*.9,z*.72-.18) for x,z in [(-.42,-1.75),(-.5,-.55),(-.24,-1.05),(0,-.35),(.24,-1.05),(.5,-.55),(.42,-1.75)]],.02,m,(0,.09+o,3.9),(0,0,0),.004,1,noise_amt=.05,noise_scale=1.3))
    M.add('root',skullp(0,.12,4.0,.15)); return M
def skullp(x,y,z,r): return merge([ball(r,'bone',(x,y,z),scale=(.92,1.05,1),sub=2),ball(r*.6,'bone',(x,y+r*.55,z-r*.55),scale=(1,.8,.8),sub=2),*[ball(r*.28,'char',(x+s*r*.4,y+r*.86,z-r*.05),sub=1) for s in (-1,1)]])
def grave_a():
    M=one('p_grave_a',7); M.add('root',blob([ball(.62,'moss',(0,.55,-.05),scale=(.72,1.35,.36)),ball(.35,'moss',(.1,1.0,-.02),scale=(1,1,.4))],.07,3,.4,noise_amt=.06,noise_scale=3))
    M.add('root',box((.2,.14,1.35),'plank_d',(0,0,.62),(3,2,0),bevel=.03,cuts=1,noise_amt=.02),*[box((.52,.05,.24),'plank',(s*.17,0,1.36),(0,s*42,0),bevel=.015,noise_amt=.01) for s in (-1,1)],box((.12,.02,.3),'wood_l',(0,.085,.95),bevel=.01),*rune((0,.1,.95),(0,0,0),1,.09,'char'))
    M.add('root',lathe([(.05,0),(.07,.05),(.06,.12),(.0,.13)],'g_green',(.24,.25,.1),seg=8),cyl(.05,.05,.1,'iron',(.24,.25,.06),seg=8)); return M
def grave_b():
    M=one('p_grave_b',9); M.add('root',prism([(-.42,-.1),(.42,-.1),(.44,.75),(.3,1.08),(0,1.2),(-.3,1.08),(-.44,.75)],.2,'stone',(0,0,0),(-9,4,0),.05,3,noise_amt=.035,noise_scale=4),*rune((.0,.13,.78),(-9,4,0),0,.13,'stone_d'),*rune((-.02,.09,.45),(-9,4,0),2,.1,'stone_d'))
    M.add('root',*[ball(.17,'moss',(x,y,z),scale=(1.2,1,.5),sub=2,noise_amt=.04,seed=i) for i,(x,y,z) in enumerate(((-.3,.05,.03),(.32,.1,.02),(-.2,.0,1.08),(.1,.35,.0)))],blob([ball(.5,'moss',(0,.6,-.06),scale=(.8,1.3,.3))],.07,2,.4)); return M
def menhir():
    M=one('p_menhir',11,ao_dist=1.); M.add('root',box((.95,.62,2.7),'stone_d',(0,0,1.15),(0,3,0),bevel=.16,segs=3,cuts=3,noise_amt=.13,noise_scale=1.5,taper=.68,sharp=34))
    M.add('root',*rune((0,.35,1.75),(-4,3,0),0,.2),*rune((.02,.37,1.2),(-3,3,0),1,.2),*rune((-.02,.38,.68),(-2,3,0),3,.17),*[ball(.24,'moss_t',(x,y,z),scale=(1.3,1,.45),sub=2,noise_amt=.06,seed=i) for i,(x,y,z) in enumerate(((.1,.0,2.42),(-.42,.2,.02),(.45,.15,.03)))]); return M
def giant():
    # Голова богатыря, вросшая в землю
    M=one('p_giant',13,ao_dist=2.2,edge=.5); st='stone_w'
    M.add('root',blob([ball(2.3,st,(0,0,1.9),scale=(.95,1,1.15)),ball(1.2,st,(0,1.35,1.0),scale=(1.05,.9,.8)),ball(.55,st,(0,2.35,1.85),scale=(.62,.9,1.25)),ball(.42,st,(0,2.6,1.35),scale=(1.0,.8,.7)),ball(.7,st,(-1.15,1.45,1.3)),ball(.7,st,(1.15,1.45,1.3)),tube([(-1.45,1.55,2.75),(-.75,2.1,2.85),(-.12,2.15,2.62)],.3,st,8),tube([(1.45,1.55,2.75),(.75,2.1,2.85),(.12,2.15,2.62)],.3,st,8)],.14,3,.42,noise_amt=.12,noise_scale=.9,sharp=52))
    for s in (-1,1): M.add('root',ball(.33,'char',(s*.78,1.98,2.28),scale=(1.2,.6,.62),sub=2),ball(.15,'g_cyan',(s*.78,2.12,2.27),sub=2))
    M.add('root',*[horn([(x,2.0-abs(x)*.25,.95),(x*1.25,2.55-abs(x)*.2,.45),(x*1.45,2.9-abs(x)*.3,-.25)],.34-.05*abs(x),.08,'moss' if i%3==1 else 'stone',9,8) for i,x in enumerate((-1.25,-.85,-.42,0,.42,.85,1.25))])
    M.add('root',*[horn([(s*.1,2.55,1.05),(s*.7,2.5,.85),(s*1.5,2.2,.55),(s*2.0,1.9,.9)],.26,.05,'stone',10,8) for s in (-1,1)])
    M.add('root',lathe([(2.42,2.95),(2.5,3.1),(2.42,3.3),(2.25,3.75),(1.7,4.6),(.85,5.35),(.28,5.85),(.2,6.3),(0,6.9)],'rust',(0,-.1,0),seg=28,noise_amt=.06,noise_scale=1.2),torus(2.45,.16,'iron',(0,-.1,3.08),seg=30,rseg=8),box((.42,.3,1.5),'iron',(0,2.35,2.62),(6,0,0),bevel=.06),*[ball(.13,'gold',(C(a)*2.5,S(a)*2.5-.1,3.1),sub=1) for a in [i*PI/7 for i in range(14)]])
    M.add('root',*[ball(r_,'moss',p,scale=(1.3,1.2,.4),sub=2,noise_amt=.2,noise_scale=1.,seed=i) for i,(p,r_) in enumerate((((-1.9,.8,.1),1.),((1.9,.6,.0),1.1),((.6,-2.,.1),1.2),((-1.0,-.4,4.85),.7),((1.9,.9,3.4),.5)))]); return M
def mill():
    M=one('p_mill',15,ao_dist=2.4); r=R(6)
    M.add('root',lathe([(2.35,-.3),(2.3,.9),(2.1,1.2)],'stone_w',seg=18,noise_amt=.12,noise_scale=1.2,sharp=30))
    for i in range(16): a=i*PI/8; M.add('root',box((.84,.12,5.4),'plank' if i%3 else 'plank_d',(C(a)*1.72,S(a)*1.72,3.7),(-S(a)*0+C(0)*0,0,math.degrees(a)+90),bevel=.02,noise_amt=.02).moved(Matrix.Identity(4)))
    M.add('root',*[torus(1.95-.0*k,.09,'wood_d',(0,0,1.3+2.3*k),seg=16,rseg=6) for k in range(3)])
    M.add('root',lathe([(2.35,6.2),(2.2,6.35),(1.2,7.5),(.25,8.5),(0,8.8)],'hay',seg=18,noise_amt=.14,noise_scale=1.6),cyl(.16,.13,1.7,'wood_d',(0,2.1,6.0),(90,0,0),seg=10),box((.95,.2,1.9),'wood_d',(0,1.78,2.1),bevel=.04),box((.75,.1,1.7),'char',(0,1.86,2.05),bevel=.02),box((.6,.12,.6),'g_win',(.0,1.8,4.6),bevel=.02),box((.08,.16,.66),'wood_d',(0,1.84,4.6)),box((.66,.16,.08),'wood_d',(0,1.84,4.6)))
    for i in range(4):
        a=i*90+22; q=[box((.14,.12,4.2),'wood_d',(0,2.95,2.2),bevel=.02)]
        for k in range(8):
            if r.random()<.82: q.append(box((1.0,.05,.09),'plank',(.45,2.97,.9+.42*k),bevel=.01))
        if i!=1: q.append(prism([(0,.8),(.95,.8),(.9,3.9 if i else 2.3),(0,4.1)],.02,'linen',(0,2.92,0),(0,0,0),.004,1,noise_amt=.08,noise_scale=1.4))
        Mx=Matrix.Translation(V((0,0,6.0)))@Matrix.Rotation(math.radians(a),4,'Y'); M.add('root',*[p.moved(Mx) for p in q])
    return M
def cage():
    M=one('p_cage',17); J=M.joint('lid',(-.75,.8,.2)); 
    M.add('root',box((1.8,1.8,.16),'plank_d',(0,0,.08),bevel=.04,cuts=1,noise_amt=.02),box((1.8,1.8,.14),'plank_d',(0,0,2.4),bevel=.04,cuts=1,noise_amt=.02),*[cyl(.07,.07,2.3,'iron_d',(x,y,1.2),seg=8) for x in (-.8,.8) for y in (-.8,.8)])
    M.add('root',*[cyl(.032,.032,2.25,'iron',(x,-.8,1.22),seg=7) for x in (-.5,-.17,.17,.5)],*[cyl(.032,.032,2.25,'iron',(s*.8,y,1.22),seg=7) for s in (-1,1) for y in (-.5,-.17,.17,.5)],torus(.16,.04,'iron',(0,0,2.6),(90,0,0),seg=14,rseg=6),*[horn([(x,y,2.45),(x*1.15,y*1.15,2.75),(x*1.1,y*1.1,2.95)],.07,.01,'iron_d',6,6) for x in (-.8,.8) for y in (-.8,.8)])
    M.add(J,*[cyl(.032,.032,2.1,'iron',(x,.8,1.25),seg=7) for x in (-.6,-.3,0,.3,.6)],box((1.45,.07,.09),'iron_d',(0,.8,.35),bevel=.015),box((1.45,.07,.09),'iron_d',(0,.8,2.1),bevel=.015),box((.24,.14,.28),'gold',(.55,.88,1.2),bevel=.04),torus(.08,.022,'iron',(.55,.88,1.38),(90,0,0),seg=12,rseg=6)); return M
def pech():
    M=one('p_pech',19,ao_dist=1.2); w='snow'
    M.add('root',*[tube(curve([(s*.95,-1.75,.16),(s*.95,1.2,.12),(s*.95,1.9,.2),(s*.95,2.25,.62)],14),.09,'wood_r',8) for s in (-1,1)],*[box((2.1,.16,.14),'wood_d',(0,y,.3),bevel=.03) for y in (-1.3,0,1.2)])
    M.add('root',blob([box((2.0,2.7,1.3),w,(0,-.1,1.0),bevel=.1),box((1.9,1.3,.75),w,(0,-.75,1.9),bevel=.12),box((.8,.8,1.6),w,(0,-.95,2.9),bevel=.08)],.07,4,.35,sharp=50),box((.95,.95,.16),'cloth_r',(0,-.95,3.72),bevel=.03),box((2.06,2.76,.1),'wood_r',(0,-.1,1.62),bevel=.03))
    M.add('root',*prch(0,1.27,.98),*[box((.24,.03,.24),'cloth_b' if (i+j)%2 else 'cloth_r',(s*1.01,-1.1+.62*i,.72+.42*j),(0,0,90),bevel=.02) for s in (-1,1) for i in range(4) for j in range(2)])
    M.add('root',blob([ball(.8,'cloth_r',(0,.35,1.75),scale=(1.05,.85,.24))],.07,2,.4),ball(.3,'linen',(-.55,.2,1.85),scale=(1.2,.8,.5),sub=2),*[cyl(.1,.1,.75,'wood',(s*1.18,-.4+.1*k,.52+.2*k),(90,0,0),seg=9) for s in (-1,1) for k in range(2)]); return M
def prch(x,y,z):
    arc=[(C(a)*.46,S(a)*.5) for a in [i*PI/10 for i in range(11)]]; return [prism([(-.46,-.42)]+list(reversed(arc))+[(.46,-.42)],.1,'char',(x,y,z),bevel=.01),prism([(-.34,-.4),(.34,-.4),(.26,.02),(.1,.2),(-.05,.05),(-.2,.24)],.08,'fire',(x,y+.03,z),bevel=.01),tube([(-.5,y+.05,z-.42),(-.5,y+.05,z)]+[(C(PI-a)*.5,y+.05,z+S(a)*.54) for a in [i*PI/10 for i in range(11)]]+[(.5,y+.05,z-.42)],.07,'cloth_b',7)]
def star():
    M=one('p_star',21); M.add('root',ball(.75,'stone_b',(0,0,.35),scale=(1.1,1,.85),sub=3,noise_amt=.2,noise_scale=1.6,sharp=26),*[lathe([(.02,0),(.17,.1),(.13,.6),(0,.95)],'g_blue' if i%2 else 'g_white',(C(a)*.38,S(a)*.38,.55),(-S(a)*38,C(a)*38,a*50),seg=5,sharp=10) for i,a in enumerate([k*1.05 for k in range(6)])],lathe([(.02,0),(.24,.12),(.17,.8),(0,1.25)],'g_blue',(0,0,.7),seg=6,sharp=10)); return M
def seal():
    M=one('p_seal',23); M.add('root',lathe([(0,.0),(1.7,.0),(1.72,.16),(1.55,.24),(1.5,.2),(1.1,.2),(1.05,.28),(0,.28)],'stone_d',seg=30,noise_amt=.02,noise_scale=2),torus(1.3,.045,'g_yel',(0,0,.2),seg=36,rseg=6))
    for i,(x,y,a) in enumerate(ring(8,1.3)): M.add('root',*rune((x,y,.24),(-90,0,math.degrees(a)-90),i,.13,'g_yel'))
    M.add('root',lathe([(.42,.25),(.34,.4),(.26,.9),(.4,1.1),(.42,1.2),(0,1.2)],'stone_w',seg=8,sharp=20),ball(.26,'g_yel',(0,0,1.5),sub=2),torus(.36,.03,'gold',(0,0,1.5),(20,15,0),seg=22,rseg=6),torus(.36,.03,'gold',(0,0,1.5),(80,30,0),seg=22,rseg=6)); return M
def brazier():
    M=one('p_brazier',25); M.add('root',lathe([(.05,.85),(.4,.92),(.72,1.15),(.8,1.38),(.72,1.4),(.6,1.2),(.0,1.1)],'iron_d',seg=22),torus(.78,.05,'copper',(0,0,1.36),seg=26,rseg=6),*[horn([(C(a)*.3,S(a)*.3,1.0),(C(a)*.75,S(a)*.75,.55),(C(a)*.62,S(a)*.62,.15),(C(a)*.9,S(a)*.9,.0)],.07,.04,'iron',9,7) for _,_,a in ring(3,1)],*[ball(.17,'coal' if i%2 else 'ember',(C(i*1.1)*.36,S(i*1.1)*.36,1.24),sub=1,noise_amt=.05,seed=i) for i in range(6)],lathe([(.9,0),(.95,.06),(.8,.12),(0,.12)],'stone_d',seg=18)); return M
def ringg():
    M=one('p_ring',27); M.add('root',torus(2.3,.16,'wood_r',(0,0,0),(90,0,0),seg=36,rseg=8),torus(2.12,.05,'g_yel',(0,0,0),(90,0,0),seg=36,rseg=6),torus(2.48,.05,'gold',(0,0,0),(90,0,0),seg=36,rseg=6))
    for i,(x,y,a) in enumerate(ring(8,2.32)): M.add('root',ball(.2,'gold' if i%2 else 'cloth_r',(x,0,y),scale=(1,1.1,1),sub=2)); 
    M.add('root',*[prism([(-.09,0),(.09,0),(.11,-.9),(0,-1.15-.2*i),(-.11,-.9)],.015,'cloth_r' if i%2 else 'cloth_b',(-.5+i*.33,0,-2.4),(0,0,0),.004,1,noise_amt=.04,noise_scale=2) for i in range(4)]); return M
def target():
    M=one('p_target',29); M.add('root',*[cyl(.05,.05,2.1,'wood_d',(s*.5,-.15,.95),(-9,s*7,0),seg=8) for s in (-1,1)],cyl(.05,.05,2.2,'wood_d',(0,-.75,.9),(26,0,0),seg=8),*[cyl(r_,r_,.1+.02*i,m,(0,0,1.45),(-84,0,0),seg=26,bevel=.01) for i,(r_,m) in enumerate(((.72,'hay'),(.6,'cloth_r'),(.44,'linen'),(.28,'cloth_r'),(.12,'gold')))],torus(.72,.06,'rope',(0,0,1.45),(-84,0,0),seg=26,rseg=6)); return M
def dummy():
    M=one('h_dummy',31); M.joint('torso',(0,0,.7)); M.add('root',cyl(.07,.06,1.0,'wood_d',(0,0,.4),seg=8),*[box((.9,.12,.1),'wood_d',(0,0,.06),(0,0,a),bevel=.02) for a in (0,90)])
    M.add('torso',blob([ball(.3,'hay',(0,0,1.15),scale=(1,.8,1.35)),ball(.2,'hay',(0,0,1.72)),tube([(-.75,0,1.4),(0,0,1.42),(.75,0,1.4)],.11,'hay',8)],.045,2,.5,noise_amt=.03,noise_scale=6),lathe([(.32,.85),(.35,1.1),(.3,1.4)],'cloth_b',seg=16,scale=(1,.8,1),noise_amt=.02),torus(.3,.03,'rope',(0,0,1.0),seg=16,rseg=6,scale=(1,.85,1)),lathe([(.3,1.8),(.24,1.86),(.18,2.05),(.0,2.12)],'hay',seg=14),*[ball(.03,'char',(s*.075,.18,1.75),sub=1) for s in (-1,1)],prism([(-.1,0),(.1,0),(0,-.06)],.02,'cloth_r',(0,.2,1.66),bevel=.003)); return M
def kurgan():
    M=one('p_kurgan',33,ao_dist=1.6); J=M.joint('lid',(0,2.2,.2)); M.add('root',blob([ball(3.,'moss',(0,-.4,-.4),scale=(1.05,1,.8)),ball(1.4,'moss',(-1.6,-1.0,.1)),ball(1.3,'moss',(1.7,-.8,.0))],.2,3,.35,noise_amt=.16,noise_scale=.9),*[box((.5,.6,1.9),'stone_d',(s*.95,2.05,.8),(0,-s*4,0),bevel=.1,cuts=1,noise_amt=.06) for s in (-1,1)],box((2.7,.75,.5),'stone_d',(0,2.05,1.9),bevel=.12,cuts=1,noise_amt=.07),box((1.3,.1,1.6),'char',(0,1.75,.85)),*[skullp(x,2.35,2.2,.17) for x in (-.8,0,.8)])
    M.add(J,box((1.4,.22,1.65),'stone',(0,2.2,.85),bevel=.06,cuts=1,noise_amt=.03),*rune((0,2.33,1.0),(0,0,0),2,.32,'g_green')); return M
def coalp():
    M=one('p_coal',35); M.add('root',ball(.24,'coal',(0,0,.0),sub=2,noise_amt=.08,noise_scale=4,sharp=20),*[ball(.12,'ember',(C(i*1.3)*.13,S(i*1.3)*.13,.1*S(i*2.)),sub=1,noise_amt=.03,seed=i) for i in range(6)]); return M
def gift():
    M=one('p_heartfruit',37); M.add('root',lathe([(0,-.17),(.1,-.18),(.2,-.06),(.21,.06),(.13,.16),(0,.11)],'g_red',seg=16),tube([(0,0,.1),(.02,0,.24)],.02,'wood_d',6),prism([(0,0),(.09,.05),(.16,0),(.09,-.05)],.02,'leaf',(.02,0,.22),(0,-25,0),.004)); return M
def all_models():
    return {'p_tent':tent,'p_banner':banner,'p_grave_a':grave_a,'p_grave_b':grave_b,'p_menhir':menhir,'p_giant':giant,'p_mill':mill,'p_cage':cage,'p_pech':pech,'p_star':star,'p_seal':seal,'p_brazier':brazier,'p_ring':ringg,'p_target':target,'h_dummy':dummy,'p_kurgan':kurgan,'p_coal':coalp,'p_heartfruit':gift}
