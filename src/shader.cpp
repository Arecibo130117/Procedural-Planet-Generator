#include "shader.h"
#include "utils.h"
#include <glm/gtc/type_ptr.hpp>

Shader::Shader(const char* vertexPath, const char* fragmentPath) {
    // 1. 파일에서 쉐이더 소스 읽기
    std::string vertexCode = readFile(vertexPath);
    std::string fragmentCode = readFile(fragmentPath);
    
    const char* vShaderCode = vertexCode.c_str();
    const char* fShaderCode = fragmentCode.c_str();
    
    // 2. 쉐이더 컴파일
    unsigned int vertex = compileShader(vShaderCode, GL_VERTEX_SHADER);
    unsigned int fragment = compileShader(fShaderCode, GL_FRAGMENT_SHADER);
    
    // 3. 쉐이더 프로그램 생성 및 링크
    ID = glCreateProgram();
    glAttachShader(ID, vertex);
    glAttachShader(ID, fragment);
    glLinkProgram(ID);
    checkCompileErrors(ID, "PROGRAM");
    
    // 4. 링크 완료 후 쉐이더 삭제
    glDeleteShader(vertex);
    glDeleteShader(fragment);
    
    std::cout << "[Shader] Successfully compiled and linked: " << vertexPath << ", " << fragmentPath << std::endl;
}

void Shader::use() const {
    glUseProgram(ID);
}

void Shader::setBool(const std::string& name, bool value) const {
    glUniform1i(glGetUniformLocation(ID, name.c_str()), (int)value);
}

void Shader::setInt(const std::string& name, int value) const {
    glUniform1i(glGetUniformLocation(ID, name.c_str()), value);
}

void Shader::setFloat(const std::string& name, float value) const {
    glUniform1f(glGetUniformLocation(ID, name.c_str()), value);
}

void Shader::setVec2(const std::string& name, const glm::vec2& value) const {
    glUniform2fv(glGetUniformLocation(ID, name.c_str()), 1, glm::value_ptr(value));
}

void Shader::setVec3(const std::string& name, const glm::vec3& value) const {
    glUniform3fv(glGetUniformLocation(ID, name.c_str()), 1, glm::value_ptr(value));
}

void Shader::setVec4(const std::string& name, const glm::vec4& value) const {
    glUniform4fv(glGetUniformLocation(ID, name.c_str()), 1, glm::value_ptr(value));
}

void Shader::setMat3(const std::string& name, const glm::mat3& mat) const {
    glUniformMatrix3fv(glGetUniformLocation(ID, name.c_str()), 1, GL_FALSE, glm::value_ptr(mat));
}

void Shader::setMat4(const std::string& name, const glm::mat4& mat) const {
    glUniformMatrix4fv(glGetUniformLocation(ID, name.c_str()), 1, GL_FALSE, glm::value_ptr(mat));
}

std::string Shader::readFile(const char* path) {
    std::ifstream file;
    std::stringstream stream;
    
    // 예외 플래그 설정
    file.exceptions(std::ifstream::failbit | std::ifstream::badbit);
    
    try {
        file.open(path);
        stream << file.rdbuf();
        file.close();
        
        std::string content = stream.str();
        
        // #include 전처리 (간단한 구현)
        content = processIncludes(content, path);
        
        return content;
    }
    catch (std::ifstream::failure& e) {
        std::cerr << "[Shader Error] Failed to read file: " << path << std::endl;
        std::cerr << "Error: " << e.what() << std::endl;
        return "";
    }
}

std::string Shader::processIncludes(const std::string& source, const char* filepath) {
    std::string result = source;
    
    // 파일의 디렉토리 경로 추출
    std::string directory;
    const std::string strPath(filepath);
    size_t lastSlash = strPath.find_last_of("/\\");
    if (lastSlash != std::string::npos) {
        directory = strPath.substr(0, lastSlash + 1);
    }
    
    size_t pos = 0;
    while ((pos = result.find("#include", pos)) != std::string::npos) {
        // 라인 시작 위치 찾기
        size_t lineStart = pos;
        
        // #include "filename" 파싱
        size_t quoteStart = result.find("\"", pos);
        if (quoteStart == std::string::npos) {
            pos++;
            continue;
        }
        
        size_t quoteEnd = result.find("\"", quoteStart + 1);
        if (quoteEnd == std::string::npos) {
            pos++;
            continue;
        }
        
        // Include 파일명 추출
        std::string includePath = result.substr(quoteStart + 1, quoteEnd - quoteStart - 1);
        std::string fullPath = directory + includePath;
        
        // Include 파일 읽기
        std::ifstream includeFile(fullPath);
        if (!includeFile.is_open()) {
            std::cerr << "[Shader Warning] Could not open include file: " << fullPath << std::endl;
            pos = quoteEnd + 1;
            continue;
        }
        
        std::stringstream includeStream;
        includeStream << includeFile.rdbuf();
        includeFile.close();
        std::string includeContent = includeStream.str();
        
        // #include 라인 전체를 파일 내용으로 교체
        size_t lineEnd = result.find("\n", pos);
        if (lineEnd == std::string::npos) {
            lineEnd = result.length();
        } else {
            lineEnd++;  // newline 포함
        }
        
        result.replace(lineStart, lineEnd - lineStart, includeContent + "\n");
        
        // 교체된 내용 이후부터 계속 검색
        pos = lineStart + includeContent.length();
    }
    
    return result;
}

unsigned int Shader::compileShader(const char* source, GLenum type) {
    unsigned int shader = glCreateShader(type);
    glShaderSource(shader, 1, &source, NULL);
    glCompileShader(shader);
    
    std::string typeStr = (type == GL_VERTEX_SHADER) ? "VERTEX" : "FRAGMENT";
    checkCompileErrors(shader, typeStr);
    
    return shader;
}

void Shader::checkCompileErrors(unsigned int shader, const std::string& type) {
    int success;
    char infoLog[1024];
    
    if (type != "PROGRAM") {
        glGetShaderiv(shader, GL_COMPILE_STATUS, &success);
        if (!success) {
            glGetShaderInfoLog(shader, 1024, NULL, infoLog);
            std::cerr << "[Shader Compilation Error] Type: " << type << "\n" << infoLog << std::endl;
        }
    } else {
        glGetProgramiv(shader, GL_LINK_STATUS, &success);
        if (!success) {
            glGetProgramInfoLog(shader, 1024, NULL, infoLog);
            std::cerr << "[Shader Linking Error]\n" << infoLog << std::endl;
        }
    }
}
