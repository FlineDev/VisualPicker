// swift-tools-version: 6.4
import PackageDescription

let package = Package(
   name: "VisualPicker",
   defaultLocalization: "en",
   platforms: [.iOS(.v18), .macOS(.v15), .tvOS(.v18), .visionOS(.v2), .watchOS(.v11)],
   products: [.library(name: "VisualPicker", targets: ["VisualPicker"])],
   targets: [
      .target(name: "VisualPicker", resources: [.process("Localizable.xcstrings"), .copy("Keywords")]),
      .testTarget(name: "VisualPickerTests", dependencies: ["VisualPicker"]),
   ]
)
