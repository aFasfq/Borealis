local sky=require("sky")
local profiles=require("profiles")
local editor=require("editor")
local c=profiles.load()
local function save(label)
    vh.store.set("atmosphere",c)
    if c.enabled then sky.refresh() else sky.release() end
    sky.report(label)
end
local function night(i)
    profiles.night(c,i)
    if c.cycle==2 then c.cycle=3 end
    save("night / "..profiles.nights[i][1])
    local hint=not c.enabled and " (off)" or c.cycle==1 and sky.night()<.1 and " (after dark)" or ""
    vh.notify(profiles.nights[i][1]..hint)
end
local function toggle()
    c.enabled=not c.enabled
    save("toggle")
    vh.notify(c.enabled and "Borealis on" or "Borealis off")
end
local studio=editor.create(c,sky,profiles,save)
local home=vh.page("Borealis")
local picker=vh.page("Night scenes")
home:action("Open sky studio",function() studio.open("home") end)
home:info("Delete opens the studio during play")
home:action("Colours and lighting",function() studio.open("colours") end)
home:action("Water and wet roads",function() studio.open("water") end)
home:action("My saved skies",function() studio.open("library") end)
home:link("Quick night scenes",picker)
home:action("Check sky status",function()
    vh.notify(c.enabled and sky.status() or "Borealis off")
    vh.log("Borealis Alpha 3 | "..sky.details())
    sky.report("status")
    sky.refresh()
end)
home:action("Turn effects on or off",toggle)
home:info("Page Up cycles nights / Page Down toggles")
for i,p in ipairs(profiles.nights) do
    picker:action(p[1],function() night(i) end)
end
picker:action("Current selection",function() vh.notify(profiles.nights[c.scene][1]) end)
vh.hotkey("DELETE",function()
    if studio.visible() then studio.close() else studio.open("home") end
end)
vh.hotkey("PAGEUP",function() night(c.scene%#profiles.nights+1) end)
vh.hotkey("PAGEDOWN",toggle)
vh.on_unload(function() studio.close() sky.release() end)
vh.on_frame(function()
    studio.frame()
    sky.frame(c,studio.preview())
end)
sky.report("loaded")
