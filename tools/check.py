"""Offline Lua 5.4 smoke tests and visual proofs. Argument: ViceHook SDK distribution."""
from pathlib import Path
import sys,os,math
from lupa.lua54 import LuaRuntime
from PIL import Image
import numpy as np
root=Path(__file__).resolve().parents[1]
os.chdir(root/'scripts/Borealis')
L=LuaRuntime(encoding=None)
G=L.globals()
G.signatures=L.table_from({
    b"CAM::IS_SCREEN_FADED_OUT":b"b",b"CAM::GET_FINAL_RENDERED_CAM_FOV":b"f",
    b"CAM::GET_FINAL_RENDERED_CAM_ROT":b"Vi",b"PLAYER::PLAYER_PED_ID":b"E",
    b"INTERIOR::GET_INTERIOR_FROM_ENTITY":b"iE",b"CLOCK::GET_CLOCK_HOURS":b"i",
    b"CLOCK::GET_CLOCK_MINUTES":b"i"})
if len(sys.argv)>1:
    G.signatures=L.execute((Path(sys.argv[1])/'templates/lua/tools/natives.lua').read_bytes())
G.read=lambda s: Path(s.decode()).read_bytes()
textures={}
def pixels(data,w,h,id=None):
    if id is None: id=len(textures)+1
    textures[id]=Image.frombytes('RGBa',(w,h),data,'raw','BGRa')
    return id
G.upload=pixels
G.width,G.height=1200,675
L.execute(b"""
pages={} keys={} now=5000 pitch=.34 yaw=0 hour=23
vh={version=function()return "test" end,read_file=read,pixels=upload,store={get=function()return {}end,set=function(k,v) config=v end},
page=function(name)
 local items={}
 pages[name]=items
 return {clear=function()end,link=function()end,info=function()end,
 toggle=function(_,k,v,f) items[k]=f end,
 action=function(_,k,f) items[k]=f end,
 choice=function(_,k,v,i,f) assert(v[i]) items[k]=f end}
end,
hotkey=function(k,f) keys[k]=f end,on_unload=function(f) unload=f end,
on_frame=function(f) frame=f end,notify=function() end,
screen=function()return width,height end,ticks=function() return now end,
timecycle_var=function()return available end,
timecycle_var_set=function(k,v) held=v return true end,
timecycle_var_clear=function()held=nil end,
native=function(k,...)
 assert(signatures[k] and #signatures[k]==select('#',...)+1,k)
 if k:find('FADED') then return false end
 if k:find('ROT') then return {x=pitch,y=0,z=yaw} end
 if k:find('FOV') then return 64 end
 if k:find('HOURS') then return hour end
 if k:find('PED_ID') then return 1 end
 return 0
end,draw={clip=function(x,y,w,h) bottom=h end,
image=function(id,x,y,w,h,a)
 assert(type(id)=='number' and w>0 and h>0 and a>0 and a<=1 and bottom)
 calls=calls+1
 if paint then paint(id,x,y,w,h,a,bottom) end
end}}
function test() calls=0 frame() assert(not bottom) return calls end
require('main')
home=pages.Borealis
""")
def paint(id,x,y,w,h,a,limit):
    W,H=G.width,G.height
    x,y,w,h=round(x*W),round(y*H),max(1,round(w*W)),max(1,round(h*H))
    img=textures[id].resize((w,h),Image.Resampling.BILINEAR).convert('RGBA')
    if y+h>limit*H:
        img=img.crop((0,0,w,max(0,round(limit*H)-y)))
    img.putalpha(img.getchannel('A').point(lambda p:int(p*a+.5)))
    canvas.alpha_composite(img,(x,y))
gallery={}
for i,name in enumerate(['Polar','Andromeda','MilkyWay','Rose','Glacial','Solar','Cirrus'],1):
    G.home[b'Night scene'](i)
    canvas=Image.fromarray(np.repeat(np.linspace([3,6,21],[25,46,81],G.height,dtype=np.uint8)[:,None,:],G.width,axis=1)).convert('RGBA')
    G.paint=paint
    print(name,G.test())
    G.paint=None
    gallery[name]=canvas.convert('RGB')
G.home[b'Night scene'](1)
for hour,name,top,base in [(12,'Day',[30,106,193],[192,224,250]),(18.25,'Dusk',[62,60,119],[255,159,106])]:
    G.hour=hour
    canvas=Image.fromarray(np.repeat(np.linspace(top,base,G.height,dtype=np.uint8)[:,None,:],G.width,axis=1)).convert('RGBA')
    G.paint=paint
    print(name,G.test())
    G.paint=None
    gallery[name]=canvas.convert('RGB')
proof=Image.new('RGB',(1440,1080))
for idx,key in enumerate(['Day','Dusk','Polar','Andromeda','MilkyWay','Rose']):
    proof.paste(gallery[key].crop((0,0,1200,600)).resize((720,360)),(idx%2*720,idx//2*360))
(root/'docs').mkdir(exist_ok=True)
proof.save(root/'docs/preview.jpg',quality=94)
G.home[b'Night scene'](7)
L.execute(b"""
hour=12 home["Check sky status"]()
local blend=require("sky").lighting
local prev=1
for minute=0,1440 do
 local x,w=blend(minute/60,1)
 assert(x>=0 and x<=1 and w>=0 and w<=1 and math.abs(x-prev)<.011)
 if minute<=270 or minute>=1170 then assert(x==1 and w==0) end
 if minute>=420 and minute<=1020 then assert(x==0 and w==0) end
 if minute<720 then assert(x<=prev) else assert(x>=prev) end
 prev=x
end
assert(blend(5.75,1)==.5 and blend(18.25,1)==.5)
assert(blend(12,3)==1 and blend(0,2)==0)
keys.PAGEUP() assert(config.scene==1)
home['Night coverage'](1)
hour=12 assert(test()>0)
pages['Day and night']['Day coverage'](1)
hour=12 assert(test()==0)
hour=22 assert(test()>0)
home['Also request game cloud coverage'](true)
test() assert(not held)
now=16000 available=.4 test() assert(held==0)
pages['Day and night']['Day coverage'](81)
hour=18.25 test() assert(held==.4)
pages['Day and night'].Lighting(2) test() assert(held==.8)
pages['Day and night'].Lighting(3) test() assert(held==0)
pages['Day and night'].Lighting(1) hour=22
keys.PAGEDOWN() assert(test()==0 and not held)
keys.PAGEDOWN() test() assert(held==0)
unload() assert(not held)
for i=1,7 do
 home['Night scene'](i)
 for j=1,18 do
   yaw=j*.35 pitch=-.65+j*.12 now=now+33 test()
 end
end
""")
assert len(textures)==20
print('PASS',len(textures),'textures')
