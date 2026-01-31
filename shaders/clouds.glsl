// ============================================================================
// Cloud Rendering Library
// 2D noise-based cloud layer for atmospheric effects
// ============================================================================

// Cloud parameters (will be uniforms)
const float CLOUD_LAYER_HEIGHT = 0.015;  // Height above planet surface
const float CLOUD_THICKNESS = 0.008;     // Thickness of cloud layer
const float CLOUD_COVERAGE = 0.5;        // 0.0 = no clouds, 1.0 = full coverage
const float CLOUD_SHARPNESS = 4.0;       // Edge sharpness

// ============================================================================
// 2D Noise for Clouds (simpler than 3D)
// ============================================================================

// Hash function for 2D
float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// 2D value noise
float valueNoise2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    
    // Smooth interpolation
    f = f * f * (3.0 - 2.0 * f);
    
    // Four corners
    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));
    
    // Bilinear interpolation
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// fBm for clouds (2D)
float cloudNoise(vec2 uv, int octaves) {
    float amplitude = 0.5;
    float frequency = 1.0;
    float sum = 0.0;
    float maxValue = 0.0;
    
    for (int i = 0; i < octaves; i++) {
        sum += amplitude * valueNoise2D(uv * frequency);
        maxValue += amplitude;
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    
    return sum / maxValue;
}

// ============================================================================
// Spherical UV mapping for clouds
// ============================================================================

vec2 sphericalUV(vec3 pos) {
    vec3 n = normalize(pos);
    float u = 0.5 + atan(n.z, n.x) / (2.0 * 3.14159265359);
    float v = 0.5 - asin(n.y) / 3.14159265359;
    return vec2(u, v);
}

// ============================================================================
// Cloud Density Calculation
// ============================================================================

// Get cloud density at a 3D position
// Returns 0.0 (no cloud) to 1.0 (full cloud)
float getCloudDensity(vec3 worldPos, float planetRadius, float time, int seed) {
    float distFromCenter = length(worldPos);
    float distFromSurface = distFromCenter - planetRadius;
    
    // Check if we're in cloud layer
    float cloudBottom = CLOUD_LAYER_HEIGHT;
    float cloudTop = CLOUD_LAYER_HEIGHT + CLOUD_THICKNESS;
    
    if (distFromSurface < cloudBottom || distFromSurface > cloudTop) {
        return 0.0;
    }
    
    // UV coordinates on sphere
    vec2 uv = sphericalUV(worldPos);
    
    // Animate clouds slowly
    uv.x += time * 0.01;
    
    // Add seed offset for variety
    uv += vec2(float(seed) * 0.01);
    
    // Multi-scale noise
    float noise1 = cloudNoise(uv * 3.0, 4);   // Large features
    float noise2 = cloudNoise(uv * 8.0, 3);   // Medium features
    float noise3 = cloudNoise(uv * 20.0, 2);  // Small details
    
    // Combine noises
    float cloudPattern = noise1 * 0.6 + noise2 * 0.3 + noise3 * 0.1;
    
    // Apply coverage (threshold)
    cloudPattern = smoothstep(1.0 - CLOUD_COVERAGE, 1.0, cloudPattern);
    
    // Apply sharpness
    cloudPattern = pow(cloudPattern, CLOUD_SHARPNESS);
    
    // Vertical density gradient (thicker at center of layer)
    float heightFactor = 1.0 - abs((distFromSurface - cloudBottom - CLOUD_THICKNESS * 0.5) / (CLOUD_THICKNESS * 0.5));
    heightFactor = smoothstep(0.0, 1.0, heightFactor);
    
    return cloudPattern * heightFactor;
}

// ============================================================================
// Cloud Rendering
// ============================================================================

// Raymarch through cloud layer
// Returns vec4(cloudColor.rgb, cloudAlpha)
vec4 renderClouds(
    vec3 rayOrigin,
    vec3 rayDir,
    float planetRadius,
    float maxDist,
    vec3 sunDir,
    float time,
    int seed,
    float intensity
) {
    // Cloud layer bounds
    float cloudInnerRadius = planetRadius + CLOUD_LAYER_HEIGHT;
    float cloudOuterRadius = planetRadius + CLOUD_LAYER_HEIGHT + CLOUD_THICKNESS;
    
    // Intersect with cloud layer
    vec2 tInner = raySphereIntersect(rayOrigin, rayDir, vec3(0.0), cloudInnerRadius);
    vec2 tOuter = raySphereIntersect(rayOrigin, rayDir, vec3(0.0), cloudOuterRadius);
    
    // No intersection
    if (tOuter.y < 0.0) {
        return vec4(0.0);
    }
    
    // Determine raymarch bounds
    float tStart = max(tOuter.x, 0.0);
    float tEnd = min(tOuter.y, maxDist);
    
    // If we're inside cloud layer
    if (tInner.x > 0.0 && tInner.x < tEnd) {
        tEnd = tInner.x;
    }
    
    if (tStart >= tEnd) {
        return vec4(0.0);
    }
    
    // Raymarch settings
    const int CLOUD_SAMPLES = 12;
    float stepSize = (tEnd - tStart) / float(CLOUD_SAMPLES);
    
    vec3 cloudColor = vec3(1.0);  // White clouds
    float cloudAlpha = 0.0;
    float transmittance = 1.0;
    
    // March through cloud layer
    for (int i = 0; i < CLOUD_SAMPLES; i++) {
        float t = tStart + float(i) * stepSize + stepSize * 0.5;
        vec3 pos = rayOrigin + rayDir * t;
        
        // Sample cloud density
        float density = getCloudDensity(pos, planetRadius, time, seed);
        
        if (density > 0.01) {
            // Lighting (simple diffuse + ambient)
            vec3 normal = normalize(pos);  // Approximate cloud normal
            float ndotl = max(dot(normal, sunDir), 0.0);
            
            // Self-shadowing approximation (less light penetrates thick clouds)
            float shadow = exp(-density * 2.0);
            
            vec3 litCloud = cloudColor * (0.4 + 0.6 * ndotl * shadow);
            
            // Accumulate color
            float alpha = density * stepSize * intensity * 80.0;
            alpha = clamp(alpha, 0.0, 1.0);
            
            cloudAlpha += transmittance * alpha;
            transmittance *= (1.0 - alpha);
            
            if (transmittance < 0.01) break;  // Early out
        }
    }
    
    // Final cloud color (white with slight blue tint)
    vec3 finalCloudColor = vec3(0.95, 0.97, 1.0);
    
    return vec4(finalCloudColor, cloudAlpha);
}

// ============================================================================
// Simple Cloud Overlay (cheaper, for distant views)
// ============================================================================

// Get cloud opacity at surface point (for cheap overlay)
float getCloudOpacity(vec3 surfacePos, float time, int seed) {
    vec2 uv = sphericalUV(surfacePos);
    uv.x += time * 0.01;
    uv += vec2(float(seed) * 0.01);
    
    float noise = cloudNoise(uv * 4.0, 3);
    return smoothstep(1.0 - CLOUD_COVERAGE, 1.0, noise);
}
