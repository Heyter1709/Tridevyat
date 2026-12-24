from lib import *
import palette
from m_enemies import skull, bonep, claws
def logwall(x0,x1,y,z,r,axis='x',m='plank'):
    return cyl(r,r,abs(x1-x0),m,((x0+x1)/2,y,z) if axis=='x' else (y,(x0+x1)/2,z),(0,90,0) if axis=='x' else (90,0,0),seg=10,bevel=.03,noise_amt=.02,noise_scale=2)
def window(M,j,x,y,z,ry=0,w=.55,h=.62):
    R=xf((x,y,z),(0,0,ry)); fr=[box((w+.2,.1,.1),'wood_r',(0,0,h/2+.05),bevel=.02),box((w+.2,.12,.1),'wood_r',(0,0,-h/2-.05),bevel=.02),box((.1,.1,h+.1),'wood_r',(-w/2-.03,0,0),bevel=.02),box((.1,.1,h+.1),'wood_r',(w/2+.03,0,0),bevel=.02),
        box((w,.02,h),'g_win',(0,-.01,0),bevel=0),box((.04,.06,h),'wood_d',(0,.01,0),bevel=.008),box((w,.06,.04),'wood_d',(0,.01,0),bevel=.008),
        prism([(-w*.72,0),(w*.72,0),(w*.5,.2),(w*.22,.16),(0,.34),(-w*.22,.16),(-w*.5,.2)],.08,'cloth_r',(0,.02,h/2+.1),bevel=.012)]
    M.add(j,*[p.moved(R) for p in fr])
