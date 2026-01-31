# Procedural Planet Generator with Atmospheric Scattering

C++ + OpenGL 기반의 실시간 절차적 행성 생성기입니다. Raymarching을 통해 구형 행성을 렌더링하고, 3D fBm noise로 지형을 생성하며, Nishita(1993) 스타일의 물리 기반 대기 산란(Rayleigh + Mie scattering)을 구현하여 현실적인 일몰, 파란 하늘, halo glow를 재현합니다.

![Demo](docs/demo.gif)
*실행 화면 예시*

## 주요 기능

### 🌍 Procedural Terrain Generation
- **3D Simplex Noise + fBm**: 6~8 octave의 프랙탈 노이즈로 자연스러운 지형 생성
- **Radial Displacement**: 구형 표면에 높이 정보를 더해 산, 계곡, 대륙 형성
- **Biome System**: 높이 기반 자동 색상 매핑
  - 심해 → 얕은 바다 → 해변 → 초원 → 숲 → 고지대 → 눈 덮인 산
- **Seed 기반 생성**: 정수 시드로 무한한 고유 행성 생성

### 🌅 Physically-Based Atmospheric Scattering
- **Nishita(1993) 모델** 구현
- **Rayleigh Scattering**: 파장별 산란 (하늘이 파란 이유)
- **Mie Scattering**: 에어로졸/입자 산란 (일몰의 붉은색, 태양 주변 halo)
- **실시간 Single Scattering**: 16~32 샘플로 최적화된 raymarching
- **Limb Darkening**: 행성 가장자리의 자연스러운 어둠
- **Optical Depth 계산**: Beer-Lambert 법칙 적용

### 🎮 인터랙티브 컨트롤
- **마우스 드래그**: 행성 회전 (yaw/pitch)
- **마우스 휠**: 줌 인/아웃 (거리 조절)
- **화살표 키**: 태양 방향 조절
- **ImGui 패널**: 실시간 파라미터 튜닝
  - 행성 시드 변경
  - 지형 높이 조절
  - 노이즈 옥타브 수정
  - 대기 산란 강도
  - 태양 위치

### ⚡ 성능 최적화
- **목표**: 1080p 60fps 이상
- Fullscreen quad raymarching (120~200 steps)
- Early-out 최적화
- 효율적인 SDF 기반 충돌 검출

## 기술 스택

- **언어**: C++17
- **그래픽 API**: OpenGL 4.3+ (Core Profile)
- **윈도우/입력**: GLFW 3.3+
- **OpenGL 로딩**: GLAD
- **수학 라이브러리**: GLM 0.9.9+
- **GUI**: Dear ImGui 1.89+

## 프로젝트 구조

```
ProceduralPlanetGenerator/
├── src/
│   ├── main.cpp              # 메인 루프, GLFW 설정, 입력 처리
│   ├── shader.h/cpp          # 쉐이더 로딩 및 관리
│   ├── renderer.h/cpp        # Fullscreen quad 렌더링
│   └── utils.h               # OpenGL 에러 체크 등 유틸리티
├── shaders/
│   ├── raymarch.vert         # Vertex 쉐이더 (passthrough)
│   ├── raymarch.frag         # Fragment 쉐이더 (메인 로직)
│   ├── noise.glsl            # 3D Simplex Noise + fBm
│   └── scattering.glsl       # 대기 산란 계산
├── external/                 # 외부 라이브러리 (사용자가 다운로드)
│   ├── glfw/
│   ├── glad/
│   ├── glm/
│   └── imgui/
├── CMakeLists.txt            # CMake 빌드 설정
├── .gitignore
└── README.md
```

## 빌드 방법

### 🌐 웹 브라우저에서 실행 (NEW!)

**Emscripten으로 WebAssembly 빌드 가능!**

상세한 가이드: **[WEB_DEPLOY.md](WEB_DEPLOY.md)**

```bash
# Windows
build_web.bat

# Linux/macOS
./build_web.sh
```

빌드 후 `build_web/ProceduralPlanetGenerator.html` 을 웹 서버로 실행!

