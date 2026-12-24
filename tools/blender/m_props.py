from lib import *
import palette
R=random.Random
def one(name,seed=1,**k): return Model(name,seed=seed,**k)
def rock(name,m,sc,seed,flat=.75,n=3):
    def f():
        M=one(name,seed); r=R(seed); ps=[]
        for i in range(n):
            q=(1 if i==0 else r.uniform(.35,.6))*sc; a=r.uniform(0,6.28); d=0 if i==0 else sc*.85; ps.append(ball(q,m,(math.cos(a)*d,math.sin(a)*d,q*flat*.45),(r.uniform(-20,20),r.uniform(-20,20),r.uniform(0,360)),(1.15,1,flat),sub=2,jit=q*.14,seed=seed+i,noise_amt=q*.28,noise_scale=1.1/q,sharp=32))
        M.add('root',*ps); return M
    return f
def crystals(name,m,seed,n,h,r0,base='stone_g'):
    def f():
        M=one(name,seed); r=R(seed)
        for i in range(n):
            a=r.uniform(0,6.28); t=0 if i==0 else r.uniform(16,48); q=1 if i==0 else r.uniform(.35,.75); rr=r0*q*r.uniform(.8,1.1); hh=h*q; x,y=(0,0) if i==0 else (math.cos(a)*r0*1.1,math.sin(a)*r0*1.1)
            M.add('root',lathe([(rr*.8,-.1*hh),(rr,.12*hh),(rr*.82,.74*hh),(rr*.1,hh),(0,hh*1.01)],m if i%3 else m+'_l' if m=='malach' else m,(x,y,0),(-math.degrees(math.sin(a))*t/57,math.degrees(math.cos(a))*t/57,r.uniform(0,60)),seg=6,sharp=12))
        M.add('root',*[ball(r0*r.uniform(.6,1.1),base,(math.cos(a)*r0*1.5,math.sin(a)*r0*1.5,0),scale=(1,1,.55),sub=2,noise_amt=.12*r0,noise_scale=2/r0,sharp=30) for a in [k*1.35 for k in range(5)]]); return M
    return f
def tree_swamp(name,seed,h):
    def f():
        M=one(name,seed,ao_dist=1.6); r=R(seed); lean=r.uniform(-1,1); ps=[]
        tr=curve([(0,0,-.3),(lean*.5,.3,h*.22),(lean*-.6,.1,h*.48),(lean*.5,-.5,h*.72),(lean*1.6,-.2,h*.95)],22); ps.append(tube(tr,lerp_list([.95,.6,.48,.38,.16],22),'bark_t',12))
        for i in range(7): a=i*.9+r.random()*.3; ps.append(horn([(math.cos(a)*.3,math.sin(a)*.3,.9),(math.cos(a)*1.05,math.sin(a)*1.05,.35),(math.cos(a)*2.0,math.sin(a)*2.0,-.1)],.34,.07,'bark_t',10,8))
        tips=[]
        for i in range(7):
            k=8+i*2; p=tr[k]; a=r.uniform(0,6.28); L=h*r.uniform(.28,.45); q1=p+V((math.cos(a)*L*.45,math.sin(a)*L*.45,L*.2)); q2=p+V((math.cos(a+.4)*L*.85,math.sin(a+.4)*L*.85,L*r.uniform(.1,.6))); q3=q2+V((math.cos(a+1.1)*L*.3,math.sin(a+1.1)*L*.3,L*.25))
            ps.append(horn([p,q1,q2,q3],.26,.04,'bark_t',12,8)); tips+=[q1,q2,q3]
        M.add('root',blob(ps,.11,3,.42,noise_amt=.06,noise_scale=1.6))
        for t in tips:
            for _ in range(2):
                o=t+V((r.uniform(-.3,.3),r.uniform(-.3,.3),0)); l=r.uniform(.8,2.2); M.add('root',prism([(-.13,0),(.13,0),(.09,-l*.6),(.02,-l),(-.07,-l*.7)],.015,r.choice(['moss_t','leaf_t','moss']),tuple(o),(0,0,r.uniform(0,180)),.004,1,noise_amt=.05,noise_scale=2))
        for i,t in enumerate(tips[1::3]+tips[2::3]): M.add('root',*tuft(t+V((0,0,.15)),r.uniform(.75,1.15) if i<7 else r.uniform(.45,.7),['leaf_t','moss_t','leaf_t','moss'],7,seed+i*7,.5,10))
        M.add('root',*[lathe([(0,.06),(.2,.05),(.3,0),(.1,-.05)],'mush_c',tuple(tr[k]+V((math.cos(a)*.52,math.sin(a)*.52,0))),(8*math.sin(a),0,0),seg=10) for k,a in ((3,1.),(4,1.4),(5,.8),(7,4.))]); return M
    return f
