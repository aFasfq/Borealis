-- Stable path uses one persistent game modifier, never a per-frame field push.
local E={}
E.looks={
    {"Moonlight", 0xB03C0DB7,"Brighter lunar and indirect light"},
    {"Night clouds",0xD3A6531B,"A band of clouds over the skyline"},
    {"Sea fog",0x4D71A6C0,"Fog and high cloud over water"},
    {"Apricot",0x51719E77,"Warm atmospheric scattering"},
    {"Clear air",0x85F8C434,"Lower fog and clearer blue daylight"},
    {"Cloud shadows",0x49C75C02,"Cloud shade on the ground in daylight"},
    {"Coastal haze",0x5593FA80,"Soft, hazy daylight"},
    {"Starlight",0x44864246,"Blue airglow and stars after dark"},
    {"Blue hour",0xBE9A2B66,"Cool sunlit sky around dawn and dusk"},
    {"Aurora",0x4DE35220,"Teal sky with night airglow"},

}
E.aurora=10
local glowKeys={"sky_air_glow_intensity","sky_air_glow_base_color_r",
    "sky_air_glow_base_color_g","sky_air_glow_base_color_b"}
local function index()
    local i=vh.native("GRAPHICS::GET_TIMECYCLE_MODIFIER_INDEX")
    return i and i>=0 and i~=0xffffffff and i or nil
end
local function signed(h) return h>=0x80000000 and h-0x100000000 or h end
local function clear() vh.native("GRAPHICS::CLEAR_TIMECYCLE_MODIFIER") end

