"""Paints faces.png: one column for each FigureDefinition.Gaze, eyes open above and closed below.
R: iris, G: whites and glints, B: ink. The rest is skin."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageChops, ImageFilter

OUT_DIR = Path(__file__).resolve().parents[2] / 'assets/textures'

C=1024; OUT=256
def curve(pts,n=48):
    pts=[np.array(q,float) for q in pts]; out=[]
    for t in np.linspace(0,1,n):
        q=pts
        while len(q)>1: q=[q[i]*(1-t)+q[i+1]*t for i in range(len(q)-1)]
        out.append(q[0])
    return np.array(out)
def stroke(d,path,widths,fill=255):
    n=len(path); w=np.interp(np.linspace(0,1,n),np.linspace(0,1,len(widths)),widths)
    tan=np.gradient(path,axis=0); nor=np.stack([-tan[:,1],tan[:,0]],1); nor/=np.linalg.norm(nor,axis=1,keepdims=True)+1e-6
    d.polygon([tuple(p) for p in np.concatenate([path+nor*w[:,None]/2,(path-nor*w[:,None]/2)[::-1]])],fill=fill)
def L(): im=Image.new('L',(C,C),0); return im,ImageDraw.Draw(im)
# x right, y down, cell centre = face centre; the left eye is mirrored
G={ # slant, open height, width, lid flatness, iris size, brow(inner y, outer y, arch, width), mouth
 'calm':  dict(slant=-10,h=168,w=216,flat=.35,iris=88,brow=(-196,-226,-26,(20,26,6)),mouth='line'),
 'sharp': dict(slant=-34,h=146,w=226,flat=.55,iris=78,brow=(-150,-236,-10,(34,34,6)),mouth='smirk'),
 'gentle':dict(slant=14,h=160,w=212,flat=.30,iris=90,brow=(-236,-206,-44,(16,24,8)),mouth='smile'),
 'bright':dict(slant=-6,h=206,w=212,flat=.05,iris=98,brow=(-246,-250,-46,(18,24,8)),mouth='grin'),
 'cool':  dict(slant=-18,h=134,w=224,flat=.62,iris=84,brow=(-206,-222,-14,(14,20,5)),mouth='line'),
}
EX,EY=216,524-0
def face(g,closed):
    iris,di=L(); white,dw=L(); ink,dk=L()
    for m in (-1,1):
        def P(x,y): return (C/2+m*(EX+x),EY+y)   # x grows outward
        w,h=g['w'],g['h']; s=g['slant']
        inner=P(-w/2,10); outer=P(w/2,s)
        if closed:
            lid=curve([inner,P(-w*.2,h*.42+8),P(w*.25,h*.40+s),outer]); stroke(dk,lid,(10,26,30,16))
            stroke(dk,curve([outer,P(w/2+22,s-2),P(w/2+40,s-14)]),(18,8,2))
        else:
            top=curve([inner,P(-w*.42,-h*(.72)),P(w*.05,-h*(.80-.25*g['flat'])),P(w*.40,-h*.55+s*.6),outer])
            low=curve([outer,P(w*.34,h*.46+s*.3),P(-w*.18,h*.62),inner])
            eye,de=L(); de.polygon([tuple(p) for p in np.concatenate([top,low])],fill=255)
            r=g['iris']; ic=P(-8,-4+h*.02); rx,ry=r*.86,r*1.08
            disc,dd=L(); dd.ellipse([ic[0]-rx,ic[1]-ry,ic[0]+rx,ic[1]+ry],fill=255); disc=ImageChops.multiply(disc,eye)
            ring,dr=L(); dr.ellipse([ic[0]-rx,ic[1]-ry,ic[0]+rx,ic[1]+ry],outline=190,width=13); ring=ImageChops.multiply(ring,eye)
            pup,dp=L(); dp.ellipse([ic[0]-r*.36,ic[1]-r*.52,ic[0]+r*.36,ic[1]+r*.46],fill=235); pup=ImageChops.multiply(pup,eye)
            glint,dg=L(); gx=ic[0]-r*.34; dg.ellipse([gx-r*.27,ic[1]-r*.72,gx+r*.27,ic[1]-r*.14],fill=255); dg.ellipse([ic[0]+r*.24,ic[1]+r*.38,ic[0]+r*.52,ic[1]+r*.66],fill=200); glint=ImageChops.multiply(glint,eye)
            iris.paste(255,mask=disc); white=ImageChops.lighter(white,ImageChops.subtract(eye,disc)); dw=ImageDraw.Draw(white)
            ink=ImageChops.lighter(ink,ImageChops.lighter(ring,pup)); 
            ink=ImageChops.subtract(ink,glint); white=ImageChops.lighter(white,glint); iris=ImageChops.subtract(iris,glint)
            dk=ImageDraw.Draw(ink); di=ImageDraw.Draw(iris); dw=ImageDraw.Draw(white)
            stroke(dk,top+np.array([0,-6]),(12,34,38,34,26))
            wing=curve([outer,P(w/2+18,s-12),P(w/2+48,s-44)]); stroke(dk,wing,(32,18,2))
            stroke(dk,curve([P(w*.34,-h*.40+s*.8),P(w*.5,-h*.52+s),P(w*.62,-h*.62+s)]),(20,10,2))
            stroke(dk,low[4:26],(12,9,2)); 
            crease=curve([P(-w*.30,-h*.80),P(w*.05,-h*1.0),P(w*.42,-h*.74+s*.6)]); stroke(dk,crease,(2,9,3),150)
        bi,bo,ar,bw=g['brow']; by=EY-524+524
        br=curve([P(-w*.50,bi),P(-w*.05,(bi+bo)/2+ar),P(w*.56,bo+8)]); stroke(dk,br,bw)
    # nose and mouth
    cx=C/2; dk.polygon([(cx-7,724),(cx+9,718),(cx+5,732)],fill=120)
    y=838; mo=g['mouth']
    if mo=='line': stroke(dk,curve([(cx-46,y),(cx,y+7),(cx+46,y)]),(4,11,11,4))
    if mo=='smirk':
        stroke(dk,curve([(cx-54,y+4),(cx+10,y+14),(cx+66,y-20)]),(4,12,14,5)); dw.polygon([(cx+30,y+1),(cx+46,y-5),(cx+41,y+18)],fill=255)
    if mo=='smile': stroke(dk,curve([(cx-58,y-10),(cx,y+22),(cx+58,y-10)]),(4,11,11,4))
    if mo=='grin':
        dk.polygon([tuple(p) for p in np.concatenate([curve([(cx-54,y-14),(cx,y-2),(cx+54,y-14)]),curve([(cx+54,y-14),(cx,y+62),(cx-54,y-14)])])],fill=200)
        dw.polygon([(cx-38,y-8),(cx,y-4),(cx+38,y-8),(cx+30,y+4),(cx-30,y+4)],fill=235); ink=ImageChops.subtract(ink,ImageChops.multiply(white,Image.fromarray((np.arange(C)[:,None]>y-40).astype(np.uint8)*255*np.ones((1,C),np.uint8))))
    stroke(ImageDraw.Draw(ink),curve([(cx-20,y+42),(cx,y+47),(cx+20,y+42)]),(2,7,2),90)
    ink_=np.array(ink,float); k=1-ink_/255
    # ink sits on top of the rest
    a=np.dstack([np.array(iris,float)*k,np.array(white,float)*k,ink_]); return Image.fromarray(a.clip(0,255).astype(np.uint8)).resize((OUT,OUT),Image.LANCZOS)
sheet=Image.new('RGB',(OUT*5,OUT*2))
for i,g in enumerate(G.values()):
    sheet.paste(face(g,False),(i*OUT,0)); sheet.paste(face(g,True),(i*OUT,OUT))
sheet.save(OUT_DIR / 'faces.png')
