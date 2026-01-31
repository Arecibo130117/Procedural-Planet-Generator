# 프로젝트 구조

```
ProceduralPlanetGenerator/
│
├── src/                          # C++ 소스 코드
│   ├── main.cpp                  # 메인 엔트리포인트, GLFW 루프, ImGui
│   ├── shader.h                  # Shader 클래스 헤더
│   ├── shader.cpp                # Shader 로딩/컴파일/링크, #include 전처리
│   ├── renderer.h                # Renderer 클래스 헤더
│   ├── renderer.cpp              # Fullscreen quad 렌더링
│   └── utils.h                   # OpenGL 에러 체크 등 유틸리티
│
├── shaders/                      # GLSL 쉐이더 파일
│   ├── raymarch.vert             # Vertex 쉐이더 (passthrough)
│   ├── raymarch.frag             # Fragment 쉐이더 (메인 렌더링 로직)
│   ├── noise.glsl                # 3D Simplex Noise + fBm 라이브러리
│   └── scattering.glsl           # Atmospheric scattering 계산 라이브러리
│
├── external/                     # 외부 라이브러리 (사용자가 설치)
│   ├── glfw/                     # GLFW (윈도우/입력)
│   │   ├── include/
│   │   └── lib/
│   ├── glad/                     # GLAD (OpenGL 로더)
│   │   ├── include/
│   │   └── src/
│   ├── glm/                      # GLM (수학 라이브러리)
│   │   └── glm/
│   └── imgui/                    # Dear ImGui (GUI)
│       ├── imgui.h
│       ├── imgui.cpp
│       └── backends/
│
├── docs/                         # 문서
│   ├── TECHNICAL.md              # 기술 문서 (알고리즘, 수식, 구현 세부사항)
│   ├── BUILD_GUIDE.md            # 상세 빌드 가이드 (OS별 단계)
│   └── REFERENCES.md             # 참조 자료 및 학습 리소스
│
├── build/                        # CMake 빌드 디렉토리 (gitignore)
│   ├── ProceduralPlanetGenerator.exe  (Windows)
│   ├── ProceduralPlanetGenerator      (Linux/macOS)
│   └── shaders/                  # 쉐이더 복사본 (자동 생성)
│
├── CMakeLists.txt                # CMake 빌드 설정
├── .gitignore                    # Git 무시 파일
├── README.md                     # 프로젝트 개요 및 사용 가이드
├── LICENSE                       # MIT 라이선스
├── CHANGELOG.md                  # 버전 히스토리
├── PROJECT_STRUCTURE.md          # 이 파일
├── setup_external.bat            # Windows 라이브러리 설치 스크립트
└── setup_external.sh             # Linux/macOS 라이브러리 설치 스크립트
```

---

## 파일별 상세 설명

### 핵심 소스 파일

#### **src/main.cpp** (약 300줄)
- GLFW 초기화 및 OpenGL 설정
- ImGui 초기화 및 UI 렌더링
- 메인 렌더 루프
- 카메라 컨트롤 (Camera 구조체)
- 태양 방향 컨트롤 (Sun 구조체)
- 입력 처리 (마우스, 키보드)
- Uniform 변수 설정

**주요 함수**:
- `main()`: 프로그램 엔트리포인트
- `framebuffer_size_callback()`: 윈도우 리사이즈
- `mouse_button_callback()`: 마우스 버튼 처리
- `mouse_callback()`: 마우스 이동 (카메라 회전)
- `scroll_callback()`: 마우스 휠 (줌)
- `processInput()`: 키보드 입력 (태양 조절, ESC)

#### **src/shader.h/cpp** (약 150줄)
- 쉐이더 파일 읽기 및 컴파일
- `#include` 전처리 (GLSL 표준에 없는 기능)
- 쉐이더 프로그램 링크
- Uniform 설정 헬퍼 함수들
- 에러 체크 및 로깅

**주요 메서드**:
- `Shader(vertexPath, fragmentPath)`: 생성자
- `use()`: 쉐이더 활성화
- `setFloat()`, `setVec3()`, `setMat4()` 등: Uniform setter
- `readFile()`: 파일 읽기
- `processIncludes()`: #include 전처리
- `compileShader()`: 쉐이더 컴파일
- `checkCompileErrors()`: 에러 로깅

#### **src/renderer.h/cpp** (약 80줄)
- Fullscreen quad VAO/VBO 생성
- Quad 렌더링
- 리소스 정리

**주요 메서드**:
- `Renderer()`: VAO/VBO 초기화
- `renderQuad()`: 6개 정점 그리기
- `cleanup()`: 리소스 해제

#### **src/utils.h** (약 30줄)
- OpenGL 에러 체크 매크로
- `glCheckError()`: 에러 코드를 문자열로 변환 및 출력

---

### 쉐이더 파일

#### **shaders/raymarch.vert** (약 10줄)
- 간단한 passthrough vertex shader
- Fullscreen quad의 정점 위치 및 텍스처 좌표 전달

#### **shaders/raymarch.frag** (약 250줄)
**최종 렌더링 로직 포함**:
- Uniform 선언 (카메라, 태양, 행성 파라미터)
- `noise.glsl` 및 `scattering.glsl` include
- SDF 함수 (`sdSphere`, `sceneSDF`)
- Terrain generation (`getTerrainHeight`, `displaceSurface`)
- Biome coloring (`getSurfaceColor`)
- Normal 계산 (`calculateNormal`)
- Raymarching (`raymarch`)
- `main()`: 
  - Ray 생성
  - Raymarch로 표면 찾기
  - 표면 색상 계산
  - Atmospheric scattering 적용
  - Post-processing (tone mapping, gamma correction)

