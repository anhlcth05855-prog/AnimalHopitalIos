// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AnimalHospital",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "AnimalHospital",
            targets: ["AnimalHospital"]),
    ],
    targets: [
        .target(
            name: "AnimalHospital",
            path: "AnimalHospital"
        )
    ]
)

