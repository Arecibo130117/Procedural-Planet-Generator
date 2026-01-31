#version 430 core

in vec2 TexCoord;
out vec4 FragColor;

uniform sampler2D sceneTexture;
uniform sampler2D bloomTexture;
uniform sampler2D godRaysTexture;
uniform float bloomStrength;
uniform float godRaysStrength;
uniform bool enableBloom;
uniform bool enableGodRays;
uniform bool enableLensFlare;

// Simple lens flare generation
vec3 lensFlare(vec2 uv, vec2 pos) {
    vec2 main = uv - pos;
    vec2 uvd = uv * (length(uv));
    
    float dist = length(main);
    float f0 = 1.0 / (dist * 16.0 + 1.0);
    
    // Ghost flares
    float f2 = max(1.0 / (1.0 + 32.0 * pow(length(uvd + 0.8 * pos), 2.0)), 0.0) * 0.25;
    float f3 = max(1.0 / (1.0 + 32.0 * pow(length(uvd + 0.85 * pos), 2.0)), 0.0) * 0.23;
    float f4 = max(1.0 / (1.0 + 32.0 * pow(length(uvd + 0.9 * pos), 2.0)), 0.0) * 0.21;
    
    // Halo
    vec2 uvx = mix(uv, uvd, -0.5);
    float f5 = max(0.01 - pow(length(uvx + 0.4 * pos), 2.4), 0.0) * 6.0;
    float f6 = max(0.01 - pow(length(uvx + 0.45 * pos), 2.4), 0.0) * 5.0;
    
    vec3 c = vec3(0.0);
    c.r += f2 + f3 + f4 + f5 + f6;
    c.g += f2 * 0.8 + f3 * 0.9 + f4 * 0.95 + f5 * 0.85 + f6 * 0.9;
    c.b += f2 * 0.6 + f3 * 0.7 + f4 * 0.8 + f5 * 0.7 + f6 * 0.75;
    c += vec3(f0);
    
    return c * 0.5;
}

void main() {
    vec3 hdrColor = texture(sceneTexture, TexCoord).rgb;
    vec3 bloom = vec3(0.0);
    vec3 godRays = vec3(0.0);
    vec3 flare = vec3(0.0);
    
    // Add bloom
    if (enableBloom) {
        bloom = texture(bloomTexture, TexCoord).rgb;
        hdrColor += bloom * bloomStrength;
    }
    
    // Add god rays
    if (enableGodRays) {
        godRays = texture(godRaysTexture, TexCoord).rgb;
        hdrColor += godRays * godRaysStrength;
    }
    
    // Add lens flare (procedural)
    if (enableLensFlare) {
        // Sun position (would be passed as uniform in real implementation)
        vec2 sunPos = vec2(0.7, 0.5);  // Example position
        flare = lensFlare(TexCoord, sunPos);
        hdrColor += flare * 0.3;
    }
    
    // Tone mapping (Reinhard)
    vec3 mapped = hdrColor / (hdrColor + vec3(1.0));
    
    // Gamma correction
    mapped = pow(mapped, vec3(1.0 / 2.2));
    
    FragColor = vec4(mapped, 1.0);
}
