# Спутники: живые зверята с лапами, ушами, хвостами и глазами. Перед смотрит на +Y, рост около единицы, в игре ужимается.
from lib import *
import palette
C,S,TAU=math.cos,math.sin,math.tau
def m3(n,a,b=None,c=None,d=5):
    for s,h in (('',a),('_l',b or a),('_d',c or a)): mat(n+s,h,.9,0,0,d,.13)
m3('hed','8a6a4c','e8cfa6','4a3828'); m3('sq','c8622a','f6e2c4','8a3c18'); m3('har','a79f97','f2ede4','7b726b'); m3('owl','8c6a48','efe0c4','5a4230'); m3('cub','7a4c2c','c99a68','523019'); m3('kit','2b2a35','e9e4dc','1b1a22')
m3('lis','e0722a','fbeedd','43271c'); m3('wol','7c8594','dfe4ea','4d5462'); m3('dom','a5683a','e2b98a','6f4022',5); m3('nrp','9fa9b4','e4e9ee','5f6974',0); m3('frg','5fa83a','d7e79a','3a7426',0); m3('liz','4f9a5a','d9cf86','2b5f46',0)
mat('loaf','e0a04a',.75,0,0,0,.14); mat('loaf_d','a9641f',.8,0,0,0,.14); mat('blush','e8705a',.8,0,0,0,.05); mat('eye_b','120d0c',.08,0,0,0,0); mat('eye_w','ffffff',.2,0,1.2,0,0); mat('nose','241a1a',.25,0,0,0,.03); mat('pink','e58f8f',.6,0,0,0,.06)
mat('gfea','f2b632',.5,.35,0,0,.12); mat('gfea_l','ffe08a',.5,.3,0,0,.1); mat('gfea_d','b86a18',.5,.35,0,0,.12); mat('comb','d8281e',.5,0,0,0,.08); mat('jel','8fb8ff',.15,0,1.1,0,.06); mat('jel_d','c78bff',.2,0,1.6,0,.06); mat('bug','2a2320',.3,.2,0,0,.1); mat('wingc','cfeaff',.1,0,.5,0,.03)
def one(n,seed,**k): return Model(n,seed=seed,ao_dist=.22,edge=.45,**k)
def eyes(x,y,z,r,iris=None,tilt=18):
    o=[]
    for s in (-1,1):
        o+=[ball(r,iris or 'eye_b',(s*x,y,z),(0,0,-s*tilt),(1,.62,1.12),sub=3)]
        if iris: o+=[ball(r*.62,'eye_b',(s*x+s*r*.06,y+r*.42,z),(0,0,-s*tilt),(1,.5,1.25),sub=2)]
        o+=[ball(r*.27,'eye_w',(s*x-r*.3,y+r*(.72 if iris else .6),z+r*.42),sub=2)]
    return o
def fluff(c,r,m,n,L,seed,face=None):  # клочки шерсти по шару, наклонены назад и вниз
    q=random.Random(seed); o=[]
    for i in range(n):
        z=q.uniform(-.75,.95); a=q.uniform(0,TAU); k=math.sqrt(1-z*z); d=V((k*C(a),k*S(a),z))
        if face and d.y>face: continue
        p=V(c)+d*r*.9; t=V((d.x*.5,-.75+d.y*.3,-.45+d.z*.45)).normalized(); o.append(horn([tuple(p),tuple(p+d*L*.35+t*L*.4),tuple(p+d*L*.35+t*L)],L*.33,L*.04,m,4,5,flat=.6))
    return o
