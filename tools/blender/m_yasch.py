# Ящеры, что пришли пить Байкал: шустрик, копейщик, плевун, панцирник и их вожак. И берег: лиственницы, сэргэ, гнёзда, водососы.
from lib import *
import palette
from mathutils import Matrix
mat('yz','2f9a62',.42,.05,0,0,.16); mat('yz_d','17523f',.5,.05,0,0,.16); mat('yz_b','dccf86',.55,0,0,0,.08); mat('yz_r','e5552a',.5,0,.25,0,.12); mat('yz_y','ffd23a',.2,0,4.5,0,.03); mat('yz_p','100a06',.2,0,0,0,0)
mat('yz_o','b88a2c',.45,.05,0,0,.14); mat('yz_od','6e4a1c',.5,.05,0,0,.14); mat('yz_t','1f8fa8',.42,.05,0,0,.16); mat('yz_td','12485e',.5,.05,0,0,.16); mat('yz_v','7a3f9a',.42,.05,0,0,.16); mat('yz_vd','3a1f56',.5,.05,0,0,.16)
mat('yz_c','c9b98a',.5,0,0,0,.12); mat('yz_m','8a2436',.6,0,.2,0,.08); mat('yz_g','a8ff4a',.2,0,3.4,0,.05); mat('bai','2fb4ff',.08,0,3.2,0,.05); mat('shell','5a6a3c',.6,.05,0,5,.14); mat('shell_l','93a05a',.55,.05,0,5,.12); mat('egg','cfe6b0',.35,0,.5,0,.1); mat('larch','e8a82a',.9,0,0,0,.2); mat('larch_d','b8741c',.9,0,0,0,.2)
mat('rib_r','d83a3a',.85,0,.1,3,.05); mat('rib_y','f2c83a',.85,0,.1,3,.05); mat('rib_b','2f7ad8',.85,0,.1,3,.05); mat('rib_w','f4efe0',.85,0,.1,3,.05); mat('rib_g','3fa85a',.85,0,.1,3,.05)
class K:
    """Модель, собранная в росте человека и увеличенная в S раз."""
    def __init__(s,name,seed,S=1.,**k): s.M=Model(name,seed=seed,**k); s.S=S; s.X=Matrix.Scale(S,4)
    def J(s,n,at,par='root'): return s.M.joint(n,tuple(c*s.S for c in at),par)
    def A(s,jn,*ps):
        for q in ps: s.M.add(jn,*[p.moved(s.X) for p in (q if isinstance(q,(list,tuple)) else [q])])
def tb(pts,r,m,n=10,seg=10,**k): return tube(curve(pts,n),lerp_list(r,n),m,seg,**k)
def fin(p,d,h,w,m,lean=.6):  # зубец гребня: назад и вверх
    x,y,z=p; return horn([(x,y,z),(x,y-h*lean*.5,z+h*.62),(x,y-h*lean*1.3,z+h)],w,.004,m,6,7,flat=.32)
