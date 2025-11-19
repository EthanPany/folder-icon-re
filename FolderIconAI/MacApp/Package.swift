// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FolderIconAI",
    platforms: [
        .macOS(.v14)  // macOS 26 requires macOS 14+
    ],
    products: [
        .executable(
            name: "FolderIconAI",
            targets: ["FolderIconAI"]
        )
    ],
    targets: [
        .executableTarget(
            name: "FolderIconAI",
            path: "FolderIconAI/Sources"
        )
    ]
)
