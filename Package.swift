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
        .library(
            name: "PhotochemCore",
            targets: ["PhotochemCore"]
        ),
        .library(
            name: "PhotochemWidgetsUI",
            targets: ["PhotochemWidgetsUI"]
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
            .upToNextMinor(from: "0.4.0")
        )
    ],
    targets: [
        .target(
            name: "PhotochemCore",
            path: "PhotochemModule",
            exclude: [
                "Activity", "DI", "Preview", "Resources", "Scripts", "Service", "Tests", "View", "Widgets",
                "Constants.swift", "PhotochemModule.swift", "Core/Tests", "Core/.swiftlint.yml",
                "Model/ChemistryKit.swift", "Model/DevelopmentSession.swift", "Model/FilmRecord.swift",
                "Model/SessionStatus.swift", "Model/StageSnapshot.swift",
            ],
            sources: ["Core/Sources/PhotochemCore", "Model/DevelopmentProcess.swift"]
        ),
        .target(
            name: "PhotochemActivity",
            path: "PhotochemModule/Activity"
        ),
        .target(
            name: "PhotochemModule",
            dependencies: [
                "PhotochemCore",
                "PhotochemActivity",
                "Swinject",
                "SwinjectAutoregistration",
                .product(
                    name: "JustKitten",
                    package: "justkitten-swift"
                ),
                .product(
                    name: "JustKittenDI",
                    package: "justkitten-swift"
                ),
                .product(
                    name: "ParaMap",
                    package: "justkitten-swift"
                ),
            ],
            path: "PhotochemModule",
            exclude: [
                "Core",
                "Activity",
                "Widgets",
                "Tests",
                "Scripts",
                "Model/DevelopmentProcess.swift",
            ],
            sources: [
                "PhotochemModule.swift",
                "Constants.swift",
                "DI",
                "Model",
                "Preview",
                "Service",
                "View",
            ],
            resources: [
                .copy(
                    "Resources/Config"
                ),
                .process(
                    "Resources/Strings/Localizable.xcstrings"
                ),
                .process(
                    "Resources/Sounds"
                ),
            ],
            swiftSettings: [
                .defaultIsolation(MainActor.self),
            ]
        ),
        .target(
            name: "PhotochemWidgetsUI",
            dependencies: ["PhotochemActivity"],
            path: "PhotochemModule/Widgets",
            sources: [
                "DevelopmentActivityWidget.swift"
            ],
            resources: [
                .process("../Resources/Strings/Localizable.xcstrings")
            ],
            swiftSettings: [
                .defaultIsolation(MainActor.self)
            ]
        ),
        .testTarget(
            name: "PhotochemModuleTests",
            dependencies: ["PhotochemModule", "PhotochemCore", "PhotochemActivity"],
            path: "PhotochemModule/Tests",
            swiftSettings: [
                .defaultIsolation(MainActor.self),
            ]
        ),
        .testTarget(
            name: "PhotochemCoreTests",
            dependencies: ["PhotochemCore"],
            path: "PhotochemModule/Core/Tests/PhotochemCoreTests"
        ),
    ]
)
