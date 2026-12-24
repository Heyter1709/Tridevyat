# Процедурные текстуры «Тридевять»: детали материалов, грунты, частицы.
import numpy as np, os
from PIL import Image
OUT=os.path.normpath(os.path.join(os.path.dirname(__file__),'..','assets','textures')); os.makedirs(OUT,exist_ok=True)
N=1024; R=np.random.default_rng(7)
def norm(a): a=a-a.min(); return a/a.max()
def fnoise(n=N,beta=2.,lo=2,hi=400,sx=1.,sy=1.,seed=0):
    r=np.random.default_rng(seed); f=np.fft.rfft2(r.standard_normal((n,n)))
    ky=np.fft.fftfreq(n)*n; kx=np.fft.rfftfreq(n)*n; k=np.sqrt((kx[None]*sx)**2+(ky[:,None]*sy)**2); k[0,0]=1
    f*=np.where((k>=lo)&(k<=hi),k**(-beta/2-.5),0); return norm(np.fft.irfft2(f,s=(n,n)))
def eq(a): # выровнять гистограмму
    s=np.argsort(a,axis=None); o=np.empty(a.size); o[s]=np.linspace(0,1,a.size); return o.reshape(a.shape)
Y,X=np.mgrid[0:N,0:N]/N
def samp(a,x,y):
    n=a.shape[0]; xi=(x*n)%n; yi=(y*n)%n; x0=xi.astype(int); y0=yi.astype(int); fx=xi-x0; fy=yi-y0; x1=(x0+1)%n; y1=(y0+1)%n; x0%=n; y0%=n
    return (a[y0,x0]*(1-fx)+a[y0,x1]*fx)*(1-fy)+(a[y1,x0]*(1-fx)+a[y1,x1]*fx)*fy
def voronoi(cells,seed,jit=.9,warp=None):
    r=np.random.default_rng(seed); p=r.random((cells,cells,2))*jit+(1-jit)/2; h=r.random((cells,cells))
    x,y=X*cells,Y*cells
    if warp is not None: x=x+warp[0]; y=y+warp[1]
    ix=np.floor(x).astype(int); iy=np.floor(y).astype(int); d1=np.full((N,N),9.); d2=np.full((N,N),9.); idv=np.zeros((N,N))
    for dy in (-1,0,1):
        for dx in (-1,0,1):
            cx=(ix+dx); cy=(iy+dy); q=p[cy%cells,cx%cells]; d=np.hypot(cx+q[...,0]-x,cy+q[...,1]-y); m=d<d1
            d2=np.where(m,d1,np.minimum(d2,d)); idv=np.where(m,h[cy%cells,cx%cells],idv); d1=np.where(m,d,d1)
    return d1,d2,idv
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def save(name,*ch):
    ch=[np.clip(c*255+.5,0,255).astype(np.uint8) for c in ch]
    Image.fromarray(ch[0] if len(ch)==1 else np.dstack(ch)).save(os.path.join(OUT,name)); print(name)
# --- детали материалов: R дерево, G камень, B ткань, A кора
w=fnoise(beta=2.6,lo=1,hi=12,seed=1); w2=fnoise(beta=1.6,lo=2,hi=300,sx=1,sy=9,seed=2)
g=.5+.5*np.sin(2*np.pi*(X*18+w*3.2)); wood=norm(.55*g**1.6+.5*w2+.12*fnoise(beta=1,lo=20,hi=400,sx=1,sy=14,seed=3))
st=fnoise(beta=2.,lo=3,hi=200,seed=4); d1,d2,i=voronoi(9,5,warp=(fnoise(seed=6)*1.2,fnoise(seed=7)*1.2)); stone=norm(.6*st+.5*ss(0,.16,d2-d1)+.25*i)
th=(.5+.5*np.sin(2*np.pi*X*90))*(.5+.5*np.sin(2*np.pi*Y*90)); cloth=norm(.5*th+.9*fnoise(beta=2.2,lo=2,hi=60,seed=8))
d1,d2,i=voronoi(16,9,warp=(fnoise(beta=2.4,seed=10)*3,fnoise(beta=2.4,seed=11)*3)); ridg=1-np.abs(fnoise(beta=2.,lo=3,hi=120,sx=1,sy=4,seed=12)*2-1); bark=norm(.6*ridg+.4*ss(0,.25,d2-d1)+.3*w2)
save('detail.png',wood,stone,cloth,bark)
# --- грунты A: R камешки, G дёрн, B трещины, A скала; B: R снег, G брусчатка, B доски, A крупный шум
wx,wy=fnoise(beta=2.4,seed=20)*1.4,fnoise(beta=2.4,seed=21)*1.4
d1,d2,i=voronoi(14,22,warp=(wx,wy)); peb=ss(.02,.35,d2-d1)*(.35+.65*i)*(i>.45); fine=fnoise(beta=1.4,lo=8,hi=300,seed=23)
peb=norm(peb*1.1+.45*fine+.3*fnoise(seed=24))
br=np.zeros((N,N)); 
for k in range(4):
    a=[.3,-.5,1.1,-1.2][k]; s=fnoise(beta=1.3,lo=6,hi=260,sx=1+3*abs(np.cos(a)),sy=1+3*abs(np.sin(a)),seed=30+k); br=np.maximum(br,eq(s)**3)
