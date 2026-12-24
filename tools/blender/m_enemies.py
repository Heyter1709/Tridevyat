from lib import *
import palette
def rig(M,hipz,shz,sx,hx,kz,az,elb,wri,headz,ty=0):
    J=M.joint; J('hips',(0,0,hipz)); J('torso',(0,0,hipz+.06),'hips'); J('head',(0,ty,headz),'torso')
    for s,k in ((-1,'l'),(1,'r')):
        J('arm_'+k,(s*sx,ty*.8,shz),'torso'); J('fore_'+k,(s*(sx+.06),ty*.8,elb),'arm_'+k); J('hand_'+k,(s*(sx+.06),ty*.8,wri),'fore_'+k)
        J('thigh_'+k,(s*hx,0,hipz),'hips'); J('shin_'+k,(s*hx,.02,kz),'thigh_'+k); J('foot_'+k,(s*hx,0,az),'shin_'+k)
def claws(x,y,z,m,s=1,L=.12,n=3,r=.018,sp=.04):
    return [horn([(x+(i-(n-1)/2)*sp*.3,y+(i-(n-1)/2)*sp,z),(x-s*.01,y+(i-(n-1)/2)*sp*1.2+.01,z-L*.6),(x-s*.045,y+(i-(n-1)/2)*sp*1.2+.025,z-L)],r,.003,m,6,6) for i in range(n)]
def upyr():
    M=Model('en_upyr',seed=3); rig(M,.8,1.33,.24,.13,.44,.1,1.02,.66,1.42,.12)
    M.add('hips',blob([ball(.15,'ghoul_d',(0,0,.82),scale=(1.1,.8,.8)),lathe([(.13,.9),(.2,.8),(.24,.55),(.2,.5)],'cloth_k',seg=18,noise_amt=.05,noise_scale=6)],.025,2,.5),*[prism([(-.05,0),(.05,0),(.03,-.32),(-.01,-.4),(-.045,-.27)],.014,'cloth_k',(math.sin(a)*.17,math.cos(a)*.14,.8),(8,0,-math.degrees(a)),.004) for a in (0,.9,-.8,2.2,3.1,-2.3)])
    M.add('torso',blob([ball(.17,'ghoul',(0,.0,.98),scale=(1,.75,1)),ball(.24,'ghoul',(0,.06,1.2),scale=(1.08,.8,.85)),ball(.12,'ghoul',(-.2,.07,1.33)),ball(.12,'ghoul',(.2,.07,1.33)),tube([(0,.08,1.3),(0,.16,1.45)],[.1,.075],'ghoul',10)],.024,5,.5))
    for i in range(4): M.add('torso',torus(.17-.012*i,.016,'ghoul_d',(0,.05,1.2-.065*i),(12,0,-60),seg=14,rseg=5,scale=(1.12,.95,1),arc=300))
    for i in range(6): M.add('torso',ball(.032,'bone_d',(0,-.15+abs(i-3)*.012,1.4-.085*i),scale=(.8,1.3,.8),sub=1))
    M.add('torso',lathe([(.285,1.1),(.3,1.2),(.29,1.32),(.2,1.42),(.13,1.45)],'cloth_r',(0,.055,0),seg=22,scale=(1.06,.86,1),noise_amt=.03,noise_scale=7),*[prism([(-.06,0),(.06,0),(.045,-.13),(.0,-.2-.06*(i%3)),(-.04,-.1)],.018,'cloth_r' if i%4 else 'linen',(math.sin(a)*.3,.055+math.cos(a)*.245,1.12),(6*math.cos(a),0,-math.degrees(a)),.004) for i,a in enumerate([k*.63 for k in range(10)])],prism([(-.07,-.06),(.06,-.05),(.07,.06),(-.05,.07)],.02,'linen',(.12,.29,1.24),(10,12,-20),.004))
    M.add('head',blob([ball(.135,'ghoul',(0,.19,1.57),scale=(.95,1.1,1.05)),ball(.08,'ghoul',(0,.27,1.5),scale=(1,1,.8)),ball(.05,'ghoul_d',(-.065,.27,1.62),scale=(1.3,.7,.6)),ball(.05,'ghoul_d',(.065,.27,1.62),scale=(1.3,.7,.6))],.018,4,.6))
    for s in (-1,1):
        M.add('head',ball(.032,'g_cyan',(s*.058,.292,1.585),scale=(1.15,.6,.8),sub=2),horn([(s*.12,.17,1.58),(s*.2,.12,1.64),(s*.27,.05,1.74)],.045,.004,'ghoul',8,7,flat=.45))
        for i in range(2): M.add('head',horn([(s*(.022+.03*i),.335-.01*i,1.505),(s*(.024+.03*i),.345-.01*i,1.47),(s*(.022+.03*i),.335,1.44-.01*(1-i))],.012,.002,'teeth',4,5))
    M.add('head',*[horn([(x,.12+.03*(i%2),1.69),(x*1.4,.02,1.72),(x*1.7,-.07,1.6-.05*(i%3))],.02,.003,'cloth_k',6,5) for i,x in enumerate((-.09,-.05,-.01,.03,.07,.1))])
    M.joint('jaw',(0,.18,1.5),'head'); M.add('jaw',blob([ball(.075,'ghoul_d',(0,.25,1.44),scale=(1,1.1,.5))],.015,2,.6),*[horn([(x,.315-abs(x),1.45),(x,.325-abs(x),1.475),(x,.32-abs(x),1.5)],.011,.002,'teeth',4,5) for x in (-.05,-.025,0,.025,.05)])
    for s,k in ((-1,'l'),(1,'r')):
        x=s*.24; f=s*.3
        M.add('arm_'+k,blob([tube(curve([(x,.1,1.33),(x+s*.05,.09,1.18),(f,.1,1.02)],8),lerp_list([.075,.06,.05],8),'ghoul',9)],.02,3,.5))
        M.add('fore_'+k,blob([tube(curve([(f,.1,1.02),(f+s*.01,.11,.85),(f,.1,.66)],8),lerp_list([.055,.065,.045],8),'ghoul',9)],.02,3,.5),torus(.062,.02,'rope',(f,.105,.74),seg=12,rseg=6))
        M.add('hand_'+k,ball(.06,'ghoul_d',(f,.1,.62),scale=(.7,1.1,1.1),sub=2),*claws(f,.1,.59,'bone',s,.2,4,.02,.04),horn([(f,.16,.62),(f-s*.03,.2,.57),(f-s*.05,.2,.5)],.018,.003,'bone',6,6))
        l=s*.13
        M.add('thigh_'+k,blob([tube(curve([(l,0,.8),(l+s*.02,.05,.62),(l,.03,.44)],8),lerp_list([.09,.075,.055],8),'ghoul',9)],.02,3,.5)); M.add('shin_'+k,blob([tube(curve([(l,.03,.44),(l,-.03,.28),(l,0,.1)],8),lerp_list([.055,.06,.04],8),'ghoul',9)],.02,3,.5))
        M.add('foot_'+k,blob([ball(.06,'ghoul_d',(l,.02,.05),scale=(1,1.5,.75))],.018,2,.6),*[horn([(l+(i-1)*.035,.08,.05),(l+(i-1)*.045,.14,.045),(l+(i-1)*.05,.18,.01)],.022,.004,'bone',5,6) for i in range(3)])
    return M
