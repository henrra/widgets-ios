// swift-tools-version: 6.0
import PackageDescription

// Logique pure, sans SwiftUI : se teste sous Linux avec `swift test`.
let package = Package(
    name: "WidgetsCore",
    platforms: [.iOS("27.0")],
    products: [.library(name: "WidgetsCore", targets: ["WidgetsCore"])],
    targets: [
        .target(name: "WidgetsCore"),
        .testTarget(name: "WidgetsCoreTests", dependencies: ["WidgetsCore"]),
    ]
)
