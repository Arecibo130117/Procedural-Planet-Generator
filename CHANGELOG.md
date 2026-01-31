# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-01-31

### Added
- Initial release of Procedural Planet Generator
- Raymarching-based planet rendering using fragment shaders
- 3D Simplex Noise implementation with fBm for terrain generation
- Physically-based atmospheric scattering (Nishita 1993 model)
  - Rayleigh scattering (wavelength-dependent)
  - Mie scattering (forward scattering, sun halo)
  - Optical depth calculation with Beer-Lambert law
- Height-based biome system
  - Deep ocean, shallow water, beaches, grasslands, forests, highlands, mountains, snow
- Interactive camera controls
  - Mouse drag for rotation (yaw/pitch)
  - Mouse wheel for zoom
  - Arrow keys for sun direction adjustment
- Real-time parameter tuning with ImGui
  - Planet seed, terrain height, noise octaves
  - Atmosphere intensity and radius
  - Sun position control
- CMake build system for cross-platform support
- Comprehensive documentation
  - README with setup instructions
  - Technical documentation
  - Build guide for Windows/Linux/macOS

### Technical Details
- C++17 with OpenGL 4.3+ Core Profile
- GLFW 3.3+ for window and input management
- GLM for mathematics
- Dear ImGui for GUI
- Shader #include preprocessor implementation
- Fullscreen quad raymarching (120-200 steps)
- Optimized sampling (16 primary + 8 light samples)

### Performance
- Target: 1080p @ 60+ FPS
- Tested on NVIDIA/AMD GPUs with OpenGL 4.3+ support

### Known Limitations
- Single scattering only (no multiple scattering)
- No cloud system
- Static oceans (no wave animation)
- No planetary shadows or self-shadowing

## [2.1.0] - 2026-01-31 (Web Deployment)

### Added
- **WebAssembly / WebGL Support**
  - Full Emscripten build system
  - Custom HTML template with loading screen
  - Embedded shaders in `.data` file
  - Build scripts for Windows, Linux, macOS
  - Web deployment documentation
- **Web Hosting Ready**
  - GitHub Pages compatible
  - Netlify/Vercel deployment support
  - Optimized for browser performance
  - Touch controls for mobile (via ImGui)

### Files Added
- `CMakeLists_web.txt` - Emscripten CMake configuration
- `web/shell.html` - Custom HTML template
- `build_web.bat` - Windows build script
- `build_web.sh` - Linux/macOS build script
- `WEB_DEPLOY.md` - Complete web deployment guide

### Technical
- WebGL 2.0 (OpenGL ES 3.0 equivalent)
- GLFW Emscripten backend
- ImGui web support
- Total memory: 256MB (adjustable)
- Preloaded shader files

---

## [2.0.0] - 2026-01-31 (Extended Features)

### Added
- **Multiple Planet Types**: 5 distinct planet types with unique visuals
  - Earth-like (default)
  - Desert planet with sand dunes
  - Ice planet with frozen oceans and glaciers
  - Gas Giant with banded atmosphere (Jupiter-style)
  - Lava planet with glowing molten surface
- **Planetary Rings (Saturn-style)**
  - Disk-based ring rendering with gaps (Cassini Division)
  - Ring shadows cast on planet surface
  - Textured rings with ice and rock particles
  - Proper lighting and transparency
- **Post-Processing Pipeline**
  - Bloom effect with bright extraction and Gaussian blur
  - God rays (volumetric light scattering)
  - Lens flare generation (procedural)
  - HDR framebuffer rendering
  - Tone mapping and gamma correction
- **Automated Day/Night Cycle**
  - Smooth sun rotation animation
  - Adjustable cycle speed
  - Realistic sunrise/sunset transitions
- **Cloud System (v1.1.0)**
  - 2D noise-based cloud layer
  - Animated cloud movement
  - Adjustable coverage and intensity
  - Cloud shadows and foam
- **Ocean Shader with Gerstner Waves (v1.2.0)**
  - Multi-wave ocean surface with realistic animation
  - Gerstner wave displacement
  - Foam and whitecaps
  - Specular reflections and Fresnel effect
  - Wave shadows

### Technical Improvements
- Multi-pass rendering with framebuffers
- Post-processing shader pipeline
- Enhanced biome system
- Planet type selection system
- Ring geometry and shadow calculations

### Performance
- Optimized blur with ping-pong buffers
- Efficient ring rendering
- Maintained 60+ FPS with all features enabled

## Future Plans (Optional Advanced Features)

### [Future Enhancements]
- [ ] Precomputed lookup tables for improved performance
- [ ] Multiple scattering support (currently single scattering)
- [ ] Volumetric clouds (3D raymarching) - currently 2D
- [ ] Normal mapping for terrain detail
- [ ] Moon system with orbital mechanics
- [ ] Enhanced lens flare system
- [ ] Cloud shadows on terrain
- [ ] Atmospheric fog

---

## Version History

### Version Numbering
- Major.Minor.Patch (e.g., 1.2.3)
- **Major**: Breaking changes, significant rewrites
- **Minor**: New features, backward-compatible
- **Patch**: Bug fixes, small improvements

### Bug Reports
Please report bugs via GitHub Issues with:
- OS and GPU information
- OpenGL version
- Console error messages
- Steps to reproduce
