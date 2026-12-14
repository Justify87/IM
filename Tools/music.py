import numpy as np,wave
rng=np.random.default_rng(42)
rate=22050
def write(name,y):
 with wave.open('game/'+name+'.wav','wb') as w:
  w.setparams((1,2,rate,0,'NONE',''));w.writeframes((np.tanh(y)*28000).astype('<i2').tobytes())
def tone(t,f):return np.sin(2*np.pi*t*f)
for layer in range(4):
 y=np.zeros(24*rate)
 for j,n in enumerate([0,3,-2,-5,0,7,3,-2]):
  f=55*2**(n/12)
  t=np.arange(6*rate)/rate
  env=np.sin(t*np.pi/6)**2
  if layer<2:
   v=sum(tone(t,f*x)*(.98+.02*tone(t,.5)) for x in ([1,1.005,2,3.001] if layer==0 else [4,6.01,8,9.01]))
   y[(np.arange(len(t))+j*3*rate)%len(y)]+=env*v*.127
  else:
   for i in range(8):
    t=np.arange(int(rate*.375))/rate
    p=int((j*3+i*.375)*rate)
    if layer==2:v=tone(t,f*[2,3,4,6,2,4,3,4][i])*np.exp(-t*11)*.4
    else:v=(tone(t,47+72*np.exp(-t*28))*.7 if i%3==0 else rng.normal(size=len(t))*.13)*np.exp(-t*(10 if i%3==0 else 35))
    y[p:p+len(t)]+=v*np.minimum(t*220,1)*np.minimum((.375-t)*50,1)
 write('orbit'+str(layer),y)
for i,f in enumerate([155,830,313,107,55,1250,227,35,1780,82]):
 t=np.arange(int(rate*(1.9 if i==7 else .64)))/rate
 write('fx'+str(i),(tone(t,f*(.45+np.exp(-t*14)))+.33*tone(t,f*1.52)+rng.normal(size=len(t))*(.67 if i in (4,7) else .08))*np.exp(-t*(3 if i==7 else 10 if i!=8 else 45))*np.minimum(t*400,1))
