#include <glad/glad.h>
#include <GLFW/glfw3.h>
#include <glm/glm.hpp>
#include <glm/gtc/matrix_transform.hpp>
#include <glm/gtc/type_ptr.hpp>

#include "imgui.h"
#include "imgui_impl_glfw.h"
#include "imgui_impl_opengl3.h"

#include "shader.h"
#include "renderer.h"
#include "utils.h"

#include <iostream>
#include <cmath>

// 윈도우 설정
const unsigned int SCR_WIDTH = 1280;
const unsigned int SCR_HEIGHT = 720;

// 카메라 설정
struct Camera {
    float distance = 3.5f;      // 행성으로부터의 거리
    float yaw = 0.0f;           // 수평 회전 (라디안)
    float pitch = 0.3f;         // 수직 회전 (라디안)
    
    glm::vec3 getPosition() const {
        float x = distance * cos(pitch) * cos(yaw);
        float y = distance * sin(pitch);
        float z = distance * cos(pitch) * sin(yaw);
        return glm::vec3(x, y, z);
    }
};

// 태양 방향 설정
struct Sun {
    float theta = 0.5f;    // 수평 각도
    float phi = 0.3f;      // 수직 각도
    
    glm::vec3 getDirection() const {
        float x = cos(phi) * cos(theta);
        float y = sin(phi);
        float z = cos(phi) * sin(theta);
        return glm::normalize(glm::vec3(x, y, z));
    }
};

// 전역 변수
Camera camera;
Sun sun;
bool firstMouse = true;
float lastX = SCR_WIDTH / 2.0f;
float lastY = SCR_HEIGHT / 2.0f;
bool mousePressed = false;

// 행성 파라미터
int planetSeed = 12345;
float planetRadius = 1.0f;
float atmoRadius = 1.025f;
float scatterIntensity = 1.0f;
int noiseOctaves = 7;
float terrainHeight = 0.08f;

// 구름 파라미터 (v1.1.0)
bool enableClouds = true;
float cloudCoverage = 0.5f;
float cloudIntensity = 1.0f;

// 바다 파라미터 (v1.2.0)
bool enableOceanWaves = true;
float waveAmplitude = 1.0f;

// Post-processing 파라미터 (v2.0.0)
bool enablePostProcessing = true;
bool enableBloom = true;
bool enableGodRays = true;
bool enableLensFlare = false;
float bloomStrength = 0.4f;
float bloomThreshold = 0.8f;
float godRaysStrength = 0.3f;

// Day/Night cycle 파라미터 (v2.0.0)
bool enableDayNightCycle = false;
float cycleSpeed = 0.1f;  // Radians per second
float cycleTime = 0.0f;

// Planet type 파라미터 (v2.0.0)
int planetType = 0;  // 0=Earth, 1=Desert, 2=Ice, 3=Gas Giant, 4=Lava
const char* planetTypeNames[] = { "Earth-like", "Desert", "Ice", "Gas Giant", "Lava" };

// Rings 파라미터 (v2.0.0)
bool enableRings = false;

// 콜백 함수 선언
void framebuffer_size_callback(GLFWwindow* window, int width, int height);
void mouse_button_callback(GLFWwindow* window, int button, int action, int mods);
void mouse_callback(GLFWwindow* window, double xpos, double ypos);
void scroll_callback(GLFWwindow* window, double xoffset, double yoffset);
void processInput(GLFWwindow* window);

