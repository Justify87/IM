"""Generate tileable material channels and a height-derived normal map."""
import numpy as np
from PIL import Image,ImageDraw
rng=np.random.default_rng(42)
N=1024
def grain(w,h):
 a=rng.normal(size=(h,w))
 return np.array(Image.fromarray(np.float32(np.tile(a,(3,3)))).resize((3*N,3*N),Image.Resampling.BICUBIC))[N:2*N,N:2*N]
def save(name,*channels):
 Image.fromarray(np.uint8(np.clip(np.stack(channels,-1)*255,0,255))).save('game/'+name+'.png')
scratch=Image.new('L',(N,N));pen=ImageDraw.Draw(scratch)
for i in range(250):
 x,y=rng.integers(10,1014,2)
 pen.line((x,y,x+rng.normal()*13,y+rng.normal()*5),int(rng.integers(35,200)),1)
scar=np.asarray(scratch)/255.
fine=grain(650,650)
f=grain(16,16)*.42+grain(64,64)*.18+grain(155,890)*.2+fine*.22
h=f*.07-scar*.42
x=(np.roll(h,1,1)-np.roll(h,-1,1))
y=(np.roll(h,1,0)-np.roll(h,-1,0))
save('alloy_normal',.5+x,.5-y,np.sqrt(np.clip(1-4*(x*x+y*y),0,1))*.5+.5)
save('alloy_orm',.96+fine*.016-scar*.33,.56+f*.115+scar*.45,.88+f*.03-scar*.48)
