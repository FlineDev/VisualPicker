// swift-tools-version: 6.4
import PackageDescription

let package = Package(
   name: "Symbolingo",
   defaultLocalization: "en",
   platforms: [.iOS(.v18), .macOS(.v15), .tvOS(.v18), .visionOS(.v2), .watchOS(.v11)],
   products: [.library(name: "Symbolingo", targets: ["Symbolingo"])],
   targets: [
      .target(name: "Symbolingo", resources: [.process("Localizable.xcstrings"), .copy("Keywords")]),
      .testTarget(name: "SymbolingoTests", dependencies: ["Symbolingo"]),
   ]
)
