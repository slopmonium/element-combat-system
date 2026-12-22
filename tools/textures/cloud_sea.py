"""Paints cloud_sea.png, a tileable sea of clouds from above.
R: sunlight, G: height."""
from pathlib import Path

import numpy as np
from PIL import Image

OUT_DIR = Path(__file__).resolve().parents[2] / 'assets/textures'

N=512; r=np.random.default_rng(4); y,x=np.mgrid[0:N,0:N].astype(np.float32); z=np.zeros((N,N),np.float32)
f=np.fft.fftfreq(N)*N; fx,fy=np.meshgrid(f,f); k=np.hypot(fx,fy)
def fbm(sd,beta,lo,hi):
    q=np.random.default_rng(sd); g=np.fft.ifft2(np.where((k>=lo)&(k<=hi),1/np.maximum(k,1)**beta,0)*np.exp(2j*np.pi*q.random((N,N)))).real; return (g/g.std()).astype(np.float32)
x=x+fbm(1,1.8,4,40)*7; y=y+fbm(2,1.8,4,40)*7
for count,lo,hi in [(26,60,105),(120,26,50),(420,10,24),(900,5,11)]:
    for _ in range(count):
        cx,cy=r.random(2)*N; R=r.uniform(lo,hi); dx=(x-cx+N/2)%N-N/2; dy=(y-cy+N/2)%N-N/2
        d=R*R-dx*dx-dy*dy; m=d>0
        under=z[int(cy),int(cx)]*0.80
        z=np.where(m,np.maximum(z,under+np.sqrt(np.maximum(d,0))*0.55),z)
f=np.fft.fftfreq(N); fx,fy=np.meshgrid(f,f)
def blur(m,s): return np.fft.ifft2(np.fft.fft2(m)*np.exp(-2*(np.pi*s)**2*(fx**2+fy**2))).real
s=blur(z,4.0)+fbm(3,1.8,8,48)*1.1; gx=(np.roll(s,-1,1)-np.roll(s,1,1))/2; gy=(np.roll(s,-1,0)-np.roll(s,1,0))/2
b=blur(z,14); bx=(np.roll(b,-1,1)-np.roll(b,1,1))/2; by=(np.roll(b,-1,0)-np.roll(b,1,0))/2
def light(gx,gy,k):
    n=np.dstack([-gx,-gy,np.full_like(gx,k)]); n/=np.linalg.norm(n,axis=2,keepdims=True); L=np.array([.0,-.86,.5]); return np.clip(n@L,0,1)
lit=np.clip(0.5*light(gx,gy,1.0)+0.6*light(bx,by,.8),0,1); h=(z-z.min())/(z.max()-z.min())
img=np.dstack([lit,h,np.zeros_like(h)]); Image.fromarray((img*255).astype(np.uint8)).save(OUT_DIR / 'cloud_sea.png')
