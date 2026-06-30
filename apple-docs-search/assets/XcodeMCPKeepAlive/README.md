# XcodeMCPKeepAlive

`xcrun mcpbridge`（Xcode MCP）の `DocumentationSearch` は、Xcode で**何らかのプロジェクト/
ワークスペースを開いている**ときにだけ安定して接続できます。アプリを起動しているだけでは
接続できないことがあります。

このパッケージは、その「プロジェクトを開いた状態」を最小コストで作るためのプレースホルダです。
`apple-docs-search` スキルは MCP 未接続を検知すると、自動でこれを Xcode で開いて接続を促します。

開き方（手動の場合）:

```bash
# 安定版 Xcode
open -a Xcode "$(dirname "$0")/Package.swift"
# ベータ Xcode
open -a Xcode-beta "$(dirname "$0")/Package.swift"
```

ビルドや実行は不要です。中身は空のライブラリ1つだけです。
