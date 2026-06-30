# apple-doc-search-skills

Apple Developer Documentation（MDM / 一般API）を**公式検索して日本語で解説する**ための、
Claude Code スキル ＋ Xcode MCP 設定一式。

学習データの記憶ではなく、Apple 純正の Xcode MCP（`xcrun mcpbridge` の `DocumentationSearch`）で
**必ず公式ドキュメントを検索**してから回答します。正規版 Xcode と Beta版 Xcode の両方に対応。

## 構成

| パス | 内容 |
| --- | --- |
| `mdm-docs-search/` | Claude Code スキル：MDM (Device Management) 特化（5項目テンプレ）。`references/` に検索キーワード地図 |
| `apple-docs-search/` | Claude Code スキル：Apple開発ドキュメント全般（SwiftUI/UIKit/Swift 等） |
| `.mcp.json` | Claude Code 用 MCP 設定（`xcode-tools`, `xcode-beta-tools`） |
| `ONBOARDING.md` | **セットアップ指南書**（前提・MCP設定・導入・使い方・トラブルシュート） |

## セットアップ

**[ONBOARDING.md](./ONBOARDING.md) を参照してください。** 前提条件（Xcode 26.3+ / 任意で Xcode 27 Beta）、
MCP の設定（正規版・Beta版）、スキルの導入、正規版/Beta版の使い分けまで記載しています。

## 前提

macOS ＋ Xcode 26.3 以降（`xcrun mcpbridge` 同梱）。`DocumentationSearch` 実行時は、使う系統の
Xcode アプリ（正規版＝Xcode.app / Beta＝Xcode-beta.app）で**何らかのプロジェクト（またはワークスペース）を開いておくこと**。
アプリを起動しているだけでは `mcpbridge` がドキュメントに接続できないことがある。