def quad(n,seed,m,**o):
    """Четвероногий детёныш: тело из шаров, четыре лапы с коленом, голова с мордой, уши и хвост на своих суставах."""
    M=one(n,seed); L,H,B,W=o.get('L',.5),o.get('H',.34),o.get('B',.2),o.get('W',1.); hr=o.get('hr',.215); hy,hz=L*.5+o.get('hy',.1),H+o.get('hz',.27); lr=o.get('lr',.058); ml,md=m+'_l',m+'_d'
    M.joint('torso',(0,0,H)); M.joint('head',(0,hy-hr*.55,hz-hr*.35),'torso'); M.joint('tail',(0,-L*.5-B*.5,H+B*.3),'torso')
    M.add('torso',blob([ball(B,m,(0,L*.27,H+.02),scale=(W,1.05,1.05)),ball(B*.95,m,(0,0,H),scale=(W*.97,1.2,.97)),ball(B*1.03,m,(0,-L*.28,H),scale=(W,1.05,1.03)),ball(B*.78,ml,(0,L*.36,H-.05),scale=(W*.85,.95,1.05)),ball(B*.72,ml,(0,-.02,H-B*.42),scale=(W*.95,1.7,.7)),tube([(0,L*.3,H+.06),(0,hy-hr*.4,hz-hr*.3)],[B*.75,hr*.62],m,10),*fluff((0,L*.4,H-.02),B*.8,ml,o.get('ruff',10),.1,seed)],.02,3,.55))
    for e,y in (('f',L*.32),('b',-L*.33)):
        for k,s in (('l',-1),('r',1)):
            x=s*B*W*.62; M.joint(f'leg_{e}{k}',(x,y,H-B*.2),'torso'); M.joint(f'shin_{e}{k}',(x,y,H*.45),f'leg_{e}{k}'); th=1.5 if e=='b' else 1.15
            M.add(f'leg_{e}{k}',blob([ball(lr*1.35*th,m,(x,y,H-B*.4),scale=(.85,1.1,1.25)),tube([(x,y,H-B*.4),(x,y,H*.42)],[lr*1.15*th,lr],m,10)],.016,2,.55))
            M.add(f'shin_{e}{k}',blob([tube([(x,y,H*.48),(x,y+.01,.05)],[lr,lr*.92],o.get('sock',m),10),ball(lr*1.25,o.get('paw',ml),(x,y+.035,.045),scale=(1,1.3,.72))],.014,2,.6),*[ball(lr*.24,md,(x+i*lr*.55,y+.035+lr*1.45,.035),sub=1) for i in (-1,0,1)])
    sn=o.get('sn',.13); sr=o.get('sr',.5); c=(0,hy,hz)
    M.add('head',blob([ball(hr,m,c,scale=(1.08,.98,.96)),ball(hr*sr,ml,(0,hy+hr*.72,hz-hr*.32),scale=(1.1,sn/hr*1.5,.78)),*[ball(hr*.42,ml if o.get('cheek',1) else m,(s*hr*.55,hy+hr*.45,hz-hr*.38),scale=(1,.8,.85)) for s in (-1,1)],*o.get('mask',lambda *a:[])(c,hr),*[p for s in (-1,1) for p in fluff((s*hr*.7,hy-.02,hz-hr*.2),hr*.45,m,o.get('chf',5),.1,seed+s,.5)]],.016,3,.6))
    M.add('head',ball(hr*.17,'nose',(0,hy+hr*.72+sn*.98,hz-hr*.2),scale=(1.3,.8,.85),sub=2),*eyes(hr*.46,hy+hr*.84,hz+hr*.12,hr*o.get('er',.22),o.get('iris')),tube(curve([(-hr*.2,hy+hr*.76+sn*.66,hz-hr*.52),(0,hy+hr*.76+sn*.86,hz-hr*.46),(hr*.2,hy+hr*.76+sn*.66,hz-hr*.52)],8),hr*.028,'nose',5))
    for k,s in (('l',-1),('r',1)):
        ex,ez,el,ew,et=o.get('ear',(.62,.72,.2,.085,.25)); a=V((s*hr*ex,hy-hr*.1,hz+hr*ez)); M.joint('ear_'+k,tuple(a),'head'); t=V((s*el*et,-el*.12,el))
        if o.get('round'): M.add('ear_'+k,blob([ball(el*.5,m,tuple(a+V((0,0,el*.2))),scale=(1,.55,1)),ball(el*.33,'pink',tuple(a+V((0,.035,el*.2))),scale=(1,.5,1))],.012,2,.6))
        else: M.add('ear_'+k,horn([tuple(a-V((0,0,.04))),tuple(a+t*.5+V((s*.012,0,0))),tuple(a+t)],ew,ew*.12,m,9,9,flat=.5),horn([tuple(a+V((0,ew*.28,0))),tuple(a+t*.5+V((s*.01,ew*.3,0))),tuple(a+t*.86+V((0,ew*.12,0)))],ew*.6,ew*.08,o.get('earin','pink'),8,7,flat=.4),*([horn([tuple(a+t*.8),tuple(a+t*1.1),tuple(a+t*1.38)],ew*.35,.004,md,5,5)] if o.get('tip') else []))
    M.add('tail',*o['tail'](-L*.5-B*.5,H+B*.3)); 
    if 'extra' in o: o['extra'](M,L,H,B,hy,hz,hr)
    return M
def bush(m,ml,pts,r,n=14,tip=.72): # пышный хвост: толстый посередине, кончик другой
    c=curve(pts,n); rr=[r*(.35+.9*S(min(1,i/n*1.05)*PI*.8)) for i in range(n+1)]; k=int(n*tip)
    return [blob([tube(c[:k+1],rr[:k+1],m,10),tube(c[k:],rr[k:],ml,10),*[horn([tuple(c[i]),tuple(c[i]+(c[min(i+2,n)]-c[i])*1.1+V((r*.9*C(i*2.4),0,r*.9*S(i*2.4)))),tuple(c[i]+(c[min(i+2,n)]-c[i])*1.9+V((r*1.1*C(i*2.4),0,r*1.1*S(i*2.4))))],r*.45,.006,m if i<k else ml,5,5) for i in range(2,n-1)]],.02,2,.55)]
REG={}
def pet(f): REG['pet_'+f.__name__]=f; return f
@pet
def grib(): # ёжик с мухомором на колючках
    def ex(M,L,H,B,hy,hz,hr):
        q=random.Random(4); o=[]
        for i in range(150):
            z=1-1.25*(i+.5)/150; a=i*2.39996; k=math.sqrt(max(0,1-z*z)); d=V((k*C(a),k*S(a),z))
            if d.y>.62 and d.z<.75: continue
            p=V((d.x*.235,d.y*.32-.03,H+.03+d.z*.24)); t=(d+V((0,-.55,.12))).normalized(); l=q.uniform(.12,.17); o.append(horn([tuple(p-d*.03),tuple(p+t*l*.6),tuple(p+t*l)],.021,.002,q.choice(['hed_d','hed_d','hed']),3,5))
        M.add('torso',*o,lathe([(0,0),(.028,0),(.024,.1),(0,.1)],'linen',(.05,-.06,H+.27),(-8,10,0),seg=12),lathe([(0,.09),(.1,.1),(.105,.12),(.07,.175),(0,.2)],'cloth_r',(.05,-.06,H+.27),(-8,10,0),seg=20),*[ball(.017,'white',(.05+.066*C(a)+.02,-.05+.066*S(a),H+.42),scale=(1,1,.5),sub=1) for a in (0,1.3,2.5,3.8,5.1)],prism([(0,0),(.045,.05),(.04,.12),(0,.16),(-.04,.12),(-.045,.05)],.012,'leaf_y',(-.12,-.02,H+.26),(-60,30,40),.003))
    mat('white','f4f1ea',.7,0,0,0,.03)
    return quad('pet_grib',61,'hed',L=.4,H=.24,B=.2,W=1.05,hr=.165,hy=.13,hz=.06,sn=.17,sr=.42,er=.23,lr=.045,ruff=0,chf=0,ear=(.62,.6,.1,.05,.3),round=1,tail=lambda y,z:[ball(.03,'hed',(0,y,z-.04),sub=2)],paw='hed',extra=ex)
