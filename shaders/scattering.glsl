// ============================================================================
// Atmospheric Scattering Implementation (Nishita 1993 스타일)
// Physically-based Rayleigh + Mie scattering
// ============================================================================

// 물리적 상수
const float PI = 3.14159265359;
const float PLANET_RADIUS_KM = 6371.0;  // 지구 반지름 (km)

// Rayleigh scattering 계수 (파장별, 람다^-4 의존성)
// 단위: km^-1
const vec3 betaR = vec3(5.8e-3, 13.5e-3, 33.1e-3);  // 400nm(blue), 550nm(green), 680nm(red)

// Mie scattering 계수
const vec3 betaM = vec3(21e-3);  // 거의 파장 독립적

// Scale heights (km)
const float Hr = 8.0;    // Rayleigh scale height
const float Hm = 1.2;    // Mie scale height

// Mie phase function 비대칭 파라미터 (anisotropy)
const float g = 0.76;    // 전방 산란 선호

// Sampling 파라미터
const int NUM_SAMPLES = 16;           // Primary ray samples
const int NUM_SAMPLES_LIGHT = 8;      // Light ray samples (optical depth)

// ============================================================================
// Phase Functions
// ============================================================================

// Rayleigh phase function
// theta: scattering angle (ray와 light 사이 각도)
float phaseRayleigh(float cosTheta) {
    return (3.0 / (16.0 * PI)) * (1.0 + cosTheta * cosTheta);
}

// Mie phase function (Henyey-Greenstein approximation)
float phaseMie(float cosTheta, float g) {
    float g2 = g * g;
    float num = (1.0 - g2);
    float denom = (1.0 + g2 - 2.0 * g * cosTheta);
    return (1.0 / (4.0 * PI)) * num / (denom * sqrt(denom));
}

// ============================================================================
// Atmosphere Density Functions
// ============================================================================

// 고도 h (km)에서의 Rayleigh density
float densityRayleigh(float h) {
    return exp(-h / Hr);
}

// 고도 h (km)에서의 Mie density
float densityMie(float h) {
    return exp(-h / Hm);
}

// ============================================================================
// Ray-Sphere Intersection
// ============================================================================

// ro: ray origin, rd: ray direction (normalized)
// center: sphere center, radius: sphere radius
// returns: vec2(t_near, t_far), t < 0 means no intersection
vec2 raySphereIntersect(vec3 ro, vec3 rd, vec3 center, float radius) {
    vec3 oc = ro - center;
    float b = dot(oc, rd);
    float c = dot(oc, oc) - radius * radius;
    float discriminant = b * b - c;
    
    if (discriminant < 0.0) {
        return vec2(-1.0, -1.0);
    }
    
    float sqrtDisc = sqrt(discriminant);
    float t0 = -b - sqrtDisc;
    float t1 = -b + sqrtDisc;
    
    return vec2(t0, t1);
}

// ============================================================================
// Optical Depth Calculation
// ============================================================================

// Optical depth를 계산 (특정 지점에서 대기권 끝까지)
// pos: 현재 위치 (world space, planet center = origin)
// dir: 방향 (normalized)
// atmoRadius: 대기권 반지름
// Returns: vec2(opticalDepthR, opticalDepthM)
vec2 computeOpticalDepth(vec3 pos, vec3 dir, float atmoRadius) {
    // 대기권과의 교점 찾기
    vec2 tAtmo = raySphereIntersect(pos, dir, vec3(0.0), atmoRadius);
    if (tAtmo.y < 0.0) {
        return vec2(0.0); // No intersection
    }
    
    float segmentLength = tAtmo.y / float(NUM_SAMPLES_LIGHT);
    vec3 samplePoint = pos + dir * (segmentLength * 0.5);
    
    float opticalDepthR = 0.0;
    float opticalDepthM = 0.0;
    
    for (int i = 0; i < NUM_SAMPLES_LIGHT; i++) {
        float altitude = length(samplePoint) - 1.0;  // normalized altitude
        altitude *= PLANET_RADIUS_KM;  // convert to km
        
        if (altitude < 0.0) break;  // Below surface
        
        opticalDepthR += densityRayleigh(altitude) * segmentLength;
        opticalDepthM += densityMie(altitude) * segmentLength;
        
        samplePoint += dir * segmentLength;
    }
    
    return vec2(opticalDepthR, opticalDepthM);
}