def tree_burnt(name,seed,h):
    def f():
        M=one(name,seed,ao_dist=1.2); r=R(seed); ps=[]; tr=curve([(0,0,-.3),(.15,.1,h*.3),(-.2,.0,h*.6),(.1,.15,h)],16); ps.append(tube(tr,lerp_list([.55,.36,.26,.05],16),'char',10))
        for i in range(6): a=i*1.05; ps.append(horn([(math.cos(a)*.2,math.sin(a)*.2,.5),(math.cos(a)*.65,math.sin(a)*.65,.16),(math.cos(a)*1.15,math.sin(a)*1.15,-.1)],.2,.04,'char',8,7))
        for i in range(8): p=tr[6+i]; a=r.uniform(0,6.28); L=h*r.uniform(.12,.26); ps.append(horn([p,p+V((math.cos(a)*L*.6,math.sin(a)*L*.6,L*.35)),p+V((math.cos(a+.3)*L,math.sin(a+.3)*L,L*r.uniform(.6,1.1)))],.15,.05,'char',7,6))
        M.add('root',blob(ps,.075,2,.45,noise_amt=.045,noise_scale=2.4)); 
        for i in range(9): k=1+i; a=r.uniform(0,6.28); rr=.5-.03*k; p=tr[k]; M.add('root',prism([(-.03,-.32),(.03,-.1),(-.02,.05),(.035,.3),(-.02,.12),(.0,-.08)],.05,'lava',tuple(p+V((math.cos(a)*rr*.86,math.sin(a)*rr*.86,0))),(0,r.uniform(-15,15),math.degrees(a)-90),.004,1))
        return M
    return f
def pine(name,seed,h,snow=False,dead=False):
    def f():
        M=one(name,seed,ao_dist=1.); r=R(seed); M.add('root',tube([(0,0,-.3),(.05,0,h*.5),(0,.05,h*.95)],[.3,.2,.04],'bark_d',9))
        n=6
        for i in range(n):
            t=i/n; z=h*(.2+.75*t); w=h*.27*(1-t*.82); hh=h*.24*(1-t*.35); k=11; bm=bmesh.new(); top=bm.verts.new((0,0,z+hh)); mid=[]; low=[]; inn=[]
            for j in range(k*2):
                a=PI*j/k+i*.4; e=1 if j%2==0 else .66; w2=w*e*r.uniform(.92,1.08); mid.append(bm.verts.new((math.cos(a)*w*.42,math.sin(a)*w*.42,z+hh*.42))); low.append(bm.verts.new((math.cos(a)*w2,math.sin(a)*w2,z-hh*(.12 if j%2==0 else -.04)))); inn.append(bm.verts.new((math.cos(a)*w*.3,math.sin(a)*w*.3,z+hh*.1)))
            for j in range(k*2): q=(j+1)%(k*2); bm.faces.new((top,mid[j],mid[q])); bm.faces.new((mid[j],low[j],low[q],mid[q])); bm.faces.new((low[j],inn[j],inn[q],low[q]))
            M.add('root',from_bm(bm,'needle' if not dead else 'bark_d',None,30))
        return M
    return f
def spire(name,seed,h):
    def f():
        M=one(name,seed,ao_dist=1.6); r=R(seed)
        for i in range(5): a=i*1.3; q=1 if i==0 else r.uniform(.3,.6); x,y=(0,0) if i==0 else (math.cos(a)*1.1,math.sin(a)*1.1); M.add('root',lathe([(1.0*q,-.4),(.95*q,h*q*.15),(.62*q,h*q*.55),(.35*q,h*q*.82),(0,h*q)],'stone_b',(x,y,0),(r.uniform(-9,9)*(i>0),r.uniform(-9,9)*(i>0),r.uniform(0,70)),seg=5,sharp=14,noise_amt=.12,noise_scale=.8,seed=seed+i))
        for i in range(4): a=i*1.7; M.add('root',lathe([(.05,-.05),(.09,.12),(0,.65)],'ice',(math.cos(a)*.75,math.sin(a)*.75,h*.12+i*.5),(math.degrees(-math.sin(a))*.8,math.degrees(math.cos(a))*.8,0),seg=5,sharp=10))
        return M
    return f
def ribs():
    M=one('p_ribs',5,ao_dist=1.5)
    M.add('root',*[horn([(s*.15,i*1.0-2.5,.3),(s*(1.6-.12*abs(i-2.5)),i*1.0-2.4,1.6),(s*(1.5-.12*abs(i-2.5)),i*1.0-2.3,3.0),(s*.35,i*1.0-2.2,3.9-.25*abs(i-2.5))],.2,.05,'bone_d',14,8) for s in (-1,1) for i in range(6)],*[ball(.3,'bone_d',(0,i*.5-2.6,.15),scale=(1,.75,.8),sub=2) for i in range(11)]); return M
def frame():
    M=one('p_frame',6,ao_dist=1.); M.add('root',*[box((.38,.38,4.2),'plank_d',(s*2.1,0,2.0),(0,s*-3,0),bevel=.05,noise_amt=.03) for s in (-1,1)],box((5.0,.42,.42),'plank',(0,0,4.1),(0,1.5,0),bevel=.05,noise_amt=.03),*[box((.2,.2,1.5),'plank_d',(s*1.55,0,3.5),(0,s*-45,0),bevel=.03) for s in (-1,1)],*[box((.44,.46,.1),'iron',(s*2.05,0,z),bevel=.02) for s in (-1,1) for z in (.7,3.3)],tube([(.6,0,3.9),(.6,0,3.3)],.02,'rope',6),*lantern(.6,0,3.0)); return M
