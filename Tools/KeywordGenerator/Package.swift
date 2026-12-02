// swift-tools-version: 6.4
import PackageDescription

let package = Package(
   name: "KeywordGenerator",
   platforms: [.macOS(.v15)],
   dependencies: [.package(name: "Symbolingo", path: "../..")],
   targets: [
      .executableTarget(
         name: "KeywordGenerator",
         dependencies: [.product(name: "Symbolingo", package: "Symbolingo")]
      )
   ]
)
