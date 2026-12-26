"""Generates four original, tileable, soft "cartoon" materials: bricks, paving, roof tiles, boards.

Each one gets a color, a normal and a roughness map. The colors are near white on
purpose: in Roblox the Color of the part gives the tint.

Usage: python tools/generate_textures.py [output_folder] [--size 1024] [--seed 5]
"""
import argparse
import os

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

args = argparse.ArgumentParser(description="Generate tileable medieval textures.")
args.add_argument("out", nargs="?", default="textures")
args.add_argument("--size", type=int, default=1024)
args.add_argument("--seed", type=int, default=5)
args = args.parse_args()
os.makedirs(args.out, exist_ok=True)
N, out, R = args.size, args.out, np.random.default_rng(args.seed)

y,x=np.mgrid[0:N,0:N].astype(float)/N
def noise(s): n=gaussian_filter(R.standard_normal((N,N)),s,mode='wrap'); return n/np.abs(n).max()
def tiles(cols,rows,shift,gap,rad,bev,wob=.0):
    w=noise(28)*wob; v=y+w; r=np.floor(v*rows)%rows; u=x+noise(28)*wob+ (r%2)*shift/cols; c=np.floor(u*cols)%cols
    fx=(u*cols%1-.5)/cols; fy=(v*rows%1-.5)/rows
    qx=np.abs(fx)-(.5/cols-gap-rad); qy=np.abs(fy)-(.5/rows-gap-rad)
    d=np.hypot(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-rad   # <0 inside
    t=np.clip(-d/bev,0,1); h=t*t*(3-2*t)
    rnd=R.random((rows,cols)); hue=R.random((rows,cols)); i=(r.astype(int),c.astype(int))
    return h,rnd[i],hue[i],fx*cols,fy*rows
def save(name,h,col,rough,k):
    h=gaussian_filter(h,1.2,mode='wrap'); gx=(np.roll(h,-1,1)-np.roll(h,1,1))*k; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*k
    n=np.dstack([-gx,gy,np.ones_like(h)]); n/=np.linalg.norm(n,axis=2,keepdims=True)
    f=lambda a:Image.fromarray((np.clip(a,0,1)*255).astype('uint8'))
    f(col).save(f'{out}/{name}_color.png'); f(n*.5+.5).save(f'{out}/{name}_normal.png'); f(rough).convert('L').save(f'{out}/{name}_rough.png')
def paint(h,rnd,hue,groove,var=.2,warm=.05,extra=0):
    b=.98-var*rnd+noise(40)*.05+noise(6)*.02+extra; b=groove+(b-groove)*h
    edge=np.clip(4*h*(1-h),0,1)*.06                      # light painted edge
    b=b+edge; w=(hue-.5)*warm
    return np.dstack([b+w,b,b-w*1.2])
h,r,q,_,fy=tiles(4,8,.5,.0055,.012,.016,.004); save('brick',h,paint(h,r,q,.5,.24,.08,-fy*.08),.72+.2*(1-h),22)
h,r,q,_,fy=tiles(4,4,.33,.004,.014,.013,.005); save('paving',h,paint(h,r,q,.55,.14,.05),.66+.25*(1-h),18)
# roof tiles: each row rises toward its lower edge and covers the next one
h,r,q,fx,fy=tiles(8,6,.5,.003,.02,.016); step=(fy+.5); save('roof',h*(.45+.55*step),paint(h,r,q,.36,.26,.07,(step-.5)*.2),.75+.15*(1-h),24)
# boards: long rows with grain
h,r,q,fx,fy=tiles(1,6,.4,.004,.004,.012); g=gaussian_filter(R.standard_normal((N,N)),(1.2,60),mode='wrap'); g/=np.abs(g).max(); save('boards',h+g*.08,paint(h,r,q,.42,.18,.06,g*.09),.7+.2*(1-h),20)
