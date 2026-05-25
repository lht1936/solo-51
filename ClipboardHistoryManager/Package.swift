// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ClipboardHistoryManager",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "ClipboardHistoryManager",
            path: "Sources/ClipboardHistoryManager"
        )
    ]
)