def bonep(a,b,r,m='bone'):
    a,b=V(a),V(b); pts=[a.lerp(b,t) for t in (0,.08,.2,.5,.8,.92,1)]; return tube(pts,[r*1.3,r*1.5,r*.9,r*.75,r*.9,r*1.5,r*1.25],m,8)
def skull(m,x,y,z,r,eye):
    p=[blob([ball(r,m,(x,y,z),scale=(.92,1.05,1)),ball(r*.6,m,(x,y+r*.62,z-r*.55),scale=(1,.9,.9)),ball(r*.3,m,(x-r*.55,y+r*.6,z-r*.3)),ball(r*.3,m,(x+r*.55,y+r*.6,z-r*.3))],r*.13,3,.6)]
    for s in (-1,1): p+=[ball(r*.3,'char',(x+s*r*.4,y+r*.86,z-r*.08),scale=(1.05,.55,1),sub=2),ball(r*.17,eye,(x+s*r*.4,y+r*.98,z-r*.08),scale=(1,.6,1),sub=2)]
    p+=[prism([(0,r*.14),(r*.1,-r*.08),(-r*.1,-r*.08)],r*.12,'char',(x,y+r*1.18,z-r*.42),bevel=.002)]
    p+=[box((r*.13,r*.1,r*.2),'teeth',(x+(i-2.5)*r*.15,y+r*1.13-abs(i-2.5)*r*.05,z-r*.85),bevel=r*.03) for i in range(6)]
    return p
def strelec(name='en_strelec',eye='g_green'):
    M=Model(name,seed=5); rig(M,.82,1.36,.2,.1,.45,.08,1.1,.86,1.44)
    M.add('hips',blob([ball(.12,'bone_d',(0,0,.82),scale=(1.2,.75,.7)),ball(.06,'bone_d',(-.1,0,.86),scale=(.7,1,1.2)),ball(.06,'bone_d',(.1,0,.86),scale=(.7,1,1.2))],.018,3,.5))
    for i in range(7): M.add('torso',ball(.035,'bone_d',(0,-.03,.9+.075*i),scale=(1,1,.8),sub=1))
    for i in range(5):
        z=1.32-.068*i; r=.15+.012*math.sin(i*.9+.5); M.add('torso',torus(r,.0155,'bone',(0,.02,z),(-14,0,110),seg=18,rseg=6,scale=(.85,1.15,1),arc=320))
    M.add('torso',box((.045,.022,.26),'bone',(0,.155,1.2),(-8,0,0),bevel=.01),tube([(-.2,.02,1.37),(-.08,.08,1.36),(0,.1,1.35),(.08,.08,1.36),(.2,.02,1.37)],.017,'bone',7))
    # остатки стрелецкого кафтана
    M.add('torso',lathe([(.13,1.43),(.2,1.38),(.235,1.28),(.21,1.1),(.215,.95)],'cloth_r',seg=20,arc=235,scale=(1.05,.85,1),rot=(0,0,152),noise_amt=.02,noise_scale=6),lathe([(.2,.95),(.24,.8),(.29,.55),(.285,.548),(.23,.8),(.19,.95)],'cloth_r',seg=22,arc=250,rot=(0,0,145),noise_amt=.035,noise_scale=6))
    M.add('torso',prism([(-.028,.33),(.028,.33),(.028,-.33),(-.028,-.33)],.02,'leather',(0,.175,1.17),(-4,-34,0),.006),*[cyl(.018,.018,.07,'wood_d',(-.12+.06*i,.195,1.0+.09*i),(0,-34,0),seg=8,bevel=.004) for i in range(4)])
    M.add('head',*skull('bone',0,.02,1.62,.125,eye)); M.joint('jaw',(0,.04,1.54),'head')
    M.add('jaw',tube(curve([(-.085,.03,1.55),(-.075,.09,1.48),(0,.155,1.465),(.075,.09,1.48),(.085,.03,1.55)],12),.02,'bone',7),*[box((.017,.014,.022),'teeth',((i-2)*.022,.158-abs(i-2)*.008,1.492),bevel=.003) for i in range(5)])
    M.add('head',lathe([(.15,1.68),(.165,1.7),(.16,1.735),(.135,1.74)],'fur',seg=18,noise_amt=.01,noise_scale=14),lathe([(.14,1.72),(.135,1.82),(.09,1.95),(.03,2.03),(0,2.04)],'cloth_r',seg=18,bend=-.05,noise_amt=.01))
    for s,k in ((-1,'l'),(1,'r')):
        x=s*.2; f=s*.26
        M.add('arm_'+k,ball(.05,'bone',(x,0,1.36),sub=2),bonep((x,0,1.35),(f,0,1.1),.025),lathe([(.0,.05),(.07,.03),(.085,-.03),(.08,-.15),(.07,-.15)],'cloth_r',(x+s*.015,0,1.35),(0,-s*14,0),seg=12,noise_amt=.012,noise_scale=9))
        M.add('fore_'+k,bonep((f-.015,0,1.1),(f-.012,0,.86),.017),bonep((f+.02,0,1.1),(f+.015,0,.86),.015))
        M.add('hand_'+k,ball(.035,'bone',(f,0,.84),scale=(.7,1.2,1),sub=1),*[tube([(f,y,.82),(f-s*.01,y*1.3,.77),(f-s*.035,y*1.3,.735)],[.013,.012,.008],'bone',5) for y in (-.03,-.01,.012,.034)])
        l=s*.1; M.add('thigh_'+k,bonep((l,0,.82),(l,.02,.45),.03)); M.add('shin_'+k,bonep((l,.02,.45),(l,0,.08),.024),lathe([(.05,.3),(.066,.28),(.058,.1),(.05,.09)],'leather',(l,0,0),seg=12)); M.add('foot_'+k,blob([ball(.055,'leather',(l,0,.055)),ball(.055,'leather',(l,.09,.04),scale=(1,1.5,.7)),horn([(l,.14,.04),(l,.2,.05),(l,.22,.09)],.035,.01,'leather',5,7)],.018,2,.5))
    M.joint('weapon',(.26,.04,.8),'hand_r')
    M.add('weapon',box((.045,.5,.07),'wood_d',(.26,-.02,.8),bevel=.014),prism([(-.3,.0),(-.02,.03),(-.02,-.03),(-.3,-.12)],.045,'wood_d',(.26,-.2,.8),(0,0,90),.012),cyl(.022,.019,.85,'iron',(.26,.42,.835),(-90,0,0),seg=10),*[torus(.034,.008,'gold',(.26,y,.82),(90,0,0),seg=12,rseg=5,scale=(1,1.4,1)) for y in (.15,.4)],lathe([(.019,0),(.034,.05),(.026,.05)],'iron',(.26,.83,.835),(-90,0,0),seg=12),box((.012,.09,.05),'iron',(.295,.0,.85),bevel=.004))
    return M
