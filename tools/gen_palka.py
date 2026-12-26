# Выстрел палки: сухой треск ветки, удар большой пушки и раскат. python tools/gen_palka.py
from gen_audio2 import *
import wave,os
def rd(n,sp=1.):
    w=wave.open(os.path.join(G.OUT,n+'.wav')); x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,w.getnchannels()).mean(1)/32768; k=w.getframerate()*sp/SR
    return np.interp(np.arange(int(len(x)/k))*k,np.arange(len(x)),x)
seed(77); crack=mix(*[(filt(N(.03),900,9000)*env(.03,.0005,5),1.-.18*i,.018*i) for i in range(4)])
save('w_palka',verb(drive(mix((crack,1.1,0),(rd('w_mortar',.62),1.,.045),(rd('w_sniper',.7),.8,.045),(rd('thunder_1',1.25)[:int(2.2*SR)]*np.exp(-T(2.2)[:len(rd('thunder_1',1.25)[:int(2.2*SR)])]*1.3),.55,.09),(sine(.7,95,32)*env(.7,.002,4),1.1,.045)),1.6),2.2,.3),.92)
