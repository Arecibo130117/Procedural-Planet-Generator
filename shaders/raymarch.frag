#version 430 core

in vec2 TexCoord;
out vec4 FragColor;

// ============================================================================
// Uniforms
// ============================================================================

uniform vec3 cameraPos;
uniform mat4 invViewProj;
uniform float time;
uniform vec3 sunDir;
uniform float planetRadius;
uniform float atmoRadius;
uniform int seed;
uniform float scatterIntensity;
uniform int noiseOctaves;
uniform float terrainHeight;
uniform vec2 resolution;

// Cloud controls
uniform bool enableClouds;
uniform float cloudCoverage;
uniform float cloudIntensity;

// Ocean controls (v1.2.0)
uniform bool enableOceanWaves;
uniform float waveAmplitude;

// Planet type (v2.0.0)
uniform int planetType;

// Rings (v2.0.0)
uniform bool enableRings;

// ============================================================================
// Include external GLSL libraries
// ============================================================================

// Noise functions
#include "noise.glsl"

// Atmospheric scattering
#include "scattering.glsl"

// Cloud rendering
#include "clouds.glsl"

// Ocean rendering
#include "ocean.glsl"

// Planet types
#include "planet_types.glsl"

// Planetary rings
#include "rings.glsl"

// ============================================================================
// Utility Functions
// ============================================================================

// Sphere SDF
float sdSphere(vec3 p, vec3 center, float radius) {
    return length(p - center) - radius;
}

// Soft minimum (smooth union)
float smin(float a, float b, float k) {
    float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
    return mix(b, a, h) - k * h * (1.0 - h);
}

// ============================================================================
// Terrain Generation
// ============================================================================

// Get terrain height at position (uses fBm noise)
float getTerrainHeight(vec3 pos) {
    // Seed offset for unique planet generation
    vec3 seedOffset = vec3(float(seed) * 0.1, float(seed) * 0.05, float(seed) * 0.08);
    
    // Multi-octave noise for terrain
    vec3 p = pos * 0.8 + seedOffset;
    float n = fbm(p, noiseOctaves);
    
    // Add some turbulence for more dramatic features
    float turb = turbulence(p * 0.5, 4) * 0.3;
    
    // Combine and normalize to [0, 1]
    float height = (n * 0.7 + turb * 0.3) * 0.5 + 0.5;
    
    return height * terrainHeight;
}

// Apply displacement to sphere surface
vec3 displaceSurface(vec3 pos) {
    float height = getTerrainHeight(pos);
    return pos + normalize(pos) * height;
}

// ============================================================================
// Biome Coloring
// ============================================================================

// Get surface color based on height (biome mapping)
vec3 getSurfaceColor(float height, vec3 normal, vec3 lightDir, vec3 worldPos, vec3 viewDir) {
    vec3 color;
    
    // Height-based biome selection
    if (height < 0.02) {
        // Deep ocean - use Gerstner waves if enabled
        if (enableOceanWaves) {
            vec3 skyColor = vec3(0.3, 0.5, 0.8);  // Approximate sky
            color = renderOcean(worldPos, viewDir, lightDir, time, seed, skyColor);
            
            // Apply foam
            vec3 disp, waveNormal;
            getOceanSurface(worldPos, time, seed, disp, waveNormal);
            color = applyOceanFoam(color, waveNormal, worldPos, time);
        } else {
            color = vec3(0.0, 0.067, 0.133);  // #001122
        }
    } else if (height < 0.05) {
        // Shallow ocean
        if (enableOceanWaves) {
            vec3 skyColor = vec3(0.3, 0.5, 0.8);
            color = renderOcean(worldPos, viewDir, lightDir, time, seed, skyColor);
            // Blend with shallow water color
            vec3 shallowTint = vec3(0.0, 0.4, 0.6);
            color = mix(color, shallowTint, 0.3);
        } else {
            color = vec3(0.0, 0.267, 0.533);  // #004488
            color += vec3(0.02) * simplexNoise3D(normal * 20.0);
        }
    } else if (height < 0.08) {
        // Beach/sand
        color = vec3(0.761, 0.698, 0.502);  // #c2b280
    } else if (height < 0.15) {
        // Low vegetation/grassland
        color = vec3(0.29, 0.44, 0.26);  // #4a7043
        // Add some grass texture
        color += vec3(0.03) * simplexNoise3D(normal * 15.0);
    } else if (height < 0.25) {
        // Forest
        color = vec3(0.22, 0.35, 0.18);  // Darker green
    } else if (height < 0.35) {
        // Highland/rocky
        color = vec3(0.545, 0.353, 0.169);  // #8b5a2b
        // Add rock texture
        color += vec3(0.05) * turbulence(normal * 10.0, 3);
    } else {
        // Mountain peaks/snow
        float snowFactor = smoothstep(0.35, 0.5, height);
        vec3 rockColor = vec3(0.5, 0.5, 0.5);
        vec3 snowColor = vec3(0.95, 0.95, 0.98);
        color = mix(rockColor, snowColor, snowFactor);
    }
    
    // Simple diffuse lighting (skip for ocean with waves, already lit)
    if (height >= 0.05 || !enableOceanWaves) {
        float ndotl = max(dot(normal, lightDir), 0.0);
        float ambient = 0.3;
        float diffuse = ndotl * 0.7;
        
        color *= (ambient + diffuse);
        
        // Add subtle specular for static water
        if (height < 0.05 && !enableOceanWaves) {
            vec3 viewDirLocal = normalize(cameraPos);
            vec3 halfDir = normalize(lightDir + viewDirLocal);
            float spec = pow(max(dot(normal, halfDir), 0.0), 32.0);
            color += vec3(spec * 0.5);
        }
    }
    
    return color;
}

