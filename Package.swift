// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "TwoTriangles",
  products: [
    .executable(name: "TwoTriangles", targets: ["TwoTriangles"])
  ],
  targets: [
    .systemLibrary(
      name: "CGLFW",
      pkgConfig: "glfw3",
      providers: [
        .brew(["glfw"])
      ]
    ),
    .target(
      name: "CGLAD",
      path: "Sources/CGlad",
      publicHeadersPath: "include"
    ),
    .target(
      name: "CGLLOADER",
      dependencies: ["CGLFW", "CGLAD"],
      publicHeadersPath: "."
    ),
    .executableTarget(
      name: "TwoTriangles",
      dependencies: ["CGLFW", "CGLAD", "CGLLOADER"],
      linkerSettings: [
        .linkedFramework("OpenGL")
      ]
    )
  ]
)
