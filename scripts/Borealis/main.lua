local sky=require("sky")
local profiles=require("profiles")
local editor=require("editor")
local engine=require("engine")
local c=profiles.load()
local state=engine.start(c,sky,profiles)
local function save(label)
    vh.store.set("atmosphere",c)
    if c.enabled then sky.refresh() else sky.release() end
    if state.mode=="custom" then sky.report(label) end
end
local function selectScene(i)
    state.choose(i)
    save(engine.looks[i][1])
    vh.notify("Requested "..engine.looks[i][1])
end
local function toggle()
    c.enabled=not c.enabled
    state.resume()
    save("toggle")
    vh.notify(c.enabled and "Borealis on" or "Borealis off")
end
local studio=editor.create(c,sky,profiles,save,state,engine.looks,engine.aurora)
local home=vh.page("Borealis")
local picker=vh.page("Game scenes")
home:action("Open sky studio",function() studio.open("home") end)
home:info("Delete opens the studio during play")
home:action("Enable Aurora",function() selectScene(engine.aurora) end)
home:link("Choose game scene",picker)
home:action("Check sky status",function()
    vh.notify(c.enabled and state.note or "Borealis off")
    vh.log("Borealis Alpha 6 | "..state.target().." | "..state.note)
    if state.mode=="custom" then sky.report("status") sky.refresh() end
end)
home:action("Turn effects on or off",toggle)
home:info("Page Up cycles scenes / Page Down toggles")
for i,p in ipairs(engine.looks) do
    picker:action(p[1],function() selectScene(i) end)
end
picker:action("Current selection",function() vh.notify(state.target().." / "..state.note) end)
vh.hotkey("DELETE",function()
    if studio.visible() then studio.close() else studio.open("home") end
end)
vh.hotkey("PAGEUP",function() selectScene(c.look%#engine.looks+1) end)
vh.hotkey("PAGEDOWN",toggle)
vh.on_unload(function() studio.close() state.release() end)
vh.on_frame(function()
    studio.frame()
    state.frame(studio.preview())
end)
vh.log("Borealis Alpha 6 | loaded | "..state.target())
