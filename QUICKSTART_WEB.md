# 🚀 웹 배포 빠른 시작 (5분)

## 1️⃣ Emscripten 설치 (한 번만)

### Windows
```bash
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk
emsdk install latest
emsdk activate latest
emsdk_env.bat
```

### Linux/macOS
```bash
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk
./emsdk install latest
./emsdk activate latest
source ./emsdk_env.sh
```

---

## 2️⃣ 빌드 (원클릭!)

### Windows
```bash
build_web.bat
```

### Linux/macOS
```bash
chmod +x build_web.sh
./build_web.sh
```

**완료!** 🎉

---

## 3️⃣ 로컬 테스트

```bash
cd build_web
python -m http.server 8080
```

브라우저에서 열기:
```
http://localhost:8080/ProceduralPlanetGenerator.html
```

---

## 4️⃣ 웹 호스팅 (선택)

### GitHub Pages

```bash
# 1. docs 폴더에 복사
mkdir -p docs
cp build_web/ProceduralPlanetGenerator.* docs/
cp build_web/*.data docs/

# 2. 커밋 & 푸시
git add docs/
git commit -m "Add web build"
git push

# 3. GitHub Settings → Pages → Source: /docs
```

5-10분 후 → `https://your-username.github.io/repo-name/ProceduralPlanetGenerator.html`

### Netlify (드래그 & 드롭)

1. https://www.netlify.com/ 가입
2. `build_web/` 폴더를 드래그 & 드롭
3. 즉시 URL 생성! ✅

---

## 🎮 사용 방법

웹 버전도 데스크톱과 동일하게 작동합니다:

- **마우스 드래그**: 행성 회전
- **마우스 휠**: 줌
- **화살표 키**: 태양 조절
- **ImGui 패널**: 모든 파라미터 조절 가능!

---

## 📱 모바일 지원

- ✅ Chrome/Safari 모바일 브라우저
- ✅ 터치로 회전 가능
- ⚠️ 성능은 PC보다 낮음 (30 FPS)

---

## 🐛 문제가 있나요?

전체 가이드: **[WEB_DEPLOY.md](WEB_DEPLOY.md)**

---

**이제 전 세계와 공유하세요! 🌍✨**
