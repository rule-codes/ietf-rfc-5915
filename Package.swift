// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-5915",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 5915", targets: ["IETF RFC 5915"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8824-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8825-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5480", branch: "main"),
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 5915",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
                .product(name: "ISO 8825-1", package: "iso-8825-1"),
                .product(name: "IETF RFC 5480", package: "ietf-rfc-5480"),
                .product(name: "CPU", package: "cpu"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5915 Tests",
            dependencies: [
                .target(name: "IETF RFC 5915"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
                .product(name: "ISO 8825-1", package: "iso-8825-1"),
                .product(name: "IETF RFC 5480", package: "ietf-rfc-5480"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
