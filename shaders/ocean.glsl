// ============================================================================
// Ocean Rendering Library
// Gerstner Waves implementation for realistic ocean animation
// ============================================================================

// Wave parameters
struct GerstnerWave {
    vec2 direction;     // Wave direction (normalized)
    float amplitude;    // Wave height
    float wavelength;   // Distance between wave peaks
    float speed;        // Wave propagation speed
    float steepness;    // Wave sharpness (0 = sine wave, 1 = sharp peaks)
};

// ============================================================================
// Gerstner Wave Calculation
// ============================================================================

// Calculate single Gerstner wave displacement and normal contribution
// Based on GPU Gems Chapter 1: Effective Water Simulation from Physical Models
void gerstnerWave(
    GerstnerWave wave,
    vec3 worldPos,
    float time,
    inout vec3 displacement,
    inout vec3 normal
) {
    float k = 2.0 * 3.14159265359 / wave.wavelength;  // Wave number
    float c = sqrt(9.8 / k);  // Wave speed (deep water)
    vec2 d = normalize(wave.direction);
    float f = k * (dot(d, worldPos.xz) - c * wave.speed * time);
    float a = wave.steepness / k;
    
    // Gerstner wave displacement
    displacement.x += d.x * a * cos(f);
    displacement.y += a * sin(f);
    displacement.z += d.y * a * cos(f);
    
    // Normal contribution (for lighting)
    normal.x -= d.x * wave.steepness * sin(f);
    normal.y -= wave.steepness * cos(f);
    normal.z -= d.y * wave.steepness * sin(f);
}

// ============================================================================
// Multi-Wave Ocean Surface
// ============================================================================

// Get ocean surface displacement and normal at world position
void getOceanSurface(
    vec3 worldPos,
    float time,
    int seed,
    out vec3 displacement,
    out vec3 normal
) {
    displacement = vec3(0.0);
    normal = vec3(0.0, 1.0, 0.0);
    
    // Multiple Gerstner waves with different parameters
    // Wave 1: Large, slow waves
    GerstnerWave wave1;
    wave1.direction = vec2(1.0, 0.3);
    wave1.amplitude = 0.008;
    wave1.wavelength = 0.3;
    wave1.speed = 1.0;
    wave1.steepness = 0.6;
    gerstnerWave(wave1, worldPos, time, displacement, normal);
    
    // Wave 2: Medium waves at different angle
    GerstnerWave wave2;
    wave2.direction = vec2(0.5, 1.0);
    wave2.amplitude = 0.005;
    wave2.wavelength = 0.15;
    wave2.speed = 1.2;
    wave2.steepness = 0.5;
    gerstnerWave(wave2, worldPos, time, displacement, normal);
    
    // Wave 3: Small, fast ripples
    GerstnerWave wave3;
    wave3.direction = vec2(-0.7, 0.7);
    wave3.amplitude = 0.002;
    wave3.wavelength = 0.08;
    wave3.speed = 1.5;
    wave3.steepness = 0.4;
    gerstnerWave(wave3, worldPos, time, displacement, normal);
    
    // Wave 4: Tiny ripples (detail)
    GerstnerWave wave4;
    wave4.direction = vec2(0.2, -0.8);
    wave4.amplitude = 0.001;
    wave4.wavelength = 0.04;
    wave4.speed = 2.0;
    wave4.steepness = 0.3;
    gerstnerWave(wave4, worldPos, time, displacement, normal);
    
    // Add seed variation
    float seedOffset = float(seed) * 0.1;
    displacement.y += sin(worldPos.x * 10.0 + seedOffset) * 0.0005;
    
    // Normalize the accumulated normal
    normal = normalize(normal);
}

// ============================================================================
// Ocean Rendering
// ============================================================================

// Get ocean color with proper lighting and reflections
vec3 renderOcean(
    vec3 worldPos,
    vec3 viewDir,
    vec3 sunDir,
    float time,
    int seed,
    vec3 skyColor
) {
    // Get animated ocean surface
    vec3 displacement, waveNormal;
    getOceanSurface(worldPos, time, seed, displacement, waveNormal);
    
    // Base ocean colors (depth-dependent)
    vec3 shallowColor = vec3(0.0, 0.4, 0.6);    // Turquoise
    vec3 deepColor = vec3(0.0, 0.05, 0.15);     // Dark blue
    
    // Simple depth simulation (distance from shore)
    float depth = length(worldPos) * 0.5;
    depth = clamp(depth, 0.0, 1.0);
    vec3 waterColor = mix(shallowColor, deepColor, depth);
    
    // Diffuse lighting
    float ndotl = max(dot(waveNormal, sunDir), 0.0);
    vec3 diffuse = waterColor * (0.2 + 0.8 * ndotl);
    
    // Specular reflection (sun glints)
    vec3 halfDir = normalize(sunDir - viewDir);
    float spec = pow(max(dot(waveNormal, halfDir), 0.0), 128.0);
    vec3 specular = vec3(1.0) * spec * 0.8;
    
    // Fresnel effect (water becomes more reflective at grazing angles)
    float fresnel = pow(1.0 - max(dot(waveNormal, -viewDir), 0.0), 5.0);
    fresnel = 0.02 + 0.98 * fresnel;  // Schlick's approximation
    
    // Sky reflection
    vec3 reflectDir = reflect(viewDir, waveNormal);
    vec3 reflection = skyColor * 0.5;  // Simplified sky reflection
    
    // Combine all lighting
    vec3 finalColor = mix(diffuse, reflection, fresnel) + specular;
    
    return finalColor;
}

// ============================================================================
// Ocean Height Query (for terrain/water interface)
// ============================================================================

// Get ocean surface height at XZ position (for quick queries)
float getOceanHeight(vec2 xz, float time, int seed) {
    vec3 worldPos = vec3(xz.x, 0.0, xz.y);
    vec3 disp, norm;
    getOceanSurface(worldPos, time, seed, disp, norm);
    return disp.y;
}

// ============================================================================
// Foam and Whitecaps
// ============================================================================

// Calculate foam intensity based on wave steepness
float getFoamIntensity(vec3 normal, vec3 worldPos, float time) {
    // Foam appears where waves are steep
    float steepness = 1.0 - normal.y;
    steepness = pow(steepness, 3.0);
    
    // Add some noise for foam texture
    float foamNoise = valueNoise2D(worldPos.xz * 20.0 + time * 0.5);
    foamNoise = pow(foamNoise, 2.0);
    
    float foam = steepness * foamNoise;
    return smoothstep(0.5, 1.0, foam);
}

// Apply foam to ocean color
vec3 applyOceanFoam(vec3 oceanColor, vec3 normal, vec3 worldPos, float time) {
    float foam = getFoamIntensity(normal, worldPos, time);
    vec3 foamColor = vec3(0.9, 0.95, 1.0);
    return mix(oceanColor, foamColor, foam * 0.3);
}
