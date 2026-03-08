/*
	simpletex_lcd_nextui_aspect - a simple, procedurally textured LCD shader for the
	Trimui Brick (NextUI). Designed for aspect ratio / non-integer scaling.
	
	Based on simpletex_lcd_720p by jdgleaver
	- Makes use of grid effect from lcd3x
	  [original lcd3x code written by Gigaherz and released into the public domain]
	
	Adapted for Trimui Brick / NextUI by removing .glslp dependency and replacing the
	external PNG paper texture with an equivalent procedural paper noise generator.
	(NextUI/minarch does not support .glslp preset files or external texture loading.)

	USAGE:
	- Use this variant for ASPECT / NON-INTEGER SCALING (sine-wave grid, even at any scale)
	- Use simpletex_lcd_nextui_integer.glsl for INTEGER SCALING

	This program is free software; you can redistribute it and/or modify it
	under the terms of the GNU General Public License as published by the Free
	Software Foundation; either version 2 of the License, or (at your option)
	any later version.
*/

#pragma parameter GRID_INTENSITY "Grid Intensity" 0.80 0.0 1.0 0.01
#pragma parameter GRID_WIDTH "Grid Width" 0.80 0.0 1.0 0.01
#pragma parameter GRID_BIAS "Grid Bias" 0.50 0.0 1.0 0.01
#pragma parameter DARKEN_GRID "Darken Grid" 0.10 0.0 1.0 0.01
#pragma parameter DARKEN_COLOUR "Darken Colours" 0.50 0.0 2.0 0.01
#pragma parameter BACKGROUND_INTENSITY "Background Intensity" 1.00 0.0 1.0 0.01
#pragma parameter PAPER_GRAIN_INTENSITY "Paper Grain Intensity" 0.20 0.0 1.0 0.01
#pragma parameter PAPER_GRAIN_ENABLE "Paper Grain" 1.0 0.0 1.0 1.0
#pragma parameter PAPER_WARMTH "Paper Warmth (Colour Temperature)" 0.50 0.0 1.0 0.01

#if defined(VERTEX)

#if __VERSION__ >= 130
#define COMPAT_VARYING out
#define COMPAT_ATTRIBUTE in
#define COMPAT_TEXTURE texture
#else
#define COMPAT_VARYING varying 
#define COMPAT_ATTRIBUTE attribute 
#define COMPAT_TEXTURE texture2D
#endif

#ifdef GL_ES
#ifdef GL_FRAGMENT_PRECISION_HIGH
#define COMPAT_PRECISION highp
#else
#define COMPAT_PRECISION mediump
#endif
#else
#define COMPAT_PRECISION
#endif

COMPAT_ATTRIBUTE COMPAT_PRECISION vec4 VertexCoord;
COMPAT_ATTRIBUTE COMPAT_PRECISION vec4 COLOR;
COMPAT_ATTRIBUTE COMPAT_PRECISION vec4 TexCoord;
COMPAT_VARYING COMPAT_PRECISION vec4 COL0;
COMPAT_VARYING COMPAT_PRECISION vec4 TEX0;
COMPAT_VARYING COMPAT_PRECISION vec2 InvInputSize;
COMPAT_VARYING COMPAT_PRECISION vec2 InvTextureSize;

uniform COMPAT_PRECISION mat4 MVPMatrix;
uniform COMPAT_PRECISION int FrameDirection;
uniform COMPAT_PRECISION int FrameCount;
uniform COMPAT_PRECISION vec2 OutputSize;
uniform COMPAT_PRECISION vec2 TextureSize;
uniform COMPAT_PRECISION vec2 InputSize;

void main()
{
	TEX0 = TexCoord * 1.0001;
	COL0 = COLOR;
	gl_Position = MVPMatrix * VertexCoord;
	InvInputSize = 1.0 / InputSize;
	InvTextureSize = 1.0 / TextureSize;
}

#elif defined(FRAGMENT)

#if __VERSION__ >= 130
#define COMPAT_VARYING in
#define COMPAT_TEXTURE texture
out vec4 FragColor;
#else
#define COMPAT_VARYING varying
#define FragColor gl_FragColor
#define COMPAT_TEXTURE texture2D
#endif

#ifdef GL_ES
#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;
#define COMPAT_PRECISION highp
#else
precision mediump float;
#define COMPAT_PRECISION mediump
#endif
#else
#define COMPAT_PRECISION
#endif

uniform COMPAT_PRECISION int FrameDirection;
uniform COMPAT_PRECISION int FrameCount;
uniform COMPAT_PRECISION vec2 OutputSize;
uniform COMPAT_PRECISION vec2 TextureSize;
uniform COMPAT_PRECISION vec2 InputSize;
uniform sampler2D Texture;
COMPAT_VARYING COMPAT_PRECISION vec4 TEX0;
COMPAT_VARYING COMPAT_PRECISION vec2 InvInputSize;
COMPAT_VARYING COMPAT_PRECISION vec2 InvTextureSize;

#ifdef PARAMETER_UNIFORM
uniform COMPAT_PRECISION float GRID_INTENSITY;
uniform COMPAT_PRECISION float GRID_WIDTH;
uniform COMPAT_PRECISION float GRID_BIAS;
uniform COMPAT_PRECISION float DARKEN_GRID;
uniform COMPAT_PRECISION float DARKEN_COLOUR;
uniform COMPAT_PRECISION float BACKGROUND_INTENSITY;
uniform COMPAT_PRECISION float PAPER_GRAIN_INTENSITY;
uniform COMPAT_PRECISION float PAPER_GRAIN_ENABLE;
uniform COMPAT_PRECISION float PAPER_WARMTH;
#else
#define GRID_INTENSITY 0.80
#define GRID_WIDTH 0.80
#define GRID_BIAS 0.50
#define DARKEN_GRID 0.10
#define DARKEN_COLOUR 0.50
#define BACKGROUND_INTENSITY 1.00
#define PAPER_GRAIN_INTENSITY 0.20
#define PAPER_GRAIN_ENABLE 1.0
#define PAPER_WARMTH 0.50
#endif

