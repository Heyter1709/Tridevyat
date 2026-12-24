# Обводка, свечение и уменьшение значков
import glob,os
from PIL import Image,ImageFilter,ImageChops,ImageEnhance
import numpy as np
D=os.path.join(os.path.dirname(__file__),'..','assets','icons')
for f in glob.glob(os.path.join(D,'raw','*.png')):
    im=Image.open(f).convert('RGBA'); a=np.asarray(im).astype(float)/255; al=a[...,3]; rgb=a[...,:3].copy(); m=al>.003; rgb[m]=np.clip(rgb[m]/al[m][:,None],0,1) if False else rgb[m]
    im=Image.fromarray((np.dstack([rgb,al])*255).astype('uint8'),'RGBA'); A=im.getchannel('A')
    sat=rgb.max(-1)-rgb.min(-1); g=np.clip((rgb.max(-1)-.86)*7,0,1)*np.clip(sat*2.2,0,1)*al
    glow=Image.fromarray((np.dstack([rgb*g[...,None],g])*255).astype('uint8'),'RGBA').filter(ImageFilter.GaussianBlur(13)); ga=np.asarray(glow).astype(float)/255
    o=A.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(1.6)); out=Image.new('RGBA',im.size,(0,0,0,0)); ga2=np.clip(ga[...,3]*1.5,0,1); c=np.where(ga[...,3:]>.01,ga[...,:3]/np.maximum(ga[...,3:],.01),0)
    out=Image.alpha_composite(out,Image.fromarray((np.dstack([np.clip(c,0,1),ga2*.8])*255).astype('uint8'),'RGBA')); ink=Image.new('RGBA',im.size,(14,15,26,0)); ink.putalpha(o.point(lambda v:int(v*.92))); out=Image.alpha_composite(out,ink); out=Image.alpha_composite(out,ImageEnhance.Color(im).enhance(1.12)); out.resize((160,160),Image.LANCZOS).save(os.path.join(D,os.path.basename(f)))
print(len(glob.glob(os.path.join(D,'*.png'))))