def anchutka():
    M=Model('en_anchutka',seed=7); J=M.joint; J('torso',(0,0,.5)); J('head',(0,.05,.62),'torso'); J('tail',(0,-.18,.42),'torso')
    M.add('torso',blob([ball(.2,'imp',(0,0,.45),scale=(1,.95,1.05)),ball(.12,'imp_l',(0,.13,.42),scale=(1,.7,1.1))],.025,4,.5))
    M.add('head',blob([ball(.19,'imp',(0,.08,.72),scale=(1.12,1,.95)),ball(.1,'imp_l',(0,.22,.65),scale=(1.25,.8,.7)),ball(.045,'imp_l',(0,.31,.7),scale=(1.1,1,.8))],.022,4,.6))
    for s in (-1,1):
        M.add('head',ball(.062,'g_yel',(s*.088,.225,.765),(0,s*18,0),(1,.55,1.1),sub=2),ball(.018,'char',(s*.08,.262,.76),scale=(.6,.5,1.6),sub=1),prism([(-.07,.0),(.07,.035),(.06,.06),(-.07,.035)],.04,'imp',(s*.09,.235,.815),(0,-s*24 if s>0 else 24,0),.012),
            horn([(s*.16,.05,.8),(s*.32,.02,.9),(s*.47,-.04,.86)],.075,.006,'imp_l',10,8,flat=.35),horn([(s*.08,.04,.88),(s*.12,.05,.98),(s*.08,.1,1.06)],.032,.004,'bone',8,7),horn([(s*.055,.29,.63),(s*.058,.31,.59),(s*.05,.31,.55)],.014,.002,'teeth',4,5))
    M.add('head',horn([(-.1,.26,.63),(0,.31,.605),(.1,.26,.63)],.012,.01,'char',8,5))
    M.add('tail',horn([(0,-.17,.4),(0,-.34,.3),(0,-.46,.42),(0,-.44,.58)],.04,.014,'imp',14,7),prism([(-.05,0),(.05,0),(0,.12)],.02,'imp_l',(0,-.44,.58),(0,0,90),.006))
    for s,k in ((-1,'l'),(1,'r')):
        J('wing_'+k,(s*.12,-.1,.56),'torso'); J('arm_'+k,(s*.17,.04,.5),'torso'); J('thigh_'+k,(s*.09,0,.3),'torso')
        pts=[(0,0),(.22,.2),(.5,.26),(.72,.12),(.58,.06),(.56,-.08),(.42,-.03),(.36,-.17),(.24,-.08),(.14,-.18),(.05,-.12)]
        w=[prism(pts,.016,'imp_l',(.12,-.12,.56),(8,0,-14),.004,segs=1),tube(curve([(.12,-.115,.56),(.33,-.165,.77),(.61,-.23,.83),(.81,-.28,.69)],12),lerp_list([.028,.022,.016,.006],12),'imp',7),tube([(.61,-.23,.82),(.54,-.215,.52)],[.014,.005],'imp',5),tube([(.45,-.19,.8),(.36,-.17,.42)],[.014,.005],'imp',5)]
        M.add('wing_'+k,*[p.mirrored() if s<0 else p for p in w])
        M.add('arm_'+k,horn([(s*.17,.05,.5),(s*.26,.1,.42),(s*.24,.2,.36)],.04,.028,'imp',8,7),*claws(s*.24,.2,.36,'bone',s,.08,3,.012,.03))
        M.add('thigh_'+k,horn([(s*.09,.02,.32),(s*.11,.06,.2),(s*.1,-.02,.1)],.055,.028,'imp',8,7),ball(.04,'char',(s*.1,.0,.07),scale=(1,1.3,.8),sub=1))
    return M
