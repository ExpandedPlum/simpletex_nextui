# SimpleTex LCD NextUI Shader

A simple, procedurally textured LCD shader for the **Trimui Brick (NextUI/minarch)** emulation handheld. Adds authentic LCD grid effects and warm paper texture to retro game graphics.

## Features

- **Procedural paper texture** — No external PNG files required (NextUI/minarch compatible)
- **LCD grid effect** — Simulates classic LCD screen appearance
- **Colour temperature control** — Adjust paper warmth from cool blue-white to warm sepia
- **Two scaling variants** — Choose between aspect ratio or integer pixel scaling
- **Fully customizable** — 9 adjustable parameters for fine-tuning the look

## Installation

Place the shader files in your NextUI/minarch shader directory:

```
~/Shaders
  ├── simpletex_lcd_nextui_aspect.cfg
  └── simpletex_lcd_nextui_integer.cfg
~/Shaders/glsl
   ├── simpletex_lcd_nextui_aspect.glsl
   ├── simpletex_lcd_nextui_integer.glsl

```

Select the appropriate variant in your emulator configuration.

## Which Variant Should I Use?

### `simpletex_lcd_nextui_aspect.glsl` (Aspect Ratio Scaling)
Use this if your display doesn't use integer pixel scaling (e.g., 1920×1440 output from 320×240 input).
- **Pros:** Works at any resolution, smooth LCD grid
- **Cons:** Grid may appear slightly wavy at non-integer scales
- Finer parameter adjustments (0.01 step)

### `simpletex_lcd_nextui_integer.glsl` (Integer Scaling)
Use this if your display uses integer pixel scaling (e.g., 1920×1440 output from 320×240 input at exactly 6× scale).
- **Pros:** Sharp, clean pixel-perfect LCD grid
- **Cons:** Only works well at exact integer scales
- Coarser parameter adjustments (0.05 step)

## Parameters

| Parameter | Default | Range | Description |
|-----------|---------|-------|-------------|
| **Grid Intensity** | 0.80 | 0.0–1.0 | Overall opacity/strength of the LCD grid lines |
| **Grid Width** | 0.80 | 0.0–1.0 | Width of the lit pixel areas (higher = thinner grid gaps) |
| **Grid Bias** | 0.50 | 0.0–1.0 | Luminosity-based masking (0 = always show grid, 1 = hide grid on dark areas) |
| **Darken Grid** | 0.10 | 0.0–1.0 | Colour of the grid lines (0 = white gaps, 1 = black gaps) |
| **Darken Colours** | 0.50 | 0.0–2.0 | Gamma darkening applied to source image before processing |
| **Background Intensity** | 1.00 | 0.0–1.0 | How strongly the paper texture blends with the image |
| **Paper Grain Intensity** | 0.20 | 0.0–1.0 | Amplitude/strength of procedural paper grain texture |
| **Paper Grain** | 1.0 | 0.0–1.0 | Toggle paper grain on (1.0) or off (0.0) |
| **Paper Warmth** | 0.50 | 0.0–1.0 | Colour temperature of paper (0 = cool/blue-white, 1 = warm/sepia) |

## Technical Details

### Grid Methods

- **Aspect variant** — Uses sine-wave grid generation (lcd3x method) for smooth results at any scale
- **Integer variant** — Uses polynomial line-weighting equation (zfast_lcd_standard method) for sharp pixel-perfect grids

### Procedural Texture

The paper background is generated procedurally using 3-octave fractal noise, eliminating the need for external texture files. The noise is computed at output resolution and scaled according to the user's grain parameters.

### Colour Space

- Paper colours interpolate across a blue-white-to-sepia spectrum controlled by the **Paper Warmth** parameter
- Luminosity calculations use ITU BT.709 standard RGB weighting
- All output is gamma-corrected and clamped to valid [0, 1] range

## Credits

Based on:
- **simpletex_lcd_720p** by jdgleaver
- **lcd3x** grid effect by Gigaherz (public domain)
- **zfast_lcd_standard** line-weighting equation by Greg Hogan / SoltanGris42 (Copyright © 2017)
- **Unofficial pixel transparency port** by SkyWalker541 and Dr. Flarp (basis for procedural grain mathematics)

Adapted for Trimui Brick / NextUI by replacing external PNG texture with procedural noise generator (NextUI/minarch do not support `.glslp` preset files or external texture loading).

## License

This program is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation; either version 2 of the License, or (at your option) any later version.

See the header comments in the `.glsl` files for full GPL notice.