def lizard(k,c,cd,belly='yz_b',crest='yz_r',g=1.,hd=1.,arm=1.,leg=1.,vox=.02,frill=False,teeth=5,spk=9,armor=False):
    J,A=k.J,k.A
    J('hips',(0,-.1,.92)); J('torso',(0,-.06,.98),'hips'); J('head',(0,.2,1.54),'torso'); J('jaw',(0,.33,1.5),'head'); J('tail',(0,-.26,.92),'hips'); J('tail2',(0,-.86,.56),'tail')
    A('hips',blob([ball(.19*g,c,(0,-.1,.93),scale=(1.05,1.05,.95))],vox*1.3,3,.5))
    A('torso',blob([ball(.2*g,c,(0,-.04,1.08),scale=(1,.95,1.05)),ball(.265*g,c,(0,.06,1.3),scale=(1.1,.9,.92)),ball(.12*g,c,(-.24*g,.05,1.38)),ball(.12*g,c,(.24*g,.05,1.38)),tb([(0,.04,1.38),(0,.16,1.5),(0,.24,1.6)],[.17*g,.13,.12],c)],vox*1.2,4,.5))
    A('torso',blob([ball(.2*g,belly,(0,.12*g,1.24),scale=(.82,.82,1.2)),ball(.15*g,belly,(0,.07*g,1.03),scale=(.9,.9,1.1)),tb([(0,.14*g+.05,1.36),(0,.24,1.5)],[.11,.09],belly)],vox*1.2,3,.5))
    for i in range(6): z=1.0+.075*i; A('torso',torus(.165*g+.02*math.sin(i*.7)*g,.011,cd,(0,.105*g-.01*abs(i-3)*.4,z),(8,0,-62),seg=12,rseg=4,scale=(.9,.98,1),arc=304))
    # голова: длинная пасть, надбровья, жёлтые глаза со щелью
    h=hd; hx=lambda x,y,z:(x*h,.24+(y-.24)*h,1.6+(z-1.6)*h)
    A('head',blob([ball(.15*h,c,hx(0,.27,1.65),scale=(1.0,1.15,.88)),tb([hx(0,.34,1.625),hx(0,.52,1.585),hx(0,.7,1.565)],[.118*h,.094*h,.062*h],c,flat=.72),*[ball(.052*h,cd,hx(s*.088,.375,1.715),scale=(1,1.5,.75)) for s in (-1,1)]],vox*.9,4,.6))
    for s in (-1,1):
        A('head',ball(.044*h,'yz_y',hx(s*.104,.385,1.672),(0,0,0),(.75,1.1,1),sub=3),ball(.02*h,'yz_p',hx(s*.132,.395,1.674),(0,0,0),(.45,.4,1.7),sub=2),ball(.013*h,'yz_p',hx(s*.027,.712,1.588),sub=1),horn([hx(s*.1,.22,1.72),hx(s*.15,.1,1.79),hx(s*.155,-.03,1.86)],.036*h,.004,'bone_d',7,7))
        A('head',*[horn([hx(s*(.075-.007*i),.5+.045*i,1.55),hx(s*(.078-.007*i),.505+.045*i,1.525),hx(s*(.073-.007*i),.505+.045*i,1.497)],.011*h,.0015,'teeth',4,5) for i in range(teeth)])
    A('jaw',blob([tb([hx(0,.31,1.525),hx(0,.5,1.49),hx(0,.66,1.495)],[.098*h,.075*h,.045*h],belly,flat=.55)],vox*.8,3,.6),tb([hx(0,.36,1.535),hx(0,.5,1.52),hx(0,.6,1.522)],[.04*h,.035*h,.012*h],'yz_m',flat=.4),*[horn([hx(s*(.058-.006*i),.5+.045*i,1.505),hx(s*(.06-.006*i),.505+.045*i,1.53),hx(s*(.056-.006*i),.505+.045*i,1.55)],.01*h,.0015,'teeth',4,5) for s in (-1,1) for i in range(teeth-1)])
    # гребень: от темени до хвоста
    A('head',*[fin(hx(0,.36-.1*i,1.76-.004*i*i),0,(.13+.035*i)*h,.045*h,crest) for i in range(3)])
    sp=curve([(0,.05,1.6),(0,-.14,1.47),(0,-.21,1.25),(0,-.25,1.08)],spk-3); A('torso',*[fin((p[0],p[1]-.03*g,p[2]),0,.17*g,.05,crest,.9) for p in sp[:-1]])
    # хвост в два звена
    A('tail',blob([tb([(0,-.2,.95),(0,-.5,.8),(0,-.88,.56)],[.155*g,.115*g,.08*g],c)],vox*1.2,3,.5),*[fin((0,-.34-.13*i,.985-.085*i-.002*i*i),0,.12*g,.04,crest,.9) for i in range(4)])
    A('tail2',blob([tb([(0,-.84,.575),(0,-1.14,.4),(0,-1.42,.34),(0,-1.68,.42)],[.08*g,.055*g,.035*g,.008],c,14)],vox*.9,3,.6),*[fin((0,-.95-.13*i,.575-.07*i+.004*i*i),0,.085*g,.03,crest,.9) for i in range(4)])
    for s,q in ((-1,'l'),(1,'r')):
        J('arm_'+q,(s*.28*g,.05,1.38),'torso'); J('fore_'+q,(s*.37*g,.0,1.07),'arm_'+q); J('hand_'+q,(s*.36*g,.17,.82),'fore_'+q); J('thigh_'+q,(s*.15*g,-.09,.9),'hips'); J('shin_'+q,(s*.18*g,.13,.56),'thigh_'+q); J('foot_'+q,(s*.18*g,-.12,.25),'shin_'+q)
        A('arm_'+q,blob([tb([(s*.26*g,.05,1.39),(s*.35*g,.02,1.24),(s*.37*g,.0,1.07)],[.105*arm,.085*arm,.062*arm],c,8,9)],vox,3,.5))
        A('fore_'+q,blob([tb([(s*.37*g,.0,1.07),(s*.385*g,.08,.95),(s*.36*g,.17,.82)],[.062*arm,.074*arm,.046*arm],c,8,9)],vox,3,.5),*[horn([(s*(.41*g),-.01+.045*i,1.02-.07*i),(s*(.45*g),-.05+.045*i,1.03-.07*i),(s*(.47*g),-.1+.045*i,1.05-.07*i)],.024*arm,.003,crest,5,5) for i in range(3)])
        A('hand_'+q,ball(.058*arm,cd,(s*.36*g,.19,.78),scale=(.75,1.15,1.05),sub=2),*[horn([(s*.36*g+(i-1)*.012,.2+(i-1)*.045,.765),(s*.355*g,.235+(i-1)*.05,.68),(s*.34*g,.25+(i-1)*.05,.6)],.02*arm,.003,'bone',6,6) for i in range(3)])
        A('thigh_'+q,blob([tb([(s*.14*g,-.1,.93),(s*.19*g,.03,.76),(s*.18*g,.13,.56)],[.145*leg,.125*leg,.07*leg],c,8,10)],vox*1.1,3,.5)); A('shin_'+q,blob([tb([(s*.18*g,.13,.56),(s*.18*g,.0,.42),(s*.18*g,-.12,.25)],[.072*leg,.07*leg,.044*leg],c,8,9)],vox,3,.5))
        A('foot_'+q,blob([tb([(s*.18*g,-.12,.26),(s*.18*g,-.06,.1),(s*.18*g,.08,.05)],[.044*leg,.05*leg,.062*leg],cd,8,8)],vox*.9,2,.5),*[p for i in range(3) for p in (tb([(s*.18*g+(i-1)*.03,.04,.05),(s*.18*g+(i-1)*.065,.16,.04)],[.034*leg,.026*leg],cd,4,7),horn([(s*.18*g+(i-1)*.065,.15,.045),(s*.18*g+(i-1)*.075,.22,.045),(s*.18*g+(i-1)*.08,.27,.0)],.022*leg,.003,'bone',5,6))])
    if frill: # плащ-воротник раскрыт веером
        for s in (-1,1):
            for i in range(6):
                a=.25+i*.42; d=(s*math.sin(a),-.1,math.cos(a)); e=(d[0]*.42,.13+d[1],1.62+d[2]*.42); A('head',tb([(d[0]*.1,.2,1.62+d[2]*.09),(d[0]*.28,.15,1.62+d[2]*.27),e],[.016,.013,.005],'yz_y' if i%2 else crest,6,6))
                if i<5:
                    b=a+.42; f=(s*math.sin(b),-.1,math.cos(b)); A('head',prism([(0,.08),(.075,.37),(-.075,.37)],.014,crest if i%2 else 'yz_m',(0,.15,1.62),(0,s*math.degrees(a+.21),0),.003))
