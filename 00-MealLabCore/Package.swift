// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MealLabCore",
    platforms: [.iOS(.v26), .macOS(.v13)],
    products: [
        .library(name: "MealLabCore", targets: ["MealLabCore"])
    ],
    targets: [
        .target(name: "MealLabCore")
    ]
)
