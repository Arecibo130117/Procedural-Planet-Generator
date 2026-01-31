# 상세 빌드 가이드

이 문서는 프로젝트를 처음부터 빌드하는 상세한 단계별 가이드입니다.

## 목차
1. [외부 라이브러리 설치](#외부-라이브러리-설치)
2. [Windows 빌드](#windows-빌드)
3. [Linux 빌드](#linux-빌드)
4. [macOS 빌드](#macos-빌드)
5. [쉐이더 #include 처리](#쉐이더-include-처리)
6. [문제 해결](#문제-해결)

---

## 외부 라이브러리 설치

### 디렉토리 구조

프로젝트 루트에 `external/` 폴더를 만들고 다음과 같이 구성:

```
external/
├── glfw/
│   ├── include/
│   │   └── GLFW/
│   └── lib-vc2022/ (or lib/)
│       └── glfw3.lib
├── glad/
│   ├── include/
│   │   ├── glad/
│   │   └── KHR/
│   └── src/
│       └── glad.c
├── glm/
│   └── glm/
│       ├── glm.hpp
│       └── ... (other headers)
└── imgui/
    ├── imgui.h
    ├── imgui.cpp
    ├── backends/
    │   ├── imgui_impl_glfw.h
    │   ├── imgui_impl_glfw.cpp
    │   ├── imgui_impl_opengl3.h
    │   └── imgui_impl_opengl3.cpp
    └── ... (other imgui files)
```

### 1. GLFW 설치

#### 방법 A: 미리 컴파일된 바이너리 (권장)

1. https://www.glfw.org/download.html 방문
2. 운영체제에 맞는 바이너리 다운로드
   - **Windows**: 64-bit Windows binaries
   - **macOS**: macOS pre-compiled binaries
   - **Linux**: 아래 소스 빌드 참조
3. 압축 해제 후 `external/glfw/`에 복사

#### 방법 B: 소스에서 빌드 (Linux/고급)

```bash
git clone https://github.com/glfw/glfw.git
cd glfw
mkdir build && cd build
cmake .. -DCMAKE_INSTALL_PREFIX=../../glfw-install
make -j$(nproc)
make install
```

### 2. GLAD 생성

1. https://glad.dav1d.de/ 방문
2. 설정:
   - **Language**: C/C++
   - **Specification**: OpenGL
   - **gl**: Version 4.3 (또는 더 높음)
   - **Profile**: Core
   - **Options**: 
     - ✅ Generate a loader
3. "GENERATE" 클릭 후 다운로드
4. 압축 해제:
   - `include/` → `external/glad/include/`
   - `src/` → `external/glad/src/`

### 3. GLM 설치

#### 방법 A: 직접 다운로드

1. https://github.com/g-truc/glm/releases 방문
2. 최신 릴리스 다운로드 (e.g., `glm-0.9.9.8.zip`)
3. 압축 해제 후 `glm/` 폴더를 `external/glm/`에 복사

#### 방법 B: Git clone

```bash
cd external
git clone https://github.com/g-truc/glm.git
```

### 4. ImGui 설치

```bash
cd external
git clone https://github.com/ocornut/imgui.git
```

또는 https://github.com/ocornut/imgui 에서 ZIP 다운로드

**중요**: `backends/` 폴더가 포함되어 있는지 확인!

---

## Windows 빌드

### 필수 도구
- Visual Studio 2019 이상 (Community Edition 가능)
- CMake 3.15 이상

### Visual Studio에서 빌드

#### 1. CMake 프로젝트 생성

```cmd
mkdir build
cd build
cmake .. -G "Visual Studio 17 2022" -A x64
```

다른 Visual Studio 버전:
- VS 2019: `"Visual Studio 16 2019"`
- VS 2022: `"Visual Studio 17 2022"`

#### 2. Visual Studio에서 열기

```cmd
start ProceduralPlanetGenerator.sln
```

#### 3. 빌드
- 상단 메뉴: **빌드** → **솔루션 빌드** (Ctrl+Shift+B)
- 또는 상단 드롭다운에서 **Release** 선택 후 F5

#### 4. 실행

빌드 완료 후:
```cmd
cd Release
.\ProceduralPlanetGenerator.exe
```

### 명령줄에서 빌드 (선택사항)

```cmd
cmake --build . --config Release
cmake --build . --config Release --target ProceduralPlanetGenerator
```

### MinGW (MSYS2)

```bash
# MSYS2 패키지 설치
pacman -S mingw-w64-x86_64-cmake mingw-w64-x86_64-gcc

mkdir build && cd build
cmake .. -G "MinGW Makefiles"
mingw32-make -j$(nproc)
```

---

## Linux 빌드

### 필수 패키지 설치

#### Ubuntu/Debian
```bash
sudo apt update
sudo apt install -y build-essential cmake git
sudo apt install -y libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev libxext-dev
sudo apt install -y mesa-common-dev libgl1-mesa-dev
```

#### Fedora/RHEL
```bash
sudo dnf install -y gcc-c++ cmake git
sudo dnf install -y libXrandr-devel libXinerama-devel libXcursor-devel libXi-devel
sudo dnf install -y mesa-libGL-devel
```

#### Arch Linux
```bash
sudo pacman -S base-devel cmake git
sudo pacman -S libxrandr libxinerama libxcursor libxi mesa
```

### GLFW 소스에서 빌드

```bash
cd external
git clone https://github.com/glfw/glfw.git
cd glfw
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
sudo make install  # 또는 로컬 설치
```

### 프로젝트 빌드

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

### 실행

```bash
./ProceduralPlanetGenerator
```

---

## macOS 빌드

### 필수 도구
- Xcode Command Line Tools
- CMake (Homebrew로 설치 권장)

### Homebrew 설치 (아직 없다면)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 패키지 설치

```bash
brew install cmake glfw glm
```

**참고**: GLFW와 GLM을 Homebrew로 설치하면 `external/` 디렉토리가 필요 없을 수 있습니다. CMake가 자동으로 찾습니다.

### 빌드

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(sysctl -n hw.ncpu)
```

### 실행

```bash
./ProceduralPlanetGenerator
```

### Xcode에서 빌드 (선택사항)

```bash
cmake .. -G Xcode
open ProceduralPlanetGenerator.xcodeproj
```

---

## 쉐이더 #include 처리

GLSL은 기본적으로 `#include`를 지원하지 않습니다. 해결 방법:

### 방법 1: 수동 병합 (간단)

`raymarch.frag`를 편집하여 `#include` 라인을 제거하고 파일 내용을 직접 복사:

```glsl
#version 430 core
// ... uniforms ...

// ============ noise.glsl 내용 복사 ============
// (noise.glsl의 모든 내용을 여기 붙여넣기)

// ============ scattering.glsl 내용 복사 ============
// (scattering.glsl의 모든 내용을 여기 붙여넣기)

// ============ main code ============
void main() {
    // ...
}
```

### 방법 2: 쉐이더 전처리기 구현 (권장)

`shader.cpp`의 `readFile()` 함수를 수정:

```cpp
#include <filesystem>

std::string Shader::readFile(const char* path) {
    std::ifstream file;
    std::stringstream stream;
    
    file.exceptions(std::ifstream::failbit | std::ifstream::badbit);
    
    try {
        file.open(path);
        stream << file.rdbuf();
        file.close();
        
        std::string content = stream.str();
        
        // #include 처리
        content = processIncludes(content, path);
        
        return content;
    }
    catch (std::ifstream::failure& e) {
        std::cerr << "[Shader Error] Failed to read file: " << path << std::endl;
        return "";
    }
}

std::string Shader::processIncludes(const std::string& source, const char* filepath) {
    std::string result = source;
    std::filesystem::path basePath = std::filesystem::path(filepath).parent_path();
    
    size_t pos = 0;
    while ((pos = result.find("#include", pos)) != std::string::npos) {
        // #include "filename" 파싱
        size_t quoteStart = result.find("\"", pos);
        if (quoteStart == std::string::npos) break;
        
        size_t quoteEnd = result.find("\"", quoteStart + 1);
        if (quoteEnd == std::string::npos) break;
        
        std::string includePath = result.substr(quoteStart + 1, quoteEnd - quoteStart - 1);
        std::filesystem::path fullPath = basePath / includePath;
        
        // 재귀적으로 include 파일 읽기
        std::string includeContent = readFile(fullPath.string().c_str());
        
        // #include 라인을 파일 내용으로 교체
        size_t lineEnd = result.find("\n", pos);
        result.replace(pos, lineEnd - pos, includeContent);
        
        pos += includeContent.length();
    }
    
    return result;
}
```

`shader.h`에 추가:
```cpp
private:
    std::string processIncludes(const std::string& source, const char* filepath);
```

### 방법 3: stb_include 사용

1. https://github.com/nothings/stb/blob/master/stb_include.h 다운로드
2. `src/` 폴더에 복사
3. `shader.cpp`에서 사용:

```cpp
#define STB_INCLUDE_IMPLEMENTATION
#include "stb_include.h"

std::string Shader::readFile(const char* path) {
    char error[256];
    char* result = stb_include_file((char*)path, "", "shaders", error);
    
    if (result == nullptr) {
        std::cerr << "[Shader Error] " << error << std::endl;
        return "";
    }
    
    std::string content(result);
    free(result);
    return content;
}
```

---

## 문제 해결

### OpenGL 버전 에러

**증상**: "Failed to create GLFW window" 또는 black screen

**해결**:
1. GPU 드라이버 업데이트
2. OpenGL 버전 확인:
   ```cpp
   std::cout << "OpenGL: " << glGetString(GL_VERSION) << std::endl;
   ```
3. 버전 낮추기 (main.cpp):
   ```cpp
   glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
   glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 1);  // 4.3 → 4.1
   ```

### 쉐이더 컴파일 에러

**증상**: Shader compilation error 메시지

**해결**:
1. 에러 로그 확인 (콘솔 출력)
2. `#include` 문제라면 위 방법 적용
3. GLSL 버전 확인 (`#version 430 core` → `#version 410 core`)

### ImGui 표시 안 됨

**증상**: GUI 패널이 보이지 않음

**해결**:
1. ImGui backends 파일 확인:
   - `imgui_impl_glfw.cpp`
   - `imgui_impl_opengl3.cpp`
2. GLSL 버전 문자열 확인:
   ```cpp
   ImGui_ImplOpenGL3_Init("#version 430");  // OpenGL 버전에 맞게
   ```

### 링크 에러 (Undefined reference)

**증상**: `undefined reference to glfw...` 등

**해결**:
1. CMake에서 라이브러리 경로 확인
2. Windows: `lib-vc2022` 폴더명 확인 (Visual Studio 버전에 맞게)
3. Linux: GLFW 재설치
   ```bash
   sudo apt install libglfw3-dev
   ```

### 성능 문제 (낮은 FPS)

**해결**:
1. Release 모드로 빌드했는지 확인
2. Integrated GPU가 아닌 Dedicated GPU 사용 설정
   - Windows: NVIDIA Control Panel → Manage 3D Settings
3. `raymarch.frag`에서 샘플 수 감소:
   ```glsl
   const int NUM_SAMPLES = 10;  // 16 → 10
   const int NUM_SAMPLES_LIGHT = 6;  // 8 → 6
   ```

### macOS: 쉐이더에서 `#version 430` 에러

**증상**: macOS는 OpenGL 4.1까지만 지원

**해결**:
1. 모든 쉐이더 `#version 430` → `#version 410`
2. 일부 기능 제한될 수 있음 (대부분 작동)

### Linux: GLFW window not appearing

**증상**: 프로그램이 실행되지만 창이 안 뜸

**해결**:
1. Wayland 대신 X11 사용:
   ```bash
   export GDK_BACKEND=x11
   ./ProceduralPlanetGenerator
   ```
2. 또는 GLFW를 X11로 빌드

---

## 추가 리소스

- **GLFW 문서**: https://www.glfw.org/documentation.html
- **OpenGL 튜토리얼**: https://learnopengl.com/
- **GLM 문서**: https://glm.g-truc.net/
- **ImGui 가이드**: https://github.com/ocornut/imgui/wiki

빌드 중 문제가 발생하면 GitHub 이슈를 열어주세요!
