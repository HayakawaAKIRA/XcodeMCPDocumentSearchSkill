// swift-tools-version: 5.9
import PackageDescription

// このパッケージは「Xcode でプロジェクト/ワークスペースを開いた状態」を作り、
// xcrun mcpbridge の DocumentationSearch を有効化するためだけのプレースホルダです。
// ビルドや配布は想定していません（中身は空のライブラリ1つだけ）。
let package = Package(
    name: "XcodeMCPKeepAlive",
    targets: [
        .target(name: "XcodeMCPKeepAlive")
    ]
)
