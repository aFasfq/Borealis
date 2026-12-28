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
        x,y=(cmd[b"x"]-.625)*1920+5,(cmd[b"y"]-.055)*1080+4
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
fake.load(folder)
fake.frame(55)
assert(held()==0)
setmetatable(fake.game_timecycle,{__index=function()return .25 end})
fake.select("Borealis","Check sky status")
fake.frame(10)
assert(held()==20)
local first=fake.item("Night scenes","Polar Lights")
local unique={}
for i,label in ipairs(fake.labels("Night scenes")) do
 if i<=10 then
  fake.select("Night scenes",label)
  fake.frame(160)
  assert(held()==20 and fake.item("Night scenes","Polar Lights")==first)
  local entries={}
  for k,v in pairs(fake.timecycle_set) do entries[#entries+1]=string.format("%d=%.3f",k,v) end
  table.sort(entries)
  local signature=table.concat(entries,",")
  assert(not unique[signature],"Duplicate output: "..label)
  unique[signature]=true
 end
end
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
click("Night scenes")
click("Jade Eclipse")
click("Lock to night")
click("Airglow A")
click("Rose")
label("#FF5393")
capture("swatches",fake.draws)
click("Undo colour")
label("Live   #00E7A1")
click("Red",.95)
fake.frame(30)
local custom=config().low
assert(custom~="00E7A1" and custom:sub(3)=="E7A1")
click("Keep colour")
click("Studio home")
click("My skies")
click("Save here")
click("Studio home")
click("Night scenes")
click("Blood Moon")
assert(config().scene==9)
click("Studio home")
click("My skies")
click("Load")
assert(config().scene==8 and config().low==custom)
click("Studio home")
click("Steady mode")
click("Night scenes")
capture("night",fake.draws)
click("Moon size",.955)
click("Studio home")
click("Day scenes")
click("Lagoon")
click("Studio home")
click("Golden hour")
click("Arctic Ice")
click("Show sunrise")
click("Studio home")
click("Reflections")
click("Try wet roads")
fake.frame(12)
label("Stop wet roads")
click("Done")
fake.frame(6)
assert(held()==44)
fake.select("Borealis","Water and wet roads")
fake.frame(5)
click("Stop wet roads")
click("Done")
fake.frame(5)
assert(held()==41)
fake.reload()
fake.frame(60)
assert(config().low==custom and config().day==5 and config().twilightId==4)
fake.press("PAGEDOWN") fake.frame(5)
assert(held()==0)
fake.press("PAGEDOWN") fake.press("PAGEUP") fake.frame(60)
assert(held()==41)
answer("INTERIOR::GET_INTERIOR_FROM_ENTITY",8)
fake.frame(12) assert(held()==41)
fake.frame(40) assert(held()==0)
answer("INTERIOR::GET_INTERIOR_FROM_ENTITY",0)
fake.frame(50) assert(held()==41)
answer("CAM::IS_SCREEN_FADED_OUT",true)
fake.frame(45) assert(held()==0)
print("SDK passed: distinct scenes, editor clicks, colours, saves, wet roads, reload, cleanup")
""")