#### **shaders/noise.glsl** (약 200줄)
- 3D Simplex Noise 구현
- Permutation table (512개 엔트리)
- Gradient vectors (12개)
- `simplexNoise3D()`: 메인 노이즈 함수
- `fbm()`: Fractional Brownian Motion
- `turbulence()`: 절댓값 노이즈

#### **shaders/scattering.glsl** (약 150줄)
- Physically-based atmospheric scattering
- **상수**: betaR, betaM, Hr, Hm, g
- **Phase functions**: `phaseRayleigh()`, `phaseMie()`
- **Density functions**: `densityRayleigh()`, `densityMie()`
- **Ray-sphere intersection**: `raySphereIntersect()`
- **Optical depth**: `computeOpticalDepth()`
- **메인 함수**: `computeAtmosphericScattering()`
- **추가**: `limbDarkening()`

---

### 빌드 시스템

#### **CMakeLists.txt** (약 120줄)
- CMake 최소 버전: 3.15
- C++17 표준 설정
- 외부 라이브러리 경로 설정
- 플랫폼별 링크 설정 (Windows/Linux/macOS)
- 쉐이더 자동 복사
- 빌드 정보 출력

**사용자 설정 필요**:
- `GLFW_DIR`
- `GLM_DIR`
- `GLAD_DIR`
- `IMGUI_DIR`

---

### 문서

#### **README.md** (약 400줄)
- 프로젝트 개요
- 주요 기능 설명
- 빌드 방법 (간략)
- 사용 방법 (컨트롤)
- 성능 튜닝
- 핵심 참조 자료
- 알려진 이슈

#### **docs/TECHNICAL.md** (약 500줄)
- Raymarching 알고리즘 설명
- SDF 수학
- Simplex Noise 원리
- Atmospheric Scattering 상세 (Nishita 모델)
- Phase functions 수식
- Optical depth 계산
- Biome system
- 최적화 전략
- 디버깅 팁

#### **docs/BUILD_GUIDE.md** (약 400줄)
- 외부 라이브러리 설치 방법 (GLFW, GLAD, GLM, ImGui)
- Windows 빌드 (Visual Studio, MinGW)
- Linux 빌드 (패키지 설치, 빌드)
- macOS 빌드 (Homebrew, Xcode)
- 쉐이더 #include 처리 방법
- 문제 해결 (OpenGL 에러, 성능 문제 등)

#### **docs/REFERENCES.md** (약 300줄)
- 핵심 참조 논문 (Nishita 1993 등)
- 온라인 자료 (Scratchapixel, GPU Gems 등)
- 학습 리소스 (OpenGL 튜토리얼, 쉐이더 가이드)
- 관련 프로젝트
- 서적 추천

---

### 설정 파일

#### **.gitignore**
- 빌드 디렉토리 무시
- IDE 설정 파일
- 컴파일된 바이너리
- 로그 파일

#### **LICENSE** (MIT)
- 본 프로젝트: MIT 라이선스
- 외부 라이브러리 라이선스 명시

#### **CHANGELOG.md**
- 버전 히스토리
- 현재: v1.0.0 (초기 릴리스)
- 향후 계획 (v1.1, v1.2, v2.0)

---

### 설치 스크립트

#### **setup_external.bat** (Windows)
- `external/` 디렉토리 생성
- Git으로 GLM, ImGui 클론
- GLFW, GLAD 수동 다운로드 안내

#### **setup_external.sh** (Linux/macOS)
- 자동으로 GLFW 빌드
- GLM, ImGui 클론
- GLAD 수동 생성 안내

---

## 데이터 흐름

```
[main.cpp]
    ↓
    ├── Camera 구조체 → cameraPos 계산
    ├── Sun 구조체 → sunDir 계산
    ↓
[Shader Uniform 설정]
    ↓
[Renderer::renderQuad()]
    ↓
[raymarch.vert] → gl_Position, TexCoord
    ↓
[raymarch.frag]
    ↓
    ├── Ray 생성 (invViewProj)
    ├── [noise.glsl] → Terrain height
    ├── Raymarch → 표면 찾기
    ├── Surface color (biome)
    ├── [scattering.glsl] → 대기 산란
    ↓
[최종 FragColor]
```

---

## 확장 가능성

### 새로운 행성 타입 추가
1. `raymarch.frag`에 새로운 biome 로직 추가
2. `noise.glsl`에 다른 노이즈 함수 추가 (e.g., Worley noise)

### 구름 추가
1. `shaders/clouds.glsl` 생성
2. `raymarch.frag`에서 volumetric raymarching 추가

### Multiple Scattering
1. `scattering.glsl`에 2차 산란 계산 추가
2. 성능을 위해 lookup table 사용

### 행성 링 (토성 스타일)
1. Disk SDF 추가
2. Transparency 및 shadow 처리

---

## 디버깅 가이드

### 쉐이더 디버깅
- 특정 값을 색상으로 출력:
  ```glsl
  FragColor = vec4(vec3(value), 1.0);  // Grayscale
  FragColor = vec4(normal * 0.5 + 0.5, 1.0);  // Normal
  ```

### OpenGL 에러 추적
- 모든 OpenGL 호출 후 `glCheckError()` 사용
- 콘솔 출력 확인

### 성능 프로파일링
- FPS 측정: ImGui에서 `io.Framerate`
- GPU 사용률: Windows Task Manager, nvidia-smi

---

이 구조는 확장 및 유지보수를 염두에 두고 설계되었습니다. 각 모듈은 독립적으로 테스트 및 수정 가능합니다.