def izbushka():
    M=Model('boss_izbushka',seed=31,ao_dist=1.1,ao=.8); J=M.joint
    J('hips',(0,0,3.3)); J('torso',(0,0,3.4),'hips'); J('door',(-.5,1.72,4.3),'torso'); J('roof',(0,0,6.0),'torso'); J('chimney',(.9,-.5,7.0),'roof')
    # сруб
    for i in range(9):
        z=3.75+i*.28; off=.12 if i%2 else 0
        for s in (-1,1):
            M.add('torso',logwall(-1.85-off,1.85+off,s*1.55,z,.16,'x',['plank','plank_d'][(i+s)%2 if s>0 else i%2])); M.add('torso',logwall(-1.75,1.75,s*1.68,z+.14,.16,'y',['plank_d','plank'][i%2]))
    M.add('torso',box((3.3,3.0,2.5),'char',(0,0,4.95),bevel=.02),box((3.9,3.6,.22),'plank_d',(0,0,3.55),bevel=.05,noise_amt=.03),*[box((.3,3.9,.26),'wood_d',(x,0,3.4),bevel=.05) for x in (-1.2,0,1.2)])
    # лицо: дверь-пасть и окна-глаза
    window(M,'torso',-1.08,1.74,5.2); window(M,'torso',1.08,1.74,5.2); window(M,'torso',1.88,0,5.0,-90,.7,.7); window(M,'torso',-1.88,0,5.0,90,.7,.7)
    M.add('torso',box((1.05,.12,1.75),'lava',(0,1.6,4.5),bevel=.02),*[box((.16,.3,1.9),'wood_r',(s*.6,1.76,4.5),bevel=.03) for s in (-1,1)],box((1.5,.34,.2),'wood_r',(0,1.76,5.5),bevel=.04),*[prism([(-.09,0),(.09,0),(0,-.32)],.1,'teeth',(x,1.82,5.4),bevel=.015) for x in (-.42,-.21,0,.21,.42)],*[prism([(-.09,0),(.09,0),(0,.28)],.1,'teeth',(x,1.82,3.68),bevel=.015) for x in (-.32,-.1,.12,.33)])
    M.add('door',box((1.02,.1,1.72),'plank',(0,1.86,4.5),bevel=.03),*[box((1.0,.05,.1),'iron',(0,1.93,z),bevel=.015) for z in (4.0,5.0)],torus(.1,.02,'gold',(.33,1.95,4.5),(90,0,0),seg=16,rseg=6),*[box((.03,.11,1.7),'plank_d',(x,1.865,4.5),bevel=.004) for x in (-.25,0,.25)])
    # крыша
    for s in (-1,1):
        M.add('roof',prism([(0,1.75),(2.55*s,-.35),(2.45*s,-.62),(0,1.45)],4.5,'plank_d',(0,0,6.45),bevel=.04))
        for r in range(6):
            t=(r+.5)/6; x=s*(2.5*t); z=8.22-2.1*t
            for c in range(9): M.add('roof',box((.52,.54,.07),['plank','plank_d','bark_t'][(r*3+c)%3],(x,-2.0+c*.5+.1*(r%2),z+.03),(0,s*40,(c*37%7-3)*1.5),bevel=.02))
    M.add('roof',prism([(-1.75,0),(1.75,0),(0,1.45)],3.1,'plank',(0,0,6.42),bevel=.02),*[box((.16,4.8,.16),'wood_r',(0,0,8.27),bevel=.03)],window_round(0,1.62,6.95),*[prism([(-.1,-.1),(2.75,-2.4),(2.85,-2.1),(0,.25)] if s>0 else [(.1,-.1),(0,.25),(-2.85,-2.1),(-2.75,-2.4)],.1,'wood_r',(0,2.32,8.2),bevel=.03) for s in (-1,1)])
    # конёк-змея на крыше
    M.add('roof',blob([horn([(0,2.1,8.2),(0,2.6,8.5),(0,2.75,9.0),(0,3.05,9.2)],.17,.13,'wood_r',12,9),ball(.2,'wood_r',(0,3.15,9.2),scale=(.8,1.3,.8)),horn([(0,2.95,9.35),(0,2.75,9.6),(0,2.8,9.85)],.08,.01,'wood_r',7,7)],.05,3,.5),*[ball(.06,'ember',(s*.13,3.25,9.27),sub=2) for s in (-1,1)])
    M.add('roof',*[ball(.35,'moss',(x,y,z),scale=(1.3,1.3,.35),sub=2,noise_amt=.08,noise_scale=3) for x,y,z in ((1.2,1.2,7.32),(-1.5,-.6,7.08),(-.7,1.5,7.75),(1.9,-1.4,6.75))],*[p for x,y,z in ((1.35,1.0,7.3),(-1.4,-.4,7.2)) for p in (cyl(.05,.04,.25,'mush_s',(x,y,z+.1),seg=8),lathe([(0,.16),(.14,.12),(.22,0),(0,.02)],'mush_c',(x,y,z+.2),seg=14))])
    M.add('chimney',box((.62,.62,1.5),'stone_w',(.9,-.6,7.75),bevel=.06,cuts=2,noise_amt=.04,noise_scale=2),box((.8,.8,.2),'stone_w',(.9,-.6,8.5),bevel=.05),box((.44,.44,.06),'lava',(.9,-.6,8.6),bevel=.01))
    M.add('torso',*[skull_(x,y,3.35,.16) for x,y in ((-1.7,1.75),(1.7,1.75),(-1.75,-1.6),(1.75,-1.6))],*[tube([(x,y,3.6),(x,y,3.4)],.02,'rope',6) for x,y in ((-1.7,1.75),(1.7,1.75))])
    # курьи ноги
    for s,k in ((-1,'l'),(1,'r')):
        x=s*1.05; J('thigh_'+k,(x,0,3.3),'hips'); J('shin_'+k,(x*1.12,.75,2.05),'thigh_'+k); J('foot_'+k,(x*1.12,-.45,.55),'shin_'+k)
        fe=[horn([(x+math.cos(a)*.3,.25+math.sin(a)*.3,2.75-.15*(i%3)),(x+math.cos(a)*.48,.3+math.sin(a)*.48,2.45-.15*(i%3)),(x+math.cos(a)*.55,.32+math.sin(a)*.52,2.1-.12*(i%3))],.17,.02,'leather',6,6,flat=.5) for i,a in enumerate([j*.63 for j in range(10)])]
        M.add('thigh_'+k,blob([tube(curve([(x,0,3.4),(x*1.1,.35,2.8),(x*1.12,.75,2.05)],10),lerp_list([.55,.5,.24],10),'leather',12)]+fe,.07,2,.45,noise_amt=.02))
        M.add('shin_'+k,ball(.27,'hay',(x*1.12,.75,2.05),sub=3),tube(curve([(x*1.12,.75,2.05),(x*1.12,.15,1.3),(x*1.12,-.45,.55)],10),lerp_list([.2,.16,.18],10),'hay',10),*[torus(.19,.035,'leaf_y',(x*1.12,.6-.8*t,1.86-t),(-50,0,0),seg=14,rseg=6) for t in (.0,.25,.5,.75,1.)])
        toes=[horn([(x*1.12,-.45,.5),(x*1.12+math.sin(a)*.55,-.45+math.cos(a)*.7,.42),(x*1.12+math.sin(a)*1.0,-.45+math.cos(a)*1.25,.16)],.2,.13,'hay',9,9) for a in (-.6,0,.6)]+[horn([(x*1.12,-.45,.5),(x*1.12,-.85,.35),(x*1.12,-1.1,.14)],.17,.11,'hay',7,8)]
        M.add('foot_'+k,blob(toes+[ball(.25,'hay',(x*1.12,-.45,.5))],.06,2,.5),*[horn([(x*1.12+math.sin(a)*1.0,-.45+math.cos(a)*1.25,.2),(x*1.12+math.sin(a)*1.2,-.45+math.cos(a)*1.5,.2),(x*1.12+math.sin(a)*1.32,-.45+math.cos(a)*1.66,-.02)],.12,.01,'char',7,7) for a in (-.6,0,.6)])
    return M