def ring(z,r,y,m='gold',t=.02,sc=(1,1,1)): return torus(r,t,m,(0,y,z),seg=24,rseg=6,scale=sc)
def en_yashka(): # шустрик: мелкий, головастый, бежит стаей
    k=K('en_yashka',201,.56,ao_dist=.25); lizard(k,'yz_o','yz_od','yz_b','yz_t',g=.95,hd=1.42,arm=.8,leg=1.12,vox=.026,teeth=4,spk=7)
    k.A('torso',ring(1.5,.15,.17,'leather',.02,(1,.9,1)),lathe([(0,0),(.05,.02),(.055,.07),(.02,.1),(0,.1)],'gold',(0,.33,1.36),seg=10)); return k.M
def spear(k,q,L=2.3,m='wood_r'):
    x=.36; A=lambda *p:k.A('hand_'+q,*p); a=(-90,0,0)
    A(cyl(.02,.022,L,m,(x,.2+L*.12,.8),a,seg=8),prism([(0,.36),(.07,.1),(.035,0),(-.035,0),(-.07,.1)],.022,'iron',(x,.2+L*.12+L*.5,.8),(-90,0,0),.006),*[horn([(x+s*.02,.2+L*.62,.8),(x+s*.1,.2+L*.63,.8),(x+s*.12,.2+L*.57,.8)],.018,.003,'gold',6,5) for s in (-1,1)],torus(.032,.014,'gold',(x,.2+L*.6,.8),(90,0,0),seg=10,rseg=5),*[prism([(-.02,0),(.02,0),(.035,-.26-.05*i),(-.015,-.24)],.008,'rib_r' if i%2 else 'yz_y' if 0 else 'cloth_b',(x+(i-1)*.02,.2+L*.57-.04*i,.79),(0,18*(i-1),0),.002) for i in range(3)])
