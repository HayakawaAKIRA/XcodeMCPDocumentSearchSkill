---
name: mdm-docs-search
description: >-
  Apple の Device Management (MDM) フレームワークの公式ドキュメントを
  mcp__xcode-tools__DocumentationSearch で検索し、日本語で解説する。MDMコマンド
  (DeviceLock / EraseDevice / InstallProfile / DeviceInformation など)、構成プロファイルや
  ペイロード (PayloadType・各種ペイロードキー)、デバイスクエリ、対応プラットフォーム、
  必要なアクセス権 (Access Rights)・監視 (supervised) 要件を調べたいときに必ず使用する。
  MDMサーバーや構成プロファイルの実装・デバッグ中に仕様を確認したいときも使う。
  ユーザーが「MDM」「構成プロファイル」「.mobileconfig」「ペイロード」「デバイス管理コマンド」
  「MDMクエリ」「管理コマンド」「DDM / Declarative Device Management」などに言及したり、
  特定のMDMコマンド名・設定キーの仕様・対応OS・権限を知りたいときは、スキル名を明示的に
  指名されていなくても起動すること。学習データの記憶ではなく、必ず公式ドキュメントを検索した
  結果に基づいて回答する。
---

# MDM ドキュメント検索 (Apple Device Management)

Apple の [Device Management フレームワーク](https://developer.apple.com/documentation/devicemanagement) の
公式ドキュメントを検索し、MDMコマンド・プロファイル・ペイロード・クエリの仕様を**日本語で**解説するためのスキル。

調べる対象（MDMコマンド名・機能・キーワード）は、ユーザーが指定したもの（`$ARGUMENTS`、または
会話文脈で求めているMDM用語）を使う。

## 絶対に守る3つの鉄則

このスキルが存在する理由は、MDMの仕様が**バージョン・プラットフォーム・監視状態によって細かく変わり、
記憶ベースの回答は古かったり不正確になりやすい**ことにある。だから次を必ず守る。

1. **必ず `DocumentationSearch`（`mcp__xcode-tools__…` または `mcp__xcode-beta-tools__…`）で検索する。**
   学習データの記憶だけでコマンド構造・キー・対応OS・権限を答えてはいけない。記憶は「どの英語キーワードで
   検索すべきか」を組み立てるためだけに使う。
2. **複数回・複数の切り口で検索して網羅する。** 1回の検索では、コマンド本体は見つかっても
   レスポンス構造・対応プラットフォーム・アクセス権が抜け落ちる。最低でもコマンド本体／キー詳細／
   対応OS・権限の観点で検索を分ける（下記ワークフロー参照）。
3. **見つからない情報は推測で埋めない。** ドキュメントに該当が無ければ「ドキュメントでは確認できなかった」と
   明記し、検索キーワードの言い換えを提案する。それらしい値をでっち上げない。

## 接続先（安定版 / ベータ）の使い分け

`DocumentationSearch` は接続先Xcodeの異なる2系統が登録されていることがある:

- `mcp__xcode-tools__DocumentationSearch` … 安定版 Xcode（既定）
- `mcp__xcode-beta-tools__DocumentationSearch` … ベータ Xcode（最新SDK・次期OS、例: iOS 27 世代）

使い分けの方針:

- 既定は**安定版**（`xcode-tools`）を使う。
- ユーザーが「ベータ」「最新SDK」「次期OS / iOS 27」「Xcode 27」などに言及している、または明らかに
  最新ベータのAPI・スキーマを尋ねている場合は**ベータ**（`xcode-beta-tools`）を使う。
- どちらか不明で結果に差が出そうなときは「**安定版(26)とベータ(27)、どちらのドキュメントで調べますか?**」と確認する。
- 回答には**どちらの世代のドキュメントに基づくか**を必ず明記する（バージョン差異の誤解を防ぐため）。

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
   KEEPALIVE=$(find ~/.claude/skills .claude/skills ~/.config -path '*mdm-docs-search/assets/XcodeMCPKeepAlive/Package.swift' 2>/dev/null | head -1)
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

### Step 1. クエリを英語の検索語に変換する

Apple のドキュメントは英語で書かれているため、日本語キーワードはまず Apple の正式な英語用語に
読み替える。MDMコマンド/ペイロードは PascalCase が多い。

| ユーザーの言葉（例） | 検索に使う英語語 |
| --- | --- |
| デバイスをロック / 紛失モード | `DeviceLock`, `EnableLostMode`, `DisableLostMode` |
| 初期化 / 消去 / ワイプ | `EraseDevice` |
| プロファイルをインストール / 構成プロファイル | `InstallProfile`, `RemoveProfile`, `ProfileList` |
| アプリ配布 / インストール | `InstallApplication`, `InstalledApplicationList`, `ManagedApplicationList` |
| デバイス情報の取得 | `DeviceInformation` |
| 制限 / 機能制限 | `Restrictions` payload |
| Wi-Fi 設定 | `WiFi` payload |
| 宣言型デバイス管理 | `Declarative Device Management`, `declaration`, `configuration`, `activation` |

PascalCase が分からない場合は、自然文（例: `lock a managed device command`）でも検索し、
ヒットした正式名称を以降の検索に使う。

### Step 2. 複数の観点で検索する（網羅）

同じ対象について、観点を変えて `DocumentationSearch` を**複数回**呼び出す。典型的には次の3〜5回:

1. **コマンド/ペイロード本体**: 正式名称そのもの（例: `DeviceLock`）。
2. **構造・キーの詳細**: `<名称> command keys`、`<名称> payload keys`、`<名称> request` など。
   レスポンスがある場合は `<名称>Response` / `<名称> response keys` も。
3. **対応プラットフォーム / 可用性**: ヒットしたドキュメントページに Availability（iOS / iPadOS / macOS /
   tvOS / watchOS / visionOS と最小バージョン）が載っていることが多い。足りなければ
   `<名称> availability`、`<名称> supervised` で補う。
4. **アクセス権 / 監視要件**: `<名称> access rights`、`MDM access rights`、`supervised`、
   `user enrollment` などで、必要な権限・監視状態・登録種別を確認する。
5. **関連コマンド**: 上位カテゴリ（`Commands and queries`）や対になるコマンド
   （Install↔Remove、Enable↔Disable 等）も拾い、関連リンクとして提示する。

検索結果が薄い／ずれている場合は、キーワードを言い換えて追加検索する。1回で諦めない。

### Step 3. 結果を統合し、日本語で解説する

取得したドキュメント本文をもとに、下記テンプレートに沿って**日本語で**まとめる。
英語の専門用語（コマンド名・キー名・PayloadType の値など）は原文のまま残し、説明文を日本語にする。

## 出力テンプレート

検索で得た内容を、必ずこの5項目構成で出力する。各項目の出典が無い場合は「ドキュメント未記載」と書く。

```markdown
# <コマンド/機能名>（<日本語の通称>）

## 概要
何をするコマンド／設定か、いつ使うかを2〜4文で。MDMコマンドか、クエリか、
構成プロファイルのペイロードか、宣言型(DDM)かを明示する。

## コマンド構造（キーと型）
リクエストとレスポンスの主要キーを表で示す。
| キー | 型 | 必須 | 説明 |
| --- | --- | --- | --- |
| RequestType | string | 必須 | 例: "DeviceLock" |
| ... | ... | ... | ... |
（必要に応じてリクエスト／レスポンスで表を分ける。ネストするキーは入れ子を明記。）

## 対応プラットフォーム
iOS / iPadOS / macOS / tvOS / watchOS / visionOS のどれで使えるか、
最小バージョン、監視(supervised)必須かどうかを列挙する。

## 必要なアクセス権
MDM の Access Rights（登録プロファイルで付与するビット）、監視状態、登録種別
（Device Enrollment / User Enrollment / 自動デバイス登録）など、実行に必要な前提条件。

## 注意点
非推奨(deprecated)・supervised限定・User Enrollmentでの挙動差・既知の制約・
セキュリティ上の注意・対になる/関連するコマンドへのリンク。

---
**出典**: 参照した Apple Developer Documentation のページ名（DocumentationSearch の結果）
```

末尾に必ず参照した公式ドキュメントのページ名を出典として残し、検索に基づく回答であることを示す。

## さらに詳しい検索のヒント

Device Management のカテゴリ構成や、よく使うコマンド/ペイロードの一覧は
`references/mdm-landscape.md` を参照（どの英語キーワードで検索すべきかの地図として使う。
**ここに書かれた値を回答の根拠にはせず、必ず検索で裏取りする**）。

## 例

**ユーザー**: 「MDMでデバイスをリモートロックするコマンドについて教えて」

1. `DocumentationSearch("DeviceLock")` → コマンド本体ページを取得
2. `DocumentationSearch("DeviceLock command keys")` → Message/PIN 等のキーと型を取得
3. `DocumentationSearch("DeviceLock supervised availability")` → 対応OSと監視要件を確認
4. `DocumentationSearch("MDM access rights lock")` → 必要なアクセス権を確認
5. 5項目テンプレートに沿って日本語で出力し、末尾に出典ページ名を記載