def lantern(x,y,z): return [cyl(.13,.13,.05,'iron',(x,y,z-.17),seg=8),lathe([(.15,.14),(.05,.28),(.0,.3)],'iron',(x,y,z),seg=8),cyl(.095,.095,.28,'g_win',(x,y,z),seg=8),*[box((.02,.02,.3),'iron',(x+math.cos(a)*.115,y+math.sin(a)*.115,z),bevel=.004) for a in (0,1.57,3.14,4.71)]]
def lamp(): M=one('p_lamp',7); M.add('root',tube([(0,0,-.2),(.04,.02,1.4),(-.02,0,2.7)],[.1,.08,.07],'plank_d',8),box((.9,.09,.09),'plank_d',(.32,0,2.6),bevel=.02),tube([(.65,0,2.58),(.65,0,2.35)],.014,'rope',5),*lantern(.65,0,2.06),ball(.3,'stone',(0,0,0),scale=(1.2,1.2,.5),sub=2,noise_amt=.05,noise_scale=3)); return M
def cart():
    M=one('p_cart',8,ao_dist=.7); M.add('root',prism([(-.75,0),(.75,0),(.95,.85),(-.95,.85)],1.15,'rust',(0,0,.45),(0,0,90),.05),box((1.0,1.72,.02),'coal',(0,0,1.2),bevel=.005),*[crys(x,y,1.15,h) for x,y,h in ((0,0,.7),(.25,.35,.5),(-.28,.2,.55),(.15,-.4,.6),(-.2,-.35,.45))],*[torus(.24,.05,'iron',(s*.52,y,.27),(0,90,0),seg=16,rseg=6) for s in (-1,1) for y in (-.5,.5)],*[cyl(.2,.2,.05,'iron_d',(s*.52,y,.27),(0,90,0),seg=12) for s in (-1,1) for y in (-.5,.5)],*[box((1.22,.07,.09),'iron',(0,y,.95),bevel=.015) for y in (-.88,.88)]); return M
def crys(x,y,z,h): return lathe([(h*.18,-.1),(h*.22,h*.2),(h*.17,h*.7),(0,h)],'malach_l',(x,y,z),(x*60,y*50,0),seg=6,sharp=10)
def rails(): M=one('p_rails',9); M.add('root',*[box((.08,4.0,.1),'rust',(s*.52,0,.12),bevel=.02) for s in (-1,1)],*[box((1.6,.24,.1),'plank_d',(0,-1.75+.7*i,.04),(0,0,R(i).uniform(-5,5)),bevel=.025) for i in range(6)]); return M
def mush_big():
    M=one('p_mush_big',10,ao_dist=1.); M.add('root',tube(curve([(0,0,-.2),(.15,.05,1.0),(.05,.0,2.3)],10),lerp_list([.36,.24,.2],10),'mush_s',12),lathe([(0,.75),(.55,.68),(1.05,.4),(1.35,.0),(1.3,-.08),(1.1,.02),(.3,.1),(0,.1)],'mush',(.05,0,2.2),(6,4,0),seg=24,noise_amt=.05,noise_scale=1.5),*[ball(r,'mush_c',(.05+math.cos(a)*d,math.sin(a)*d,2.2+z),scale=(1,1,.4),sub=2) for a,d,z,r in ((0,.5,.68,.16),(1.4,.75,.56,.2),(2.7,.4,.72,.12),(3.8,.85,.48,.17),(5.1,.65,.62,.14),(4.4,1.15,.26,.12),(.7,1.15,.28,.11))],lathe([(.32,.0),(.42,-.12),(.36,-.14),(.24,-.02)],'mush_s',(.07,0,1.75),seg=16,noise_amt=.03)); return M
def mush_s():
    M=one('p_mush_s',11); r=R(4)
    for i in range(7): a=i*.9; d=.08+.05*i; h=r.uniform(.12,.42); c=h*.42; x,y=math.cos(a)*d,math.sin(a)*d; M.add('root',tube([(x,y,-.05),(x*1.15,y*1.15,h)],[.03,.02],'mush_s',6),lathe([(0,c*.8),(c*.6,c*.6),(c,0),(c*.5,.0),(0,.02)],'mush_c',(x*1.15,y*1.15,h),(y*60,-x*60,0),seg=12))
    return M
def reed():
    M=one('p_reed',12); r=R(6)
    for i in range(11): a=r.uniform(0,6.28); d=r.uniform(0,.35); x,y=math.cos(a)*d,math.sin(a)*d; h=r.uniform(1.1,2.1); M.add('root',tube([(x,y,-.1),(x*1.2,y*1.2,h*.6),(x*1.7,y*1.7,h)],[.018,.014,.006],'leaf_t',5)); 
    M.add('root',*[cyl(.045,.045,.28,'wood_d',(x,y,z),seg=8,bevel=.03) for x,y,z in ((.1,.15,1.6),(-.2,.05,1.85),(.05,-.22,1.45))],*[horn([(0,0,0),(math.cos(a)*.3,math.sin(a)*.3,.8),(math.cos(a)*.75,math.sin(a)*.75,.95)],.05,.004,'leaf_t',7,4,flat=.3) for a in [k*.9 for k in range(7)]]); return M