def window_round(x,y,z): return merge([ball(.24,'g_win',(x,y,z),scale=(1,.15,1),sub=2),torus(.27,.06,'wood_r',(x,y,z),(90,0,0),seg=18,rseg=6)])
def skull_(x,y,z,r): return merge(skull('bone',x,y,z,r,'ember'))
def gem(x,y,z,rot,h,r,m): return lathe([(r*.75,0),(r,h*.2),(r*.8,h*.72),(0,h)],m,(x,y,z),rot,seg=6,sharp=10)
def poloz_head():
    M=Model('boss_poloz_head',seed=33,ao_dist=.9); J=M.joint; J('head',(0,0,0)); J('jaw',(0,.1,-.35),'head')
    M.add('head',blob([ball(.95,'malach',(0,-.3,.1),scale=(1.05,1.15,.8)),ball(.72,'malach',(0,.7,.05),scale=(1.05,1.3,.6)),ball(.45,'malach',(0,1.45,0),scale=(1.15,1,.62)),ball(.36,'malach',(-.62,.35,.45)),ball(.36,'malach',(.62,.35,.45)),*[horn([(s*.6,-.6,.4),(s*1.0,-1.1,.75),(s*1.15,-1.8,.85)],.3,.03,'malach',9,8) for s in (-1,1)]],.085,3,.5,noise_amt=.03,noise_scale=2.5))
    M.add('head',*[p for s in (-1,1) for p in (ball(.2,'g_yel',(s*.74,.62,.42),(0,s*30,0),(.7,1.1,.8),sub=3),ball(.07,'char',(s*.86,.68,.45),scale=(.5,.6,1.9),sub=2),prism([(-.4,0),(.35,.06),(.3,.2),(-.4,.2)],.2,'gold',(s*.68,.55,.58),(0,0,-90),.04),ball(.07,'char',(s*.2,1.82,.12),sub=2))])
    M.add('head',lathe([(.34,0),(.4,.12),(.22,.5),(0,.62)],'g_mal',(0,.1,.72),(-14,0,0),seg=7,sharp=10),torus(.42,.09,'gold',(0,.08,.74),(-14,0,0),seg=22,rseg=8),*[horn([(math.cos(a)*.42,.08+math.sin(a)*.42,.78),(math.cos(a)*.62,.05+math.sin(a)*.6,1.05),(math.cos(a)*.66,math.sin(a)*.64,1.4)],.08,.012,'gold',7,6) for a in [k*2*PI/7+.2 for k in range(7)]])
    for i in range(9):
        t=i/8; a=-1.15+2.3*t; M.add('head',horn([(math.sin(a)*.62,.75+math.cos(a)*.95,-.22),(math.sin(a)*.62,.8+math.cos(a)*.98,-.45),(math.sin(a)*.56,.75+math.cos(a)*.95,-.55-.35*(i in (3,5))-.12)],.075+.03*(i in (3,5)),.008,'teeth',6,6))
    M.add('head',*[gem(s*(.5+.13*i),-.5-.3*i,.55-.05*i,(30+10*i,s*(25+10*i),0),.7,.14,'malach_l') for s in (-1,1) for i in range(3)])
    M.add('jaw',blob([ball(.7,'malach',(0,.55,-.55),scale=(1.0,1.55,.36)),ball(.6,'malach',(0,-.1,-.45),scale=(1.1,1,.5))],.08,3,.5),ball(.5,'cloth_r',(0,.65,-.42),scale=(.9,1.7,.18),sub=3),*[horn([(math.sin(a)*.55,.6+math.cos(a)*.95,-.45),(math.sin(a)*.55,.62+math.cos(a)*.97,-.25),(math.sin(a)*.5,.6+math.cos(a)*.95,-.08)],.07,.008,'teeth',6,6) for a in (-1.2,-.8,-.4,.4,.8,1.2)])
    return M