@pet
def kolobok(): # живой колобок: лицо, ручки, ножки в лаптях
    M=one('pet_kolobok',62); z0=.52; M.joint('torso',(0,0,z0-.1)); M.joint('head',(0,0,z0),'torso')
    M.add('head',ball(.36,'loaf',(0,0,z0),scale=(1.04,1,.96),sub=5,noise_amt=.012,noise_scale=6),*[tube(curve([(x,-.02+.3*C(b)*k,z0+.345-abs(b)*.0),(x*1.4,.1*k,z0+.34),(x*1.9,.2*k,z0+.29)],7),lerp_list([.004,.014,.004],7),'loaf_d',5) for x,b,k in ((-.06,0,1),(.05,0,-1),(.13,0,1))],*eyes(.115,.318,z0+.07,.062),*[ball(.055,'blush',(s*.205,.285,z0-.05),(0,0,-s*32),(1,.35,.7),sub=2) for s in (-1,1)],tube(curve([(-.1,.335,z0-.07),(0,.362,z0-.115),(.1,.335,z0-.07)],10),.012,'nose',6),ball(.035,'loaf_d',(0,.37,z0+.0),scale=(1,.7,.8),sub=2),*[tube(curve([(s*.06,.325,z0+.155),(s*.115,.318,z0+.18),(s*.17,.295,z0+.16)],6),lerp_list([.006,.014,.006],6),'loaf_d',5) for s in (-1,1)],lathe([(0,.0),(.13,-.01),(.2,-.05),(.17,.02),(.1,.05),(0,.06)],'snow',(0,-.02,z0+.335),seg=20,noise_amt=.02,noise_scale=9))
    for k,s in (('l',-1),('r',1)):
        M.joint('arm_'+k,(s*.34,.03,z0-.03),'torso'); M.joint('thigh_'+k,(s*.13,0,.24),'root'); M.joint('shin_'+k,(s*.13,0,.14),'thigh_'+k)
        M.add('arm_'+k,tube(curve([(s*.33,.03,z0-.03),(s*.43,.07,z0-.1),(s*.45,.14,z0-.06)],8),.03,'loaf',8),ball(.05,'loaf',(s*.45,.16,z0-.05),sub=2)); M.add('thigh_'+k,tube([(s*.13,0,.26),(s*.13,0,.13)],.035,'linen',9)); M.add('shin_'+k,tube([(s*.13,0,.15),(s*.13,0,.05)],.036,'linen',9),*[torus(.038,.007,'rope',(s*.13,0,z),seg=12,rseg=4) for z in (.08,.11)],blob([ball(.055,'hay',(s*.13,.035,.04),scale=(1,1.6,.72))],.01,2,.7))
    return M
@pet
def tykva(): # бельчонок с тыквенной семечкой
    return quad('pet_tykva',63,'sq',L=.36,H=.3,B=.165,hr=.19,hy=.1,hz=.27,sn=.1,sr=.42,er=.26,lr=.045,ear=(.55,.7,.17,.06,.2),tip=1,ruff=6,sock='sq',paw='sq_d',tail=lambda y,z:bush('sq','sq_l',[(0,y+.05,z-.04),(0,y-.14,z+.05),(0,y-.2,z+.32),(0,y-.13,z+.6),(0,y-.3,z+.72)],.135),extra=lambda M,L,H,B,hy,hz,hr:M.add('head',prism([(0,-.03),(.02,0),(.015,.04),(0,.055),(-.015,.04),(-.02,0)],.014,'linen',(0,hy+hr*.72+.09,hz-hr*.62),(20,0,0),.003)))
