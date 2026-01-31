# 🌐 웹 배포 가이드 (Web Deployment Guide)

이 프로젝트를 웹 브라우저에서 실행 가능한 **WebAssembly + WebGL** 애플리케이션으로 빌드하는 방법입니다.

---

## 📋 목차

1. [Emscripten 설치](#emscripten-설치)
2. [웹 빌드 방법](#웹-빌드-방법)
3. [로컬 테스트](#로컬-테스트)
4. [웹 호스팅 배포](#웹-호스팅-배포)
5. [문제 해결](#문제-해결)

---

## 🔧 Emscripten 설치

### Windows

```bash
# 1. Emscripten SDK 다운로드
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk

# 2. 최신 버전 설치
emsdk install latest

# 3. 활성화
emsdk activate latest

# 4. 환경 변수 설정
emsdk_env.bat

# 5. 확인
emcc --version
```

### Linux / macOS

```bash
# 1. Emscripten SDK 다운로드
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk

# 2. 최신 버전 설치
./emsdk install latest

# 3. 활성화
./emsdk activate latest

# 4. 환경 변수 설정
source ./emsdk_env.sh

# 5. 확인
emcc --version
```

**중요**: 매번 새 터미널을 열 때마다 `emsdk_env` 스크립트를 실행해야 합니다!

---

## 🔨 웹 빌드 방법

### 자동 빌드 (권장)

#### Windows
```bash
build_web.bat
```

#### Linux / macOS
```bash
chmod +x build_web.sh
./build_web.sh
```

### 수동 빌드

```bash
# 1. 빌드 디렉토리 생성
mkdir build_web
cd build_web

# 2. CMake 구성
emcmake cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=../CMakeLists_web.txt

# 3. 빌드
emmake make -j4

# 완료!
```

### 빌드 출력 파일

빌드 완료 후 `build_web/` 디렉토리에 다음 파일들이 생성됩니다:

```
build_web/
├── ProceduralPlanetGenerator.html    # 메인 HTML 파일
├── ProceduralPlanetGenerator.js      # JavaScript 로더
├── ProceduralPlanetGenerator.wasm    # WebAssembly 바이너리
└── ProceduralPlanetGenerator.data    # 임베디드 리소스 (쉐이더)
```

---

## 🚀 로컬 테스트

빌드가 완료되면 로컬 웹 서버를 실행하여 테스트할 수 있습니다.

### 방법 1: Python (권장)

```bash
cd build_web
python -m http.server 8080
```

### 방법 2: Python 3

```bash
cd build_web
python3 -m http.server 8080
```

### 방법 3: Node.js (http-server)

```bash
npm install -g http-server
cd build_web
http-server -p 8080
```

### 방법 4: PHP

```bash
cd build_web
php -S localhost:8080
```

### 브라우저에서 열기

http://localhost:8080/ProceduralPlanetGenerator.html

**지원 브라우저**:
- ✅ Chrome / Edge (권장)
- ✅ Firefox
- ✅ Safari (macOS/iOS)
- ⚠️ 모바일 브라우저 (성능 제한)

---

## 🌐 웹 호스팅 배포

### GitHub Pages로 배포

#### 1단계: 빌드 파일 준비

```bash
# docs 폴더에 빌드 파일 복사
mkdir -p docs
cp build_web/ProceduralPlanetGenerator.* docs/
cp build_web/ProceduralPlanetGenerator.data docs/
```

#### 2단계: Git 커밋 & 푸시

```bash
git add docs/
git commit -m "Add web build for GitHub Pages"
git push origin main
```

#### 3단계: GitHub Pages 활성화

1. GitHub 저장소 → **Settings**
2. **Pages** 섹션
3. Source: **main branch** → `/docs` folder
4. **Save**

5-10분 후 `https://your-username.github.io/Procedural-Planet-Generator/ProceduralPlanetGenerator.html` 에서 접속 가능!

---

### Netlify로 배포

#### 1단계: Netlify에 가입

https://www.netlify.com/

#### 2단계: 빌드 파일 드래그 & 드롭

1. Netlify 대시보드 → **Sites** → **Add new site** → **Deploy manually**
2. `build_web/` 폴더를 드래그 & 드롭
3. 자동으로 URL 생성됨 (예: `https://random-name-12345.netlify.app`)

#### 3단계 (선택): 커스텀 도메인 설정

Netlify 설정에서 커스텀 도메인 연결 가능

---

### Vercel로 배포

```bash
# 1. Vercel CLI 설치
npm install -g vercel

# 2. 배포
cd build_web
vercel

# 3. 프로덕션 배포
vercel --prod
```

---

### 기타 호스팅 옵션

- **AWS S3 + CloudFront**: 정적 웹사이트 호스팅
- **Azure Static Web Apps**
- **Google Firebase Hosting**
- **itch.io**: 게임/인터랙티브 프로젝트 전용

---

## ⚙️ 웹 빌드 최적화

### 파일 크기 줄이기

`CMakeLists_web.txt`에서 최적화 플래그 조정:

```cmake
# 더 작은 파일 크기 (느린 빌드)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Oz")

# 더 빠른 실행 (큰 파일)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O3")
```

### 메모리 제한 조정

```cmake
# 기본: 256MB
set(EMSCRIPTEN_LINK_FLAGS "${EMSCRIPTEN_LINK_FLAGS} -s TOTAL_MEMORY=268435456")

# 더 큰 메모리 (복잡한 행성용)
set(EMSCRIPTEN_LINK_FLAGS "${EMSCRIPTEN_LINK_FLAGS} -s TOTAL_MEMORY=536870912")  # 512MB
```

---

## 🐛 문제 해결

### 1. "emcc not found" 에러

**해결**: Emscripten 환경 변수 설정

```bash
# Windows
emsdk_env.bat

# Linux/macOS
source ./emsdk_env.sh
```

---

### 2. 빌드 중 "GLFW not found" 에러

**해결**: Emscripten은 GLFW를 자체적으로 제공합니다. `CMakeLists_web.txt`를 사용하세요.

```bash
emcmake cmake .. -DCMAKE_TOOLCHAIN_FILE=../CMakeLists_web.txt
```

---

### 3. 브라우저에서 "CORS error" 발생

**해결**: 로컬 웹 서버를 사용해야 합니다. `file://` 프로토콜은 지원하지 않습니다.

```bash
python -m http.server 8080
```

---

### 4. 쉐이더 파일을 찾을 수 없음

**해결**: 쉐이더가 임베디드되었는지 확인

```bash
# 빌드 시 자동으로 임베디드됨
--preload-file shaders@/shaders
```

`.data` 파일이 `.html` 파일과 같은 디렉토리에 있는지 확인하세요.

---

### 5. 메모리 부족 에러

**해결**: `TOTAL_MEMORY` 증가

```cmake
-s TOTAL_MEMORY=536870912  # 512MB로 증가
```

또는 `ALLOW_MEMORY_GROWTH=1` 사용 (약간 느림)

---

### 6. ImGui가 표시되지 않음

**해결**: ImGui Emscripten 백엔드가 제대로 링크되었는지 확인

```cmake
${IMGUI_DIR}/backends/imgui_impl_glfw.cpp
${IMGUI_DIR}/backends/imgui_impl_opengl3.cpp
```

---

### 7. 성능이 느림

**최적화 팁**:

1. **Release 모드로 빌드**
   ```bash
   -DCMAKE_BUILD_TYPE=Release
   ```

2. **raymarching steps 감소**
   - `shaders/raymarch.frag`에서 `MAX_STEPS` 줄이기

3. **Post-processing 끄기**
   - ImGui에서 비활성화

4. **해상도 낮추기**
   - 브라우저 창 크기 줄이기

---

## 📊 웹 vs 네이티브 성능 비교

| 항목 | 네이티브 | WebAssembly |
|------|----------|-------------|
| **FPS (1080p)** | 60+ | 30-60 |
| **시작 시간** | 즉시 | 2-5초 (다운로드) |
| **메모리** | ~200MB | ~300MB (브라우저 오버헤드) |
| **파일 크기** | 5-10MB | 15-20MB (WASM + 데이터) |
| **호환성** | OS 의존적 | 모든 브라우저 |

---

## 🎯 웹 배포 체크리스트

빌드 전:
- [ ] Emscripten 설치 완료
- [ ] `emsdk_env` 실행
- [ ] 외부 라이브러리 (GLM, ImGui) 준비

빌드:
- [ ] `build_web.bat` 또는 `build_web.sh` 실행
- [ ] 빌드 성공 확인 (4개 파일 생성)

테스트:
- [ ] 로컬 웹 서버 실행
- [ ] 브라우저에서 정상 작동 확인
- [ ] 모든 기능 테스트

배포:
- [ ] 호스팅 서비스 선택
- [ ] 파일 업로드
- [ ] 공개 URL 테스트

---

## 🔗 유용한 링크

- **Emscripten 공식 문서**: https://emscripten.org/docs/
- **WebGL 호환성**: https://caniuse.com/webgl2
- **WebAssembly 소개**: https://webassembly.org/

---

## 📝 라이선스

웹 빌드도 동일한 MIT 라이선스를 따릅니다.

---

**이제 전 세계 누구나 브라우저에서 당신의 행성을 탐험할 수 있습니다! 🌍🚀**