def penek():
    M=Model('en_penek',seed=9,ao_dist=.6); J=M.joint; J('hips',(0,0,.62)); J('torso',(0,0,.7),'hips'); J('head',(0,.3,1.35),'torso'); J('jaw',(0,.4,1.2),'torso')
    body=[lathe([(0,.45),(.4,.5),(.52,.75),(.5,1.2),(.46,1.6),(.52,1.85),(0,1.85)],'bark',seg=20,noise_amt=.05,noise_scale=4)]
    for i in range(7):
        a=2*PI*i/7+.3; body.append(horn([(math.cos(a)*.38,math.sin(a)*.38,1.7),(math.cos(a)*.52,math.sin(a)*.52,1.92),(math.cos(a)*.56,math.sin(a)*.56,2.08+.1*(i%3))],.12,.03,'bark',8,8))
    for s in (-1,1): body+=[ball(.2,'bark',(s*.45,.02,1.5)),ball(.13,'bark_d',(s*.17,.42,1.62),scale=(1.4,.7,.6))]
    M.add('torso',blob(body,.045,3,.45,noise_amt=.035,noise_scale=5),lathe([(0,1.88),(.12,1.885),(.13,1.875),(.25,1.885),(.26,1.875),(.38,1.88),(.42,1.86),(.42,1.8)],'stump_in',seg=26,noise_amt=.015))
    for s in (-1,1): M.add('torso',ball(.1,'char',(s*.17,.475,1.5),scale=(1.15,.5,.9),sub=2),ball(.062,'g_green',(s*.17,.52,1.5),scale=(1.1,.5,.85),sub=2))
    M.add('torso',ball(.24,'char',(0,.42,1.2),scale=(1.1,.35,.55),sub=2),*[prism([(-.035,0),(.035,0),(0,-.13)],.06,'wood_l',(x,.505-abs(x)*.25,1.31),bevel=.01) for x in (-.18,-.09,0,.09,.18)],horn([(0,.46,1.5),(0,.62,1.42),(.02,.74,1.4)],.075,.03,'bark',8,8))
    M.add('jaw',blob([ball(.22,'bark_d',(0,.42,1.06),scale=(1.1,.55,.45))],.035,2,.5,noise_amt=.01),*[prism([(-.03,0),(.03,0),(0,.1)],.05,'wood_l',(x,.51-abs(x)*.3,1.1),bevel=.008) for x in (-.14,-.05,.05,.14)])
    for i,(a,r,z) in enumerate(((.6,.42,1.9),(2.4,.3,1.9),(4.1,.5,1.35),(5.4,.52,1.0),(3.3,.5,1.65))):
        x,y=math.cos(a)*r,math.sin(a)*r; c=.09+.03*(i%3); M.add('torso',cyl(.03,.025,.12,'mush_s',(x,y,z+.05),seg=8),lathe([(0,.075),(c*.6,.055),(c,.0),(c*.8,-.012),(0,-.0)],['mush','mush_c'][i%2],(x,y,z+.11),seg=14))
    M.add('torso',*[ball(.12,'moss',(math.cos(a)*.46,math.sin(a)*.46,z),scale=(1.2,1.2,.45),sub=2,noise_amt=.03,noise_scale=9) for a,z in ((1.2,1.82),(3.6,1.8),(5.1,1.55),(2.6,1.2))])
    for s,k in ((-1,'l'),(1,'r')):
        J('arm_'+k,(s*.5,.02,1.5),'torso'); J('fore_'+k,(s*.78,.05,1.12),'arm_'+k); J('hand_'+k,(s*.84,.12,.62),'fore_'+k); J('thigh_'+k,(s*.26,0,.6),'hips'); J('foot_'+k,(s*.3,0,.2),'thigh_'+k)
        M.add('arm_'+k,blob([tube(curve([(s*.45,.02,1.52),(s*.68,.02,1.4),(s*.78,.05,1.12)],10),lerp_list([.15,.13,.12],10),'bark',10)],.04,2,.5,noise_amt=.025,noise_scale=6))
        M.add('fore_'+k,blob([tube(curve([(s*.78,.05,1.14),(s*.86,.1,.9),(s*.84,.12,.6)],10),lerp_list([.12,.17,.2],10),'bark',10),horn([(s*.88,.0,.95),(s*1.02,-.08,1.05),(s*1.06,-.1,1.2)],.05,.012,'bark',7,6)],.04,2,.5,noise_amt=.03,noise_scale=6))
        M.add('hand_'+k,blob([ball(.21,'bark_d',(s*.84,.13,.5),scale=(.95,1.1,.95))]+[horn([(s*(.84+.1*(i-1)),.24,.46),(s*(.84+.12*(i-1)),.36,.36),(s*(.82+.1*(i-1)),.36,.24)],.075,.03,'bark',8,7) for i in range(3)],.035,2,.5,noise_amt=.02,noise_scale=7))
        M.add('thigh_'+k,blob([tube([(s*.24,0,.65),(s*.3,.02,.18)],[.19,.17],'bark',10)],.04,2,.5,noise_amt=.02)); M.add('foot_'+k,blob([horn([(s*.3,0,.2),(s*.3+math.cos(a)*.2,math.sin(a)*.2,.1),(s*.3+math.cos(a)*.36,math.sin(a)*.36,.03)],.12,.025,'bark',8,7) for a in (.4,1.6,2.8,4.2,5.4)],.035,2,.5))
    return M
def zlyden():
    M=Model('en_zlyden',seed=11); J=M.joint; J('torso',(0,0,.3)); J('jaw',(0,.02,.3),'torso')
    M.add('torso',blob([ball(.2,'fur',(0,0,.42),scale=(1.05,1,.9)),*[horn([(math.cos(a)*.14,math.sin(a)*.12,.5),(math.cos(a)*.22,math.sin(a)*.2-.03,.62),(math.cos(a)*.24,math.sin(a)*.22-.09,.7)],.05,.005,'fur',6,6) for a in (0,.8,1.6,2.4,3.14,4,4.7,5.5)]],.024,2,.55),lathe([(0,.0),(.17,.0),(.185,.03),(0,.06)],'char',(0,.03,.33),seg=16))
    for s in (-1,1): M.add('torso',ball(.055,'g_red',(s*.085,.165,.46),(0,s*20,0),(1,.55,.85),sub=2),*[horn([(s*(.03+.05*i),.2-.03*i,.36),(s*(.03+.05*i),.215-.03*i,.32),(s*(.03+.045*i),.2-.03*i,.27)],.017,.002,'teeth',4,5) for i in range(3)])
    M.add('jaw',blob([ball(.18,'fur',(0,.01,.24),scale=(1.05,1.05,.5))],.024,2,.5),lathe([(0,.0),(.15,.0),(.16,-.02)],'cloth_r',(0,.02,.305),seg=14),*[horn([(x,.19-abs(x)*.5,.28),(x,.205-abs(x)*.5,.33),(x,.19-abs(x)*.5,.37)],.015,.002,'teeth',4,5) for x in (-.12,-.06,0,.06,.12)])
    for s,k in ((-1,'l'),(1,'r')):
        J('thigh_'+k,(s*.09,0,.18),'torso'); M.add('thigh_'+k,horn([(s*.09,0,.2),(s*.12,.04,.12),(s*.11,.0,.04)],.045,.026,'fur_l',7,7),*[horn([(s*.11+(i-1)*.03,.02,.035),(s*.11+(i-1)*.045,.08,.03),(s*.11+(i-1)*.05,.12,.005)],.018,.003,'bone',5,5) for i in range(3)])
        J('arm_'+k,(s*.18,.02,.36),'torso'); M.add('arm_'+k,horn([(s*.17,.02,.37),(s*.27,.06,.33),(s*.28,.14,.27)],.034,.022,'fur_l',7,6),*claws(s*.28,.14,.27,'bone',s,.07,3,.011,.025))
    return M