def bird(n,seed,m,**o):
    M=one(n,seed); z=o['z']; b=o['b']; hr=o['hr']; hz=z+o['hz']; hy=o.get('hy',.05); M.joint('torso',(0,0,z)); M.joint('head',(0,hy*.6,hz-hr*.5),'torso'); M.joint('tail',(0,-b*.8,z-.04),'torso'); M.joint
    M.add('torso',blob([ball(b,m,(0,-.02,z),(o.get('lean',12),0,0),(1,1.05,1.18)),ball(b*.82,m+'_l',(0,b*.35,z-.02),(o.get('lean',12),0,0),(1,.85,1.15)),tube([(0,0,z+b*.6),(0,hy,hz-hr*.3)],[b*.75,hr*.75],m,12)],.02,3,.55)); M.add('tail',*o['tail'](-b*.8,z-.04)); M.add('head',*o['head'](hy,hz,hr))
    for i in range(20):
        a=(i%5-2)*.42; r=i//5; M.add('torso',prism([(-.028,0),(.028,0),(.02,-.05),(0,-.065),(-.02,-.05)],.008,m+('_l' if r%2 else ''),(S(a)*b*.86,b*1.02*C(a)+.02-.01*r,z+.1-.062*r),(14-8*r,0,-math.degrees(a)),.002))
    for k,s in (('l',-1),('r',1)):
        w=o.get('w',1.); M.joint('wing_'+k,(s*b*.88,.02,z+b*.45),'torso'); M.joint('wing2_'+k,(s*(b*.88+.2*w),.03,z+b*.42),'wing_'+k)
        M.add('wing_'+k,blob([tube([(s*b*.8,.03,z+b*.45),(s*(b*.88+.22*w),.05,z+b*.42)],[.05,.038],m,8)],.012,2,.6),*[prism([(-.035,0),(.035,0),(.038,-.2*w),(0,-.25*w),(-.038,-.2*w)],.01,m if i%2 else m+'_d',(s*(b*.9+.052*i*w),.03,z+b*.44),(86,0,0),.002) for i in range(4)])
        M.add('wing2_'+k,blob([tube(curve([(s*(b*.88+.2*w),.05,z+b*.42),(s*(b*.88+.34*w),.04,z+b*.42),(s*(b*.88+.46*w),-.03,z+b*.41)],6),lerp_list([.038,.028,.01],6),m,8)],.012,2,.6),*[prism([(-.032,0),(.032,0),(.032,-.22*w+.01*i),(0,-.28*w+.012*i),(-.032,-.22*w+.01*i)],.009,m+'_d' if i%2 else m,(s*(b*.9+(.21+.045*i)*w),.035-.012*i,z+b*.42),(86,0,s*7*i),.002) for i in range(6)])
        f=o.get('leg'); x=s*b*.42
        if f: M.joint('thigh_'+k,(x,0,z-b*.75),'torso'); M.joint('shin_'+k,(x,0,z*.42),'thigh_'+k); M.add('thigh_'+k,blob([ball(b*.4,m,(x,0,z-b*.85),scale=(.9,1,1.2))],.014,2,.6),tube([(x,0,z-b),(x,-.01,z*.4)],.018,f,8)); M.add('shin_'+k,tube([(x,-.01,z*.44),(x,.0,.02)],.016,f,8),*[horn([(x,0,.025),(x+S(a)*.05,C(a)*.05,.03),(x+S(a)*.1,C(a)*.1,.008)],.016,.004,f,5,6) for a in (-.55,0,.55,PI)])
        else: M.add('torso',*[horn([(x,.03,z-b*1.05),(x+i*.022,.07,z-b*1.16),(x+i*.026,.1,z-b*1.24)],.016,.003,o.get('claw','bone_d'),5,6) for i in (-1,0,1)])
    return M
@pet
def sova():
    def head(y,z,r): return [blob([ball(r,'owl',(0,y,z),scale=(1.12,.95,.95)),*[horn([(s*r*.6,y,z+r*.6),(s*r*.85,y-.01,z+r*1.05),(s*r*.95,y-.03,z+r*1.4)],r*.28,.006,'owl_d',7,7) for s in (-1,1)],*[ball(r*.55,'owl_l',(s*r*.42,y+r*.55,z-.0),(0,0,-s*20),(1,.6,1.1)) for s in (-1,1)]],.016,3,.6),*eyes(r*.43,y+r*.86,z+r*.06,r*.3,'g_eye'),horn([(0,y+r*.95,z-r*.1),(0,y+r*1.18,z-r*.2),(0,y+r*1.12,z-r*.42)],r*.15,.004,'hay',7,7)]
    mat('g_eye','ffb81e',.15,0,1.2,0,.02)
    return bird('pet_sova',64,'owl',z=.4,b=.21,hr=.21,hz=.3,hy=.05,head=head,tail=lambda y,z:[prism([(-.035,0),(.035,0),(.045,-.18),(0,-.22),(-.045,-.18)],.012,'owl_d' if i%2 else 'owl',(i*.035,y+.02,z),(38,0,i*9),.003) for i in (-2,-1,0,1,2)])
@pet
def matr(): # зайчонок
    return quad('pet_matr',65,'har',L=.4,H=.27,B=.18,hr=.185,hy=.09,hz=.3,sn=.09,sr=.46,er=.25,lr=.05,ear=(.36,.78,.42,.075,.16),ruff=8,paw='har_l',tail=lambda y,z:[blob([ball(.075,'har_l',(0,y-.02,z+.02)),*fluff((0,y-.02,z+.02),.07,'har_l',14,.06,3)],.014,2,.6)],extra=lambda M,L,H,B,hy,hz,hr:M.add('head',*[box((.028,.012,.045),'teeth',(s*.016,hy+hr*.72+.06,hz-hr*.62),bevel=.004) for s in (-1,1)]).add('torso',*[torus(.115,.03,'cloth_r',(0,hy-.12,hz-.17),(38,0,0),seg=22,rseg=7),prism([(-.04,0),(.04,0),(.05,-.16),(-.02,-.14)],.02,'cloth_r',(.05,hy-.01,hz-.2),(-14,12,0),.004)]))
