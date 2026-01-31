#version 430 core

in vec2 TexCoord;
out vec4 FragColor;

uniform sampler2D screenTexture;
uniform vec2 sunPosScreen;  // Sun position in screen space [0,1]
uniform float exposure;
uniform float decay;
uniform float density;
uniform float weight;
uniform int numSamples;

void main() {
    vec2 deltaTextCoord = TexCoord - sunPosScreen;
    deltaTextCoord *= 1.0 / float(numSamples) * density;
    
    vec2 textCoo = TexCoord;
    float illuminationDecay = 1.0;
    vec3 color = vec3(0.0);
    
    // Radial blur (God rays effect)
    for(int i = 0; i < numSamples; i++) {
        textCoo -= deltaTextCoord;
        vec3 sample = texture(screenTexture, textCoo).rgb;
        
        sample *= illuminationDecay * weight;
        color += sample;
        illuminationDecay *= decay;
    }
    
    color *= exposure;
    FragColor = vec4(color, 1.0);
}