def kikimora():
    M=Model('en_kikimora',seed=13); J=M.joint; J('hips',(0,0,.9)); J('torso',(0,0,.95),'hips'); J('head',(0,.1,1.5),'torso'); J('jaw',(0,.16,1.56),'head')
    M.add('hips',lathe([(.1,1.05),(.17,.9),(.27,.6),(.36,.28),(.4,.16),(.37,.17),(.3,.4),(.2,.8)],'cloth_g',seg=26,noise_amt=.05,noise_scale=5),*[prism([(-.05,0),(.05,0),(.02,-.55),(-.03,-.66)],.012,['moss','cloth_g','leaf_t'][i%3],(math.sin(a)*.17,math.cos(a)*.16,.88),(19,0,-math.degrees(a)),.004,noise_amt=.02) for i,a in enumerate([k*.7 for k in range(9)])])
    M.add('torso',blob([ball(.13,'skin_w',(0,.02,1.05),scale=(1,.8,1.2)),ball(.15,'skin_w',(0,.05,1.28),scale=(1.1,.8,.9)),tube([(0,.07,1.35),(0,.13,1.52)],[.065,.05],'skin_w',9)],.022,4,.5),lathe([(.12,1.4),(.2,1.34),(.25,1.2),(.23,1.18),(.16,1.3)],'moss',(0,.03,0),seg=18,noise_amt=.03,noise_scale=9),*[ball(.02,'g_green',(math.sin(a)*.17,.06+math.cos(a)*.13,1.36),sub=1) for a in (-.9,-.45,0,.45,.9)])
    M.add('head',blob([ball(.12,'skin_w',(0,.17,1.65),scale=(.9,1.05,1.1)),horn([(0,.27,1.65),(0,.4,1.6),(0,.45,1.52)],.04,.012,'skin_w',8,7),ball(.035,'skin_w',(-.055,.25,1.71),scale=(1.3,.8,.6)),ball(.035,'skin_w',(.055,.25,1.71),scale=(1.3,.8,.6))],.017,3,.6),*[ball(.028,'g_green',(s*.052,.278,1.67),scale=(1.1,.6,.9),sub=2) for s in (-1,1)])
    for i in range(16):
        a=PI*(.02+.96*i/15)+PI; x=math.cos(a)*.11; y=.14+math.sin(a)*.1; L=.55+.18*((i*7)%5)/5; M.add('head',horn([(x*.6,y+.04,1.76),(x*1.6,y-.04,1.62),(x*2.0,y-.1,1.62-L*.5),(x*1.8,y-.08,1.62-L)],.034,.006,['moss_t','leaf_t','moss'][i%3],10,5,flat=.55))
    for s in (-1,1): M.add('head',horn([(s*.06,.1,1.76),(s*.16,.04,1.92),(s*.14,.0,2.06),(s*.22,-.04,2.14)],.026,.004,'bark',10,6),horn([(s*.14,.05,1.9),(s*.24,.06,1.95),(s*.28,.05,2.03)],.014,.003,'bark',6,5))
    M.add('jaw',blob([ball(.055,'skin_w',(0,.24,1.55),scale=(.9,1.2,.55))],.014,2,.6))
    for s,k in ((-1,'l'),(1,'r')):
        J('arm_'+k,(s*.17,.04,1.33),'torso'); J('fore_'+k,(s*.27,.05,1.05),'arm_'+k); J('hand_'+k,(s*.27,.1,.74),'fore_'+k)
        M.add('arm_'+k,tube(curve([(s*.16,.04,1.34),(s*.24,.02,1.2),(s*.27,.05,1.05)],8),lerp_list([.045,.034,.032],8),'skin_w',8)); M.add('fore_'+k,tube(curve([(s*.27,.05,1.05),(s*.29,.06,.9),(s*.27,.1,.74)],8),lerp_list([.033,.036,.024],8),'skin_w',8),torus(.04,.012,'rope',(s*.28,.07,.82),seg=10,rseg=5))
        M.add('hand_'+k,ball(.035,'skin_w',(s*.27,.1,.72),scale=(.7,1.1,1.1),sub=1),*claws(s*.27,.1,.7,'skin_w',s,.2,4,.012,.026))
    return M
