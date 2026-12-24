# Озвучка героев. Текст берётся из scripts/core/lines.gd, речь собирает голос Windows, а голос чура получается здесь.
# python tools/gen_voice.py [герой ...]
import json, os, re, subprocess, sys, tempfile, wave
import numpy as np
from scipy.signal import resample, butter, sosfilt
ROOT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); OUT=os.path.join(ROOT,'assets','voice'); SR=24000
PS=os.environ.get('TTS_PS','D:/clode/_tools/tts.ps1')
# голос, высота (во сколько раз выше), темп речи, интонация, хрип, вторая октава, эхо, холод
V={'smith':('Pavel',.88,1.0,-4,.35,.0,.05,0),'witch':('Irina',.95,.96,2,.0,.0,.14,0),'ranger':('Irina',1.06,1.14,6,.0,.0,.04,0),'jester':('Pavel',1.2,1.02,22,.1,.0,.05,0),'bogatyr':('Pavel',.78,1.1,-6,.45,.14,.1,0),
   'pushkar':('Pavel',1.0,1.16,10,.9,.0,.05,0),'guslar':('Pavel',.93,.92,4,.0,.0,.26,0),'moroz':('Pavel',.82,1.0,-8,.12,.1,.22,.5),'volhv':('Pavel',.84,.98,-10,.65,.3,.16,0)}
def rd(s,name): m=re.search(r'const '+name+r' := (\{.*?\n\})',s,re.S); return json.loads(m.group(1))
def flt(x,lo,hi):
    if lo: x=sosfilt(butter(2,lo,'hp',fs=SR,output='sos'),x)
    if hi: x=sosfilt(butter(2,hi,'lp',fs=SR,output='sos'),x)
    return x
def load(p):
    w=wave.open(p); sr=w.getframerate(); x=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)/32768
    if w.getnchannels()==2: x=x.reshape(-1,2).mean(1)
    k=np.where(np.abs(x)>.012)[0]; x=x[max(k[0]-200,0):k[-1]+900] if len(k) else x
    return x if sr==SR else resample(x,int(len(x)*SR/sr))
def comb(x,d,g): n=int(d*SR); y=np.copy(x); y[n:]+=g*x[:-n]; return y
def voice(x,c,seed):
    _,p,_,_,rasp,sub,echo,cold=V[c]; x=resample(x,int(len(x)/p)); x=np.pad(x,(120,int(SR*(.12+echo*2.2)))); t=np.arange(len(x))/SR
    e=np.sqrt(np.maximum(flt(x*x,0,18),0)); r=np.random.default_rng(seed)
    if sub: # рык на октаву ниже: огибающая голоса режется вдвое реже
        z=flt(np.sign(np.sin(2*np.pi*46*t+2*np.sin(2*np.pi*3*t)))*e,40,260); x=x+sub*2.2*z+sub*x*np.sin(2*np.pi*34*t)
    if rasp: x=(1-rasp*.35)*x+rasp*.35*np.tanh(x*7)*.4+rasp*.10*flt(r.normal(size=len(x))*e,900,5200)
    x=comb(comb(x,.0031,.22),.0047,-.14)          # деревянная грудь чура
    x=x+.12*flt(x,180,420)-.08*flt(x,5200,9000)
    if c=='jester': x=x+.16*np.interp(t+.004*np.sin(2*np.pi*6.5*t),t,x)
    if c=='guslar': x=x*(1+.12*np.sin(2*np.pi*5.2*t))
    if cold: x=x+cold*.18*flt(r.normal(size=len(x))*e,5200,11000)+cold*.2*flt(np.sin(2*np.pi*1870*t)*x,1500,8000)
    if echo:
        n=int(SR*.34); ir=r.normal(size=n)*np.exp(-np.arange(n)/SR*13); w=np.convolve(x,flt(ir,250,4600))[:len(x)]; x=x+echo*w/max(np.abs(w).max(),1e-6)*np.abs(x).max()
    x=flt(x,70,0); a=np.sqrt(np.maximum(flt(x*x,0,9),1e-9)); x=x/np.maximum(a/a.max(),.16)**.45   # ровная громкость
    f=int(SR*.02); x[:f]*=np.linspace(0,1,f); x[-f*3:]*=np.linspace(1,0,f*3); return np.tanh(x/np.abs(x).max()*1.35)*.86
def main():
    s=open(os.path.join(ROOT,'scripts','core','lines.gd'),encoding='utf8').read(); H=rd(s,'HERO'); S=rd(s,'SPELL'); os.makedirs(OUT,exist_ok=True); only=sys.argv[1:]; tmp=tempfile.mkdtemp(); jobs=[]
    for c in H:
        if only and c not in only: continue
        for k,ls in list(H[c].items())+[('sp_'+k,v) for k,v in S.items()]:
            for i,l in enumerate(ls):
                v=V[c]; loud=1.12 if k in ('abil','boss') or k[:3]=='sp_' else 1.; ss=f'<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="ru-RU"><prosody rate="{v[2]*loud*1.05:.2f}" pitch="{v[3]+(6 if loud>1 else 0):+d}%" volume="100">{l}</prosody></speak>'
                jobs.append(dict(out=os.path.join(tmp,f'{c}_{k}_{i}.wav').replace('\\','/'),voice=v[0],ssml=ss,c=c))
    parts=[jobs[i::4] for i in range(4)]; ps=[]
    for i,p in enumerate(parts):
        f=os.path.join(tmp,f'j{i}.json'); json.dump(p,open(f,'w',encoding='utf8'),ensure_ascii=False); ps.append(subprocess.Popen(['powershell','-NoProfile','-ExecutionPolicy','Bypass','-File',PS,'-Jobs',f],stdout=subprocess.PIPE,stderr=subprocess.STDOUT))
    for p in ps: o=p.communicate()[0].decode('cp866','replace').strip(); print(o[-300:])
    n=0; tot=0
    for i,j in enumerate(jobs):
        if not os.path.exists(j['out']): print('нет',j['out']); continue
        y=voice(load(j['out']),j['c'],i); n+=1; tot+=len(y)/SR; w=wave.open(os.path.join(OUT,os.path.basename(j['out'])),'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y*32767).astype(np.int16).tobytes()); w.close()
    print('реплик',n,'из',len(jobs),'секунд',round(tot))
main()
