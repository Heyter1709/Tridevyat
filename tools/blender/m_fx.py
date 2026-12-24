# Духи и помощники, которых зовут герои (перед смотрит на +Y)
from lib import *
import palette
from m_items import it,D as IC,F,arc,star,flame,cord,C,S
def parts(G): return [p for q in G.j.values() for p in q['parts']]
def quad(n,k,m,seed,**o):
    M=Model(n,seed=seed,ao_dist=.3,edge=.5); L=o['L']; H=o['H']; W=o['W']; B=o['B']
    M.joint('torso',(0,0,H)); M.joint('head',(0,L*.52,H+o['nz']),'torso'); M.joint('jaw',(0,L*.52+o['hx']*.5,H+o['nz']+o['hz']-.03),'head'); M.joint('tail',(0,-L*.5,H+.06),'torso')
    M.add('torso',blob([ball(B,m,(0,L*.28,H+.02),scale=(W,1.1,1.08)),ball(B*.96,m,(0,-L*.02,H),scale=(W*.95,1.2,.95)),ball(B*.98,m,(0,-L*.32,H),scale=(W,1.05,1.02)),*o.get('tor',[])],.045,3,.6))
    for k2,s in (('l',-1),('r',1)):
        for e,y in (('f',L*.33),('b',-L*.36)):
            x=s*B*W*.62; r=o['lr']; M.joint(f'leg_{e}{k2}',(x,y,H-B*.35),'torso'); M.joint(f'shin_{e}{k2}',(x,y+(.02 if e=='f' else -.05),H*.46),f'leg_{e}{k2}')
            M.add(f'leg_{e}{k2}',blob([ball(r*1.5,m,(x,y,H-B*.45),scale=(.8,1.1,1.3)),tube([(x,y,H-B*.4),(x,y+(.02 if e=='f' else -.05),H*.44)],[r*1.25,r*.95],m,9)],.034,2,.6)); M.add(f'shin_{e}{k2}',tube([(x,y+(.02 if e=='f' else -.05),H*.46),(x,y+(.0 if e=='f' else -.03),.08)],[r*.95,r*.75],m,9),*o['foot'](x,y+(.02 if e=='f' else 0),s))
    M.add('head',*o['head'](L*.52,H+o['nz'])); M.add('jaw',*o['jaw'](L*.52+o['hx'],H+o['nz']+o['hz'])); M.add('tail',*o['tail'](-L*.5,H+.06)); return M
def bear():
    m='fur_l'
    return quad('fx_bear',0,m,51,L=1.5,H=.92,W=1.0,B=.42,nz=.2,hx=.3,hz=.0,lr=.115,tor=[ball(.34,m,(0,.38,1.2),scale=(1,1,.8))],
        foot=lambda x,y,s:[ball(.13,m,(x,y+.05,.08),scale=(1,1.35,.65)),*[horn([(x+i*.05,y+.18,.08),(x+i*.052,y+.25,.07),(x+i*.052,y+.29,.02)],.02,.003,'bone',6,5) for i in (-1,0,1)]],
        head=lambda y,z:[blob([ball(.27,m,(0,y+.1,z+.06),scale=(1.05,1,.95)),ball(.15,m,(0,y+.34,z+.0),scale=(1,1.3,.8)),*[ball(.085,m,(s*.2,y+.04,z+.27),scale=(1,.6,1)) for s in (-1,1)]],.022,3,.6),ball(.055,'char',(0,y+.52,z+.05),scale=(1.2,.8,.8),sub=2),*[ball(.034,'g_yel',(s*.12,y+.3,z+.14),sub=2) for s in (-1,1)],*[horn([(s*.07,y+.44,z-.07),(s*.075,y+.46,z-.13),(s*.065,y+.45,z-.18)],.02,.003,'teeth',6,5) for s in (-1,1)]],
        jaw=lambda y,z:[ball(.11,m,(0,y+.03,z-.13),scale=(.95,1.5,.45)),*[horn([(s*.055,y+.13,z-.11),(s*.056,y+.14,z-.06),(s*.05,y+.13,z-.03)],.015,.002,'teeth',5,5) for s in (-1,1)]],
        tail=lambda y,z:[ball(.1,m,(0,y-.04,z+.05))])
