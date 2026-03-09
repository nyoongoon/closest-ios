// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Closest",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Closest",
            targets: ["Closest"]
        ),
    ],
    targets: [
        .target(
            name: "Closest",
            path: "Closest"
        ),
    ]
)