def volkolak():
    M=Model('en_volkolak',seed=15,ao_dist=.4); J=M.joint; J('hips',(0,-.18,.95)); J('torso',(0,-.12,1.0),'hips'); J('head',(0,.38,1.42),'torso'); J('jaw',(0,.5,1.38),'head'); J('tail',(0,-.3,.98),'hips')
    M.add('hips',blob([ball(.2,'fur',(0,-.18,.95),scale=(1,.9,.95))],.03,2,.5))
    spk=[horn([(x,y,z),(x*1.2,y-.07,z+.08),(x*1.4,y-.17,z+.1)],.055,.005,'fur',6,6) for x,y,z in ((0,.2,1.55),(-.1,.12,1.5),(.1,.12,1.5),(0,.04,1.5),(-.12,0,1.4),(.12,0,1.4),(0,-.1,1.36),(-.08,-.18,1.22),(.08,-.18,1.22),(0,-.25,1.15))]
    M.add('torso',blob([ball(.21,'fur',(0,-.05,1.12),scale=(1,1.1,1)),ball(.29,'fur',(0,.12,1.3),scale=(1.08,1.05,.9)),ball(.17,'fur_l',(0,.27,1.22),scale=(1,.8,1.1)),ball(.15,'fur',(0,.3,1.45),scale=(1.1,1.2,1))]+spk,.032,2,.5))
    M.add('head',blob([ball(.15,'fur',(0,.48,1.52),scale=(1.05,1.1,.95)),tube([(0,.55,1.49),(0,.7,1.46),(0,.8,1.45)],[.095,.075,.055],'fur',10),ball(.06,'fur_l',(0,.66,1.44),scale=(1.1,1.6,.6)),*[horn([(s*.09,.42,1.62),(s*.13,.4,1.74),(s*.12,.37,1.84)],.055,.006,'fur',7,7,flat=.5) for s in (-1,1)],*[horn([(s*.14,.45,1.5),(s*.22,.36,1.48),(s*.25,.25,1.42)],.05,.005,'fur_l',6,6) for s in (-1,1)]],.022,2,.6),ball(.034,'char',(0,.845,1.475),scale=(1.2,.8,.9),sub=2))
    for s in (-1,1): M.add('head',ball(.03,'g_red',(s*.072,.608,1.565),(0,s*22,0),(1.25,.7,.7),sub=2),prism([(-.05,0),(.05,.02),(.04,.045),(-.045,.03)],.05,'fur',(s*.075,.6,1.59),(-20,-s*20 if s>0 else 20,0),.01),*[horn([(s*(.048-.006*i),.77-.055*i,1.43),(s*(.05-.006*i),.775-.055*i,1.395),(s*(.046-.006*i),.77-.055*i,1.37+.012*i)],.013,.002,'teeth',4,5) for i in range(4)])
    M.add('jaw',blob([tube([(0,.5,1.37),(0,.64,1.36),(0,.77,1.365)],[.07,.055,.035],'fur_l',9,flat=.6)],.02,2,.6),*[horn([(s*.034,.75-.05*i,1.38),(s*.036,.76-.05*i,1.41),(s*.034,.75-.05*i,1.435)],.011,.002,'teeth',4,5) for s in (-1,1) for i in range(3)])
    M.add('tail',blob([horn([(0,-.3,1.0),(0,-.5,.95),(0,-.66,.75),(0,-.78,.7)],.07,.09,'fur',10,8),horn([(0,-.78,.7),(0,-.86,.7),(0,-.96,.74)],.1,.005,'fur_l',8,8)],.03,2,.5))
    M.add('torso',*[torus(.2,.02,'iron',(0,.33,1.44),(60,0,0),seg=18,rseg=6)],*[ball(.022,'iron',(math.sin(a)*.22,.33+math.cos(a)*.11,1.44-math.cos(a)*.19),sub=1) for a in (-1.2,-.6,0,.6,1.2)])
    for s,k in ((-1,'l'),(1,'r')):
        J('arm_'+k,(s*.28,.14,1.38),'torso'); J('fore_'+k,(s*.38,.12,1.02),'arm_'+k); J('hand_'+k,(s*.38,.24,.62),'fore_'+k); J('thigh_'+k,(s*.15,-.18,.92),'hips'); J('shin_'+k,(s*.17,.02,.6),'thigh_'+k); J('foot_'+k,(s*.17,-.18,.28),'shin_'+k)
        M.add('arm_'+k,blob([tube(curve([(s*.26,.14,1.4),(s*.37,.1,1.22),(s*.38,.12,1.02)],8),lerp_list([.12,.095,.075],8),'fur',9)],.028,2,.5)); M.add('fore_'+k,blob([tube(curve([(s*.38,.12,1.02),(s*.4,.18,.84),(s*.38,.24,.62)],8),lerp_list([.075,.09,.06],8),'fur',9),*[horn([(s*.42,.12-.02*i,1.0-.1*i),(s*.47,.05,1.0-.1*i),(s*.5,-.02,1.03-.1*i)],.04,.004,'fur',5,5) for i in range(3)]],.026,2,.5),torus(.078,.02,'iron',(s*.385,.23,.68),(-20,0,0),seg=14,rseg=6))
        M.add('hand_'+k,ball(.075,'fur_l',(s*.38,.25,.57),scale=(.8,1.2,1),sub=2),*claws(s*.38,.27,.54,'bone',s,.19,4,.022,.045))
        M.add('thigh_'+k,blob([tube(curve([(s*.14,-.18,.95),(s*.18,-.04,.8),(s*.17,.02,.6)],8),lerp_list([.14,.12,.07],8),'fur',9)],.028,2,.5)); M.add('shin_'+k,blob([tube(curve([(s*.17,.02,.6),(s*.17,-.08,.44),(s*.17,-.18,.28)],8),lerp_list([.07,.06,.045],8),'fur',9)],.024,2,.5)); M.add('foot_'+k,blob([tube([(s*.17,-.18,.28),(s*.17,-.08,.08),(s*.17,.06,.05)],[.045,.055,.065],'fur',8)],.022,2,.5),*[horn([(s*.17+(i-1)*.04,.09,.05),(s*.17+(i-1)*.05,.16,.045),(s*.17+(i-1)*.05,.2,.0)],.022,.003,'bone',5,5) for i in range(3)])
    return M
