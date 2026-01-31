cmake_minimum_required(VERSION 3.15)
project(ProceduralPlanetGenerator VERSION 1.0.0 LANGUAGES CXX)

# C++17 표준 사용
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# 빌드 타입 기본값 설정
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

# 최적화 플래그
if(MSVC)
    add_compile_options(/W4 /O2)
else()
    add_compile_options(-Wall -Wextra -O3)
endif()

# ============================================================================
# 외부 라이브러리 경로 설정
# ============================================================================
# 사용자가 직접 설정해야 할 경로들
# 아래 경로들을 본인의 환경에 맞게 수정하세요

set(GLFW_DIR "${CMAKE_SOURCE_DIR}/external/glfw" CACHE PATH "Path to GLFW")
set(GLM_DIR "${CMAKE_SOURCE_DIR}/external/glm" CACHE PATH "Path to GLM")
set(GLAD_DIR "${CMAKE_SOURCE_DIR}/external/glad" CACHE PATH "Path to GLAD")
set(IMGUI_DIR "${CMAKE_SOURCE_DIR}/external/imgui" CACHE PATH "Path to ImGui")

# ============================================================================
# GLFW 찾기
# ============================================================================
find_package(glfw3 QUIET)
if(NOT glfw3_FOUND)
    message(STATUS "GLFW not found via find_package, using GLFW_DIR: ${GLFW_DIR}")
    include_directories(${GLFW_DIR}/include)
    if(WIN32)
        link_directories(${GLFW_DIR}/lib-vc2022)  # Visual Studio 버전에 맞게 조정
    else()
        link_directories(${GLFW_DIR}/lib)
    endif()
endif()

# ============================================================================
# GLM 찾기
# ============================================================================
find_package(glm QUIET)
if(NOT glm_FOUND)
    message(STATUS "GLM not found via find_package, using GLM_DIR: ${GLM_DIR}")
    include_directories(${GLM_DIR})
endif()

# ============================================================================
# GLAD 설정 (수동으로 추가)
# ============================================================================
set(GLAD_SOURCES
    ${GLAD_DIR}/src/glad.c
)
set(GLAD_INCLUDE ${GLAD_DIR}/include)
include_directories(${GLAD_INCLUDE})

# ============================================================================
# ImGui 설정 (수동으로 추가)
# ============================================================================
set(IMGUI_SOURCES
    ${IMGUI_DIR}/imgui.cpp
    ${IMGUI_DIR}/imgui_demo.cpp
    ${IMGUI_DIR}/imgui_draw.cpp
    ${IMGUI_DIR}/imgui_tables.cpp
    ${IMGUI_DIR}/imgui_widgets.cpp
    ${IMGUI_DIR}/backends/imgui_impl_glfw.cpp
    ${IMGUI_DIR}/backends/imgui_impl_opengl3.cpp
)
set(IMGUI_INCLUDE 
    ${IMGUI_DIR}
    ${IMGUI_DIR}/backends
)
include_directories(${IMGUI_INCLUDE})

# ============================================================================
# 소스 파일 수집
# ============================================================================
set(PROJECT_SOURCES
    src/main.cpp
    src/shader.cpp
    src/renderer.cpp
)

set(PROJECT_HEADERS
    src/shader.h
    src/renderer.h
    src/utils.h
)

# ============================================================================
# 실행 파일 생성
# ============================================================================
add_executable(${PROJECT_NAME} 
    ${PROJECT_SOURCES}
    ${PROJECT_HEADERS}
    ${GLAD_SOURCES}
    ${IMGUI_SOURCES}
)

# ============================================================================
# 인클루드 디렉토리
# ============================================================================
target_include_directories(${PROJECT_NAME} PRIVATE
    ${CMAKE_SOURCE_DIR}/src
    ${GLAD_INCLUDE}
    ${IMGUI_INCLUDE}
)

# ============================================================================
# 라이브러리 링크
# ============================================================================
if(WIN32)
    target_link_libraries(${PROJECT_NAME} 
        glfw3
        opengl32
    )
elseif(APPLE)
    find_package(OpenGL REQUIRED)
    target_link_libraries(${PROJECT_NAME}
        glfw
        ${OPENGL_LIBRARIES}
        "-framework Cocoa"
        "-framework IOKit"
        "-framework CoreVideo"
    )
else() # Linux
    find_package(OpenGL REQUIRED)
    target_link_libraries(${PROJECT_NAME}
        glfw
        ${OPENGL_LIBRARIES}
        ${CMAKE_DL_LIBS}
        pthread
    )
endif()

# ============================================================================
# 쉐이더 파일 복사 (빌드 디렉토리로)
# ============================================================================
file(COPY ${CMAKE_SOURCE_DIR}/shaders 
     DESTINATION ${CMAKE_BINARY_DIR})

# ============================================================================
# 설치 설정
# ============================================================================
install(TARGETS ${PROJECT_NAME} DESTINATION bin)
install(DIRECTORY shaders DESTINATION bin)

# ============================================================================
# 빌드 정보 출력
# ============================================================================
message(STATUS "==============================================")
message(STATUS "Project: ${PROJECT_NAME} v${PROJECT_VERSION}")
message(STATUS "Build Type: ${CMAKE_BUILD_TYPE}")
message(STATUS "C++ Standard: C++${CMAKE_CXX_STANDARD}")
message(STATUS "Compiler: ${CMAKE_CXX_COMPILER_ID} ${CMAKE_CXX_COMPILER_VERSION}")
message(STATUS "==============================================")
message(STATUS "GLFW Directory: ${GLFW_DIR}")
message(STATUS "GLM Directory: ${GLM_DIR}")
message(STATUS "GLAD Directory: ${GLAD_DIR}")
message(STATUS "ImGui Directory: ${IMGUI_DIR}")
message(STATUS "==============================================")