@pet
def ogonek(): # светлячок
    M=one('pet_ogonek',66); z=.42; M.joint('torso',(0,0,z)); M.joint('head',(0,.14,z+.02),'torso'); M.joint('tail',(0,-.1,z),'torso')
    M.add('torso',ball(.14,'bug',(0,.02,z),scale=(.95,1.1,.9),sub=3),*[p for s in (-1,1) for p in (horn([(s*.03,.08,z+.1),(s*.12,-.02,z+.16),(s*.13,-.22,z+.14)],.075,.02,'comb',9,9,flat=.35),ball(.02,'bug',(s*.1,-.03,z+.2),scale=(1,1,.5),sub=1))],*[tube(curve([(s*.08,y,z-.08),(s*.17,y+.02,z-.12),(s*.16,y+.05,z-.22)],6),.011,'bug',6) for s in (-1,1) for y in (-.05,.04,.11)])
    M.add('tail',lathe([(0,.0),(.1,.02),(.135,.11),(.115,.22),(.06,.29),(0,.31)],'g_yel',(0,-.09,z-.01),(98,0,0),seg=22),*[torus(r,.008,'bug',(0,-.09-y,z-.01-y*.14),(98,0,0),seg=22,rseg=5) for y,r in ((.06,.122),(.13,.135),(.2,.12))])
    M.add('head',ball(.12,'bug',(0,.2,z+.04),scale=(1.1,.95,1),sub=3),*eyes(.062,.29,z+.07,.045),tube(curve([(-.03,.315,z-.0),(0,.32,z-.015),(.03,.315,z-.0)],6),.006,'pink',5),*[p for s in (-1,1) for p in (tube(curve([(s*.045,.2,z+.14),(s*.08,.24,z+.24),(s*.13,.33,z+.27)],8),.007,'bug',5),ball(.022,'g_yel',(s*.13,.335,z+.27),sub=2),ball(.024,'blush',(s*.095,.275,z+.02),(0,0,-s*38),(1,.35,.7),sub=1))])
    for k,s in (('l',-1),('r',1)): M.joint('wing_'+k,(s*.06,.03,z+.12),'torso'); M.add('wing_'+k,prism([(0,0),(.1,.05),(.3,.06),(.42,.0),(.4,-.1),(.24,-.14),(.06,-.07)],.006,'wingc',(s*.05,.02,z+.13),(-84,0,0 if s>0 else 180),.001),*[tube([(s*.06,.02,z+.135),(s*(.05+l),.02+d,z+.137)],.004,'eye_w',4) for l,d in ((.38,.0),(.3,-.09),(.3,.05))])
    return M
@pet
def petuh():
    def head(y,z,r): return [blob([ball(r,'gfea',(0,y,z)),tube(curve([(0,y,z),(0,y-.01,z-.12),(0,y-.05,z-.24)],6),lerp_list([r*.8,r*1.05,r*1.4],6),'gfea_l',10),*fluff((0,y-.03,z-.16),r*1.1,'gfea_l',16,.12,5,.8)],.015,2,.6),*[ball(.034-.003*abs(i),'comb',(0,y+.05-.045*i,z+r*1.02+.012*(2-abs(i-1))),scale=(.45,1,1.5),sub=2) for i in range(4)],*[ball(.028,'comb',(s*.022,y+r*.95,z-r*.85),scale=(.6,.8,1.5),sub=2) for s in (-1,1)],horn([(0,y+r*.8,z),(0,y+r*1.35,z-.005),(0,y+r*1.75,z-.045)],.032,.004,'ember_d',7,7),*eyes(r*.62,y+r*.66,z+r*.22,r*.27,None,42)]
    mat('ember_d','e07a1c',.4,0,0,0,.05)
    return bird('pet_petuh',67,'gfea',z=.46,b=.19,hr=.095,hz=.4,hy=.13,lean=30,w=.75,leg='ember_d',head=head,tail=lambda y,z:[horn([(x*.4,y+.04,z+.05),(x*1.4,y-.14,z+.3+h),(x*2.4,y-.34,z+.28+h),(x*2.8,y-.42,z+.08+h)],.036,.008,c,10,7,flat=.35) for x,h,c in ((-.03,0,'cloth_r'),(.03,.03,'cloth_g'),(0,.12,'gfea_d'),(-.055,.06,'cloth_b'),(.055,.05,'comb'),(.02,-.06,'gfea'),(-.02,-.05,'gfea_l'))])
@pet
def domovoy(): # домовёнок: лохматый, в рубахе и лаптях
    M=one('pet_domovoy',68); M.joint('torso',(0,0,.3)); M.joint('head',(0,.0,.5),'torso')
    M.add('torso',lathe([(0,.18),(.2,.18),(.215,.22),(.17,.4),(.12,.5),(0,.53)],'cloth_r',seg=24,scale=(1,.85,1),noise_amt=.012,noise_scale=9),torus(.185,.016,'rope',(0,0,.31),seg=24,rseg=6,scale=(1,.86,1)),torus(.212,.012,'linen',(0,0,.205),seg=26,rseg=5,scale=(1,.85,1)),*[ball(.014,'gold',(0,.165-.02*i,.36+.05*i),sub=1) for i in range(3)])
    M.add('head',blob([ball(.215,'dom_l',(0,.03,.7),scale=(1.05,.95,.92)),ball(.225,'dom',(0,-.035,.735),scale=(1.1,1,1)),*[ball(.05,'dom_l',(s*.225,.02,.68),scale=(.5,.8,1.1)) for s in (-1,1)]],.016,3,.6),*[horn([(.2*C(a)*k,.2*S(a)*k-.03,.86-.1*(1-k)),(.3*C(a)*k,.28*S(a)*k-.04,.93-.12*(1-k)),(.36*C(a),.3*S(a)-.04,.8-.12*k)],.055,.006,'dom' if i%3 else 'dom_d',7,6,flat=.6) for i in range(26) for a,k in ((i*2.4,.35+.65*((i*7)%10)/10),) if not (S(a)>.45 and k>.6)],*eyes(.085,.215,.715,.05),ball(.042,'blush',(0,.25,.665),sub=2),*[ball(.036,'blush',(s*.135,.19,.655),(0,0,-s*35),(1,.35,.7),sub=1) for s in (-1,1)],tube(curve([(-.06,.222,.615),(0,.238,.592),(.06,.222,.615)],8),.009,'nose',5),*[tube(curve([(s*.045,.228,.785),(s*.09,.226,.805),(s*.14,.195,.785)],6),lerp_list([.008,.02,.008],6),'dom_d',5) for s in (-1,1)])
    for k,s in (('l',-1),('r',1)):
        M.joint('arm_'+k,(s*.14,0,.46),'torso'); M.joint('thigh_'+k,(s*.085,0,.2),'root'); M.joint('shin_'+k,(s*.085,0,.12),'thigh_'+k)
        M.add('arm_'+k,tube(curve([(s*.12,0,.47),(s*.23,.02,.4),(s*.25,.06,.31)],8),lerp_list([.05,.055,.06],8),'cloth_r',9),torus(.055,.01,'linen',(s*.25,.06,.3),(20,0,0),seg=14,rseg=5),ball(.045,'dom_l',(s*.252,.07,.27),sub=2)); M.add('thigh_'+k,tube([(s*.085,0,.22),(s*.085,0,.11)],.048,'cloth_b',9)); M.add('shin_'+k,tube([(s*.085,0,.13),(s*.085,0,.05)],.045,'linen',9),blob([ball(.058,'hay',(s*.085,.035,.042),scale=(1,1.6,.75))],.01,2,.7),*[torus(.047,.007,'rope',(s*.085,0,z),seg=12,rseg=4) for z in (.08,.11)])
    return M
