# Borealis 1.1.0

A Lua sky effects mod for ViceHook 0.28.1 or newer. On Tequila, Classic and Experimental Native PC share one mods folder beside tequila.exe. Use in single-player. The ZIP contains the complete scripts/Borealis folder. Extract it in the mods folder containing ViceMenu.asi or ViceLua.asi. Keep all eight .bin density maps with the Lua files. Reload Lua mods from ViceMenu or restart the game.

## First view

Go outside at 22:00, face open sky and tilt up about 20 degrees. Press Page Up to cycle night scenes and Page Down to switch the mod off or on. With ViceMenu, open Lua mods > Borealis. With ViceLua alone, the two hotkeys work and the settings pages are hidden.

* Polar Lights layers two moving green and violet curtains over a faint star band.
* Andromeda places three spiral galaxies around the sky. Rotate the sky if you're between them.
* Milky Way favours a dense star field with blue and apricot dust.
* Rose Nebula combines both galaxy layers with magenta light.
* Glacial Storm adds ice blue curtains behind drifting clouds.
* Solar Flare warms the sky with red dust, amber light and stars.
* Cirrus keeps only the cloud layer.

## Day and night

Select Game clock, Always day or Always night. The last two only change the overlay. The game clock continues as usual. Sunrise blends from 04:30 to 07:00 and sunset from 17:00 to 19:30. Use Check sky status to see the time and percentage of night lighting.

Trade Winds, Porcelain, Thunderheads and Clear Air set day colour and coverage. Choose a custom hex colour or adjust Day coverage separately. Sunrise and sunset controls the warmth of the cloud highlights. Night scene and Night coverage are independent of daytime choices.

## Controls

Light and colour accepts six RGB hex digits without the #. Try 42FFD0 for mint or FF508C for coral. Adjust the four intensity and density controls independently. Changing scene replaces your current colours, effect levels and cloud coverage with its defaults. The active setup is saved to store.json.

Motion, horizon and quality controls the animation speed, sky rotation, horizon clearance and particle count. Speed zero freezes animation. Raise clearance in cities, or use Page Down indoors if an interior isn't detected. Try Light detail if frame time rises. Clouds remain available throughout the day.

Day and night coverage control the generated cloud layer. Zero removes these clouds. The game can still have its own clouds. Optional game coverage tries candidate timecycle names and requests a value from 0 to 1 only if a compatible variable is found. Its meaning and availability depend on the game build and have not been verified live. Check game cloud support shows detection status. Disable the option to release the override. No clock or weather preset is forced.

## Rendering limits

The camera projects sky directions onto ViceHook's overlay. It has no scene depth. Trees, buildings, vehicles, UI and unrecognized interiors can have effects drawn over them. The horizon guard and interior check reduce this. The layer fades during steep camera rolls. This does not replace game sky textures or affect reflections and lighting. Tested offline with Lua 5.4 and the ViceHook 0.28.1 and 0.36.0 template simulators. Live camera alignment, GPU performance and native cloud support remain unverified.

To remove, turn off the mod and move scripts/Borealis out of scripts with the game closed. Keep store.json if you want your settings.