// Grid parameters (lcd3x sine-wave method — works evenly at any scale)
const float PI = 3.141592654;
const float WIDTH_FACTOR_MAX = 31.0;

// RGB -> Luminosity (ITU BT.709)
const float LUMA_R = 0.2126;
const float LUMA_G = 0.7152;
const float LUMA_B = 0.0722;

// === Procedural paper texture ===
// Replaces the external textured_paper.png from the original shader.
// Generates a warm, light paper grain at output-pixel resolution.

// Pseudo-random hash function. Returns a float in [0, 1) for the given 2D coordinate.
// Used as the noise primitive for paper grain generation.
float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 = p3 + vec3(dot(p3, p3.yzx + 33.33));
	return fract((p3.x + p3.y) * p3.z);
}

// Generates 3-octave fractal noise using the hash function.
// Output range: [0, 0.875] (0.5 + 0.25 + 0.125)
// Used as the basis for procedural paper grain texture.
float paperNoise(vec2 uv) {
	vec2 p = uv * 512.0;
	float n = 0.0;
	float amplitude = 0.5;
	float frequency = 1.0;
	// Unrolled for GLSL ES compatibility
	n += hash(p * frequency) * amplitude;
	amplitude *= 0.5; frequency *= 2.0;
	n += hash(p * frequency) * amplitude;
	amplitude *= 0.5; frequency *= 2.0;
	n += hash(p * frequency) * amplitude;
	return n;
}

// Generates a procedurally textured paper background colour.
// PAPER_WARMTH ranges from cool (0.0) to warm (1.0) on a blue-white-to-sepia spectrum.
// PAPER_GRAIN_ENABLE toggles grain on (1.0) or off (0.0).
// Returns RGB colour clamped to [0, 1] with grain texture applied.
vec3 generatePaperBackground(vec2 uv) {
	// Interpolate paper colour across cool-to-warm spectrum
	// Cool end: bluish-white paper (0.0) | Warm end: sepia-toned parchment (1.0)
	vec3 baseColor = mix(
		vec3(0.85, 0.88, 0.96),  // cool/blue-white
		vec3(0.96, 0.88, 0.70),  // warm/sepia
		PAPER_WARMTH
	);
	// Generate grain if enabled
	float grain = paperNoise(uv);
	float grainOffset = (grain - 0.4375) * PAPER_GRAIN_INTENSITY * PAPER_GRAIN_ENABLE;
	return clamp(baseColor + vec3(grainOffset), 0.0, 1.0);
}

void main()
{
	// Get current texture coordinate
	COMPAT_PRECISION vec2 imgPixelCoord = TEX0.xy * TextureSize;
	COMPAT_PRECISION vec2 imgCenterCoord = floor(imgPixelCoord) + vec2(0.5);

	// Get colour of current pixel
	COMPAT_PRECISION vec3 colour = COMPAT_TEXTURE(Texture, InvTextureSize * imgCenterCoord).rgb;

	// Darken colours (if required)
	colour = pow(colour, vec3(1.0 + DARKEN_COLOUR));

	// Generate grid pattern (lcd3x sine-wave method)
	// Note the 0.25 pixel offset — ensures grid lines occur *between* pixels
	COMPAT_PRECISION vec2 angle = 2.0 * PI * (imgPixelCoord - 0.25);

	COMPAT_PRECISION float wfactor = 1.0 + (WIDTH_FACTOR_MAX - (GRID_WIDTH * WIDTH_FACTOR_MAX));
	COMPAT_PRECISION float yfactor = (wfactor + sin(angle.y)) / (wfactor + 1.0);
	COMPAT_PRECISION float xfactor = (wfactor + sin(angle.x)) / (wfactor + 1.0);

	COMPAT_PRECISION float lineWeight = 1.0 - (yfactor * xfactor);

	// Grid adjustments phase 1: intensity
	lineWeight = lineWeight * GRID_INTENSITY;

	// Grid adjustments phase 2: bias by luminosity
	COMPAT_PRECISION float luma = (LUMA_R * colour.r) + (LUMA_G * colour.g) + (LUMA_B * colour.b);
	lineWeight = lineWeight * (luma + ((1.0 - luma) * (1.0 - GRID_BIAS)));

	// Apply grid
	colour = mix(colour, vec3(1.0 - DARKEN_GRID), lineWeight);

	// Sample procedural background at output-pixel resolution
	// (Uses the same coordinate mapping as the original PNG texture sampling)
	COMPAT_PRECISION vec2 bgPixelCoord = TEX0.xy * (OutputSize * InvInputSize) * TextureSize;
	bgPixelCoord = floor(bgPixelCoord) + vec2(0.5);
	COMPAT_PRECISION vec3 bgTexture = generatePaperBackground(bgPixelCoord / 2048.0) * colour;

	// Blend pixel with background based on luminosity
	// (lighter pixels == more visible paper texture)
	luma = (LUMA_R * colour.r) + (LUMA_G * colour.g) + (LUMA_B * colour.b);
	colour = mix(colour, bgTexture, luma * BACKGROUND_INTENSITY);

	FragColor = vec4(colour.rgb, 1.0);
}
#endif