@pet
def meduza():
    M=one('pet_meduza',69); z=.5; M.joint('torso',(0,0,z)); M.joint('head',(0,0,z),'torso')
    M.add('head',lathe([(0,.27),(.12,.25),(.22,.17),(.28,.05),(.29,-.03),(.26,-.05),(.2,.0),(.1,.05),(0,.06)],'jel',(0,0,z),seg=34),*[ball(.035,'jel',(.275*C(a),.275*S(a),z-.045),scale=(1,1,.8),sub=2) for a in [k*TAU/14 for k in range(14)]],ball(.1,'jel_d',(0,0,z+.1),scale=(1,1,.8),sub=3),*[ball(.022,'eye_w',(.19*C(a),.19*S(a),z+.19),scale=(1,1,.4),sub=1) for a in (.4,1.7,2.9,4.1,5.4)],*eyes(.1,.255,z+.05,.05,None,24),tube(curve([(-.035,.292,z-.012),(0,.298,z-.026),(.035,.292,z-.012)],6),.007,'nose',5))
    for i in range(8):
        a=i*TAU/8+.2; r=.17 if i%2 else .1; x,y=C(a)*r,S(a)*r; M.joint(f'ten_{i}',(x,y,z-.02),'torso'); l=.34 if i%2 else .46; M.add(f'ten_{i}',tube(curve([(x,y,z-.01),(x*1.2+.02*C(i),y*1.2,z-l*.35),(x*.9-.03*C(i),y*.95+.02,z-l*.7),(x*1.15,y*1.1,z-l)],12),lerp_list([.03,.022,.014,.004],12),'jel_d' if i%2 else 'jel',7))
    return M
@pet
def mishka():
    return quad('pet_mishka',70,'cub',L=.42,H=.32,B=.215,W=1.05,hr=.225,hy=.08,hz=.27,sn=.11,sr=.5,er=.18,lr=.068,ear=(.68,.72,.15,.08,.25),round=1,ruff=8,paw='cub_d',tail=lambda y,z:[ball(.05,'cub',(0,y+.02,z),sub=2)],extra=lambda M,L,H,B,hy,hz,hr:M.add('torso',torus(.15,.02,'cloth_r',(0,hy-.14,hz-.14),(40,0,0),seg=24,rseg=6),ball(.035,'gold',(0,hy-.01,hz-.24),sub=2)))
@pet
def bayun():
    return quad('pet_bayun',71,'kit',L=.44,H=.31,B=.165,hr=.2,hy=.09,hz=.29,sn=.07,sr=.42,er=.29,iris='g_cat',lr=.047,ear=(.58,.66,.19,.085,.3),ruff=8,sock='kit',paw='kit_l',tail=lambda y,z:[blob([tube(curve([(0,y+.04,z),(0,y-.14,z+.04),(.03,y-.24,z+.22),(-.02,y-.2,z+.42)],14),lerp_list([.045,.05,.055,.04],14),'kit',9),ball(.05,'kit_l',(-.02,y-.2,z+.43),scale=(.9,.9,1.2))],.014,2,.6)],
        extra=lambda M,L,H,B,hy,hz,hr:(mat('g_cat','7dff5a',.12,0,1.6,0,.02),M.add('torso',torus(.12,.017,'cloth_r',(0,hy-.12,hz-.17),(38,0,0),seg=22,rseg=6),ball(.032,'gold',(0,hy-.0,hz-.235),sub=2)),M.add('head',*[tube([(s*hr*.35,hy+hr*.95,hz-hr*(.3+.12*k)),(s*hr*1.35,hy+hr*.8,hz-hr*(.12+.26*k))],[.005,.002],'linen',4) for s in (-1,1) for k in range(3)])))
@pet
def lisa():
    return quad('pet_lisa',72,'lis',L=.46,H=.32,B=.165,hr=.19,hy=.1,hz=.28,sn=.17,sr=.4,er=.22,lr=.045,ear=(.6,.68,.23,.095,.25),earin='lis_d',ruff=12,sock='lis_d',paw='lis_d',chf=9,tail=lambda y,z:bush('lis','lis_l',[(0,y+.06,z-.02),(0,y-.16,z+.02),(0,y-.38,z-.06),(0,y-.6,z+.06)],.12))