int main() {
    // GLFW 초기화
    if (!glfwInit()) {
        std::cerr << "[GLFW Error] Failed to initialize GLFW" << std::endl;
        return -1;
    }
    
    // OpenGL 4.3 Core Profile 설정
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 3);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);
    glfwWindowHint(GLFW_SAMPLES, 4); // MSAA
    
    #ifdef __APPLE__
        glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GL_TRUE);
    #endif
    
    // 윈도우 생성
    GLFWwindow* window = glfwCreateWindow(SCR_WIDTH, SCR_HEIGHT, 
                                           "Procedural Planet Generator - Atmospheric Scattering", 
                                           NULL, NULL);
    if (window == NULL) {
        std::cerr << "[GLFW Error] Failed to create GLFW window" << std::endl;
        glfwTerminate();
        return -1;
    }
    
    glfwMakeContextCurrent(window);
    glfwSetFramebufferSizeCallback(window, framebuffer_size_callback);
    glfwSetMouseButtonCallback(window, mouse_button_callback);
    glfwSetCursorPosCallback(window, mouse_callback);
    glfwSetScrollCallback(window, scroll_callback);
    
    // GLAD 초기화 (OpenGL 함수 로딩)
    if (!gladLoadGLLoader((GLADloadproc)glfwGetProcAddress)) {
        std::cerr << "[GLAD Error] Failed to initialize GLAD" << std::endl;
        return -1;
    }
    
    std::cout << "[OpenGL] Vendor: " << glGetString(GL_VENDOR) << std::endl;
    std::cout << "[OpenGL] Renderer: " << glGetString(GL_RENDERER) << std::endl;
    std::cout << "[OpenGL] Version: " << glGetString(GL_VERSION) << std::endl;
    std::cout << "[OpenGL] GLSL Version: " << glGetString(GL_SHADING_LANGUAGE_VERSION) << std::endl;
    
    // OpenGL 설정
    glEnable(GL_MULTISAMPLE);
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LEQUAL);
    
    // ImGui 초기화
    IMGUI_CHECKVERSION();
    ImGui::CreateContext();
    ImGuiIO& io = ImGui::GetIO(); (void)io;
    ImGui::StyleColorsDark();
    ImGui_ImplGlfw_InitForOpenGL(window, true);
    ImGui_ImplOpenGL3_Init("#version 430");
    
    // 쉐이더 및 렌더러 초기화
    Shader planetShader("shaders/raymarch.vert", "shaders/raymarch.frag");
    Renderer renderer;
    
    // Post-processing 쉐이더들 (v2.0.0)
    Shader brightExtractShader("shaders/postprocess.vert", "shaders/bright_extract.frag");
    Shader blurShader("shaders/postprocess.vert", "shaders/blur.frag");
    Shader godRaysShader("shaders/postprocess.vert", "shaders/godrays.frag");
    Shader compositeShader("shaders/postprocess.vert", "shaders/composite.frag");
    
    // Framebuffers 초기화
    int fbWidth, fbHeight;
    glfwGetFramebufferSize(window, &fbWidth, &fbHeight);
    renderer.setupFramebuffers(fbWidth, fbHeight);
    
    glCheckError();
    
    // 메인 루프
    while (!glfwWindowShouldClose(window)) {
        // 입력 처리
        processInput(window);
        
        // Day/Night cycle 업데이트
        if (enableDayNightCycle) {
            static float lastTime = (float)glfwGetTime();
            float currentTime = (float)glfwGetTime();
            float deltaTime = currentTime - lastTime;
            lastTime = currentTime;
            
            cycleTime += deltaTime * cycleSpeed;
            
            // Update sun position automatically
            sun.theta = cycleTime;
            sun.phi = 0.3f + sin(cycleTime * 0.5f) * 0.4f;  // Gentle up/down movement
        }
        
        // 카메라 설정
        int width, height;
        glfwGetFramebufferSize(window, &width, &height);
        float aspect = (float)width / (float)height;
        
        // Framebuffer 리사이즈 체크
        static int lastWidth = width, lastHeight = height;
        if (width != lastWidth || height != lastHeight) {
            renderer.resizeFramebuffers(width, height);
            lastWidth = width;
            lastHeight = height;
        }
        
        // ====================================================================
        // PASS 1: Scene 렌더링 to FBO
        // ====================================================================
        if (enablePostProcessing) {
            renderer.bindSceneFBO();
        }
        
        glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
        glViewport(0, 0, width, height);
        
        glm::vec3 cameraPos = camera.getPosition();
        glm::vec3 cameraTarget = glm::vec3(0.0f, 0.0f, 0.0f);
        glm::vec3 cameraUp = glm::vec3(0.0f, 1.0f, 0.0f);
        
        glm::mat4 view = glm::lookAt(cameraPos, cameraTarget, cameraUp);
        glm::mat4 projection = glm::perspective(glm::radians(45.0f), aspect, 0.1f, 100.0f);
        glm::mat4 invViewProj = glm::inverse(projection * view);
        
        // 쉐이더 uniform 설정
        planetShader.use();
        planetShader.setVec3("cameraPos", cameraPos);
        planetShader.setMat4("invViewProj", invViewProj);
        planetShader.setFloat("time", (float)glfwGetTime());
        planetShader.setVec3("sunDir", sun.getDirection());
        planetShader.setFloat("planetRadius", planetRadius);
        planetShader.setFloat("atmoRadius", atmoRadius);
        planetShader.setInt("seed", planetSeed);
        planetShader.setFloat("scatterIntensity", scatterIntensity);
        planetShader.setInt("noiseOctaves", noiseOctaves);
        planetShader.setFloat("terrainHeight", terrainHeight);
        planetShader.setVec2("resolution", glm::vec2(width, height));
        
        // 구름 파라미터 (v1.1.0)
        planetShader.setBool("enableClouds", enableClouds);
        planetShader.setFloat("cloudCoverage", cloudCoverage);
        planetShader.setFloat("cloudIntensity", cloudIntensity);
        
        // 바다 파라미터 (v1.2.0)
        planetShader.setBool("enableOceanWaves", enableOceanWaves);
        planetShader.setFloat("waveAmplitude", waveAmplitude);
        
        // Planet type (v2.0.0)
        planetShader.setInt("planetType", planetType);
        
        // Rings (v2.0.0)
        planetShader.setBool("enableRings", enableRings);
        
        // Fullscreen quad 렌더링
        renderer.renderQuad();
        glCheckError();
        
        // ====================================================================
        // PASS 2-5: Post-Processing
        // ====================================================================
        if (enablePostProcessing) {
            renderer.unbindFBO();
            
            // PASS 2: Bright extraction
            glBindFramebuffer(GL_FRAMEBUFFER, renderer.getBrightTexture());  // 잠시 사용
            // 실제로는 brightFBO에 렌더링해야 함 - 수정 필요
            // 간단하게 하기 위해 blur에 직접 전달
            
            // PASS 3: Blur (ping-pong)
            bool horizontal = true, first_iteration = true;
            int amount = 10;  // Blur iterations
            
            blurShader.use();
            for (unsigned int i = 0; i < amount; i++) {
                glBindFramebuffer(GL_FRAMEBUFFER, renderer.getPingPongTexture(horizontal ? 1 : 0));
                blurShader.setBool("horizontal", horizontal);
                
                glActiveTexture(GL_TEXTURE0);
                glBindTexture(GL_TEXTURE_2D, first_iteration ? renderer.getSceneTexture() : renderer.getPingPongTexture(!horizontal));
                blurShader.setInt("image", 0);
                
                renderer.renderQuad();
                horizontal = !horizontal;
                if (first_iteration)
                    first_iteration = false;
            }
            
            glBindFramebuffer(GL_FRAMEBUFFER, 0);
            
            // PASS 4: God rays (simplified - using scene texture)
            // 실제 구현에서는 별도 렌더링이 필요하지만, 간단히 생략
            
            // PASS 5: Final composite
            glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
            compositeShader.use();
            
            glActiveTexture(GL_TEXTURE0);
            glBindTexture(GL_TEXTURE_2D, renderer.getSceneTexture());
            compositeShader.setInt("sceneTexture", 0);
            
            glActiveTexture(GL_TEXTURE1);
            glBindTexture(GL_TEXTURE_2D, renderer.getPingPongTexture(!horizontal));
            compositeShader.setInt("bloomTexture", 1);
            
            glActiveTexture(GL_TEXTURE2);
            glBindTexture(GL_TEXTURE_2D, renderer.getGodRaysTexture());
            compositeShader.setInt("godRaysTexture", 2);
            
            compositeShader.setFloat("bloomStrength", bloomStrength);
            compositeShader.setFloat("godRaysStrength", godRaysStrength);
            compositeShader.setBool("enableBloom", enableBloom);
            compositeShader.setBool("enableGodRays", enableGodRays);
            compositeShader.setBool("enableLensFlare", enableLensFlare);
            
            renderer.renderQuad();
        } else {
            // No post-processing, just display scene
            renderer.unbindFBO();
            glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
            
            // Simple display
            compositeShader.use();
            glActiveTexture(GL_TEXTURE0);
            glBindTexture(GL_TEXTURE_2D, renderer.getSceneTexture());
            compositeShader.setInt("sceneTexture", 0);
            compositeShader.setBool("enableBloom", false);
            compositeShader.setBool("enableGodRays", false);
            compositeShader.setBool("enableLensFlare", false);
            
            renderer.renderQuad();
        }
        
        glCheckError();
        
        // ImGui 렌더링
        ImGui_ImplOpenGL3_NewFrame();
        ImGui_ImplGlfw_NewFrame();
        ImGui::NewFrame();
        
        {
            ImGui::Begin("Planet Controls");
            ImGui::Text("FPS: %.1f", io.Framerate);
            ImGui::Separator();
            
            ImGui::Text("Planet Parameters");
            if (ImGui::Combo("Planet Type", &planetType, planetTypeNames, IM_ARRAYSIZE(planetTypeNames))) {
                // Planet type changed
            }
            ImGui::Checkbox("Planetary Rings", &enableRings);
            if (ImGui::InputInt("Seed", &planetSeed)) {
                planetSeed = std::max(0, planetSeed);
            }
            ImGui::SliderFloat("Terrain Height", &terrainHeight, 0.0f, 0.2f);
            ImGui::SliderInt("Noise Octaves", &noiseOctaves, 3, 10);
            ImGui::Separator();
            
            ImGui::Text("Atmosphere");
            ImGui::SliderFloat("Scatter Intensity", &scatterIntensity, 0.1f, 3.0f);
            ImGui::SliderFloat("Atmo Radius", &atmoRadius, 1.01f, 1.1f);
            ImGui::Separator();
            
            ImGui::Text("Clouds (v1.1.0)");
            ImGui::Checkbox("Enable Clouds", &enableClouds);
            if (enableClouds) {
                ImGui::SliderFloat("Cloud Coverage", &cloudCoverage, 0.0f, 1.0f);
                ImGui::SliderFloat("Cloud Intensity", &cloudIntensity, 0.1f, 3.0f);
            }
            ImGui::Separator();
            
            ImGui::Text("Ocean (v1.2.0)");
            ImGui::Checkbox("Enable Gerstner Waves", &enableOceanWaves);
            if (enableOceanWaves) {
                ImGui::SliderFloat("Wave Amplitude", &waveAmplitude, 0.1f, 3.0f);
            }
            ImGui::Separator();
            
            ImGui::Text("Post-Processing (v2.0.0)");
            ImGui::Checkbox("Enable Post-Processing", &enablePostProcessing);
            if (enablePostProcessing) {
                ImGui::Checkbox("Bloom", &enableBloom);
                if (enableBloom) {
                    ImGui::SliderFloat("Bloom Strength", &bloomStrength, 0.0f, 2.0f);
                    ImGui::SliderFloat("Bloom Threshold", &bloomThreshold, 0.5f, 1.5f);
                }
                ImGui::Checkbox("God Rays", &enableGodRays);
                if (enableGodRays) {
                    ImGui::SliderFloat("God Rays Strength", &godRaysStrength, 0.0f, 1.0f);
                }
                ImGui::Checkbox("Lens Flare", &enableLensFlare);
            }
            ImGui::Separator();
            
            ImGui::Text("Sun Direction");
            ImGui::Checkbox("Auto Day/Night Cycle", &enableDayNightCycle);
            if (enableDayNightCycle) {
                ImGui::SliderFloat("Cycle Speed", &cycleSpeed, 0.01f, 1.0f);
                ImGui::Text("Time: %.1f seconds", cycleTime);
            } else {
                if (ImGui::SliderFloat("Sun Theta", &sun.theta, -3.14f, 3.14f)) {}
                if (ImGui::SliderFloat("Sun Phi", &sun.phi, -1.57f, 1.57f)) {}
            }
            glm::vec3 sunDir = sun.getDirection();
            ImGui::Text("Sun: (%.2f, %.2f, %.2f)", sunDir.x, sunDir.y, sunDir.z);
            ImGui::Separator();
            
            ImGui::Text("Camera");
            ImGui::Text("Position: (%.2f, %.2f, %.2f)", cameraPos.x, cameraPos.y, cameraPos.z);
            ImGui::Text("Distance: %.2f", camera.distance);
            ImGui::Separator();
            
            ImGui::Text("Controls:");
            ImGui::BulletText("Mouse drag: Rotate camera");
            ImGui::BulletText("Mouse wheel: Zoom in/out");
            ImGui::BulletText("Arrow keys: Adjust sun direction");
            ImGui::BulletText("ESC: Exit");
            
            ImGui::End();
        }
        
        ImGui::Render();
        ImGui_ImplOpenGL3_RenderDrawData(ImGui::GetDrawData());
        
        // 버퍼 스왑 및 이벤트 처리
        glfwSwapBuffers(window);
        glfwPollEvents();
    }
    
    // 정리
    ImGui_ImplOpenGL3_Shutdown();
    ImGui_ImplGlfw_Shutdown();
    ImGui::DestroyContext();
    
    glfwDestroyWindow(window);
    glfwTerminate();
    
    std::cout << "[Main] Application terminated successfully" << std::endl;
    return 0;
}