def fern(name,m,seed):
    def f():
        M=one(name,seed); r=R(seed)
        for i in range(9): a=i*.7+r.random()*.3; l=r.uniform(.5,.95); M.add('root',prism([(-.02,0),(.02,0),(.13,l*.3),(.15,l*.55),(.07,l*.85),(0,l),(-.07,l*.85),(-.15,l*.55),(-.13,l*.3)],.012,m,(0,0,0),(-r.uniform(28,62),0,math.degrees(a)),.003,1,bend=0))
        return M
    return f
def log(name,m,seed): 
    def f(): M=one(name,seed); M.add('root',tube(curve([(-1.5,0,.25),(0,.1,.3),(1.5,-.05,.24)],10),lerp_list([.33,.3,.26],10),m,12,noise_amt=.18),cyl(.24,.24,.02,'stump_in',(1.63,-.055,.24),(0,90,0),seg=14),cyl(.3,.3,.02,'stump_in',(-1.66,0,.25),(0,90,0),seg=14),horn([(.4,.1,.5),(.5,.2,.85),(.62,.2,1.1)],.1,.03,m,6,6)); return M
    return f
def ruin(name,m,seed,burnt=False):
    def f():
        M=one(name,seed,ao_dist=1.4); r=R(seed)
        for w,(cx,cy,rot,L) in enumerate(((0,2.4,0,6.),(-3,0,90,4.8),(3,.8,90,3.2))):
            for i in range(8-w*2):
                l=L*(1 if i<3 else r.uniform(.35,.95)); o=(L-l)/2*r.choice((-1,1)); x,y=(cx+o,cy) if rot==0 else (cx,cy+o); M.add('root',cyl(.2,.2,l,m[(i+w)%len(m)],(x,y,.15+i*.36),(0,90,rot),seg=9,bevel=.04,noise_amt=.04,noise_scale=1.5))
        M.add('root',box((.3,.3,4.2),m[0],(-3,2.4,1.8),(3,4,0),bevel=.05),box((.26,.26,5.5),m[-1],(.3,.6,1.6),(12,62,24),bevel=.05),box((1.3,1.1,1.5),'stone_w',(1.8,1.5,.7),bevel=.09,cuts=2,noise_amt=.09,noise_scale=1.4),box((.6,.6,1.8),'stone_w',(2.0,1.7,2.2),(3,5,0),bevel=.07,cuts=2,noise_amt=.07,noise_scale=1.6),box((.62,.08,.5),'lava' if burnt else 'char',(1.8,.93,.75),bevel=.02)); return M
    return f
def wall():
    M=one('p_wall',21,ao_dist=1.4); r=R(3)
    for row in range(6):
        x=-3.0+.5*(row%2)
        while x<3.0:
            w=r.uniform(.8,1.3)
            if row<3 or r.random()<.75-.16*(row-3)-abs(x)*.08: M.add('root',box((w-.05,.85+r.uniform(-.06,.08),.62),'stone_b',(x+w/2,r.uniform(-.05,.05),.3+row*.64),(r.uniform(-2,2),r.uniform(-2,2),r.uniform(-3,3)),bevel=.07))
            x+=w
    M.add('root',*[lathe([(.05,.0),(.075,-.1),(0,-.6-.2*(i%3))],'ice',(-2.4+i*.8,.5,2.5-.3*(i%2)),seg=5,sharp=10) for i in range(7)]); return M
def pillar():
    M=one('p_pillar',22,ao_dist=1.); M.add('root',box((1.7,1.7,.5),'stone_b',(0,0,.2),bevel=.08),lathe([(.62,.4),(.55,.6),(.5,3.4),(.58,3.7),(.75,3.9),(.72,4.1),(0,4.1)],'stone_b',seg=8,sharp=20),torus(.56,.06,'gold',(0,0,.75),seg=20,rseg=6),torus(.53,.05,'gold',(0,0,3.35),seg=20,rseg=6),lathe([(.3,0),(.42,.1),(.4,.3),(.2,.3)],'iron',(0,0,4.1),seg=12),lathe([(.3,0),(.36,.3),(.2,.8),(.06,1.25),(0,1.4)],'g_vio',(0,0,4.3),seg=9,noise_amt=.09,noise_scale=2.5)); return M
