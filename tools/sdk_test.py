"""Run with an unpacked ViceHook distribution as the argument."""
from pathlib import Path
import sys, os
from lupa.lua54 import LuaRuntime
sdk=Path(sys.argv[1]).resolve()
os.chdir(Path(__file__).resolve().parents[1])
lua=LuaRuntime(encoding=None)
g=lua.globals()
g.fake=lua.eval(b'dofile')((sdk/'templates/lua/tools/fake-game.lua').as_posix().encode())
g.fake.reset()
g.folder=b"scripts/Borealis"
if len(sys.argv)>2:
    import tempfile,shutil
    temp=tempfile.TemporaryDirectory()
    single=Path(temp.name)/'Borealis'
    single.mkdir()
    shutil.copyfile('dist/main.lua',single/'main.lua')
    g.folder=single.as_posix().encode()
def capture(name,commands):
    if not os.getenv("BOREALIS_PREVIEWS"): return
    from PIL import Image,ImageDraw,ImageFont
    img=Image.new("RGB",(682,1000),"#091222")
    draw=ImageDraw.Draw(img)
    font=ImageFont.truetype(os.getenv("BOREALIS_FONT","C:/Windows/Fonts/segoeui.ttf"),20)
    for cmd in commands.values():
        x,y=(cmd[b"x"]-.625)*1920+5,(cmd[b"y"]-.028)*1080+4
        color="#%06x"%(cmd[b"color"]>>8)
        if cmd[b"kind"]==b"rect":
            draw.rectangle((x,y,x+cmd[b"w"]*1920,y+cmd[b"h"]*1080),color)
        if cmd[b"kind"]==b"text":
            draw.text((x,y),cmd[b"text"].decode(),color,font,anchor="rt" if cmd[b"align"]==2 else "lt")
    img.crop((0,0,682,int(y+50))).save("docs/"+name.decode()+".png")