def horse():
    m='linen'
    def head(y,z): return [blob([tube(curve([(0,y-.12,z-.3),(0,y+.08,z+.05),(0,y+.18,z+.35)],8),lerp_list([.26,.2,.14],8),m,12),ball(.15,m,(0,y+.24,z+.38),scale=(.85,1.15,1)),ball(.1,m,(0,y+.44,z+.26),scale=(.9,1.35,.9))],.022,3,.6),*[horn([(s*.07,y+.16,z+.48),(s*.09,y+.17,z+.58),(s*.08,y+.2,z+.66)],.04,.006,m,6,6) for s in (-1,1)],*[ball(.03,'g_yel',(s*.115,y+.32,z+.42),sub=2) for s in (-1,1)],
        *[horn([(0,y+.1-.07*i,z+.52-.12*i),(.03*(-1)**i,y-.08-.09*i,z+.62-.1*i),(.05*(-1)**i,y-.34-.09*i,z+.52-.1*i)],.075,.008,'fire' if i%2 else 'ember',9,7,flat=.45) for i in range(7)],horn([(0,y+.2,z+.52),(.02,y+.34,z+.54),(0,y+.42,z+.44)],.05,.006,'ember',7,6)]
    return quad('fx_horse',0,m,52,L=1.5,H=1.12,W=.86,B=.34,nz=.16,hx=.4,hz=.25,lr=.08,foot=lambda x,y,s:[lathe([(0,0),(.085,0),(.07,.09),(.05,.12),(0,.12)],'gold',(x,y,.0),seg=12),*[horn([(x,y-.04,.14),(x+s*.03,y-.12,.2),(x+s*.03,y-.2,.32)],.04,.004,'fire',7,6)]],head=head,
        jaw=lambda y,z:[ball(.06,m,(0,y+.02,z-.06),scale=(.9,1.5,.5))],tail=lambda y,z:[horn([(x,y+.03,z+.05),(x*2,y-.25,z+.14),(x*3,y-.55,z-.1),(x*3.4,y-.75,z-.42)],.08,.01,c,12,7,flat=.6) for x,c in ((-.05,'ember'),(0,'fire'),(.05,'g_yel'))])
def goose():
    M=Model('fx_goose',seed=53,ao_dist=.25,edge=.4); m='snow'; M.joint('torso',(0,0,0)); M.joint('head',(0,.34,.06),'torso')
    M.add('torso',blob([ball(.2,m,(0,0,0),scale=(.9,1.6,.85)),ball(.12,m,(0,-.3,.05),scale=(.9,1.4,.6)),ball(.12,m,(0,.26,.04))],.018,3,.6),*[prism([(-.03,0),(.03,0),(.045,-.16),(0,-.2),(-.045,-.16)],.012,m,(x,-.4,.07),(80,0,a),.003,1) for x,a in ((-.06,-14),(0,0),(.06,14))])
    M.add('head',tube(curve([(0,.28,.04),(0,.52,.1),(0,.72,.06),(0,.84,.05)],12),lerp_list([.085,.055,.05,.06],12),m,9),ball(.075,m,(0,.88,.05),scale=(.9,1.2,.95)),horn([(0,.95,.05),(0,1.04,.035),(0,1.12,.02)],.04,.012,'ember',6,7,flat=.6),*[ball(.016,'ink',(s*.055,.92,.08),sub=2) for s in (-1,1)])
    for k,s in (('l',-1),('r',1)):
        M.joint('wing_'+k,(s*.14,.05,.08),'torso'); M.joint('wing2_'+k,(s*.58,.08,.1),'wing_'+k)
        M.add('wing_'+k,blob([tube([(s*.12,.08,.08),(s*.6,.12,.1)],[.075,.055],m,8)],.015,2,.6),*[prism([(-.05,0),(.05,0),(.055,-.32),(0,-.4),(-.055,-.32)],.014,m if i%2 else 'linen',(s*(.17+.085*i),.05,.07),(88,0,0),.003,1) for i in range(5)])
        M.add('wing2_'+k,blob([tube(curve([(s*.58,.12,.1),(s*.85,.1,.1),(s*1.08,-.02,.09)],7),lerp_list([.055,.04,.015],7),m,8)],.014,2,.6),*[prism([(-.045,0),(.045,0),(.045,-.32+.02*i),(0,-.42+.02*i),(-.045,-.32+.02*i)],.012,'cloth_k' if i>3 else m,(s*(.63+.075*i),.08-.016*i,.085),(88,0,s*(6*i)),.003,1) for i in range(7)])
    return M
