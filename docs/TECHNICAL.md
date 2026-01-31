# 기술 문서 (Technical Documentation)

## Raymarching 구현

### SDF (Signed Distance Field)

구형 행성의 기본 SDF:
```glsl
float sdSphere(vec3 p, vec3 center, float radius) {
    return length(p - center) - radius;
}
```

지형 displacement는 SDF에 근사적으로 적용됩니다:
```glsl
float sphere = sdSphere(p, vec3(0.0), planetRadius);
if (sphere < terrainHeight * 2.0) {
    float height = getTerrainHeight(normalize(p) * planetRadius);
    sphere -= height * 0.8;
}
```

### Raymarching 알고리즘

```glsl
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
```

- **MAX_STEPS**: 180 (성능과 정확도 균형)
- **MAX_DIST**: 100.0 (조기 종료 거리)
- **SURF_DIST**: 0.001 (표면 검출 임계값)

## Procedural Noise

### Simplex Noise

3D Simplex Noise는 Perlin Noise보다 계산 효율적이며 방향성 아티팩트가 적습니다.

#### 핵심 원리:
1. **Skewing**: 입력 공간을 단순 격자로 변환
2. **Simplex 선택**: 해당 격자 내 적절한 simplex 찾기
3. **Gradient 계산**: 각 코너에서 gradient vector와의 dot product
4. **보간**: 4개 코너 기여도를 부드럽게 혼합

#### fBm (Fractional Brownian Motion)

여러 octave의 노이즈를 합성하여 자연스러운 지형 생성:

```glsl
float fbm(vec3 p, int octaves) {
    float amplitude = 0.5;
    float frequency = 1.0;
    float sum = 0.0;
    float maxValue = 0.0;
    
    for (int i = 0; i < octaves; i++) {
        sum += amplitude * simplexNoise3D(p * frequency);
        maxValue += amplitude;
        amplitude *= 0.5;   // gain (persistence)
        frequency *= 2.2;   // lacunarity
    }
    
    return sum / maxValue;
}
```

**파라미터**:
- **Octaves**: 6~8 (디테일 레벨)
- **Gain**: 0.5 (각 octave의 진폭 감소)
- **Lacunarity**: 2.2 (각 octave의 주파수 증가)

### Turbulence

절댓값을 취하여 더 극적인 특징 생성:
```glsl
float turbulence(vec3 p, int octaves) {
    // ... fbm과 유사하지만 abs(noise) 사용
}
```

## Atmospheric Scattering

### Nishita 모델 개요

물리 기반 대기 산란 시뮬레이션:

1. **Rayleigh Scattering**: 공기 분자에 의한 산란 (파장 의존적)
2. **Mie Scattering**: 에어로졸/입자에 의한 산란 (파장 독립적)

### 산란 계수

#### Rayleigh (βR)
```glsl
const vec3 betaR = vec3(5.8e-3, 13.5e-3, 33.1e-3);  // km^-1
```
- 파장 λ에 대해 λ^-4 의존성
- 파란빛이 빨간빛보다 더 많이 산란 → 하늘이 파란 이유

#### Mie (βM)
```glsl
const vec3 betaM = vec3(21e-3);  // km^-1
```
- 파장에 거의 독립적
- 전방 산란 선호 (g = 0.76)

### Phase Functions

#### Rayleigh Phase
```glsl
float phaseRayleigh(float cosTheta) {
    return (3.0 / (16.0 * PI)) * (1.0 + cosTheta * cosTheta);
}
```
- 대칭적 (전방/후방 산란 유사)
- cos²θ 의존성

#### Mie Phase (Henyey-Greenstein)
```glsl
float phaseMie(float cosTheta, float g) {
    float g2 = g * g;
    float num = (1.0 - g2);
    float denom = (1.0 + g2 - 2.0 * g * cosTheta);
    return (1.0 / (4.0 * PI)) * num / (denom * sqrt(denom));
}
```
- 비대칭적 (g > 0: 전방 산란 선호)
- 태양 주변 밝은 halo 생성

### Optical Depth

대기를 통과하는 빛의 감쇠 정도:

```glsl
vec2 computeOpticalDepth(vec3 pos, vec3 dir, float atmoRadius) {
    // ... sampling along ray ...
    
    for (int i = 0; i < NUM_SAMPLES_LIGHT; i++) {
        float altitude = length(samplePoint) - 1.0;
        altitude *= PLANET_RADIUS_KM;
        
        opticalDepthR += densityRayleigh(altitude) * segmentLength;
        opticalDepthM += densityMie(altitude) * segmentLength;
        
        samplePoint += dir * segmentLength;
    }
    
    return vec2(opticalDepthR, opticalDepthM);
}
```

#### Density Functions (Exponential Decay)
```glsl
float densityRayleigh(float h) {
    return exp(-h / Hr);  // Hr = 8 km
}

float densityMie(float h) {
    return exp(-h / Hm);  // Hm = 1.2 km
}
```

### In-Scattering 계산

```glsl
// Primary ray를 따라 샘플링
for (int i = 0; i < NUM_SAMPLES; i++) {
    // 1. 현재 샘플 포인트의 밀도
    float densityR = densityRayleigh(altitude) * segmentLength;
    float densityM = densityMie(altitude) * segmentLength;
    
    // 2. 카메라에서 샘플까지 optical depth
    opticalDepthR += densityR;
    opticalDepthM += densityM;
    
    // 3. 샘플에서 태양까지 optical depth
    vec2 opticalDepthLight = computeOpticalDepth(samplePoint, sunDir, atmoRadius);
    
    // 4. 총 optical depth (카메라 → 샘플 → 태양)
    vec2 tau = vec2(opticalDepthR, opticalDepthM) + opticalDepthLight;
    
    // 5. Beer-Lambert 법칙 (감쇠)
    vec3 attenuation = exp(-(betaR * tau.x + betaM * tau.y));
    
    // 6. 산란 기여도 누적
    sumR += attenuation * densityR;
    sumM += attenuation * densityM;
}

// 7. 최종 색상
vec3 scatteredLight = (sumR * betaR * phaseR + sumM * betaM * phaseM) * intensity;
```

### Transmittance (투과율)

대기를 통과한 빛이 얼마나 감쇠되었는가:
```glsl
float transmittance = exp(-opticalDepthR * length(betaR) - opticalDepthM * length(betaM));
```

최종 색상:
```glsl
finalColor = surfaceColor * transmittance + scatteredLight;
```

## Biome System

높이 기반 색상 매핑:

| 높이 범위 | Biome | 색상 |
|-----------|-------|------|
| 0.00 - 0.02 | 심해 | #001122 (어두운 파랑) |
| 0.02 - 0.05 | 얕은 바다 | #004488 (파랑) |
| 0.05 - 0.08 | 해변/모래 | #c2b280 (베이지) |
| 0.08 - 0.15 | 초원 | #4a7043 (연두) |
| 0.15 - 0.25 | 숲 | #223518 (진한 녹색) |
| 0.25 - 0.35 | 고지대 | #8b5a2b (갈색) |
| 0.35+ | 산/눈 | #aaaaaa → #ffffff (회색 → 흰색) |

### Lighting

간단한 Lambertian diffuse + specular (물만):
```glsl
float ndotl = max(dot(normal, lightDir), 0.0);
float ambient = 0.3;
float diffuse = ndotl * 0.7;
color *= (ambient + diffuse);

// Water specular
if (height < 0.05) {
    vec3 halfDir = normalize(lightDir + viewDir);
    float spec = pow(max(dot(normal, halfDir), 0.0), 32.0);
    color += vec3(spec * 0.5);
}
```

## Normal Calculation

Finite differences를 사용한 법선 계산:

```glsl
vec3 calculateNormal(vec3 pos) {
    const float epsilon = 0.001;
    
    float h = getTerrainHeight(pos);
    float hx = getTerrainHeight(pos + vec3(epsilon, 0.0, 0.0));
    float hy = getTerrainHeight(pos + vec3(0.0, epsilon, 0.0));
    float hz = getTerrainHeight(pos + vec3(0.0, 0.0, epsilon));
    
    vec3 gradient = vec3(hx - h, hy - h, hz - h) / epsilon;
    vec3 sphereNormal = normalize(pos);
    vec3 perturbedNormal = sphereNormal - gradient;
    
    return normalize(perturbedNormal);
}
```

## 성능 최적화 전략

### 1. Adaptive Sampling
- 대기권 밖: 샘플 수 감소
- 대기권 내: 샘플 수 증가

### 2. Early Termination
```glsl
if (dO > MAX_DIST) break;  // 너무 멀리 가면 중단
if (abs(dS) < SURF_DIST) break;  // 표면 도달 시 중단
```

### 3. LOD (Level of Detail)
- 카메라와 거리에 따라 octave 수 조절
- 멀리 있으면 저해상도 노이즈 사용

### 4. Precomputed Tables (향후 개선)
- Optical depth를 3D texture로 미리 계산
- 런타임에 lookup만 수행

## Post-Processing

### Tone Mapping (Reinhard)
```glsl
finalColor = finalColor / (finalColor + vec3(1.0));
```

HDR → LDR 변환으로 밝은 영역 처리

### Gamma Correction
```glsl
finalColor = pow(finalColor, vec3(1.0 / 2.2));
```

선형 색공간 → sRGB 변환

### Contrast Boost
```glsl
finalColor = (finalColor - 0.5) * 1.1 + 0.5;
```

약간의 대비 향상

## 디버깅 팁

### 1. 쉐이더 디버깅
특정 값을 색상으로 시각화:
```glsl
// Optical depth 시각화
FragColor = vec4(vec3(opticalDepthR * 0.1), 1.0);

// Normal 시각화
FragColor = vec4(normal * 0.5 + 0.5, 1.0);

// Height 시각화
FragColor = vec4(vec3(height * 10.0), 1.0);
```

### 2. 단계별 활성화/비활성화
- Scattering만 끄기
- Terrain만 표시
- Phase function 효과 확인

### 3. ImGui 실시간 조정
모든 파라미터를 uniform으로 만들어 실시간 튜닝

## 수학적 배경

### Ray-Sphere Intersection

구 방정식: |p - c|² = r²

Ray: p(t) = o + td

대입하면 이차방정식:
```
|o + td - c|² = r²
t²|d|² + 2t(d·(o-c)) + |o-c|² - r² = 0
```

판별식:
```
Δ = b² - 4ac
```

두 해:
```
t₁ = (-b - √Δ) / 2a  (near)
t₂ = (-b + √Δ) / 2a  (far)
```

### Beer-Lambert Law

빛의 감쇠:
```
I(s) = I₀ · e^(-β·s)
```
- I₀: 초기 강도
- β: 감쇠 계수 (산란 + 흡수)
- s: 거리

### Rayleigh Scattering 파장 의존성

```
β_R(λ) ∝ 1/λ⁴
```

파란빛(λ≈450nm)이 빨간빛(λ≈650nm)보다:
```
(650/450)⁴ ≈ 4.5배 더 산란
```

## 참고 코드 스니펫

### 쉐이더 리로딩 (개발 중 유용)

```cpp
// main.cpp에 추가
if (glfwGetKey(window, GLFW_KEY_R) == GLFW_PRESS) {
    delete planetShader;
    planetShader = new Shader("shaders/raymarch.vert", "shaders/raymarch.frag");
    std::cout << "Shader reloaded" << std::endl;
}
```

### 스크린샷 저장

```cpp
void saveScreenshot(int width, int height) {
    std::vector<unsigned char> pixels(width * height * 3);
    glReadPixels(0, 0, width, height, GL_RGB, GL_UNSIGNED_BYTE, pixels.data());
    
    // stb_image_write.h 사용
    stbi_flip_vertically_on_write(true);
    stbi_write_png("screenshot.png", width, height, 3, pixels.data(), width * 3);
}
```

## 확장 아이디어

### 1. Multiple Scattering
Single scattering의 한계를 극복, 더 현실적인 하늘

### 2. Volumetric Clouds
3D noise + raymarching으로 구름 생성

### 3. Rings (토성 스타일)
Disk raymarching + transparency

### 4. Moons
여러 행성을 동시에 렌더링

### 5. Animated Rotation
자동 회전, day/night cycle

---

더 자세한 질문이나 특정 부분에 대한 설명이 필요하면 이슈를 열어주세요!
