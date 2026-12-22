"""Paints noise.png, a tileable pack.
R: soft clouds, G: cracks (dark lines between cells), B: brush grain along y, A: blotches."""
from pathlib import Path

import numpy as np
from PIL import Image

OUT_DIR = Path(__file__).resolve().parents[2] / 'assets/textures'

N=512; rng=np.random.default_rng(7)
def fbm(beta,lo=1,hi=256,seed=0):
    r=np.random.default_rng(seed); f=np.fft.fftfreq(N)*N; fx,fy=np.meshgrid(f,f); k=np.hypot(fx,fy)
    a=np.where((k>=lo)&(k<=hi),1/np.maximum(k,1)**beta,0)
    z=np.fft.ifft2(a*np.exp(2j*np.pi*r.random((N,N)))).real
    z=(z-z.mean())/z.std(); return np.clip(z*0.2+0.5,0,1)
def cells(n,seed):
    r=np.random.default_rng(seed); p=r.random((n,2))*N
    q=np.concatenate([p+[dx,dy] for dx in(-N,0,N) for dy in(-N,0,N)])
    y,x=np.mgrid[0:N,0:N].astype(np.float32); warp=(fbm(1.6,2,40,seed+1)-.5)*46
    d1=np.full((N,N),1e9,np.float32); d2=d1.copy()
    for px,py in q:
        if -60<px<N+60 and -60<py<N+60:
            d=np.hypot(x+warp-px,y+warp.T-py); m=d<d1; d2=np.where(m,d1,np.minimum(d2,d)); d1=np.where(m,d,d1)
    return np.clip((d2-d1)/18,0,1)
R=fbm(1.7,1,64,1); G=cells(60,3)
# directional strokes for a painterly grain
b=np.random.default_rng(5).random((N,N)); f=np.fft.fftfreq(N)*N; fx,fy=np.meshgrid(f,f)
b=np.fft.ifft2(np.fft.fft2(b)*np.exp(-((fx/70)**2+(fy/14)**2))*(np.hypot(fx,fy)>2)).real; b=np.clip((b-b.mean())/b.std()*0.2+0.5,0,1)
A=fbm(1.1,3,128,9)
Image.fromarray((np.dstack([R,G,b,A])*255).astype(np.uint8),'RGBA').save(OUT_DIR / 'noise.png')
