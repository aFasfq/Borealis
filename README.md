<div align="center">

![Borealis · ViceHook sky controls · Alpha](docs/borealis.svg)

**Native sky lighting for GTA VI story mode**

[**Download Alpha 2**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.2/Borealis-1.2.0-alpha.2.zip) · [All releases](https://github.com/aFasfq/Borealis/releases) · [Controls](scripts/Borealis/README.md) · [Report an issue](https://github.com/aFasfq/Borealis/issues)

</div>

Alpha 2 pairs six daytime skies with four twilight palettes and ten night scenes. Warm light catches the clouds first at sunset, followed by a cooler afterglow as the stars emerge. At dawn the sequence reverses.

> **New in Alpha 2** · Pick a night scene by name and press Enter. Steady mode starts on to reduce flicker. It keeps a fixed night colour and lets the game handle clouds and moonlight. Turn it off for animated airglow and the full lighting controls.

## Install in Tequila

1. Install [ViceHook](https://github.com/0x000NULL/vicehook) with ViceMenu. ViceLua alone supports saved settings and hotkeys.
2. Get **Borealis-1.2.0-alpha.2.zip** under [Releases → Assets](https://github.com/aFasfq/Borealis/releases/tag/v1.2.0-alpha.2). Skip the source archives. Close the game and extract the ZIP into the **mods** folder beside **tequila.exe**. Classic and Experimental Native PC share this folder. Check for `mods/scripts/Borealis/main.lua`.
3. Launch story mode and open **F4 → Lua mods → Borealis Alpha**. Go outdoors and select **Check sky status** to see how many fields the game accepted.

Upgrading? Keep `store.json` and replace the other files in the Borealis folder. Compatible settings carry over. Choose **Reset night palette** to try the new defaults.

## Change the night scene

Open **Borealis Alpha → Night scene**, select a name and press **Enter**. The selection is saved immediately. Choose **Current selection** to confirm. Try **Deep Field** for close-packed stars, **Jade Eclipse** for green airglow or **Blood Moon** for a warm lunar tint with Steady mode off.

![Ten night presets with moon tints and four twilight colour ramps](docs/palettes.svg)

*Colour swatches illustrate settings. Moon tint and size controls require Steady mode off.*

## Daytime skies

| Day | Character | Cirrus |
| --- | --- | ---: |
| Trade Winds | Deep blue with cool cloud light | 44% |
| Porcelain | Soft blue with warm highlights | 66% |
| Thunderheads | Slate sky with muted cloud light | 90% |
| Clear Air | Saturated blue with minimum high cloud | 0% |
| Lagoon | Turquoise scattering with cool cloud fill | 28% |
| Apricot Haze | Soft sunlight and warm cloud light | 52% |

**Page Up** cycles night palettes. **Page Down** toggles all effects. Try **Lighting → Night palette** to preview the colours during daylight. The sun and game clock keep their real positions, so test the stars after dark.

## If the sky flickers

Keep **Steady mode** on. Use **Page Down** with the menu closed to compare the same view with all Borealis changes released. If the flicker stops, try switching off Airglow or Stars separately in **Game controls**. When [reporting a problem](https://github.com/aFasfq/Borealis/issues), include your renderer, game time, selected scene and the numbers from **Check sky status**.

## How it works

- Up to 32 timecycle fields control sky scattering, airglow, stars, cloud lighting and moon colour. No screen drawing, shader installation or game archive edits.
- Cirrus density affects high cloud. The weather system still determines low cloud, rain and storms.
- Borealis skips unavailable fields and retries. **Check sky status** writes per-field details to `ViceHook.log`.
- If another mod controls clouds, switch off **Cirrus and cloud lighting**. Disabling Borealis releases its own overrides.

## Verification

Tested offline with Lua 5.4 and the ViceHook 0.28.1 and 0.36.0 simulators. Field names were checked against [RAGE Tools timecycle metadata](https://github.com/ragetools/vi-data/blob/HEAD/timecycles.json). Support can vary by build. Live flicker and appearance still need testing on both Tequila renderers. Airglow and star clouds use existing game features. There are no custom ribbon or spiral textures.

<details>
<summary>Build and test the alpha</summary>

```sh
python -m pip install lupa
python tools/check.py
python tools/sdk_test.py PATH_TO_UNPACKED_VICEHOOK
python tools/package.py
```

The optional SDK test uses ViceHook's fake game. Pass a local timecycles.json to tools/check.py to check the field names. CI runs the standalone checks and packages only five files. The packager requires an alpha suffix.

</details>