def poloz_seg(name='boss_poloz_seg',tail=False):
    M=Model(name,seed=35,ao_dist=.8); J=M.joint; J('body',(0,0,0))
    if tail:
        M.add('body',tube(curve([(0,.8,0),(0,0,0),(0,-1.2,.05),(0,-2.2,.25)],14),lerp_list([.72,.66,.4,.12],14),'malach',14,flat=.85),*[gem(0,-2.0-.05*i,.2,(100-22*i,0,0),.9-.12*i,.13,'malach_l') for i in range(4)],*[torus(.6-.13*i,.06,'gold',(0,.2-.6*i,.02*i),(90,0,0),seg=20,rseg=6,scale=(1,.85,1)) for i in range(3)])
        return M
    M.add('body',blob([ball(.95,'malach',(0,0,0),scale=(1,1.05,.86)),ball(.8,'verdig',(0,0,-.32),scale=(.9,1.1,.6))],.085,3,.5,noise_amt=.03,noise_scale=2.5),torus(.86,.09,'gold',(0,.62,0),(90,0,0),seg=26,rseg=7,scale=(1,.86,1)))
    for r in range(3):
        for c in range(7):
            a=math.radians(-75+25*c+12*(r%2)); M.add('body',prism([(-.17,.16),(.17,.16),(.13,-.1),(0,-.24),(-.13,-.1)],.09,['malach','stone_g'][(r+c)%2],(math.sin(a)*.93,.38-.42*r,math.cos(a)*.8),(-78,0,math.degrees(0)),.025).moved(xf()) if abs(a)<.25 else prism([(-.17,.16),(.17,.16),(.13,-.1),(0,-.24),(-.13,-.1)],.09,['malach','stone_g'][(r+c)%2],(math.sin(a)*.95,.38-.42*r,math.cos(a)*.81),(-90,math.degrees(a),0),.025))
    M.add('body',gem(0,-.1,.72,(18,0,0),.75,.17,'malach_l'),gem(.22,-.2,.68,(24,22,0),.5,.11,'malach_l'),gem(-.22,.05,.68,(14,-24,0),.45,.11,'malach'))
    return M
def dragon_head(M,j,c,m,eye,horncol,sc=1.):
    x,y,z=c; T=xf(c,(0,0,0),(sc,sc,sc))
    P=[blob([ball(.42,m,(0,.1,.05),scale=(1,1.15,.85)),tube([(0,.3,.02),(0,.75,-.02),(0,1.1,-.02)],[.34,.26,.2],m,12,flat=.75),ball(.13,m,(-.11,1.12,.08)),ball(.13,m,(.11,1.12,.08)),ball(.17,m,(-.26,.38,.24)),ball(.17,m,(.26,.38,.24)),*[horn([(s*.24,-.05,.28),(s*.4,-.4,.55),(s*.38,-.85,.68)],.13,.015,horncol,10,8) for s in (-1,1)],*[horn([(s*.36,-.05,-.02),(s*.62,-.3,.08),(s*.78,-.6,.05)],.1,.01,m,7,7,flat=.45) for s in (-1,1)],*[horn([(s*.05,y0,.3),(0,y0-.18,.5),(0,y0-.36,.52)],.09,.01,horncol,6,6) for s,y0 in ((0,.1),(0,-.15))]],.05,3,.5,noise_amt=.012,noise_scale=4)]
    P+=[q for s in (-1,1) for q in (ball(.085,eye,(s*.31,.5,.24),(0,s*20,0),(.6,1.15,.75),sub=2),ball(.045,'char',(s*.11,1.24,.14),sub=1),*[horn([(s*(.21-.014*i),1.12-.15*i,-.12),(s*(.215-.014*i*0),1.14-.15*i,-.23),(s*(.2),1.12-.15*i,-.31)],.036,.004,'teeth',5,5) for i in range(5)])]
    M.add(j,*[p.moved(T) for p in P])
    jj='jaw_'+j[-1]; M.joint(jj,(x,y+.1*sc,z-.12*sc),j)
    J_=[blob([tube([(0,.1,-.2),(0,.6,-.27),(0,1.05,-.24)],[.27,.21,.15],m,10,flat=.5)],.045,2,.6),ball(.18,'lava',(0,.45,-.17),scale=(.9,2.3,.25),sub=2),horn([(0,.95,-.32),(0,1.0,-.45),(0,.9,-.6)],.06,.006,horncol,6,6)]+[horn([(s*.17,1.0-.16*i,-.2),(s*.18,1.02-.16*i,-.1),(s*.17,1.0-.16*i,-.03)],.032,.004,'teeth',5,5) for s in (-1,1) for i in range(4)]
    M.add(jj,*[p.moved(T) for p in J_])