def cannon():
    M=Model('fx_cannon',seed=54,ao_dist=.3,edge=.6); M.joint('base',(0,0,0)); M.joint('turn',(0,0,.5)); M.joint('barrel',(0,0,.72),'turn'); M.joint('muzzle',(0,1.0,.72),'barrel')
    M.add('base',cyl(.34,.4,.1,'plank',(0,0,.44),seg=22),torus(.36,.03,'iron',(0,0,.49),seg=26,rseg=6),*[p for i in range(4) for a in [PI/4+i*PI/2] for p in (tube([(math.cos(a)*.22,math.sin(a)*.22,.42),(math.cos(a)*.56,math.sin(a)*.56,.06)],[.055,.04],'wood_d',8),ball(.06,'iron',(math.cos(a)*.57,math.sin(a)*.57,.05),scale=(1,1,.7),sub=2),torus(.055,.014,'gold',(math.cos(a)*.38,math.sin(a)*.38,.25),(45*math.sin(a),-45*math.cos(a),0),seg=12,rseg=5))])
    M.add('turn',cyl(.27,.3,.08,'iron_d',(0,0,.54),seg=22),*[prism([(-.17,-.14),(.17,-.14),(.09,.24),(-.09,.24)],.07,'wood_r',(s*.21,0,.72),(0,0,90),.014) for s in (-1,1)],*[cyl(.05,.05,.03,'gold',(s*.255,0,.76),(0,90,0),seg=14) for s in (-1,1)],box((.2,.16,.2),'plank',(0,-.27,.66),bevel=.02),*[ball(.055,'coal',(x,-.27+y,.79),sub=2) for x,y in ((-.05,0),(.05,.02),(0,-.05))])
    M.add('barrel',lathe([(0,-.32),(.05,-.33),(.06,-.29),(.05,-.25),(.13,-.22),(.17,-.12),(.16,.05),(.135,.2),(.15,.22),(.15,.27),(.125,.29),(.115,.62),(.15,.68),(.175,.8),(.165,.84),(.1,.84),(.085,.6),(0,.6)],'copper',(0,0,.76),F,seg=26),*[torus(r,.014,'gold',(0,y,.76),F,seg=22,rseg=6) for y,r in ((-.1,.17),(.12,.155),(.5,.125))],tube(curve([(0,-.12,.92),(0,-.14,1.0),(.05,-.2,1.05)],7),.014,'rope',6),ball(.022,'g_yel',(.055,-.205,1.055),sub=1),prism([(-.07,0),(.07,0),(.05,.05),(-.05,.05)],.02,'gold',(0,.6,.89),(0,0,0),.004))
    return M
def feast():
    M=Model('fx_feast',seed=55,ao_dist=.25,edge=.5)
    M.add('root',prism([(-1.1,-.75),(1.1,-.75),(1.1,.75),(-1.1,.75)],.05,'linen',(0,0,.06),(-90,0,0),.02),*[prism([(-1.1,-.05),(1.1,-.05),(1.1,.05),(-1.1,.05)],.06,'cloth_r',(0,y,.065),(-90,0,0),.01) for y in (-.64,.64)],*[prism([(-.05,-.75),(.05,-.75),(.05,.75),(-.05,.75)],.06,'cloth_r',(x,0,.065),(-90,0,0),.01) for x in (-.98,.98)],
        lathe([(0,0),(.12,0),(.1,.05),(.17,.12),(.2,.25),(.17,.38),(.1,.43),(.09,.47),(0,.5)],'copper',(0,.12,.1),seg=24),ball(.03,'gold',(0,.12,.62),sub=2),*[tube(curve([(s*.17,.12,.38),(s*.27,.12,.42),(s*.24,.12,.28)],7),.018,'gold',6) for s in (-1,1)],tube(curve([(0,.3,.26),(0,.42,.27),(0,.44,.2)],6),.02,'gold',7),
        lathe([(0,0),(.3,0),(.32,.05),(.28,.13),(.15,.17),(0,.18)],'hay',(-.62,.05,.09),seg=24),*[tube(arc(-.62,.27,.22,20,160,8,.05),.02,'wood_l',6)],lathe([(0,0),(.16,0),(.24,.1),(.22,.1),(.14,.03),(0,.03)],'wood_r',(.6,.18,.09),seg=20),*[ball(.075,'cloth_r' if i%2 else 'leaf',(.6+.09*math.cos(i*1.25),.18+.09*math.sin(i*1.25),.2),sub=2) for i in range(5)],lathe([(0,0),(.09,0),(.1,.12),(.06,.2),(.055,.28),(.07,.3),(0,.3)],'verdig',(.42,-.3,.09),seg=16),blob([ball(.17,'wood_l',(-.3,-.35,.18),scale=(1.5,1,.8)),*[ball(.07,'wood_l',(-.55,-.35+s*.05,.17),scale=(1.6,1,1)) for s in (-1,1)]],.02,2,.6),lathe([(0,0),(.28,.0),(.3,.03),(0,.02)],'gold',(-.32,-.35,.08),seg=24))
    return M
