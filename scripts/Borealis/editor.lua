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
function M.create(c,sky,P,save)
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
        if k=="enabled" and not v then sky.release() end
        if k=="reflections" and not v then sky.wetPreview(false) end
    end
    local function go(where)
        confirm=nil
        page=where
        preview=({night="night",day="day",twilight="dusk"})[where]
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
        sky.report("studio closed")
    end
    -- Older widgets report both halves when the right half is clicked.
    -- Commit only the last hit, after the current page finishes rendering.
    local pending
    local function button(label,fn,color)
        if color then ui.push_color("text",color) end
        local hit=ui.button(label)
        if color then ui.pop_color() end
        if hit then pending=fn end
    end
    local function pair(a,fa,b,fb)
        button(a,fa) ui.same_line() button(b,fb)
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
        palette(a) ui.same_line() palette(b)
    end
    local function choose(list,selected,load)
        for i,p in ipairs(list) do
            if i%2==0 then ui.same_line() end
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
    function tabs.home()
        toggle("enabled","Sky effects")
        ui.label(sky.status(),mint)
        ui.label(P.days[c.day][1].."   /   "..P.nights[c.scene][1])
        button("Lighting   /   "..({"Follow game clock","Always day","Always night"})[c.cycle],
            function() change("cycle",c.cycle%3+1) end)
        ui.label("Changes the palette. The sun keeps its position.")
        ui.separator()
        pair("Day scenes",function() go("day") end,"Night scenes",function() go("night") end)
        pair("Golden hour",function() go("twilight") end,"Colour studio",function() go("colours") end)
        pair("Reflections",function() go("water") end,"My skies",function() go("library") end)
        ui.separator()
        toggle("steady","Steady mode")
        ui.label(c.steady and "Fixed glow. Game controls clouds and moon." or "Full lighting. Enable Steady if flashes appear.")
        button("Advanced controls and status",function() go("controls") end)
    end
    function tabs.night()
        ui.label("NIGHT   /   "..P.nights[c.scene][1],mint)
        timing(3)
        choose(P.nights,c.scene,P.night)
        ui.label("Pick a scene to restore its original colours.")
        row(1,2)
        bar("tint","Sky tint")
        bar("glow","Airglow")
        bar("stars","Stars")
        bar("dense","Star density")
        bar("band","Galaxy")
        if full() then
            bar("speed","Drift")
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
        ui.label("The rim colours the horizon. Afterglow follows.")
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
        ui.label("Original   #"..before) ui.same_line()
        ui.label("Live   #"..c[k],mint)
        ui.label("|||||||||||||||||||||||||||||||||||||||",rgba(before)) ui.same_line()
        ui.label("|||||||||||||||||||||||||||||||||||||||",rgba(c[k]))
        for i,p in ipairs(swatches) do
            if i%2==0 then ui.same_line() end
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
        ui.label("Changes apply live. Undo restores the first colour.")
        if c.steady and k=="high" then ui.label("Steady mixes in only a little of colour B.",amber) end
    end
    function tabs.water()
        ui.label("WATER   /   Reflections",mint)
        toggle("reflections","Reflect sky lighting")
        if c.reflections then
            bar("reflect","Sky light")
            ui.label("Adjusts indirect light and wet highlights.")
            ui.label("Screen reflections depend on the camera angle.")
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
            ui.separator()
            ui.label("0"..i.."   /   "..(stored and P.nights[stored.scene][1].." + "..P.days[stored.day][1] or "Empty"),mint)
            button(confirm==i and "Replace? Confirm" or "Save here",function()
                if stored and confirm~=i then confirm=i return end
                confirm=nil
                slots[i]=copy(c)
                for j=1,3 do if slots[j]==nil then slots[j]=false end end
                vh.store.set("sky_slots",slots)
                vh.notify("Saved sky "..i)
            end)
            if stored then
                ui.same_line()
                button("Load",function()
                    for k,v in pairs(stored) do c[k]=v end
                    confirm=nil
                    sky.wetPreview(false)
                    save("slot "..i)
                    vh.notify("Loaded sky "..i)
                end)
            end
        end
    end
    function tabs.controls()
        ui.label("GAME CONTROLS   /   Switch off to release",mint)
        toggle("scattering","Sky scattering and tint")
        toggle("starlight","Stars and galaxy")
        toggle("airglow","Airglow")
        if not c.steady then
            toggle("moonlight","Moon")
            toggle("clouds","Clouds")
        end
        toggle("indoors","Pause indoors")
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
        local close=false
        pending=nil
        ui.push_color("bg",0x0B1626F5)
        ui.push_color("accent",0x256B79FF)
        ui.push_color("hot",0x346C837F)
        ui.push_color("dim",0xB4C9DDFF)
        ui.push_color("box",0x304764FF)
        local shown=ui.window(title,.625,.055,.35,function()
            if page~="home" then button("<   Studio home",function() go("home") end,mint) end
            if not c.enabled then ui.label("EFFECTS OFF   /   Enable on Studio home",amber)
            elseif preview then ui.label("PREVIEW   /   "..preview:upper().."    |    Returns to "..({"clock","day","night"})[c.cycle].." on exit",amber) end
            tabs[page]()
            ui.separator()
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