def idol(name='p_idol',glow='ember',h=4.2):
    def f():
        M=one(name,23,ao_dist=1.); w=.62; M.add('root',lathe([(0,-.2),(w*1.05,-.2),(w*1.05,.5),(w*.98,.6),(w,1.6),(w*.88,1.7),(w*.95,1.8),(w*1.02,h*.62),(w*.8,h*.66),(w*.9,h*.7),(w*.95,h*.88),(w*.7,h*.95),(0,h*1.05)],'wood',seg=20,noise_amt=.02,noise_scale=2),*[torus(w*1.03,.05,'gold',(0,0,z),seg=24,rseg=6) for z in (.55,1.7,h*.64)])
        for s in (-1,1): M.add('root',ball(.13,'char',(s*.23,.54,h*.8),scale=(1.25,.5,.85),sub=2),ball(.095,glow,(s*.23,.585,h*.8),scale=(1.25,.5,.75),sub=2),prism([(-.22,-.03),(.2,.02),(.18,.12),(-.18,.1)],.14,'wood_d',(s*.24,.56,h*.8+.15),(0,s*-14,0),.03),horn([(s*.05,.66,h*.7),(s*.28,.66,h*.68),(s*.5,.5,h*.72)],.1,.03,'wood_d',9,8),tube(curve([(s*.62,.1,h*.58),(s*.72,.35,h*.44),(s*.25,.62,h*.36)],10),lerp_list([.17,.15,.13],10),'wood_l',9))
        M.add('root',prism([(-.08,.3),(.08,.3),(.13,-.12),(0,-.18),(-.13,-.12)],.24,'wood_l',(0,.58,h*.78),(-6,0,0),.04),prism([(-.3,0),(.3,0),(.2,-.7),(0,-1.0),(-.2,-.7)],.14,'wood_d',(0,.6,h*.67),(5,0,0),.04),torus(.26,.05,'copper',(0,.6,h*.36),(90,0,0),seg=22,rseg=7),ball(.21,glow,(0,.56,h*.36),scale=(1,.4,1),sub=2),
            *[box((.05,.08,.13),'wood_l',(math.cos(a)*.38,.6-.12*abs(math.cos(a)),h*.36+math.sin(a)*.38),(0,90-math.degrees(a),0),bevel=.015) for a in [k*PI/4 for k in range(8)]],lathe([(0,.0),(1.3,.0),(1.25,.2),(.8,.3),(0,.3)],'stone',seg=14,sharp=22,noise_amt=.06,noise_scale=1.4)); return M
    return f
def heart():
    M=one('p_heart',24,ao_dist=.7); M.add('root',blob([ball(.62,'cloth_v',(0,0,1.5),scale=(1,.9,1.1)),ball(.42,'cloth_v',(.35,0,1.95)),ball(.4,'cloth_v',(-.34,.05,1.9)),horn([(0,0,1.1),(.05,0,.6),(-.05,.05,.2)],.4,.2,'cloth_v',8,9),*[horn([(math.cos(a)*.2,math.sin(a)*.2,.5),(math.cos(a)*.75,math.sin(a)*.75,.3),(math.cos(a)*1.5,math.sin(a)*1.5,-.1)],.2,.04,'bark_d',10,7) for a in [k*.9 for k in range(7)]],*[horn([(math.cos(a)*.3,math.sin(a)*.3,2.1),(math.cos(a)*.5,math.sin(a)*.5,2.6),(math.cos(a)*.3,math.sin(a)*.3,3.0+.2*(k%2))],.13,.03,'bark_d',8,7) for k,a in enumerate((.3,2.2,4.1))]],.075,3,.45,noise_amt=.03,noise_scale=2.4))
    M.add('root',*[tube(curve([(math.cos(a)*.1,.0+math.sin(a)*.1,.7),(math.cos(a)*.6,math.sin(a)*.56,1.3),(math.cos(a+.5)*.6,math.sin(a+.5)*.56,1.8),(math.cos(a+.3)*.3,math.sin(a+.3)*.3,2.2)],14),lerp_list([.03,.05,.045,.02],14),'g_vio',6) for a in [k*1.05 for k in range(6)]]); return M
def chest(name,m,trim,glow):
    def f():
        M=one(name,25,ao_dist=.4); J=M.joint; J('base',(0,0,0)); J('lid',(0,-.36,.52),'base'); M.add('base',box((1.1,.72,.5),m,(0,0,.27),bevel=.03),*[box((.09,.76,.54),trim,(x,0,.27),bevel=.02) for x in (-.42,.42)],box((1.14,.76,.07),trim,(0,0,.05),bevel=.02),box((.95,.58,.06),glow,(0,0,.5),bevel=.01))
        M.add('lid',lathe([(0,-.55),(.36,-.55),(.36,.55),(0,.55)],m,(0,0,.53),(0,90,0),seg=20,arc=180,sharp=30).moved(Matrix.Identity(4)),*[tube([(x,.38*math.cos(a),.53+.38*math.sin(a)) for a in [k*PI/12 for k in range(13)]],.04,trim,6) for x in (-.42,.42,0)],box((.2,.09,.24),trim,(0,.38,.5),bevel=.02),ball(.05,glow,(0,.43,.5),scale=(1,.5,1.2),sub=2)); return M
    return f
def altar():
    M=one('p_altar',26,ao_dist=.8); M.add('root',lathe([(0,0),(1.0,.0),(.95,.22),(.7,.26),(.62,.75),(.8,.9),(.78,1.02),(0,1.02)],'stone_d',seg=8,sharp=20,noise_amt=.03,noise_scale=2),lathe([(.0,.06),(.5,.06),(.6,.18),(.56,.18),(.44,.1)],'gold',(0,0,1.0),seg=20),cyl(.5,.5,.03,'g_red',(0,0,1.12),seg=20,bevel=.004),*[horn([(math.cos(a)*.72,math.sin(a)*.72,.95),(math.cos(a)*.95,math.sin(a)*.95,1.4),(math.cos(a)*.7,math.sin(a)*.7,1.95)],.12,.012,'bone',9,7) for a in (.78,2.36,3.93,5.5)],*[box((.1,.05,.18),'g_red',(math.cos(a)*.665,math.sin(a)*.665,.5),(0,0,math.degrees(a)-90),bevel=.01) for a in [k*PI/4+.39 for k in range(8)]]); return M
