---
name: apple-docs-search
description: >-
  Apple Developer Documentation 全般（iOS / iPadOS / macOS / tvOS / watchOS / visionOS、
  SwiftUI / UIKit / AppKit / Foundation / Swift 言語、各種フレームワークやAPI、概念ガイド、
  WWDCトランスクリプト）を mcp__xcode-tools__DocumentationSearch で検索し、日本語で解説する。
  クラス・構造体・プロトコル・関数・プロパティなどのAPIシンボルのシグネチャや使い方、引数・戻り値、
  対応プラットフォームと最小バージョン、非推奨情報、関連APIを調べたいときに必ず使用する。
  Swift / SwiftUI / UIKit のコードを書いている最中に、APIの正確なシグネチャ・引数・対応バージョン・
  非推奨可否を確認したいときも使う。
  ユーザーが Apple のAPI名・フレームワーク名・SwiftやSwiftUIの記法・「このクラスの使い方」
  「対応OSバージョン」「deprecatedかどうか」「公式ドキュメントでは」などに言及したら、スキル名を
  明示されていなくても起動すること。学習データの記憶は古い可能性があるため、必ず公式ドキュメントを
  検索した結果に基づいて回答する。なお MDM / デバイス管理 / 構成プロファイル / ペイロード / MDMコマンド
  に特化した深掘りは専用の mdm-docs-search スキルがあればそちらが適任。
---

# Apple Developer ドキュメント検索

Apple の公式 Developer Documentation を `mcp__xcode-tools__DocumentationSearch` で検索し、
API・フレームワーク・概念の仕様を**日本語で**解説するためのスキル。

調べる対象（API名・フレームワーク名・キーワード）は、ユーザーが指定したもの
（`$ARGUMENTS`、または会話文脈で求めている用語）を使う。

## 絶対に守る3つの鉄則

このスキルが存在する理由は、Apple のAPIが**毎年のOSアップデートで追加・変更・非推奨化され、
記憶ベースの回答は古かったり存在しないAPIを答えてしまいやすい**ことにある。だから次を必ず守る。

1. **必ず `DocumentationSearch`（`mcp__xcode-tools__…` または `mcp__xcode-beta-tools__…`）で検索する。**
   学習データの記憶だけでシグネチャ・引数・対応OS・非推奨可否を答えてはいけない。記憶は「どの英語キーワードで
   検索すべきか」を組み立てるためだけに使う。
2. **複数回・複数の切り口で検索して網羅する。** 1回の検索ではシンボル本体は見つかっても、
   引数の詳細・対応プラットフォーム・関連APIが抜ける。シンボル本体／詳細（引数・戻り値）／
   対応OS・非推奨の観点で検索を分ける（下記ワークフロー参照）。
3. **見つからない情報は推測で埋めない。** ドキュメントに該当が無ければ「ドキュメントでは
   確認できなかった」と明記し、検索キーワードの言い換えを提案する。存在しないAPIや引数を
   それらしく作らない（ハルシネーション厳禁）。

## 接続先（安定版 / ベータ）の使い分け

`DocumentationSearch` は接続先Xcodeの異なる2系統が登録されていることがある:

- `mcp__xcode-tools__DocumentationSearch` … 安定版 Xcode（既定）
- `mcp__xcode-beta-tools__DocumentationSearch` … ベータ Xcode（最新SDK・次期OS、例: iOS 27 世代）

使い分けの方針:

- 既定は**安定版**（`xcode-tools`）を使う。
- ユーザーが「ベータ」「最新SDK」「次期OS / iOS 27」「Xcode 27」などに言及している、または明らかに
  最新ベータのAPIを尋ねている場合は**ベータ**（`xcode-beta-tools`）を使う。
- どちらか不明で結果に差が出そうなときは「**安定版(26)とベータ(27)、どちらのドキュメントで調べますか?**」と確認する。
- 回答には**どちらの世代のドキュメントに基づくか**を必ず明記する（バージョン差異の誤解を防ぐため）。
  特に新しいAPIは安定版とベータで Availability が変わるため重要。

注意点:

- 各系統は、対応する Xcode アプリ（安定版＝Xcode.app、ベータ＝Xcode-beta.app）で**何らかのプロジェクト（またはワークスペース）を開いている**必要がある。アプリを起動しているだけでは `mcpbridge` がドキュメントに接続できないことがある。
- 指定した系統が未接続なら、もう一方で代替し「どちらの世代で調べたか」を明記する。
  **両方使えない場合は憶測で答えず**、接続方法を案内する:

```
# 安定版
claude mcp add --transport stdio xcode-tools -- xcrun mcpbridge
# ベータ（27）。DEVELOPER_DIR でベータに固定（システムの xcode-select は変えない）
claude mcp add --transport stdio xcode-beta-tools -- env DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer xcrun mcpbridge
```

（Xcode 26.3 以降がインストールされたmacOS環境が前提。登録後はセッション再起動で反映される。）

## MCP接続の事前チェックと自己復旧

`DocumentationSearch` が普通に呼べるなら、この節はスキップしてよい。次のいずれかに該当するときだけ実行する:

- 使うべきツール（`mcp__xcode-tools__DocumentationSearch` / `mcp__xcode-beta-tools__DocumentationSearch`）が**利用可能ツール一覧に無い**。
- 呼び出した結果、**接続不可・Xcode未起動・bridge エラー**を示すエラーが返る。

原因の多くは「対応する Xcode でプロジェクト/ワークスペースが開かれていない」こと。スキルに同梱の
キープアライブ用パッケージ（`assets/XcodeMCPKeepAlive/Package.swift`）を Xcode で開いて接続を促す。
**Bash/シェルツールが使える場合**は、確認を取らずに次を実行してよい。

1. キープアライブ用 `Package.swift` のパスを解決する:

   ```bash
   KEEPALIVE=$(find ~/.claude/skills .claude/skills ~/.config -path '*apple-docs-search/assets/XcodeMCPKeepAlive/Package.swift' 2>/dev/null | head -1)
   echo "$KEEPALIVE"
   ```
   （見つからなければ、このスキルの設置先配下の `assets/XcodeMCPKeepAlive/Package.swift` を直接指定する。）

2. 使う系統の Xcode で開く（安定版なら Xcode、ベータなら Xcode-beta）:

   ```bash
   open -a Xcode      "$KEEPALIVE"   # 安定版を使うとき
   # open -a Xcode-beta "$KEEPALIVE"  # ベータを使うとき
   ```

3. 接続待ち（Xcode がパッケージを解決して bridge が繋がるまで）:

   ```bash
   sleep 8
   ```

4. 目的の `DocumentationSearch` を**1回だけ**再試行する。

### それでも接続できないとき

- 再試行してもツールが**一覧に出てこない**場合、MCPサーバーは起動時ロードのため同一セッションでは復活しない。
  Xcode 側はプロジェクトが開いた状態になっているので、ユーザーに「`claude --continue` でセッションを
  再開すると接続される」と伝える。
- `open` 自体が失敗（Xcode 未インストール等）した場合は、上の「接続先」節の `claude mcp add ...` を案内する。
- いずれの場合も**憶測でAPIを答えない**。接続できるまで「ドキュメント未確認」と明示する。

## ワークフロー

### Step 1. クエリを英語の検索語に整える

Apple のドキュメントは英語。日本語キーワードは正式な英語名・記法に読み替える。
APIシンボルは正確な綴り（大文字小文字・記号）が重要。

- 例: 「非同期で画像を読み込む SwiftUI」→ `AsyncImage`
- 例: 「文字列を日付に変換」→ `DateFormatter`, `Date.FormatStyle`, `ISO8601DateFormatter`
- 例: 「navigation の新しいやつ」→ `NavigationStack`, `NavigationSplitView`
- 正式名が不明なら自然文の英語（例: `load image asynchronously SwiftUI`）で検索し、
  ヒットした正式名で再検索する。

### Step 2. 複数の観点で検索する（網羅）

同じ対象について観点を変えて `DocumentationSearch` を**複数回**呼び出す。典型的には3〜4回:

1. **シンボル/フレームワーク本体**: 正式名そのもの（例: `AsyncImage`）。
2. **詳細**: イニシャライザ・メソッド・プロパティ・引数・戻り値。
   `<名称> initializer`、`<名称> parameters`、`<メソッド名>` など。
3. **対応プラットフォーム / 可用性**: どのOSで使えるか、非推奨かを確認する。
   `<名称> availability`、`<名称> deprecated` で補う。
   ただし重要な制約として、**`DocumentationSearch` の結果には「最小OSバージョン番号」
   （iOS 15.0 などの Availability メタデータ）が含まれないことが多い**。検索本文に
   バージョン番号が明示されていない場合は、下記「バージョン番号が取れないとき」に従う。