def en_yakop(): # копейщик
    k=K('en_yakop',202,1.02,ao_dist=.4); lizard(k,'yz','yz_d'); A=k.A
    A('torso',lathe([(.285,0),(.3,.08),(.29,.2),(.25,.27)],'copper',(0,.05,1.2),seg=24,scale=(1.05,.95,1)),*[box((.05,.02,.2),'gold',(math.sin(a)*.31,.05+math.cos(a)*.285,1.3),(0,0,-math.degrees(a)),.006) for a in (-.9,-.45,0,.45,.9)],tb([(-.24,.12,1.44),(0,.35,1.3),(.24,.3,1.18)],[.028,.03,.028],'leather',10,6),ball(.05,'bai',(0,.345,1.36),scale=(1,.5,1),sub=2))
    A('hips',torus(.205,.028,'leather',(0,-.08,.98),seg=20,rseg=6),*[prism([(-.06,0),(.06,0),(.045,-.24),(0,-.32),(-.045,-.24)],.014,'cloth_r' if i%2 else 'cloth_k',(math.sin(a)*.21,-.08+math.cos(a)*.2,.97),(9,0,-math.degrees(a)),.004) for i,a in enumerate((-.7,0,.7,2.2,-2.2))])
    A('fore_l',torus(.078,.022,'copper',(-.385,.06,.98),(30,0,0),seg=14,rseg=6)); A('fore_r',torus(.078,.022,'copper',(.385,.06,.98),(30,0,0),seg=14,rseg=6)); spear(k,'r'); return k.M
def en_yaplev(): # плевун: воротник веером и зоб со светящейся слюной
    k=K('en_yaplev',203,.98,ao_dist=.4); lizard(k,'yz_v','yz_vd','yz_b','yz_y' if 0 else 'yz_r',g=.92,hd=1.08,arm=.9,frill=True); A=k.A
    A('torso',blob([ball(.115,'yz_g',(0,.29,1.45),scale=(1,.85,1.05))],.02,3,.6),*[ball(.032,'yz_g',(s*.23,-.06,1.2+.09*i),sub=2) for s in (-1,1) for i in range(3)]); A('hips',torus(.19,.026,'rope',(0,-.08,.98),seg=18,rseg=6),*[ball(.05,'egg',(s*.2,.0,.9),scale=(.8,.8,1.2),sub=2) for s in (-1,1)]); return k.M
