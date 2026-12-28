-- Only the game's timecycle renderer draws the sky. No camera or screen-space path.
local M={}
local sin,abs,exp=math.sin,math.abs,math.exp
local function mix(a,b,t) return a+(b-a)*t end
local function smooth(t)
    t=math.min(1,math.max(0,t))
    return t*t*(3-2*t)
end
function M.lighting(hour,mode)
    if mode==2 then return 0,0 end
    if mode==3 then return 1,0 end
    local night=smooth((abs(hour-12)-5)/2.5)
    return night,4*night*(1-night)
end

-- Probe exact field names at runtime. An absent channel disables its whole RGB group.
local groups={}
local function field(category,key,colour)
    local names=colour and {key.."_r",key.."_g",key.."_b"} or {key}
    groups[#groups+1]={category=category,key=key,names=names}
end
field("scattering","sky_new_ray_scattering_col",true)
field("scattering","sky_new_mie_scattering_col",true)
field("airglow","sky_air_glow_base_color",true)
field("airglow","sky_air_glow_intensity")
field("starlight","sky_stars_sparse_intensity_mult")
field("starlight","sky_stars_dense_intensity_mult")
field("starlight","sky_stars_cloud_intensity_mult")
field("starlight","sky_stars_constellations_intensity_mult")
field("moonlight","sky_moon_col",true)
field("clouds","local_atmosphere_cloud_cirrus_density_x")
field("clouds","local_atmosphere_cloud_cirrus_density_y")
field("clouds","local_atmosphere_sky_col",true)
field("clouds","local_atmosphere_direct_light_color",true)

local function finite(x) return type(x)=="number" and abs(x)<math.huge end
local function release(g)
    if g.last then
        for _,name in ipairs(g.names) do vh.timecycle_var_clear(name) end
        g.last=nil
    end
end
local due,previous,phase=0,nil,0
local status="Waiting for an outdoor game frame"
function M.release()
    for _,g in ipairs(groups) do release(g) end
    previous,due=nil,0
    status="Released all sky controls"
end
function M.status() return status end
function M.details()
    local lines={}
    for _,g in ipairs(groups) do
        local label=g.last and "held" or (g.ready==false and "unavailable" or "idle")
        lines[#lines+1]=g.key.." = "..label
    end
    return table.concat(lines," | ")
end
function M.refresh()
    due=0
    for _,g in ipairs(groups) do g.retry=nil end
end
local function apply(g,target,now,factor)
    if not target then release(g) return 0 end
    if g.retry and now<g.retry then return 0 end
    if not g.last then
        local current={}
        for i,name in ipairs(g.names) do
            current[i]=vh.timecycle_var(name)
            if not finite(current[i]) then
                g.ready=false
                g.retry=now+5000
                return 0
            end
        end
        g.ready,g.retry,g.last=true,nil,{}
        g.start=current
    end
    for i,name in ipairs(g.names) do
        local old=g.last[i]
        local value=mix(old or g.start[i],target[i],factor)
        if abs(value-target[i])<.0005 then value=target[i] end
        if not old or abs(value-old)>.0001 or (value==target[i] and old~=value) then
            if not vh.timecycle_var_set(name,value) then
                release(g)
                g.ready,g.retry=false,now+5000
                return 0
            end
            g.last[i]=value
        end
    end
    return #g.names
end

local function rgb(hex)
    local x=tonumber(hex,16)
    return {(x>>16)/255,((x>>8)&255)/255,(x&255)/255}
end
local function blend(a,b,t)
    return {mix(a[1],b[1],t),mix(a[2],b[2],t),mix(a[3],b[3],t)}
end
-- Layer independent light sources. Keep the sky dark enough to see the dense stars.
function M.targets(c,hour,t)
    local n,dusk=M.lighting(hour,c.cycle)
    local twilight=dusk*c.twilight*.01
    local wave=.5+.32*sin(t)+.18*sin(2.37*t+.4)
    local pulse=.88+.08*sin(t*1.71)+.04*sin(t*.68)
    local glow=blend(rgb(c.low),rgb(c.high),wave)
    local horizon=hour<12 and rgb("FFD1B7") or rgb("FFAC86")
    local veil=blend(rgb(c.dayTint),rgb(c.cloud),n)
    local cirrus=mix(c.dayCover,c.cover,n)*.01
    local stars=n*c.stars*.01
    local band=n*c.band*.01
    local out={
        sky_new_ray_scattering_col=blend(blend(rgb(c.ray),rgb("1F4FAA"),n),rgb("46499A"),twilight*.6),
        sky_new_mie_scattering_col=blend(rgb("939393"),horizon,twilight*.72),
        local_atmosphere_cloud_cirrus_density_x={.20*cirrus},
        local_atmosphere_cloud_cirrus_density_y={.30*cirrus},
        local_atmosphere_sky_col=blend(veil,glow,c.airglow and n*c.glow*.005 or 0),
        local_atmosphere_direct_light_color=blend(blend(rgb("FFFCF7"),rgb(c.moon),n*.55),horizon,twilight),
    }
    if n>0 then
        out.sky_air_glow_base_color=glow
        out.sky_air_glow_intensity={.0048*c.glow*n*pulse}
        out.sky_moon_col=blend(rgb("FFFFFF"),rgb(c.moon),n)
        out.sky_stars_sparse_intensity_mult={mix(1,.14,n)+stars*1.55}
        out.sky_stars_dense_intensity_mult={mix(1,0,n)+stars*1.80}
        out.sky_stars_cloud_intensity_mult={mix(.33,0,n)+band*2.35}
        out.sky_stars_constellations_intensity_mult={mix(1,0,n)+stars*1.20}
    end
    return out,n
end

function M.frame(c)
    local now=vh.ticks()
    if now<due then return end
    due=now+100
    if not c.enabled then return end
    local ped=vh.native("PLAYER::PLAYER_PED_ID")
    if not ped or vh.native("CAM::IS_SCREEN_FADED_OUT") or
        (c.indoors and vh.native("INTERIOR::GET_INTERIOR_FROM_ENTITY",ped)~=0) then
        if previous then M.release() end
        due=now+250
        status="Paused during fade, loading or interior"
        return
    end
    local h=vh.native("CLOCK::GET_CLOCK_HOURS")
    local m=vh.native("CLOCK::GET_CLOCK_MINUTES")
    local dt=previous and math.min(.5,(now-previous)*.001) or .1
    previous=now
    phase=phase+dt*c.speed*.0024
    local values,night=M.targets(c,h+m/60,phase)
    local total,unavailable=0,0
    local factor=1-exp(-dt*2.6)
    for _,g in ipairs(groups) do
        local target=c[g.category] and values[g.key]
        total=total+apply(g,target,now,factor)
        if target and g.ready==false then unavailable=unavailable+#g.names end
    end
    status=string.format("%02d:%02d | %d%% night | %d held | %d unavailable",h,m,night*100//1,total,unavailable)
end
return M
