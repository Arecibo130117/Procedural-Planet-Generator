# 웹 배포 파일

이 폴더는 Emscripten 웹 빌드에 필요한 파일들을 포함합니다.

## 파일 설명

- **shell.html**: 커스텀 HTML 템플릿
  - Emscripten이 이 템플릿을 사용하여 최종 HTML 생성
  - 로딩 화면, 진행 표시줄, UI 스타일 포함

## 빌드 방법

프로젝트 루트에서:

```bash
# Windows
build_web.bat

# Linux/macOS
./build_web.sh
```

자세한 내용은 `WEB_DEPLOY.md`를 참조하세요.
