// swift-tools-version: 6.4

// The fuzz targets of this package, in a package of their own so that no user of it resolves or builds them. The
// shared CI workflow of rule-codes/.github builds and runs every target under Sources, with the address sanitizer
// and libFuzzer, from the seeds in Fixtures/<target>.

import PackageDescription

let names = ["Fuzz EC Private Key"]

let package = Package(
    name: "fuzz",
    platforms: [.macOS(.v27)],
    dependencies: [
        .package(path: "../.."),
        .package(url: "https://github.com/rule-codes/iso-8824-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8825-1", branch: "main"),
    ],
    targets: names.map { name in
        .executableTarget(
            name: name,
            dependencies: [
                .product(name: "IETF RFC 5915", package: "ietf-rfc-5915"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
                .product(name: "ISO 8825-1", package: "iso-8825-1"),
            ],
            path: "Sources/\(name)",
            // libFuzzer holds main; the target gives it LLVMFuzzerTestOneInput. It is linked here and not by
            // `swift build --sanitize=fuzzer`, which also links it into the macro plugins of the build.
            swiftSettings: [.unsafeFlags(["-parse-as-library"])],
            linkerSettings: [.unsafeFlags(["-sanitize=fuzzer"])]
        )
    },
    swiftLanguageModes: [.v6]
)
