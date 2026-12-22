"""Paints clouds.png, four cumulus clouds in a 2x2 atlas.
R: sunlight from the upper right, G: translucent rim, B: height, A: shape."""
from pathlib import Path

import numpy as np
from PIL import Image

OUT_DIR = Path(__file__).resolve().parents[2] / 'assets/textures'

W,H,SS=512,256,2
def cloud(seed,wide):
    r=np.random.default_rng(seed); w,h=W*SS,H*SS
    y,x=np.mgrid[0:h,0:w].astype(np.float32); base=h*0.80
    def fbm(sd,beta,lo,hi):
        q=np.random.default_rng(sd); fy=np.fft.fftfreq(h)[:,None]*w; fx=np.fft.fftfreq(w)[None]*w; k=np.hypot(fx,fy); a_=np.where((k>=lo)&(k<=hi),1/np.maximum(k,1)**beta,0)
        g=np.fft.ifft2(a_*np.exp(2j*np.pi*q.random((h,w)))).real; return (g/g.std()).astype(np.float32)
    ox,oy=x,y; x=x+fbm(seed+100,1.7,6,60)*9; y=y+fbm(seed+200,1.7,6,60)*9
    z=np.full((h,w),-1e9,np.float32); circles=[]
    k=int(9*wide)
    for i in range(k):
        t=(i+.5)/k; env=np.sin(np.pi*t)**0.75
        cx=w*(0.13+0.74*t)+r.normal(0,8); R=h*(0.11+0.21*env*r.uniform(.65,1.1)); cy=base-R*0.35-h*0.30*env*r.uniform(.15,1)
        circles.append((cx,cy,0,R))
        circles.append((cx+r.normal(0,14),base-R*0.4,R*0.25,R*0.85))
    gen=circles
    for level,(count,scale) in enumerate([(9,0.44),(8,0.42),(6,0.42)]):
        nxt=[]
        for (cx,cy,cz,R) in gen:
            for _ in range(count):
                a=r.uniform(-np.pi*1.06,np.pi*0.06); lift=r.uniform(0.1,1.0); rr=R*scale*r.uniform(.6,1.15)
                nxt.append((cx+np.cos(a)*R*lift*0.95,cy+np.sin(a)*R*lift*0.95,cz+R*np.sqrt(max(0,1-lift**2))*0.8,rr))
        circles+=nxt; gen=[nxt[i] for i in r.permutation(len(nxt))[:90 if level==0 else 150]]
    for (cx,cy,cz,R) in circles:
        x0,x1=int(max(cx-R,0)),int(min(cx+R+1,w)); y0,y1=int(max(cy-R,0)),int(min(cy+R+1,h))
        if x0>=x1 or y0>=y1: continue
        d=R*R-(x[y0:y1,x0:x1]-cx)**2-(y[y0:y1,x0:x1]-cy)**2
        zz=np.where(d>0,cz+np.sqrt(np.maximum(d,0)),-1e9); z[y0:y1,x0:x1]=np.maximum(z[y0:y1,x0:x1],zz)
    a=(z>-1e8).astype(np.float32); bottom=np.clip((base+h*0.04-oy+fbm(seed+400,1.4,3,40)*7)/(h*0.16),0,1); a*=bottom
    zf=np.where(z>-1e8,z,0)
    def blur(m,s):
        fy=np.fft.fftfreq(h)[:,None]; fx=np.fft.rfftfreq(w)[None]; return np.fft.irfft2(np.fft.rfft2(m)*np.exp(-2*(np.pi*s)**2*(fx**2+fy**2)),s=(h,w))
    m=np.maximum(blur((z>-1e8).astype(np.float32),2.2),1e-3); zs=blur(zf,5.0)/np.maximum(blur((z>-1e8).astype(np.float32),4.2),1e-3)+fbm(seed+300,1.7,10,70)*1.6
    gy,gx=np.gradient(zs); n=np.dstack([-gx,-gy,np.ones_like(gx)*0.9]); n/=np.linalg.norm(n,axis=2,keepdims=True)
    L=np.array([0.80,-0.55,0.22]); L/=np.linalg.norm(L); lit=np.clip((n@L)*0.62+0.38,0,1)
    m2=np.maximum(blur((z>-1e8).astype(np.float32),16),1e-3); big=blur(zf,16)/m2; gy,gx=np.gradient(big); nb=np.dstack([-gx,-gy,np.ones_like(gx)*0.8]); nb/=np.linalg.norm(nb,axis=2,keepdims=True)
    lit=0.46*lit+0.54*np.clip((nb@L)*0.8+0.26,0,1); lit=np.clip((lit-0.18)*1.35,0,1)
    alpha=np.clip(blur(a,1.4)*1.25-0.12,0,1); rim=np.clip(1-blur(a,11)*1.0,0,1)
    height=np.clip((base-oy)/(h*0.62),0,1)
    out=np.dstack([lit,rim,height,alpha]); return out.reshape(H,SS,W,SS,4).mean((1,3))
atlas=np.zeros((512,1024,4))
for i,(s,wd) in enumerate([(3,1.0),(11,1.25),(23,.85),(42,1.1)]): atlas[(i//2)*H:(i//2+1)*H,(i%2)*W:(i%2+1)*W]=cloud(s,wd)
Image.fromarray((np.clip(atlas,0,1)*255).astype(np.uint8),'RGBA').save(OUT_DIR / 'clouds.png')
