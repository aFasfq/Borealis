-- The editor uses ViceHook widgets. Closing it stops all interface drawing.
local M={}
local swatches={
    {"Lagoon","19D3BB"},{"Ice","8FDFFF"},{"Azure","4587FF"},{"Iris","9565FF"},
    {"Orchid","DF6CFF"},{"Rose","FF5393"},{"Coral","FF7655"},{"Honey","FFBA47"},
    {"Mint","73FFAD"},{"Lemon","F4EB80"},{"Pearl","FFF3DF"},{"Cloud","BDD0E5"},
}
local fields={
    {"low","Airglow A","night"},{"high","Airglow B","night"},
    {"moon","Moon","night"},{"cloud","Clouds","night"},
    {"ray","Day sky","day"},{"dayTint","Day clouds","day"},
    {"dawn","Sunrise","dawn"},{"dusk","Sunset","dusk"},
    {"after","Afterglow","dusk"},{"upper","Upper sky","dusk"},
}
local mint=0x75F4D2FF
local amber=0xFFCB83FF
local function rgba(hex) return (tonumber(hex,16)<<8)|255 end
local function copy(c)
    local t={}
    for k,v in pairs(c) do t[k]=v end
    return t
end
function M.create(c,sky,P,save,state,looks,aurora)
    local ui=vh.ui
    local title="BOREALIS    /    SKY STUDIO"
    local owner,page,preview,editing,before,dirty,confirm
    local slots=vh.store.get("sky_slots",{})
    if type(slots)~="table" then slots={} end
    local api={}
    local tabs={}
    local function flush()
        if dirty then dirty=nil save("studio edit") end
    end
    local function change(k,v)
        if c[k]==v then return end
        c[k]=v
        dirty=vh.ticks()+400
        if k=="polarGlow" then state.retryGlow() end
        if k=="enabled" or k=="auto" or k=="sun" or k=="dark" then state.resume() end
        if k=="reflections" and not v then sky.wetPreview(false) end
    end
    local function go(where)
        confirm=nil
        page=where
        preview=({night="night",nightList="night",moon="night",day="day",twilight="dusk"})[where]
    end
    function api.open(where)
        if not owner then
            owner=vh.input_owner(title,"mouse,pad")
            if not owner then vh.notify("Close another menu and try again") return end
        end
        go(where)
        ui.focus(title)
    end
    function api.visible() return owner~=nil end
    function api.preview() return preview end
    function api.close()
        if not owner then return end
        flush()
        preview=nil
        ui.focus(nil)
        vh.input_owner_close(owner)
        owner=nil
        if state.mode=="custom" then sky.report("studio closed") end
    end
    -- Commit only the last hit, after the current page finishes rendering.
    local pending
    local function button(label,fn,color)
        if color then ui.push_color("text",color) end
        local hit=ui.button(label)
        if color then ui.pop_color() end
        if hit then pending=fn end
    end
    local function pair(a,fa,b,fb)
        button(a,fa)  button(b,fb)
    end
    local function toggle(key,label)
        change(key,ui.checkbox(label,c[key]))
    end
    local function bar(key,label)
        change(key,ui.slider(label,c[key],0,100,1))
    end
    local function swatch(label,hex,fn)
        -- An unfilled checkbox supplies a solid colour chip even for very dark hues.
        ui.push_color("box",rgba(hex))
        if ui.checkbox(label,false) then pending=fn end
        ui.pop_color()
    end
    local function timing(index)
        local name=index==2 and "day" or "night"
        pair(c.cycle==index and "> Locked to "..name or "Lock to "..name,
            function() change("cycle",index) end,
            c.cycle==1 and "> Game clock" or "Follow clock",function() change("cycle",1) end)
    end
    local function palette(i)
        local item=fields[i]
        local k=item[1]
        swatch(item[2],c[k],function()
            go("picker")
            editing,before,preview=item,c[k],item[3]
        end)
    end
    local function row(a,b)
        palette(a)  palette(b)
    end
    local function choose(list,selected,load)
        for i,p in ipairs(list) do
            button((i==selected and "> " or "  ")..p[1],function()
                load(c,i)
                save(p[1])
            end,i==selected and mint or nil)
        end
    end
    local function full()
        if not c.steady then return true end
        ui.label("Steady keeps clouds and moon at game settings.",amber)
        button("Unlock full lighting",function() change("steady",false) end)
        return false
    end
    local function link(name,to)
        button(name,function() go(to) end)
    end
    local function useScene(i)
        state.choose(i)
        save(looks[i][1])
    end
    function tabs.home()
        toggle("enabled","Sky effects")
        link("Choose a scene","scenes")
        button("Enable Aurora",function() useScene(aurora) end,mint)
        if state.mode=="preset" and c.look==aurora then
            toggle("polarGlow","Night airglow")
            if c.polarGlow then
                ui.label("Night colour   /   #"..c.polarColour)
                for _,p in ipairs({{"Jade","24F5A2"},{"Ice","50DFFF"},{"Violet","AE62FF"}}) do
                    swatch(p[1],p[2],function()
                        change("polarColour",p[2])
                        state.retryGlow()
                    end)
                end
            end
        end
        if state.mode=="preset" then
            bar("strength","Strength")
            link(c.auto and "Day and night / Auto" or "Day and night / Manual","schedule")
            link("Custom colours and lighting","check")
        elseif state.mode=="custom" then
            button("Lighting / "..({"Clock","Day lock","Night lock"})[c.cycle],
                function() change("cycle",c.cycle%3+1) end)
            link("Day settings","day")
            link("Night settings","night")
            link("Golden hour","twilight")
            link("Colours","colours")
            link("Shadows and bounce","shadows")
            link("Reflections","water")
            toggle("steady","Steady mode")
        end
        link("Saved looks","library")
        link("Status and controls","controls")
    end
    function tabs.schedule()
        ui.label("DAY AND NIGHT   /   Game clock",mint)
        toggle("auto","Switch scenes automatically")
        button("07:00   Day   /   "..looks[c.sun][1],function() change("sun",c.sun%#looks+1) end)
        button("19:00   Night   /   "..looks[c.dark][1],function() change("dark",c.dark%#looks+1) end)
        ui.label("Select a time slot to cycle its scene.")
        ui.label("QUICK PAIRS   /   Applies both slots",mint)
        local function schedule(label,sun,dark)
            button(label,function()
                change("sun",sun)
                change("dark",dark)
                change("auto",true)
                state.resume()
            end)
        end
        schedule("Apricot   /   Starlight",4,8)
        schedule("Cloud shadows   /   Moonlight",6,1)
        schedule("Blue hour   /   Sea fog",9,3)
        ui.label("Choosing a scene manually pauses the schedule.")
    end
    function tabs.scenes()
        ui.label("Select a name to apply it now.",mint)
        local hints={"Moonlit ground","Night skyline","Mist over water","Warm daylight",
            "Clear daylight","Ground shade","Soft daylight","Blue night glow","Cool twilight","Teal and jade"}
        for i,item in ipairs(looks) do
            local selected=state.mode=="preset" and c.look==i
            button((selected and "> " or "  ")..item[1].."    /    "..hints[i],
                function() useScene(i) end,selected and mint or nil)
        end
        if state.mode=="custom" then
            link("Custom night scenes","nightList")
        else
            ui.label(looks[c.look][3],mint)
            bar("strength","Strength")
        end
    end
    function tabs.check()
        ui.label("Custom lighting needs stable game values.",mint)
        ui.label("The check releases the current game scene.")
        ui.label("If it fails, the game scene returns.")
        button("Check and open custom lighting",function()
            if state.test() then go("home") end
        end)
    end
    function tabs.nightList()
        ui.label("NIGHT PRESETS   /   "..P.nights[c.scene][1],mint)
        choose(P.nights,c.scene,P.night)
        timing(3)
        link("Edit night settings","night")
    end
    function tabs.night()
        ui.label("NIGHT   /   "..P.nights[c.scene][1],mint)
        timing(3)
        link("Choose night preset","nightList")
        row(1,2)
        bar("tint","Sky tint")
        bar("glow","Airglow")
        bar("stars","Stars")
        bar("dense","Star density")
        bar("band","Galaxy")
        if not c.steady and c.clouds then ui.label("Heavy cloud softens stars and the galaxy.") end
        if full() then
            bar("speed","Drift")
            link("Moon and cloud details","moon")
        end
    end
    function tabs.moon()
        if full() then
            row(3,4)
            bar("moonSize","Moon size")
            bar("moonPower","Moonlight")
            bar("cover","High cloud")
            bar("nightContrast","Contrast")
        end
    end
    function tabs.day()
        ui.label("DAY   /   "..P.days[c.day][1],mint)
        timing(2)
        choose(P.days,c.day,P.day)
        ui.label("Sky colour changes light scattered overhead.")
        palette(5)
        if full() then
            palette(6)
            bar("depth","Sky depth")
            bar("focus","Sun halo")
            bar("dayCover","High cloud")
            bar("dayContrast","Contrast")
            ui.label("More focus tightens the glow around the sun.")
        end
    end
    function tabs.twilight()
        ui.label("GOLDEN HOUR   /   "..P.twilights[c.twilightId][1],mint)
        choose(P.twilights,c.twilightId,P.twilight)
        pair("Show sunrise",function() preview="dawn" end,"Show sunset",function() preview="dusk" end)
        row(7,8) row(9,10)
        bar("twilight","Warmth")
        ui.label("Afterglow also tints reflected sky light.")
        ui.label("Dawn 04:30 - 07:00    Dusk 17:00 - 19:30")
    end
    function tabs.colours()
        ui.label("COLOUR STUDIO   /   Pick a light source",mint)
        ui.label("NIGHT") row(1,2)
        if not c.steady then row(3,4) end
        ui.label("DAY")
        if c.steady then palette(5) else row(5,6) end
        ui.label("GOLDEN HOUR") row(7,8) row(9,10)
        if c.steady then full() end
        ui.label("Choose a swatch or fine-tune with sliders.")
    end
    function tabs.picker()
        local k=editing[1]
        ui.label("COLOUR   /   "..editing[2],mint)
        ui.label("Original #"..before.."    /    Live #"..c[k],mint)
        for i,p in ipairs(swatches) do
            swatch(p[1],p[2],function() change(k,p[2]) end)
        end
        local x=tonumber(c[k],16)
        local function channel(name,v,color)
            ui.push_color("accent",color)
            local result=ui.slider(name,v,0,255,1)
            ui.pop_color()
            return result
        end
        local r=channel("Red",x>>16,0xFF7585FF)
        local g=channel("Green",(x>>8)&255,0x72EBB9FF)
        local b=channel("Blue",x&255,0x72ABFFFF)
        change(k,string.format("%02X%02X%02X",r,g,b))
        pair("Keep colour",function() go("colours") end,"Undo colour",function() change(k,before) end)


    end
    function tabs.shadows()
        ui.label("LIGHTING   /   Ground and buildings",mint)
        toggle("shade","Cloud shadows and bounce")
        if c.shade then
            bar("shadeDepth","Cloud shade")
            bar("bounce","Indirect light")
            ui.label("Shade follows cloud cover in full lighting.")
            ui.label("Indirect light fills darker areas.")
        end
        toggle("rt","Adjust RT city glow at night")
        if c.rt then
            bar("city","City bounce")
            ui.label("50 keeps the original light level.")
            ui.label(sky.cityStatus(),mint)
        end
        ui.label("Ray tracing and DLSS stay game controlled.",amber)
    end
    function tabs.water()
        ui.label("WATER   /   Reflections",mint)
        toggle("reflections","Reflect sky lighting")
        if c.reflections then
            bar("reflect","Sky light")
            ui.label("Adjusts indirect light and wet highlights.")
            toggle("ssr","Request screen reflections")
            ui.label("Leave off to keep the game reflection method.")
            ui.separator()
            local left=sky.wetSeconds()
            button(left>0 and ("Stop wet roads   /   "..left.."s") or "Try wet roads for 60 seconds",
                function()
                    if not c.enabled then vh.notify("Enable sky effects first") return end
                    sky.wetPreview(left==0)
                    sky.report("wet roads")
                end,mint)
            ui.label("Requests wet ground. Rain stays unchanged.")
            ui.label("Weather mods may dry the road again.",amber)
        else ui.label("Game manages reflections and wetness.") end
    end
    function tabs.library()
        ui.label("MY SKIES   /   Three local saves",mint)
        ui.label("Save the whole look, including lighting mode.")
        for i=1,3 do
            local stored=type(slots[i])=="table" and P.load(slots[i]) or nil
            ui.label("0"..i.."   /   "..(stored and (slots[i].preset and looks[stored.look][1] or "Custom / "..P.nights[stored.scene][1]) or "Empty"),mint)
            button(confirm==i and "Replace? Confirm" or "Save here",function()
                if stored and confirm~=i then confirm=i return end
                confirm=nil
                slots[i]=copy(c)
                slots[i].preset=state.mode~="custom"
                for j=1,3 do if slots[j]==nil then slots[j]=false end end
                vh.store.set("sky_slots",slots)
                vh.notify("Saved sky "..i)
            end)
            if stored then

                button("Load",function()
                    if not slots[i].preset and state.mode~="custom" then
                        vh.notify("Run the custom lighting check first") return
                    end
                    if slots[i].preset then state.choose(stored.look) end
                    for k,v in pairs(stored) do c[k]=v end
                    state.resume()
                    confirm=nil
                    sky.wetPreview(false)
                    save("slot "..i)
                    vh.notify("Loaded sky "..i)
                end)
            end
        end
    end
    function tabs.controls()
        toggle("indoors","Pause indoors")
        ui.label("Up and down move one row at a time.")
        ui.label("Left and right adjust sliders.")
        ui.label("Page Up cycles scenes. Page Down toggles.")
        if state.mode~="custom" then
            ui.label("Active means the game changed effect index.",mint)
            return
        end
        toggle("scattering","Sky scattering and tint")
        toggle("starlight","Stars and galaxy")
        toggle("airglow","Airglow")
        if not c.steady then
            toggle("moonlight","Moon")
            toggle("clouds","Clouds")
        end
        ui.separator()
        ui.label(sky.status(),mint)
        button("Write details to ViceHook.log",function()
            vh.log(sky.details()) sky.report("diagnostic") sky.refresh()
        end)
        ui.label("Held counts settings accepted by the game.")
        ui.label("Unavailable fields are skipped.")
    end
    function api.frame()
        if dirty and vh.ticks()>=dirty then flush() end
        if not owner or not vh.input_is_top(owner) then return end
        if state.mode~="custom" and page~="home" and page~="check" and page~="scenes"
            and page~="schedule" and page~="library" and page~="controls" then go("home") end
        local close=false
        pending=nil
        ui.push_color("bg",0x0B1626F5)
        ui.push_color("accent",0x256B79FF)
        ui.push_color("hot",0x346C837F)
        ui.push_color("dim",0xB4C9DDFF)
        ui.push_color("box",0x304764FF)
        local shown=ui.window(title,.625,.028,.35,function()
            ui.label(state.time.."   /   TARGET   "..state.target(preview),mint)
            ui.label(state.note,amber)
            if page~="home" then button("<   Studio home",function() go("home") end,mint) end
            if not c.enabled then ui.label("EFFECTS OFF   /   Enable on Studio home",amber)
            elseif preview then ui.label("PREVIEW   /   "..preview:upper().."    |    Returns to "..({"clock","day","night"})[c.cycle].." on exit",amber) end
            tabs[page]()
            button("Done   /   Close studio",function() close=true end)
        end)
        ui.pop_color(5)
        if shown and pending then pending() end
        pending=nil
        if close or not shown then api.close() end
    end
    return api
end
return M
