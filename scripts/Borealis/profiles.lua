-- Hex entries are normalized timecycle coefficients, not pixel colours.
local P = {}
P.days = {
    -- name, Rayleigh scattering, cloud light, cirrus percent
    {"Trade Winds",  "2058EC", "E8F3FF", 44},
    {"Porcelain",    "325BB6", "FFF6EF", 66},
    {"Thunderheads", "344E88", "ABBACC", 90},
    {"Clear Air",    "184EEF", "DBECFF", 0},
}
P.nights = {
    -- name, low and high airglow, cloud light, moon tint, glow, stars, star cloud, cirrus, motion
    {"Polar Lights",  "21E1AB","765AE8","66B8BF","CAF7FF",65,76,45,24,75},
    {"Andromeda",     "2F42BF","745BE8","766DB9","FFE3CA",34,95,95,12,20},
    {"Milky Way",     "123459","285794","67779C","D7DAF7",18,100,100,4,0},
    {"Rose Nebula",   "DA447A","7E31BC","C780AF","FFD0D6",57,83,80,32,45},
    {"Glacial Storm", "1888CE","66E2ED","88A9DF","B4ECFF",50,43,30,85,64},
    {"Solar Flare",   "ED6932","BF3154","E69773","FFCA85",51,55,56,41,37},
    {"Moonlit Bay",   "1747A1","2D5FBE","A3BDE8","FFFAEA",27,62,34,46,12},
}
local function day(c,i)
    local p=P.days[i]
    c.day,c.ray,c.dayTint,c.dayCover=i,p[2],p[3],p[4]
end
local function night(c,i)
    local p=P.nights[i]
    c.scene,c.low,c.high,c.cloud,c.moon=i,p[2],p[3],p[4],p[5]
    c.glow,c.stars,c.band,c.cover,c.speed=p[6],p[7],p[8],p[9],p[10]
end
P.day,P.night=day,night

function P.hex(v)
    return type(v)=="string" and v:match("^%x%x%x%x%x%x$")~=nil
end
local function index(v,limit)
    return type(v)=="number" and math.tointeger(v) and v>=1 and v<=limit and v or 1
end
function P.load()
    local saved=vh.store.get("atmosphere",nil)
    local legacy=type(saved)~="table"
    if legacy then saved=vh.store.get("sky",{}) end
    if type(saved)~="table" then saved={} end
    local c={enabled=true,cycle=index(saved.cycle,3),twilight=72,clouds=true,
        moonlight=true,scattering=true,starlight=true,airglow=true,indoors=true}
    day(c,index(saved.day,#P.days))
    night(c,index(saved.scene,#P.nights))
    for k,v in pairs(c) do
        local x=saved[k]
        if type(v)=="boolean" and type(x)=="boolean" then c[k]=x
        elseif type(v)=="string" and P.hex(x) then c[k]=x:upper()
        elseif type(v)=="number" and type(x)=="number" and math.tointeger(x)
            and k~="scene" and k~="day" and k~="cycle" then
            c[k]=math.max(0,math.min(100,x))
        end
    end
    return c
end
return P
