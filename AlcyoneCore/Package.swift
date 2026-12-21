// swift-tools-version: 6.0
// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import PackageDescription

let package = Package(
    name: "AlcyoneCore",
    defaultLocalization: "en",
    platforms: [.iOS(.v18), .watchOS(.v11), .macOS(.v15)],
    products: [.library(name: "AlcyoneCore", targets: ["AlcyoneCore"])],
    targets: [
        .target(name: "AlcyoneCore", resources: [.copy("Resources/Content"), .copy("Resources/Pleiades"), .copy("Resources/places.json")]),
        .testTarget(name: "AlcyoneCoreTests", dependencies: ["AlcyoneCore"]),
    ]
)