def rudokop():
    M=Model('en_rudokop',seed=17,ao_dist=.5); rig(M,.85,1.62,.46,.22,.48,.14,1.16,.74,1.75)
    M.add('hips',ball(.24,'stone_g',(0,0,.86),scale=(1.15,.9,.75),sub=2,noise_amt=.05,noise_scale=5,sharp=25),torus(.27,.04,'leather',(0,0,.94),seg=20,rseg=6,scale=(1,.85,1.3)),box((.12,.05,.1),'gold',(0,.24,.94),bevel=.015))
    M.add('torso',ball(.36,'stone_g',(0,0,1.3),scale=(1.15,.85,1.0),sub=3,noise_amt=.07,noise_scale=4,sharp=25),ball(.2,'stone_g',(-.4,0,1.62),sub=2,noise_amt=.05,noise_scale=5,sharp=25),ball(.2,'stone_g',(.4,0,1.62),sub=2,noise_amt=.05,noise_scale=5,sharp=25))
    def cr(x,y,z,rx,ry,h,r,m='malach_l'): return lathe([(r*.7,0),(r,h*.18),(r*.8,h*.75),(0,h)],m,(x,y,z),(rx,ry,0),seg=6,sharp=10)
    M.add('torso',*[cr(x,y,z,rx,ry,h,r) for x,y,z,rx,ry,h,r in ((0,-.28,1.35,55,0,.42,.09),(.14,-.26,1.25,62,25,.3,.065),(-.13,-.26,1.45,48,-25,.34,.07),(.05,-.27,1.12,80,5,.24,.055))],*[cr(x,y,z,rx,ry,h,r,'malach') for x,y,z,rx,ry,h,r in ((.42,-.02,1.72,-5,24,.3,.07),(.5,.06,1.68,-14,48,.2,.05),(-.44,-.04,1.72,8,-26,.26,.065))])
    M.add('torso',prism([(-.035,.4),(.035,.4),(.035,-.4),(-.035,-.4)],.03,'leather',(0,.315,1.3),(0,34,0),.01))
    M.add('head',ball(.17,'stone_g',(0,.08,1.88),scale=(1,1,.95),sub=2,noise_amt=.03,noise_scale=7,sharp=25),lathe([(0,.18),(.1,.165),(.19,.07),(.21,.0),(.28,-.015),(.275,-.035),(.0,-.03)],'iron',(0,.07,1.95),seg=18),cyl(.055,.07,.07,'gold',(0,.27,2.02),(-90,0,0),seg=14),ball(.05,'g_yel',(0,.3,2.02),scale=(1,.6,1),sub=2),*[ball(.03,'g_mal',(s*.065,.235,1.87),scale=(1.3,.6,.7),sub=2) for s in (-1,1)],*[prism([(-.05,0),(.05,0),(.03,-.22),(0,-.3),(-.03,-.22)],.05,'stone',(x,.2-abs(x)*.4,1.8),(10,-x*60,0),.014) for x in (-.09,0,.09)])
    for s,k in ((-1,'l'),(1,'r')):
        x=s*.46; f=s*.52
        M.add('arm_'+k,tube([(x,0,1.62),(f,0,1.16)],[.13,.11],'stone_g',8,noise_amt=.4,sharp=25)); M.add('fore_'+k,ball(.12,'rope',(f,0,1.16),sub=2),tube([(f,0,1.14),(f,.0,.9),(f,0,.74)],[.13,.17,.14],'stone_g',8,noise_amt=.4,sharp=25),torus(.16,.03,'copper',(f,0,.84),seg=16,rseg=6)); M.add('hand_'+k,ball(.14,'stone',(f,.02,.64),sub=2,noise_amt=.03,noise_scale=8,sharp=25),*[box((.06,.07,.13),'stone',(f-s*.05,.1-.075*i,.55),(0,s*18,0),bevel=.02) for i in range(3)])
        l=s*.22; M.add('thigh_'+k,tube([(l,0,.85),(l,.02,.48)],[.15,.12],'stone_g',8,noise_amt=.35,sharp=25)); M.add('shin_'+k,tube([(l,.02,.48),(l,0,.14)],[.12,.15],'stone_g',8,noise_amt=.35,sharp=25)); M.add('foot_'+k,box((.26,.4,.16),'stone',(l,.06,.08),bevel=.04,noise_amt=.02),box((.27,.12,.12),'iron',(l,.22,.075),bevel=.03))
    M.joint('shield',(-.52,.1,.68),'hand_l'); M.joint('weapon',(.52,.08,.6),'hand_r')
    M.add('shield',prism([(-.38,.78),(.38,.78),(.42,.4),(.4,-.3),(.2,-.62),(-.2,-.62),(-.4,-.3),(-.42,.4)],.07,'plank',(-.3,.36,.95),bevel=.015),*[box((.84,.03,.07),'iron',(-.3,.41,z),bevel=.012) for z in (1.6,1.15,.65)],*[box((.02,.075,1.3),'plank_d',(-.3+x,.363,1.02),bevel=.003) for x in (-.2,0,.2)],lathe([(0,.1),(.08,.08),(.14,.0),(0,.0)],'copper',(-.3,.4,1.15),(-90,0,0),seg=16),*[ball(.024,'gold',(-.3+x,.43,z),sub=1) for x in (-.36,-.18,.18,.36) for z in (1.6,1.15,.65)])
    M.add('weapon',cyl(.032,.036,1.25,'wood_d',(.52,.1,.85),(0,0,0),seg=10),horn([(.52,.08,1.42),(.52,.32,1.4),(.52,.56,1.24)],.055,.01,'iron',8,6,flat=.7),horn([(.52,.12,1.42),(.52,-.12,1.4),(.52,-.32,1.28)],.055,.012,'iron',8,6,flat=.7),box((.1,.14,.12),'iron_d',(.52,.1,1.42),bevel=.02))
    return M