// ============================================================================
// Main Scattering Function
// ============================================================================

// Compute atmospheric scattering along a ray
// rayOrigin: camera position (planet center = origin, planet radius = 1.0)
// rayDir: view direction (normalized)
// sunDir: sun direction (normalized)
// planetRadius: planet radius (normalized, usually 1.0)
// atmoRadius: atmosphere radius (usually planetRadius * 1.025)
// Returns: vec4(scatteredLight.rgb, transmittance)
vec4 computeAtmosphericScattering(
    vec3 rayOrigin, 
    vec3 rayDir, 
    vec3 sunDir, 
    float planetRadius,
    float atmoRadius,
    float intensity
) {
    // 1. Ray-atmosphere intersection
    vec2 tAtmo = raySphereIntersect(rayOrigin, rayDir, vec3(0.0), atmoRadius);
    if (tAtmo.x < 0.0 && tAtmo.y < 0.0) {
        return vec4(0.0, 0.0, 0.0, 1.0); // No intersection
    }
    
    // 2. Ray-planet intersection (지표면까지만 계산)
    vec2 tPlanet = raySphereIntersect(rayOrigin, rayDir, vec3(0.0), planetRadius);
    
    float tMin = max(tAtmo.x, 0.0);
    float tMax = tAtmo.y;
    
    // 행성에 부딪히면 그 지점까지만
    if (tPlanet.x > 0.0) {
        tMax = min(tMax, tPlanet.x);
    }
    
    if (tMin >= tMax) {
        return vec4(0.0, 0.0, 0.0, 1.0);
    }
    
    // 3. Setup sampling
    float segmentLength = (tMax - tMin) / float(NUM_SAMPLES);
    vec3 samplePoint = rayOrigin + rayDir * (tMin + segmentLength * 0.5);
    
    // Phase function values
    float cosTheta = dot(rayDir, sunDir);
    float phaseR = phaseRayleigh(cosTheta);
    float phaseM = phaseMie(cosTheta, g);
    
    // Accumulate scattering
    vec3 sumR = vec3(0.0);  // Rayleigh scattering
    vec3 sumM = vec3(0.0);  // Mie scattering
    float opticalDepthR = 0.0;
    float opticalDepthM = 0.0;
    
    // 4. March through atmosphere
    for (int i = 0; i < NUM_SAMPLES; i++) {
        float altitude = length(samplePoint) - 1.0;
        altitude *= PLANET_RADIUS_KM;
        
        if (altitude < 0.0) break;  // Below surface
        
        // Current density
        float densityR = densityRayleigh(altitude) * segmentLength;
        float densityM = densityMie(altitude) * segmentLength;
        
        opticalDepthR += densityR;
        opticalDepthM += densityM;
        
        // Optical depth from sample point to sun
        vec2 opticalDepthLight = computeOpticalDepth(samplePoint, sunDir, atmoRadius);
        
        // Total optical depth (camera -> sample -> sun)
        vec2 tau = vec2(opticalDepthR, opticalDepthM) + opticalDepthLight;
        
        // Attenuation (Beer-Lambert law)
        vec3 attenuation = exp(-(betaR * tau.x + betaM * tau.y));
        
        // In-scattering contribution
        sumR += attenuation * densityR;
        sumM += attenuation * densityM;
        
        samplePoint += rayDir * segmentLength;
    }
    
    // 5. Final color
    vec3 scatteredLight = (sumR * betaR * phaseR + sumM * betaM * phaseM) * intensity;
    
    // Transmittance (대기를 통과하며 감쇠된 정도)
    float transmittance = exp(-opticalDepthR * length(betaR) - opticalDepthM * length(betaM));
    
    return vec4(scatteredLight, transmittance);
}

// ============================================================================
// Limb Darkening (optional, for added realism)
// ============================================================================

// 행성 가장자리가 어둡게 보이는 효과
float limbDarkening(vec3 normal, vec3 viewDir, float intensity) {
    float ndotv = max(dot(normal, -viewDir), 0.0);
    return pow(ndotv, intensity);
}