turf=norm(br*.8+.5*fnoise(beta=1.8,seed=35))
d1,d2,i=voronoi(7,36,warp=(wx*1.3,wy*1.3)); crack=norm(ss(.0,.14,d2-d1)*(.75+.25*i)+.25*fine)
rk=fnoise(beta=2.3,lo=2,hi=300,sx=1,sy=2.4,seed=37); rock=norm(.8*(1-np.abs(rk*2-1))+.35*stone+.2*fine)
save('ground_a.png',peb,turf,crack,rock)
sn=fnoise(beta=3,lo=1,hi=24,sx=1,sy=2.5,seed=40); snow=norm(sn+.12*(.5+.5*np.sin(2*np.pi*(Y*22+sn*5)))+.08*fine)
d1,d2,i=voronoi(12,41,jit=.55); cob=norm(ss(.03,.3,d2-d1)*(.7+.3*i)+.16*fine)
pl=np.abs(((X*6)%1)-.5)*2; planks=norm((1-ss(.9,1.,pl))*(.7+.3*samp(eq(fnoise(seed=43)),np.floor(X*6)/6+.05,X*0+.5))+.35*samp(wood,X*2,Y))
save('ground_b.png',snow,cob,planks,eq(fnoise(beta=2.8,lo=1,hi=40,seed=44)))
# --- шумы эффектов: R fbm, G вороной, B полосы, A туман
d1,d2,i=voronoi(8,50); save('fx_noise.png',eq(fnoise(beta=2.1,lo=2,hi=200,seed=51)),1-np.clip(d1,0,1),eq(fnoise(beta=1.7,lo=2,hi=160,sx=1,sy=7,seed=52)),eq(fnoise(beta=2.8,lo=1,hi=30,seed=53)))
# --- частицы (белый + альфа)
def part(name,a,n=256):
    a=np.clip(a,0,1); im=np.dstack([np.full_like(a,255,dtype=np.uint8)]*3+[(a*255).astype(np.uint8)]); Image.fromarray(im).save(os.path.join(OUT,name)); print(name)
n=256; y,x=(np.mgrid[0:n,0:n]+.5)/n*2-1; r=np.hypot(x,y); an=np.arctan2(y,x)
nz=fnoise(n,beta=2.4,lo=2,hi=40,seed=60); nz2=fnoise(n,beta=2.2,lo=2,hi=40,seed=61)
part('p_soft.png',np.clip(1-r,0,1)**2.2)
part('p_smoke.png',ss(1,.25,r+(nz-.5)*.9)*ss(.2,.75,nz2*.6+.45)*.95)
part('p_spark.png',np.clip(1-np.abs(x)*6,0,1)**1.5*np.clip(1-np.abs(y),0,1)**.7)
part('p_star.png',np.clip(np.clip(1-np.abs(x)*np.abs(y)*60-r*.9,0,1)+np.clip(1-r*3,0,1),0,1))
part('p_ring.png',np.exp(-((r-.78)/.07)**2)+np.exp(-((r-.7)/.16)**2)*.35)
part('p_flame.png',ss(.95,.3,np.hypot(x*1.5/(1-.45*(-y)),y*.95+.05)+(nz-.5)*.75))
part('p_leaf.png',ss(.02,0.,np.abs(x)-.32*np.sqrt(np.clip(1-y*y,0,1))*(1-.35*y))*(1-.4*np.exp(-(x/.03)**2)))
part('p_snow.png',np.clip(np.exp(-(r/.18)**2)+.7*np.exp(-(r/.4)**2)*(.5+.5*np.cos(an*6))**6,0,1))
part('p_slash.png',np.exp(-((r-.75+.12*np.cos(an))/.09)**2)*ss(-.2,1,np.cos(an))*1.2)
part('p_muzzle.png',np.clip((ss(1,.0,r/(.35+.6*np.abs(np.cos(an*2.5+.3))**3))**1.2),0,1))
part('p_bolt.png',np.exp(-((x-.35*(samp(eq(nz),x*0+.3,(y+1)/2)-.5))/.05)**2)*ss(1,.8,np.abs(y))+.4*np.exp(-((x-.35*(samp(eq(nz),x*0+.3,(y+1)/2)-.5))/.2)**2)*ss(1,.7,np.abs(y)))
part('p_rune.png',np.clip(np.exp(-((r-.86)/.03)**2)+np.exp(-((r-.6)/.025)**2)+np.exp(-((r-.73)/.09)**2)*(np.abs(np.sin(an*8))<.28)+np.exp(-((r*np.abs(np.cos(((an+np.pi/6)%(np.pi/3))-np.pi/6))-.42)/.03)**2)*(r<.6),0,1))
