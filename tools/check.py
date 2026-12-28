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
for i=1,#P.nights do
    P.night(c,i)
    for j=1,#P.days do
        P.day(c,j)
        for minute=0,1439 do
            local values=sky.targets(c,minute/60,minute*.01)
            for _,list in pairs(values) do
                for _,value in ipairs(list) do assert(value>=0 and value<3) end
            end
        end
    end
end
print("Checked 40,320 minute / palette combinations")
P.night(c,1)
tick(100)
assert(held.sky_air_glow_intensity)
local count=writeCount
for i=1,99 do tick(1) end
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
tick(100)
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
    assert len(used)==25 and used<=known,used-known
    print("25/25 names present in public metadata")