def gorynych():
    M=Model('boss_gorynych',seed=37,ao_dist=1.4); J=M.joint
    mat('dr','8c2f22',.55,.05,0,5,.12); mat('dr_b','d59a55',.6,0,0,5,.1); mat('dr_d','4b1f22',.6,0,0,5,.12); mat('dr_w','b8482c',.7,0,0,3,.1)
    J('hips',(0,0,2.6)); J('torso',(0,0,2.7),'hips')
    M.add('torso',blob([ball(1.15,'dr',(0,-.5,2.6),scale=(1,1.25,.95)),ball(1.2,'dr',(0,.75,3.0),scale=(1.1,1,1)),ball(.95,'dr_b',(0,.55,2.55),scale=(.95,1.5,.85)),ball(.55,'dr',(-.9,1.0,3.5)),ball(.55,'dr',(.9,1.0,3.5)),ball(.5,'dr',(0,1.35,3.65))],.12,3,.5,noise_amt=.03,noise_scale=2))
    for i in range(7): M.add('torso',box((1.35-.06*abs(i-2),.34,.12),'dr_b',(0,1.72-.42*i+(.05 if i<1 else 0),2.42-.15*math.sin(i*.5)+(.2 if i==0 else 0)*1.6),(35 if i==0 else (15 if i==1 else -4),0,0),bevel=.05))
    for i in range(6): M.add('torso',prism([(-.3,0),(.32,0),(-.18,.62-.05*i)],.12,'dr_d',(0,.9-.5*i,4.02-.12*i-.02*i*i),(0,0,90),.03))
    for n,(bx,rx) in enumerate(((-.75,-24),(0,0),(.75,24))):
        par='torso'; k='abc'[n]; p=V((bx,1.55,3.75)); d=V((math.sin(math.radians(rx))*1.1,.62,.78)).normalized()
        for i in range(5):
            jn='neck_%s%d'%(k,i); J(jn,tuple(p),par); par=jn; q=p+d*.62; r=.4-.035*i
            M.add(jn,ball(r*1.05,'dr',tuple(p),sub=2),tube([p,p.lerp(q,.5),q],[r,r*.95,r*.95],'dr',12),prism([(-.16,0),(.16,0),(-.1,.34)],.08,'dr_d',tuple(p.lerp(q,.5)+V((0,-.28,.2))),(0,0,90),.02),tube([p+V((0,.12,-.1)),q+V((0,.12,-.1))],[r*.92,r*.88],'dr_b',10))
            d=(d+V((0,.13,-.03))).normalized(); p=q
        J('head_'+k,tuple(p),par); dragon_head(M,'head_'+k,tuple(p+V((0,.05,0))),'dr',('g_yel','g_red','g_green')[n],'dr_d',1.18 if n==1 else 1.0)
    for s,k in ((-1,'l'),(1,'r')):
        J('wing_'+k,(s*.85,.5,3.9),'torso'); J('wtip_'+k,(s*3.4,.1,5.4),'wing_'+k)
        a,b=V((.85,.5,3.9)),V((3.4,.1,5.4)); c=V((6.6,-.9,4.6)); e=V((5.3,-2.6,2.9)); f=V((3.5,-2.9,2.8)); g=V((.8,-1.6,3.2))
        def sheet(q,n=8):  # перепонка между двумя рёбрами
            bm=bmesh.new(); rows=[]
            for i in range(n+1):
                u=i/n; row=[]
                for j2 in range(n+1):
                    v=j2/n; p=q[0].lerp(q[1],u).lerp(q[3].lerp(q[2],u),v); p=p+V((0,0,-.35*math.sin(u*PI)*math.sin(v*PI*.5)))-V((0,-.55*math.sin(u*PI)*v*v,0)); row.append(bm.verts.new(p))
                rows.append(row)
            for i in range(n):
                for j2 in range(n): bm.faces.new((rows[i][j2],rows[i+1][j2],rows[i+1][j2+1],rows[i][j2+1]))
            return from_bm(bm,'dr_w',None,80)
        w1=[sheet([a,b,f,g]),tube([a,a.lerp(b,.5)+V((0,.1,.12)),b],[.24,.17,.13],'dr',10),tube([b,b.lerp(f,.5)+V((0,0,.1)),f],[.1,.07,.02],'dr_d',7),horn([b,b+V((.15,.35,.3)),b+V((.1,.6,.2))],.1,.01,'bone',6,6)]
        w2=[sheet([b,c,e,f]),tube([b,b.lerp(c,.5)+V((0,0,.25)),c],[.12,.08,.02],'dr_d',8),tube([b,b.lerp(e,.5)+V((0,0,.12)),e],[.09,.06,.015],'dr_d',7)]
        M.add('wing_'+k,*[p.mirrored() if s<0 else p for p in w1]); M.add('wtip_'+k,*[p.mirrored() if s<0 else p for p in w2])
        x=s*.95; J('thigh_'+k,(x,-.5,2.5),'hips'); J('shin_'+k,(x*1.15,-.1,1.35),'thigh_'+k); J('foot_'+k,(x*1.15,-.55,.45),'shin_'+k)
        M.add('thigh_'+k,blob([tube(curve([(x*.9,-.55,2.7),(x*1.2,-.2,2.1),(x*1.15,-.1,1.35)],8),lerp_list([.68,.58,.3],8),'dr',12)],.09,3,.5,noise_amt=.02)); M.add('shin_'+k,blob([tube(curve([(x*1.15,-.1,1.35),(x*1.15,-.45,.95),(x*1.15,-.55,.45)],8),lerp_list([.32,.25,.22],8),'dr',10)],.07,2,.5)); M.add('foot_'+k,blob([horn([(x*1.15,-.55,.42),(x*1.15+math.sin(q)*.35,-.55+math.cos(q)*.5,.3),(x*1.15+math.sin(q)*.6,-.55+math.cos(q)*.9,.15)],.24,.14,'dr',8,8) for q in (-.6,0,.6,3.1)],.06,2,.5),*[horn([(x*1.15+math.sin(q)*.6,-.55+math.cos(q)*.9,.18),(x*1.15+math.sin(q)*.75,-.55+math.cos(q)*1.15,.18),(x*1.15+math.sin(q)*.82,-.55+math.cos(q)*1.3,-.02)],.12,.01,'bone',6,6) for q in (-.6,0,.6)])
        J('arm_'+k,(s*.95,1.3,2.7),'torso'); M.add('arm_'+k,blob([tube(curve([(s*.9,1.25,2.85),(s*1.25,1.55,2.45),(s*1.1,2.0,2.15)],8),lerp_list([.3,.2,.13],8),'dr',9)],.06,2,.5),*claws(s*1.1,2.03,2.12,'bone',s,.32,3,.045,.11))
    par='hips'
    pts=curve([(0,-1.6,2.45),(0,-2.7,1.7),(0,-3.9,1.05),(0,-5.2,.75),(0,-6.4,.8)],6); rr=lerp_list([.72,.55,.38,.24,.12],6)
    for i in range(6):
        jn='tail_%d'%i; J(jn,tuple(pts[i]),par); par=jn; M.add(jn,ball(rr[i]*1.02,'dr',tuple(pts[i]),sub=2),tube([pts[i],pts[i].lerp(pts[i+1],.5),pts[i+1]],[rr[i],(rr[i]+rr[i+1])/2,rr[i+1]],'dr',12),prism([(-.22,0),(.22,0),(-.16,.4-.04*i)],.09,'dr_d',tuple(pts[i].lerp(pts[i+1],.4)+V((0,0,rr[i]*.85))),(0,0,90),.02))
    M.add(par,prism([(-.3,0),(0,.35),(.3,0),(0,-.75)],.12,'dr_d',(0,-6.6,.8),(-90,0,0),.03))
    return M
