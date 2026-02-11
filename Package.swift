// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MedCalc",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "MedCalc",
            targets: ["MedCalc"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "MedCalc",
            dependencies: [],
            path: "MedCalc",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "MedCalcTests",
            dependencies: ["MedCalc"],
            path: "Tests"
        ),
    ]
)