// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SongLichCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [.library(name: "SongLichCore", targets: ["SongLichCore"])],
    targets: [
        .target(name: "SongLichCore", path: "Sources/CalendarCore"),
        .testTarget(name: "SongLichCoreTests", dependencies: ["SongLichCore"], path: "Tests")
    ]
)
