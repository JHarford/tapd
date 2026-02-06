// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "tapd",
    platforms: [.macOS(.v13)],
    targets: [
        .target(
            name: "CMultitouch",
            path: "Sources/CMultitouch",
            publicHeadersPath: "include"
        ),
        .executableTarget(
            name: "tapd",
            dependencies: ["CMultitouch"],
            linkerSettings: [
                .unsafeFlags([
                    "-F/System/Library/PrivateFrameworks",
                    "-framework", "MultitouchSupport",
                ]),
            ]
        ),
    ]
)