def koschei():
    M=Model('boss_koschei',seed=39,ao_dist=.8); J=M.joint
    J('hips',(0,0,1.95)); J('torso',(0,0,2.1),'hips'); J('head',(0,.06,3.32),'torso'); J('cape',(0,-.22,3.1),'torso'); J('cape2',(0,-.45,1.8),'cape')
    M.add('hips',blob([ball(.25,'bone_d',(0,0,1.95),scale=(1.2,.8,.75))],.03,2,.5),lathe([(.24,2.15),(.34,1.95),(.5,1.3),(.62,.55),(.66,.3),(.62,.3),(.45,1.2),(.28,1.95)],'cloth_k',seg=26,noise_amt=.07,noise_scale=3),*[prism([(-.13,0),(.13,0),(.15,-1.25),(0,-1.5),(-.15,-1.25)],.03,'cloth_v',(math.sin(a)*.32,math.cos(a)*.28,2.0),(16,0,-math.degrees(a)),.01) for a in (0,1.5,-1.5)],torus(.34,.05,'gold',(0,0,2.05),seg=26,rseg=8,scale=(1,.8,1.4)),*skull('gold',0,.3,2.04,.11,'g_vio'))
    for i in range(9): M.add('torso',ball(.075,'bone_d',(0,-.05,2.15+.13*i),scale=(1,1,.8),sub=2))
    for i in range(6): M.add('torso',torus(.31+.02*math.sin(i*.9+.5),.032,'bone',(0,.03,3.02-.13*i),(-14,0,110),seg=22,rseg=7,scale=(.92,1.05,1),arc=320))
    M.add('torso',box((.09,.05,.55),'bone',(0,.35,2.78),(-8,0,0),bevel=.02),ball(.17,'g_vio',(0,.05,2.72),sub=3),torus(.21,.02,'gold',(0,.05,2.72),(90,0,0),seg=22,rseg=6),torus(.21,.02,'gold',(0,.05,2.72),(0,0,0),seg=22,rseg=6))
    M.add('torso',blob([tube([(0,-.02,3.05),(0,.03,3.35)],[.12,.09],'bone_d',9)],.03,2,.6),torus(.3,.075,'fur_l',(0,.0,3.14),seg=24,rseg=8,scale=(1.35,.95,1)))
    M.add('head',*skull('bone',0,.08,3.62,.24,'g_vio')); J('jaw',(0,.1,3.45),'head')
    M.add('jaw',tube(curve([(-.165,.08,3.48),(-.15,.2,3.34),(0,.34,3.3),(.15,.2,3.34),(.165,.08,3.48)],12),.038,'bone',8),*[box((.032,.026,.042),'teeth',((i-2)*.043,.345-abs(i-2)*.016,3.36),bevel=.005) for i in range(5)],*[prism([(-.035,0),(.035,0),(0,-.5+.09*abs(i-2))],.03,'linen',((i-2)*.055,.31-abs(i-2)*.03,3.3),(10,0,0),.006) for i in range(5)])
    M.add('head',torus(.235,.045,'black_i',(0,.05,3.76),(-8,0,0),seg=28,rseg=8,scale=(1,1.05,1.4)),*[prism([(-.05,0),(.05,0),(.035,.22),(0,.5+.12*(i%2)),(-.035,.22)],.035,'black_i',(math.sin(a)*.24,.05+math.cos(a)*.25,3.77),(-14,0,-math.degrees(a)),.01) for i,a in enumerate([k*2*PI/9 for k in range(9)])],*[ball(.035,'g_vio',(math.sin(a)*.275,.05+math.cos(a)*.285,3.77),sub=2) for a in [k*2*PI/9 for k in range(9)]])
    M.add('cape',*cape(-.25,3.12,1.75,.42,.75)); M.add('cape2',*cape(-.47,1.85,.25,.75,1.0,True))
    for s,k in ((-1,'l'),(1,'r')):
        x=s*.45; f=s*.58; J('arm_'+k,(x,0,3.05),'torso'); J('fore_'+k,(f,0,2.45),'arm_'+k); J('hand_'+k,(f,.02,1.85),'fore_'+k); l=s*.2; J('thigh_'+k,(l,0,1.9),'hips'); J('shin_'+k,(l,.04,1.05),'thigh_'+k); J('foot_'+k,(l,0,.16),'shin_'+k)
        M.add('arm_'+k,ball(.1,'bone',(x,0,3.05),sub=2),bonep((x,0,3.03),(f,0,2.45),.05),lathe([(0,.22),(.13,.19),(.24,.08),(.29,-.08),(.26,-.09),(.0,.02)],'black_i',(x+s*.05,0,3.08),(0,s*18,0),seg=18),*[horn([(x+s*.1,y,3.24),(x+s*.24,y*1.3,3.42),(x+s*.3,y*1.5,3.66)],.06,.006,'black_i',7,7) for y in (-.1,.08)],torus(.27,.025,'gold',(x+s*.075,0,3.02),(0,s*18,0),seg=20,rseg=6))
        M.add('fore_'+k,bonep((f-.03,0,2.45),(f-.025,.02,1.88),.034),bonep((f+.04,0,2.45),(f+.03,.02,1.88),.03),lathe([(.085,0),(.115,.04),(.13,.34),(.1,.36)],'black_i',(f,.01,1.95),seg=14),torus(.125,.018,'gold',(f,.01,2.25),seg=18,rseg=6))
        M.add('hand_'+k,ball(.075,'bone',(f,.02,1.8),scale=(.7,1.25,1),sub=2),*[tube(curve([(f,.02+y,1.77),(f-s*.02,.02+y*1.5,1.64),(f-s*.1,.02+y*1.5,1.55)],6),lerp_list([.026,.024,.01],6),'bone',6) for y in (-.07,-.025,.025,.075)])
        M.add('thigh_'+k,bonep((l,0,1.9),(l,.04,1.05),.06)); M.add('shin_'+k,bonep((l,.04,1.05),(l,0,.16),.05),lathe([(.1,.0),(.12,.08),(.13,.6),(.1,.64)],'black_i',(l,.02,.2),seg=14)); M.add('foot_'+k,blob([ball(.12,'black_i',(l,0,.1)),horn([(l,.05,.1),(l,.25,.08),(l,.42,.16)],.11,.02,'black_i',7,8)],.03,2,.5))
    J('weapon',(.58,.06,1.72),'hand_r')
    M.add('weapon',cyl(.035,.035,.46,'leather',(.58,.06,1.72),(90,0,0),seg=10),ball(.06,'g_vio',(.58,-.2,1.72),sub=2),prism([(-.34,.1),(-.2,.02),(.2,.02),(.34,.1),(.3,-.05),(-.3,-.05)],.09,'black_i',(.58,.31,1.72),(-90,0,0),.02),prism([(-.11,0),(.11,0),(.13,.9),(.09,1.7),(0,2.15),(-.09,1.7),(-.13,.9)],.045,'black_i',(.58,.34,1.72),(-90,0,0),.018),prism([(-.035,.05),(.035,.05),(.03,1.6),(0,1.85),(-.03,1.6)],.055,'g_vio',(.58,.36,1.72),(-90,0,0),.008))
    return M
