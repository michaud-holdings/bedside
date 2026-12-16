// swift-tools-version:5.9
// BedsideKit: everything about talking to the bed that does not need a
// phone. No CoreBluetooth and no SwiftUI here, so it builds and tests on
// Linux CI. The app target (in Xcode) wraps this with CoreBluetooth.
import PackageDescription

let package = Package(
    name: "BedsideKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "BedsideKit", targets: ["BedsideKit"])],
    targets: [
        .target(name: "BedsideKit"),
        .testTarget(name: "BedsideKitTests", dependencies: ["BedsideKit"]),
    ]
)
