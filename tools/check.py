"""Regression tests with a strict Lua host. Optional argument is vi-data/timecycles.json."""
import os, sys, json
from pathlib import Path
from lupa.lua54 import LuaRuntime

metadata=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else None
os.chdir(Path(__file__).resolve().parents[1]/'scripts/Borealis')
lua=LuaRuntime(encoding=None)
lua.execute(b"""
local now,writeCount=0,0
local held,available,refused,seen={},{},{},{}
local legacy={sky={scene=4,cycle=1,dayCover=44,low="FF488F",cover=19,glow=-15}}
vh={
    store={get=function(k,fallback)return legacy[k] or fallback end},
    log=function()end,
    ticks=function() return now end,
    native=function(k)
        if k=="PLAYER::PLAYER_PED_ID" then return 1 end
        if k=="CAM::IS_SCREEN_FADED_OUT" then return false end
        if k=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return 0 end
        if k=="CLOCK::GET_CLOCK_HOURS" then return 23 end
        if k=="CLOCK::GET_CLOCK_MINUTES" then return 0 end
        error("Unexpected native "..k)
    end,
    timecycle_var=function(k)
        seen[k]=true
        if available[k]~=false then return held[k] or .2 end
    end,
    timecycle_var_set=function(k,v)
        assert(v>=0 and v<3 and available[k]~=false)
        if refused[k] then return false end
        held[k]=v
        writeCount=writeCount+1
        return true
    end,
    timecycle_var_clear=function(k) assert(k) held[k]=nil end,
}
local P=require("profiles")
local sky=require("sky")
local c=P.load()
assert(c.scene==4 and c.low=="FF488F" and c.glow==0 and c.cover==19)
local function tick(ms) now=now+ms sky.frame(c) end
assert(c.steady)
P.night(c,1)
for i=1,180 do tick(50) end
local steadyWrites=writeCount
for i=1,1800 do tick(50) end
assert(writeCount==steadyWrites,"Steady mode must settle completely")
assert(not held.sky_moon_disc_size and not held.local_atmosphere_cloud_cirrus_density_y)
assert(held.sky_scattering_sky_col_r and not held.reflection_ssr_opaque_enabled)
c.shade,c.rt,c.ssr=true,true,true
for i=1,180 do tick(50) end
assert(held.reflection_ssr_opaque_enabled==1)
assert(math.abs(held.indirect_light_pollution_rt_bounce_multiplier-.21)<.0001)
local nightShade=held.local_atmosphere_cloud_shadow_alpha
c.cycle=2
for i=1,180 do tick(50) end
assert(not held.indirect_light_pollution_rt_bounce_multiplier)
assert(held.local_atmosphere_cloud_shadow_alpha>nightShade)
c.shade,c.rt,c.cycle=false,false,1
tick(50)
assert(not held.local_atmosphere_cloud_shadow_alpha and not held.indirect_light_multibounce_multiplier)
sky.wetPreview(true)
tick(50)
assert(held.minimum_wetness==.85 and held.puddle_detect_disabled==0)
tick(60001)
assert(not held.minimum_wetness and not held.maximum_wetness and not held.puddle_detect_disabled)
c.reflections=false
tick(50)
assert(not held.reflection_ssr_opaque_enabled and not held.ambient_sky_color_mult_g)
c.reflections=true
c.cycle=3
assert(select(2,sky.targets(c,0,0,"day"))==0)
assert(select(2,sky.targets(c,0,0,"dusk"))==.5)
c.cycle=1
sky.release()
c.steady=false
local last=1
for minute=0,1440 do
    local n,w=sky.lighting(minute/60,1)
    assert(n>=0 and n<=1 and w>=0 and w<=1 and math.abs(n-last)<.011)
    if minute<=270 or minute>=1170 then assert(n==1 and w==0) end
    if minute>=420 and minute<=1020 then assert(n==0 and w==0) end
    last=n
end
assert(sky.lighting(5.75,1)==.5 and sky.lighting(18.25,1)==.5)
assert(sky.lighting(12,3)==1 and sky.lighting(0,2)==0)
local samples=0
for k=1,#P.twilights do
    P.twilight(c,k)
    for i=1,#P.nights do
        P.night(c,i)
        for j=1,#P.days do
            P.day(c,j)
            for minute=0,1439 do
                local values=sky.targets(c,minute/60,minute*.01)
                for _,list in pairs(values) do
                    for _,value in ipairs(list) do assert(value>=0 and value<3) end
                end
                samples=samples+1
            end
        end
    end
end
print("Minute / palette combinations",samples)
P.twilight(c,1)
P.day(c,1)
P.night(c,1)
local function value(h,key)
    return sky.targets(c,h,0)[key][1]
end
local rim="local_atmosphere_direct_light_color"
local ozone="sky_new_ozo_extinction_intensity"
assert(value(18,rim)>value(19,rim))
assert(value(18,ozone)<value(18.5,ozone))
assert(value(5.5,ozone)>value(6,ozone))
assert(sky.targets(c,6,0)[rim][2]>sky.targets(c,18,0)[rim][2])
local moon="sky_scattering_moon_illuminance"
local dense="sky_stars_dense_intensity_mult"
local band="sky_stars_cloud_intensity_mult"
P.night(c,7)
local light=value(0,moon)
local brightness=value(0,dense)
P.night(c,10)
assert(value(0,moon)<light and value(0,dense)>brightness)
assert(value(0,band)>2 and value(0,"local_atmosphere_cloud_cirrus_density_x")==0)
local clear=value(0,band)
c.cover=100
assert(value(0,band)<clear*.4)
c.cover=0
c.airglow=false
local unlit=value(0,"ambient_sky_color_mult")
c.low,c.high="FF0000","FF0000"
assert(value(0,"ambient_sky_color_mult")==unlit)
c.airglow=true
c.stars=0
assert(value(0,dense)==0 and value(0,"sky_stars_sparse_intensity_mult")==0)
c.low,c.high="00FF00","8000FF"
for i=0,500 do
    local v=sky.targets(c,23,i*.04).sky_air_glow_base_color
    assert(math.max(table.unpack(v))>.99 and math.min(table.unpack(v))<.001)
end
for _,colour in ipairs({"FFFFFF","000000","717171"}) do
    c.low,c.high=colour,colour
    local v=sky.targets(c,22,.3).sky_air_glow_base_color
    assert(v[1]==v[2] and v[2]==v[3])
end
print("Twilight timing, star separation, moon and airglow checks passed")
P.night(c,1)
tick(100) tick(500)
assert(held.sky_air_glow_intensity)
local count=writeCount
for i=1,32 do tick(1) end
assert(writeCount==count)
c.cycle=2
tick(100)
assert(not held.sky_air_glow_intensity and not held.sky_stars_dense_intensity_mult)
for i=1,100 do tick(100) end
count=writeCount
for i=1,50 do tick(100) end
assert(writeCount==count,"unchanged values were rewritten")
sky.release()
assert(next(held)==nil)
c.cycle=3
available.sky_moon_col_b=false
refused.sky_air_glow_base_color_g=true
tick(100) tick(500)
assert(not held.sky_moon_col_r and not held.sky_air_glow_base_color_r)
assert(held.sky_stars_dense_intensity_mult)
available.sky_moon_col_b=true
refused.sky_air_glow_base_color_g=false
tick(5100)
assert(held.sky_air_glow_base_color_r and held.sky_moon_col_r)
c.clouds=false
tick(100)
assert(not held.local_atmosphere_sky_col_r)
sky.release()
assert(not next(held))
fields=seen
print("Timing, cleanup, unavailable variables and recovery passed")
""")
if metadata:
    known={key for m in json.loads(metadata.read_text(encoding='utf-8'))['modifiers'] for key in m['sample']}
    used={k.decode() for k in lua.globals().fields}
    assert len(used)==48 and used<=known,used-known
    print("48/48 names present in public metadata")
    import re
    ids=set(re.findall(r'0x[0-9A-F]{8}',Path("engine.lua").read_text().split("local function index")[0]))
    catalog={m["hash"].upper() for m in json.loads(metadata.read_text(encoding="utf-8"))["modifiers"]}
    assert len(ids)==10 and all(k.upper() in catalog for k in ids)
    print("10/10 scene IDs in public metadata")
