"""Build original, tintable density maps. Run from BorealisSky."""
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from pathlib import Path
rng = np.random.default_rng(1719)
out = Path('scripts/Borealis')
def save(name, data):
    (out/(name+'.bin')).write_bytes(np.rint(np.clip(data,0,1)*255).astype('uint8').tobytes())

y,x=np.mgrid[-1:1:384j,-1:1:384j]
def fractal(x,y,gain=.57):
    v=0
    for i in range(8):
        n=3*2**i
        field=rng.normal(size=(n,n))
        v+=gain**i*map_coordinates(field,[(y+1)*n/2,(x+1)*n/2],mode='grid-wrap',order=3)
    return v
def edge(r):
    return np.maximum(0,1-r)**1.6
for i in range(2):
    u=x+.105*fractal(x,y)
    v=y+.105*fractal(x,y)
    f=fractal(u,v,.69)
    dust=np.exp(-abs(f)*2.1)*.38+np.maximum(0,.42+.21*f)**2
    save('dust'+str(i),dust*edge(x*x+y*y)*1.4)
# Broken cumulus banks lit by an oblique sun. Two channels for shadow and scattering.
for j in range(2):
    u=x+.075*fractal(x,y)
    v=y+.09*fractal(x,y)
    f=fractal(u*1.45,v*1.12,.64)
    field=.63+.26*f-x*x-y*y
    mass=np.clip(field*2.5,0,1)*edge((x*x+y*y)**4)
    light=0
    for delta in (3,9,27,66):
        upstream=np.roll(gaussian_filter(field,delta*.16),(delta,-delta//2),axis=(0,1))
        light+=np.clip(.35+(field-upstream)*1.8,0,1)*.25
    save('vapor'+str(j),mass)
    save('rim'+str(j),mass*(.13+.84*light-.19*y))
# Two inclined spiral arms, tangled dust lanes and bright star-forming regions.
y,x=np.mgrid[-1:1:640j,-1:1:640j]
u=.87*x-.49*y
v=(.49*x+.87*y)*1.86
r=np.hypot(u,v)
noise=fractal(x*3,y*3,.78)
theta=np.arctan2(v,u)-3.55*np.log(.13+r)+noise*.094
arm=np.exp(-4*np.sin(theta)**2)
extinction=1-.88*np.exp(-23*np.sin(theta+.36)**2)
falloff=np.clip(1-r,0,1)**1.5
dust=np.clip(.72+.28*noise,0,2.1)
save('disc',falloff*(.25+arm*1.9)*dust*extinction)
save('nucleus',falloff*(np.exp(-r*9)*2+.38*arm*np.maximum(noise-.55,0)**2)*extinction)
y,x=np.mgrid[-1:1:96j,-1:1:96j]
r=np.hypot(x,y)
save('glow',np.exp(-6*r*r))
save('flare',np.exp(-70*r*r)+.48*np.exp(-34*np.minimum(abs(x),abs(y))-3*r)+.27*np.exp(-6*r*r))
y,x=np.mgrid[0:1:256j,-1:1:24j]
save('ray',np.exp(-4*x*x)*y**2.25*np.exp(-np.maximum(0,y-.895)*67))
save('veil',np.exp(-3*x*x)*np.sin(y*np.pi)**1.9)
