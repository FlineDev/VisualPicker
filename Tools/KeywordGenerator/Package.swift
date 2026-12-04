// swift-tools-version: 6.4
import PackageDescription

let package = Package(
   name: "KeywordGenerator",
   platforms: [.macOS(.v15)],
   dependencies: [.package(name: "VisualPicker", path: "../..")],
   targets: [
      .executableTarget(
         name: "KeywordGenerator",
         dependencies: [.product(name: "VisualPicker", package: "VisualPicker")]
      ),
      .testTarget(name: "KeywordGeneratorTests", dependencies: ["KeywordGenerator"]),
   ]
)
