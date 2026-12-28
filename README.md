<div align="center">

![Borealis · ViceHook sky controls · Alpha](docs/borealis.svg)

**Native sky lighting for GTA VI story mode**

[**Download main.lua**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.4/main.lua)  ·  [**Download ZIP**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.4/Borealis-1.2.0-alpha.4.zip)  ·  [Releases](https://github.com/aFasfq/Borealis/releases)  ·  [Controls](scripts/Borealis/README.md)

</div>

**Alpha 4 brings seven game scenes, a day and night schedule, and a one-column controller menu.** Try Sea fog over the coast or Cloud shadows on a bright afternoon. Borealis uses the game's own lighting without a sky overlay.

## Install in Tequila

Install [ViceHook](https://github.com/0x000NULL/vicehook) with ViceMenu or ViceLua. Close the game. Choose **one** download from [Releases → Alpha 4 → Assets](https://github.com/aFasfq/Borealis/releases/tag/v1.2.0-alpha.4).

| Download | Installation |
| --- | --- |
| [**main.lua**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.4/main.lua) | Create `mods/scripts/Borealis` and put this one file inside. Everything is bundled. |
| [**Borealis ZIP**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.4/Borealis-1.2.0-alpha.4.zip) | Extract into the `mods` folder beside `tequila.exe`. Includes the folder layout, modules, manifest and guide. |

Classic and Experimental Native PC share this folder. Keep `store.json` when upgrading. Only the **release asset** named main.lua works alone. The source tree uses separate Lua modules.

## Open Sky Studio

Press **Delete** with ViceMenu closed, or open **F4 → Lua mods → Borealis Alpha → Open sky studio**. The single-file install appears as **Borealis**. Press **Page Up** for the next game scene or **Page Down** to switch effects off and on.

<p align="center">
<img src="docs/studio.png" width="48%" alt="Studio home with game time, target and active scene">
<img src="docs/scenes.png" width="48%" alt="Seven game scenes with strength control">
</p>

1. **Choose a scene** outdoors. Move one row with D-pad Up or Down and press A. Start with Apricot and Clear air during daylight. Adjust Strength with Left or Right.
2. **Read the top two lines.** Target shows what you asked for. Active means the game reported a changed effect index. It cannot confirm what reached the screen. If another effect is active, Borealis waits.
3. **Set Day and night** to Auto and choose both slots. The game clock switches scenes at 07:00 and 19:00. Picking a scene manually pauses the schedule.

## Custom lighting

<p align="center">
<img src="docs/shadows.png" width="48%" alt="Cloud shade, indirect light and optional nighttime city bounce">
<img src="docs/swatches.png" width="48%" alt="Colour swatches, RGB sliders and undo">
</p>

*These previews show ViceHook simulator widgets. They are not gameplay captures.*

The default scenes use a persistent game effect. **Custom colours and lighting** releases that effect and tests one star setting over 90 frames. If the value keeps changing, Borealis stops writing and asks you to choose a game scene. This addresses unstable readback observed on Native PC. Visible flicker remains unverified in this alpha.

- **Night settings** includes galaxy intensity, star density and animated airglow. Choose a preset, then Lock to night or Follow clock. A lighting lock leaves the real sun and time unchanged.
- **Shadows and bounce** links cloud shade and indirect light. The optional RT city control scales an existing nighttime light-pollution bounce value by up to 25% either way. It cannot detect whether the renderer uses it.
- **Reflections** changes sky illumination and offers a timed wet-road preview. Screen reflections are opt-in. The renderer determines what appears on water and pavement. Borealis never enables hardware ray tracing, changes ray budgets or configures DLSS or Ray Reconstruction.

## Verification

Offline tests cover 345,600 time and palette combinations, controller navigation, a refused scene, competing effects, unstable values, saves and cleanup. All 48 field names appear in [RAGE Tools metadata](https://github.com/ragetools/vi-data/blob/HEAD/timecycles.json). Both formats are tested in the ViceHook 0.28.1 and 0.36.0 simulators. **In-game results on Classic and Native PC still need verification.**

[Full controls and troubleshooting](scripts/Borealis/README.md) / [Report an issue](https://github.com/aFasfq/Borealis/issues)

<details>
<summary>Preview the full night controls</summary>

<img src="docs/night.png" width="480" alt="Night presets with light, moon, galaxy and high cloud sliders">

</details>

## Water and wet roads

Open **Reflections** to adjust sky light on the environment. The mod requests screen reflections, directional highlights and ambient colour from the active palette. **Try wet roads** requests wet ground for 60 seconds. Stop it early from the same panel. Rainfall stays unchanged.

These are renderer requests. The surface, camera angle, graphics settings and other weather mods determine what appears. A dry road may have no puddles. The mod adds no mirror image or screen overlay to the sky or water.

## Palette guide

![Ten night palettes and four golden hour colour schemes](docs/palettes.svg)

## Daytime skies

| Day | Character | Cirrus |
| --- | --- | ---: |
| Trade Winds | Deep blue with cool cloud light | 44% |
| Porcelain | Soft blue with warm highlights | 66% |
| Thunderheads | Slate sky with muted cloud light | 90% |
| Clear Air | Saturated blue with minimum high cloud | 0% |
| Lagoon | Turquoise scattering with cool cloud fill | 28% |
| Apricot Haze | Soft sunlight and warm cloud light | 52% |

## Troubleshooting

- **No visible change?** Go outside. Confirm Sky effects is on and check whether the palette is locked. Night colours cannot make stars visible in bright daylight. Try changing between Jade Eclipse and Blood Moon after dark.
- **Flicker?** Keep Steady mode on and compare with Page Down. Release individual groups under Advanced controls and status.
- **Need help?** Select Write details to ViceHook.log and wait two seconds. [Report an issue](https://github.com/aFasfq/Borealis/issues) with the Borealis lines, renderer, game time and scene. Redact personal paths.

## Verification

The test suite checks 345,600 time and palette combinations, the wet-road timeout, button clicks, slider changes, save slots and cleanup. Both formats are tested offline with the ViceHook 0.28.1 and 0.36.0 simulators. The 44 field names match [RAGE Tools metadata](https://github.com/ragetools/vi-data/blob/HEAD/timecycles.json). Accepted fields and numerical readback cannot verify the final image. Live results still need testing on Tequila.

<details>
<summary>Build and test</summary>

```sh
python -m pip install lupa
python tools/check.py
python tools/package.py
python tools/sdk_test.py PATH_TO_UNPACKED_VICEHOOK
python tools/sdk_test.py PATH_TO_UNPACKED_VICEHOOK standalone
```

Pass a local timecycles.json to tools/check.py for the optional field-name check. CI runs the standalone parameter checks and creates both alpha downloads and their SHA-256 file. To regenerate the interface previews, install Pillow and set BOREALIS_PREVIEWS to 1 and BOREALIS_FONT to a local TrueType font before running the SDK test.

</details>
