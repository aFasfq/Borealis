local M={}
local sin,cos,tan,rad,pi,exp=math.sin,math.cos,math.tan,math.rad,math.pi,math.exp
local max,min,abs=math.max,math.min,math.abs
local draw,native=vh.draw,vh.native
local function smooth(x)
    x=min(1,max(0,x))
    return x*x*(3-2*x)
end

-- Index maps stay in Lua. Only rebuild premultiplied BGRA textures on a colour edit.
local masks,slots={},{}
local function texture(key,name,hex,w,h)
    local slot=slots[key] or {}
    if slot.color==hex then return slot.id end
    w,h=w or 384,h or 384
    local mask=masks[name] or assert(vh.read_file(name..".bin"),"Missing "..name)
    assert(#mask==w*h,"Wrong mask size for "..name)
    masks[name]=mask
    local rgb=tonumber(hex,16)
    local lut={}
    for a=0,255 do
        lut[string.char(a)]=string.char((rgb&255)*a//255,((rgb>>8)&255)*a//255,(rgb>>16)*a//255,a)
    end
    local data=mask:gsub(".",lut)
    slot.id=assert(vh.pixels(data,w,h,slot.id),"Cannot load "..name)
    slot.color=hex
    slots[key]=slot
    return slot.id
end

-- Deterministic world-space particles. Avoid consuming the host's random stream.
local seed=153
local function random()
    seed=(seed*48271)%2147483647
    return seed/2147483647
end
local tau=2*pi
local stars,band,arms,clouds={},{},{},{}
for i=1,2900 do
    stars[i]={random()*tau,math.asin(random()),random()^5,random()*tau}
end
local function ridge(a) return .49+.37*sin(a*2+.4)+.052*sin(5*a) end
for i=1,1900 do
    local a=random()*tau
    local offset=(random()+random()+random()-1.5)*.17
    band[i]={a,ridge(a)+offset,.045+random()^2*.35,random(),offset}
end
for i=1,550 do
    local r=random()^.81
    local angle=-3.55*math.log(.13+r)+(i%2)*pi+(random()+random()-1)*.58
    local x,y=r*cos(angle),r*sin(angle)/1.86
    arms[i]={.43*(x*.87-y*.49),.43*(x*.49+y*.87),r,random()}
end
for i=1,180 do
    clouds[i]={random()*tau,.11+random()^1.6*1.38,.18+random()*.61,random(),random()}
end

local held,last,variable
local function probe()
    if variable then return variable end
    if not vh.timecycle_var then return end
    for _,name in ipairs({"cloud_coverage","clouds_coverage","sky_cloud_coverage","sky_clouds_coverage","cloud_coverage_mult"}) do
        local v=vh.timecycle_var(name)
        if type(v)=="number" and v>=0 and v<=1 then variable=name return name end
    end
end
function M.status()
    local name=probe()
    if not name then return "No compatible game variable found. Using overlay clouds." end
    return name..(held and " active" or " detected, inactive")
end
function M.release()
    if held then vh.timecycle_var_clear(held) held,last=nil,nil end
end
local retry=0
local function gameCloud(c,now,coverage)
    if not c.native then M.release() return end
    if last==coverage or now<retry then return end
    local name=probe()
    if name and vh.timecycle_var_set(name,coverage/100) then
        held,last=name,coverage
    else
        if retry==0 then vh.notify("Game cloud control unavailable. Overlay only.") end
        retry=now+10000
    end
end

-- Use game time for colour and real time for motion, including when the clock is frozen.
function M.lighting(hour,mode)
    if mode==2 then return 0,0 end
    if mode==3 then return 1,0 end
    local night=smooth((abs(hour-12)-5)/2.5)
    return night,4*night*(1-night)
end
local time,prev=0,nil
function M.frame(c)
    local now=vh.ticks()
    time=time+min(.1,max(0,(now-(prev or now))*.001))*c.speed*.01
    prev=now
    if not c.enabled or native("CAM::IS_SCREEN_FADED_OUT") then M.release() return end
    local ped=native("PLAYER::PLAYER_PED_ID")
    if not ped or (c.indoors and native("INTERIOR::GET_INTERIOR_FROM_ENTITY",ped)~=0) then M.release() return end
    local hour=native("CLOCK::GET_CLOCK_HOURS")+native("CLOCK::GET_CLOCK_MINUTES")/60
    local night,dusk=M.lighting(hour,c.cycle)
    local warm=dusk*c.twilight*.01
    local day=1-night
    gameCloud(c,now,math.floor(c.dayCover*day+c.cover*night+.5))
    local w,h=vh.screen()
    if not h or h<=0 or w<=0 then return end
    local rot=native("CAM::GET_FINAL_RENDERED_CAM_ROT",2)
    local fov=native("CAM::GET_FINAL_RENDERED_CAM_FOV")
    if not rot or fov<=0 then return end
    if fov>pi then fov=rad(fov) end
    local pitch,roll,yaw=rot.x,rot.y,rot.z+rad(c.az)
    local focal=.5/tan(max(.18,min(fov,2.7))*.5)
    local ratio=h/w
    local cut=rad(c.cut)
    local horizon=.5+focal*tan(max(-1.55,min(1.55,pitch-cut)))
    local bottom=min(1,horizon)
    local visibility=smooth(bottom*4)*smooth(1-abs(roll)/.65)
    if visibility<.005 then return end
    local t=time
    local sp,cp,sr,cr=sin(pitch),cos(pitch),sin(roll),cos(roll)
    local function project(a,e)
        if e<=cut then return end
        local ce=cos(e)
        local x,y,z=sin(a+yaw)*ce,cos(a+yaw)*ce,sin(e)
        local d=y*cp+z*sp
        if d<.18 then return end
        local up=z*cp-y*sp
        local k=focal/d
        local u,v=.5+(x*cr-up*sr)*k*ratio,.5-(up*cr+x*sr)*k
        if u<-.5 or u>1.5 or v<-.8 or v>bottom+.48 then return end
        return u,v,k,smooth((e-cut)*6)
    end
    local function stamp(tex,u,v,sx,sy,opacity)
        sx=sx*ratio
        if v+sy*.5>horizon then sy=max(0,(horizon-v)*2) end
        if sy<=0 then return end
        if opacity>.003 and u+sx*.5>0 and u-sx*.5<1 and v+sy*.5>0 and v-sy*.5<bottom then
            draw.image(tex,u-sx*.5,v-sy*.5,sx,sy,min(1,opacity))
        end
    end
    local q=({.52,.78,1})[c.quality]
    local light=night*visibility
    local haze=1-.006*c.cover
    local dust=texture(1,"dust0",c.dust)
    local gas=texture(2,"dust1",c.core)
    local core=texture(3,"glow",c.core,96,96)
    local spark=texture(4,"flare","FFF6E6",96,96)
    local icy=texture(5,"flare","BFE3FF",96,96)
    local ray=texture(6,"ray",c.low,24,256)
    local veil=texture(7,"veil",c.high,24,256)
    local disc,nucleus
    if c.spiral>0 then
        disc=texture(8,"disc",c.dust,640,640)
        nucleus=texture(9,"nucleus",c.core,640,640)
    end
    local mist=texture(10,"glow","FF9863",96,96)
    local layers={}
    for j=0,1 do
        local id=11+j*5
        layers[j]={
            texture(id,"vapor"..j,c.cloud),texture(id+1,"rim"..j,c.core),
            texture(id+2,"vapor"..j,c.dayTint),texture(id+3,"rim"..j,"FFFBF1"),
            texture(id+4,"rim"..j,"FF9864")
        }
    end
    draw.clip(0,0,1,bottom)
    if warm>0 then
        for j=0,47 do
            local u,v,k=project(j*tau/48,cut+.16)
            if u then stamp(mist,u,v,k*.84,k*.44,warm*.18*visibility) end
        end
    end
    local function star(u,v,b,l,i)
        local size=(4+b*14)/max(800,h)*1.45
        stamp(i%3==0 and icy or spark,u,v,size,size,l*(.48+.48*b)*(.85+.15*sin(i+t*(1+b))))
    end
    if light>.005 then
        local l=c.band*.01*light*haze
        if l>0 then
            for i=1,#band*q do
                local p=band[i]
                local u,v,k,f=project(p[1],p[2])
                if u then
                    local s=k*p[3]
                    if i<420*q then
                        local lane=abs(p[5]-.022*sin(18*p[1])-.008*sin(39*p[1]))
                        local hot=p[4]>.60 and lane<.065
                        local opacity=l*f*(.15+.85*smooth(lane*54))/q
                        stamp(dust,u,v,s*1.45,s,opacity*.47)
                        if hot then stamp(gas,u,v,s*.95,s*.73,opacity*.63) end
                    else star(u,v,p[4]*.54,l*f,i) end
                end
            end
        end
        l=c.spiral*.01*light*haze
        if l>0 then
            for j=0,2 do
                local a,e=j*tau/3+.1,.52+.14*j
                local u,v,k,f=project(a,e)
                if u then
                    stamp(disc,u,v,k*.86,k*.86,l*f*.96)
                    stamp(nucleus,u,v,k*.86,k*.86,l*f*.97)
                    stamp(core,u,v,k*.24,k*.17,l*f*.63)
                    stamp(spark,u,v,k*.14,k*.14,l*f)
                end
                for i=1,#arms*q do
                    local p=arms[i]
                    u,v,k,f=project(a+p[1]/cos(e),e+p[2])
                    if u then
                        star(u,v,p[4]*.4,l*f*(1-.65*p[3]),i)
                    end
                end
            end
        end
        if c.stars>0 then
            for i=1,#stars*q*c.stars*.01 do
                local p=stars[i]
                local u,v,_,f=project(p[1],p[2])
                if u then star(u,v,p[3],light*f*haze,i) end
            end
        end
        l=c.aurora*.01*light*haze
        if l>0 then
            local n=math.floor(1800*q)
            for lane=1,2 do
                for i=1,n do
                    local a=i*tau/n
                    local b=a+.096*sin(7*a+t*.16)+.032*sin(18*a-t*.23+lane)
                    local fold=.048*sin(6*b+t*.25+lane)+.015*sin(16*b+t*.18)
                    local e=.215+lane*.15+.079*sin(4*b+t*.18+lane)+.034*sin(11*b-t*.15)+.019*sin(23*b+t*.18)
                    local u,v,k,f=project(a+fold,e)
                    if u then
                        local strength=(.68+.32*sin(3*a+t*.22+lane))*(.73+.27*sin(14*b-t*.26))
                        local flicker=.63+.22*sin(117*a+t*.58)+.15*sin(271*a-t*.44)
                        local height=k*(.32+.14*sin(5*b+t*.16)+.15*flicker)
                        local width=k*tau/n
                        local power=l*f*strength*(lane==1 and 1 or .58)
                        stamp(veil,u,v-height*.53,width*13,height*1.32,power*.105)
                        stamp(ray,u,v-height*.395,width*4.2,height,power*flicker*.92)
                    end
                end
            end
        end
    end
    -- Crossfade fixed textures. No image uploads as the day progresses.
    for i,p in ipairs(clouds) do
        local dn=night*smooth((c.cover*.011-p[4])/.11)
        local dd=day*smooth((c.dayCover*.011-p[4])/.11)
        if dn+dd>.002 then
            local u,v,k,f=project(p[1]+t*(.002+p[5]*.005),p[2])
            if u then
                local size=p[3]*k
                local sx,sy=size*(1.45+p[5]),size*(.52+.48*p[4])
                local alpha=f*visibility*(.46+.41*p[5])
                local layer=layers[i%2]
                stamp(layer[1],u,v,sx,sy,alpha*dn*.66)
                stamp(layer[2],u,v,sx,sy,alpha*dn*.21)
                stamp(layer[3],u,v,sx,sy,alpha*dd*.91)
                stamp(layer[4],u,v,sx,sy,alpha*dd*(1-warm))
                stamp(layer[5],u,v,sx,sy,alpha*(dd+dn)*warm)
            end
        end
    end
    draw.clip()
end
return M
