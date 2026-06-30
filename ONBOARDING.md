# Apple ドキュメント検索スキル ＋ Xcode MCP 設定ガイド

Claude Code から **Apple Developer Documentation（MDM / 一般API）を公式検索して日本語で解説する**スキルと、その前提となる **Xcode MCP（正規版・Beta版）** のセットアップ手順をまとめたガイドです。

---

## 1. これは何

2つのスキルがあります。

| スキル | 用途 |
| --- | --- |
| `mdm-docs-search` | MDM (Device Management) 特化。コマンド・構成プロファイル・ペイロード・アクセス権を5項目テンプレで解説 |
| `apple-docs-search` | Apple開発ドキュメント全般（SwiftUI / UIKit / Swift 等）のAPI・概念を解説 |

共通の特徴：**学習データの記憶ではなく、必ず公式ドキュメントを `DocumentationSearch` で検索**して、日本語で解説します。

`DocumentationSearch` は Apple 純正の Xcode MCP（`xcrun mcpbridge`、Xcode 26.3 以降に同梱）が提供するツールです。**使うには Xcode のインストールと MCP 接続が必須**です。

---

## 2. 前提条件

- macOS
- **Xcode 26.3 以降**（正規版）。`xcode-select` で選択されていること
- （任意）**Xcode 27 Beta**（`Xcode-beta.app`）— 次期OS / 最新SDK のドキュメントを調べたい場合
- Claude Code CLI

確認コマンド：

```bash
xcodebuild -version          # 正規版のバージョン
xcrun --find mcpbridge       # mcpbridge が見つかればOK
ls -d /Applications/Xcode*.app
```

---

## 3. Xcode MCP の設定（正規版）

正規版（`xcode-select` でアクティブな Xcode）を MCP サーバーとして登録します。**サーバー名は `xcode-tools` 固定**（スキルがこの名前のツールを参照するため）。

```bash
claude mcp add --transport stdio xcode-tools -- xcrun mcpbridge
```

> `xcrun` は `xcode-select` のアクティブな Xcode を参照します。`sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` で正規版に固定できます。

---

## 4. Xcode MCP の設定（Beta版）

Beta版（`Xcode-beta.app`）を**別サーバー `xcode-beta-tools`** として登録します。`DEVELOPER_DIR` でBetaに固定するため、**システムの `xcode-select` 設定は変えません**（正規版と共存）。

```bash
claude mcp add --transport stdio xcode-beta-tools -- \
  env DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer xcrun mcpbridge
```

これで正規版・Beta版の `DocumentationSearch` が**両方同時に**使えるようになり、スキルが状況に応じて選択します（→ 第7章）。

---

## 5. `.mcp.json` での共有

各自で `claude mcp add` を打つ代わりに、リポジトリ直下の **`.mcp.json`**（プロジェクトスコープ）をコミットしておけば、このリポジトリを開いたときに同じMCP設定が読み込まれます（初回は承認ダイアログが出ます）。本リポジトリには次の内容で同梱済みです。

```json
{
  "mcpServers": {
    "xcode-tools": {
      "type": "stdio",
      "command": "xcrun",
      "args": ["mcpbridge"]
    },
    "xcode-beta-tools": {
      "type": "stdio",
      "command": "xcrun",
      "args": ["mcpbridge"],
      "env": { "DEVELOPER_DIR": "/Applications/Xcode-beta.app/Contents/Developer" }
    }
  }
}
```

> Beta版が不要なら `xcode-beta-tools` のブロックを削除して構いません（Beta未インストールでも、使わなければ問題ありません）。

---

## 6. スキルの導入

スキルディレクトリ（`mdm-docs-search/` と `apple-docs-search/`）を、個人のスキルディレクトリにコピーします。

```bash
mkdir -p ~/.claude/skills
cp -R mdm-docs-search   ~/.claude/skills/
cp -R apple-docs-search ~/.claude/skills/
```

> プロジェクト限定で使いたい場合は、コピー先を `<repo>/.claude/skills/` にしてください。

導入後、Claude Code を再起動すると `/mdm-docs-search` `/apple-docs-search` として認識されます。

> 各スキルには `assets/XcodeMCPKeepAlive/`（最小の Swift Package）が同梱されています。MCPが未接続のとき、
> スキルがこれを Xcode で開いて接続を促す**自己復旧**に使います（次節・第8章参照）。コピー時に一緒に入ります。

---

## 7. 使い方（正規版 / Beta版の選択）

スキルは普通に話しかけるだけで起動します（明示的にスキル名を呼ぶ必要はありません）。

```
MDMでEraseDeviceコマンドの監視要件と対応OSを教えて
SwiftUIのNavigationStackの使い方を公式ドキュメントで調べて
```

正規版 / Beta版の使い分けはスキルが自動判断します。

- 既定は **正規版**（`xcode-tools`）
- 「ベータ」「最新SDK」「次期OS / iOS 27」「Xcode 27」などに言及すると **Beta版**（`xcode-beta-tools`）
- 迷う場合はどちらで調べるか聞かれます
- 回答には「どちらの世代のドキュメントに基づくか」が明記されます

**重要**：使いたい系統に対応する Xcode アプリで**何らかのプロジェクト（またはワークスペース）を開いておく**こと（正規版＝Xcode.app、Beta＝Xcode-beta.app）。`mcpbridge` は動作中の Xcode プロセスを介するため、アプリを起動しているだけ（プロジェクト未オープン）ではドキュメントに接続できないことがあります。

---

## 8. トラブルシューティング

スキルは MCP 未接続を検知すると、同梱のキープアライブ用 Swift Package を `open -a Xcode`（またはベータ）で
開き、数秒待って `DocumentationSearch` を自動で再試行します（**Bash/シェルツールの許可が必要**）。それでも
ツールが現れない場合は、MCPが起動時ロードのため `claude --continue` でのセッション再開が必要です。

| 症状 | 対処 |
| --- | --- |
| `claude mcp list` で `tools fetch failed` | 対応する Xcode アプリで何らかのプロジェクト/ワークスペースを開く（起動だけでは不足のことがある）。MCP追加後はセッション再起動（`claude --continue`）で反映 |
| ツールが session に現れない | MCPは起動時ロード。`claude --continue` で再開 |
| `xcrun: error: unable to find utility "mcpbridge"` | Xcode 26.3 未満。Xcode を更新 |
| Beta が使われない | `xcode-beta-tools` が登録済みか確認。Xcode-beta.app を起動。プロンプトに「ベータ」と明示 |

---

## 9. 既知の制約

- **最小OSバージョン番号は `DocumentationSearch` の結果に含まれない**ことが多い。スキルは推測で番号を出さず、「検索結果に未掲載」と明記し、Xcode の Quick Help または developer.apple.com の **Availability 欄**での確認を案内します（正確さ優先の意図的な仕様）。
- `mcpbridge` は対応する Xcode アプリで**プロジェクト/ワークスペースを開いていること**を前提とします（アプリの起動だけでは接続できないことがある）。
