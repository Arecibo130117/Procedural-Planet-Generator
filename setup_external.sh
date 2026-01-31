#!/bin/bash

# ============================================================================
# 외부 라이브러리 다운로드 및 설치 스크립트 (Linux/macOS)
# ============================================================================

set -e

echo "========================================"
echo "Procedural Planet Generator"
echo "External Libraries Setup"
echo "========================================"
echo ""

# 외부 디렉토리 생성
mkdir -p external
cd external

echo "[1/4] Setting up GLFW..."
if [ ! -d "glfw" ]; then
    echo "Cloning GLFW from GitHub..."
    git clone https://github.com/glfw/glfw.git
    cd glfw
    mkdir -p build
    cd build
    cmake .. -DCMAKE_BUILD_TYPE=Release
    make -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)
    cd ../..
else
    echo "GLFW directory exists. Skipping."
fi

echo ""
echo "[2/4] Setting up GLAD..."
if [ ! -d "glad" ]; then
    echo "Please generate GLAD from: https://glad.dav1d.de/"
    echo "Settings: OpenGL 4.3, Core Profile, C/C++"
    echo "Extract to: external/glad/"
    echo "Press Enter to continue..."
    read
else
    echo "GLAD directory exists. Skipping."
fi

echo ""
echo "[3/4] Setting up GLM..."
if [ ! -d "glm" ]; then
    echo "Cloning GLM from GitHub..."
    git clone https://github.com/g-truc/glm.git
else
    echo "GLM directory exists. Skipping."
fi

echo ""
echo "[4/4] Setting up ImGui..."
if [ ! -d "imgui" ]; then
    echo "Cloning ImGui from GitHub..."
    git clone https://github.com/ocornut/imgui.git
else
    echo "ImGui directory exists. Skipping."
fi

cd ..

echo ""
echo "========================================"
echo "Setup complete!"
echo ""
echo "Next steps:"
echo "1. Generate GLAD if not done (see above)"
echo "2. Run: mkdir build && cd build"
echo "3. Run: cmake .. -DCMAKE_BUILD_TYPE=Release"
echo "4. Run: make -j\$(nproc)"
echo "5. Run: ./ProceduralPlanetGenerator"
echo "========================================"
