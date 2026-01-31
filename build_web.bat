@echo off
REM ============================================================================
REM Web Build Script for Windows (Emscripten)
REM ============================================================================

echo ========================================
echo Procedural Planet Generator
echo Web Build Script (Emscripten)
echo ========================================
echo.

REM Check if Emscripten is installed
where emcc >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Emscripten not found!
    echo.
    echo Please install Emscripten:
    echo 1. Download from: https://emscripten.org/docs/getting_started/downloads.html
    echo 2. Run: emsdk install latest
    echo 3. Run: emsdk activate latest
    echo 4. Run: emsdk_env.bat
    echo.
    pause
    exit /b 1
)

echo [✓] Emscripten found: 
emcc --version
echo.

REM Create build directory
if not exist "build_web" mkdir build_web
cd build_web

echo [Step 1] Configuring with CMake...
emcmake cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=../CMakeLists_web.txt
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] CMake configuration failed!
    pause
    exit /b 1
)

echo.
echo [Step 2] Building WebAssembly...
emmake make -j4
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Build failed!
    pause
    exit /b 1
)

echo.
echo ========================================
echo Build Complete!
echo ========================================
echo.
echo Output files:
echo   - ProceduralPlanetGenerator.html
echo   - ProceduralPlanetGenerator.js
echo   - ProceduralPlanetGenerator.wasm
echo   - ProceduralPlanetGenerator.data
echo.
echo To run locally:
echo   python -m http.server 8080
echo   (or use any web server)
echo.
echo Then open: http://localhost:8080/ProceduralPlanetGenerator.html
echo ========================================

cd ..
pause
