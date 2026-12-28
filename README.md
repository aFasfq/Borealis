<div align="center">

![Borealis · ViceHook sky controls · Alpha](docs/borealis.svg)

**Native sky lighting for GTA VI story mode**

[**Download main.lua**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.3/main.lua)  ·  [**Download ZIP**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.3/Borealis-1.2.0-alpha.3.zip)  ·  [Releases](https://github.com/aFasfq/Borealis/releases)  ·  [Controls](scripts/Borealis/README.md)

</div>

**Alpha 3 introduces Sky Studio.** Pick a night sky, preview a colour and save the whole look without entering a hex code. Borealis uses the game's own atmosphere, stars, clouds and lighting. The editor draws only while open.

## Install in Tequila

Install [ViceHook](https://github.com/0x000NULL/vicehook) with ViceMenu or ViceLua. Close the game. Choose **one** download from [Releases → Alpha 3 → Assets](https://github.com/aFasfq/Borealis/releases/tag/v1.2.0-alpha.3).

| Download | Installation |
| --- | --- |
| [**main.lua**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.3/main.lua) | Create `mods/scripts/Borealis` and put this one file inside. Everything is bundled. |
| [**Borealis ZIP**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.3/Borealis-1.2.0-alpha.3.zip) | Extract into the `mods` folder beside `tequila.exe`. Includes the folder layout, modules, manifest and guide. |

Classic and Experimental Native PC share this folder. Keep `store.json` when upgrading. Only the **release asset** named main.lua works alone. The source tree uses separate Lua modules.

## Open Sky Studio

Press **Delete** with ViceMenu closed, or open **F4 → Lua mods → Borealis Alpha → Open sky studio**. The single-file install appears as **Borealis**. Use **Page Up** for the next night scene and **Page Down** to toggle all changes.

<p align="center">
<img src="docs/studio.png" width="48%" alt="Sky Studio home with scene categories and saved themes">
<img src="docs/swatches.png" width="48%" alt="Live colour editor with twelve swatches, RGB sliders and undo">
</p>

*Interface previews rendered from the ViceHook simulator's widget commands.*

1. **Choose a scene.** Try Jade Eclipse, Blood Moon or Deep Field. The editor previews the selected palette. Choose **Lock to night** to keep it, or **Follow clock** for automatic dawn and dusk. The actual clock stays unchanged.
2. **Pick a colour.** In Colour studio, select Airglow A, try a swatch and drag the RGB sliders. Compare Original and Live. Undo restores the starting colour.
3. **Save a theme.** My skies holds three local saves. Each stores the whole look, including lighting mode. Switching presets resets edits to that preset.

> **Steady mode** starts on. It holds fixed airglow while the game handles clouds and the moon. Unlock full lighting for animated colour drift, lunar controls, high clouds and cloud contrast. Use Steady if the sky flashes.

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