def en_yapan(): # панцирник: щит на спине и булава на хвосте
    k=K('en_yapan',204,1.34,ao_dist=.5); lizard(k,'yz_t','yz_td','yz_b','bone_d',g=1.42,hd=1.05,arm=1.5,leg=1.4,vox=.026,spk=4); A=k.A
    A('torso',ball(.42,'shell',(0,-.2,1.24),scale=(1.02,.62,1.12),sub=3),*[p for i,(x,z) in enumerate(((0,1.24),(0,1.52),(0,.97),(-.24,1.38),(.24,1.38),(-.25,1.1),(.25,1.1))) for p in (ball(.12,'shell_l',(x,-.44+.5*x*x+.35*(z-1.24)**2,z),scale=(1.05,.42,1.05),sub=2),horn([(x,-.46+.5*x*x+.35*(z-1.24)**2,z),(x*1.2,-.58,z+.05),(x*1.35,-.7,z+.12)],.05,.005,'bone',6,7))],torus(.41,.045,'shell_l',(0,-.12,1.24),(90,0,0),seg=30,rseg=7,scale=(1.04,1.14,1)))
    A('torso',*[ball(.17,'copper',(s*.42,.05,1.47),scale=(1,1,.72),sub=2) for s in (-1,1)],*[horn([(s*.46,.05,1.55),(s*.56,.04,1.68),(s*.6,.02,1.82)],.045,.005,'bone',6,7) for s in (-1,1)])
    A('tail2',ball(.15,'bone_d',(0,-1.62,.42),scale=(1,1,1),sub=2,noise_amt=.03,noise_scale=9),*[horn([(math.sin(a)*.1,-1.62,.42+math.cos(a)*.1),(math.sin(a)*.2,-1.64,.42+math.cos(a)*.2),(math.sin(a)*.27,-1.66,.42+math.cos(a)*.27)],.045,.004,'bone',5,6) for a in (0,1.05,2.1,3.14,4.2,5.25)])
    for s,q in ((-1,'l'),(1,'r')): A('fore_'+q,torus(.125,.03,'copper',(s*.54,.07,.97),(30,0,0),seg=16,rseg=6))
    return k.M
