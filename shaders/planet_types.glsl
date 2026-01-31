// ============================================================================
// Planet Type Definitions
// Different planet types with unique characteristics
// ============================================================================

const int PLANET_TYPE_EARTH = 0;
const int PLANET_TYPE_DESERT = 1;
const int PLANET_TYPE_ICE = 2;
const int PLANET_TYPE_GAS_GIANT = 3;
const int PLANET_TYPE_LAVA = 4;

// ============================================================================
// Desert Planet
// ============================================================================

vec3 getDesertColor(float height, vec3 normal, vec3 lightDir, vec3 worldPos) {
    vec3 color;
    
    // Desert biomes
    if (height < 0.05) {
        // Rare water (oasis)
        color = vec3(0.1, 0.3, 0.4);
    } else if (height < 0.15) {
        // Light sand dunes
        float dune = simplexNoise3D(worldPos * 5.0) * 0.5 + 0.5;
        color = mix(vec3(0.9, 0.8, 0.6), vec3(0.95, 0.85, 0.7), dune);
    } else if (height < 0.30) {
        // Dark sand / rock
        color = vec3(0.7, 0.6, 0.4);
        color += vec3(0.05) * turbulence(worldPos * 8.0, 3);
    } else {
        // Rocky mountains
        color = vec3(0.5, 0.4, 0.3);
        color += vec3(0.08) * turbulence(worldPos * 12.0, 3);
    }
    
    // Strong sunlight
    float ndotl = max(dot(normal, lightDir), 0.0);
    color *= (0.2 + 0.8 * ndotl);
    
    return color;
}

// ============================================================================
// Ice Planet
// ============================================================================

vec3 getIceColor(float height, vec3 normal, vec3 lightDir, vec3 worldPos) {
    vec3 color;
    
    // Ice biomes
    if (height < 0.08) {
        // Frozen ocean
        color = vec3(0.7, 0.8, 0.9);
        // Ice cracks
        float cracks = simplexNoise3D(worldPos * 20.0);
        color += vec3(0.0, 0.05, 0.1) * cracks;
    } else if (height < 0.20) {
        // Snow plains
        color = vec3(0.9, 0.95, 1.0);
    } else if (height < 0.35) {
        // Icy mountains
        float iceNoise = simplexNoise3D(worldPos * 10.0);
        color = mix(vec3(0.85, 0.9, 0.95), vec3(0.7, 0.75, 0.85), iceNoise * 0.5 + 0.5);
    } else {
        // Glacier peaks
        color = vec3(0.95, 0.98, 1.0);
    }
    
    // Cool lighting
    float ndotl = max(dot(normal, lightDir), 0.0);
    color *= (0.3 + 0.7 * ndotl);
    
    // Specular (ice is reflective)
    vec3 viewDir = normalize(vec3(0.0) - worldPos);
    vec3 halfDir = normalize(lightDir + viewDir);
    float spec = pow(max(dot(normal, halfDir), 0.0), 64.0);
    color += vec3(spec * 0.3);
    
    return color;
}

// ============================================================================
// Gas Giant
// ============================================================================

vec3 getGasGiantColor(float height, vec3 normal, vec3 lightDir, vec3 worldPos, float time) {
    // Get spherical coordinates for banding
    vec3 n = normalize(worldPos);
    float latitude = asin(n.y);  // -pi/2 to pi/2
    float longitude = atan(n.z, n.x);  // -pi to pi
    
    // Horizontal bands (like Jupiter)
    float band = latitude * 3.0;  // More bands
    
    // Add turbulence to bands
    float turb1 = simplexNoise3D(vec3(longitude * 2.0, band * 1.0, time * 0.1)) * 0.5;
    float turb2 = simplexNoise3D(vec3(longitude * 5.0, band * 2.0, time * 0.05)) * 0.3;
    
    band += turb1 + turb2;
    
    // Color bands (Jupiter-like colors)
    float bandPattern = sin(band * 4.0) * 0.5 + 0.5;
    
    vec3 color1 = vec3(0.9, 0.7, 0.5);  // Light beige
    vec3 color2 = vec3(0.7, 0.5, 0.3);  // Orange
    vec3 color3 = vec3(0.5, 0.3, 0.2);  // Dark brown
    
    vec3 color;
    if (bandPattern < 0.33) {
        color = mix(color3, color2, bandPattern * 3.0);
    } else if (bandPattern < 0.66) {
        color = mix(color2, color1, (bandPattern - 0.33) * 3.0);
    } else {
        color = mix(color1, color2, (bandPattern - 0.66) * 3.0);
    }
    
    // Great Red Spot (optional feature)
    float spotDist = length(vec2(longitude - 0.5, latitude - 0.2));
    if (spotDist < 0.4) {
        vec3 redSpot = vec3(0.8, 0.3, 0.2);
        float spotMix = smoothstep(0.4, 0.2, spotDist);
        color = mix(color, redSpot, spotMix);
    }
    
    // Atmospheric lighting (no hard shadows, gas is translucent)
    float ndotl = dot(normal, lightDir) * 0.5 + 0.5;  // Wrap lighting
    color *= (0.5 + 0.5 * ndotl);
    
    return color;
}

// ============================================================================
// Lava Planet
// ============================================================================

vec3 getLavaColor(float height, vec3 normal, vec3 lightDir, vec3 worldPos, float time) {
    vec3 color;
    
    // Lava flow animation
    float flow = simplexNoise3D(worldPos * 3.0 + vec3(0.0, time * 0.2, 0.0));
    
    if (height < 0.10) {
        // Active lava
        float lavaIntensity = flow * 0.5 + 0.5;
        color = mix(vec3(0.8, 0.2, 0.0), vec3(1.0, 0.9, 0.2), lavaIntensity);
        color *= 2.0;  // Emissive
    } else if (height < 0.25) {
        // Cooling lava / volcanic rock
        color = vec3(0.3, 0.1, 0.05);
        // Glowing cracks
        float cracks = turbulence(worldPos * 15.0, 4);
        if (cracks > 0.6) {
            color += vec3(0.8, 0.3, 0.0) * (cracks - 0.6) * 5.0;
        }
    } else {
        // Volcanic mountains
        color = vec3(0.2, 0.15, 0.1);
        color += vec3(0.05) * turbulence(worldPos * 10.0, 3);
    }
    
    // Minimal ambient (dark planet)
    float ndotl = max(dot(normal, lightDir), 0.0);
    color *= (0.1 + 0.9 * ndotl);
    
    return color;
}

// ============================================================================
// Master Function: Get Color by Planet Type
// ============================================================================

vec3 getPlanetTypeColor(
    int planetType,
    float height,
    vec3 normal,
    vec3 lightDir,
    vec3 worldPos,
    vec3 viewDir,
    float time
) {
    if (planetType == PLANET_TYPE_DESERT) {
        return getDesertColor(height, normal, lightDir, worldPos);
    } else if (planetType == PLANET_TYPE_ICE) {
        return getIceColor(height, normal, lightDir, worldPos);
    } else if (planetType == PLANET_TYPE_GAS_GIANT) {
        return getGasGiantColor(height, normal, lightDir, worldPos, time);
    } else if (planetType == PLANET_TYPE_LAVA) {
        return getLavaColor(height, normal, lightDir, worldPos, time);
    } else {
        // PLANET_TYPE_EARTH - default (already implemented in main)
        return vec3(0.3, 0.5, 0.3);  // Fallback
    }
}
