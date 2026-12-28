local render = require("sky")
local scenes = {
    -- name, curtain, crest, dust, core, cloud, aurora, band, spiral, stars, cover
    {"Polar Lights", "37FFC3","9064FF","536BEF","FFBCEC","536993",100,14,0,84,8},
    {"Andromeda", "69FFD6","BE80FF","667AFF","FFD69A","484677",0,10,100,95,4},
    {"Milky Way", "84FFFF","AA7BFF","7572EE","FFCFAC","666E91",0,100,0,100,9},
    {"Rose Nebula", "FF488F","AC4BFF","DA3FA2","FFD2CB","7B456A",53,76,60,85,19},
    {"Glacial Storm", "45C9FF","ACF3FF","226CDA","ACEDFF","6387AB",85,0,0,42,78},
    {"Solar Flare", "FF962F","EC3859","A42F48","FFE99E","944E52",75,50,36,65,26},
    {"Cirrus", "59FFD4","AD94FF","6387BA","FFF9E2","C7D8EB",0,0,0,0,62},
}
local days={"Trade Winds","Porcelain","Thunderheads","Clear Air","Custom"}
local dayColors={"ACC8E5","E9F6FF","647497","C6E9FF"}
local dayLevels={44,66,90,0}
local keys={"low","high","dust","core","cloud","aurora","band","spiral","stars","cover"}
local cfg={enabled=true,night=true,indoors=true,speed=100,az=0,cut=10,quality=2,native=false,day=1,dayCover=44,dayTint="ACC8E5",twilight=85,cycle=1}
local saved=vh.store.get("sky",{})
if type(saved)~="table" then saved={} end
local function apply(i)
    cfg.scene=i
    for k,name in ipairs(keys) do cfg[name]=scenes[i][k+1] end
end
apply(1)
local function hex(s) return type(s)=="string" and s:match("^%x%x%x%x%x%x$") end
for k,v in pairs(cfg) do
    local x=saved[k]
    if type(x)==type(v) and (type(v)=="boolean" or hex(x) or
        (type(v)=="number" and math.tointeger(x) and x>=0 and x<=360)) then cfg[k]=x end
end
if not scenes[cfg.scene] then cfg.scene=1 end
cfg.day=math.max(1,math.min(#days,cfg.day))
cfg.cycle=math.max(1,math.min(3,cfg.cycle))
if saved.cycle==nil and saved.night==false then cfg.cycle=3 end
cfg.night=nil
local home,colors,motion = vh.page("Borealis"),vh.page("Light and colour"),vh.page("Sky controls")
local daylight=vh.page("Day and night")
local function persist() vh.store.set("sky",cfg) end
local function toggle(page,k,label)
    page:toggle(label,cfg[k],function(x) cfg[k]=x persist() end)
end
local function range(page,k,label,limit,step,suffix)
    local choices={}
    for i=0,limit,step do choices[#choices+1]=i..(suffix or "%") end
    cfg[k]=math.min(limit,cfg[k]//step*step)
    page:choice(label,choices,cfg[k]//step+1,function(i) cfg[k]=(i-1)*step persist() end)
end
local names={}
for i,s in ipairs(scenes) do names[i]=s[1] end
local function build()
    home:clear() colors:clear() motion:clear()
    toggle(home,"enabled","Sky effects")
    home:choice("Night scene",names,cfg.scene,function(i) apply(i) build() persist() end)
    home:link("Day and night",daylight)
    home:action("Check sky status",function()
        local h=vh.native("CLOCK::GET_CLOCK_HOURS")
        local m=vh.native("CLOCK::GET_CLOCK_MINUTES")
        local night=render.lighting(h+m/60,cfg.cycle)
        local w,height=vh.screen()
        local msg=string.format("ViceHook %s | %02d:%02d | %d%% night | %dx%d",
            vh.version(),h,m,math.floor(night*100+.5),w or 0,height or 0)
        vh.notify(cfg.enabled and msg or "Borealis disabled")
    end)
    daylight:clear()
    daylight:choice("Lighting",{"Game clock","Always day","Always night"},cfg.cycle,function(i)
        cfg.cycle=i persist()
    end)
    daylight:choice("Day scene",days,cfg.day,function(i)
        cfg.day=i
        if dayColors[i] then cfg.dayTint=dayColors[i] cfg.dayCover=dayLevels[i] end
        build() persist()
    end)
    daylight:action("Day clouds   #"..cfg.dayTint,function()
        vh.ask_text("Day RGB hex",cfg.dayTint,function(s)
            if not hex(s) then vh.notify("Enter six hex digits") return end
            cfg.dayTint=s:upper() cfg.day=#days build() persist()
        end)
    end)
    range(daylight,"dayCover","Day coverage",100,1)
    range(daylight,"twilight","Sunrise and sunset",100,1)
    daylight:info("Dawn 04:30 - 07:00")
    daylight:info("Dusk 17:00 - 19:30")
    home:link("Light and colour",colors)
    home:link("Motion, horizon and quality",motion)
    range(home,"cover","Night coverage",100,1)
    toggle(home,"native","Also request game cloud coverage")
    home:action("Check game cloud support",function() vh.notify(render.status()) end)
    home:action("Reset scene colours and levels",function() apply(cfg.scene) build() persist() end)
    home:info("Page Up  /  Next night scene")
    home:info("Page Down  /  Toggle effects")
    for i,label in ipairs({"Curtain","Upper glow","Nebula","Galactic centre","Clouds"}) do
        local k=keys[i]
        colors:action(label.."   #"..cfg[k],function()
            vh.ask_text(label.." RGB hex",cfg[k],function(s)
                if not hex(s) then vh.notify("Use six hex digits, e.g. 45FFCB") return end
                cfg[k]=s:upper() build() persist()
            end)
        end)
    end
    for i,label in ipairs({"Aurora","Milky Way","Spiral galaxies","Stars"}) do
        range(colors,keys[i+5],label,100,1)
    end
    range(motion,"speed","Motion speed",200,5)
    range(motion,"az","Rotate sky",355,5," deg")
    range(motion,"cut","Horizon clearance",40,1," deg")
    cfg.quality=math.max(1,math.min(3,cfg.quality))
    motion:choice("Detail",{"Light","High","Ultra"},cfg.quality,function(i) cfg.quality=i persist() end)
    toggle(motion,"indoors","Hide in interiors")
end
build()
vh.hotkey("PAGEUP",function()
    apply(cfg.scene%#scenes+1) build() persist() vh.notify("Borealis / "..names[cfg.scene])
end)
vh.hotkey("PAGEDOWN",function()
    cfg.enabled=not cfg.enabled build() persist() vh.notify(cfg.enabled and "Borealis on" or "Borealis off")
end)
vh.on_frame(function() render.frame(cfg) end)
vh.on_unload(render.release)