def well():
    M=one('p_well',27,ao_dist=.7); r=R(2)
    for row in range(3):
        for i in range(12): a=(i+.5*(row%2))*PI/6; M.add('root',box((.5,.3,.3),'stone',(math.cos(a)*.95,math.sin(a)*.95,.15+row*.29),(0,0,math.degrees(a)+90),bevel=.06,jit=.012,seed=i+row*20))
    M.add('root',cyl(.82,.82,.04,'water',(0,0,.62),seg=22),*[box((.14,.14,2.3),'plank_d',(s*1.0,0,1.3),bevel=.03) for s in (-1,1)],cyl(.09,.09,2.2,'plank',(0,0,1.75),(0,90,0),seg=10),*[box((2.7,1.1,.08),'plank_d',(0,s*.42,2.62),(s*-38,0,0),bevel=.02) for s in (-1,1)],tube([(0,0,1.75),(0,0,1.1)],.025,'rope',6),lathe([(.0,0),(.15,0),(.2,.3),(.18,.3),(.14,.05)],'plank',(0,0,.85),seg=12),torus(.19,.02,'iron',(0,0,1.08),seg=16,rseg=5)); return M
def portal():
    M=one('p_portal',28,ao_dist=1.4)
    M.add('root',*[box((.95,.95,.7),'stone_d',(s*2.3,0,.3),bevel=.1) for s in (-1,1)],*[tube(curve([(s*2.3,0,.4),(s*2.45,0,1.8),(s*2.2,0,3.4),(s*1.2,0,4.6),(0,0,5.0)],16),lerp_list([.42,.38,.36,.34,.32],16),'wood_d',10,noise_amt=.12) for s in (-1,1)],*[torus(.45,.06,'gold',(s*x,0,z),(0,s*ry,0),seg=18,rseg=6) for s in (-1,1) for x,z,ry in ((2.42,1.6,4),(2.28,3.1,-14),(1.3,4.52,-58))],*[box((.1,.12,.4),'g_cyan',(s*x,.38,z),(0,s*ry,0),bevel=.02) for s in (-1,1) for x,z,ry in ((2.42,1.1,4),(2.45,2.3,0),(1.85,3.95,-36))])
    M.add('root',ball(.42,'wood_l',(0,.1,5.1),scale=(1,.8,1.1),sub=3),*[ball(.08,'g_cyan',(s*.15,.42,5.15),scale=(1.2,.5,.8),sub=2) for s in (-1,1)],*[horn([(s*.25,.05,5.35),(s*.6,.0,5.75),(s*.5,.0,6.2)],.11,.015,'bone',9,7) for s in (-1,1)],prism([(-.07,.1),(.07,.1),(.09,-.14),(-.09,-.14)],.16,'wood',(0,.42,5.02),bevel=.03)); return M
def wagon():
    M=one('p_wagon',29,ao_dist=.9); M.add('root',box((3.0,1.7,.22),'plank',(0,0,.85),bevel=.04),*[p for s in (-1,1) for x in (-1.0,1.0) for p in (torus(.55,.08,'plank_d',(x,s*.98,.58),(90,0,0),seg=20,rseg=6),cyl(.13,.13,.18,'iron',(x,s*.98,.58),(90,0,0),seg=10),*[box((.06,.06,.98),'plank',(x,s*.98,.58),(0,a,0),bevel=.01) for a in (0,45,90,135)])],box((3.0,.12,.9),'plank_d',(0,.8,1.35),bevel=.03),box((3.3,.6,.1),'plank',(0,1.05,1.82),bevel=.03),*[box((.12,.12,2.3),'wood_r',(x,y,2.0),bevel=.025) for x in (-1.4,1.4) for y in (-.75,.8)])
    for i in range(7):
        x0=-1.75+i*.5; M.add('root',prism([(1.2,3.0),(1.15,3.06),(0,3.65),(-1.05,3.1),(-1.1,3.02),(0,3.55)],.5,['cloth_r','linen'][i%2],(x0+.25,0,0),(0,0,90),.01,1),prism([(-.25,0),(.25,0),(0,-.32)],.03,['cloth_r','linen'][i%2],(x0+.25,1.19,3.05),bevel=.006))
    M.add('root',*lantern(-1.35,1.15,2.55),*lantern(1.35,1.15,2.55),*[cyl(.09,.11,.26,m,(x,1.05,2.0),seg=10) for x,m in ((-1.1,'g_green'),(-.8,'copper'),(-.5,'g_vio'))],*[ball(.12,m,(x,1.05,1.97),sub=2) for x,m in ((.5,'cloth_r'),(.75,'leaf_y'),(1.0,'cloth_r'),(.62,'gold'))],box((.5,.4,.35),'plank',(-.9,-.2,1.13),bevel=.03),box((.42,.5,.5),'plank_d',(1.0,-.2,1.2),bevel=.03),cyl(.28,.24,.7,'plank',(1.95,.6,.36),seg=14),torus(.285,.025,'iron',(1.95,.6,.55),seg=18,rseg=5)); return M
