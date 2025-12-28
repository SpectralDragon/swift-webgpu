// swift-tools-version:6.2

import PackageDescription

let package = Package(
    name: "swift-webgpu",
    platforms: [.macOS("10.15")],
    products: [
        .library(
            name: "WebGPU",
            targets: ["WebGPU"]),
        .library(
            name: "DawnNative",
            targets: ["DawnNative", "WebGPU"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.0.0"),
        .package(url: "https://github.com/SwiftGFX/SwiftMath", from: "3.3.0") // for demos only
    ],
    targets: [
        .binaryTarget(
			name: "DawnLib",
			url:
				"https://github.com/adobe/swan/releases/download/dawn-chromium-canary-145.0.7591.0/dawn-chromium-canary-145.0.7591.0-release.zip",
			checksum: "54097cc610bd8f2d853c03b95733229f59cec5e45028da05945b46c3714495b1"
		),
        .target(
            name: "CWebGPU",
            dependencies: [
                "DawnLib"
            ],
            publicHeadersPath: "."
        ),
        .target(
            name: "WebGPU",
            dependencies: [
                "CWebGPU",
                "GenerateWebGPUPlugin",
                "DawnLib"
            ],
            // plugins: [
            //     .plugin(name: "GenerateWebGPUPlugin")
            // ]
        ),
        
        .target(
            name: "CDawnNative",
            dependencies: ["CWebGPU", "DawnLib"]
        ),
        .target(
            name: "DawnNative",
            dependencies: ["WebGPU", "CDawnNative"]
        ),
        
        .executableTarget(
            name: "generate-webgpu",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                "DawnLib"
            ]
        ),
        .plugin(
            name: "GenerateWebGPUPlugin",
            capability: .buildTool(),
            dependencies: [
                "generate-webgpu"
            ]
        ),
        
        .systemLibrary(
            name: "CGLFW",
            path: "Demos/CGLFW",
            pkgConfig: "glfw3",
            providers: [
                .brew(["glfw"])]
        ),
        .target(
            name: "WindowUtils",
            dependencies: ["WebGPU"],
            path: "Demos/WindowUtils"
        ),
        
        .executableTarget(
            name: "DemoInfo",
            dependencies: ["DawnNative"],
            path: "Demos/DemoInfo"
        ),
        .executableTarget(
            name: "DemoClearColor",
            dependencies: ["WindowUtils"],
            path: "Demos/DemoClearColor",
            linkerSettings: [
                // Surely Swift PM should be linking this automatically?
                .linkedLibrary("m", .when(platforms: [.linux]))
            ]
        ),
        .executableTarget(
            name: "DemoTriangle",
            dependencies: ["WindowUtils"],
            path: "Demos/DemoTriangle"
        ),
        .executableTarget(
            name: "DemoCube",
            dependencies: ["WindowUtils", "SwiftMath"],
            path: "Demos/DemoCube"
        ),
        .executableTarget(
            name: "DemoBoids",
            dependencies: ["WindowUtils"],
            path: "Demos/DemoBoids",
            linkerSettings: [
                // Surely Swift PM should be linking this automatically?
                .linkedLibrary("m", .when(platforms: [.linux]))
            ]
        )
    ],
    cxxLanguageStandard: .cxx17
)
