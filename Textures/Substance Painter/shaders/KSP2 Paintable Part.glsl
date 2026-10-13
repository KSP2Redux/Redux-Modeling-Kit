//- KSP2 Redux Paintable Part preview for Substance 3D Painter
//- ==========================================================
//-
//- Draws a part the way the KSP2/Parts/Paintable shader draws it in game: the base and accent paint layers over
//- the base colour, the metallic and smoothness the paint takes away, and the emission map.
//-
//- The paint mask is read from the channels the "KSP2 Part" export preset packs into the _pm texture:
//-   User0 -> R  accent paint mask
//-   User1 -> G  base paint mask
//-   User2 -> B  paint shade, multiplies both paint colours
//-   User3 -> A  paint smoothness, used only when the material's smoothness override is on
//-
//- Unity imports _m and _pm as sRGB textures, so by default the colour channels of both are decoded the same way
//- here: a mask value of 0.5 paints about a fifth of the way in game. Alpha channels are never decoded.
//-
//- Where no layer covers a paint mask channel, the channel is empty, but the export still has to write something
//- there, and the exported _pm comes out white. The preview therefore draws empty paint mask channels as white too:
//- fully painted, the way the part looks in game. Give every pm channel a value everywhere, for example with a fill
//- layer at the bottom of the stack.

import lib-pbr.glsl
import lib-bent-normal.glsl
import lib-emissive.glsl
import lib-pom.glsl
import lib-utils.glsl

//: param auto channel_basecolor
uniform SamplerSparse basecolor_tex;
//: param auto channel_roughness
uniform SamplerSparse roughness_tex;
//: param auto channel_metallic
uniform SamplerSparse metallic_tex;
//: param auto channel_specularlevel
uniform SamplerSparse specularlevel_tex;
//: param auto channel_user0
uniform SamplerSparse accent_mask_tex;
//: param auto channel_user1
uniform SamplerSparse base_mask_tex;
//: param auto channel_user2
uniform SamplerSparse paint_shade_tex;
//: param auto channel_user3
uniform SamplerSparse paint_smoothness_tex;

//: param custom { "default": [0.4418, 0.4431, 0.5176], "label": "Accent paint", "widget": "color", "group": "Paint" }
uniform vec3 accent_paint;
//: param custom { "default": 1.0, "label": "Accent paint strength", "min": 0.0, "max": 1.0, "group": "Paint" }
uniform float accent_strength;
//: param custom { "default": [0.6549, 0.6667, 0.6863], "label": "Base paint", "widget": "color", "group": "Paint" }
uniform vec3 base_paint;
//: param custom { "default": 1.0, "label": "Base paint strength", "min": 0.0, "max": 1.0, "group": "Paint" }
uniform float base_strength;
//: param custom { "default": false, "label": "Paint smoothness override", "group": "Paint" }
uniform bool smoothness_override;
//: param custom { "default": 1.0, "label": "Paint smoothness scale", "min": 0.0, "max": 1.0, "group": "Paint" }
uniform float paint_gloss_scale;
//: param custom { "default": true, "label": "Decode _m and _pm as sRGB, like Unity", "group": "Preview" }
uniform bool decode_srgb;
//: param custom { "default": false, "label": "Show paint mask (red accent, green base)", "group": "Preview" }
uniform bool show_mask;

// A colour channel of _m or _pm as the game shader receives it.
float importedChannel(float value)
{
  return decode_srgb ? sRGB2linear(value) : value;
}

// A paint mask channel as the export writes it. Painter stores a grey channel as its value premultiplied by its
// coverage in r, and the coverage in g, and the export fills uncovered pixels with white.
float exportedPaintMask(SamplerSparse channel, SparseCoord coord)
{
  vec2 sampled = textureSparse(channel, coord).rg;
  return sampled.r + (1.0 - sampled.g);
}

void shade(V2F inputs)
{
  vec3 viewTS = worldSpaceToTangentSpace(getEyeVec(inputs.position), inputs);
  applyParallaxOffset(inputs, viewTS);

  vec3 baseColor = getBaseColor(basecolor_tex, inputs.sparse_coord);
  float roughness = getRoughness(roughness_tex, inputs.sparse_coord);
  float metallic = getMetallic(metallic_tex, inputs.sparse_coord);
  float specularLevel = getSpecularLevel(specularlevel_tex, inputs.sparse_coord);

  float accentMask = importedChannel(exportedPaintMask(accent_mask_tex, inputs.sparse_coord));
  float baseMask = importedChannel(exportedPaintMask(base_mask_tex, inputs.sparse_coord));
  float paintShade = importedChannel(exportedPaintMask(paint_shade_tex, inputs.sparse_coord));
  float paintSmoothness = exportedPaintMask(paint_smoothness_tex, inputs.sparse_coord);

  // The base layer goes on first and the accent layer over it, both shaded by the paint shade.
  float accentWeight = accent_strength * accentMask;
  float baseWeight = base_strength * baseMask;
  vec3 paintedBase = mix(baseColor, sRGB2linear(base_paint) * paintShade, baseWeight);
  vec3 albedo = mix(paintedBase, sRGB2linear(accent_paint) * paintShade, accentWeight);
  float paint = max(accentWeight, baseWeight);

  // Paint takes the metal away. The smoothness comes from the glossiness in _m alpha, and paint moves it toward
  // the paint smoothness only when the material overrides it.
  metallic = importedChannel(metallic) * (1.0 - paint);
  float gloss = 1.0 - roughness;
  float paintedGloss = smoothness_override ? paintSmoothness : gloss;
  roughness = 1.0 - mix(gloss, paintedGloss * paint_gloss_scale, paint);

  vec3 emission = pbrComputeEmissive(emissive_tex, inputs.sparse_coord);
  if (show_mask) {
    albedo = vec3(accentWeight, baseWeight, 0.0);
    metallic = 0.0;
    roughness = 1.0;
    emission = vec3(0.0);
  }

  vec3 diffColor = generateDiffuseColor(albedo, metallic);
  vec3 specColor = generateSpecularColor(specularLevel, albedo, metallic);

  float shadowFactor = getShadowFactor();
  float occlusion = getAO(inputs.sparse_coord, true, use_bent_normal);
  float specOcclusion = specularOcclusionCorrection(
    use_bent_normal ? shadowFactor : occlusion * shadowFactor,
    metallic,
    roughness);

  LocalVectors vectors = computeLocalFrame(inputs);
  computeBentNormal(vectors, inputs);

  emissiveColorOutput(emission);
  albedoOutput(diffColor);
  diffuseShadingOutput(occlusion * shadowFactor * envIrradiance(getDiffuseBentNormal(vectors)));
  specularShadingOutput(specOcclusion * pbrComputeSpecular(vectors, specColor, roughness, occlusion,
    getBentNormalSpecularAmount()));
}
