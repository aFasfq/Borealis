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

field("scattering","sky_new_ray_scattering_intensity")
field("scattering","sky_new_mie_phase_eccentricity")
field("scattering","sky_new_ozo_extinction_intensity")
field("clouds","local_atmosphere_sky_intensity")
field("clouds","local_atmosphere_cloud_multi_scatter_radiance_scale")
field("moonlight","sky_scattering_moon_illuminance")
field("moonlight","sky_moon_disc_size")
field("scattering","sky_scattering_sky_col",true)
field("shade","local_atmosphere_cloud_shadow_alpha")
field("shade","local_atmosphere_cloud_shadow_alpha_scattering")
field("shade","indirect_light_multibounce_multiplier")
field("rt","indirect_light_pollution_rt_bounce_multiplier")
field("ssr","reflection_ssr_opaque_enabled")
field("reflections","reflection_tweak_directional")
field("reflections","indirect_light_sky_multiplier")
field("reflections","ambient_sky_color_mult",true)
field("wet","maximum_wetness")
field("wet","minimum_wetness")
field("wet","puddle_detect_disabled")

local function finite(x) return type(x)=="number" and abs(x)<math.huge end
local function release(g)
    if g.last then
        for _,name in ipairs(g.names) do vh.timecycle_var_clear(name) end
        g.last=nil
    end
end
local due,previous,phase=0,nil,0
local blockedAt,readyAt
local wetUntil,reportAt,reason=0,nil,nil
local activeNight=0
function M.night() return activeNight end
function M.wetSeconds() return math.max(0,math.ceil((wetUntil-vh.ticks())/1000)) end
function M.wetPreview(on)
    wetUntil=on and vh.ticks()+60000 or 0
    due=0
end
function M.report(label)
    reportAt,reason=vh.ticks()+1350,label
end
local status="Waiting for an outdoor game frame"
function M.release()
    for _,g in ipairs(groups) do release(g) end
    previous,due=nil,0
    blockedAt,readyAt=nil,nil
    wetUntil=0
    status="Released all sky controls"
end
function M.status() return status end
-- Compare last applied values before writing the next frame.
function M.sample()
    local count,matched=0,0
    for _,g in ipairs(groups) do
        if g.last then
            for i,name in ipairs(g.names) do
                local x=vh.timecycle_var(name)
                count=count+1
                if finite(x) and abs(x-g.last[i])<.04 then matched=matched+1 end
            end
        end
    end
    return count,matched
end
function M.cityStatus()
    for _,g in ipairs(groups) do
        if g.category=="rt" then
            if g.last then return "City bounce field applied" end
            if g.ready==false then return "No usable city bounce value" end
            return "Idle / night only, 50 is neutral"
        end
    end
end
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
        local goal=target[i]
        -- Preserve the renderer's initial city-light scale. Never create RT light from zero.
        if g.category=="rt" then
            if g.start[i]<=0 then g.last=nil g.ready=false g.retry=now+5000 return 0 end
            goal=g.start[i]*goal
        end
        local value=mix(old or g.start[i],goal,factor)
        if abs(value-goal)<.0005 then value=goal end
        if not old or abs(value-old)>.0001 or (value==goal and old~=value) then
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
-- Follow the shorter hue arc. In particular, green to violet passes through
-- cyan instead of losing saturation halfway through the drift.
local function hsv(v)
    local r,g,b=v[1],v[2],v[3]
    local hi=math.max(r,g,b)
    local d=hi-math.min(r,g,b)
    if d==0 then return 0,0,hi end
    local h
    if hi==r then h=(g-b)/d
    elseif hi==g then h=2+(b-r)/d
    else h=4+(r-g)/d end
    return h%6,d/hi,hi
end
local function arc(a,b,t)
    local h1,s1,v1=hsv(a)
    local h2,s2,v2=hsv(b)
    if s1==0 then h1=h2 elseif s2==0 then h2=h1 end
    local h=h1+((h2-h1+3)%6-3)*t
    local s,v=mix(s1,s2,t),mix(v1,v2,t)
    local function channel(offset)
        local k=(offset+h)%6
        return v*(1-s*math.max(0,math.min(k,4-k,1)))
    end
    return {channel(5),channel(3),channel(1)}
