// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Septem",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "SeptemDesign", targets: ["SeptemDesign"]),
        .library(name: "SeptemCore", targets: ["SeptemCore"]),
        .library(name: "SeptemEngines", targets: ["SeptemEngines"]),
        .library(name: "SeptemAppLib", targets: ["SeptemAppLib"]),
        .executable(name: "Septem", targets: ["SeptemApp"]),
    ],
    targets: [
        .target(
            name: "SeptemDesign",
            path: "Sources/SeptemDesign"
        ),
        .target(
            name: "SeptemCore",
            dependencies: ["SeptemDesign"],
            path: "Sources/SeptemCore",
            linkerSettings: [
                .linkedLibrary("sqlite3"),
                .linkedLibrary("z")
            ]
        ),
        .target(
            name: "SeptemEngines",
            dependencies: ["SeptemDesign", "SeptemCore"],
            path: "Sources/SeptemEngines"
        ),
        .target(
            name: "SeptemAppLib",
            dependencies: ["SeptemDesign", "SeptemCore", "SeptemEngines"],
            path: "Sources/SeptemAppLib"
        ),
        .executableTarget(
            name: "SeptemApp",
            dependencies: ["SeptemAppLib", "SeptemDesign", "SeptemCore"],
            path: "Sources/SeptemApp"
        ),
        .executableTarget(
            name: "SeptemSelfTest",
            dependencies: ["SeptemDesign", "SeptemCore", "SeptemEngines"],
            path: "Sources/SeptemSelfTest"
        ),
    ]
)