def zharnik():
    M=Model('en_zharnik',seed=19); J=M.joint; J('torso',(0,0,.62)); J('head',(0,0,.8),'torso')
    core=ball(.29,'lava',(0,0,.62),sub=3)
    plates=[]
    for i in range(22):
        z=1-2*(i+.5)/22; a=i*2.39996; r=math.sqrt(1-z*z); d=V((r*math.cos(a),r*math.sin(a),z))
        if d.y>.55 and abs(d.z)<.45: continue
        q=d.to_track_quat('Z','Y').to_euler(); plates.append(cyl(.115,.075,.085,'coal',tuple(V((0,0,.62))+d*.3),tuple(math.degrees(t) for t in q),seg=6,bevel=.012,noise_amt=.02,noise_scale=9,seed=i,sharp=25))
    M.add('torso',core,*plates)
    for s in (-1,1): M.add('torso',prism([(-.07,-.02),(.07,.03),(.05,.07),(-.06,.045)],.06,'coal',(s*.1,.3,.76),(0,-s*8 if s>0 else 8,0),.012),ball(.045,'g_white',(s*.095,.3,.69),scale=(1.1,.5,.8),sub=2),horn([(s*.17,.0,.86),(s*.26,.0,.98),(s*.23,.03,1.12)],.05,.006,'coal',7,6))
    M.add('torso',prism([(-.14,.02),(-.07,-.02),(0,.015),(.07,-.02),(.14,.02),(.08,-.06),(0,-.04),(-.08,-.06)],.05,'fire',(0,.31,.55),bevel=.006))
    M.add('head',lathe([(0,0),(.05,.01),(.05,.09),(.035,.1),(0,.1)],'iron',(0,0,.92),seg=10),horn([(0,0,1.0),(.02,.03,1.08),(-.01,.06,1.15)],.014,.012,'rope',6,5),ball(.03,'fire',(-.01,.06,1.17),sub=1))
    for s,k in ((-1,'l'),(1,'r')):
        J('thigh_'+k,(s*.14,0,.36),'torso'); J('foot_'+k,(s*.16,0,.1),'thigh_'+k); J('arm_'+k,(s*.32,.03,.66),'torso')
        M.add('thigh_'+k,horn([(s*.13,0,.38),(s*.18,.04,.24),(s*.16,0,.1)],.06,.05,'coal',7,6)); M.add('foot_'+k,box((.13,.22,.09),'coal',(s*.16,.05,.05),bevel=.03))
        M.add('arm_'+k,horn([(s*.3,.03,.68),(s*.44,.08,.6),(s*.45,.2,.55)],.055,.045,'coal',8,6),ball(.075,'coal',(s*.45,.23,.54),sub=2,noise_amt=.015),ball(.045,'lava',(s*.45,.275,.54),sub=2))
    return M
def mara():
    M=Model('en_mara',seed=21); J=M.joint; J('torso',(0,0,1.0)); J('head',(0,.03,1.52),'torso'); J('skirt',(0,0,1.0),'torso'); J('skirt2',(0,-.04,.62),'skirt')
    M.add('torso',blob([ball(.15,'cloth_v',(0,.0,1.1),scale=(1,.75,1.3)),ball(.17,'cloth_v',(0,.02,1.32),scale=(1.2,.8,.8))],.024,3,.5),lathe([(.09,1.47),(.17,1.41),(.27,1.28),(.25,1.27),(.15,1.36)],'ice',seg=18,noise_amt=.02,noise_scale=9,sharp=20))
    M.add('skirt',lathe([(.14,1.05),(.2,.9),(.25,.72),(.26,.6),(.24,.6),(.18,.85)],'cloth_v',seg=20,noise_amt=.04,noise_scale=5)); M.add('skirt2',lathe([(.25,.7),(.27,.52),(.25,.34),(.17,.2),(.1,.13),(.13,.25),(.2,.4)],'cloth_v',(0,-.03,0),seg=24,noise_amt=.05,noise_scale=5),*[horn([(math.cos(a)*.2,math.sin(a)*.2-.03,.4),(math.cos(a)*.24,math.sin(a)*.24-.08,.2),(math.cos(a)*.16,math.sin(a)*.16-.2,.02)],.05,.004,['cloth_v','ice'][i%2],8,5,flat=.4) for i,a in enumerate([k*.8 for k in range(8)])])
    M.add('head',blob([ball(.12,'snow',(0,.06,1.64),scale=(.88,.95,1.15))],.018,2,.6),*[ball(.032,'g_blue',(s*.045,.158,1.66),(0,s*-15,0),(.9,.5,1.35),sub=2) for s in (-1,1)],ball(.03,'char',(0,.155,1.565),scale=(.8,.5,1.7),sub=2))
    for i in range(13):
        a=PI+PI*(.0+1.*i/12); x=math.cos(a)*.115; y=.03+math.sin(a)*.09; M.add('head',horn([(x*.7,y+.05,1.77),(x*1.35,y-.02,1.62),(x*1.7,y-.12,1.35),(x*2.2,y-.3,1.12+.06*(i%3))],.036,.004,['cloth_k','cloth_v'][i%2],10,5,flat=.5))
    M.add('head',*[lathe([(.018,0),(.026,.04),(0,.2+.09*(2-abs(i-2)))],'ice',(math.sin((i-2)*.5)*.115,.05+math.cos((i-2)*.5)*.07,1.74),(-12,(i-2)*17,0),seg=5,sharp=10) for i in range(5)])
    for s,k in ((-1,'l'),(1,'r')):
        J('arm_'+k,(s*.2,.02,1.36),'torso'); J('fore_'+k,(s*.3,.06,1.12),'arm_'+k); J('hand_'+k,(s*.33,.24,.95),'fore_'+k)
        M.add('arm_'+k,tube(curve([(s*.18,.02,1.37),(s*.28,.02,1.25),(s*.3,.06,1.12)],8),lerp_list([.06,.055,.06],8),'cloth_v',9)); M.add('fore_'+k,lathe([(.045,0),(.05,.05),(.075,.16),(.12,.27),(.11,.27),(.06,.15)],'cloth_v',(s*.3,.05,1.13),(-125,0,-s*8),seg=14,noise_amt=.02,noise_scale=9),tube([(s*.3,.06,1.12),(s*.33,.24,.95)],[.024,.018],'ice',7)); M.add('hand_'+k,ball(.03,'ice',(s*.33,.25,.94),sub=1),*[horn([(s*.33+(i-1.5)*.02,.26,.94),(s*.33+(i-1.5)*.04,.35,.93),(s*.33+(i-1.5)*.045,.43,.87)],.014,.002,'ice',6,5,sharp=20) for i in range(4)])
    return M
def all_models():
    return dict(en_upyr=upyr,en_strelec=strelec,en_anchutka=anchutka,en_penek=penek,en_zlyden=zlyden,en_kikimora=kikimora,en_volkolak=volkolak,en_rudokop=rudokop,en_zharnik=zharnik,en_mara=mara)
