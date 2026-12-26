# Говорящий дуб на Заставе: дупло вместо рта, внутри угли, рядом колесо с картами.
from lib import *
import palette
C=math.cos; S=math.sin; TAU=math.tau; PI=math.pi
def oak():
    M=Model('h_oak',seed=41,ao_dist=1.8); J=M.joint; r=random.Random(5)
    tr=curve([(0,0,-.5),(.06,-.02,1.6),(-.12,-.1,3.6),(.12,-.25,5.6)],20); ps=[tube(tr,lerp_list([1.85,1.42,1.34,1.3,.95],20),'bark',18)]
    for i in range(10): a=i*.63+.3; L=r.uniform(2.3,3.1); ps.append(horn([(C(a)*.9,S(a)*.9,1.2),(C(a)*1.7,S(a)*1.7,.42),(C(a)*L,S(a)*L,-.2)],.52,.1,'bark',12,9))
    tips=[]
    for i in range(8):
        a=i*.785+.2; p=tr[15+i%4]; L=r.uniform(2.2,3.1); q=[p,p+V((C(a)*L*.5,S(a)*L*.5,.5)),p+V((C(a+.3)*L,S(a+.3)*L,1.3+.3*(i%3)))]; ps.append(horn(q,.46,.1,'bark',12,9)); tips+=[q[1]+V((0,0,.7)),q[2]]
    # лицо: надбровья, скулы, нос-сучок
    ps+=[ball(.36,'bark',(s*.62,1.12,2.42),scale=(1,.75,.8),sub=3) for s in (-1,1)]+[horn([(0,1.1,2.72),(.03,1.72,2.5),(.08,2.02,2.2),(.05,2.06,2.02)],.24,.17,'bark',12,10),ball(.2,'bark',(.06,2.0,2.1),scale=(1.15,1,.95),sub=3)]
    ps.append(torus(.6,.15,'bark',(0,1.33,1.62),(78,0,0),seg=28,rseg=9,scale=(1.12,.72,1)))
    M.add('root',blob(ps,.1,3,.5,noise_amt=.055,noise_scale=1.7))
    # кора бороздами и мох
    for i in range(26):
        a=r.uniform(0,TAU) if i>8 else r.choice([r.uniform(-.7,.6),r.uniform(2.6,3.9)]); z=r.uniform(.6,4.6); R=1.45-.06*z
        if abs(C(a))<.75 and S(a)>0 and 1.<z<3.6: continue
        M.add('root',horn([(C(a)*R,S(a)*R,z-.5),(C(a+.05)*(R+.05),S(a+.05)*(R+.05),z),(C(a)*R*.97,S(a)*R*.97,z+.55)],.08,.03,'bark_d',7,6))
    M.add('root',*[ball(.3+.12*(i%3),'moss',(C(a)*1.9,S(a)*1.9,.3),(0,0,0),(1.2,1.2,.4),sub=2,noise_amt=.07,noise_scale=5,seed=i) for i,a in enumerate([.2,1.0,2.3,3.3,4.2,5.2])])
    # усы из мха
    for s in (-1,1):
        for k in range(4): M.add('root',horn([(s*.04,1.8,2.02-.04*k),(s*(.4+.05*k),1.8,1.97-.1*k),(s*(.78+.05*k),1.54,2.03-.15*k),(s*(1.04+.05*k),1.3,2.26-.19*k)],.15,.025,['moss','leaf'][k%2],10,8,flat=.7))
    # рот: тьма, внутри жар
    J('mouth',(0,1.3,1.86),'root'); M.add('mouth',ball(.6,'char',(0,1.16,1.6),(12,0,0),(1.02,.55,.62),sub=4))
    J('coals',(0,1.3,1.4),'root'); M.add('coals',*[ball(r.uniform(.07,.12),['ember','fire','char'][i%3],(r.uniform(-.34,.34),1.42+r.uniform(-.06,.05),1.34+r.uniform(-.02,.06)),sub=1) for i in range(15)])
    J('jaw',(0,1.1,1.5),'root'); lip=curve([(-.66,1.18,1.6),(-.5,1.5,1.33),(0,1.66,1.2),(.5,1.5,1.33),(.66,1.18,1.6)],18)
    M.add('jaw',tube(lip,lerp_list([.1,.15,.17,.15,.1],18),'bark',10,noise_amt=.02),*[prism([(-.06,0),(.06,0),(.045,.13),(-.04,.15)],.07,'birch',(x,1.5-abs(x)*.34,1.33+abs(x)*.16),(80,0,0),.012) for x in (-.3,.24)])
    for i in range(13): x=-.6+.1*i; d=.62+.5*(1-abs(x)*1.35)+.1*(i%2); M.add('jaw',horn([(x,1.62-abs(x)*.42,1.24+abs(x)*.22),(x*1.05,1.72-abs(x)*.4,1.0),(x*.86,1.66-abs(x)*.3,1.2-d)],.125,.02,['moss','leaf','moss'][i%3],9,6,flat=.7))
    # глаза и брови
    mat('oiris','5f9a1e',.4,0,.5,0,.05)
    for s,k in ((-1,'l'),(1,'r')):
        M.add('root',ball(.235,'linen',(s*.44,1.23,2.98),scale=(1.08,.7,.98),sub=3),torus(.24,.055,'bark_d',(s*.44,1.31,2.98),(84,0,s*-10),seg=22,rseg=7,scale=(1.08,1,1)))
        J('eye_'+k,(s*.44,1.23,2.98),'root'); M.add('eye_'+k,ball(.14,'oiris',(s*.43,1.352,2.97),scale=(1,.42,1),sub=3),ball(.085,'char',(s*.43,1.398,2.97),scale=(1,.4,1.1),sub=2),ball(.022,'white',(s*.43+.03,1.42,3.02),sub=1))
        J('lid_'+k,(s*.44,1.23,2.98),'root'); M.add('lid_'+k,lathe([(0,.262),(.12,.232),(.2,.165),(.245,.07),(.258,0),(.24,0),(.0,.2)],'bark',(s*.44,1.235,2.98),(-14,0,0),seg=20,scale=(1.08,.8,1)))
        J('brow_'+k,(s*.44,1.45,3.36),'root'); M.add('brow_'+k,horn([(s*.1,1.5,3.24),(s*.44,1.58,3.38),(s*.9,1.3,3.3)],.13,.06,'bark_d',10,8),*[horn([(s*(.16+.13*i),1.55-.03*i,3.3),(s*(.2+.15*i),1.68-.05*i,3.42),(s*(.28+.17*i),1.7-.07*i,3.36-.05*(i%2))],.085,.015,['moss','leaf'][i%2],6,5) for i in range(6)])
    # руки-ветви
    for s,k in ((-1,'l'),(1,'r')):
        J('arm_'+k,(s*1.05,.2,3.55),'root'); J('hand_'+k,(s*2.3,1.0,3.15),'arm_'+k)
        M.add('arm_'+k,blob([horn([(s*.9,.1,3.7),(s*1.7,.45,3.55),(s*2.3,1.0,3.15)],.3,.15,'bark',12,9)],.05,3,.5,noise_amt=.02),*tuft((s*1.5,.3,3.95),.42,['leaf','moss','leaf_y'],7,int(9+s),.7,14,1))
        M.add('hand_'+k,ball(.17,'bark',(s*2.3,1.0,3.15),sub=2),*[horn([(s*2.3,1.0,3.15),(s*(2.42+.16*C(a)),1.24+.05*i,3.15+.2*S(a)),(s*(2.44+.3*C(a)),1.55+.03*i,3.1+.34*S(a))],.07,.022,'bark',8,6) for i,a in enumerate((-1.3,-.4,.5,1.5))])
    # крона
    mat('oleaf','3d7a34',.85,0,0,0,.2)
    top=[tr[-1]+V((0,0,1.0)),tr[-1]+V((1.3,.4,.5)),tr[-1]+V((-1.2,-.5,.6)),tr[-1]+V((.2,-1.3,.5)),tr[-1]+V((-.2,1.1,.8)),tr[-1]+V((0,0,2.0))]
    J('crown',(0,-.2,5.4),'root')
    for i,t in enumerate(tips+top):
        for k in range(2): w=k*3.0+i*1.3; q=t+V((C(w)*r.uniform(.6,1.1),S(w)*r.uniform(.6,1.1),r.uniform(-.2,.7))); M.add('crown',*tuft(q,r.uniform(.75,1.1),['oleaf','leaf','oleaf','leaf_y' if i%4==0 else 'moss'],7,i*17+k*5,.74,16,1))
    for t in tips[::2]:
        for k in range(3): p=t+V((r.uniform(-.8,.8),r.uniform(-.8,.8),-.9-.2*k)); M.add('crown',lathe([(0,-.16),(.06,-.12),(.09,-.02),(.085,.05),(0,.06)],'gold',tuple(p),seg=9),lathe([(.1,.03),(.1,.07),(.05,.12),(.012,.14),(.012,.22),(0,.22)],'wood_d',tuple(p),seg=9))
    # колесо карт
    M.add('root',box((.2,.2,2.1),'plank_d',(-2.75,1.55,.85),(0,0,20),bevel=.03),box((.9,.6,.16),'plank_d',(-2.75,1.5,.06),(0,0,20),bevel=.04))
    J('wheel',(-2.7,1.78,1.95),'root'); T=Matrix.Translation(V((-2.7,1.78,1.95)))@Euler((0,0,math.radians(20))).to_matrix().to_4x4(); W=[lathe([(0,-.05),(.92,-.05),(.95,-.02),(.95,.02),(.92,.05),(0,.05)],'plank',(0,0,0),(-90,0,0),seg=30),torus(.94,.055,'gold',(0,0,0),(90,0,0),seg=34,rseg=7),lathe([(0,0),(.16,0),(.14,.08),(.05,.14),(0,.14)],'gold',(0,.04,0),(-90,0,0),seg=16)]
    for i in range(8): a=i*PI/4; W+=[box((.3,.03,.44),'linen',(S(a)*.62,.075,C(a)*.62),(0,math.degrees(a),0),bevel=.02),ball(.062,['cloth_r','leaf','g_yel','wood_d'][i%4],(S(a)*.62,.1,C(a)*.62),scale=(1,.35,1.15),sub=2),horn([(S(a+.39)*.94,.0,C(a+.39)*.94),(S(a+.39)*1.03,.03,C(a+.39)*1.03),(S(a+.39)*1.1,.03,C(a+.39)*1.1)],.035,.02,'wood_r',5,6)]
    M.add('wheel',*[w.moved(T) for w in W]); M.add('root',prism([(-.09,.2),(.09,.2),(0,0)],.05,'cloth_r',(-2.74,1.88,2.98),(0,0,20),.01),box((.05,.05,.5),'iron',(-2.72,1.68,2.98),(0,0,20),bevel=.01))
    # пень с колодой
    M.add('root',lathe([(0,.0),(.52,-.1),(.46,.1),(.42,.5),(.44,.58),(0,.58)],'bark',(1.75,2.05,0),seg=16,noise_amt=.03,noise_scale=4),lathe([(0,.58),(.41,.58),(.4,.61),(0,.61)],'stump_in',(1.75,2.05,0),seg=16),*[box((.2,.3,.012),'linen' if i%2 else 'cloth_r',(1.72+.004*i,2.05-.003*i,.62+.013*i),(0,0,18+i*3),bevel=.004) for i in range(8)],*[ball(.05,['ember','fire'][i%2],(1.98+.07*C(i*1.9),2.12+.07*S(i*1.9),.65+.05*(i>3)),sub=1) for i in range(6)])
    return M
def all_models(): return {'h_oak':oak}
