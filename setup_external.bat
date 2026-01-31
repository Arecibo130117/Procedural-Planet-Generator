@echo off
REM ============================================================================
REM 외부 라이브러리 다운로드 및 설치 스크립트 (Windows)
REM ============================================================================

echo ========================================
echo Procedural Planet Generator
echo External Libraries Setup
echo ========================================
echo.

REM 외부 디렉토리 생성
if not exist "external" mkdir external
cd external

echo [1/4] Downloading GLFW...
if not exist "glfw" (
    echo Please download GLFW from: https://www.glfw.org/download.html
    echo Extract to: external/glfw/
    echo.
) else (
    echo GLFW directory exists. Skipping.
)

echo [2/4] Downloading GLAD...
if not exist "glad" (
    echo Please generate GLAD from: https://glad.dav1d.de/
    echo Settings: OpenGL 4.3, Core Profile, C/C++
    echo Extract to: external/glad/
    echo.
) else (
    echo GLAD directory exists. Skipping.
)

echo [3/4] Downloading GLM...
if not exist "glm" (
    echo Downloading GLM from GitHub...
    git clone https://github.com/g-truc/glm.git
    if errorlevel 1 (
        echo Git not found. Please download manually from:
        echo https://github.com/g-truc/glm/releases
        echo Extract to: external/glm/
    )
) else (
    echo GLM directory exists. Skipping.
)

echo [4/4] Downloading ImGui...
if not exist "imgui" (
    echo Downloading ImGui from GitHub...
    git clone https://github.com/ocornut/imgui.git
    if errorlevel 1 (
        echo Git not found. Please download manually from:
        echo https://github.com/ocornut/imgui
        echo Extract to: external/imgui/
    )
) else (
    echo ImGui directory exists. Skipping.
)

cd ..

echo.
echo ========================================
echo Setup complete!
echo.
echo Next steps:
echo 1. Ensure all libraries are in external/ folder
echo 2. Run: mkdir build ^&^& cd build
echo 3. Run: cmake .. -G "Visual Studio 17 2022" -A x64
echo 4. Open ProceduralPlanetGenerator.sln and build
echo ========================================
pause