def boss_yasher(): # Царь ящеров: венец-гребень, панцирь из бронзы, посох с каплей Байкала
    k=K('boss_yasher',205,3.45,ao_dist=1.); lizard(k,'yz','yz_d','yz_b','yz_r',g=1.12,hd=1.16,arm=1.22,leg=1.18,vox=.0125,teeth=6,spk=11); A,J=k.A,k.J
    # чешуя рядами по спине и плечам
    for i in range(9):
        z=1.02+.055*i
        for s in (-1,1):
            for n in range(3): a=2.0+.36*n; r=.245+.045*math.sin((z-1.0)*4.6); A('torso',prism([(-.034,.03),(.034,.03),(.03,-.02),(0,-.045),(-.03,-.02)],.014,'yz_d' if (i+n)%2 else 'yz',(s*math.sin(a)*r*1.08,.03+math.cos(a)*r,z),(-10,0,-s*math.degrees(a)),.004))
    # венец
    A('head',*[p for i in range(5) for s in (-1,1) for p in [horn([(s*(.05+.028*i),.26-.03*i,1.77-.012*i),(s*(.09+.055*i),.16-.05*i,1.9-.012*i),(s*(.12+.085*i),.02-.07*i,2.06-.05*i)],.034,.004,'gold' if i%2==0 else 'yz_r',8,7)]],torus(.142,.02,'gold',(0,.235,1.765),(-14,0,0),seg=26,rseg=7,scale=(1.05,1.12,1)),ball(.036,'bai',(0,.405,1.775),scale=(1,.6,1.3),sub=3),*[ball(.016,'rib_r',(s*.08,.375,1.77),sub=2) for s in (-1,1)])
    A('jaw',*[horn([(s*.03,.56-.05*i,1.44),(s*.035,.57-.05*i,1.36),(s*.02,.6-.05*i,1.28)],.016,.003,'yz_r',6,6) for s in (-1,1) for i in range(3)])
    # нагрудник, ожерелье из черепов, плащ
    A('torso',lathe([(.325,0),(.345,.1),(.33,.24),(.28,.31)],'copper',(0,.055,1.17),seg=34,scale=(1.05,.95,1)),torus(.34,.018,'gold',(0,.055,1.19),seg=34,rseg=6,scale=(1.05,.95,1)),torus(.3,.018,'gold',(0,.055,1.465),seg=34,rseg=6,scale=(1.05,.95,1)),*[box((.03,.018,.22),'gold',(math.sin(a)*.355,.055+math.cos(a)*.325,1.32),(0,0,-math.degrees(a)),.006) for a in (-1.2,-.8,-.4,.4,.8,1.2)],torus(.075,.018,'gold',(0,.375,1.34),(90,0,0),seg=22,rseg=6),ball(.06,'bai',(0,.375,1.34),scale=(1,.5,1),sub=3))
    A('torso',*[p for i in range(5) for p in (ball(.036,'bone',(math.sin((i-2)*.42)*.3,.09+math.cos((i-2)*.42)*.29,1.5-.03*(2-abs(i-2))),scale=(.9,1,1),sub=2),*[ball(.009,'yz_p',(math.sin((i-2)*.42)*.31+e*.013,.125+math.cos((i-2)*.42)*.29,1.503-.03*(2-abs(i-2))),sub=1) for e in (-1,1)])])
    for s in (-1,1): A('torso',ball(.165,'copper',(s*.34,.045,1.45),scale=(1,1.02,.75),sub=3),torus(.15,.016,'gold',(s*.345,.045,1.41),(0,s*14,0),seg=24,rseg=6),*[horn([(s*(.36+.05*n),.045+.09*(n-1),1.54-.03*n),(s*(.44+.06*n),.04+.11*(n-1),1.63-.02*n),(s*(.49+.07*n),.02+.12*(n-1),1.75-.05*n)],.034,.004,'bone',7,7) for n in range(3)])
    J('cape',(0,-.2,1.46),'torso'); A('cape',*[prism([(-.055,0),(.055,0),(.075,-.78+.05*abs(i-3)),(.03,-.86+.04*abs(i-3)),(-.02,-.79),(-.07,-.84+.05*abs(i-3))],.014,'cloth_r' if i%2 else 'cloth_k',((i-3)*.095,-.29+.012*(i-3)**2,1.46),(13,0,(i-3)*5),.004) for i in range(7)],tb([(-.32,-.12,1.48),(0,-.28,1.5),(.32,-.12,1.48)],[.03,.036,.03],'fur',12,8))
    A('hips',torus(.235,.032,'leather',(0,-.08,.99),seg=26,rseg=7),ball(.06,'gold',(0,.16,.99),scale=(1,.5,1),sub=3),*[prism([(-.075,0),(.075,0),(.06,-.32),(0,-.42),(-.06,-.32)],.014,'cloth_r' if i%2 else 'cloth_b',(math.sin(a)*.24,-.08+math.cos(a)*.235,.98),(9,0,-math.degrees(a)),.004) for i,a in enumerate((-1.1,-.55,0,.55,1.1,2.1,-2.1))])
    for s,q in ((-1,'l'),(1,'r')): A('fore_'+q,*[torus(.088-.008*i,.018,'gold' if i else 'copper',(s*.425,.055+.05*i,1.0-.055*i),(35,0,0),seg=18,rseg=6) for i in range(3)]); A('shin_'+q,torus(.085,.02,'copper',(s*.2,.02,.44),(-25,0,0),seg=18,rseg=6))
    # булава-хвост, посох
    A('tail2',*[horn([(s*.02,-1.5,.35),(s*.12,-1.58,.38),(s*.16,-1.72,.46)],.03,.004,'bone',7,6) for s in (-1,1)],*[torus(.07-.016*i,.016,'gold',(0,-.95-.24*i,.49-.09*i+.02*i*i),(65,0,0),seg=16,rseg=6) for i in range(3)])
    x=.4; H='hand_r'; A(H,tb([(x,.2,-.1),(x,.215,.5),(x,.2,1.1),(x,.2,1.75)],[.028,.032,.03,.026],'wood_d',16,9,noise_amt=.1),*[torus(.036,.012,'gold',(x,.2,z),seg=14,rseg=6) for z in (.4,.62,1.0,1.5,1.7)],*[horn([(x+math.sin(a)*.03,.2+math.cos(a)*.03,1.72),(x+math.sin(a)*.17,.2+math.cos(a)*.17,1.88),(x+math.sin(a)*.1,.2+math.cos(a)*.1,2.12)],.032,.005,'gold' if i%2 else 'bone',9,7) for i,a in enumerate((0,1.57,3.14,4.71))])
    J('orb',(x,.2,1.93),H); A('orb',ball(.095,'bai',(x,.2,1.93),sub=3),*[torus(.13,.007,'ice',(x,.2,1.93),(a,30,0),seg=26,rseg=5) for a in (20,80,140)]); return k.M