@pet
def volk():
    return quad('pet_volk',73,'wol',L=.48,H=.35,B=.175,hr=.2,hy=.1,hz=.28,sn=.16,sr=.44,er=.19,iris='g_wolf',lr=.053,ear=(.58,.7,.2,.085,.2),earin='wol_d',ruff=16,chf=10,paw='wol_l',tail=lambda y,z:bush('wol','wol_l',[(0,y+.06,z),(0,y-.14,z+.1),(0,y-.3,z+.24),(0,y-.36,z+.44)],.095),mask=lambda c,r:[ball(r*.35,'wol_d',(0,c[1]+r*.35,c[2]+r*.62),scale=(1,1.2,.6))],extra=lambda M,*a:mat('g_wolf','ffcf4a',.12,0,1.0,0,.02))
@pet
def konek(): # Конёк-Горбунок: два горба да аршинные уши
    m3('knk','b5622e','f0d9b0','5a2a14')
    def ex(M,L,H,B,hy,hz,hr):
        M.add('torso',blob([ball(.1,'knk',(0,.07,H+.17),scale=(.8,1,1.15)),ball(.1,'knk',(0,-.13,H+.165),scale=(.8,1,1.15)),ball(.12,'knk',(0,-.03,H+.09),scale=(.9,1.6,.7))],.016,3,.6),*[horn([(0,hy-.1-.045*i,hz+hr*.5-.075*i),(.05*(-1)**i,hy-.2-.04*i,hz+hr*.7-.08*i),(.09*(-1)**i,hy-.26-.035*i,hz+hr*.1-.085*i)],.05,.006,'ember_g' if i%2 else 'knk_d',8,6,flat=.5) for i in range(5)])
        M.add('head',*[horn([(x,hy+hr*.2,hz+hr*.85),(x*1.5,hy+hr*.75,hz+hr*1.1),(x*1.9,hy+hr*1.05,hz+hr*.6)],.045,.006,'knk_d' if i%2 else 'ember_g',8,6,flat=.5) for i,x in enumerate((-.05,0.01,.055))])
    mat('ember_g','f0a63a',.7,0,.35,0,.1)
    return quad('pet_konek',78,'knk',L=.42,H=.4,B=.16,hr=.165,hy=.12,hz=.34,sn=.2,sr=.62,er=.27,lr=.042,ear=(.5,.8,.3,.065,.55),ruff=0,chf=0,sock='knk_l',paw='knk_d',tail=lambda y,z:[horn([(x,y+.04,z+.02),(x*2,y-.14,z+.1),(x*3,y-.24,z-.06),(x*3.4,y-.28,z-.26)],.055,.008,c,10,7,flat=.6) for x,c in ((-.03,'knk_d'),(0,'ember_g'),(.03,'knk_d'))],extra=ex)
@pet
def lyagushka(): # лягушонок-царевич
    M=one('pet_lyagushka',74); M.joint('torso',(0,0,.2)); M.joint('head',(0,.08,.3),'torso')
    M.add('torso',blob([ball(.2,'frg',(0,-.06,.21),(-18,0,0),(1.1,1.25,.85)),ball(.17,'frg_l',(0,.06,.18),scale=(1.05,1,.85)),ball(.14,'frg',(0,.08,.3))],.016,3,.6),*[ball(r,'frg_d',(x,y,z),scale=(1,1,.45),sub=2) for x,y,z,r in ((.07,-.15,.345,.03),(-.08,-.1,.36,.035),(.02,-.24,.3,.028),(-.05,-.27,.27,.02),(.12,-.05,.33,.022))])
    M.add('head',blob([ball(.2,'frg',(0,.12,.4),scale=(1.18,.95,.72)),ball(.17,'frg_l',(0,.16,.35),scale=(1.15,.95,.6)),*[ball(.075,'frg',(s*.115,.13,.52)) for s in (-1,1)]],.015,3,.6),*[p for s in (-1,1) for p in (ball(.058,'g_eye',(s*.125,.175,.535),(0,0,-s*22),(1,.7,1),sub=3),ball(.034,'eye_b',(s*.132,.21,.535),(0,0,-s*22),(1.25,.5,.8),sub=2),ball(.012,'eye_w',(s*.12,.23,.555),sub=1),ball(.03,'blush',(s*.19,.24,.375),(0,0,-s*40),(1,.35,.7),sub=1))],tube(curve([(-.17,.24,.365),(-.08,.305,.345),(0,.32,.34),(.08,.305,.345),(.17,.24,.365)],12),.009,'frg_d',5),lathe([(.088,0),(.1,.07),(.094,.07),(.08,0)],'gold',(0,.08,.525),(-6,0,0),seg=20),*[p for a in [k*TAU/5+.31 for k in range(5)] for p in (prism([(-.032,0),(.032,0),(0,.065)],.01,'gold',(.095*C(a),.08+.095*S(a),.59),(0,0,math.degrees(a)+90),.002),ball(.012,'g_red',(.097*C(a),.08+.097*S(a),.655),sub=1))])
    mat('g_eye','ffb81e',.15,0,1.2,0,.02)
    for k,s in (('l',-1),('r',1)):
        M.joint('leg_b'+k,(s*.17,-.14,.17),'torso'); M.joint('shin_b'+k,(s*.27,.02,.12),'leg_b'+k); M.joint('leg_f'+k,(s*.14,.12,.2),'torso'); M.joint('shin_f'+k,(s*.18,.15,.1),'leg_f'+k)
        M.add('leg_b'+k,blob([tube(curve([(s*.14,-.15,.18),(s*.26,-.08,.2),(s*.28,.04,.13)],8),lerp_list([.075,.07,.045],8),'frg',9)],.013,2,.6)); M.add('shin_b'+k,blob([tube(curve([(s*.28,.04,.13),(s*.26,-.1,.08),(s*.27,-.12,.03)],8),lerp_list([.045,.035,.03],8),'frg',9)],.012,2,.6),*[horn([(s*.27,-.12,.025),(s*(.27+.05*i),.0,.03),(s*(.27+.07*i),.08-.03*abs(i),.015)],.022,.012,'frg_l',6,6,flat=.5) for i in (-1,0,1)])
        M.add('leg_f'+k,tube([(s*.13,.12,.21),(s*.18,.15,.1)],[.04,.03],'frg',9)); M.add('shin_f'+k,tube([(s*.18,.15,.1),(s*.18,.17,.025)],[.03,.025],'frg',8),*[horn([(s*.18,.17,.022),(s*(.18+.035*i),.215,.025),(s*(.18+.05*i),.24,.012)],.016,.01,'frg_l',5,6) for i in (-1,0,1)])
    return M
