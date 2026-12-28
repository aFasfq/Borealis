# Borealis Alpha 3

## Install one copy

Extract the release ZIP into the mods folder beside ViceMenu.asi or ViceLua.asi. Alternatively, put the standalone main.lua from GitHub Releases into mods/scripts/Borealis by itself. The main.lua in the source tree requires the other modules. Both Tequila renderers share the same mods folder. Keep store.json to preserve edits. Use only one copy.

## Sky Studio

Press Delete with ViceMenu closed. You can also use F4 > Lua mods > Borealis Alpha > Open sky studio. The standalone file without a manifest appears as Borealis. Drag the title to move the panel. Use the mouse or arrows and Enter. Escape or Done closes the panel. Page Up cycles nights with the menu closed. Page Down releases or restores effects.

- Choose Day scenes, Night scenes or Golden hour. The editor previews those lighting parameters until you leave that screen. Lock the palette to keep it selected, or choose Follow clock. This never moves the sun or clock. See the stars after dark.
- Game clock blends dawn from 04:30 to 07:00 and dusk from 17:00 to 19:30. A Night lock hides daytime edits outside the preview.
- Colour studio has 12 swatches plus red, green and blue sliders. Select a light source. Click a swatch or drag a slider to preview. Undo colour restores the starting colour. Keep colour returns to the light list. Changes save automatically. Selecting a preset restores that preset's colours and levels.
- My skies saves three complete themes locally. Select Save here, then confirm before replacing an occupied slot. Load restores the theme, including timing, toggles and effect strength.
- Steady mode keeps fixed airglow and uses the game's clouds and moon. Airglow A is dominant. Unlock full lighting for colour drift, moon tint and size, cloud contrast and cirrus density. Switch Steady back on if the sky flashes.
- Reflections requests opaque screen reflections, coloured ambient sky light and directional highlights. It affects scene lighting beyond water. The engine decides what a surface reflects. Try wet roads requests wet ground for 60 seconds without changing rainfall. Stop early from the same screen. Weather mods can dry the ground. Surfaces can stay wet while the game dries them.

## Diagnostics

Go outdoors and open Advanced controls and status. The first number is game time. Night percentage describes the active palette. Held counts the fields ViceHook accepted. Switching a group off returns control to the game. The status button logs per-field details and a delayed readback, which checks timecycle values only. Missing fields are retried. A held field is no guarantee of visible pixels.

If the sky flickers, use Page Down to compare the same view with all overrides released. Report renderer, time, active theme, Steady mode and the Borealis lines from ViceHook.log. Do not post the entire log, which can include personal paths.

Close the game and move scripts/Borealis out of scripts to uninstall. Tested offline with ViceHook 0.28.1 and 0.36.0. Live visuals and reflection behaviour remain unverified.