# ---- значки
@it('sp_sivka')
def _(): return [horn([(-.3,0,-.45),(-.2,0,-.05),(.0,0,.25),(.1,0,.3)],.24,.13,'linen',10,12),ball(.15,'linen',(.1,0,.28),scale=(1.1,.8,1)),ball(.1,'linen',(.32,0,.12),(0,40,0),(1.5,.8,.85)),*[horn([(.02,y,.4),(.02,y*1.2,.52),(.05,y,.58)],.045,.005,'linen',6,6) for y in (-.06,.06)],ball(.032,'g_yel',(.17,.12,.3),sub=2),*[horn([(-.02-.07*i,0,.4-.12*i),(-.2-.08*i,.02*(-1)**i,.5-.08*i),(-.42-.02*i,0,.42-.14*i)],.085,.01,['ember','fire','g_yel'][i%3],9,7,flat=.5) for i in range(6)]]
@it('sp_geese')
def _():
    # голова на лебединой шее и крыло: узнаётся с первого взгляда
    m='snow'; W=[]
    for i in range(6): a=20+i*21; W.append(prism([(-.05,0),(.05,0),(.06,.3),(0,.42-.02*i),(-.06,.3)],.03,m if i%2 else 'linen',(.0,.05,-.18),(90,0,0),.006,1).moved(xf((.05,0,0),(0,-a+8,0))))
    return [blob([ball(.2,m,(.02,0,-.24),scale=(1.45,.8,.85)),ball(.1,m,(.28,0,-.2)),ball(.13,m,(-.17,0,-.17))],.02,3,.6),tube(curve([(-.2,0,-.16),(-.34,0,.06),(-.2,0,.24),(-.24,0,.42)],14),lerp_list([.1,.06,.055,.075],14),m,10),ball(.095,m,(-.27,0,.44),scale=(1.2,.9,.95)),horn([(-.35,0,.43),(-.46,0,.4),(-.55,0,.36)],.055,.012,'ember',8,8,flat=.7),*[ball(.02,'ink',(-.31,s*.078,.47),sub=2) for s in (-1,1)],*W]
@it('sp_dvoinik')
def _():
    def man(x,y,m,m2,k=1.): return [ball(.13*k,m,(x,y,.26),sub=3),lathe([(0,-.42),(.2*k,-.42),(.17*k,-.1),(.13*k,.08),(.05,.13),(0,.13)],m,(x,y,0),seg=18),*[ball(.02,m2,(x+s*.05,y+.12*k,.28),sub=2) for s in (-1,1)]]
    return man(-.17,-.12,'g_cyan','white')+man(.15,.1,'wood_l','g_yel')+[torus(.46,.018,'g_cyan',(0,-.1,-.05),F,seg=36)]
@it('sp_skatert')
def _(): T=xf((0,0,-.2),(-40,0,14),(.42,.42,.42)); return [p.moved(T) for p in parts(feast())]
@it('sp_sapogi')
def _():
    b=[lathe([(.13,.0),(.15,.05),(.14,.35),(.17,.46),(.15,.46),(.12,.3),(0,.3)],'cloth_r',(-.06,0,-.05),seg=20),blob([ball(.14,'cloth_r',(-.05,0,-.1),scale=(1,1,1)),ball(.12,'cloth_r',(.14,0,-.2),scale=(1.4,1,.7))],.018,3,.6),horn([(.24,0,-.2),(.36,0,-.16),(.4,0,-.02)],.07,.01,'cloth_r',7,8),box((.44,.2,.05),'leather',(.08,0,-.3),bevel=.015),torus(.155,.022,'gold',(-.06,0,.38),seg=22,rseg=6),*[prism([(0,0),(-.1,.14),(-.34,.24),(-.22,.12),(-.38,.12),(-.22,.04),(-.32,.0),(-.12,-.05)],.03,'white',(-.14,y,.12),(0,0,0),.006,1) for y in (-.14,.14)]]
    return b+[tube([(-.5,.0,z),(-.28,.0,z)],[.004,.018],'g_cyan',5) for z in (-.28,-.16,-.04)]
@it('ab_bogatyr')
def _():
    o=[(0,.46),(.24,.4),(.36,.22),(.33,-.05),(.2,-.34),(0,-.5),(-.2,-.34),(-.33,-.05),(-.36,.22),(-.24,.4)]; return [prism(o,.08,'cloth_r',(0,0,0),bevel=.02),tube([(x,.03,z) for x,z in o],.035,'steel',8,closed=True),prism(star(8,.24,.12),.05,'g_yel',(0,.06,.03),bevel=.006),lathe([(0,.06),(.06,.05),(.08,0)],'gold',(0,.07,.03),(-90,0,0),seg=16)]
