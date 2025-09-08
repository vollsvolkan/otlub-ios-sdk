// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OTLUBSDK",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
        .watchOS(.v6),
        .tvOS(.v13)
    ],
    products: [
        .library(
            name: "OTLUBSDK",
            targets: ["OTLUBSDK"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0"),
        .package(url: "https://github.com/SwiftyJSON/SwiftyJSON.git", from: "5.0.0")
    ],
    targets: [
        .target(
            name: "OTLUBSDK",
            dependencies: [
                "Alamofire",
                "SwiftyJSON"
            ],
            path: "Sources/OTLUBSDK"
        ),
        .testTarget(
            name: "OTLUBSDKTests",
            dependencies: ["OTLUBSDK"],
            path: "Tests/OTLUBSDKTests"
        ),
    ]
)
