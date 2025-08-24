@preconcurrency import CGLAD
import CGLFW
import CGLLOADER

let framebufferSizeCallback: GLFWframebuffersizefun = { _, width, height in
  print("Resizing window to \(width)x\(height).")
  glViewport(0, 0, width, height)
}

func processInput(window: OpaquePointer!) {
  if glfwGetKey(window, GLFW_KEY_ESCAPE) == GLFW_PRESS {
    print("Closing window since user hit ESC.")
    glfwSetWindowShouldClose(window, GLFW_TRUE)
  }
}

let triangleOneVertices: [Float] = [
  -0.5, 0.8, 0.0,
  -0.8, 0.2, 0.0,
  -0.2, 0.2, 0.0
]

let triangleTwoVertices: [Float] = [
  0.5, -0.2, 0.0,
  0.2, -0.8, 0.0,
  0.8, -0.8, 0.0
]

let vertexShaderSource = """
#version 410 core
layout (location = 0) in vec3 aPos;

void main()
{
  gl_Position = vec4(aPos.x, aPos.y, aPos.z, 1.0);
}
"""

let triangleOneFragmentShaderSource = """
#version 410 core
out vec4 FragColor;

void main()
{
  FragColor = vec4(1.0f, 0.0f, 1.0f, 1.0f);
}
"""

let triangleTwoFragmentShaderSource = """
#version 410 core
out vec4 FragColor;

void main()
{
  FragColor = vec4(0.0f, 1.0f, 0.0f, 1.0f);
}
"""

@main
class TwoTriangles {
  static func main() {
    setupOpenGLContext()
    guard let window = glfwCreateWindow(800, 600, "Two Triangles", nil, nil) else {
      glfwTerminate()
      fatalError("Failed to create GLFW window.")
    }
    
    setupWindow(window: window)
    
    renderLoop(window: window)
    glfwTerminate()
  }
  