4. **関連API / 使い方**: 同フレームワークの関連シンボル、サンプルコード、
   WWDCトランスクリプト（`<トピック> WWDC` でも当たる）。

結果が薄い／ずれている場合はキーワードを言い換えて追加検索する。1回で諦めない。

### バージョン番号（最小OSバージョン）が取れないとき

`DocumentationSearch` は API のシグネチャや説明文は返すが、各プラットフォームの
**最小対応バージョン番号（introducedAt）を結果に含めないことが多い**。ユーザーが
「どのバージョンから使えるか」を求めていて、検索結果に番号が無い場合は、
**記憶から番号を補って答えない**（古い・誤った値を出すリスクがあるため）。代わりに次のとおり対応する。

- 対応している**プラットフォーム名**（iOS / macOS など、検索結果から確実に分かる範囲）は答える。
- 最小バージョン番号は「**検索結果には含まれていない**」と正直に明記する。
- 確認手段を案内する: **Xcode のクイックヘルプ**（コード上でシンボルを選択して Quick Help の
  Availability 欄）、または **developer.apple.com の該当ページ右側「Availability」欄**。

この挙動は意図的なもの（`xcode-tools` MCP だけで完結させ、ネットワーク取得に依存しないため）。
推測値を断定で書くより、正確な入手先を示すほうがユーザーの役に立つ。

### Step 3. 結果を統合し、日本語で解説する

取得したドキュメント本文をもとに、下記から**対象に合うテンプレート**を選んで日本語でまとめる。
英語の専門用語（型名・メソッド名・列挙子など）は原文のまま残し、説明を日本語にする。

## 出力テンプレート（対象に応じて選ぶ）

ドキュメントの種類に合わせて使い分ける。どれも末尾に**参照ページ名（出典）**を必ず記載する。

### A. APIシンボル（クラス / 構造体 / プロトコル / 列挙 / 関数 / プロパティ）

```markdown
# <シンボル名>（<日本語の通称>）

## 概要
何のための型/関数か、いつ使うかを2〜4文で。所属フレームワークも明記。

## 宣言・シグネチャ
\`\`\`swift
// ドキュメント記載の宣言をそのまま
\`\`\`
主要なイニシャライザ／メソッド／プロパティを列挙。

## パラメータ・戻り値
| 名前 | 型 | 説明 |
| --- | --- | --- |
| ... | ... | ... |
戻り値・throwsの有無・async可否も。

## 対応プラットフォーム
iOS / iPadOS / macOS / tvOS / watchOS / visionOS の対応。最小バージョン番号は
検索結果に含まれていれば記載し、無ければ「検索結果に未掲載」と明記して入手先を案内する
（上記「バージョン番号が取れないとき」参照）。非推奨(deprecated)ならその旨と代替API。

## 関連・注意点
関連API、よくある落とし穴、簡単な使用例（あれば）。
```

### B. 概念・ガイド記事（手順やアーキテクチャの説明）

```markdown
# <トピック名>

## 概要
何の話か、なぜ重要かを2〜4文で。

## 要点
- 箇条書きで主要ポイント。

## 手順・コード例
ドキュメント記載の手順やサンプルコード（あれば）。

## 対応プラットフォーム
関係するOS・バージョン・前提条件。

## 関連・注意点
関連ドキュメント、注意事項。
```

### C. MDM / デバイス管理に関する質問だった場合

MDMコマンド・構成プロファイル・ペイロード・アクセス権など Device Management 特化の内容なら、
**`mdm-docs-search` スキルがあればそちらの方が適している**（5項目の専用テンプレで深掘りできる）。
このスキルしか無い場合は、Bテンプレートに沿って「概要 / コマンド構造（キーと型）/ 対応プラットフォーム /
必要なアクセス権 / 注意点」の観点で日本語にまとめる。

## さらに詳しく

見つからない・曖昧なときは、フレームワーク名を変える、上位カテゴリ（フレームワークのトップページ）から
たどる、自然文で検索して正式名を特定する、の順で粘る。最後まで該当が無ければ正直にそう伝える。

## 例

**ユーザー**: 「SwiftUIのAsyncImageの使い方と対応OS教えて」

1. `DocumentationSearch("AsyncImage")` → 本体ページ（概要・宣言）
2. `DocumentationSearch("AsyncImage initializer phase")` → イニシャライザと引数、AsyncImagePhase
3. `DocumentationSearch("AsyncImage availability")` → 対応OSと最小バージョン
4. テンプレートA に沿って日本語で出力し、末尾に出典ページ名を記載
