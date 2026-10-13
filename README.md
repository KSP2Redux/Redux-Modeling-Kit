# KSP2 Redux Modeling Kit

[![CC BY 4.0][cc-by-shield]][cc-by]

This repo contains premade assets, templates, and presets to help modders create 3D assets for KSP2 Redux.

## Texturing Software Presets

### InstaMAT Studio

Copy the [`Textures\InstaMAT\Templates\KSP2 Part.IMP`](./Textures/InstaMAT/Templates/KSP%202%20Part.IMP) file from this repo into the `Documents\InstaMAT\Library\Templates\` folder on your computer.

You will then be able to use the "**KSP 2 Part**" template when creating a new *Asset Texturing* project.

![InstaMAT-project-setup](./Images/InstaMAT_project_template.png)

### Substance 3D Painter

The Substance 3D Painter presets are composed of multiple files to be installed at various locations in the `Documents\Adobe\Adobe Substance 3D Painter\assets\` folder:

- [`Textures\Substance Painter\export-presets\KSP2 Part.spexp`](./Textures/Substance%20Painter/export-presets/KSP2%20Part.spexp) -> `export-presets\`
- [`Textures\Substance Painter\smart-materials\KSP2 Part.spsm`](./Textures/Substance%20Painter/smart-materials/KSP2%20Part.spsm) -> `smart-materials\`
- [`Textures\Substance Painter\templates\KSP2 Part.spt`](./Textures/Substance%20Painter/templates/KSP2%20Part.spt) -> `templates\`
- [`Textures\Substance Painter\shaders\KSP2 Paintable Part.glsl`](./Textures/Substance%20Painter/shaders/KSP2%20Paintable%20Part.glsl) -> `shaders\`

You can then use the "**KSP2 Part**" project template, Smart Material, and export preset.

![Substance-Painter-presets](./Images/SP_presets.png)

#### Paint preview

The "**KSP2 Paintable Part**" shader draws the part in the viewport the way the game's paintable part shader does, so you can see which areas take the vessel's paint colours. Select it in **Window > Views > Shader Settings**, by clicking the current shader's name at the top of that panel.

It reads the paint mask from the user channels that the export preset packs into the `_pm` texture:

| Channel | `_pm` | Meaning |
| --- | --- | --- |
| User0 | R | Accent paint mask |
| User1 | G | Base paint mask |
| User2 | B | Paint shade, multiplies both paint colours |
| User3 | A | Paint smoothness, used only when the material's smoothness override is on |

The shader's settings set the accent and base paint colours and strengths. **Show paint mask** draws the accent mask in red and the base mask in green. Unity imports `_m` and `_pm` as sRGB textures, so the shader decodes them the same way by default: a mask value of 0.5 paints only about a fifth of the way in game.

Where no layer covers a paint mask channel, the export still writes something there, and it comes out white: fully painted in game. The shader draws empty paint mask channels as white too, so a missing or transparent layer shows up as paint in the viewport. Give every pm channel a value everywhere, for example with a fill layer at the bottom of the stack.

## Pre-made models

The [`Models`](./Models/) folder contains standardized models for various elements of KSP2 Redux 3D assets.

---

## License

This work is licensed under a
[Creative Commons Attribution 4.0 International License][cc-by].

[![CC BY 4.0][cc-by-image]][cc-by]

[cc-by]: http://creativecommons.org/licenses/by/4.0/
[cc-by-image]: https://i.creativecommons.org/l/by/4.0/88x31.png
[cc-by-shield]: https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg
