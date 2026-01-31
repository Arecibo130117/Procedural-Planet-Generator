# 참조 자료 및 학습 리소스

이 문서는 프로젝트 구현에 사용된 주요 참조 자료와 추가 학습 리소스를 정리한 것입니다.

---

## 핵심 참조 논문/자료

### 1. **Tomoyuki Nishita (1993) - Display of the Earth Taking into Account Atmospheric Scattering**
- **저자**: Tomoyuki Nishita, Takao Sirai, Katsumi Tadamura, Eihachiro Nakamae
- **출판**: SIGGRAPH '93
- **링크**: https://doi.org/10.1145/166117.166140
- **내용**: 
  - 대기 산란의 물리적 기반 모델
  - Rayleigh 및 Mie 산란 수식
  - Single/Multiple scattering 계산 방법
- **프로젝트 적용**: 
  - 본 프로젝트의 대기 산란 구현의 기초
  - Single scattering 알고리즘

---

### 2. **Scratchapixel - Simulating the Colors of the Sky**
- **링크**: https://www.scratchapixel.com/lessons/procedural-generation-virtual-worlds/simulating-sky
- **내용**:
  - Nishita 모델의 상세한 설명 (영어, 초보자 친화적)
  - C++ 참조 코드 제공
  - Optical depth, phase functions, transmittance 계산
- **프로젝트 적용**:
  - Phase function 구현
  - Optical depth 샘플링 전략

---

### 3. **GPU Gems 2 Chapter 16 - Accurate Atmospheric Scattering**
- **저자**: Sean O'Neil
- **링크**: https://developer.nvidia.com/gpugems/gpugems2/part-ii-shading-lighting-and-shadows/chapter-16-accurate-atmospheric-scattering
- **내용**:
  - GPU에서 효율적인 대기 산란 구현
  - Lookup table 최적화 기법
  - 실시간 렌더링 접근법
- **프로젝트 적용**:
  - Raymarching 최적화 아이디어
  - 샘플 수 조절 전략

---

### 4. **Eric Bruneton - Precomputed Atmospheric Scattering**
- **링크**: https://ebruneton.github.io/precomputed_atmospheric_scattering/
- **GitHub**: https://github.com/ebruneton/precomputed_atmospheric_scattering
- **내용**:
  - Multiple scattering을 포함한 고품질 대기 시뮬레이션
  - 4D lookup table을 사용한 사전 계산 방식
  - 지구, 화성 등 다양한 행성 대기 지원
- **프로젝트 참고**:
  - 향후 업그레이드 시 참고할 고급 기법
  - 현재는 single scattering으로 단순화

---

### 5. **Stefan Gustavson - Simplex Noise Demystified**
- **링크**: http://webstaff.itn.liu.se/~stegu/simplexnoise/simplexnoise.pdf
- **내용**:
  - Simplex noise 알고리즘의 상세한 설명
  - 2D, 3D, 4D 구현
  - Perlin noise와의 비교
- **프로젝트 적용**:
  - `noise.glsl`의 3D Simplex Noise 구현
  - fBm 및 turbulence 기법

---

## 추가 학습 자료

### OpenGL & Raymarching

#### **Learn OpenGL**
- **링크**: https://learnopengl.com/
- **내용**: OpenGL 기초부터 고급까지
- **추천 챕터**:
  - Getting Started (기본 설정)
  - Shaders (GLSL 프로그래밍)
  - Advanced OpenGL (프레임버퍼, 블렌딩)

#### **Íñigo Quílez - Raymarching Primitives**
- **링크**: https://iquilezles.org/articles/distfunctions/
- **내용**: SDF (Signed Distance Field) 함수 모음
- **활용**: 다양한 형상의 SDF 구현 참조

#### **Shadertoy - Raymarching Tutorial**
- **링크**: https://www.shadertoy.com/view/XllGW4
- **내용**: 대화형 raymarching 튜토리얼
- **활용**: 쉐이더 실험 및 프로토타입

---

### Procedural Generation

#### **The Book of Shaders**
- **링크**: https://thebookofshaders.com/
- **내용**: GLSL을 사용한 절차적 그래픽 생성
- **추천 챕터**:
  - Noise (노이즈 기초)
  - Fractal Brownian Motion
  - Cellular Noise

#### **GPU Gems - Chapter 1: Effective Water Simulation**
- **링크**: https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models
- **내용**: 물 시뮬레이션 (향후 ocean shader 개선 시 참고)

#### **Inigo Quilez - Terrain Rendering**
- **링크**: https://iquilezles.org/articles/terrainmarching/
- **내용**: Terrain raymarching 최적화 기법

---

### Mathematics & Physics

#### **Scratchapixel - Mathematics for Computer Graphics**
- **링크**: https://www.scratchapixel.com/lessons/mathematics-physics-for-computer-graphics
- **내용**: CG에 필요한 수학 (벡터, 행렬, 투영)

#### **Wikipedia - Rayleigh Scattering**
- **링크**: https://en.wikipedia.org/wiki/Rayleigh_scattering
- **내용**: Rayleigh 산란의 물리적 원리

#### **Wikipedia - Mie Scattering**
- **링크**: https://en.wikipedia.org/wiki/Mie_scattering
- **내용**: Mie 산란 이론

---

### Tools & Libraries

#### **GLFW Documentation**
- **링크**: https://www.glfw.org/docs/latest/
- **내용**: 윈도우 생성, 입력 처리

#### **GLM Documentation**
- **링크**: https://github.com/g-truc/glm/blob/master/manual.md
- **내용**: 벡터/행렬 연산

#### **Dear ImGui GitHub**
- **링크**: https://github.com/ocornut/imgui
- **내용**: GUI 라이브러리 사용법

---

## 관련 프로젝트

### **Sebastian Lague - Procedural Planets (Unity)**
- **YouTube**: https://www.youtube.com/watch?v=QN39W020LqU
- **GitHub**: https://github.com/SebLague/Procedural-Planets
- **내용**: Unity에서의 절차적 행성 생성
- **참고**: 메쉬 기반 접근법 (본 프로젝트는 raymarching)

### **Space Engine**
- **웹사이트**: https://spaceengine.org/
- **내용**: 실시간 우주 시뮬레이터
- **참고**: 고품질 행성 렌더링 기법

### **Outerra**
- **웹사이트**: https://outerra.com/
- **내용**: 전체 행성 스케일 렌더링
- **참고**: LOD 및 스트리밍 기법

---

## 온라인 커뮤니티

### **ShaderToy**
- **링크**: https://www.shadertoy.com/
- **설명**: GLSL 쉐이더 공유 플랫폼
- **활용**: 대기 산란, 행성 렌더링 예제 검색

### **Reddit - r/proceduralgeneration**
- **링크**: https://www.reddit.com/r/proceduralgeneration/
- **설명**: 절차적 생성 기법 토론

### **Reddit - r/opengl**
- **링크**: https://www.reddit.com/r/opengl/
- **설명**: OpenGL 관련 질문/답변

### **Stack Overflow**
- **태그**: `opengl`, `glsl`, `raymarching`, `procedural-generation`

---

## 비디오 강의

### **Sebastian Lague - Coding Adventure: Atmosphere**
- **링크**: https://www.youtube.com/watch?v=DxfEbulyFcY
- **내용**: 대기 산란 구현 과정 (Unity)

### **The Coding Train - Perlin Noise**
- **링크**: https://www.youtube.com/watch?v=Qf4dIN99e2w
- **내용**: Perlin noise 기초

### **SimonDev - Procedural Terrain Generation**
- **링크**: https://www.youtube.com/watch?v=yNYwZMmgTJk
- **내용**: 절차적 지형 생성 기법

---

## 서적

### **Real-Time Rendering, 4th Edition**
- **저자**: Tomas Akenine-Möller, Eric Haines, Naty Hoffman
- **출판**: A K Peters/CRC Press, 2018
- **내용**: 실시간 그래픽스 전반
- **관련 챕터**: Chapter 14 (Atmospheric Effects)

### **Texturing and Modeling: A Procedural Approach**
- **저자**: David S. Ebert et al.
- **출판**: Morgan Kaufmann, 2003
- **내용**: 절차적 모델링 및 텍스처링
- **관련 챕터**: Noise functions, Terrain generation

### **Physically Based Rendering: From Theory to Implementation**
- **저자**: Matt Pharr, Wenzel Jakob, Greg Humphreys
- **출판**: Morgan Kaufmann, 2016
- **내용**: PBR 이론 및 구현
- **관련 개념**: Scattering, Phase functions

---

## 기타 참고 자료

### **Shadertoy - Atmosphere Examples**
- [Earth Atmosphere](https://www.shadertoy.com/view/XlBSRz)
- [Planet Shadertoy](https://www.shadertoy.com/view/4tjGRh)
- [Procedural Planet](https://www.shadertoy.com/view/MdXSzS)

### **GLSL 레퍼런스**
- **링크**: https://www.khronos.org/opengl/wiki/OpenGL_Shading_Language
- **내용**: GLSL 문법 및 내장 함수

### **OpenGL Wiki**
- **링크**: https://www.khronos.org/opengl/wiki/Main_Page
- **내용**: OpenGL API 레퍼런스

---

## 인용 방법

본 프로젝트를 학술적 목적으로 인용하는 경우:

```
Procedural Planet Generator with Atmospheric Scattering
Based on Nishita et al. (1993) atmospheric scattering model
GitHub: [repository URL]
Year: 2026
```

---

**Note**: 이 문서는 계속 업데이트됩니다. 유용한 자료를 발견하면 기여해 주세요!
