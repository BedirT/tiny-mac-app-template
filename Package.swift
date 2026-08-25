// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "TinyMacApp",
  platforms: [.macOS(.v14)],
  products: [
    .executable(name: "TinyMacApp", targets: ["TinyMacApp"])
  ],
  targets: [
    .executableTarget(
      name: "TinyMacApp",
      swiftSettings: [
        .defaultIsolation(MainActor.self),
        .enableUpcomingFeature("StrictConcurrency"),
      ]
    ),
    .testTarget(
      name: "TinyMacAppTests",
      dependencies: ["TinyMacApp"]
    ),
  ]
)
