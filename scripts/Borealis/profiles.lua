-- Hex entries are normalized timecycle coefficients, not pixel colours.
local P = {}
P.days = {
    -- Rayleigh tint, fill, cirrus, sky depth, halo focus, cloud contrast
    {"Trade Winds",  "2058EC","E8F3FF",44,66,76,54},
    {"Porcelain",    "325BB6","FFF6EF",66,31,46,30},
    {"Thunderheads", "344E88","ABBACC",90,53,33,88},
    {"Clear Air",    "184EEF","DBECFF",0,81,82,48},
    {"Lagoon",       "137CDB","C8F6EF",28,72,85,57},
    {"Apricot Haze", "3A619D","FFE4C7",52,36,24,38},
}
-- Dawn rim, dusk rim, afterglow, upper atmosphere.
P.twilights = {
    {"Coastline",    "FFCA93","FF793D","CF6097","493BA4"},
    {"Lavender",     "F6B3C6","FF95AD","9C72D9","392470"},
    {"Copper Dust",  "FFD271","FF652F","CD435A","422673"},
    {"Arctic Ice",   "91ECE9","FAB1B9","657FF0","183986"},
}
P.nights = {
    -- Airglow A/B, cloud fill, moon, glow, stars, band, cirrus, speed,
    -- moonlight, apparent moon size, dense star bias, cloud contrast
    {"Polar Lights",  "21E1AB","765AE8","66B8BF","CAF7FF",65,76,45,24,75,34,47,55,58},
    {"Andromeda",     "2F42BF","745BE8","766DB9","FFE3CA",34,95,95,12,20,19,38,82,70},
    {"Milky Way",     "123459","285794","67779C","D7DAF7",18,100,100,4,0,5,26,96,74},
    {"Rose Nebula",   "DA447A","7E31BC","C780AF","FFD0D6",57,83,80,32,45,33,55,75,47},
    {"Glacial Storm", "1888CE","66E2ED","88A9DF","B4ECFF",50,43,30,85,64,56,64,37,86},
    {"Solar Flare",   "ED6932","BF3154","E69773","FFCA85",51,55,56,41,37,48,62,44,74},
    {"Moonlit Bay",   "1747A1","2D5FBE","A3BDE8","FFFAEA",27,62,34,46,12,90,88,22,59},
    {"Jade Eclipse",  "00E7A1","066BA0","468F94","B4FFE4",59,78,68,14,46,15,74,67,82},
    {"Blood Moon",    "812345","D85E32","A45763","FF7343",25,51,19,33,11,74,100,20,90},
    {"Deep Field",    "091844","282462","415281","B7C8FF",9,96,100,0,0,0,10,100,80},
}
function P.twilight(c,i)
    local p=P.twilights[i]
    c.twilightId,c.dawn,c.dusk,c.after,c.upper=i,p[2],p[3],p[4],p[5]
end
local function day(c,i)
    local p=P.days[i]
    c.day,c.ray,c.dayTint,c.dayCover=i,p[2],p[3],p[4]
    c.depth,c.focus,c.dayContrast=p[5],p[6],p[7]
end
local function night(c,i)
    local p=P.nights[i]
    c.scene,c.low,c.high,c.cloud,c.moon=i,p[2],p[3],p[4],p[5]
    c.glow,c.stars,c.band,c.cover,c.speed=p[6],p[7],p[8],p[9],p[10]
    c.moonPower,c.moonSize,c.dense,c.nightContrast=p[11],p[12],p[13],p[14]
end
P.day,P.night=day,night

function P.hex(v)
    return type(v)=="string" and v:match("^%x%x%x%x%x%x$")~=nil
end
local function index(v,limit)
    return type(v)=="number" and math.tointeger(v) and v>=1 and v<=limit and v or 1
end
function P.load(saved)
    if saved==nil then
        saved=vh.store.get("atmosphere",nil)
        if type(saved)~="table" then saved=vh.store.get("sky",{}) end
    end
    if type(saved)~="table" then saved={} end
    local c={look=index(saved.look,10),auto=saved.look==nil,
        sun=index(saved.sun or 4,10),dark=index(saved.dark or 8,10),strength=80,
        polarColour="24F5A2",polarGlow=true,shade=false,shadeDepth=65,bounce=50,rt=false,city=60,ssr=false,reflections=true,reflect=52,tint=72,steady=true,enabled=true,cycle=index(saved.cycle,3),twilight=72,clouds=true,
        moonlight=true,scattering=true,starlight=true,airglow=true,indoors=true}
    P.twilight(c,index(saved.twilightId,#P.twilights))
    day(c,index(saved.day,#P.days))
    night(c,index(saved.scene,#P.nights))
    for k,v in pairs(c) do
        local x=saved[k]
        if type(v)=="boolean" and type(x)=="boolean" then c[k]=x
        elseif type(v)=="string" and P.hex(x) then c[k]=x:upper()
        elseif type(v)=="number" and type(x)=="number" and math.tointeger(x)
            and k~="sun" and k~="dark" and k~="look" and k~="scene" and k~="day" and k~="cycle" and k~="twilightId" then
            c[k]=math.max(0,math.min(100,x))
        end
    end
    return c
end
return P
