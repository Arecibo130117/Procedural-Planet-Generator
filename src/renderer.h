#pragma once

#include <glad/glad.h>
#include <glm/glm.hpp>

class Renderer {
public:
    Renderer();
    ~Renderer();

    // Fullscreen quad 렌더링
    void renderQuad();
    
    // VAO, VBO 초기화
    void setupQuad();
    
    // Post-processing support (v2.0.0)
    void setupFramebuffers(int width, int height);
    void resizeFramebuffers(int width, int height);
    
    // Bind framebuffer for rendering
    void bindSceneFBO();
    void unbindFBO();
    
    // Getters for textures
    unsigned int getSceneTexture() const { return sceneColorBuffer; }
    unsigned int getBrightTexture() const { return brightColorBuffer; }
    unsigned int getPingPongTexture(int index) const { return pingpongColorBuffers[index]; }
    unsigned int getGodRaysTexture() const { return godRaysColorBuffer; }
    
    // 리소스 정리
    void cleanup();

private:
    // Quad rendering
    unsigned int quadVAO;
    unsigned int quadVBO;
    bool initialized;
    
    // Post-processing FBOs and textures
    unsigned int sceneFBO, sceneColorBuffer, sceneDepthBuffer;
    unsigned int brightFBO, brightColorBuffer;
    unsigned int pingpongFBO[2], pingpongColorBuffers[2];
    unsigned int godRaysFBO, godRaysColorBuffer;
    
    bool framebuffersInitialized;
    int fbWidth, fbHeight;
};
