// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "Photochem",
    defaultLocalization: "ru",
    platforms: [
        .iOS(.v18),
    ],
    products: [
        .library(
            name: "PhotochemModule",
            targets: ["PhotochemModule"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/Swinject/Swinject",
            from: "2.10.0"
        ),
        .package(
            url: "https://github.com/Swinject/SwinjectAutoregistration",
            from: "2.9.1"
        ),
        .package(
            url: "https://github.com/djachenko/justkitten-swift",
            .upToNextMinor(from: "0.5.0")
        )
    ],
    targets: [
        .target(
            name: "PhotochemModule",
            dependencies: [
                "Swinject",
                "SwinjectAutoregistration",
            ] + [
                "Appa",
                "JustKitten",
                "JustKittenDI",
                "ParaMap",
            ].map {
                .product(name: $0, package: "justkitten-swift")
            },
            path: "PhotochemModule/Sources",
            resources: [
                .copy("../Resources/Config"),
                .process("../Resources/Strings/Localizable.xcstrings"),
                .process("../Resources/Sounds/sound_end.caf"),
                .process("../Resources/Sounds/sound_pre.caf"),
                .process("../Resources/Sounds/sound_tick.caf"),
            ],
            swiftSettings: [
                .defaultIsolation(MainActor.self),
            ]
        ),
        .testTarget(
            name: "PhotochemModuleTests",
            dependencies: [
                "PhotochemModule",
            ],
            path: "PhotochemModule/Tests",
            swiftSettings: [
                .defaultIsolation(MainActor.self),
            ]
        ),
    ]
)