def fire():
    M=one('p_campfire',30); M.add('root',*[ball(.2,'stone',(math.cos(a)*.75,math.sin(a)*.75,.08),scale=(1.1,1,.8),sub=2,noise_amt=.05,noise_scale=4,sharp=30) for a in [k*PI/5 for k in range(10)]],*[tube([(math.cos(a)*.6,math.sin(a)*.6,.08),(math.cos(a)*-.08,math.sin(a)*-.08,.75)],[.1,.07],'char',8,noise_amt=.2) for a in [k*2*PI/6 for k in range(6)]],lathe([(0,.1),(.5,.06),(.55,0)],'lava',seg=14,noise_amt=.05,noise_scale=5)); return M
def urn():
    M=one('p_urn',31); M.add('root',lathe([(0,0),(.17,0),(.28,.2),(.3,.38),(.22,.55),(.15,.62),(.2,.7),(.16,.7),(.1,.6)],'rust',seg=18),torus(.29,.018,'linen',(0,0,.42),seg=22,rseg=5),torus(.27,.012,'linen',(0,0,.22),seg=22,rseg=5),*[prism([(-.05,-.05),(0,.06),(.05,-.05)],.02,'linen',(math.cos(a)*.3,math.sin(a)*.3,.32),(0,0,math.degrees(a)-90),.003) for a in [k*PI/5 for k in range(10)]]); return M
def bell():
    M=one('p_bell',32,ao_dist=.9); M.add('root',*[box((.22,.22,3.1),'plank_d',(s*.95,0,1.5),(0,s*-5,0),bevel=.04) for s in (-1,1)],box((2.3,.26,.24),'plank',(0,0,3.05),bevel=.04),lathe([(0,.95),(.16,.93),(.3,.78),(.34,.45),(.46,.12),(.6,.0),(.54,.0),(.4,.14),(0,.7)],'copper',(0,0,1.85),seg=24),torus(.36,.025,'gold',(0,0,2.32),seg=24,rseg=6),torus(.56,.03,'gold',(0,0,1.93),seg=26,rseg=6),ball(.13,'iron',(0,0,1.88),sub=2),*[box((.05,.04,.14),'g_red',(math.cos(a)*.44,math.sin(a)*.44,2.12),(0,0,math.degrees(a)-90),bevel=.008) for a in [k*PI/4 for k in range(8)]]); return M
def feather():
    M=one('p_feather',33); 
    for k,(m,w,l) in enumerate((('fire',.26,1.5),('ember',.17,1.15),('g_yel',.08,.8))): M.add('root',prism([(-.02,0),(.02,0),(w*.8,l*.35),(w,l*.62),(w*.55,l*.88),(0,l),(-w*.55,l*.88),(-w,l*.62),(-w*.8,l*.35)],.03+.02*k,m,(0,0,.1),bevel=.008))
    M.add('root',ball(.12,'g_cyan',(0,0,1.02),scale=(1,.45,1),sub=2),torus(.14,.02,'gold',(0,0,1.02),(90,0,0),seg=18,rseg=6)); return M
def small(name,*ps):
    def f(): M=one(name,34); M.add('root',*[p() for p in ps]); return M
    return f
def stupa():
    M=one('p_stupa',35,ao_dist=.6); M.add('root',lathe([(0,0),(.42,.0),(.46,.08),(.36,.16),(.42,.35),(.58,.85),(.62,1.0),(.56,1.0),(.5,.8),(.36,.36),(0,.32)],'wood',seg=22,noise_amt=.01),*[torus(r,.035,'gold',(0,0,z),seg=26,rseg=6) for r,z in ((.44,.38),(.61,.96))],*[box((.06,.05,.16),'g_cyan',(math.cos(a)*.53,math.sin(a)*.53,.66),(0,0,math.degrees(a)-90),bevel=.01) for a in [k*PI/4 for k in range(8)]],lathe([(0,-.05),(.3,-.02),(.2,0)],'g_cyan',seg=16)); return M
def bush(name,m,seed):
    def f(): M=one(name,seed); r=R(seed); M.add('root',*[ball(r.uniform(.3,.5),m,(math.cos(i*1.6)*.4*(i>0),math.sin(i*1.6)*.4*(i>0),.28+.1*(i==0)),scale=(1.1,1.1,.85),sub=2,noise_amt=.24,noise_scale=2.6,seed=i,sharp=22) for i in range(5)]); return M
    return f
def bonepile():
    from m_enemies import skull,bonep
    M=one('p_bones',37); r=R(5); M.add('root',*skull('bone_d',.1,.2,.17,.17,'char'),*[bonep((r.uniform(-.6,.6),r.uniform(-.5,.5),.05),(r.uniform(-.7,.7),r.uniform(-.6,.6),.1),.03,'bone_d') for _ in range(7)],*[torus(.22,.018,'bone_d',(-.3,-.1+.12*i,.12),(90,0,0),seg=12,rseg=5,arc=190) for i in range(4)]); return M
