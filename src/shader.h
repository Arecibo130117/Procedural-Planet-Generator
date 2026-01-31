#pragma once

#include <glad/glad.h>
#include <glm/glm.hpp>
#include <string>
#include <fstream>
#include <sstream>
#include <iostream>

class Shader {
public:
    unsigned int ID;

    // 생성자: 쉐이더 파일 읽고 빌드
    Shader(const char* vertexPath, const char* fragmentPath);
    
    // 쉐이더 프로그램 활성화
    void use() const;
    
    // Uniform 설정 헬퍼 함수들
    void setBool(const std::string& name, bool value) const;
    void setInt(const std::string& name, int value) const;
    void setFloat(const std::string& name, float value) const;
    void setVec2(const std::string& name, const glm::vec2& value) const;
    void setVec3(const std::string& name, const glm::vec3& value) const;
    void setVec4(const std::string& name, const glm::vec4& value) const;
    void setMat3(const std::string& name, const glm::mat3& mat) const;
    void setMat4(const std::string& name, const glm::mat4& mat) const;

private:
    // 쉐이더 파일 읽기
    std::string readFile(const char* path);
    
    // #include 전처리
    std::string processIncludes(const std::string& source, const char* filepath);
    
    // 쉐이더 컴파일 및 에러 체크
    unsigned int compileShader(const char* source, GLenum type);
    
    // 프로그램 링크 및 에러 체크
    void linkProgram(unsigned int vertex, unsigned int fragment);
    
    // 컴파일/링크 에러 로깅
    void checkCompileErrors(unsigned int shader, const std::string& type);
};
