#!/bin/bash

# ============================================================================
# Web Build Script for Linux/macOS (Emscripten)
# ============================================================================

set -e

echo "========================================"
echo "Procedural Planet Generator"
echo "Web Build Script (Emscripten)"
echo "========================================"
echo ""

# Check if Emscripten is installed
if ! command -v emcc &> /dev/null; then
    echo "[ERROR] Emscripten not found!"
    echo ""
    echo "Please install Emscripten:"
    echo "1. git clone https://github.com/emscripten-core/emsdk.git"
    echo "2. cd emsdk"
    echo "3. ./emsdk install latest"
    echo "4. ./emsdk activate latest"
    echo "5. source ./emsdk_env.sh"
    echo ""
    exit 1
fi

echo "[✓] Emscripten found:"
emcc --version
echo ""

# Create build directory
mkdir -p build_web
cd build_web

echo "[Step 1] Configuring with CMake..."
emcmake cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=../CMakeLists_web.txt

echo ""
echo "[Step 2] Building WebAssembly..."
emmake make -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)

echo ""
echo "========================================"
echo "Build Complete!"
echo "========================================"
echo ""
echo "Output files:"
echo "  - ProceduralPlanetGenerator.html"
echo "  - ProceduralPlanetGenerator.js"
echo "  - ProceduralPlanetGenerator.wasm"
echo "  - ProceduralPlanetGenerator.data"
echo ""
echo "To run locally:"
echo "  python3 -m http.server 8080"
echo "  (or use any web server)"
echo ""
echo "Then open: http://localhost:8080/ProceduralPlanetGenerator.html"
echo "========================================"

cd ..
