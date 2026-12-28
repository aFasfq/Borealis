# Borealis Alpha 1

Install the scripts folder into the mods directory alongside ViceMenu.asi or ViceLua.asi. On Tequila, use the shared mods directory beside tequila.exe. Both renderers use the same installation. Tested offline with ViceHook 0.28.1 and 0.36.0. Live appearance is unverified.

## Try it

In story mode, go outside after dark. Open ViceMenu > Lua mods > Borealis Alpha. Select Check sky status. A fully supported game should report 25 held fields at night and 14 during the day. The game can support fewer. See ViceHook.log for the names. If nothing is held outdoors, wait five seconds and try again.

* Page Up cycles night scenes. Page Down switches all effects off or on.
* Lighting follows the game clock by default. Dawn runs from 04:30 to 07:00. Dusk runs from 17:00 to 19:30. Fixed palettes do not move the sun, moon or clock.
* Day and twilight controls scattering, daytime cloud lighting, high-cloud density and warm twilight highlights.
* Night sky controls two airglow colours, their drift speed, cloud lighting, moon colour, star brightness, the existing galactic cloud and high-cloud density.
* Colours take six hex digits such as 42FFD0. The engine applies exposure and scattering, so the sky may differ from a flat swatch.
* Switching scenes replaces edits to that scene. Your active settings persist. Reset night palette restores its defaults. Reset day palette also restores twilight warmth.
* Game controls lets you release each group independently. If another mod manages the sky, let only one mod hold each field.
* ViceLua without ViceMenu uses hotkeys and stored settings.

The mod controls the game's existing sky. Airglow changes colour across the atmosphere. There are no painted aurora curtains or spiral textures. Weather still determines low clouds and storms. No HUD drawing or game archive edits are used.

To uninstall, turn off the mod, close the game and move scripts/Borealis out of the scripts folder. Keep store.json to retain settings.