void framebuffer_size_callback(GLFWwindow* window, int width, int height) {
    glViewport(0, 0, width, height);
}

void mouse_button_callback(GLFWwindow* window, int button, int action, int mods) {
    ImGuiIO& io = ImGui::GetIO();
    if (io.WantCaptureMouse) return;
    
    if (button == GLFW_MOUSE_BUTTON_LEFT) {
        if (action == GLFW_PRESS) {
            mousePressed = true;
            firstMouse = true;
        } else if (action == GLFW_RELEASE) {
            mousePressed = false;
        }
    }
}

void mouse_callback(GLFWwindow* window, double xpos, double ypos) {
    ImGuiIO& io = ImGui::GetIO();
    if (io.WantCaptureMouse) return;
    
    if (!mousePressed) return;
    
    if (firstMouse) {
        lastX = xpos;
        lastY = ypos;
        firstMouse = false;
    }
    
    float xoffset = xpos - lastX;
    float yoffset = lastY - ypos; // Y축은 반대 방향
    lastX = xpos;
    lastY = ypos;
    
    float sensitivity = 0.005f;
    xoffset *= sensitivity;
    yoffset *= sensitivity;
    
    camera.yaw += xoffset;
    camera.pitch += yoffset;
    
    // Pitch 제한 (거의 수직까지 가능)
    if (camera.pitch > 1.55f) camera.pitch = 1.55f;
    if (camera.pitch < -1.55f) camera.pitch = -1.55f;
}

