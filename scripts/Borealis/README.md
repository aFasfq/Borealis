# Borealis Alpha 6

## Install one copy

Extract the release ZIP into the mods folder beside ViceMenu.asi or ViceLua.asi. Alternatively, put the standalone main.lua from GitHub Releases into mods/scripts/Borealis by itself. The main.lua in the source tree requires the other modules. Both Tequila renderers share the same mods folder. Keep store.json to preserve edits. Use only one copy.

## Sky Studio

Press Delete with ViceMenu closed. You can also use F4 > Lua mods > Borealis Alpha > Open sky studio. The standalone file without a manifest appears as Borealis. D-pad Up and Down move one row. A selects a button. Left and Right adjust sliders. The mouse also works. Done or Delete closes Studio. Page Up selects the next game scene. Page Down toggles Borealis.

## Aurora

Choose Enable Aurora on Studio home or in ViceMenu. The built-in teal effect can tint the whole scene. If rejected, Starlight is tried once. From 19:00 to 06:00, pick Jade, Ice or Violet to add atmospheric airglow. No custom star check is required. If the colour is unstable, the base scene stays on. Turn Night airglow off to use only that scene.

## Game scenes

New installs start with Apricot by day and Starlight at night. Choose a Quick pair under Day and night to set both slots and enable the schedule. Cloud shadows needs clouds and direct light. Strength adjusts the selected game effect. Day and night lets you cycle separate slots for 07:00 and 19:00. Enable automatic switching to use them. Manual selection suspends the schedule.

Target is your selection. Active means the modifier index changed, which does not prove the final image changed. If the game takes control, wait for the mission or effect to finish and select a scene again. Pause indoors releases effects while inside.

## Custom colours and lighting

This optional mode releases the game scene and checks a small change in star brightness. If the check fails or lighting values become unstable, Borealis requests the previous game scene again. Custom settings remain saved. After restarting, repeat the check to use them.

- Night settings previews a palette. Lock to night keeps it after closing. Follow clock blends dawn from 04:30 to 07:00 and dusk from 17:00 to 19:30. The sun and game clock keep moving.
- Colours offers twelve swatches, RGB sliders and Undo. Choose a preset before editing its colours. Saved looks stores three local themes.
- Steady mode leaves cloud cover and moon details to the game. Turn it off for animated airglow and full lighting.
- Shadows and bounce controls cloud shade and indirect fill. RT city bounce only scales an existing positive field after dark. At 50 it releases that field. A field value cannot confirm active ray tracing. DLSS and ray tracing stay under renderer control.
- Reflections changes ambient sky colour and directional reflection strength. Request screen reflections only if wanted. Wet roads requests 60 seconds of wetness without rain. Surface materials, weather and camera angle affect the result.

## Troubleshooting

If the sky flickers, press Page Down to compare with the game alone. Use Choose a scene to leave custom mode. Check sky status in ViceMenu logs the target and current state. Include the Borealis lines from ViceHook.log, renderer, game time and scene when reporting a problem. Remove personal paths. To uninstall, close the game and move the Borealis folder outside mods/scripts.