@it('ab_pushkar')
def _(): T=xf((0,0,-.4),(0,0,-62),(.62,.62,.62)); return [p.moved(T) for p in parts(cannon())]
@it('ab_guslar')
def _(): return [prism([(-.38,-.22),(.3,-.3),(.42,-.05),(.3,.18),(-.05,.34),(-.38,.24)],.1,'wood_l',(0,0,-.05),(0,-14,0),.02),prism([(-.3,-.15),(.24,-.22),(.33,-.04),(.24,.12),(-.04,.25),(-.3,.17)],.03,'wood_r',(0,.055,-.05),(0,-14,0),.006),*[tube([(-.27+.035*i,.085,.12-.02*i),(.17+.015*i,.085,.05-.065*i)],.008,'g_yel',5) for i in range(5)],*[p for x,z,q in ((.3,.36,1.),(-.32,.4,.8)) for p in (ball(.055*q,'g_yel',(x,.1,z-.1*q),scale=(1.2,.6,.9),sub=2),tube([(x+.055*q,.1,z-.1*q),(x+.055*q,.1,z+.12*q),(x+.13*q,.1,z+.06*q)],.014,'g_yel',6))]]
@it('ab_moroz')
def _(): return [lathe([(.05,0),(.09,.08),(.07,.28),(0,.5+.12*(i%2))],'ice',(.0+.2*C(a),.12*S(a),-.32),(-S(a)*20,C(a)*32,0),seg=6,sharp=10) for i,a in enumerate([k*PI/4 for k in range(8)])]+[lathe([(.08,0),(.13,.1),(.1,.45),(0,.8)],'g_ice',(0,0,-.34),seg=6,sharp=10),cyl(.4,.36,.08,'snow',(0,0,-.36),seg=22,noise_amt=.03)]
@it('ab_volhv')
def _(): return [blob([ball(.28,'fur',(0,0,-.02),scale=(1.05,.9,.95)),ball(.15,'fur',(0,.2,-.12),scale=(1,1.2,.8)),*[ball(.09,'fur',(s*.22,-.02,.24),scale=(1,.6,1)) for s in (-1,1)]],.022,3,.6),ball(.06,'char',(0,.37,-.07),scale=(1.2,.8,.8),sub=2),*[ball(.04,'g_green',(s*.12,.23,.06),sub=2) for s in (-1,1)],*[horn([(s*.06,.31,-.19),(s*.066,.33,-.26),(s*.06,.32,-.32)],.022,.003,'teeth',6,5) for s in (-1,1)],torus(.44,.02,'g_green',(0,-.12,0),F,seg=36)]
def arrow():
    M=Model('fx_arrow',seed=56,ao_dist=.1,edge=.3); M.add('root',cyl(.012,.012,.8,'wood_l',(0,0,0),F,seg=7,bevel=.001),lathe([(0,0),(.034,.01),(.02,.04),(0,.14)],'g_yel',(0,.4,0),F,seg=6,sharp=10),*[prism([(0,0),(.05,-.03),(.05,-.17),(0,-.13)],.006,'cloth_r',(0,-.26,0),(-90,a,0),.001) for a in (0,120,240)]); return M
def spear():
    M=Model('fx_spear',seed=57,ao_dist=.1,edge=.3); M.add('root',cyl(.02,.02,1.5,'wood_l',(0,-.1,0),F,seg=9,bevel=.002),prism([(-.045,0),(-.07,.08),(0,.38),(.07,.08),(.045,0)],.02,'steel',(0,.62,0),(-90,0,0),.006),box((.01,.24,.024),'g_yel',(0,.76,0),bevel=.003),torus(.028,.011,'gold',(0,.61,0),F,seg=12,rseg=5),*[prism([(-.03,0),(.03,0),(.045,-.26),(0,-.16),(-.045,-.3)],.006,'cloth_r',(0,.55,0),(20*k-10,k*180,0),.001) for k in (0,1)]); return M
def turnip_fx():
    from m_weapons import turnip
    M=Model('fx_turnip',seed=58,ao_dist=.1,edge=.3); M.add('root',*turnip((0,0,0),.2,'cloth_v')); return M
def all_models(): return {'fx_arrow':arrow,'fx_spear':spear,'fx_turnip':turnip_fx,'fx_bear':bear,'fx_horse':horse,'fx_goose':goose,'fx_cannon':cannon,'fx_feast':feast}