def barrel(): M=one('p_barrel',38); M.add('root',lathe([(0,0),(.32,0),(.4,.3),(.42,.5),(.4,.7),(.32,1.0),(.28,1.0),(.27,.93),(0,.93)],'plank',seg=16,sharp=30),*[torus(r,.025,'iron',(0,0,z),seg=20,rseg=5,scale=(1,1,1.5)) for r,z in ((.375,.2),(.375,.8))]); return M
def barrel_fire(): M=one('p_barrel_fire',39); M.add('root',lathe([(0,0),(.32,0),(.4,.3),(.42,.5),(.4,.7),(.32,1.0),(.28,1.0),(.27,.93),(0,.93)],'cloth_r',seg=16,sharp=30),*[torus(r,.03,'iron',(0,0,z),seg=20,rseg=5,scale=(1,1,1.5)) for r,z in ((.375,.2),(.375,.8))],prism([(-.12,-.1),(.12,-.1),(.1,.05),(.03,.02),(0,.2),(-.05,.02),(-.1,.06)],.05,'fire',(0,.41,.5),bevel=.01),cyl(.02,.02,.2,'rope',(0,0,1.02),seg=6)); return M
def all_models():
    d={}
    for n,m,s,k in (('p_rock_a','stone',1.5,41),('p_rock_b','stone',.8,42),('p_rock_c','stone',.35,43),('p_rock_g','stone_g',1.9,44),('p_rock_o','stone_o',1.5,45),('p_rock_d','stone_b',1.5,46)): d[n]=rock(n,m,s,k)
    d['p_cliff']=rock('p_cliff','stone_g',4.2,47,1.25,4); d['p_cliff_o']=rock('p_cliff_o','stone_o',4.2,48,1.2,4); d['p_cliff_d']=rock('p_cliff_d','stone_b',4.2,49,1.35,4); d['p_cliff_s']=rock('p_cliff_s','stone',4.,50,1.1,4)
    d['p_crystal_a']=crystals('p_crystal_a','malach',51,7,4.2,.62); d['p_crystal_b']=crystals('p_crystal_b','malach',52,6,1.7,.28); d['p_ice_a']=crystals('p_ice_a','ice',53,7,3.4,.42,'snow'); d['p_ice_b']=crystals('p_ice_b','ice',54,6,1.2,.18,'snow')
    d['p_tree_swamp_a']=tree_swamp('p_tree_swamp_a',61,9.5); d['p_tree_swamp_b']=tree_swamp('p_tree_swamp_b',62,7.5); d['p_tree_burnt_a']=tree_burnt('p_tree_burnt_a',63,8.5); d['p_tree_burnt_b']=tree_burnt('p_tree_burnt_b',64,6.); d['p_pine_a']=pine('p_pine_a',65,9.); d['p_pine_b']=pine('p_pine_b',66,6.)
    d['p_spire_a']=spire('p_spire_a',67,9.); d['p_spire_b']=spire('p_spire_b',68,5.5); d['p_ribs']=ribs; d['p_frame']=frame; d['p_lamp']=lamp; d['p_cart']=cart; d['p_rails']=rails; d['p_mush_big']=mush_big; d['p_mush_s']=mush_s; d['p_reed']=reed
    d['p_fern_t']=fern('p_fern_t','leaf_t',71); d['p_fern_g']=fern('p_fern_g','leaf',72); d['p_fern_c']=fern('p_fern_c','char',73); d['p_log']=log('p_log','bark',74); d['p_log_c']=log('p_log_c','char',75); d['p_ruin']=ruin('p_ruin',['plank','plank_d'],76); d['p_ruin_c']=ruin('p_ruin_c',['char','plank_d'],77,True); d['p_wall']=wall; d['p_pillar']=pillar
    d['p_idol']=idol(); d['p_heart']=heart; d['p_chest']=chest('p_chest','plank','gold','fire'); d['p_chest_c']=chest('p_chest_c','cloth_v','black_i','g_vio'); d['p_altar']=altar; d['p_well']=well; d['p_portal']=portal; d['p_wagon']=wagon; d['p_campfire']=fire; d['p_urn']=urn; d['p_bell']=bell; d['p_feather']=feather; d['p_stupa']=stupa; d['p_bones']=bonepile; d['p_barrel']=barrel; d['p_barrel_fire']=barrel_fire
    d['p_bush_g']=bush('p_bush_g','leaf',81); d['p_bush_t']=bush('p_bush_t','leaf_t',82)
    d['p_coin']=small('p_coin',lambda:cyl(.16,.16,.045,'gold',(0,0,0),(90,0,0),seg=16,bevel=.012),lambda:box((.1,.055,.1),'gold',(0,0,0),(0,45,0),bevel=.01)); d['p_apple']=small('p_apple',lambda:lathe([(0,-.16),(.09,-.17),(.18,-.06),(.19,.05),(.12,.14),(0,.1)],'g_red',seg=16),lambda:tube([(0,0,.1),(.03,0,.2)],[.015,.01],'wood_d',5),lambda:prism([(0,0),(.06,.05),(.13,.03),(.07,-.02)],.01,'g_green',(.02,0,.17),bevel=.003)); d['p_ember']=small('p_ember',lambda:ball(.14,'ember',scale=(1,1,1.2),sub=1,sharp=10))
    return d