# ---------- Берег ----------
def one(n,seed,**k): M=Model(n,seed=seed,**k); return M
def p_larch():
    M=one('p_larch',211,ao_dist=1.6); r=random.Random(5); M.add('root',tube(curve([(0,0,0),(.12,0,2.2),(-.08,.05,4.6),(.05,0,7.4)],14),lerp_list([.3,.22,.15,.03],14),'bark',10,noise_amt=.12),*[tb([(math.cos(a)*.15,math.sin(a)*.15,.35),(math.cos(a)*.45,math.sin(a)*.45,.1),(math.cos(a)*.8,math.sin(a)*.8,-.08)],[.13,.09,.03],'bark',6,7) for a in (0,1.3,2.5,3.8,5.1)])
    for i in range(24):
        z=1.9+i*.225; a=i*2.4; L=(1.9-.062*i)*(.8+.4*r.random()); d=(math.cos(a),math.sin(a)); M.add('root',tb([(0,0,z),(d[0]*L*.55,d[1]*L*.55,z+.06),(d[0]*L,d[1]*L,z-.16*L)],[.045,.03,.01],'bark',6,5),*[blob([ball(.36*L/1.6*(1.15-.25*n),'larch' if (i+n)%3 else 'larch_d',(d[0]*L*(.38+.28*n),d[1]*L*(.38+.28*n),z-.02-.05*n*L),scale=(1.15,1.15,.42),sub=2)],.13,1,.35,noise_amt=.09,noise_scale=5) for n in range(3)])
    M.add('root',blob([ball(.2,'larch',(.04,0,7.0),scale=(1.2,1.2,.8),sub=2),ball(.12,'larch',(.05,0,7.3),scale=(1,1,2.2),sub=2)],.09,1,.5,noise_amt=.06,noise_scale=5)); return M
def p_serge(): # коновязь с лентами на берегу
    M=one('p_serge',212,ao_dist=.6)
    for i,(x,y,h) in enumerate(((0,0,3.1),(-1.0,.35,2.6),(1.05,-.2,2.75))):
        M.add('root',cyl(.13,.11,h,'plank',(x,y,h/2),seg=10,noise_amt=.01),lathe([(.12,0),(.19,.1),(.12,.24),(.17,.34),(.0,.6)],'wood_r',(x,y,h),seg=12),torus(.13,.03,'wood_d',(x,y,h-.3),seg=14,rseg=6))
        for n in range(8): z=h-.45-.19*n; m=('rib_b','rib_w','rib_y','rib_r','rib_g')[(n+i)%5]; a=n*1.9+i; M.add('root',torus(.135,.045,m,(x,y,z),seg=12,rseg=6),prism([(-.05,0),(.05,0),(.09,-.42-.08*(n%3)),(.02,-.34),(-.04,-.46)],.012,m,(x+math.sin(a)*.15,y+math.cos(a)*.15,z),(16,0,-math.degrees(a)),.003))
    return M
def p_nest():
    M=one('p_nest',213,ao_dist=.5); r=random.Random(9)
    for i in range(46): a=i*2.399; R=1.02+.16*math.sin(i*1.7); z=.1+.36*((i*7)%10)/10; M.add('root',tb([(math.cos(a)*R,math.sin(a)*R,z),(math.cos(a+.5)*(R+.1),math.sin(a+.5)*(R+.1),z+.1+.1*r.random()),(math.cos(a+1.05)*R,math.sin(a+1.05)*R,z+.02)],[.05,.045,.02],'hay' if i%3 else 'bark_d',5,5))
    M.add('root',ball(1.0,'bark_d',(0,0,.02),scale=(1,1,.16),sub=2),*[ball(.27+.05*(i%2),'egg',(math.cos(i*1.26)*.5*(i<5),math.sin(i*1.26)*.5*(i<5),.36),(12*i,20*i,0),(.86,.86,1.22),sub=3) for i in range(6)],*[ball(.05,'yz',(math.cos(i*1.26+.3)*.66,math.sin(i*1.26+.3)*.66,.42+.05*(i%3)),scale=(1,1,.5),sub=1) for i in range(5)]); return M