end

local previewHours={night=0,day=12,dawn=5.75,dusk=18.25}
function M.targets(c,hour,t,preview)
    local fixed=previewHours[preview]
    hour=fixed or hour
    local n,transition=M.lighting(hour,fixed and 1 or c.cycle)
    -- Golden rims peak on the daylight side. Violet fill peaks later at dusk,
    -- earlier at dawn. Both weights reach zero at the endpoints.
    local amount=c.twilight*.01
    local gold=transition*(1-n)*1.6875*amount
    local blue=transition*n*1.6875*amount
    local rim=rgb(hour<12 and c.dawn or c.dusk)
    local after=rgb(c.after)
    local wave=.5+.36*sin(t)+.14*sin(2.37*t+.4)
    local pulse=.85+.1*sin(t*1.71)+.05*sin(t*.68)
    -- A fixed hue and energy in Steady mode, even if a legacy save has nonzero speed.
    if c.steady then wave,pulse=.22,.88 end
    local glow=arc(rgb(c.low),rgb(c.high),wave)
    local tint=c.tint*.01
    local chroma=c.airglow and n*tint or 0
    -- Let clear moonlight cool the fill. A brighter aurora brings its colour
    -- back into the haze and water, while overcast skies mute the response.
    local cover=c.clouds and not c.steady and mix(c.dayCover,c.cover,n)*.01 or 0
    local lunar=c.moonlight and not c.steady and rgb(c.moon) or rgb("C3D5FF")
    local glowWeight=c.airglow and c.glow*.01*tint or 0
    local catch=blend(rgb(c.ray),blend(lunar,glow,glowWeight),n)
    local reflected=blend(blend(catch,rim,gold),after,blue*.62)
    local skyTint=blend(rgb("626262"),glow,chroma*.58*c.glow*.01)
    local veil=blend(rgb(c.dayTint),rgb(c.cloud),n)
    local cirrus=mix(c.dayCover,c.cover,n)*.01
    local clarity=1-cover*.44
    local contrast=mix(c.dayContrast,c.nightContrast,n)*.01
    local moon=c.moonlight and rgb(c.moon) or rgb("EAEFFF")
    local edge=blend(rgb("FFFCF7"),moon,n*.74)
    local halo=blend(rgb("939393"),rim,gold*.85)
    local upper=blend(blend(rgb(c.ray),rgb("1C419C"),n),glow,chroma*.54)
    local out={
        sky_new_ray_scattering_col=blend(upper,rgb(c.upper),blue*.88),
        sky_new_ray_scattering_intensity={mix(.98-.0035*c.depth,.86,n)},
        sky_new_mie_scattering_col=blend(halo,after,blue*.57),
        sky_new_mie_phase_eccentricity={mix(.42+.0038*c.focus,.63,n)},
        sky_new_ozo_extinction_intensity={1+blue*1.1},
        local_atmosphere_cloud_cirrus_density_x={.20*cirrus},
        local_atmosphere_cloud_cirrus_density_y={.30*cirrus},
        local_atmosphere_sky_col=blend(blend(veil,glow,c.airglow and n*c.glow*.005 or 0),after,blue*.44),
        local_atmosphere_direct_light_color=blend(blend(edge,rim,gold),after,blue*.63),
        local_atmosphere_sky_intensity={1.16-.44*contrast},
        local_atmosphere_cloud_multi_scatter_radiance_scale={1.15-.40*contrast},
    }
    if n>0 then
        local dark=smooth((n-.15)/.85)
        local bias=c.dense*.01
        local stars=c.stars*.01
        out.sky_air_glow_base_color=glow
        out.sky_air_glow_intensity={.008*c.glow*dark*pulse}
        out.sky_moon_col=blend(rgb("FFFFFF"),moon,n)
        out.sky_scattering_moon_illuminance={mix(.3,.20+.007*c.moonPower,n)}
        out.sky_moon_disc_size={mix(1,.70+.008*c.moonSize,n)}
        out.sky_stars_sparse_intensity_mult={mix(1,stars*(1.94-.88*bias)*clarity,dark)}
        out.sky_stars_dense_intensity_mult={mix(1,stars*(.74+1.91*bias)*clarity,dark)}
        out.sky_stars_cloud_intensity_mult={mix(.33,c.band*.026*clarity*clarity,dark*dark)}
        out.sky_stars_constellations_intensity_mult={mix(1,stars*(1.53-.45*bias)*clarity,dark)}
    end
    if c.steady then
        -- Leave volumetric clouds, lunar lighting and atmospheric density to the engine.
        -- During the night hold only the star field and a constant airglow.
        for key in pairs(out) do
            if not (key:find("^sky_stars_") or key:find("^sky_air_glow_")
                or key=="sky_new_ray_scattering_col" or (n<1 and key=="sky_new_mie_scattering_col")) then
                out[key]=nil
            end
        end
    end
    if chroma>0 then out.sky_scattering_sky_col=skyTint end
    if c.shade then
        local cloud=c.clouds and not c.steady and cirrus or .5
        local shade=c.shadeDepth*.01*(.65+.35*cloud)*(1-.55*n)
        out.local_atmosphere_cloud_shadow_alpha={shade}
        out.local_atmosphere_cloud_shadow_alpha_scattering={shade*.92}
        out.indirect_light_multibounce_multiplier={.75+.005*c.bounce+.08*shade}
    end
    if c.rt and n>0 and c.city~=50 then
        out.indirect_light_pollution_rt_bounce_multiplier={1+n*(c.city-50)*.005}
    end
    -- These act on existing reflective surfaces. Wetness is a separate, timed opt-in.
    if c.reflections then
        local strength=c.reflect*.01
        if c.ssr then out.reflection_ssr_opaque_enabled={1} end
        out.reflection_tweak_directional={.55+.45*strength}
        out.indirect_light_sky_multiplier={1+strength*clarity*mix(.48,.16+.28*glowWeight,n)}
        out.ambient_sky_color_mult=blend({1,1,1},reflected,strength*.42)
    end
    if wetUntil>0 and vh.ticks()<wetUntil then
        out.maximum_wetness={1}
        out.minimum_wetness={.85}
        out.puddle_detect_disabled={0}
    end
    return out,n