g.capture=capture
lua.execute(b"""
local function answer(k,v) fake.natives[k]=function() return v end end
answer("CAM::IS_SCREEN_FADED_OUT",false)
answer("INTERIOR::GET_INTERIOR_FROM_ENTITY",0)
answer("CLOCK::GET_CLOCK_HOURS",23)
answer("CLOCK::GET_CLOCK_MINUTES",0)
local function held()
 local n=0
 for _ in pairs(fake.timecycle_set) do n=n+1 end
 assert(#fake.draws==0)
 return n
end
local live=-1
local submissions=0
fake.natives["GRAPHICS::GET_TIMECYCLE_MODIFIER_INDEX"]=function()return live end
fake.natives["GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER"]=function(id,duration)
 assert(duration>.5 and duration<1)
 live=id&0xffff submissions=submissions+1
end
fake.natives["GRAPHICS::CLEAR_TIMECYCLE_MODIFIER"]=function()live=-1 end
local writes=0
fake.natives["GRAPHICS::SET_TIMECYCLE_MODIFIER_STRENGTH"]=function(x)
 assert(x>=0 and x<=1 and live>=0)
 writes=writes+1
end
fake.load(folder)
fake.frame(100)
assert(held()==0 and live>=0 and submissions==1 and live==0x4246)
local unique={}
for i,label in ipairs(fake.labels("Game scenes")) do
 if i<=9 then
  fake.select("Game scenes",label)
  fake.frame(80)
  assert(held()==0 and not unique[live])
  unique[live]=true
 end
end
assert(submissions==10)
setmetatable(fake.game_timecycle,{__index=function()return .25 end})
local function label(name)
 local names={}
 for _,d in ipairs(fake.draws) do
  if d.kind=="text" then
   if d.text:find(name,1,true) then return d end
   names[#names+1]=d.text
  end
 end
 error(name.." missing: "..table.concat(names," | "))
end
local function click(name,x)
 local d=label(name)
 local m=fake.mouse_state
 m.x,m.y,m.left=x or (d.x+.007),d.y+.008,false
 fake.frame(2)
 m.left=true fake.frame()
 m.left=false fake.frame(3)
 for _,draw in ipairs(fake.draws) do assert(draw.y<.98,"window overflow") end
end
local function config() return fake.mod_vh.store.get("atmosphere") end
fake.press("DELETE") fake.frame(5)
capture("studio",fake.draws)
local function pad(k)
 fake.pad_state={[k]=true} fake.frame()
 fake.pad_state={} fake.frame(3)
end
pad("down") pad("a")
label("Select a name")
capture("scenes",fake.draws)
local before=submissions
click("Starlight")
click("Apricot")
click("Sea fog")
fake.frame(75)
label("Active / Sea fog")
assert(submissions==before+1)
click("Moonlight")
fake.frame(24)
label("Active / Moonlight")
click("Studio home")
click("Day and night")
click("Switch scenes")
fake.frame(60)
label("Active / Starlight")
answer("CLOCK::GET_CLOCK_HOURS",7)
fake.frame(60)
label("Active / Apricot")
answer("CLOCK::GET_CLOCK_HOURS",19)
fake.frame(60)
label("Active / Starlight")
click("Cloud shadows   /   Moonlight")
fake.frame(65)
label("Active / Moonlight")
click("Apricot   /   Starlight")
fake.frame(60)
label("Active / Starlight")
capture("schedule",fake.draws)
fake.reload()
fake.frame(120)
assert(config().auto and config().dark==8 and config().sun==4)
fake.press("DELETE") fake.frame(5)
label("Active / Starlight")
click("Day and night")
answer("CLOCK::GET_CLOCK_HOURS",8)
fake.frame(75)
label("Active / Apricot")
answer("CLOCK::GET_CLOCK_HOURS",23)
click("Switch scenes")
click("Studio home")
click("Custom colours")
click("Check and open")
fake.frame(160)
click("Night settings")
click("Choose night preset")
click("Jade Eclipse")
click("Lock to night")
click("Edit night settings")
click("Airglow A")
click("Rose")
label("#FF5393")
capture("swatches",fake.draws)
click("Undo colour")
label("Live #00E7A1")
click("Red",.95)
fake.frame(30)
local custom=config().low
assert(custom~="00E7A1" and custom:sub(3)=="E7A1")
click("Keep colour")
click("Studio home")
click("Saved looks")
click("Save here")
click("Studio home")
click("Night settings")
click("Choose night preset")
click("Blood Moon")
assert(config().scene==9)
click("Studio home")
click("Saved looks")
click("Load")
assert(config().scene==8 and config().low==custom)
click("Studio home")
click("Steady mode")
click("Night settings")
click("Choose night preset")
capture("night",fake.draws)
click("Edit night settings")
click("Moon and cloud details")
click("Moon size",.955)
click("Studio home")
click("Day settings")
click("Lagoon")
click("Studio home")
click("Golden hour")
click("Arctic Ice")
click("Show sunrise")
click("Studio home")
click("Shadows and bounce")
click("Cloud shadows and bounce")
click("Adjust RT city glow")
fake.frame(40)
label("City bounce field applied")
capture("shadows",fake.draws)
click("Studio home")
click("Reflections")
click("Try wet roads")
fake.frame(12)
label("Stop wet roads")
click("Done")
fake.frame(6)
assert(held()==47)
fake.press("DELETE") fake.frame(5)
click("Reflections")
click("Stop wet roads")
click("Done")
fake.frame(5)
assert(held()==44)
fake.reload()
fake.frame(80)
assert(config().low==custom and config().day==5 and config().twilightId==4)
fake.press("PAGEDOWN") fake.frame(5)
assert(held()==0 and live==-1)
fake.press("PAGEDOWN") fake.press("PAGEUP") fake.frame(80)
assert(held()==0 and live>=0)
live=987654
fake.frame(30)
fake.press("PAGEDOWN") fake.frame(5)
assert(live==987654)
live=-1
fake.press("PAGEDOWN") fake.frame(80)
fake.press("DELETE") fake.frame(5)
click("Custom colours")
click("Check and open")
local read=fake.mod_vh.timecycle_var
local sample=0
fake.mod_vh.timecycle_var=function(k)
 sample=sample+1
 if sample>=8 and sample<=80 and sample%4==0 then return .25 end
 return read(k)
end
fake.frame(130)
label("Unstable")
fake.frame(90)
assert(live>=0)
click("Enable Aurora")
fake.frame(120)
label("glow #24F5A2")
capture("aurora",fake.draws)
click("Violet")
fake.frame(80)
label("glow #AE62FF")
click("Done")
assert(held()==4 and live==0x5220)
fake.reload() fake.frame(150)
assert(held()==4 and live==0x5220 and config().polarColour=="AE62FF")
answer("CLOCK::GET_CLOCK_HOURS",12)
fake.frame(4)
assert(held()==0 and live==0x5220)
answer("CLOCK::GET_CLOCK_HOURS",23)
sample=0
fake.mod_vh.timecycle_var=function(k)
 if k=="sky_air_glow_intensity" then
  sample=sample+1
  if sample%4==0 then return .25 end
 end
 return read(k)
end
fake.frame(125)
assert(held()==0 and live==0x5220)
fake.press("DELETE") fake.frame(5)
label("Teal sky only / glow unstable")
fake.mod_vh.timecycle_var=read
click("Jade")
fake.frame(90)
label("glow #24F5A2")
click("Done")
fake.press("PAGEDOWN") fake.frame(5)
assert(held()==0 and live==-1)
local submit=fake.natives["GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER"]
fake.natives["GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER"]=function() end
fake.press("PAGEUP") fake.frame(180)
fake.press("DELETE") fake.frame(5)
label("No change")
fake.natives["GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER"]=submit
click("Choose a scene")
click("Cloud shadows")
fake.frame(80)
label("Active / Cloud shadows")
click("Done")
fake.press("PAGEDOWN") fake.frame(5)
assert(live==-1 and held()==0)
local scheduled
fake.natives["GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER"]=function(id) scheduled=id&0xffff end
local old=writes
fake.press("PAGEUP") fake.frame(65)
assert(scheduled and live==-1 and writes==old)
live=scheduled
fake.frame(120)
assert(writes==old+1)
answer("INTERIOR::GET_INTERIOR_FROM_ENTITY",1)
fake.frame(3)
assert(live==-1)
answer("INTERIOR::GET_INTERIOR_FROM_ENTITY",0)
fake.natives["GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER"]=submit
fake.frame(100)
assert(live>=0)
fake.mod_vh.timecycle_var=read
fake.press("DELETE") fake.frame(5)
click("Custom colours")
click("Check and open")
fake.frame(180)
fake.mod_vh.timecycle_var=function() return -100 end
fake.frame(12)
label("Signal lost")
click("Done")
fake.frame(100)
assert(held()==0 and live>=0)
fake.natives["GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER"]=function(id,duration)
 if id~=0x4DE35220 then submit(id,duration) end
end
fake.mod_vh.timecycle_var=read
fake.select("Borealis","Enable Aurora")
fake.frame(270)
assert(live==0x4246 and held()==4)
fake.press("DELETE") fake.frame(5)
label("Starlight / glow")
click("Done")
fake.select("Game scenes","Starlight") fake.frame(180)
assert(live==0x4246 and held()==0)
fake.press("PAGEDOWN") fake.frame(5)
assert(live==-1 and held()==0)
print("SDK passed: D-pad, persistent scenes, custom check, editor, wet roads, saves, conflict and flicker protection")
""")