// ============================================================================
// Normal Calculation
// ============================================================================

// Calculate surface normal using finite differences
vec3 calculateNormal(vec3 pos) {
    const float epsilon = 0.001;
    
    float h = getTerrainHeight(pos);
    float hx = getTerrainHeight(pos + vec3(epsilon, 0.0, 0.0));
    float hy = getTerrainHeight(pos + vec3(0.0, epsilon, 0.0));
    float hz = getTerrainHeight(pos + vec3(0.0, 0.0, epsilon));
    
    vec3 gradient = vec3(hx - h, hy - h, hz - h) / epsilon;
    
    // Combine with sphere normal
    vec3 sphereNormal = normalize(pos);
    vec3 perturbedNormal = sphereNormal - gradient;
    
    return normalize(perturbedNormal);
}

// ============================================================================
// Raymarching
// ============================================================================

const int MAX_STEPS = 180;
const float MAX_DIST = 100.0;
const float SURF_DIST = 0.001;

// Scene SDF (sphere with displacement)
float sceneSDF(vec3 p) {
    // Base sphere
    float sphere = sdSphere(p, vec3(0.0), planetRadius);
    
    // Add terrain displacement (approximate)
    // For SDF, we use a simplified height map
    if (sphere < terrainHeight * 2.0) {
        float height = getTerrainHeight(normalize(p) * planetRadius);
        sphere -= height * 0.8;  // Approximate displacement
    }
    
    return sphere;
}

// Raymarch to find surface
float raymarch(vec3 ro, vec3 rd) {
    float dO = 0.0;
    
    for (int i = 0; i < MAX_STEPS; i++) {
        vec3 p = ro + rd * dO;
        float dS = sceneSDF(p);
        dO += dS;
        
        if (dO > MAX_DIST || abs(dS) < SURF_DIST) break;
    }
    
    return dO;
}

// ============================================================================
// Main Rendering
// ============================================================================

