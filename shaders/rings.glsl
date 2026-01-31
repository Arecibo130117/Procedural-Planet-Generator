// ============================================================================
// Planetary Rings (Saturn-style)
// Disk-based rings with gaps and texture
// ============================================================================

// Ring parameters
const float RING_INNER_RADIUS = 1.4;
const float RING_OUTER_RADIUS = 2.2;
const float RING_THICKNESS = 0.002;

// Cassini Division (gap in rings)
const float CASSINI_DIVISION_RADIUS = 1.7;
const float CASSINI_DIVISION_WIDTH = 0.05;

// ============================================================================
// Ring Intersection
// ============================================================================

// Intersect ray with ring disk
// Returns vec2(t_near, t_far) where ray intersects the ring plane
vec2 rayRingIntersect(vec3 rayOrigin, vec3 rayDir) {
    // Ring lies in XZ plane (Y = 0)
    float t = -rayOrigin.y / rayDir.y;
    
    if (t < 0.0) {
        return vec2(-1.0, -1.0);  // Behind camera
    }
    
    vec3 hitPoint = rayOrigin + rayDir * t;
    float dist = length(hitPoint.xz);
    
    // Check if within ring bounds
    if (dist < RING_INNER_RADIUS || dist > RING_OUTER_RADIUS) {
        return vec2(-1.0, -1.0);
    }
    
    return vec2(t, t);  // Single intersection with disk
}

// ============================================================================
// Ring Texture and Density
// ============================================================================

// Get ring density at radius (0 = transparent, 1 = opaque)
float getRingDensity(float radius) {
    // Cassini Division (gap)
    if (abs(radius - CASSINI_DIVISION_RADIUS) < CASSINI_DIVISION_WIDTH * 0.5) {
        return 0.05;  // Nearly transparent
    }
    
    // Ring banding (varying density)
    float band = sin(radius * 20.0) * 0.5 + 0.5;
    band = pow(band, 2.0);  // Sharpen bands
    
    // Add noise for texture
    float noise1 = valueNoise2D(vec2(radius * 10.0, 0.0));
    float noise2 = valueNoise2D(vec2(radius * 40.0, 0.0));
    
    float density = band * 0.6 + noise1 * 0.3 + noise2 * 0.1;
    
    // Fade at edges
    float innerFade = smoothstep(RING_INNER_RADIUS, RING_INNER_RADIUS + 0.1, radius);
    float outerFade = smoothstep(RING_OUTER_RADIUS, RING_OUTER_RADIUS - 0.1, radius);
    
    density *= innerFade * outerFade;
    
    return clamp(density, 0.0, 1.0);
}

// Get ring color
vec3 getRingColor(float radius) {
    // Ice and rock particles
    float rockiness = valueNoise2D(vec2(radius * 15.0, 0.0));
    
    vec3 iceColor = vec3(0.9, 0.95, 1.0);
    vec3 rockColor = vec3(0.7, 0.6, 0.5);
    
    return mix(iceColor, rockColor, rockiness);
}

// ============================================================================
// Ring Rendering
// ============================================================================

// Render planetary rings
// Returns vec4(color.rgb, alpha)
vec4 renderRings(
    vec3 rayOrigin,
    vec3 rayDir,
    vec3 sunDir,
    vec3 planetPos,
    float planetRadius
) {
    // Intersect with ring plane
    vec2 t = rayRingIntersect(rayOrigin - planetPos, rayDir);
    
    if (t.x < 0.0) {
        return vec4(0.0);  // No intersection
    }
    
    vec3 hitPoint = rayOrigin + rayDir * t.x;
    vec3 localPoint = hitPoint - planetPos;
    float radius = length(localPoint.xz);
    
    // Check if planet occludes ring
    vec3 toPlanet = planetPos - hitPoint;
    float distToPlanet = length(toPlanet);
    if (distToPlanet < planetRadius) {
        return vec4(0.0);  // Behind planet
    }
    
    // Get ring properties
    float density = getRingDensity(radius);
    if (density < 0.01) {
        return vec4(0.0);
    }
    
    vec3 ringColor = getRingColor(radius);
    
    // Lighting
    // Ring normal (pointing up/down from plane)
    vec3 normal = vec3(0.0, sign(rayDir.y), 0.0);
    float ndotl = abs(dot(normal, sunDir));  // Two-sided
    
    // Shadow from planet (simplified)
    float shadow = 1.0;
    vec3 toSun = normalize(sunDir);
    
    // Check if point is in planet's shadow
    float shadowDist = localPoint.x * toSun.x + localPoint.z * toSun.z;
    if (shadowDist < 0.0) {  // Behind planet from sun's perspective
        float perpendicularDist = abs(localPoint.y);
        if (perpendicularDist < planetRadius) {
            shadow = 0.2;  // In shadow
        }
    }
    
    // Final color
    vec3 litColor = ringColor * (0.3 + 0.7 * ndotl) * shadow;
    float alpha = density * 0.8;
    
    return vec4(litColor, alpha);
}

// ============================================================================
// Ring Shadow on Planet
// ============================================================================

// Calculate ring shadow falling on planet surface
float getRingShadowOnPlanet(vec3 surfacePos, vec3 sunDir) {
    // Ray from surface point towards sun
    vec3 toSun = normalize(sunDir);
    
    // Find where ray intersects ring plane
    float t = -surfacePos.y / toSun.y;
    
    if (t < 0.0) {
        return 1.0;  // Sun below horizon for this point
    }
    
    vec3 ringIntersect = surfacePos + toSun * t;
    float radius = length(ringIntersect.xz);
    
    // Check if within ring bounds
    if (radius >= RING_INNER_RADIUS && radius <= RING_OUTER_RADIUS) {
        float density = getRingDensity(radius);
        return 1.0 - density * 0.7;  // Partial shadow
    }
    
    return 1.0;  // No shadow
}