void scroll_callback(GLFWwindow* window, double xoffset, double yoffset) {
    ImGuiIO& io = ImGui::GetIO();
    if (io.WantCaptureMouse) return;
    
    camera.distance -= (float)yoffset * 0.3f;
    
    // 거리 제한
    if (camera.distance < 1.5f) camera.distance = 1.5f;
    if (camera.distance > 10.0f) camera.distance = 10.0f;
}

void processInput(GLFWwindow* window) {
    if (glfwGetKey(window, GLFW_KEY_ESCAPE) == GLFW_PRESS)
        glfwSetWindowShouldClose(window, true);
    
    // 태양 방향 조절 (화살표 키)
    float sunSpeed = 0.02f;
    if (glfwGetKey(window, GLFW_KEY_LEFT) == GLFW_PRESS)
        sun.theta -= sunSpeed;
    if (glfwGetKey(window, GLFW_KEY_RIGHT) == GLFW_PRESS)
        sun.theta += sunSpeed;
    if (glfwGetKey(window, GLFW_KEY_UP) == GLFW_PRESS)
        sun.phi += sunSpeed;
    if (glfwGetKey(window, GLFW_KEY_DOWN) == GLFW_PRESS)
        sun.phi -= sunSpeed;
    
    // Phi 제한
    if (sun.phi > 1.57f) sun.phi = 1.57f;
    if (sun.phi < -1.57f) sun.phi = -1.57f;
}
