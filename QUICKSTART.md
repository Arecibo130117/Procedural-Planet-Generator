# 빠른 시작 가이드 (Quick Start)

이 문서는 프로젝트를 최대한 빠르게 실행하는 방법을 설명합니다.

---

## 5분 빠른 시작 (Windows)

### 1단계: 외부 라이브러리 다운로드

아래 4개 라이브러리를 다운로드하여 `external/` 폴더에 배치:

#### GLFW
- https://www.glfw.org/download.html
- **64-bit Windows binaries** 다운로드
- 압축 해제 후 `external/glfw/`에 복사

#### GLAD
- https://glad.dav1d.de/
- 설정: **OpenGL 4.3, Core Profile, C/C++**
- Generate → 다운로드
- `external/glad/include/` 및 `external/glad/src/` 생성

#### GLM
- https://github.com/g-truc/glm/releases
- 최신 릴리스 다운로드
- `external/glm/glm/` 에 헤더 파일들 배치

#### ImGui
- https://github.com/ocornut/imgui
- ZIP 다운로드 또는 Git clone
- `external/imgui/` 에 모든 파일 배치 (backends 폴더 포함!)

### 2단계: CMake 빌드

```cmd
mkdir build
cd build
cmake .. -G "Visual Studio 17 2022" -A x64
```

### 3단계: 컴파일

```cmd
cmake --build . --config Release
```

또는 Visual Studio에서 `ProceduralPlanetGenerator.sln` 열고 빌드 (Ctrl+Shift+B)

### 4단계: 실행

```cmd
cd Release
.\ProceduralPlanetGenerator.exe
```

---

## 5분 빠른 시작 (Linux)

### 1단계: 패키지 설치

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install -y build-essential cmake git
sudo apt install -y libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev
sudo apt install -y mesa-common-dev libgl1-mesa-dev
```

### 2단계: 외부 라이브러리 설치

```bash
# 자동 설치 스크립트 실행
chmod +x setup_external.sh
./setup_external.sh
```

**중요**: GLAD는 수동 생성 필요 (https://glad.dav1d.de/)

### 3단계: 빌드

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

### 4단계: 실행

```bash
./ProceduralPlanetGenerator
```

---

## 5분 빠른 시작 (macOS)

### 1단계: Homebrew 설치 (없다면)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 2단계: 패키지 설치

```bash
brew install cmake glfw glm
```

### 3단계: ImGui 및 GLAD

```bash
# ImGui
cd external
git clone https://github.com/ocornut/imgui.git
cd ..

# GLAD - 수동 생성 (https://glad.dav1d.de/)
```

### 4단계: 빌드

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(sysctl -n hw.ncpu)
```

### 5단계: 실행

```bash
./ProceduralPlanetGenerator
```

---

## 첫 실행 후 할 일

### 1. 카메라 조작 연습
- **마우스 드래그**: 행성 회전
- **마우스 휠**: 줌 인/아웃

### 2. 태양 위치 조절
- **화살표 키**: 태양 방향 변경
- 일몰/일출 효과 관찰

### 3. ImGui 패널 실험
- **Seed**: 12345 → 99999 (새로운 행성!)
- **Scatter Intensity**: 1.0 → 2.0 (대기 강조)
- **Terrain Height**: 0.08 → 0.15 (산악 행성)

### 4. 스크린샷 촬영
- 멋진 각도 찾기
- Windows: Win+PrtScn
- macOS: Cmd+Shift+3
- Linux: PrtScn

---

## 문제 해결 (빠른 체크리스트)

### ❌ "Failed to create GLFW window"
→ GPU 드라이버 업데이트 또는 OpenGL 버전 낮추기 (4.3 → 4.1)

### ❌ "Shader compilation error"
→ `#include` 문제. `shader.cpp`의 `processIncludes()` 확인

### ❌ ImGui 안 보임
→ `external/imgui/backends/` 폴더 있는지 확인

### ❌ 낮은 FPS (<30)
→ Release 모드로 빌드했는지 확인
→ `raymarch.frag`의 `NUM_SAMPLES` 감소 (16 → 10)

### ❌ 검은 화면
→ 콘솔에서 OpenGL 버전 확인
→ `shaders/` 폴더가 실행 파일 옆에 있는지 확인

---

## 다음 단계

### 더 자세한 정보
- **README.md**: 전체 프로젝트 개요
- **docs/BUILD_GUIDE.md**: 상세 빌드 가이드
- **docs/TECHNICAL.md**: 알고리즘 설명

### 코드 수정
- `shaders/raymarch.frag`: 색상, 지형 조정
- `src/main.cpp`: 카메라 속도, 윈도우 크기

### 참여
- GitHub Issues에 버그 리포트
- 멋진 행성 스크린샷 공유!

---

**즐거운 행성 생성 되세요! 🌍✨**