def cape(y,z0,z1,w0,w1,rag=False):
    out=[]
    for sg,m in ((1,'cloth_v'),(-1,'cloth_k')):
        bm=bmesh.new(); rows=[]; n=16; h=8
        for i in range(h+1):
            t=i/h; row=[]
            for j in range(n+1):
                u=j/n*2-1; w=w0+(w1-w0)*t; z=z0+(z1-z0)*t
                if rag and i==h: z-=(.35 if j%2 else -.1)*(1-.3*abs(u))
                row.append(bm.verts.new((u*w,y-.24*t-.05*math.cos(u*9)*(.4+t)-.22*(1-u*u)-(.02 if sg<0 else 0)*-1,z)))
            rows.append(row)
        for i in range(h):
            for j in range(n):
                f=(rows[i][j],rows[i][j+1],rows[i+1][j+1],rows[i+1][j]); bm.faces.new(f if sg>0 else f[::-1])
        out.append(from_bm(bm,m,None,80))
    return out
def egg():
    M=Model('boss_egg',seed=41,ao_dist=.8); mat('egg','e9dcc0',.35,0,0,0,.05)
    M.add('root',lathe([(0,.45),(.28,.5),(.45,.75),(.5,1.02),(.42,1.35),(.24,1.62),(0,1.72)],'egg',seg=24),*[torus(.46-.06*abs(i),.03,'gold',(0,0,1.02+.3*i),seg=26,rseg=6) for i in (-1,0,1)],*[horn([(math.cos(a)*.65,math.sin(a)*.65,0),(math.cos(a)*.6,math.sin(a)*.6,.45),(math.cos(a)*.36,math.sin(a)*.36,.7)],.12,.03,'bone',8,7) for a in [k*2*PI/5 for k in range(5)]],lathe([(0,0),(.7,.0),(.6,.16),(0,.2)],'stone_b',seg=12,sharp=20),*[ball(.05,'g_vio',(math.cos(a)*.48,math.sin(a)*.48,1.02),sub=2) for a in [k*PI/3 for k in range(6)]])
    return M
def all_models():
    return dict(boss_izbushka=izbushka,boss_poloz_head=poloz_head,boss_poloz_seg=poloz_seg,boss_poloz_tail=lambda:poloz_seg('boss_poloz_tail',True),boss_gorynych=gorynych,boss_koschei=koschei,boss_egg=egg)