---

### 💻 네이티브 빌드

#### 필수 요구사항

1. **CMake** 3.15 이상
2. **C++17 지원 컴파일러**
   - Windows: Visual Studio 2019+ 또는 MinGW
   - macOS: Xcode 11+ (Clang)
   - Linux: GCC 7+ 또는 Clang 6+
3. **OpenGL 4.3+** 지원 그래픽 카드

### 외부 라이브러리 설치

#### 1. GLFW
- [GLFW 다운로드](https://www.glfw.org/download.html)
- 미리 컴파일된 바이너리 또는 소스에서 빌드
- `external/glfw/` 에 복사

#### 2. GLAD
- [GLAD 웹 서비스](https://glad.dav1d.de/)
- 설정: OpenGL 4.3+, Core Profile, C/C++ 생성
- `external/glad/` 에 `include/` 및 `src/` 복사

#### 3. GLM
- [GLM GitHub](https://github.com/g-truc/glm)
- Header-only 라이브러리
- `external/glm/` 에 복사

#### 4. Dear ImGui
- [ImGui GitHub](https://github.com/ocornut/imgui)
- 최신 버전 다운로드
- `external/imgui/` 에 복사 (backends 폴더 포함)

### Windows (Visual Studio)

```bash
# 1. CMake 프로젝트 생성
mkdir build
cd build
cmake .. -G "Visual Studio 17 2022" -A x64

# 2. Visual Studio에서 열기
start ProceduralPlanetGenerator.sln

# 3. Release 모드로 빌드 (Ctrl+Shift+B)
```

또는 명령줄에서:
```bash
cmake --build . --config Release
```

### Linux / macOS

```bash
# 1. 빌드 디렉토리 생성
mkdir build && cd build

# 2. CMake 구성
cmake .. -DCMAKE_BUILD_TYPE=Release

# 3. 빌드
make -j$(nproc)  # Linux
make -j$(sysctl -n hw.ncpu)  # macOS

# 4. 실행
./ProceduralPlanetGenerator
```

### 실행

빌드가 완료되면 실행 파일이 `build/` 디렉토리에 생성됩니다.

```bash
# Windows
.\ProceduralPlanetGenerator.exe

# Linux/macOS
./ProceduralPlanetGenerator
```

**중요**: 실행 파일과 같은 디렉토리에 `shaders/` 폴더가 있어야 합니다. CMake가 자동으로 복사하지만, 수동 실행 시 주의하세요.

## 사용 방법

### 기본 조작

| 조작 | 설명 |
|------|------|
| **마우스 좌클릭 + 드래그** | 행성 회전 |
| **마우스 휠** | 줌 인/아웃 |
| **방향키 ←→** | 태양 수평 회전 |
| **방향키 ↑↓** | 태양 수직 회전 |
| **ESC** | 프로그램 종료 |

### ImGui 패널

왼쪽 상단의 "Planet Controls" 패널에서:
- **Seed**: 행성 시드 변경 (0~999999)
- **Terrain Height**: 지형 높이 스케일 (0.0~0.2)
- **Noise Octaves**: 노이즈 디테일 레벨 (3~10)
- **Scatter Intensity**: 대기 산란 강도 (0.1~3.0)
- **Atmo Radius**: 대기권 두께 (1.01~1.1)
- **Sun Theta/Phi**: 태양 각도 정밀 조정

### 성능 튜닝

성능이 낮다면:
1. **Noise Octaves** 감소 (7→5)
2. `raymarch.frag`의 `MAX_STEPS` 감소 (180→120)
3. `NUM_SAMPLES` 감소 (16→10)
4. 해상도 낮추기 (1280x720 → 1024x576)

## 핵심 참조 자료

프로젝트 구현 시 참고한 주요 자료:

1. **Scratchapixel - Simulating the Colors of the Sky**
   - https://www.scratchapixel.com/lessons/procedural-generation-virtual-worlds/simulating-sky
   - Nishita 모델의 상세한 설명 및 C++ 코드

2. **GPU Gems 2 Chapter 16 - Accurate Atmospheric Scattering**
   - https://developer.nvidia.com/gpugems/gpugems2/part-ii-shading-lighting-and-shadows/chapter-16-accurate-atmospheric-scattering
   - GPU 최적화 기법

3. **Sean O'Neill - Atmospheric Scattering (gamedev.net)**
   - Lookup table 최적화 기법
   - 실시간 렌더링 접근법

4. **Eric Bruneton - Precomputed Atmospheric Scattering**
   - https://ebruneton.github.io/precomputed_atmospheric_scattering/
   - 고급 기법 참조 (본 프로젝트는 single scattering으로 단순화)

5. **Stefan Gustavson - Simplex Noise**
   - 3D 노이즈 알고리즘 구현

## 알려진 이슈 및 개선점

### 현재 제한사항
- Single scattering만 구현 (multiple scattering 미구현)
- Clouds/구름 시스템 없음
- Oceans는 정적 (파도 애니메이션 없음)
- Shadows 없음 (self-shadowing)

### 향후 개선 계획
- [ ] Precomputed lookup tables로 성능 향상
- [ ] Multiple scattering 추가
- [ ] Volumetric clouds (3D noise)
- [ ] Ocean shader 개선 (Gerstner waves)
- [ ] Normal mapping for terrain detail
- [ ] Post-processing (Bloom, God rays)
- [ ] Planet types (Gas giant, Desert, Ice, etc.)

## 트러블슈팅

### 쉐이더 컴파일 에러: `#include` 지원 안 됨

GLSL은 기본적으로 `#include`를 지원하지 않습니다. 두 가지 해결책:

1. **방법 1**: 쉐이더 로더 수정하여 `#include` 전처리 구현
2. **방법 2**: `noise.glsl`과 `scattering.glsl` 내용을 `raymarch.frag`에 직접 복사

**권장**: C++ 단에서 쉐이더 전처리기를 구현하거나 [stb_include.h](https://github.com/nothings/stb/blob/master/stb_include.h)를 사용하세요.

임시 해결책으로 `shader.cpp`의 `readFile()` 함수를 수정:

```cpp
std::string Shader::readFile(const char* path) {
    // ... 기존 코드 ...
    
    // #include 처리 (간단한 구현)
    std::string result = stream.str();
    size_t pos = 0;
    while ((pos = result.find("#include", pos)) != std::string::npos) {
        size_t start = result.find("\"", pos) + 1;
        size_t end = result.find("\"", start);
        std::string includePath = result.substr(start, end - start);
        
        // 상대 경로 처리
        std::string includeFile = readFile(("shaders/" + includePath).c_str());
        result.replace(pos, end - pos + 1, includeFile);
    }
    
    return result;
}
```

### OpenGL 버전 에러

```
Failed to create GLFW window
```

→ 그래픽 카드가 OpenGL 4.3을 지원하지 않을 수 있습니다.
- 드라이버 업데이트
- `main.cpp`에서 버전을 4.1 이하로 낮추기 (기능 제한 있음)

### 성능 문제 (낮은 FPS)

- GPU 사용률 확인 (Task Manager / Activity Monitor)
- Integrated GPU 사용 중이라면 Dedicated GPU로 전환
- `MAX_STEPS`, `NUM_SAMPLES` 값 조정
- 해상도 낮추기

### ImGui가 표시되지 않음

- `imgui.ini` 파일이 있는지 확인
- ImGui 버전 호환성 확인 (1.89+ 권장)
- GLFW 콜백 순서 확인

## 라이선스

이 프로젝트는 교육 목적으로 작성되었습니다. 자유롭게 사용, 수정, 배포할 수 있습니다.

### 외부 라이브러리 라이선스
- **GLFW**: Zlib/libpng license
- **GLAD**: Public Domain / MIT
- **GLM**: MIT License
- **ImGui**: MIT License

## 기여

버그 리포트, 기능 제안, Pull Request 환영합니다!

## 연락처

질문이나 피드백이 있다면 이슈를 열어주세요.

---

**Enjoy creating your procedural planets! 🌍🚀**
