#include "renderer.h"
#include "utils.h"

Renderer::Renderer() : quadVAO(0), quadVBO(0), initialized(false), framebuffersInitialized(false),
                       sceneFBO(0), brightFBO(0), godRaysFBO(0), fbWidth(0), fbHeight(0) {
    setupQuad();
    pingpongFBO[0] = 0;
    pingpongFBO[1] = 0;
}

Renderer::~Renderer() {
    cleanup();
}

void Renderer::setupQuad() {
    // Fullscreen quad vertices (NDC 좌표: -1 ~ 1)
    // 두 개의 삼각형으로 사각형 구성
    float quadVertices[] = {
        // positions   // texCoords
        -1.0f,  1.0f,  0.0f, 1.0f,
        -1.0f, -1.0f,  0.0f, 0.0f,
         1.0f, -1.0f,  1.0f, 0.0f,

        -1.0f,  1.0f,  0.0f, 1.0f,
         1.0f, -1.0f,  1.0f, 0.0f,
         1.0f,  1.0f,  1.0f, 1.0f
    };

    // VAO 생성 및 바인드
    glGenVertexArrays(1, &quadVAO);
    glGenBuffers(1, &quadVBO);
    
    glBindVertexArray(quadVAO);
    glBindBuffer(GL_ARRAY_BUFFER, quadVBO);
    glBufferData(GL_ARRAY_BUFFER, sizeof(quadVertices), &quadVertices, GL_STATIC_DRAW);
    
    // position attribute
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 4 * sizeof(float), (void*)0);
    
    // texcoord attribute
    glEnableVertexAttribArray(1);
    glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, 4 * sizeof(float), (void*)(2 * sizeof(float)));
    
    glBindVertexArray(0);
    glCheckError();
    
    initialized = true;
    std::cout << "[Renderer] Fullscreen quad initialized" << std::endl;
}

void Renderer::renderQuad() {
    if (!initialized) {
        std::cerr << "[Renderer Error] Quad not initialized!" << std::endl;
        return;
    }
    
    glBindVertexArray(quadVAO);
    glDrawArrays(GL_TRIANGLES, 0, 6);
    glBindVertexArray(0);
}

void Renderer::setupFramebuffers(int width, int height) {
    fbWidth = width;
    fbHeight = height;
    
    // ========== Scene FBO ==========
    glGenFramebuffers(1, &sceneFBO);
    glBindFramebuffer(GL_FRAMEBUFFER, sceneFBO);
    
    glGenTextures(1, &sceneColorBuffer);
    glBindTexture(GL_TEXTURE_2D, sceneColorBuffer);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA16F, width, height, 0, GL_RGBA, GL_FLOAT, NULL);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, sceneColorBuffer, 0);
    
    glGenRenderbuffers(1, &sceneDepthBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, sceneDepthBuffer);
    glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH_COMPONENT, width, height);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, sceneDepthBuffer);
    
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
        std::cerr << "[Renderer Error] Scene framebuffer not complete!" << std::endl;
    
    // ========== Bright extraction FBO ==========
    glGenFramebuffers(1, &brightFBO);
    glBindFramebuffer(GL_FRAMEBUFFER, brightFBO);
    
    glGenTextures(1, &brightColorBuffer);
    glBindTexture(GL_TEXTURE_2D, brightColorBuffer);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA16F, width, height, 0, GL_RGBA, GL_FLOAT, NULL);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, brightColorBuffer, 0);
    
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
        std::cerr << "[Renderer Error] Bright framebuffer not complete!" << std::endl;
    
    // ========== Ping-pong FBOs for blur ==========
    glGenFramebuffers(2, pingpongFBO);
    glGenTextures(2, pingpongColorBuffers);
    
    for (unsigned int i = 0; i < 2; i++) {
        glBindFramebuffer(GL_FRAMEBUFFER, pingpongFBO[i]);
        glBindTexture(GL_TEXTURE_2D, pingpongColorBuffers[i]);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA16F, width, height, 0, GL_RGBA, GL_FLOAT, NULL);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, pingpongColorBuffers[i], 0);
        
        if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
            std::cerr << "[Renderer Error] Ping-pong framebuffer " << i << " not complete!" << std::endl;
    }
    
    // ========== God rays FBO ==========
    glGenFramebuffers(1, &godRaysFBO);
    glBindFramebuffer(GL_FRAMEBUFFER, godRaysFBO);
    
    glGenTextures(1, &godRaysColorBuffer);
    glBindTexture(GL_TEXTURE_2D, godRaysColorBuffer);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA16F, width, height, 0, GL_RGBA, GL_FLOAT, NULL);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, godRaysColorBuffer, 0);
    
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
        std::cerr << "[Renderer Error] God rays framebuffer not complete!" << std::endl;
    
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    framebuffersInitialized = true;
    
    std::cout << "[Renderer] Framebuffers initialized (" << width << "x" << height << ")" << std::endl;
}

void Renderer::resizeFramebuffers(int width, int height) {
    if (framebuffersInitialized) {
        // Cleanup old framebuffers
        glDeleteFramebuffers(1, &sceneFBO);
        glDeleteFramebuffers(1, &brightFBO);
        glDeleteFramebuffers(2, pingpongFBO);
        glDeleteFramebuffers(1, &godRaysFBO);
        
        glDeleteTextures(1, &sceneColorBuffer);
        glDeleteTextures(1, &brightColorBuffer);
        glDeleteTextures(2, pingpongColorBuffers);
        glDeleteTextures(1, &godRaysColorBuffer);
        
        glDeleteRenderbuffers(1, &sceneDepthBuffer);
    }
    
    setupFramebuffers(width, height);
}

void Renderer::bindSceneFBO() {
    if (framebuffersInitialized) {
        glBindFramebuffer(GL_FRAMEBUFFER, sceneFBO);
    }
}

void Renderer::unbindFBO() {
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
}

void Renderer::cleanup() {
    if (initialized) {
        glDeleteVertexArrays(1, &quadVAO);
        glDeleteBuffers(1, &quadVBO);
        initialized = false;
    }
    
    if (framebuffersInitialized) {
        glDeleteFramebuffers(1, &sceneFBO);
        glDeleteFramebuffers(1, &brightFBO);
        glDeleteFramebuffers(2, pingpongFBO);
        glDeleteFramebuffers(1, &godRaysFBO);
        
        glDeleteTextures(1, &sceneColorBuffer);
        glDeleteTextures(1, &brightColorBuffer);
        glDeleteTextures(2, pingpongColorBuffers);
        glDeleteTextures(1, &godRaysColorBuffer);
        
        glDeleteRenderbuffers(1, &sceneDepthBuffer);
        
        framebuffersInitialized = false;
    }
    
    std::cout << "[Renderer] Cleaned up resources" << std::endl;
}
