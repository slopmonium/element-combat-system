"""Paints leaves.png, the clump of leaves that tree canopies are made of.
RGB: brightness, A: shape."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

OUT_DIR = Path(__file__).resolve().parents[2] / 'assets/textures'

S=1024; r=np.random.default_rng(2); img=Image.new('LA',(S,S),(128,0)); d=ImageDraw.Draw(img)
for i in range(260):
    t=i/260; rad=(1-t)**0.75*S*0.37; a=r.uniform(0,2*np.pi); cx,cy=S/2+np.cos(a)*rad,S/2+np.sin(a)*rad
    L=r.uniform(80,130); w=L*r.uniform(.26,.36); th=a+r.normal(0,.7); u=np.array([np.cos(th),np.sin(th)]); v=np.array([-u[1],u[0]])
    pts=[tuple(np.array([cx,cy])+u*L*s+v*w*np.sin(np.pi*np.clip(s,0,1)**0.8)*sg) for sg,ss in((1,np.linspace(0,1,10)),(-1,np.linspace(1,0,10))) for s in ss]
    g=int(np.clip(110+110*t+r.normal(0,22),40,255)); d.polygon(pts,fill=(g,255))
img=img.resize((256,256),Image.LANCZOS); a=np.array(img).astype(float); Image.fromarray(np.dstack([a[...,0]]*3+[a[...,1]]).astype(np.uint8),'RGBA').save(OUT_DIR / 'leaves.png')