@pet
def nerpa(): # байкальская нерпа
    M=one('pet_nerpa',75); M.joint('torso',(0,.1,.2)); M.joint('head',(0,.26,.34),'torso'); M.joint('tail',(0,-.2,.16),'torso'); M.joint('tail2',(0,-.46,.1),'tail')
    M.add('torso',blob([tube(curve([(0,.3,.36),(0,.22,.27),(0,.08,.2),(0,-.1,.18),(0,-.26,.15)],16),lerp_list([.15,.2,.225,.21,.15],16),'nrp',18),ball(.19,'nrp_l',(0,.13,.16),scale=(.95,1.2,.9))],.018,9,.6),*[torus(r,.009,'nrp_d',(x,y,z),(a,b,0),seg=16,rseg=5) for x,y,z,r,a,b in ((.1,-.02,.355,.032,-6,26),(-.09,.03,.385,.028,-6,-22),(.0,-.13,.36,.03,-14,0),(.15,.08,.33,.024,0,48),(-.155,-.1,.29,.026,-8,-52))])
    M.add('tail',blob([tube(curve([(0,-.14,.18),(0,-.32,.13),(0,-.5,.09)],8),lerp_list([.18,.12,.06],8),'nrp',12)],.016,2,.6)); M.add('tail2',*[blob([horn([(0,-.46,.09),(s*.07,-.56,.09),(s*.15,-.68,.1)],.05,.035,'nrp_d',8,8,flat=.4)],.012,2,.6) for s in (-1,1)])
    M.add('head',blob([ball(.2,'nrp',(0,.32,.46),scale=(1.05,1,.95)),*[ball(.075,'nrp_l',(s*.055,.49,.405),scale=(1,.85,.8)) for s in (-1,1)],ball(.06,'nrp_l',(0,.47,.365),scale=(1,.9,.8))],.014,3,.6),ball(.03,'nose',(0,.555,.44),scale=(1.3,.8,.85),sub=2),*eyes(.098,.475,.495,.062),*[tube([(s*.075,.535,.405-.018*k),(s*.24,.52,.42-.05*k)],[.005,.002],'white',4) for s in (-1,1) for k in range(3)],*[ball(.018,'nrp_d',(s*.075,.47,.6),scale=(1.3,.6,.7),sub=1) for s in (-1,1)])
    mat('white','f4f1ea',.7,0,0,0,.03)
    for k,s in (('l',-1),('r',1)): M.joint('fin_'+k,(s*.18,.16,.14),'torso'); M.add('fin_'+k,blob([horn([(s*.15,.17,.14),(s*.28,.17,.07),(s*.38,.1,.035)],.065,.04,'nrp_d',8,8,flat=.45)],.012,2,.6),*[horn([(s*(.37-.01*i),.12-.035*i,.035),(s*(.41-.012*i),.115-.035*i,.03),(s*(.43-.012*i),.11-.035*i,.012)],.01,.002,'bone_d',4,5) for i in range(3)])
    return M
@pet
def yascher(): # ящерёнок: перешёл на сторону Байкала
    def ex(M,L,H,B,hy,hz,hr): M.add('torso',*[horn([(0,L*.42-.085*i,H+B*.92-.004*i),(0,L*.4-.085*i-.02,H+B*.92+.07),(0,L*.36-.085*i-.05,H+B*.92+.1)],.034,.004,'g_eye',5,6,flat=.45) for i in range(8)]).add('head',*[horn([(0,hy+hr*.45-.09*i,hz+hr*.86),(0,hy+hr*.4-.09*i,hz+hr*1.15),(0,hy+hr*.2-.09*i,hz+hr*1.3)],.032,.004,'g_eye',5,6,flat=.45) for i in range(3)],*[ball(.018,'liz_d',(s*x,hy+y,hz+z),scale=(1,1,.5),sub=1) for s in (-1,1) for x,y,z in ((.09,.02,.17),(.13,-.05,.13),(.05,-.09,.185))])
    mat('g_eye','ffb81e',.15,0,1.2,0,.02)
    return quad('pet_yascher',76,'liz',L=.46,H=.23,B=.155,W=1.1,hr=.18,hy=.13,hz=.21,sn=.15,sr=.62,er=.27,iris='g_eye',lr=.05,ruff=0,chf=0,ear=(.7,.2,.13,.05,1.3),earin='liz_l',cheek=1,tail=lambda y,z:[blob([tube(curve([(0,y+.08,z-.06),(0,y-.16,z-.08),(.05,y-.42,z-.12),(-.03,y-.66,z-.05),(0,y-.8,z+.08)],18),lerp_list([.12,.09,.06,.035,.012],18),'liz',10)],.014,2,.6),*[horn([(0,y-.08-.1*i,z+.02-.026*i),(0,y-.11-.1*i,z+.075-.028*i),(0,y-.16-.1*i,z+.09-.03*i)],.026-.003*i,.003,'g_eye',5,5,flat=.45) for i in range(5)]],extra=ex)
def all_models(): return REG