end

function M.frame(c,preview)
    local now=vh.ticks()
    if reportAt and now>=reportAt then
        reportAt=nil
        local read,matched,detail=0,0,{}
        for _,g in ipairs(groups) do
            if g.last then
                for i,name in ipairs(g.names) do
                    local actual=vh.timecycle_var(name)
                    read=read+1
                    if finite(actual) and abs(actual-g.last[i])<.025 then
                        matched=matched+1
                    else detail[#detail+1]=name end
                end
            end
        end
        vh.log(string.format("Borealis %s | %s | readback %d/%d | %s",
            reason,status,matched,read,table.concat(detail,", ")))
    end
    if now<due then return end
    due=now+33
    if not c.enabled then return end
    local ped=vh.native("PLAYER::PLAYER_PED_ID")
    if not ped or vh.native("CAM::IS_SCREEN_FADED_OUT") or
        (c.indoors and vh.native("INTERIOR::GET_INTERIOR_FROM_ENTITY",ped)~=0) then
        readyAt=nil
        blockedAt=blockedAt or now
        if previous and now-blockedAt>=500 then M.release() end
        if not previous then status="Paused during fade, loading or interior" end
        return
    end
    blockedAt=nil
    if not previous then
        readyAt=readyAt or now
        if now-readyAt<450 then return end
    end
    local h=vh.native("CLOCK::GET_CLOCK_HOURS")
    local m=vh.native("CLOCK::GET_CLOCK_MINUTES")
    local dt=previous and math.min(.08,(now-previous)*.001) or .033
    previous=now
    if not c.steady then phase=phase+dt*c.speed*.0024 end
    local values,night=M.targets(c,h+m/60,phase,preview)
    activeNight=night
    local total,unavailable=0,0
    local factor=1-exp(-dt*5.2)
    for _,g in ipairs(groups) do
        local target=(g.category=="wet" or c[g.category]) and values[g.key]
        total=total+apply(g,target,now,g.category=="wet" and 1 or factor)
        if target and g.ready==false then unavailable=unavailable+#g.names end
    end
    status=string.format("%02d:%02d | %d%% night | %d held | %d unavailable",h,m,night*100//1,total,unavailable)
end
return M
