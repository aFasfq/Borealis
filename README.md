<div align="center">

![Borealis · ViceHook sky controls · Alpha](docs/borealis.svg)

**Native sky lighting for GTA VI story mode**

[**Download main.lua**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.6/main.lua)  ·  [**Download ZIP**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.6/Borealis-1.2.0-alpha.6.zip)  ·  [Releases](https://github.com/aFasfq/Borealis/releases)  ·  [Controls](scripts/Borealis/README.md)

</div>

**Alpha 6 puts Aurora directly on the Studio home screen.** New installations start with warm Apricot days and blue Starlight nights. Existing game scene preferences carry over. Borealis uses the game's own lighting without a sky overlay.

## Install in Tequila

Install [ViceHook](https://github.com/0x000NULL/vicehook) with ViceMenu or ViceLua. Close the game. Choose **one** download from [Releases → Alpha 6 → Assets](https://github.com/aFasfq/Borealis/releases/tag/v1.2.0-alpha.6).

| Download | Installation |
| --- | --- |
| [**main.lua**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.6/main.lua) | Create `mods/scripts/Borealis` and put this one file inside. Everything is bundled. |
| [**Borealis ZIP**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.6/Borealis-1.2.0-alpha.6.zip) | Extract into the `mods` folder beside `tequila.exe`. Includes the folder layout, modules, manifest and guide. |

Classic and Experimental Native PC share this folder. Keep `store.json` when upgrading. Only the **release asset** named main.lua works alone. The source tree uses separate Lua modules.

## Turn on Aurora

Press **Delete → Enable Aurora** outdoors. You can also choose **Enable Aurora** directly in ViceMenu under Borealis. There is no need to enter Custom colours and lighting.

<img src="docs/aurora.png" width="50%" alt="Simulator preview of the Aurora colours and status">

- The game applies a teal atmosphere preset that can affect the whole scene. If the game refuses it, Borealis tries Starlight.
- From **19:00 to 06:00** game time, pick Jade, Ice or Violet. The mod checks the airglow intensity itself, separately from the star test. The effect is coloured atmospheric light, without animated curtains.
- **Teal sky only** or **Starlight only** means the renderer did not hold the extra colour. The base effect stays on. Pick a colour to retry, or disable Night airglow. Page Down releases the effect.

## Open Sky Studio

Press **Delete** with ViceMenu closed, or open **F4 → Lua mods → Borealis Alpha → Open sky studio**. The single-file install appears as **Borealis**. Press **Page Up** for the next game scene or **Page Down** to switch effects off and on.

<p align="center">
<img src="docs/studio.png" width="48%" alt="Studio home with game time, target and active scene">
<img src="docs/scenes.png" width="48%" alt="Ten game scenes with strength control">
</p>

1. **Choose a scene** outdoors. Move one row with D-pad Up or Down and press A. Start with Apricot and Clear air during daylight. Adjust Strength with Left or Right.
2. **Read the top two lines.** Target shows what you asked for. Active means the game reported a changed effect index. It cannot confirm what reached the screen. If another effect is active, Borealis waits.
3. **Set Day and night** to Auto and choose both slots. The game clock switches scenes at 07:00 and 19:00. Picking a scene manually pauses the schedule.

### One-click schedules

<img src="docs/schedule.png" width="50%" alt="Three day and night pairs in Sky Studio">

Pick **Apricot / Starlight** for warm days and blue airglow, **Cloud shadows / Moonlight** for shaded streets and lunar fill, or **Blue hour / Sea fog** for cool skies and mist. Each pair turns on automatic switching. The game handles the requested 0.65-second transition.

## Custom lighting

<p align="center">
<img src="docs/shadows.png" width="48%" alt="Cloud shade, indirect light and optional nighttime city bounce">
<img src="docs/swatches.png" width="48%" alt="Colour swatches, RGB sliders and undo">
</p>

*These previews show ViceHook simulator widgets. They are not gameplay captures.*

The default scenes use a persistent game effect. **Custom colours and lighting** releases that effect and tests one star setting over 90 frames. If the value keeps changing, Borealis releases custom lighting and requests the previous game scene again. This addresses unstable readback observed on Native PC. Visible flicker remains unverified in this alpha.

- **Night settings** includes galaxy intensity, star density and animated airglow. In full lighting, heavy cloud softens the stars and galaxy. Twilight afterglow also colours reflected sky light. Choose a preset, then Lock to night or Follow clock. A lighting lock leaves the real sun and time unchanged.
- **Shadows and bounce** links cloud shade and indirect light. The optional RT city control scales an existing nighttime light-pollution bounce value by up to 25% either way. It cannot detect whether the renderer uses it.
- **Reflections** changes sky illumination and offers a timed wet-road preview. Screen reflections are opt-in. The renderer determines what appears on water and pavement. Borealis never enables hardware ray tracing, changes ray budgets or configures DLSS or Ray Reconstruction.

## Verification

Offline tests cover 345,600 time and palette combinations, controller navigation, rapid selection, delayed or refused scenes, interior transitions, competing effects, unstable values, saves and cleanup. All 48 field names appear in [RAGE Tools metadata](https://github.com/ragetools/vi-data/blob/HEAD/timecycles.json). Both formats are tested in the ViceHook 0.28.1 and 0.36.0 simulators. **In-game results on Classic and Native PC still need verification.**

[Full controls and troubleshooting](scripts/Borealis/README.md) / [Report an issue](https://github.com/aFasfq/Borealis/issues)

<details>
<summary>Preview the full night controls</summary>

<img src="docs/night.png" width="480" alt="Night presets with light, moon, galaxy and high cloud sliders">

</details>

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