function E.start(c,sky,P)
    local api={mode="preset",note="Waiting for gameplay",time="--:--"}
    local owned,requested,submitted,previous,attempt,stopped,level
    local trial="sky_stars_constellations_intensity_mult"
    local ticks,matches,expected,misses,ready=0,0,nil,0,0
    -- The native teal scene remains active even if ViceHook cannot hold airglow.
    local held,blocked,age,errors,lastLevel,lastColour={},nil,0,0
    local baseName="Teal sky"
    local function clearGlow()
        for i in pairs(held) do vh.timecycle_var_clear(glowKeys[i]) end
        held,age,errors,lastLevel,lastColour={},0,0,nil,nil
    end
    local function fallback(why)
        clearGlow()
        blocked=baseName.." only / "..why
        vh.log("Borealis Aurora: "..blocked)
        return blocked
    end
    local function aurora(h)
        if h>=6 and h<19 or level==0 or not c.polarGlow then
            if held[1] then clearGlow() end
            if level==0 then return "Strength is zero / increase to see" end
            return c.polarGlow and baseName.." / glow from 19:00 to 06:00" or baseName.." / glow off"
        end
        if blocked then return blocked end
        if not held[1] then
            local base=vh.timecycle_var(glowKeys[1])
            if not base then return fallback("no airglow field") end
            -- Probe the actual glow signal with a small change before setting colour.
            local probe=base>.06 and base-.04 or base+.04
            if not vh.timecycle_var_set(glowKeys[1],probe) then return fallback("glow unavailable") end
            held[1]=probe
            return baseName.." / checking airglow"
        end
        age=age+1
        if age>4 then
            local good=true
            for i,v in ipairs(held) do
                local x=vh.timecycle_var(glowKeys[i])
                if not x or math.abs(x-v)>.015 then good=false end
            end
            errors=math.max(0,errors+(good and -1 or 5))
            if errors>=14 then return fallback("glow unstable") end
        end
        if not held[2] and age<36 then return baseName.." / checking airglow" end
        if level~=lastLevel or lastColour~=c.polarColour then
            local rgb=tonumber(c.polarColour,16)
            local values={.008*level,(rgb>>16)/255,((rgb>>8)&255)/255,(rgb&255)/255}
            for _,i in ipairs({2,3,4,1}) do
                local key=glowKeys[i]
                if not vh.timecycle_var(key) or not vh.timecycle_var_set(key,values[i]) then
                    return fallback("colour unavailable")
                end
                held[i]=values[i]
            end
            if not lastLevel then vh.log("Borealis Aurora: night glow applied") end
            lastLevel,lastColour,age=level,c.polarColour,0
        end
        return baseName.." / glow #"..c.polarColour.." "..level.."%"
    end
    function api.retryGlow()
        clearGlow()
        blocked=nil
    end
    local function drop()
        clearGlow()
        if owned and index()==owned then clear() end
        owned,requested,submitted,previous,attempt,level=nil,nil,nil,nil,nil,nil
    end
    local function stopCustom()
        if expected then vh.timecycle_var_clear(trial) end
        expected=nil
        sky.release()
    end
    function api.release()
        drop()
        stopCustom()
        ready=0
        if api.mode=="test" then api.mode="preset" end
        api.note="Released"
    end
    function api.choose(i)
        if api.mode~="preset" then api.release() end
        if i==E.aurora then api.retryGlow() end
        c.auto=false
        c.look=i
        api.mode="preset"
        c.enabled=true
        stopped=nil
        api.note="Requesting "..E.looks[i][1]
    end
    function api.test()
        if submitted then vh.notify("Wait for the current scene to finish") return false end
        api.release()
        c.enabled=true
        stopped=nil
        ticks,matches,misses=0,0,0
        api.mode="test"
        api.note="Checking sky stability"
        return true
    end
    function api.target(preview)
        if not c.enabled then return "Effects off" end
        if api.mode=="preset" then return E.looks[c.look][1] end
        if api.mode=="test" then return "Custom lighting check" end
        local group=preview or api.group
        if group=="day" then return P.days[c.day][1] end
        if group=="dawn" or group=="dusk" then return P.twilights[c.twilightId][1] end
        return P.nights[c.scene][1]
    end
    local function fail(reason)
        api.release()
        api.mode="preset"
        stopped=reason
        api.note=reason
        vh.log("Borealis guard: "..reason)
        vh.notify("Borealis paused: "..reason)
    end
    local function restore(reason)
        api.release()
        api.mode="preset"
        api.note=reason.." / restoring scene"
        vh.log("Borealis guard: "..api.note)
        vh.notify(api.note)
    end
    function api.frame(preview)
        if not c.enabled then api.note="Game sky" return end

        local now=vh.ticks()
        local ped=vh.native("PLAYER::PLAYER_PED_ID")
        if not ped or ped==0 or vh.native("CAM::IS_SCREEN_FADED_OUT") or
            (c.indoors and vh.native("INTERIOR::GET_INTERIOR_FROM_ENTITY",ped)~=0) then
            if ready~=0 then api.release() end
            api.note="Paused / loading or indoors"
            return
        end
        if ready==0 then ready=now+550 end
        local h=vh.native("CLOCK::GET_CLOCK_HOURS")
        local m=vh.native("CLOCK::GET_CLOCK_MINUTES")
        api.time=string.format("%02d:%02d",h,m)
        if stopped then api.note=stopped return end
        if api.mode=="preset" and c.auto then
            c.look=(h>=7 and h<19) and c.sun or c.dark
        end
        if now<ready then return end
        if api.mode=="test" then
            local actual=vh.timecycle_var(trial)
            if not actual then return restore("No star field") end
            if not expected then
                expected=actual>.95 and actual-.09 or actual+.09
                if not vh.timecycle_var_set(trial,expected) then return restore("Field unavailable") end
                return
            end
            ticks=ticks+1
            if ticks>6 and math.abs(expected-actual)<.018 then matches=matches+1 end
            api.note=string.format("Check %d/90 frames",ticks)
            if ticks>=90 then
                vh.timecycle_var_clear(trial)
                expected=nil
                vh.log("Borealis fixed field check "..matches.."/84")
                if matches<81 then return restore("Unstable") end
                api.mode="custom"
                api.note="Check passed"
            end
            return
        end
        if api.mode=="custom" then
            -- Read the preceding frame before fresh edits can hide a rejected write.
            local count,ok=sky.sample()
            sky.frame(c,preview)
            local n=sky.lighting(h+m/60,c.cycle)
            api.group=n==0 and "day" or n==1 and "night" or h<12 and "dawn" or "dusk"
            if count>0 then
                misses=math.max(0,misses+(ok<count*.55 and 3 or -1))
                api.note=string.format("Custom / %d of %d match",ok,count)
                if misses>=12 then return restore("Signal lost") end
            else api.note=sky.status() end
            return
        end
        local current=index()
        if submitted then
            if current and current~=previous then
                owned,submitted=current,nil
                vh.log("Borealis active "..E.looks[requested][1].." index "..owned)
            elseif now-submitted>1800 then
                if previous and current==previous then owned=previous end
                if requested==E.aurora and baseName=="Teal sky" and c.look==requested then
                    -- Some builds may reject the teal modifier. Try the native star scene once.
                    if owned and current==owned then clear() end
                    owned,requested,submitted,previous,attempt,level=nil,nil,nil,nil,nil,nil
                    baseName="Starlight"
                    api.note="Trying Starlight for Aurora"
                    vh.log("Borealis Aurora: teal unavailable, trying Starlight")
                    return
                end
                return fail("No change / choose another scene")
            else return end
        end
        if owned and current~=owned then
            owned=nil
            return fail("Game took control / select again")
        end
        if current and not owned then
            api.note="Another game effect is active"
            return
        end
        if owned and baseName=="Starlight" and requested==E.aurora and c.look==8 then
            clearGlow()
            requested=8
        end
        if c.look~=E.aurora then baseName="Teal sky" end
        if requested~=c.look then
            if held[1] then clearGlow() end
            if not attempt or attempt~=c.look then
                attempt=c.look
                api.note="Preparing "..E.looks[c.look][1]
                ready=now+160
                return
            end
            requested,submitted,previous=c.look,now,current
            attempt=nil
            local scene=E.looks[c.look]
            if c.look==E.aurora and baseName=="Starlight" then scene=E.looks[8] end
            vh.native("GRAPHICS::SET_TRANSITION_TIMECYCLE_MODIFIER",signed(scene[2]),.65)
            -- Wait for a changed index before altering strength.
            level=nil
            api.note="Waiting for game confirmation"
            local applied=index()
            if applied and applied~=previous then
                owned,submitted=applied,nil
                vh.log("Borealis active "..scene[1].." index "..owned)
            end
            return
        end
        if owned then
            if level~=c.strength then
                level=c.strength
                vh.native("GRAPHICS::SET_TIMECYCLE_MODIFIER_STRENGTH",level*.01)
            end
            if requested==E.aurora then api.note=aurora(h) return end
            api.note=level==0 and "Strength is zero / increase to see" or "Active / "..E.looks[requested][1].." "..level.."%"
        end
    end
    function api.resume()
        stopped=nil
        if c.enabled then api.note="Starting" else api.release() end
    end
    return api
end
return E