  static func setupOpenGLContext() {
    glfwInit()
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 3)
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 3)
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE)
    #if(os(macOS))
    glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GL_TRUE)
    #endif
  }
  
  static func setupWindow(window: OpaquePointer!) {
    glfwMakeContextCurrent(window)
    if gladLoadGLLoader(gladSwiftLoader) == 0 {
      fatalError("Failed to initialize GLAD")
    }
    glViewport(0, 0, 800, 600)
    glfwSetFramebufferSizeCallback(window, framebufferSizeCallback)
  }
  
  static func renderLoop(window: OpaquePointer!) {
    // MARK: Setup Vertex Shader.
    let vertexShader: GLuint = glCreateShader(GLenum(GL_VERTEX_SHADER))
    vertexShaderSource.withCString { ptr in
      var cStringPtr: UnsafePointer<GLchar>? = UnsafePointer(ptr)
      glShaderSource(vertexShader, 1, &cStringPtr, nil)
    }
    glCompileShader(vertexShader)
    var status: GLint = 0
    glGetShaderiv(vertexShader, GLenum(GL_COMPILE_STATUS), &status)
    if status == GL_FALSE {
      var logLength: GLint = 0
      glGetShaderiv(vertexShader, GLenum(GL_INFO_LOG_LENGTH), &logLength)
      var log = [GLchar](repeating: 0, count: Int(logLength))
      glGetShaderInfoLog(vertexShader, logLength, nil, &log)
      print("Vertex shader compile error: \(String(cString: log))")
    }
    
    // MARK: Setup Fragment Shader 1.
    let fragmentShaderOne: GLuint = glCreateShader(GLenum(GL_FRAGMENT_SHADER))
    triangleOneFragmentShaderSource.withCString { ptr in
      var cStringPtr: UnsafePointer<GLchar>? = UnsafePointer(ptr)
      glShaderSource(fragmentShaderOne, 1, &cStringPtr, nil)
    }
    glCompileShader(fragmentShaderOne)
    status = 0
    glGetShaderiv(fragmentShaderOne, GLenum(GL_COMPILE_STATUS), &status)
    if status == GL_FALSE {
      var logLength: GLint = 0
      glGetShaderiv(fragmentShaderOne, GLenum(GL_INFO_LOG_LENGTH), &logLength)
      var log = [GLchar](repeating: 0, count: Int(logLength))
      glGetShaderInfoLog(fragmentShaderOne, logLength, nil, &log)
      print("Fragment shader one compile error: \(String(cString: log))")
    }
    
    // MARK: Setup Fragment Shader 2.
    let fragmentShaderTwo: GLuint = glCreateShader(GLenum(GL_FRAGMENT_SHADER))
    triangleTwoFragmentShaderSource.withCString { ptr in
      var cStringPtr: UnsafePointer<GLchar>? = UnsafePointer(ptr)
      glShaderSource(fragmentShaderTwo, 1, &cStringPtr, nil)
    }
    glCompileShader(fragmentShaderTwo)
    status = 0
    glGetShaderiv(fragmentShaderTwo, GLenum(GL_COMPILE_STATUS), &status)
    if status == GL_FALSE {
      var logLength: GLint = 0
      glGetShaderiv(fragmentShaderTwo, GLenum(GL_INFO_LOG_LENGTH), &logLength)
      var log = [GLchar](repeating: 0, count: Int(logLength))
      glGetShaderInfoLog(fragmentShaderTwo, logLength, nil, &log)
      print("Fragment shader two compile error: \(String(cString: log))")
    }
    
    // MARK: Setup Shader Program 1.
    let shaderProgramOne: GLuint = glCreateProgram()
    glAttachShader(shaderProgramOne, vertexShader)
    glAttachShader(shaderProgramOne, fragmentShaderOne)
    glLinkProgram(shaderProgramOne)
    status = 0
    glGetProgramiv(shaderProgramOne, GLenum(GL_LINK_STATUS), &status)
    if status == GL_FALSE {
      var log = [GLchar](repeating: 0, count: Int(512))
      glGetProgramInfoLog(shaderProgramOne, 512, nil, &log)
      print("Shader program one linking error: \(String(cString: log))")
    }
    glDeleteShader(fragmentShaderOne)
    
    // MARK: Setup Shader Program 2.
    let shaderProgramTwo: GLuint = glCreateProgram()
    glAttachShader(shaderProgramTwo, vertexShader)
    glAttachShader(shaderProgramTwo, fragmentShaderTwo)
    glLinkProgram(shaderProgramTwo)
    status = 0
    glGetProgramiv(shaderProgramTwo, GLenum(GL_LINK_STATUS), &status)
    if status == GL_FALSE {
      var log = [GLchar](repeating: 0, count: Int(512))
      glGetProgramInfoLog(shaderProgramTwo, 512, nil, &log)
      print("Shader program two linking error: \(String(cString: log))")
    }
    glDeleteShader(vertexShader)
    glDeleteShader(fragmentShaderTwo)
    
    // MARK: VBO1 & VAO1
    var VBO1: GLuint = 0
    var VAO1: GLuint = 0
    glad_glGenVertexArrays(1, &VAO1)
    glGenBuffers(1, &VBO1)
    glad_glBindVertexArray(VAO1)
    print("VBO1: \(VBO1), VAO1: \(VAO1)")
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), VBO1)
    glBufferData(
      GLenum(GL_ARRAY_BUFFER),
      triangleOneVertices.count * MemoryLayout<Float>.stride,
      triangleOneVertices,
      GLenum(GL_STATIC_DRAW)
    )
    glVertexAttribPointer(
      0,
      3,
      GLenum(GL_FLOAT),
      GLboolean(GLenum(GL_FALSE)),
      GLsizei(3 * MemoryLayout<Float>.stride),
      nil
    )
    glEnableVertexAttribArray(0)
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), 0)
    
    // MARK: VBO2 & VAO2
    var VBO2: GLuint = 0
    var VAO2: GLuint = 0
    glad_glGenVertexArrays(1, &VAO2)
    glGenBuffers(1, &VBO2)
    glad_glBindVertexArray(VAO2)
    print("VBO2: \(VBO2), VAO2: \(VAO2)")
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), VBO2)
    glBufferData(
      GLenum(GL_ARRAY_BUFFER),
      triangleTwoVertices.count * MemoryLayout<Float>.stride,
      triangleTwoVertices,
      GLenum(GL_STATIC_DRAW)
    )
    glVertexAttribPointer(
      0,
      3,
      GLenum(GL_FLOAT),
      GLboolean(GLenum(GL_FALSE)),
      GLsizei(3 * MemoryLayout<Float>.stride),
      nil
    )
    glEnableVertexAttribArray(0)
    glBindBuffer(GLenum(GL_ARRAY_BUFFER), 0)
    
    while((glfwWindowShouldClose(window) == GLFW_FALSE)) {
      // Input.
      processInput(window: window)
      
      // Rendering commands here.
      // MARK: Background Clear.
      glClearColor(0.0, 0.8, 0.8, 1.0)
      glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
      
      // MARK: Use Shader Programs.
      glUseProgram(shaderProgramOne)
      glad_glBindVertexArray(VAO1)
      glDrawArrays(GLenum(GL_TRIANGLES), 0, 3)
      
      glUseProgram(shaderProgramTwo)
      glad_glBindVertexArray(VAO2)
      glDrawArrays(GLenum(GL_TRIANGLES), 0, 3)
      
      // Check and call events and swap the buffers.
      glfwSwapBuffers(window)
      glfwPollEvents()
    }
    glfwTerminate()
  }
}
