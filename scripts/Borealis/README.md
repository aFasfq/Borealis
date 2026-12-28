# Borealis Alpha 2

With the game closed, extract the release ZIP into the mods directory containing ViceMenu.asi or ViceLua.asi. In Tequila, Classic and Experimental Native PC share the mods folder beside tequila.exe. Keep store.json when upgrading. Verified with ViceHook 0.28.1 and 0.36.0 simulators. Live visuals are unverified.

## Change the night sky

1. Go outdoors after dark. Open F4 > Lua mods > Borealis Alpha > Night scene.
2. Select a named preset and press Enter. Use Current selection to check it. Page Up also cycles the list with the menu closed. Page Down turns the mod off or on.
3. Lighting > Game clock blends dawn from 04:30 to 07:00 and dusk from 17:00 to 19:30. Night palette forces the night colours. It cannot move the sun or make stars visible in bright daylight. Day palette keeps the night selection saved but inactive.

## If you see flickering

Steady mode is on by default. It holds fixed airglow and stars at night, leaves volumetric clouds and the moon to the game and restricts daytime changes to scattering colours. After settling at night it stops updating the held values. During transitions it can hold both sets of colours.

If flickering continues, press Page Down to release all changes. Compare the same view. To isolate a source, use Game controls to disable Airglow or Stars and galactic cloud separately. Check sky status shows the current scene and field counts. In a fully supported build expect 8 at night and 6 by day in Steady mode, or 32 and 19 with it off. Unavailable names appear in ViceHook.log.

## Colour and lighting

- Day and twilight sets scattering colour. Golden hour sets sunrise and sunset rims, afterglow and the upper sky.
- Night sky sets the two airglow colours, strength, star brightness, density bias and galactic cloud. Dense star bias trades bright individual stars for a richer background field.
- Turn Steady mode off for moving airglow, moon size and brightness, halo focus, sky depth, cirrus and cloud shading. Switch it back on if the sky becomes unstable.
- Colours take six RGB digits, such as 42FFD0. Exposure and weather affect the result. The sky uses existing game textures. Airglow is a light effect, without custom ribbons or painted spiral galaxies.
- Switching a scene replaces that scene's edits. Each menu has its own reset. Settings persist in store.json. ViceLua alone uses the hotkeys and saved settings.

To uninstall, turn off effects, close the game and move scripts/Borealis out of scripts. Keep store.json if you want to retain your settings.