void main() {
    // Normalized device coordinates
    vec2 uv = TexCoord * 2.0 - 1.0;
    uv.x *= resolution.x / resolution.y;
    
    // Ray direction (perspective projection)
    vec4 clipSpace = vec4(uv, -1.0, 1.0);
    vec4 viewSpace = invViewProj * clipSpace;
    vec3 rayDir = normalize(viewSpace.xyz);
    
    vec3 rayOrigin = cameraPos;
    
    // Background (stars/space)
    vec3 backgroundColor = vec3(0.01, 0.01, 0.02);
    
    // Add some stars
    float stars = pow(simplexNoise3D(rayDir * 100.0) * 0.5 + 0.5, 20.0);
    backgroundColor += vec3(stars * 0.5);
    
    // ========================================================================
    // 1. Raymarch to find planet surface
    // ========================================================================
    
    float dist = raymarch(rayOrigin, rayDir);
    
    vec3 finalColor = backgroundColor;
    vec4 scattering = vec4(0.0);
    
    // ========================================================================
    // 2. If hit planet surface
    // ========================================================================
    
    if (dist < MAX_DIST) {
        vec3 hitPos = rayOrigin + rayDir * dist;
        
        // Get terrain properties
        vec3 surfacePos = normalize(hitPos) * planetRadius;
        vec3 displacedPos = displaceSurface(surfacePos);
        
        float height = length(displacedPos) - planetRadius;
        vec3 normal = calculateNormal(surfacePos);
        
        // Get surface color (with planet type and ocean waves support)
        vec3 surfaceColor;
        if (planetType == 0) {  // Earth-like
            surfaceColor = getSurfaceColor(height, normal, sunDir, surfacePos, rayDir);
        } else {
            // Other planet types
            surfaceColor = getPlanetTypeColor(planetType, height, normal, sunDir, surfacePos, rayDir, time);
        }
        
        // Compute atmospheric scattering from surface to camera
        scattering = computeAtmosphericScattering(
            rayOrigin,
            rayDir,
            sunDir,
            planetRadius,
            atmoRadius,
            scatterIntensity * 20.0
        );
        
        // Apply limb darkening for more realism
        float limb = limbDarkening(normal, rayDir, 0.5);
        surfaceColor *= (0.7 + 0.3 * limb);
        
        // Apply ring shadow on planet (v2.0.0)
        if (enableRings) {
            float ringShadow = getRingShadowOnPlanet(surfacePos, sunDir);
            surfaceColor *= ringShadow;
        }
        
        // Combine surface color with scattering
        // Surface color is attenuated by transmittance, then add in-scattered light
        finalColor = surfaceColor * scattering.a + scattering.rgb;
        
        // ====================================================================
        // 2.5. Render clouds above surface
        // ====================================================================
        if (enableClouds) {
            vec4 clouds = renderClouds(
                rayOrigin,
                rayDir,
                planetRadius,
                dist,  // Only render clouds up to surface
                sunDir,
                time,
                seed,
                cloudIntensity
            );
            
            // Blend clouds on top of surface
            if (clouds.a > 0.01) {
                finalColor = mix(finalColor, clouds.rgb, clouds.a);
            }
        }
        
        // ====================================================================
        // 2.6. Render rings (between camera and planet)
        // ====================================================================
        if (enableRings) {
            vec4 rings = renderRings(rayOrigin, rayDir, sunDir, vec3(0.0), planetRadius);
            if (rings.a > 0.01) {
                finalColor = mix(finalColor, rings.rgb, rings.a);
            }
        }
    } 
    // ========================================================================
    // 3. If no hit, render pure atmospheric scattering (sky)
    // ========================================================================
    else {
        scattering = computeAtmosphericScattering(
            rayOrigin,
            rayDir,
            sunDir,
            planetRadius,
            atmoRadius,
            scatterIntensity * 25.0  // Slightly stronger for sky
        );
        
        // Blend scattering with background
        finalColor = backgroundColor * scattering.a + scattering.rgb;
        
        // ====================================================================
        // 3.5. Render clouds in space (if looking at planet from outside)
        // ====================================================================
        if (enableClouds) {
            vec4 clouds = renderClouds(
                rayOrigin,
                rayDir,
                planetRadius,
                MAX_DIST,
                sunDir,
                time,
                seed,
                cloudIntensity
            );
            
            // Blend clouds
            if (clouds.a > 0.01) {
                finalColor = mix(finalColor, clouds.rgb, clouds.a);
            }
        }
        
        // ====================================================================
        // 3.6. Render rings (in space, behind planet)
        // ====================================================================
        if (enableRings) {
            vec4 rings = renderRings(rayOrigin, rayDir, sunDir, vec3(0.0), planetRadius);
            if (rings.a > 0.01) {
                finalColor = mix(finalColor, rings.rgb, rings.a);
            }
        }
        
        // Add sun disk
        float sunDot = dot(rayDir, sunDir);
        if (sunDot > 0.9998) {  // Very tight cone
            float sunIntensity = smoothstep(0.9998, 0.9999, sunDot);
            finalColor += vec3(1.0, 0.95, 0.8) * sunIntensity * 10.0;
        }
    }
    
    // ========================================================================
    // 4. Post-processing
    // ========================================================================
    
    // Tone mapping (simple Reinhard)
    finalColor = finalColor / (finalColor + vec3(1.0));
    
    // Gamma correction
    finalColor = pow(finalColor, vec3(1.0 / 2.2));
    
    // Slight contrast boost
    finalColor = (finalColor - 0.5) * 1.1 + 0.5;
    finalColor = clamp(finalColor, 0.0, 1.0);
    
    FragColor = vec4(finalColor, 1.0);
}