def p_pump(): # водосос: пасть-воронка пьёт озеро, пузырь светится байкальской водой
    M=one('p_pump',214,ao_dist=1.); M.add('root',*[tb([(math.cos(a)*1.5,math.sin(a)*1.5,-.1),(math.cos(a)*1.05,math.sin(a)*1.05,1.3),(math.cos(a)*.55,math.sin(a)*.55,2.25)],[.14,.12,.1],'bone',8,7) for a in (.5,2.6,4.7)],lathe([(.0,1.6),(.55,1.72),(.86,2.2),(.92,2.75),(.7,3.25),(.35,3.5),(0,3.55)],'bai',seg=26),*[torus(R,.07,'copper',(0,0,z),seg=28,rseg=7) for R,z in ((.6,1.76),(.95,2.5),(.72,3.24))],*[tb([(math.cos(a)*.6,math.sin(a)*.6,1.75),(math.cos(a)*.99,math.sin(a)*.99,2.5),(math.cos(a)*.7,math.sin(a)*.7,3.26)],[.05,.055,.05],'copper',8,6) for a in [i*1.047 for i in range(6)]],lathe([(.34,3.45),(.26,3.7),(.4,3.95),(.52,4.2),(.44,4.25),(.0,4.0)],'gold',seg=20),*[horn([(math.cos(a)*.48,math.sin(a)*.48,4.15),(math.cos(a)*.7,math.sin(a)*.7,4.5),(math.cos(a)*.5,math.sin(a)*.5,4.9)],.08,.01,'bone',8,7) for a in [i*1.257 for i in range(5)]])
    M.add('root',tube(curve([(.0,.6,2.0),(.0,1.4,2.5),(.0,2.3,1.9),(.0,2.9,.7),(.0,3.3,-.2)],22),lerp_list([.2,.24,.24,.26,.34],22),'yz_d',12),*[torus(.27,.045,'copper',p,(a,0,0),seg=18,rseg=6) for p,a in (((0,1.4,2.5),90),((0,2.15,2.05),50),((0,2.75,1.05),28))]); return M
def p_ytotem():
    M=one('p_ytotem',215,ao_dist=.7); M.add('root',cyl(.17,.13,3.6,'wood_d',(0,0,1.8),seg=10,noise_amt=.02),box((2.0,.13,.13),'wood_d',(0,0,3.1),bevel=.03),blob([ball(.36,'bone',(0,.12,3.75),scale=(1,1.15,.8)),tb([(0,.3,3.68),(0,.75,3.55),(0,1.1,3.52)],[.26,.2,.12],'bone')],.06,2,.5),*[ball(.1,'yz_y',(s*.2,.4,3.8),sub=2) for s in (-1,1)],*[horn([(s*.22,.0,3.95),(s*.55,-.1,4.25),(s*.6,-.2,4.75)],.1,.01,'bone_d',9,8) for s in (-1,1)],*[horn([(s*(.17-.02*i),.62+.13*i,3.45),(s*(.17-.02*i),.64+.13*i,3.36),(s*(.16-.02*i),.65+.13*i,3.26)],.03,.004,'teeth',4,5) for s in (-1,1) for i in range(4)],*[prism([(-.42,0),(.42,0),(.4,-1.3),(.2,-1.62),(0,-1.35),(-.2,-1.7),(-.4,-1.32)],.03,'cloth_r',(s*.55,.02,3.06),(4,0,0),.008) for s in (-1,1)],*[torus(.17,.03,'yz_y',(s*.55,.07,2.35),(90,0,0),seg=16,rseg=5) for s in (-1,1)],*[prism([(-.035,.13),(.035,.13),(.035,-.13),(-.035,-.13)],.03,'yz_y',(s*.55,.07,2.35),(0,0,0),.008) for s in (-1,1)]); return M
def all_models(): return dict(en_yashka=en_yashka,en_yakop=en_yakop,en_yaplev=en_yaplev,en_yapan=en_yapan,boss_yasher=boss_yasher,p_larch=p_larch,p_serge=p_serge,p_nest=p_nest,p_pump=p_pump,p_ytotem=p_ytotem)
