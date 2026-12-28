# Borealis

Animated skies for GTA VI story mode through [ViceHook](https://github.com/0x000NULL/vicehook). Pick a daytime cloud bank and a night sky, then let the game clock blend them together.

![Offline previews of daylight, sunset, aurora, spiral galaxy, Milky Way and Rose Nebula](docs/preview.jpg)

*The previews use the mod's actual Lua draw calls over simulated backgrounds. The background gradients represent the game sky. They are not in-game screenshots.*

## Install

1. Use ViceHook with ViceMenu or ViceLua. Both 0.28.1 and 0.36.0 passed offline tests.
2. Extract the **Borealis-1.1.0.zip** release into the mods folder that contains ViceMenu.asi or ViceLua.asi. From a source checkout, copy the scripts/Borealis folder into mods/scripts. Keep the density maps alongside main.lua.
3. Reload Lua mods or restart the game. Open **ViceMenu → Lua mods → Borealis → Day and night**.

**Page Up** cycles night scenes. **Page Down** toggles all effects. Select **Always night** to audition celestial effects before dark. The game clock itself stays unchanged. See the [controls and presets](scripts/Borealis/README.md).

## Compatibility and limitations

Targets the [ViceHook PC translation layer environment](https://github.com/0x000NULL/vicehook/blob/main/docs/COMPAT.md) for the Xbox Series 1.0.2.1 build on PC. Standard ViceMenu provides the settings pages. ViceLua alone provides hotkeys and stored settings. No console loader or native PC port is included. Tequila Classic and Experimental Native PC use the same mods folder beside the launcher's tequila.exe. Install once into **mods/scripts/Borealis**. Leave native cloud coverage off when using another weather mod.

To check each renderer, load story mode, select **Check sky status** and verify the resolution, time and night percentage. Try Always day and Always night outside, then return to Game clock. Check which renderer actually started as Tequila can fall back to Classic. If the mod is missing, look for Borealis in mods/ViceHook.log.

Tested with Lua 5.4 and the ViceHook 0.28.1 and 0.36.0 offline simulators. Live rendering, launcher compatibility and performance remain unverified. These are camera-projected overlays without scene depth. Buildings or trees can be covered. Increase horizon clearance or toggle off in dense areas. Native cloud control is experimental and off by default.

## Develop

Python is only needed for tests, image generation and packaging. From the repository root run

```sh
python -m pip install lupa pillow numpy
python tools/check.py
python tools/package.py
```

The tests exercise a full game day, menu callbacks, camera angles, visibility, cloud ownership and texture reuse. They regenerate docs/preview.jpg. To check against an unpacked ViceHook SDK, pass its distribution directory to both tools/check.py and tools/sdk_test.py. To regenerate the original density maps, install scipy and run tools/masks.py.

GitHub Actions tests each push and pull request, then uploads the install ZIP as a workflow artifact. [Publishing guide](PUBLISHING.md)
