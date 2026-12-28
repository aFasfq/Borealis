<div align="center">

![Borealis · ViceHook sky controls · Alpha](docs/borealis.svg)

**Native sky lighting for GTA VI story mode**

[**Download Alpha 1**](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.1/Borealis-1.2.0-alpha.1.zip) · [All releases](https://github.com/aFasfq/Borealis/releases) · [Controls](scripts/Borealis/README.md) · [Report an issue](https://github.com/aFasfq/Borealis/issues)

</div>

Choose a daytime sky and a night palette. Borealis follows the game clock through dawn and dusk. At night, light drifts between two colours while the game renders the moon, cirrus and stars.

> **Alpha 1** removes the overlay completely. The aurora effect uses shifting airglow. The galaxy control brightens the existing star cloud. This build adds no ribbon geometry or spiral textures. Live appearance and performance still need testing.

## Install in Tequila

1. Install [ViceHook](https://github.com/0x000NULL/vicehook) with ViceMenu. ViceLua alone supports saved settings and hotkeys.
2. With the game closed, extract the [alpha ZIP](https://github.com/aFasfq/Borealis/releases/download/v1.2.0-alpha.1/Borealis-1.2.0-alpha.1.zip) into the **mods** folder beside **tequila.exe**. Classic and Experimental Native PC share this folder. Check for `mods/scripts/Borealis/main.lua`.
3. Launch story mode and open **F4 → Lua mods → Borealis Alpha**. Go outdoors and select **Check sky status** to see how many fields the game accepted.

Upgrading? Keep `store.json` and replace the other files in the Borealis folder. Compatible settings carry over. Choose **Reset night palette** to try the new defaults.

## Pick a sky

| Day | Character | Cirrus |
| --- | --- | ---: |
| Trade Winds | Deep blue with cool cloud light | 44% |
| Porcelain | Soft blue with warm highlights | 66% |
| Thunderheads | Slate sky with muted cloud light | 90% |
| Clear Air | Saturated blue with minimum high cloud | 0% |

![The seven night palettes and their airglow colours](docs/palettes.svg)

**Page Up** cycles night palettes. **Page Down** toggles all effects. Try **Lighting → Night palette** to preview the colours during daylight. The sun and game clock keep their real positions, so test the stars after dark.

## How it works

- Up to 25 timecycle fields control sky scattering, airglow, stars, cloud lighting and moon colour. No screen drawing, shader installation or game archive edits.
- Cirrus density affects high cloud. The weather system still determines low cloud, rain and storms.
- Borealis skips unavailable fields and retries. **Check sky status** writes per-field details to `ViceHook.log`.
- If another mod controls clouds, switch off **Cirrus and cloud lighting**. Disabling Borealis releases its own overrides.

## Verification

Tested offline with Lua 5.4 and the ViceHook 0.28.1 and 0.36.0 simulators. Field names were checked against [RAGE Tools timecycle metadata](https://github.com/ragetools/vi-data/blob/HEAD/timecycles.json). Support can vary by build. The artwork illustrates colour choices.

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
